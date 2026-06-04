//
//  ChoghadiyaRules.swift
//  Core
//
//  Static lookup: which Choghadiya starts the day, per weekday.
//

import Foundation

public enum ChoghadiyaRules {

    /// First DAY Choghadiya by weekday (1 = Sunday … 7 = Saturday in Calendar.current).
    /// Source: Drik Panchang / classical hora system.
    public static let dayStart: [Int: Choghadiya] = [
        1: .udveg,  // Sun
        2: .amrit,  // Mon
        3: .rog,    // Tue
        4: .labh,   // Wed
        5: .shubh,  // Thu
        6: .chal,   // Fri
        7: .kaal    // Sat
    ]

    /// First NIGHT Choghadiya by weekday.
    public static let nightStart: [Int: Choghadiya] = [
        1: .shubh,  // Sun night
        2: .chal,   // Mon night
        3: .kaal,   // Tue night
        4: .udveg,  // Wed night
        5: .amrit,  // Thu night
        6: .rog,    // Fri night
        7: .labh    // Sat night
    ]

    /// Return 8 sequential daytime Choghadiya names starting from `first`.
    public static func daySequence(startingFrom first: Choghadiya) -> [Choghadiya] {
        sequence(startingFrom: first, cycle: choghadiyaDayCycle)
    }

    /// Return 8 sequential nighttime Choghadiya names starting from `first`.
    public static func nightSequence(startingFrom first: Choghadiya) -> [Choghadiya] {
        sequence(startingFrom: first, cycle: choghadiyaNightCycle)
    }

    private static func sequence(startingFrom first: Choghadiya, cycle: [Choghadiya]) -> [Choghadiya] {
        guard let startIndex = cycle.firstIndex(of: first) else {
            return (0..<8).map { cycle[$0 % cycle.count] }
        }
        var result: [Choghadiya] = []
        for i in 0..<8 {
            result.append(cycle[(startIndex + i) % cycle.count])
        }
        return result
    }
}
