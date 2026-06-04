//
//  WatchMainView.swift
//

import SwiftUI

struct WatchMainView: View {
    @State private var day: DayChoghadiya?
    @State private var kaal: DayKaal?
    @State private var now = Date()

    private let ticker = Timer.publish(every: 60, on: .main, in: .common).autoconnect()

    var body: some View {
        Group {
            if let d = day, let current = d.currentSlot(at: now) {
                ScrollView {
                    VStack(spacing: 10) {
                        currentCard(current)
                        upcomingList(d)
                        if let k = kaal, let active = k.activeKaal(at: now) {
                            kaalBanner(active)
                        }
                    }
                    .padding(.horizontal, 4)
                }
            } else {
                ProgressView()
                    .task { reload() }
            }
        }
        .onReceive(ticker) { t in
            now = t
            reload()
        }
    }

    // MARK: - Sub-views

    @ViewBuilder
    private func currentCard(_ slot: ChoghadiyaSlot) -> some View {
        VStack(spacing: 4) {
            Text(NSLocalizedString("home.now", comment: ""))
                .font(.caption2)
                .foregroundStyle(.secondary)
                .textCase(.uppercase)

            Text(slot.name.localizedName)
                .font(.system(.title3, design: .rounded).weight(.heavy))
                .foregroundStyle(watchColor(slot.name.quality))

            Text(timerInterval: slot.start...slot.end, countsDown: true)
                .font(.system(.caption, design: .monospaced).weight(.medium))
                .foregroundStyle(.primary)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(.ultraThinMaterial, in: Capsule())
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    @ViewBuilder
    private func upcomingList(_ d: DayChoghadiya) -> some View {
        let slots = Array(d.allSlots.filter { $0.start > now }.prefix(4))
        if !slots.isEmpty {
            VStack(spacing: 0) {
                ForEach(slots) { slot in
                    HStack(spacing: 8) {
                        Circle()
                            .fill(watchColor(slot.name.quality))
                            .frame(width: 6, height: 6)
                        Text(slot.name.localizedName)
                            .font(.caption2.weight(.medium))
                        Spacer()
                        Text(slot.start, style: .time)
                            .font(.caption2.monospacedDigit())
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 5)
                    if slot.id != slots.last?.id {
                        Divider().padding(.leading, 14)
                    }
                }
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
    }

    @ViewBuilder
    private func kaalBanner(_ period: KaalPeriod) -> some View {
        HStack(spacing: 6) {
            Image(systemName: period.kind.systemImage)
                .font(.caption2)
            Text(period.kind.localizedName)
                .font(.caption2.weight(.semibold))
            Spacer()
            Text(timerInterval: period.start...period.end, countsDown: true)
                .font(.caption2.monospacedDigit())
        }
        .foregroundStyle(.red)
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(.red.opacity(0.15), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    // MARK: - Data

    private func reload() {
        let d = AppGroup.defaults
        let lat = d.object(forKey: "loc.lat") as? Double ?? 23.0225
        let lon = d.object(forKey: "loc.lon") as? Double ?? 72.5714
        let computed = ChoghadiyaEngine.computeDay(for: now, latitude: lat, longitude: lon)
        day = computed
        kaal = KaalEngine.compute(date: now, sunrise: computed.sunrise, sunset: computed.sunset)
    }
}

// MARK: - Color helper (avoids named-color asset dependency in Watch bundle)

func watchColor(_ quality: Choghadiya.Quality) -> Color {
    switch quality {
    case .good:    return .green
    case .neutral: return .yellow
    case .bad:     return .red
    }
}
