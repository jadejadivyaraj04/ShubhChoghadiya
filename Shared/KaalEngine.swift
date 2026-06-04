//
//  KaalEngine.swift
//  Shared
//
//  Rahu Kaal, Yamagandam, and Gulika are each assigned one of the 8 equal
//  day-parts (sunrise → sunset) depending on the weekday.
//  Source: Drik Panchang / classical Vedic calendar rules.
//

import Foundation

public enum KaalEngine {

    // MARK: - Weekday → day-part index (1-based from sunrise)
    // Weekday uses Calendar component: 1 = Sunday … 7 = Saturday

    private static let rahuKaalPart: [Int: Int] = [
        1: 8,  // Sun
        2: 2,  // Mon
        3: 7,  // Tue
        4: 5,  // Wed
        5: 6,  // Thu
        6: 4,  // Fri
        7: 3   // Sat
    ]

    private static let yamagandamPart: [Int: Int] = [
        1: 4,  // Sun
        2: 3,  // Mon
        3: 2,  // Tue
        4: 7,  // Wed
        5: 1,  // Thu
        6: 6,  // Fri
        7: 5   // Sat
    ]

    private static let gulikaPart: [Int: Int] = [
        1: 6,  // Sun
        2: 5,  // Mon
        3: 4,  // Tue
        4: 3,  // Wed
        5: 2,  // Thu
        6: 1,  // Fri
        7: 7   // Sat
    ]

    // MARK: - Public API

    /// Compute Rahu Kaal, Yamagandam, and Gulika for the given day.
    /// - Parameters:
    ///   - date:    Any moment within the target local day (used for weekday only).
    ///   - sunrise: Sunrise time for that day (from SunCalculator / ChoghadiyaEngine).
    ///   - sunset:  Sunset time for that day.
    ///   - timeZone: Location timezone; defaults to device timezone.
    public static func compute(date: Date,
                               sunrise: Date,
                               sunset: Date,
                               timeZone: TimeZone = .current) -> DayKaal {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = timeZone
        let weekday = cal.component(.weekday, from: date)

        // Guard polar conditions where sunrise == sunset (same fix as ChoghadiyaEngine).
        let dayDuration = sunset.timeIntervalSince(sunrise)
        let partDuration = (dayDuration > 0 ? dayDuration : 43200.0) / 8.0

        func period(kind: KaalKind, partIndex: Int) -> KaalPeriod {
            let offset = Double(partIndex - 1) * partDuration
            let s = sunrise.addingTimeInterval(offset)
            let e = s.addingTimeInterval(partDuration)
            return KaalPeriod(kind: kind, start: s, end: e)
        }

        return DayKaal(
            rahuKaal:   period(kind: .rahuKaal,   partIndex: rahuKaalPart[weekday]   ?? 8),
            yamagandam: period(kind: .yamagandam, partIndex: yamagandamPart[weekday] ?? 4),
            gulika:     period(kind: .gulika,     partIndex: gulikaPart[weekday]     ?? 6)
        )
    }
}
