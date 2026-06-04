//
//  WatchComplicationViews.swift
//

import SwiftUI
import WidgetKit

// MARK: - Router

struct WatchComplicationView: View {
    @Environment(\.widgetFamily) var family
    let entry: WatchEntry

    var body: some View {
        switch family {
        case .accessoryCircular:    CircularView(entry: entry)
        case .accessoryRectangular: RectangularView(entry: entry)
        case .accessoryCorner:      CornerView(entry: entry)
        case .accessoryInline:      InlineView(entry: entry)
        default:                    CircularView(entry: entry)
        }
    }
}

// MARK: - Circular  (gauge ring with muhurat name + live countdown arc)

private struct CircularView: View {
    let entry: WatchEntry

    var body: some View {
        Gauge(value: entry.progress, in: 0...1) {
            Text(String(entry.current.name.localizedName.prefix(4)))
                .font(.system(.caption2, design: .rounded).weight(.bold))
                .foregroundStyle(color)
        } currentValueLabel: {
            Text(timerInterval: entry.current.start...entry.current.end, countsDown: true)
                .font(.system(.caption2, design: .monospaced))
        }
        .gaugeStyle(.accessoryCircular)
        .tint(color)
    }

    private var color: Color { watchColor(entry.current.name.quality) }
}

// MARK: - Rectangular  (name + live countdown + next slot)

private struct RectangularView: View {
    let entry: WatchEntry

    var body: some View {
        HStack(spacing: 8) {
            RoundedRectangle(cornerRadius: 2)
                .fill(color)
                .frame(width: 3)

            VStack(alignment: .leading, spacing: 2) {
                Text(entry.current.name.localizedName)
                    .font(.headline.weight(.bold))
                    .foregroundStyle(color)
                    .lineLimit(1)
                if let next = entry.next {
                    Label {
                        Text(next.name.localizedName)
                            .foregroundStyle(.secondary)
                    } icon: {
                        Image(systemName: "arrow.right")
                            .font(.caption2)
                            .foregroundStyle(.tertiary)
                    }
                    .font(.caption2)
                    .lineLimit(1)
                }
            }

            Spacer(minLength: 0)

            Text(timerInterval: entry.current.start...entry.current.end, countsDown: true)
                .font(.system(.callout, design: .monospaced).weight(.semibold))
                .monospacedDigit()
                .foregroundStyle(.primary)
        }
        .containerBackground(for: .widget) { Color.clear }
    }

    private var color: Color { watchColor(entry.current.name.quality) }
}

// MARK: - Corner  (icon in corner + muhurat name label)

private struct CornerView: View {
    let entry: WatchEntry

    var body: some View {
        ZStack {
            AccessoryWidgetBackground()
            Image(systemName: qualityImage)
                .font(.body.weight(.semibold))
                .foregroundStyle(color)
        }
        .widgetLabel {
            Text(entry.current.name.localizedName)
                .foregroundStyle(color)
        }
    }

    private var color: Color { watchColor(entry.current.name.quality) }

    private var qualityImage: String {
        switch entry.current.name.quality {
        case .good:    return "checkmark.seal.fill"
        case .neutral: return "minus.circle.fill"
        case .bad:     return "xmark.octagon.fill"
        }
    }
}

// MARK: - Inline  (single-line: "● Amrit · 45m")

private struct InlineView: View {
    let entry: WatchEntry

    var body: some View {
        // ViewThatFits picks the longer version when there's room
        ViewThatFits {
            HStack(spacing: 4) {
                Image(systemName: "circle.fill")
                    .font(.system(size: 6))
                    .foregroundStyle(color)
                Text(entry.current.name.localizedName)
                    .fontWeight(.semibold)
                Text("·").foregroundStyle(.secondary)
                Text(timerInterval: entry.current.start...entry.current.end, countsDown: true)
                    .monospacedDigit()
            }
            HStack(spacing: 3) {
                Text(entry.current.name.localizedName).fontWeight(.semibold)
                Text(timerInterval: entry.current.start...entry.current.end, countsDown: true)
                    .monospacedDigit()
            }
        }
    }

    private var color: Color { watchColor(entry.current.name.quality) }
}
