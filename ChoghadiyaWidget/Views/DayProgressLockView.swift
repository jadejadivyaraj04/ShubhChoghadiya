//
//  DayProgressLockView.swift
//
//  Lock screen rectangular widget — shows the count of remaining
//  Good / Neutral / Bad Choghadiya slots left in today's day.
//

import SwiftUI
import WidgetKit

struct DayProgressLockView: View {
    let entry: ChoghadiyaEntry

    // Slots that haven't started yet
    private var remaining: [ChoghadiyaSlot] {
        entry.day.allSlots.filter { $0.start > entry.date }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {

            // ── Header ────────────────────────────────────────────────────
            Label("Remaining Today", systemImage: "chart.bar.fill")
                .font(.system(size: 9, weight: .semibold))
                .foregroundStyle(.secondary)
                .lineLimit(1)

            // ── Quality counts ────────────────────────────────────────────
            HStack(spacing: 0) {

                qualityColumn(
                    count: remaining.filter { $0.name.quality == .good }.count,
                    icon:  "sun.max.fill",
                    color: .green
                )

                Rectangle()
                    .fill(Color.secondary.opacity(0.3))
                    .frame(width: 0.5, height: 24)

                qualityColumn(
                    count: remaining.filter { $0.name.quality == .neutral }.count,
                    icon:  "cloud.fill",
                    color: .yellow
                )

                Rectangle()
                    .fill(Color.secondary.opacity(0.3))
                    .frame(width: 0.5, height: 24)

                qualityColumn(
                    count: remaining.filter { $0.name.quality == .bad }.count,
                    icon:  "cloud.rain.fill",
                    color: .red
                )
            }
        }
    }

    // MARK: - Column helper

    @ViewBuilder
    private func qualityColumn(count: Int, icon: String, color: Color) -> some View {
        VStack(spacing: 2) {
            Image(systemName: icon)
                .font(.system(size: 9, weight: .semibold))
                .foregroundStyle(color)
                .widgetAccentable()

            Text("\(count)")
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .foregroundStyle(color)
                .widgetAccentable()
                .contentTransition(.numericText())
        }
        .frame(maxWidth: .infinity)
    }
}
