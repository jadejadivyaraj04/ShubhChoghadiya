//
//  SunriseSunsetLockView.swift
//
//  Two lock screen widget variants:
//    • SunriseSunsetLockView     — accessoryRectangular (sunrise + sunset rows)
//    • SunriseSunsetInlineView   — accessoryInline (single-line "🌅 6:12  🌇 7:45")
//

import SwiftUI
import WidgetKit

// MARK: - Rectangular

struct SunriseSunsetLockView: View {
    let entry: ChoghadiyaEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {

            // Sunrise row
            HStack(spacing: 8) {
                Image(systemName: "sunrise.fill")
                    .font(.system(size: 13))
                    .foregroundStyle(.orange)
                    .widgetAccentable()
                    .frame(width: 18)

                VStack(alignment: .leading, spacing: 0) {
                    Text("Sunrise")
                        .font(.system(size: 8, weight: .semibold))
                        .foregroundStyle(.secondary)
                    Text(entry.day.sunrise, style: .time)
                        .font(.system(size: 14, weight: .bold).monospacedDigit())
                        .foregroundStyle(.primary)
                        .widgetAccentable()
                }
            }

            // Sunset row
            HStack(spacing: 8) {
                Image(systemName: "sunset.fill")
                    .font(.system(size: 13))
                    .foregroundStyle(.indigo)
                    .widgetAccentable()
                    .frame(width: 18)

                VStack(alignment: .leading, spacing: 0) {
                    Text("Sunset")
                        .font(.system(size: 8, weight: .semibold))
                        .foregroundStyle(.secondary)
                    Text(entry.day.sunset, style: .time)
                        .font(.system(size: 14, weight: .bold).monospacedDigit())
                        .foregroundStyle(.primary)
                        .widgetAccentable()
                }
            }
        }
    }
}

// MARK: - Inline

struct SunriseSunsetInlineView: View {
    let entry: ChoghadiyaEntry

    var body: some View {
        Label {
            Text(
                "\(entry.day.sunrise.formatted(date: .omitted, time: .shortened))  ·  \(entry.day.sunset.formatted(date: .omitted, time: .shortened))"
            )
            .widgetAccentable()
        } icon: {
            Image(systemName: "sun.horizon.fill")
                .widgetAccentable()
        }
    }
}
