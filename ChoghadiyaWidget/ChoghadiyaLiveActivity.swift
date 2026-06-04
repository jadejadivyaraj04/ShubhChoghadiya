//
//  ChoghadiyaLiveActivity.swift
//  ChoghadiyaWidget
//
//  Registers the Live Activity and provides all Dynamic Island surfaces:
//    • Compact leading  — coloured quality dot
//    • Compact trailing — slot name in quality colour
//    • Minimal          — quality dot (when competing with another island)
//    • Expanded         — full card with icon, name, countdown & next slot
//    • Lock Screen / banner (non–Dynamic Island devices) — same rich card
//

import ActivityKit
import WidgetKit
import SwiftUI

// MARK: - Widget registration

struct ChoghadiyaLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: ChoghadiyaActivityAttributes.self) { context in
            // ── Lock Screen & notification banner ──────────────────────────
            LiveActivityBannerView(state: context.state)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .activityBackgroundTint(Color("BackgroundPrimary").opacity(0.95))
                .activitySystemActionForegroundColor(context.state.slotName.color)

        } dynamicIsland: { context in
            DynamicIsland {
                // ── Expanded (long-press) ──────────────────────────────────
                DynamicIslandExpandedRegion(.leading) {
                    IslandLeadingView(state: context.state)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    IslandTrailingView(state: context.state)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    IslandBottomView(state: context.state)
                }

            } compactLeading: {
                // ── Compact leading — quality dot ──────────────────────────
                Circle()
                    .fill(context.state.slotName.color)
                    .frame(width: 8, height: 8)
                    .padding(.leading, 4)

            } compactTrailing: {
                // ── Compact trailing — slot name ───────────────────────────
                Text(context.state.slotName.localizedName)
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(context.state.slotName.color)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .padding(.trailing, 4)

            } minimal: {
                // ── Minimal — single coloured dot ──────────────────────────
                Circle()
                    .fill(context.state.slotName.color)
                    .frame(width: 10, height: 10)
            }
            .keylineTint(context.state.slotName.color)
        }
    }
}

// MARK: - Expanded island sub-views

/// Left column: quality icon + "NOW" label
private struct IslandLeadingView: View {
    let state: ChoghadiyaActivityAttributes.ContentState

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("NOW")
                .font(.system(size: 9, weight: .semibold))
                .foregroundStyle(.secondary)
                .tracking(0.6)
                .textCase(.uppercase)

            Image(systemName: state.qualitySystemImage)
                .font(.title2.weight(.semibold))
                .foregroundStyle(state.slotName.color)
        }
        .padding(.leading, 4)
    }
}

/// Right column: big slot name + day/night emoji
private struct IslandTrailingView: View {
    let state: ChoghadiyaActivityAttributes.ContentState

    var body: some View {
        VStack(alignment: .trailing, spacing: 2) {
            Text(state.slotName.localizedName)
                .font(.title2.weight(.heavy))
                .foregroundStyle(state.slotName.color)
                .lineLimit(1)
                .minimumScaleFactor(0.7)

            Text(state.isDay ? "☀️" : "🌙")
                .font(.caption2)
        }
        .padding(.trailing, 4)
    }
}

/// Bottom row: live countdown on the left, next-slot chip on the right
private struct IslandBottomView: View {
    let state: ChoghadiyaActivityAttributes.ContentState

    var body: some View {
        HStack(spacing: 12) {
            // Live countdown
            Label {
                Text(timerInterval: Date.now...state.slotEnd, countsDown: true)
                    .font(.callout.monospacedDigit().weight(.semibold))
                    .foregroundStyle(.primary)
            } icon: {
                Image(systemName: "timer")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 0)

            // Next-slot chip
            if let nextName = state.nextName {
                HStack(spacing: 5) {
                    Text("Next")
                        .font(.caption2)
                        .foregroundStyle(.secondary)

                    Text(nextName.localizedName)
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(nextName.color)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(nextName.color.opacity(0.15), in: Capsule())
                }
            }
        }
        .padding(.horizontal, 4)
        .padding(.bottom, 6)
    }
}

// MARK: - Lock Screen / banner view

/// Shown on the Lock Screen and on older devices without Dynamic Island.
struct LiveActivityBannerView: View {
    let state: ChoghadiyaActivityAttributes.ContentState

    var body: some View {
        HStack(spacing: 14) {
            // Quality icon in a tinted circle
            ZStack {
                Circle()
                    .fill(state.slotName.color.opacity(0.15))
                    .frame(width: 46, height: 46)
                Image(systemName: state.qualitySystemImage)
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(state.slotName.color)
            }

            // Name + live countdown
            VStack(alignment: .leading, spacing: 3) {
                Text(state.slotName.localizedName)
                    .font(.headline.weight(.bold))
                    .foregroundStyle(state.slotName.color)

                Text(timerInterval: Date.now...state.slotEnd, countsDown: true)
                    .font(.subheadline.monospacedDigit())
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 0)

            // Next slot (if available)
            if let nextName = state.nextName, let nextStart = state.nextStart {
                VStack(alignment: .trailing, spacing: 2) {
                    Text("Next")
                        .font(.caption2)
                        .foregroundStyle(.tertiary)

                    Text(nextName.localizedName)
                        .font(.caption.weight(.bold))
                        .foregroundStyle(nextName.color)

                    Text(nextStart, style: .time)
                        .font(.caption2.monospacedDigit())
                        .foregroundStyle(.secondary)
                }
            }
        }
    }
}

// MARK: - ContentState helpers

private extension ChoghadiyaActivityAttributes.ContentState {
    /// SF Symbol name for the quality of the current slot.
    var qualitySystemImage: String {
        switch slotName.quality {
        case .good:    return "sun.max.fill"
        case .neutral: return "cloud.fill"
        case .bad:     return "cloud.rain.fill"
        }
    }
}
