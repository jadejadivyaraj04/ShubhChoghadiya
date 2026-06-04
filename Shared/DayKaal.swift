//
//  DayKaal.swift
//  Shared
//

import Foundation

/// All three inauspicious periods for a single day.
public struct DayKaal: Codable {
    public let rahuKaal:   KaalPeriod
    public let yamagandam: KaalPeriod
    public let gulika:     KaalPeriod

    public var all: [KaalPeriod] { [rahuKaal, yamagandam, gulika] }

    /// Returns whichever period is active at `date`, or nil if none is.
    public func activeKaal(at date: Date = Date()) -> KaalPeriod? {
        all.first { $0.contains(date) }
    }

    /// Next period that hasn't started yet relative to `date`.
    public func nextKaal(after date: Date = Date()) -> KaalPeriod? {
        all.filter { $0.start > date }.min { $0.start < $1.start }
    }
}
