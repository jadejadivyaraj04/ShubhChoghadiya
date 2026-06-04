//
//  DayChoghadiya.swift
//  Core
//

import Foundation

/// Full day of Choghadiya — 8 day slots + 8 night slots.
public struct DayChoghadiya: Codable {
    public let date: Date
    public let sunrise: Date
    public let sunset: Date
    public let nextSunrise: Date
    public let daySlots: [ChoghadiyaSlot]    // 8 entries
    public let nightSlots: [ChoghadiyaSlot]  // 8 entries
    public let latitude: Double
    public let longitude: Double

    public var allSlots: [ChoghadiyaSlot] { daySlots + nightSlots }

    public func currentSlot(at date: Date = Date()) -> ChoghadiyaSlot? {
        allSlots.first { $0.contains(date) }
    }

    public func nextSlot(after date: Date = Date()) -> ChoghadiyaSlot? {
        allSlots.first { $0.start > date }
    }
}
