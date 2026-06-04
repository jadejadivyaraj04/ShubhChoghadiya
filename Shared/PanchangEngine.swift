//
//  PanchangEngine.swift
//
//  Computes Tithi and Nakshatra using simplified Meeus formulas
//  (Jean Meeus, "Astronomical Algorithms", 2nd ed., Ch. 25 & 47).
//  Accuracy: ~0.3° for Moon, ~0.01° for Sun — sufficient for Tithi (12° wide)
//  and Nakshatra (13⅓° wide).
//  Ayanamsha: Lahiri / Chitrapaksha (23.85364° at J2000, +50.26"/yr).
//

import Foundation

public enum PanchangEngine {

    // MARK: - Public API

    public static func compute(date: Date) -> PanchangDay {
        let jd      = julianDay(from: date)
        let sunLon  = sunLongitude(jd: jd)
        let moonLon = moonLongitude(jd: jd)
        let ayana   = lahiriAyanamsha(jd: jd)

        return PanchangDay(
            date:      date,
            tithi:     computeTithi(jd: jd, sunLon: sunLon, moonLon: moonLon),
            nakshatra: computeNakshatra(jd: jd, moonLon: moonLon, ayanamsha: ayana)
        )
    }

    // MARK: - Julian Day

    static func julianDay(from date: Date) -> Double {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "UTC")!
        let c = cal.dateComponents([.year, .month, .day, .hour, .minute, .second], from: date)

        var y = Double(c.year ?? 2000)
        var m = Double(c.month ?? 1)
        let dayFrac = Double(c.day ?? 1)
                    + Double(c.hour   ?? 0) / 24.0
                    + Double(c.minute ?? 0) / 1440.0
                    + Double(c.second ?? 0) / 86400.0

        if m <= 2 { y -= 1; m += 12 }

