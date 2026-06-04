//
//  ChoghadiyaWidget.swift
//  ChoghadiyaWidget
//
//  Three widget configurations:
//    • HomeScreenWidget   — small / medium / large  (#8 AppIntentConfiguration)
//    • LockScreenWidget   — accessory circular / rectangular / inline
//    • PanchangLockWidget — accessory rectangular / inline  (#5)
//
//  #6  Deep links — every widget gets a .widgetURL() so tapping opens the
//      right destination in the app.
//

import AppIntents
import WidgetKit
import SwiftUI

// MARK: - Home Screen Widget  (#8 configurable via AppIntentConfiguration)

struct HomeScreenWidget: Widget {
    let kind = "ChoghadiyaHomeWidget"

    var body: some WidgetConfiguration {
        AppIntentConfiguration(
            kind:     kind,
            intent:   ChoghadiyaWidgetIntent.self,
            provider: ChoghadiyaIntentTimelineProvider()
        ) { entry in
            HomeWidgetEntryView(entry: entry)
                .containerBackground(for: .widget) {
                    LinearGradient(
                        colors: entry.current.isDay
                            ? [Color("AccentSaffron").opacity(0.3), Color("BackgroundPrimary")]
                            : [Color.blue.opacity(0.3),             Color("BackgroundPrimary")],
                        startPoint: .topLeading,
                        endPoint:   .bottomTrailing
                    )
                }
        }
        .configurationDisplayName("Choghadiya")
        .description("Current Choghadiya & countdown.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

struct HomeWidgetEntryView: View {
    @Environment(\.widgetFamily) var family
    let entry: ChoghadiyaEntry

    var body: some View {
        Group {
            switch family {
            case .systemSmall:  SmallWidgetView(entry: entry)
            case .systemMedium: MediumWidgetView(entry: entry)
            case .systemLarge:  LargeWidgetView(entry: entry)
            default:            SmallWidgetView(entry: entry)
            }
        }
        // #6 — large widget opens day list; others open home
        .widgetURL(family == .systemLarge
                   ? URL(string: "shubhchoghadiya://daylist")!
                   : URL(string: "shubhchoghadiya://home")!)
    }
}

// MARK: - Lock Screen Widget

struct LockScreenWidget: Widget {
    let kind = "ChoghadiyaLockWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: ChoghadiyaTimelineProvider()) { entry in
            LockWidgetEntryView(entry: entry)
                .containerBackground(for: .widget) { Color.clear }
                // #6 — all lock-screen taps open home
                .widgetURL(URL(string: "shubhchoghadiya://home")!)
        }
        .configurationDisplayName("Choghadiya Lock")
        .description("Choghadiya on your lock screen.")
        .supportedFamilies([.accessoryRectangular, .accessoryInline])
    }
}

struct LockWidgetEntryView: View {
    @Environment(\.widgetFamily) var family
    let entry: ChoghadiyaEntry

    var body: some View {
        switch family {
        case .accessoryRectangular: LockRectangularView(entry: entry)
        case .accessoryInline:      LockInlineView(entry: entry)
        default:                    LockInlineView(entry: entry)
        }
    }
}

// MARK: - Day Progress Lock Widget

struct DayProgressLockWidget: Widget {
    let kind = "ChoghadiyaDayProgressWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: ChoghadiyaTimelineProvider()) { entry in
            DayProgressLockView(entry: entry)
                .containerBackground(for: .widget) { Color.clear }
                .widgetURL(URL(string: "shubhchoghadiya://home")!)
        }
        .configurationDisplayName("Day Progress")
        .description("Remaining auspicious slots today.")
        .supportedFamilies([.accessoryRectangular])
    }
}

// MARK: - Sunrise & Sunset Lock Widget

struct SunriseSunsetLockWidget: Widget {
    let kind = "ChoghadiyaSunriseSunsetWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: ChoghadiyaTimelineProvider()) { entry in
            SunriseSunsetWidgetEntryView(entry: entry)
                .containerBackground(for: .widget) { Color.clear }
                .widgetURL(URL(string: "shubhchoghadiya://home")!)
        }
        .configurationDisplayName("Sunrise & Sunset")
        .description("Today's sunrise and sunset times.")
        .supportedFamilies([.accessoryRectangular, .accessoryInline])
    }
}

struct SunriseSunsetWidgetEntryView: View {
    @Environment(\.widgetFamily) var family
    let entry: ChoghadiyaEntry

    var body: some View {
        switch family {
        case .accessoryInline: SunriseSunsetInlineView(entry: entry)
        default:               SunriseSunsetLockView(entry: entry)
        }
    }
}

// MARK: - Panchang Lock Screen Widget  (#5)

struct PanchangLockWidget: Widget {
    let kind = "ChoghadiyaPanchangWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: ChoghadiyaTimelineProvider()) { entry in
            PanchangLockView(entry: entry)
                .containerBackground(for: .widget) { Color.clear }
                // #6
                .widgetURL(URL(string: "shubhchoghadiya://home")!)
        }
        .configurationDisplayName("Panchang")
        .description("Today's Tithi & Nakshatra.")
        .supportedFamilies([.accessoryRectangular, .accessoryInline])
    }
}
