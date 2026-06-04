//
//  ChoghadiyaEngine.swift
//  Core
//
//  Main calculator: given date + lat/lon → full DayChoghadiya.
//

import Foundation

public enum ChoghadiyaEngine {

    /// Compute full day of Choghadiya for a given local date and location.
    public static func compute(date: Date,
                               latitude: Double,
                               longitude: Double,
                               timeZone: TimeZone = .current) -> DayChoghadiya {

        let today = SunCalculator.sunTimes(date: date,
                                           latitude: latitude,
                                           longitude: longitude,
                                           timeZone: timeZone)
        var nextDayCal = Calendar(identifier: .gregorian)
        nextDayCal.timeZone = timeZone
        let nextDay = nextDayCal.date(byAdding: .day, value: 1, to: date) ?? date
        let tomorrow = SunCalculator.sunTimes(date: nextDay,
                                              latitude: latitude,
                                              longitude: longitude,
                                              timeZone: timeZone)

        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = timeZone
        let weekday = cal.component(.weekday, from: date)  // 1=Sun…7=Sat

        let dayStart  = ChoghadiyaRules.dayStart[weekday]  ?? .udveg
        let nightStart = ChoghadiyaRules.nightStart[weekday] ?? .shubh

        let daySeq   = ChoghadiyaRules.daySequence(startingFrom: dayStart)
        let nightSeq = ChoghadiyaRules.nightSequence(startingFrom: nightStart)

        // Use a 12 h fallback for polar conditions where sunrise == sunset (omega clamped to 0 or π).
        let dayDuration = today.sunset.timeIntervalSince(today.sunrise)
        let nightDuration = tomorrow.sunrise.timeIntervalSince(today.sunset)
        let daySlotDuration = (dayDuration > 0 ? dayDuration : 43200.0) / 8.0
        let nightSlotDuration = (nightDuration > 0 ? nightDuration : 43200.0) / 8.0

        var daySlots: [ChoghadiyaSlot] = []
        for i in 0..<8 {
            let s = today.sunrise.addingTimeInterval(daySlotDuration * Double(i))
            let e = today.sunrise.addingTimeInterval(daySlotDuration * Double(i + 1))
            daySlots.append(ChoghadiyaSlot(name: daySeq[i], start: s, end: e, isDay: true))
        }

        var nightSlots: [ChoghadiyaSlot] = []
        for i in 0..<8 {
            let s = today.sunset.addingTimeInterval(nightSlotDuration * Double(i))
            let e = today.sunset.addingTimeInterval(nightSlotDuration * Double(i + 1))
            nightSlots.append(ChoghadiyaSlot(name: nightSeq[i], start: s, end: e, isDay: false))
        }

        return DayChoghadiya(
            date: date,
            sunrise: today.sunrise,
            sunset: today.sunset,
            nextSunrise: tomorrow.sunrise,
            daySlots: daySlots,
            nightSlots: nightSlots,
            latitude: latitude,
            longitude: longitude
        )
    }

    /// Resolves the correct Choghadiya day containing the given timestamp.
    /// If the timestamp is before the local sunrise of its calendar day, it falls back to the previous day.
    public static func computeDay(for timestamp: Date,
                                  latitude: Double,
                                  longitude: Double,
                                  timeZone: TimeZone = .current) -> DayChoghadiya {
        let dayOfTimestamp = compute(date: timestamp, latitude: latitude, longitude: longitude, timeZone: timeZone)
        if timestamp < dayOfTimestamp.sunrise {
            var prevCal = Calendar(identifier: .gregorian)
            prevCal.timeZone = timeZone
            let previousDate = prevCal.date(byAdding: .day, value: -1, to: timestamp) ?? timestamp
            return compute(date: previousDate, latitude: latitude, longitude: longitude, timeZone: timeZone)
        }
        return dayOfTimestamp
    }
}
