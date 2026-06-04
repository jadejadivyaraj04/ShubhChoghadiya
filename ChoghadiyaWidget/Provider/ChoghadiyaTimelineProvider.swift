//
//  ChoghadiyaTimelineProvider.swift
//  ChoghadiyaWidget
//
//  Contains:
//    • ChoghadiyaEntry          — timeline entry (now carries panchang + intent flags)
//    • ChoghadiyaTimelineProvider      — static provider for lock screen / panchang widgets
//    • ChoghadiyaIntentTimelineProvider — AppIntent-based provider for configurable home widget
//    • ProviderCore             — shared computation helpers
//

import WidgetKit
import AppIntents
import Foundation

// MARK: - Timeline Entry

struct ChoghadiyaEntry: TimelineEntry {
    let date: Date
    let day: DayChoghadiya
    let current: ChoghadiyaSlot
    let next: ChoghadiyaSlot?
    let kaal: DayKaal
    /// Tithi + Nakshatra for today (nil if computation fails).
    let panchang: PanchangDay?
    /// Intent-driven — always true in the static/lock-screen provider.
    let showKaal: Bool
    let showNextSlots: Bool

    // #1 — Smart Stack Relevance
    // Auspicious slots (Amrit/Shubh/Labh) float to the top of Smart Stack.
    // Inauspicious ones stay buried.
    var relevance: TimelineEntryRelevance? {
        let score: Float
        switch current.name.quality {
        case .good:    score = 1.0
        case .neutral: score = 0.5
        case .bad:     score = 0.1
        }
        return TimelineEntryRelevance(
            score:    score,
            duration: current.end.timeIntervalSince(date)
        )
    }
}

// MARK: - Static provider  (lock-screen + panchang lock widget)

struct ChoghadiyaTimelineProvider: TimelineProvider {

    func placeholder(in context: Context) -> ChoghadiyaEntry {
        ProviderCore.makeEntry(for: Date(), day: nil, showKaal: true, showNextSlots: true)
    }

    func getSnapshot(in context: Context, completion: @escaping (ChoghadiyaEntry) -> Void) {
        completion(ProviderCore.makeEntry(for: Date(), day: nil, showKaal: true, showNextSlots: true))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<ChoghadiyaEntry>) -> Void) {
        let now = Date()
        let day = ProviderCore.computeDay(date: now)
        let upcoming = day.allSlots.filter { $0.end > now }.prefix(8)

        var entries: [ChoghadiyaEntry] = [
            ProviderCore.makeEntry(for: now, day: day, showKaal: true, showNextSlots: true)
        ]
        for slot in upcoming {
            entries.append(ProviderCore.makeEntry(for: slot.start, day: day, showKaal: true, showNextSlots: true))
        }
        let refreshDate = day.nextSlot(after: now)?.start ?? now.addingTimeInterval(3600)
        completion(Timeline(entries: entries, policy: .after(refreshDate)))
    }
}

// MARK: - Intent provider  (configurable home-screen widget — #8)

struct ChoghadiyaIntentTimelineProvider: AppIntentTimelineProvider {
    typealias Entry  = ChoghadiyaEntry
    typealias Intent = ChoghadiyaWidgetIntent

    func placeholder(in context: Context) -> ChoghadiyaEntry {
        ProviderCore.makeEntry(for: Date(), day: nil, showKaal: true, showNextSlots: true)
    }

    func snapshot(for configuration: ChoghadiyaWidgetIntent, in context: Context) async -> ChoghadiyaEntry {
        ProviderCore.makeEntry(
            for:           Date(),
            day:           nil,
            showKaal:      configuration.showKaal,
            showNextSlots: configuration.showNextSlots
        )
    }

    func timeline(for configuration: ChoghadiyaWidgetIntent, in context: Context) async -> Timeline<ChoghadiyaEntry> {
        let now = Date()
        let day = ProviderCore.computeDay(date: now)
        let upcoming = day.allSlots.filter { $0.end > now }.prefix(8)

        var entries: [ChoghadiyaEntry] = [
            ProviderCore.makeEntry(
                for: now, day: day,
                showKaal: configuration.showKaal,
                showNextSlots: configuration.showNextSlots
            )
        ]
        for slot in upcoming {
            entries.append(ProviderCore.makeEntry(
                for: slot.start, day: day,
                showKaal: configuration.showKaal,
                showNextSlots: configuration.showNextSlots
            ))
        }
        let refreshDate = day.nextSlot(after: now)?.start ?? now.addingTimeInterval(3600)
        return Timeline(entries: entries, policy: .after(refreshDate))
    }
}

// MARK: - Shared computation core

enum ProviderCore {

    static func computeDay(date: Date) -> DayChoghadiya {
        let d = AppGroup.defaults
        let lat = d.object(forKey: "loc.lat") as? Double ?? 23.0225
        let lon = d.object(forKey: "loc.lon") as? Double ?? 72.5714
        return ChoghadiyaEngine.computeDay(for: date, latitude: lat, longitude: lon)
    }

    static func makeEntry(
        for date: Date,
        day: DayChoghadiya?,
        showKaal: Bool,
        showNextSlots: Bool
    ) -> ChoghadiyaEntry {
        let d = day ?? computeDay(date: date)
        let kaal     = KaalEngine.compute(date: date, sunrise: d.sunrise, sunset: d.sunset)
        let panchang = PanchangEngine.compute(date: date)
        let current  = d.currentSlot(at: date)
                    ?? d.allSlots.first
                    ?? ChoghadiyaSlot(name: .chal, start: date,
                                      end: date.addingTimeInterval(3600), isDay: true)
        return ChoghadiyaEntry(
            date:          date,
            day:           d,
            current:       current,
            next:          d.nextSlot(after: date),
            kaal:          kaal,
            panchang:      panchang,
            showKaal:      showKaal,
            showNextSlots: showNextSlots
        )
    }
}
