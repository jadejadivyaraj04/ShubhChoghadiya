//
//  PanchangCard.swift
//

import SwiftUI

struct PanchangCard: View {
    let panchang: PanchangDay

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {

            // Header
            Label(NSLocalizedString("panchang.title", comment: ""),
                  systemImage: "moon.stars.fill")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.indigo)

            HStack(alignment: .top, spacing: 0) {
                PanchangColumn(
                    icon:     "moon.fill",
                    label:    NSLocalizedString("panchang.tithi", comment: ""),
                    value:    panchang.tithi.localizedName,
                    badge:    panchang.tithi.paksha.localizedName,
                    badgeColor: panchang.tithi.paksha == .shukla ? .indigo : .purple,
                    end:      panchang.tithi.end,
                    color:    .indigo
                )

                Divider()
                    .padding(.vertical, 4)

                PanchangColumn(
                    icon:     "star.fill",
                    label:    NSLocalizedString("panchang.nakshatra", comment: ""),
                    value:    panchang.nakshatra.localizedName,
                    badge:    nil,
                    badgeColor: .purple,
                    end:      panchang.nakshatra.end,
                    color:    .purple
                )
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .strokeBorder(.indigo.opacity(0.2), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.05), radius: 20, x: 0, y: 10)
    }
}

// MARK: - Column

private struct PanchangColumn: View {
    let icon: String
    let label: String
    let value: String
    let badge: String?
    let badgeColor: Color
    let end: Date?
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            // Label row
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(color)
                Text(label)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .textCase(.uppercase)
                    .tracking(0.3)
            }

            // Primary value
            Text(value)
                .font(.system(.headline, design: .rounded).weight(.bold))
                .foregroundStyle(.primary)
                .lineLimit(2)
                .minimumScaleFactor(0.8)

            // Paksha badge (tithi only)
            if let badge {
                Text(badge)
                    .font(.caption2.weight(.medium))
                    .foregroundStyle(badgeColor)
                    .padding(.horizontal, 7)
                    .padding(.vertical, 3)
                    .background(badgeColor.opacity(0.1), in: Capsule())
            }

            // End time
            if let end {
                HStack(spacing: 3) {
                    Image(systemName: "clock")
                        .font(.system(size: 9))
                    Text(NSLocalizedString("panchang.ends", comment: ""))
                        .font(.caption2)
                    Text(end, style: .time)
                        .font(.caption2.monospacedDigit())
                }
                .foregroundStyle(.tertiary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 4)
    }
}
