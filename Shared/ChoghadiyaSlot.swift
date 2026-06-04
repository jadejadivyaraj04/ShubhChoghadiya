//
//  ChoghadiyaSlot.swift
//  Core
//

import Foundation

/// One Choghadiya slot — start time, end time, type.
public struct ChoghadiyaSlot: Identifiable, Codable, Hashable {
    public let id: UUID
    public let name: Choghadiya
    public let start: Date
    public let end: Date
    public let isDay: Bool      // true = day Choghadiya, false = night

    public init(name: Choghadiya, start: Date, end: Date, isDay: Bool) {
        self.id = UUID()
        self.name = name
        self.start = start
        self.end = end
        self.isDay = isDay
    }

    public func contains(_ date: Date) -> Bool {
        date >= start && date < end
    }

    public var duration: TimeInterval { end.timeIntervalSince(start) }
}
