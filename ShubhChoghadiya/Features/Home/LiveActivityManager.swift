//
//  LiveActivityManager.swift
//
//  Singleton that owns the single Choghadiya Live Activity.
//
//  Usage (from HomeView or any MainActor context):
//    LiveActivityManager.shared.start(slot: current, next: next)   // first load
//    LiveActivityManager.shared.update(slot: current, next: next)  // slot changed
//    LiveActivityManager.shared.end()                              // manual stop
//
//  Requirements:
//    • iOS 16.2+  (ActivityKit)
//    • NSSupportsLiveActivities = YES  in the app target's Info.plist
//

import ActivityKit
import Foundation

@MainActor
final class LiveActivityManager {

    // MARK: - Singleton

    static let shared = LiveActivityManager()
    private init() {}

    // MARK: - State

    private var activity: Activity<ChoghadiyaActivityAttributes>?

    // MARK: - Public API

    /// Start a brand-new Live Activity for `slot`.
    /// Any previously running activity is terminated first.
    func start(slot: ChoghadiyaSlot, next: ChoghadiyaSlot?) {
        guard #available(iOS 16.2, *) else { return }
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }

        // Kill leftovers from a previous session
        stopAll()

        let content = ActivityContent(
            state:     makeState(slot: slot, next: next),
            staleDate: slot.end   // system dims the island after the slot expires
        )

        do {
            activity = try Activity.request(
                attributes: ChoghadiyaActivityAttributes(startDate: Date()),
                content:    content,
                pushType:   nil
            )
        } catch {
            // Live Activities can be capped (max 15 per hour) or disabled by the user.
            // Fail silently — the app works fine without the island.
        }
    }

    /// Update the running activity with a new slot.
    /// Automatically calls `start` when no activity is currently running.
    func update(slot: ChoghadiyaSlot, next: ChoghadiyaSlot?) {
        guard #available(iOS 16.2, *) else { return }

        guard let existing = activity else {
            start(slot: slot, next: next)
            return
        }

        let content = ActivityContent(
            state:     makeState(slot: slot, next: next),
            staleDate: slot.end
        )
        Task { await existing.update(content) }
    }

    /// Immediately end and remove the Live Activity.
    func end() {
        guard #available(iOS 16.2, *) else { return }
        stopAll()
    }

    // MARK: - Helpers

    private func makeState(slot: ChoghadiyaSlot, next: ChoghadiyaSlot?)
        -> ChoghadiyaActivityAttributes.ContentState
    {
        ChoghadiyaActivityAttributes.ContentState(
            slotName:  slot.name,
            slotEnd:   slot.end,
            isDay:     slot.isDay,
            nextName:  next?.name,
            nextStart: next?.start
        )
    }

    private func stopAll() {
        guard #available(iOS 16.2, *) else { return }
        Task {
            for a in Activity<ChoghadiyaActivityAttributes>.activities {
                await a.end(nil, dismissalPolicy: .immediate)
            }
            activity = nil
        }
    }
}