        let A = floor(y / 100.0)
        let B = 2.0 - A + floor(A / 4.0)
        return floor(365.25 * (y + 4716.0)) + floor(30.6001 * (m + 1.0)) + dayFrac + B - 1524.5
    }

    static func julianDayToDate(_ jd: Double) -> Date {
        let z = Int(jd + 0.5)
        let f = (jd + 0.5) - Double(z)
        var A = z
        if z >= 2299161 {
            let alpha = Int((Double(z) - 1867216.25) / 36524.25)
            A = z + 1 + alpha - alpha / 4
        }
        let B = A + 1524
        let C = Int((Double(B) - 122.1) / 365.25)
        let D = Int(365.25 * Double(C))
        let E = Int(Double(B - D) / 30.6001)

        let dayFrac = Double(B - D - Int(30.6001 * Double(E))) + f
        let month = E < 14 ? E - 1 : E - 13
        let year  = month > 2 ? C - 4716 : C - 4715
        let day   = Int(dayFrac)
        let hourF = (dayFrac - Double(day)) * 24.0
        let hour  = Int(hourF)
        let minF  = (hourF - Double(hour)) * 60.0
        let min   = Int(minF)
        let sec   = Int((minF - Double(min)) * 60.0)

        var comps = DateComponents()
        comps.year = year; comps.month = month; comps.day = day
        comps.hour = hour; comps.minute = min;  comps.second = sec
        comps.timeZone = TimeZone(identifier: "UTC")
        return Calendar(identifier: .gregorian).date(from: comps) ?? Date()
    }

    // MARK: - Solar Longitude (Tropical, Meeus Ch. 25 low-precision)

    static func sunLongitude(jd: Double) -> Double {
        let T   = (jd - 2451545.0) / 36525.0
        let L0  = normalize(280.46646  + 36000.76983 * T + 0.0003032 * T * T)
        let Mrad = normalize(357.52911 + 35999.05029 * T - 0.0001537 * T * T) * .pi / 180.0
        let C   = (1.914602 - 0.004817 * T - 0.000014 * T * T) * sin(Mrad)
                + (0.019993 - 0.000101 * T) * sin(2 * Mrad)
                +  0.000289 * sin(3 * Mrad)
        return normalize(L0 + C)
    }

    // MARK: - Lunar Longitude (Tropical, Meeus Ch. 47 simplified)

    static func moonLongitude(jd: Double) -> Double {
        let T  = (jd - 2451545.0) / 36525.0
        let Lm = normalize(218.3164477 + 481267.88123421 * T
                           - 0.0015786 * T * T + T * T * T / 538841.0)
        let D  = normalize(297.8501921 + 445267.1114034  * T
                           - 0.0018819 * T * T + T * T * T / 545868.0)  * .pi / 180.0
        let M  = normalize(357.5291092 +  35999.0502909  * T
                           - 0.0001536 * T * T + T * T * T / 24490000.0) * .pi / 180.0
        let Mp = normalize(134.9633964 + 477198.8675055  * T
                           + 0.0087414 * T * T + T * T * T / 69699.0)   * .pi / 180.0
        let F  = normalize( 93.2720950 + 483202.0175233  * T
                           - 0.0036539 * T * T - T * T * T / 3526000.0) * .pi / 180.0

        var lon = Lm
        lon +=  6.288774 * sin(Mp)
        lon -=  1.274027 * sin(2*D - Mp)
        lon +=  0.658314 * sin(2*D)
        lon +=  0.213618 * sin(2*Mp)
        lon -=  0.185116 * sin(M)
        lon -=  0.114332 * sin(2*F)
        lon +=  0.058793 * sin(2*D - 2*Mp)
        lon +=  0.057066 * sin(2*D - M - Mp)
        lon +=  0.053322 * sin(2*D + Mp)
        lon +=  0.045758 * sin(2*D - M)
        lon -=  0.040923 * sin(M - Mp)
        lon -=  0.034720 * sin(D)
        lon -=  0.030383 * sin(M + Mp)
        lon +=  0.015327 * sin(2*D - 2*F)
        lon -=  0.012528 * sin(Mp + 2*F)
        lon +=  0.010980 * sin(Mp - 2*F)
        lon +=  0.010675 * sin(4*D - Mp)
        lon +=  0.010034 * sin(3*Mp)
        lon +=  0.008548 * sin(4*D - 2*Mp)
        lon -=  0.007888 * sin(2*D + M - Mp)
        lon -=  0.006766 * sin(2*D + M)
        lon -=  0.005163 * sin(D - Mp)
        lon +=  0.004987 * sin(D + M)
        lon +=  0.004036 * sin(2*D - M + Mp)
        lon +=  0.003994 * sin(2*Mp + 2*D)
        lon +=  0.003861 * sin(4*D)
        lon +=  0.003665 * sin(2*D - 3*Mp)
        lon -= 0.002689  * sin(M - 2*Mp)
        lon -= 0.002602  * sin(2*D - Mp + 2*F)
        lon += 0.002390  * sin(2*D - M - 2*Mp)
        lon -= 0.002348  * sin(D + Mp)
        return normalize(lon)
    }

    // MARK: - Lahiri Ayanamsha

    /// Lahiri (Chitrapaksha) ayanamsha.
    /// Value at J2000.0 = 23.85364°; rate ≈ 50.26"/yr = 1.396°/century.
    static func lahiriAyanamsha(jd: Double) -> Double {
        let T = (jd - 2451545.0) / 36525.0
        return 23.85364 + T * 1.3960
    }

    // MARK: - Tithi

    private static func computeTithi(jd: Double, sunLon: Double, moonLon: Double) -> TithiInfo {
        var angle = moonLon - sunLon
        if angle < 0 { angle += 360.0 }

        let num    = min(30, Int(angle / 12.0) + 1)   // 1–30
        let paksha: Paksha = num <= 15 ? .shukla : .krishna
        let endJD  = findTithiEnd(jd: jd, tithiNum: num)
        let endDate = endJD.map { julianDayToDate($0) }

        return TithiInfo(number: num, paksha: paksha, end: endDate)
    }

    // MARK: - Nakshatra

    private static func computeNakshatra(jd: Double, moonLon: Double, ayanamsha: Double) -> NakshatraInfo {
        let sidereal = normalize(moonLon - ayanamsha)
        let span     = 360.0 / 27.0                        // 13.333…°
        let num      = min(27, Int(sidereal / span) + 1)   // 1–27
        let endJD    = findNakshatraEnd(jd: jd, nakshatraNum: num)
        let endDate  = endJD.map { julianDayToDate($0) }

        return NakshatraInfo(number: num, end: endDate)
    }

    // MARK: - End-time finder (Newton iterations, handles 360° wrap)

    /// Moon–Sun angular velocity ≈ 12.19°/day
    private static let tithiRate: Double = 12.19

    /// Moon sidereal velocity ≈ 13.18°/day
    private static let nakshatraRate: Double = 13.18

    private static func moonSunAngle(jd: Double) -> Double {
        var a = moonLongitude(jd: jd) - sunLongitude(jd: jd)
        if a < 0 { a += 360 }
        return a
    }

    private static func siderealMoonLon(jd: Double) -> Double {
        normalize(moonLongitude(jd: jd) - lahiriAyanamsha(jd: jd))
    }

    private static func findTithiEnd(jd: Double, tithiNum: Int) -> Double? {
        let a0     = moonSunAngle(jd: jd)
        let target = Double(tithiNum) * 12.0          // boundary (≤360)

        var remaining = target - a0
        if remaining <= 0 { remaining += 360 }
        var jdEst = jd + remaining / tithiRate

        for _ in 0..<8 {
            let a   = moonSunAngle(jd: jdEst)
            var tgt = target; if tgt >= 360 { tgt -= 360 }
            var diff = tgt - a
            if diff >  180 { diff -= 360 }
            if diff < -180 { diff += 360 }
            jdEst += diff / tithiRate
        }
        let ahead = jdEst - jd
        guard ahead > 0 && ahead < 2.0 else { return nil }
        return jdEst
    }

    private static func findNakshatraEnd(jd: Double, nakshatraNum: Int) -> Double? {
        let span   = 360.0 / 27.0
        let a0     = siderealMoonLon(jd: jd)
        let target = Double(nakshatraNum) * span      // boundary (≤360)

        var remaining = target - a0
        if remaining <= 0 { remaining += 360 }
        var jdEst = jd + remaining / nakshatraRate

        for _ in 0..<8 {
            let a   = siderealMoonLon(jd: jdEst)
            var tgt = target; if tgt >= 360 { tgt -= 360 }
            var diff = tgt - a
            if diff >  180 { diff -= 360 }
            if diff < -180 { diff += 360 }
            jdEst += diff / nakshatraRate
        }
        let ahead = jdEst - jd
        guard ahead > 0 && ahead < 2.0 else { return nil }
        return jdEst
    }

    // MARK: - Helpers

    static func normalize(_ deg: Double) -> Double {
        var d = deg.truncatingRemainder(dividingBy: 360.0)
        if d < 0 { d += 360.0 }
        return d
    }
}
