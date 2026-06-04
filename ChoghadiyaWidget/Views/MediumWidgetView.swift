//
//  MediumWidgetView.swift
//
//  Premium UI pass:
//  #1  Gradient-filled slot name
//  #2  Left quality accent stripe on current-slot panel
//  #3  Slot progress bar beneath the timer capsule
//  #6  Letter-spacing (tracking 1.2) on all secondary labels
//  #10 Unified type scale for upcoming rows
//  (+ previously: Kaal badge, deep link, widgetAccentable, transitions)
//

import SwiftUI
import WidgetKit

struct MediumWidgetView: View {
    let entry: ChoghadiyaEntry

    var body: some View {
        HStack(spacing: 0) {

            // ── Left: current slot ─────────────────────────────────────────
            currentPanel

            // Subtle separator
            Rectangle()
                .fill(Color.secondary.opacity(0.15))
                .frame(width: 0.5)
                .padding(.vertical, 12)

            // ── Right: upcoming (deep-linked) ─────────────────────────────
            if entry.showNextSlots {
                Link(destination: URL(string: "shubhchoghadiya://daylist")!) {
                    upcomingPanel
                }
            } else {
                upcomingPanel
            }
        }
    }

    // MARK: - Current panel

    private var currentPanel: some View {
        HStack(spacing: 0) {

            // #2 left accent stripe
            RoundedRectangle(cornerRadius: 2, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [entry.current.name.color, entry.current.name.color.opacity(0.25)],
                        startPoint: .top, endPoint: .bottom
                    )
                )
                .frame(width: 3)
                .padding(.vertical, 8)
                .widgetAccentable()

            VStack(alignment: .leading, spacing: 5) {

                // Header row: label + kaal badge
                HStack(alignment: .center) {
                    // #6 tracked label
                    Text("home.now")
                        .font(.system(size: 9, weight: .semibold))
                        .tracking(1.2)
                        .textCase(.uppercase)
                        .foregroundStyle(.secondary)

                    Spacer(minLength: 4)

                    if let kaalPeriod = activeOrUpcomingKaal {
                        kaalBadge(kaalPeriod)
                    }
                }

                // #1 gradient slot name
                Text(entry.current.name.localizedName)
                    .font(.system(size: 30, weight: .heavy, design: .rounded))
                    .foregroundStyle(nameGradient)
                    .widgetAccentable()
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .id(entry.current.name)
                    .transition(.push(from: .bottom).combined(with: .opacity))

                // Timer — plain bold text
                Text(timerInterval: entry.current.start...entry.current.end)
                    .font(.system(size: 15, design: .monospaced).weight(.bold))
                    .foregroundStyle(.primary)
                    .contentTransition(.numericText(countsDown: true))

                // #3 slot progress bar
                slotProgressBar

                Spacer(minLength: 0)
            }
            .padding(.leading, 9)
            .padding(.trailing, 8)
            .padding(.vertical, 14)
        }
        .animation(.smooth(duration: 0.35), value: entry.current.name)
    }

    // MARK: - Upcoming panel

    private var upcomingPanel: some View {
        VStack(alignment: .leading, spacing: 7) {
            // #6 tracked label
            Text("home.next")
                .font(.system(size: 9, weight: .semibold))
                .tracking(1.2)
                .textCase(.uppercase)
                .foregroundStyle(.secondary)

            let upcoming = entry.day.allSlots
                .filter { $0.start > entry.date }
                .prefix(3)

            VStack(spacing: 5) {
                ForEach(Array(upcoming), id: \.id) { s in
                    HStack(spacing: 7) {
                        // #10 gradient dot
                        Circle()
                            .fill(
                                RadialGradient(
                                    colors: [s.name.color, s.name.color.opacity(0.5)],
                                    center: .topLeading,
                                    startRadius: 0,
                                    endRadius: 6
                                )
                            )
                            .frame(width: 8, height: 8)
                            .widgetAccentable()

                        Text(s.name.localizedName)
                            .font(.system(size: 13, weight: .semibold, design: .rounded))
                            .foregroundStyle(.primary)
                            .widgetAccentable()
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)

                        Spacer()

                        // #10 monospaced tertiary time
                        Text(s.start, style: .time)
                            .font(.system(size: 11, design: .monospaced))
                            .foregroundStyle(.tertiary)
                    }
                }
            }

            Spacer(minLength: 0)
        }
        .padding(.leading, 12)
        .padding(.trailing, 14)
        .padding(.vertical, 14)
    }

    // MARK: - Progress bar (#3)

    private var slotProgressBar: some View {
        ZStack(alignment: .leading) {
            Capsule()
                .fill(Color.secondary.opacity(0.12))
                .frame(height: 3)
            Capsule()
                .fill(LinearGradient(
                    colors: [entry.current.name.color, entry.current.name.color.opacity(0.45)],
                    startPoint: .leading, endPoint: .trailing
                ))
                .frame(height: 3)
                .scaleEffect(x: CGFloat(slotProgress), anchor: .leading)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Kaal badge

    @ViewBuilder
    private func kaalBadge(_ period: KaalPeriod) -> some View {
        HStack(spacing: 3) {
            Image(systemName: period.kind.systemImage)
                .font(.system(size: 8, weight: .semibold))
            if period.start > entry.date {
                Text("Soon")
                    .font(.system(size: 8, weight: .semibold))
            }
        }
        .foregroundStyle(period.kind.color)
        .padding(.horizontal, 5)
        .padding(.vertical, 3)
        .background(period.kind.color.opacity(0.15), in: Capsule())
    }

    // MARK: - Helpers

    private var nameGradient: LinearGradient {
        LinearGradient(
            colors: [entry.current.name.color, entry.current.name.color.opacity(0.55)],
            startPoint: .top, endPoint: .bottom
        )
    }

    private var slotProgress: Double {
        let total = entry.current.duration
        let done  = entry.date.timeIntervalSince(entry.current.start)
        return max(0, min(1, done / total))
    }

    private var activeOrUpcomingKaal: KaalPeriod? {
        if let active = entry.kaal.activeKaal(at: entry.date) { return active }
        let threshold = entry.date.addingTimeInterval(30 * 60)
        return entry.kaal.all.first { $0.start > entry.date && $0.start <= threshold }
    }
}
