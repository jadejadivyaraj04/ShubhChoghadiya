//
//  ChoghadiyaActivityAttributes.swift
//  Shared
//
//  ActivityAttributes that define what the Dynamic Island / Lock Screen banner
//  shows for a running Choghadiya Live Activity.
//
//  Placed in Shared/ so both the app target (which starts & updates the
//  activity via ActivityKit) and the widget extension (which renders it)
//  compile the same type.
//

import ActivityKit
import Foundation

public struct ChoghadiyaActivityAttributes: ActivityAttributes {

    // MARK: - Dynamic state (updated as choghadiya slots change)

    public struct ContentState: Codable, Hashable {
        /// Current choghadiya type.
        public var slotName: Choghadiya
        /// When the current slot ends — drives live countdown timers.
        public var slotEnd: Date
        /// true = daytime choghadiya, false = night.
        public var isDay: Bool
        /// Next upcoming choghadiya (nil near end of day).
        public var nextName: Choghadiya?
        /// Start time of the next slot, shown in the expanded island.
        public var nextStart: Date?

        public init(
            slotName:  Choghadiya,
            slotEnd:   Date,
            isDay:     Bool,
            nextName:  Choghadiya? = nil,
            nextStart: Date?       = nil
        ) {
            self.slotName  = slotName
            self.slotEnd   = slotEnd
            self.isDay     = isDay
            self.nextName  = nextName
            self.nextStart = nextStart
        }
    }

    // MARK: - Static attributes (fixed for the lifetime of the activity)

    /// Calendar date the activity was started on (informational).
    public var startDate: Date

    public init(startDate: Date = Date()) {
        self.startDate = startDate
    }
}
