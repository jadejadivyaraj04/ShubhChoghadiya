//
//  LargeWidgetView.swift
//
//  Premium UI pass:
//  #1  Gradient-filled slot name in header
//  #4  Quality-tinted row backgrounds (gradient + strokeBorder)
//  #5  Quality SF Symbol beside the slot name in header
//  #6  Letter-spacing (tracking 1.2) on all secondary labels
//  #9  Kaal banner redesign — gradient pill with tinted icon circle
//  #10 Unified 3-level type scale throughout
//  (+ previously: Panchang row, deep link, widgetAccentable, kaal overlap)
//

import SwiftUI
import WidgetKit

struct LargeWidgetView: View {
    let entry: ChoghadiyaEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {

            // ── Header: Current slot ─────────────────────────────────────
            header

            Divider().opacity(0.4)

            // ── Upcoming list ────────────────────────────────────────────
            if entry.showNextSlots {
                Link(destination: URL(string: "shubhchoghadiya://daylist")!) {
                    upcomingList
                }
            } else {
                upcomingList
            }

            // ── Kaal banner (#9 redesign) ────────────────────────────────
            if entry.showKaal, let active = entry.kaal.activeKaal(at: entry.date) {
                Divider().opacity(0.4)
                kaalBanner(active)
            }

            // ── Panchang row ─────────────────────────────────────────────
            if let p = entry.panchang {
                Divider().opacity(0.4)
                panchangRow(p)
            }

            Spacer(minLength: 0)
        }
        .padding(18)
    }

    // MARK: - Header (#1 gradient, #5 icon, #6 tracking)

    private var header: some View {
        HStack(alignment: .center, spacing: 10) {

            // #5 — quality SF symbol
            Image(systemName: qualityIcon)
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(
                    LinearGradient(
                        colors: [entry.current.name.color, entry.current.name.color.opacity(0.6)],
                        startPoint: .top, endPoint: .bottom
                    )
                )
                .widgetAccentable()
                .frame(width: 28)

            VStack(alignment: .leading, spacing: 1) {
                // #6
                Text("home.now")
                    .font(.system(size: 9, weight: .semibold))
                    .tracking(1.2)
                    .textCase(.uppercase)
                    .foregroundStyle(.secondary)

                // #1 gradient name
                Text(entry.current.name.localizedName)
                    .font(.system(size: 36, weight: .heavy, design: .rounded))
                    .foregroundStyle(nameGradient)
                    .widgetAccentable()
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .id(entry.current.name)
                    .transition(.push(from: .bottom).combined(with: .opacity))
            }

            Spacer()

            // Countdown — plain bold text
            Text(timerInterval: entry.current.start...entry.current.end)
                .font(.system(.title3, design: .monospaced).weight(.bold))
                .foregroundStyle(.primary)
                .contentTransition(.numericText(countsDown: true))
        }
        .animation(.smooth(duration: 0.35), value: entry.current.name)
    }

    // MARK: - Upcoming list (#4 quality tint, #9 kaal overlap, #10 type scale)

    private var upcomingList: some View {
        let slots = entry.day.allSlots.filter { $0.start > entry.date }.prefix(6)
        return VStack(spacing: 5) {
            ForEach(Array(slots), id: \.id) { s in
                let overlapKind = kaalOverlap(for: s)
                upcomingRow(slot: s, overlapKind: overlapKind)
            }
        }
    }

    private func upcomingRow(slot: ChoghadiyaSlot, overlapKind: KaalKind?) -> some View {
        HStack(spacing: 10) {
            // #10 radial gradient dot
            Circle()
                .fill(
                    RadialGradient(
                        colors: [slot.name.color, slot.name.color.opacity(0.4)],
                        center: .topLeading, startRadius: 0, endRadius: 7
                    )
                )
                .frame(width: 10, height: 10)
                .widgetAccentable()

            // #10 primary type
            Text(slot.name.localizedName)
                .font(.system(size: 14, weight: .semibold, design: .rounded))
                .foregroundStyle(.primary)
                .widgetAccentable()
                .lineLimit(1)

            Spacer()

            // Kaal overlap warning
            if let kind = overlapKind {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: 10))
                    .foregroundStyle(kind.color.opacity(0.8))
            }

            // #10 tertiary monospaced time
            Text("\(slot.start.formatted(date: .omitted, time: .shortened)) – \(slot.end.formatted(date: .omitted, time: .shortened))")
                .font(.system(size: 11, design: .monospaced))
                .foregroundStyle(.tertiary)
        }
        .padding(.vertical, 7)
        .padding(.horizontal, 11)
        // #4 — quality-tinted gradient background
        .background(
            LinearGradient(
                colors: [slot.name.color.opacity(0.07), slot.name.color.opacity(0.02)],
                startPoint: .leading, endPoint: .trailing
            ),
            in: RoundedRectangle(cornerRadius: 11, style: .continuous)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 11, style: .continuous)
                .strokeBorder(slot.name.color.opacity(0.14), lineWidth: 0.5)
        )
        // #9 — dim kaal-affected rows
        .opacity(overlapKind != nil ? 0.58 : 1.0)
    }

    // MARK: - Kaal banner redesign (#9)

    private func kaalBanner(_ active: KaalPeriod) -> some View {
        HStack(spacing: 10) {
            // Tinted icon circle
            ZStack {
                Circle()
                    .fill(active.kind.color.opacity(0.18))
                    .frame(width: 30, height: 30)
                Image(systemName: active.kind.systemImage)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(active.kind.color)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(active.kind.localizedName)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(active.kind.color)

                Text(timerInterval: active.start...active.end, countsDown: true)
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundStyle(active.kind.color.opacity(0.7))
            }

            Spacer()
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(
            LinearGradient(
                colors: [active.kind.color.opacity(0.18), active.kind.color.opacity(0.04)],
                startPoint: .leading, endPoint: .trailing
            ),
            in: RoundedRectangle(cornerRadius: 12, style: .continuous)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(active.kind.color.opacity(0.28), lineWidth: 0.5)
        )
    }

    // MARK: - Panchang row (#6 tracking, #10 type scale)

    private func panchangRow(_ p: PanchangDay) -> some View {
        HStack(spacing: 0) {
            // Tithi
            HStack(spacing: 6) {
                Image(systemName: "moon.fill")
                    .font(.system(size: 10))
                    .foregroundStyle(.indigo)
                VStack(alignment: .leading, spacing: 1) {
                    Text(p.tithi.localizedName)
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundStyle(.primary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                    Text(p.tithi.paksha.localizedName)
                        .font(.system(size: 9))
                        .tracking(0.3)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Rectangle()
                .fill(Color.secondary.opacity(0.2))
                .frame(width: 0.5, height: 28)
                .padding(.horizontal, 10)

            // Nakshatra
            HStack(spacing: 6) {
                Image(systemName: "star.fill")
                    .font(.system(size: 10))
                    .foregroundStyle(.purple)
                VStack(alignment: .leading, spacing: 1) {
                    Text(p.nakshatra.localizedName)
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundStyle(.primary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                    if let end = p.nakshatra.end {
                        HStack(spacing: 2) {
                            Image(systemName: "clock").font(.system(size: 8))
                            Text(end, style: .time).font(.system(size: 9).monospacedDigit())
                        }
                        .foregroundStyle(.secondary)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 4)
    }

    // MARK: - Helpers

    private var nameGradient: LinearGradient {
        LinearGradient(
            colors: [entry.current.name.color, entry.current.name.color.opacity(0.55)],
            startPoint: .top, endPoint: .bottom
        )
    }

    private var qualityIcon: String {
        switch entry.current.name.quality {
        case .good:    return "sun.max.fill"
        case .neutral: return "cloud.fill"
        case .bad:     return "cloud.rain.fill"
        }
    }

    private func kaalOverlap(for slot: ChoghadiyaSlot) -> KaalKind? {
        entry.kaal.all.first { $0.start < slot.end && $0.end > slot.start }?.kind
    }
}
