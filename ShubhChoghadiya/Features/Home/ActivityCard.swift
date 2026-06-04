//
//  ActivityCard.swift
//

import SwiftUI

struct ActivityCard: View {
    let slot: ChoghadiyaSlot

    private var recs: (good: [ActivityItem], avoid: [ActivityItem]) {
        slot.name.recommendations
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {

            // Header
            HStack(spacing: 6) {
                Image(systemName: qualityIcon)
                    .font(.subheadline)
                    .foregroundStyle(slot.name.color)
                Text(headerText)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(slot.name.color)
            }

            // Good for
            if !recs.good.isEmpty {
                ChipRow(
                    label: NSLocalizedString("activity.good_for", comment: ""),
                    items: recs.good,
                    color: Color("GoodGreen")
                )
            }

            // Avoid
            if !recs.avoid.isEmpty {
                ChipRow(
                    label: NSLocalizedString("activity.avoid", comment: ""),
                    items: recs.avoid,
                    color: Color("BadRed")
                )
            }

            // Kaal has no good activities — add a brief note
            if slot.name.quality == .bad && recs.good.isEmpty {
                Text(NSLocalizedString("activity.bad_note", comment: ""))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .strokeBorder(slot.name.color.opacity(0.2), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.05), radius: 20, x: 0, y: 10)
    }

    private var qualityIcon: String {
        switch slot.name.quality {
        case .good:    return "checkmark.seal.fill"
        case .neutral: return "minus.circle.fill"
        case .bad:     return "xmark.octagon.fill"
        }
    }

    private var headerText: String {
        switch slot.name.quality {
        case .good:    return NSLocalizedString("activity.header.good",    comment: "")
        case .neutral: return NSLocalizedString("activity.header.neutral", comment: "")
        case .bad:     return NSLocalizedString("activity.header.bad",     comment: "")
        }
    }
}

// MARK: - Sub-views

private struct ChipRow: View {
    let label: String
    let items: [ActivityItem]
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
                .textCase(.uppercase)
                .tracking(0.5)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(items) { item in
                        ActivityChip(item: item, color: color)
                    }
                }
                .padding(.horizontal, 1)
            }
        }
    }
}

private struct ActivityChip: View {
    let item: ActivityItem
    let color: Color

    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: item.systemImage)
                .font(.caption2.weight(.semibold))
            Text(NSLocalizedString(item.nameKey, comment: ""))
                .font(.caption.weight(.medium))
        }
        .foregroundStyle(color)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(color.opacity(0.12), in: Capsule())
        .overlay(Capsule().strokeBorder(color.opacity(0.2), lineWidth: 0.5))
    }
}
