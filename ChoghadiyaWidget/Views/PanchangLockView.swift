//
//  PanchangLockView.swift
//  ChoghadiyaWidget
//
//  #5 — Tithi / Nakshatra lock-screen widget.
//  Supports .accessoryRectangular (two-column Tithi + Nakshatra) and
//  .accessoryInline (single text line: "Dvitiya · Rohini").
//

import SwiftUI
import WidgetKit

struct PanchangLockView: View {
    let entry: ChoghadiyaEntry
    @Environment(\.widgetFamily) private var family

    var body: some View {
        switch family {
        case .accessoryRectangular: rectangularView
        default:                    inlineView
        }
    }

    // MARK: - Rectangular — two columns

    private var rectangularView: some View {
        Group {
            if let p = entry.panchang {
                VStack(alignment: .leading, spacing: 4) {
                    // Header
                    Label("panchang.title", systemImage: "moon.stars.fill")
                        .font(.system(size: 9, weight: .semibold))
                        .foregroundStyle(.secondary)
                        .textCase(.uppercase)
                        .widgetAccentable()   // #7

                    HStack(spacing: 0) {
                        // Tithi column
                        VStack(alignment: .leading, spacing: 2) {
                            Text(p.tithi.localizedName)
                                .font(.caption.weight(.bold))
                                .foregroundStyle(.primary)
                                .widgetAccentable()
                                .lineLimit(1)
                                .minimumScaleFactor(0.8)

                            Text(p.tithi.paksha.localizedName)
                                .font(.system(size: 9))
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)

                        // Nakshatra column
                        VStack(alignment: .leading, spacing: 2) {
                            Text(p.nakshatra.localizedName)
                                .font(.caption.weight(.bold))
                                .foregroundStyle(.primary)
                                .widgetAccentable()
                                .lineLimit(1)
                                .minimumScaleFactor(0.8)

                            if let end = p.nakshatra.end {
                                HStack(spacing: 2) {
                                    Image(systemName: "clock")
                                        .font(.system(size: 8))
                                    Text(end, style: .time)
                                        .font(.system(size: 9).monospacedDigit())
                                }
                                .foregroundStyle(.secondary)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            } else {
                // Fallback when panchang isn't available
                Label("Panchang", systemImage: "moon.stars.fill")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }

    // MARK: - Inline — single line

    private var inlineView: some View {
        Group {
            if let p = entry.panchang {
                Label {
                    Text("\(p.tithi.localizedName)  ·  \(p.nakshatra.localizedName)")
                        .widgetAccentable()   // #7
                } icon: {
                    Image(systemName: "moon.stars.fill")
                        .widgetAccentable()
                }
            } else {
                Text("Panchang")
                    .foregroundStyle(.secondary)
            }
        }
    }
}
