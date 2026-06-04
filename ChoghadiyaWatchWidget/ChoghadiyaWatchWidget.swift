//
//  ChoghadiyaWatchWidget.swift
//

import WidgetKit
import SwiftUI

struct ChoghadiyaWatchWidget: Widget {
    let kind = "ChoghadiyaWatchWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: WatchTimelineProvider()) { entry in
            WatchComplicationView(entry: entry)
                .containerBackground(for: .widget) { Color.clear }
        }
        .configurationDisplayName("Choghadiya")
        .description("Current muhurat at a glance.")
        .supportedFamilies([
            .accessoryCircular,
            .accessoryRectangular,
            .accessoryCorner,
            .accessoryInline
        ])
    }
}
