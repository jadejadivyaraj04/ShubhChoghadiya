//
//  SunCalculator.swift
//  Core
//
//  NOAA solar position algorithm for sunrise/sunset.
//  Reference: https://gml.noaa.gov/grad/solcalc/solareqns.PDF
//

import Foundation

public struct SunTimes {
    public let sunrise: Date
    public let sunset: Date
}

public enum SunCalculator {

    /// Compute sunrise & sunset for given location and date.
    /// - Parameters:
    ///   - date: Any moment within the target local day.
    ///   - latitude: Degrees, +N
    ///   - longitude: Degrees, +E
    ///   - timeZone: Local timezone of the location
    public static func sunTimes(date: Date,
                                latitude: Double,
                                longitude: Double,
                                timeZone: TimeZone) -> SunTimes {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = timeZone
        let comps = cal.dateComponents([.year, .month, .day], from: date)

        // Julian day at 12h UT (noon)
        guard let year = comps.year, let month = comps.month, let day = comps.day else {
            return SunTimes(sunrise: date, sunset: date.addingTimeInterval(43200))
        }
        let jd = julianDay(year: year, month: month, day: day) + 0.5
        let n = jd - 2451545.0 + 0.0008

        let jStar = n - longitude / 360.0
        // Solar mean anomaly
        let M = (357.5291 + 0.98560028 * jStar).truncatingRemainder(dividingBy: 360)
        let Mrad = M * .pi / 180

        // Equation of center
        let C = 1.9148 * sin(Mrad) + 0.0200 * sin(2 * Mrad) + 0.0003 * sin(3 * Mrad)

        // Ecliptic longitude
        let lambda = (M + C + 180 + 102.9372).truncatingRemainder(dividingBy: 360)
        let lambdaRad = lambda * .pi / 180

        // Solar transit
        let jTransit = 2451545.0 + jStar
            + 0.0053 * sin(Mrad)
            - 0.0069 * sin(2 * lambdaRad)

        // Declination of the Sun
        let sinDecl = sin(lambdaRad) * sin(23.4397 * .pi / 180)
        let decl = asin(sinDecl)

        // Hour angle
        let latRad = latitude * .pi / 180
        let cosOmega = (sin(-0.83 * .pi / 180) - sin(latRad) * sin(decl)) /
                       (cos(latRad) * cos(decl))

        // Polar day/night fallback
        let omega: Double
        if cosOmega > 1 { omega = 0 }
        else if cosOmega < -1 { omega = .pi }
        else { omega = acos(cosOmega) }

        let omegaDeg = omega * 180 / .pi
        let jRise = jTransit - omegaDeg / 360
        let jSet  = jTransit + omegaDeg / 360

        return SunTimes(
            sunrise: dateFromJulian(jRise),
            sunset:  dateFromJulian(jSet)
        )
    }

    // MARK: - Julian helpers

    private static func julianDay(year: Int, month: Int, day: Int) -> Double {
        var y = year
        var m = month
        if m <= 2 { y -= 1; m += 12 }
        let A = y / 100
        let B = 2 - A + A / 4
        let jd = floor(365.25 * Double(y + 4716))
              + floor(30.6001 * Double(m + 1))
              + Double(day) + Double(B) - 1524.5
        return jd
    }

    private static func dateFromJulian(_ jd: Double) -> Date {
        let unix = (jd - 2440587.5) * 86400
        return Date(timeIntervalSince1970: unix)
    }
}
