//
//  SmallWidgetView.swift
//
//  Premium UI pass:
//  #1  Gradient-filled slot name
//  #2  Left quality accent stripe
//  #3  Slot progress bar beneath the timer capsule
//  #6  Letter-spacing (tracking 1.2) on all secondary labels
//  #7  Day / Night chip replacing the plain divider
//  #10 Unified 3-level type scale
//  (+ previously: StandBy, widgetAccentable, content transitions)
//

import SwiftUI
import WidgetKit

struct SmallWidgetView: View {
    let entry: ChoghadiyaEntry

    @Environment(\.widgetRenderingMode) private var renderingMode
    @Environment(\.isLuminanceReduced)  private var isLuminanceReduced

    var body: some View {
        if isLuminanceReduced {
            standByView
        } else {
            standardView
        }
    }

    // MARK: - Standard layout

    private var standardView: some View {
        // #2 — left accent stripe + content side by side
        HStack(spacing: 0) {

            // ── Left accent stripe ────────────────────────────────────────
            RoundedRectangle(cornerRadius: 2, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [entry.current.name.color, entry.current.name.color.opacity(0.3)],
                        startPoint: .top, endPoint: .bottom
                    )
                )
                .frame(width: 3)
                .padding(.vertical, 4)
                .widgetAccentable()

            // ── Content ───────────────────────────────────────────────────
            VStack(alignment: .leading, spacing: 5) {

                // #6 — tracked secondary label
                Text("home.now")
                    .font(.system(size: 9, weight: .semibold))
                    .tracking(1.2)
                    .textCase(.uppercase)
                    .foregroundStyle(.secondary)

                // #1 — gradient-filled slot name
                Text(entry.current.name.localizedName)
                    .font(.system(size: 28, weight: .heavy, design: .rounded))
                    .foregroundStyle(nameGradient)
                    .widgetAccentable()
                    .lineLimit(1)
                    .id(entry.current.name)
                    .transition(.push(from: .bottom).combined(with: .opacity))

                // Timer — plain bold text
                Text(timerInterval: entry.current.start...entry.current.end)
                    .font(.system(size: 15, design: .monospaced).weight(.bold))
                    .foregroundStyle(.primary)
                    .contentTransition(.numericText(countsDown: true))

                // #3 — slot progress bar
                slotProgressBar

                Spacer(minLength: 0)

                // #7 — Day/Night chip + next slot name
                bottomRow
            }
            .padding(.leading, 9)
            .padding(.trailing, 12)
            .padding(.vertical, 12)
        }
        .animation(.smooth(duration: 0.35), value: entry.current.name)
    }

    // MARK: - Progress bar (#3)

    private var slotProgressBar: some View {
        ZStack(alignment: .leading) {
            Capsule()
                .fill(Color.secondary.opacity(0.12))
                .frame(height: 3)
            Capsule()
                .fill(LinearGradient(
                    colors: [entry.current.name.color, entry.current.name.color.opacity(0.5)],
                    startPoint: .leading, endPoint: .trailing
                ))
                .frame(height: 3)
                .scaleEffect(x: CGFloat(slotProgress), anchor: .leading)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Bottom row (#7 day/night chip)

    private var bottomRow: some View {
        HStack(spacing: 4) {
            // Day / Night chip
            Label(
                entry.current.isDay ? "Day" : "Night",
                systemImage: entry.current.isDay ? "sun.min.fill" : "moon.fill"
            )
            .font(.system(size: 8, weight: .semibold))
            .foregroundStyle(entry.current.isDay ? Color.orange : Color.indigo)
            .padding(.horizontal, 5)
            .padding(.vertical, 2)
            .background(
                (entry.current.isDay ? Color.orange : Color.indigo).opacity(0.12),
                in: Capsule()
            )

            Spacer()

            // Next slot name
            if let n = entry.next, entry.showNextSlots {
                Text(n.name.localizedName)
                    .font(.system(size: 10, weight: .bold, design: .rounded))
                    .foregroundStyle(n.name.color)
                    .widgetAccentable()
                    .lineLimit(1)
                    .id(n.name)
                    .contentTransition(.identity)
            }
        }
    }

    // MARK: - StandBy night layout

    private var standByView: some View {
        VStack(spacing: 10) {
            Text(entry.current.name.localizedName)
                .font(.system(size: 38, weight: .heavy, design: .rounded))
                .foregroundStyle(nameGradient)
                .widgetAccentable()
                .lineLimit(1)
                .minimumScaleFactor(0.55)
                .id(entry.current.name)

            Text(timerInterval: entry.current.start...entry.current.end)
                .font(.system(.title3, design: .monospaced).weight(.semibold))
                .foregroundStyle(.primary)
                .contentTransition(.numericText(countsDown: true))
        }
        .padding(14)
        .animation(.smooth(duration: 0.35), value: entry.current.name)
    }

    // MARK: - Helpers

    /// Linear gradient from quality colour → 55 % opacity version.  (#1)
    private var nameGradient: LinearGradient {
        LinearGradient(
            colors: [entry.current.name.color, entry.current.name.color.opacity(0.55)],
            startPoint: .top, endPoint: .bottom
        )
    }

    /// 0…1 fraction of the current slot already elapsed.
    private var slotProgress: Double {
        let total = entry.current.duration
        let done  = entry.date.timeIntervalSince(entry.current.start)
        return max(0, min(1, done / total))
    }
}
