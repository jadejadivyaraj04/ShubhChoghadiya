//
//  WatchTimelineProvider.swift
//

import WidgetKit
import Foundation

struct WatchEntry: TimelineEntry {
    let date: Date
    let current: ChoghadiyaSlot
    let next: ChoghadiyaSlot?
    let progress: Double    // elapsed fraction of current slot (0…1)
}

struct WatchTimelineProvider: TimelineProvider {

    func placeholder(in context: Context) -> WatchEntry {
        entry(for: Date())
    }

    func getSnapshot(in context: Context, completion: @escaping (WatchEntry) -> Void) {
        completion(entry(for: Date()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<WatchEntry>) -> Void) {
        let now = Date()
        let day = computeDay(date: now)
        let upcoming = day.allSlots.filter { $0.end > now }.prefix(8)

        var entries: [WatchEntry] = [entry(for: now, day: day)]
        for slot in upcoming {
            entries.append(entry(for: slot.start, day: day))
        }

        let refresh = day.nextSlot(after: now)?.start ?? now.addingTimeInterval(3600)
        completion(Timeline(entries: entries, policy: .after(refresh)))
    }

    // MARK: - Helpers

    private func computeDay(date: Date) -> DayChoghadiya {
        let d = AppGroup.defaults
        let lat = d.object(forKey: "loc.lat") as? Double ?? 23.0225
        let lon = d.object(forKey: "loc.lon") as? Double ?? 72.5714
        return ChoghadiyaEngine.computeDay(for: date, latitude: lat, longitude: lon)
    }

    private func entry(for date: Date, day: DayChoghadiya? = nil) -> WatchEntry {
        let d = day ?? computeDay(date: date)
        let fallback = ChoghadiyaSlot(name: .chal, start: date,
                                      end: date.addingTimeInterval(3600), isDay: true)
        let slot = d.currentSlot(at: date) ?? d.allSlots.first ?? fallback
        let elapsed = date.timeIntervalSince(slot.start)
        let progress = slot.duration > 0 ? max(0, min(1, elapsed / slot.duration)) : 0
        return WatchEntry(date: date, current: slot,
                          next: d.nextSlot(after: date), progress: progress)
    }
}
