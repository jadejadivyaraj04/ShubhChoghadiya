//
//  ChoghadiyaWidgetIntent.swift
//  ChoghadiyaWidget
//
//  #8 — Configurable Widget
//  AppIntent that powers the home-screen widget's configuration sheet.
//  Users can toggle Kaal periods and the next-slot list from the widget's
//  edit mode (long-press → "Edit Widget").
//

import AppIntents
import WidgetKit

struct ChoghadiyaWidgetIntent: AppIntent, WidgetConfigurationIntent {
    static let title: LocalizedStringResource = "Choghadiya Options"
    static let description = IntentDescription("Choose what to show on the Choghadiya widget.")

    /// Whether to show the Kaal period banner / badge.
    @Parameter(title: "Show Kaal Periods", default: true)
    var showKaal: Bool

    /// Whether to show the upcoming-slot list / next slot row.
    @Parameter(title: "Show Next Slots", default: true)
    var showNextSlots: Bool

    init() {}

    init(showKaal: Bool, showNextSlots: Bool) {
        self.showKaal      = showKaal
        self.showNextSlots = showNextSlots
    }
}
