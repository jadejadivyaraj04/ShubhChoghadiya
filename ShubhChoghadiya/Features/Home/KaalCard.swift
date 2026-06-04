//
//  KaalCard.swift
//

import SwiftUI

/// Card displaying Rahu Kaal, Yamagandam, and Gulika for the day.
struct KaalCard: View {
    let kaal: DayKaal
    let now: Date

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {

            // Header
            Label(NSLocalizedString("kaal.title", comment: ""),
                  systemImage: "exclamationmark.triangle.fill")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.orange)

            VStack(spacing: 0) {
                ForEach(kaal.all) { period in
                    KaalRow(period: period, now: now)
                    if period.kind != kaal.all.last?.kind {
                        Divider().padding(.leading, 22)
                    }
                }
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.ultraThinMaterial,
                    in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .strokeBorder(.orange.opacity(0.25), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.05), radius: 20, x: 0, y: 10)
    }
}

// MARK: - Row

private struct KaalRow: View {
    let period: KaalPeriod
    let now: Date

    private var isActive: Bool { period.contains(now) }
    private var isPast:   Bool { now >= period.end }

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: period.kind.systemImage)
                .font(.caption)
                .foregroundStyle(isPast ? .secondary : period.kind.color)
                .frame(width: 16)

            Text(period.kind.localizedName)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(isPast ? .secondary : .primary)

            Spacer()

            if isActive {
                // Live countdown while active
                HStack(spacing: 4) {
                    Text(NSLocalizedString("kaal.active", comment: ""))
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .background(period.kind.color, in: Capsule())

                    Text(timerInterval: period.start...period.end, countsDown: true)
                        .font(.caption.monospacedDigit().weight(.medium))
                        .foregroundStyle(period.kind.color)
                        .frame(maxWidth: 60, alignment: .trailing)
                }
            } else {
                Text(timeRangeText)
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 10)
        .opacity(isPast ? 0.55 : 1.0)
    }

    private var timeRangeText: String {
        let fmt = DateFormatter()
        fmt.timeStyle = .short
        fmt.dateStyle = .none
        return "\(fmt.string(from: period.start)) – \(fmt.string(from: period.end))"
    }
}
