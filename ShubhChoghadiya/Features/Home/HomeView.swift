//
//  HomeView.swift
//

import SwiftUI
import CoreLocation
import Combine

struct HomeView: View {
    @EnvironmentObject var location: LocationManager
    @State private var day: DayChoghadiya?
    @State private var kaal: DayKaal?
    @State private var panchang: PanchangDay?
    @State private var now = Date()
    @State private var showDayList = false
    @State private var showCityPicker = false
    @State private var lastSlotName: Choghadiya?

    private let ticker = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    private var currentSlotIsDay: Bool {
        if let d = day, let current = d.currentSlot(at: now) {
            return current.isDay
        }
        return true
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                // Dynamic Background
                DynamicBackgroundView(isDay: currentSlotIsDay)
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    CustomHeaderView(city: location.city)

                    if let d = day, let current = d.currentSlot(at: now) {
                        content(d: d, current: current)
                            .onAppear {
                                lastSlotName = current.name
                                LiveActivityManager.shared.start(
                                    slot: current,
                                    next: d.nextSlot(after: now)
                                )
                            }
                            .onChange(of: current.name) { _, _ in
                                slotChanged(current: current, day: d)
                            }
                    } else if locationDenied {
                        locationDeniedView
                    } else {
                        Spacer()
                        ProgressView().task { reload() }
                        Spacer()
                    }
                }

                BannerAdView()
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .padding(.bottom, 4)
            }
            .toolbar(.hidden, for: .navigationBar)
            .onReceive(ticker) { now = $0 }
            .onChange(of: location.latitude) { _, _ in reload() }
            // #6 — widget deep link: open day-list sheet when posted from app entry point
            .onReceive(NotificationCenter.default.publisher(for: .openDayList)) { _ in
                showDayList = true
            }
            .sheet(isPresented: $showDayList) {
                if let d = day { DayListView(day: d, kaal: kaal) }
            }
            .sheet(isPresented: $showCityPicker) {
                CityPickerView()
            }
        }
    }

    @ViewBuilder
    private func content(d: DayChoghadiya, current: ChoghadiyaSlot) -> some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {
                CurrentSlotCard(slot: current, now: now)

                ActivityCard(slot: current)

                if let next = d.nextSlot(after: now) {
                    NextSlotRow(slot: next)
                }

                if let k = kaal {
                    KaalCard(kaal: k, now: now)
                }

                if let p = panchang {
                    PanchangCard(panchang: p)
                }

                HStack(spacing: 12) {
                    Button { showDayList = true } label: {
                        Label("home.full_day", systemImage: "calendar.day.timeline.left")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.primary.opacity(0.1))
                    .foregroundStyle(.primary)
                    .clipShape(Capsule())

                    ShareLink(item: ChoghadiyaShareBuilder.build(day: d, kaal: kaal)) {
                        Image(systemName: "square.and.arrow.up")
                            .font(.headline)
                            .padding(.vertical, 8)
                            .padding(.horizontal, 14)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.primary.opacity(0.1))
                    .foregroundStyle(.primary)
                    .clipShape(Capsule())
                }
                
                Spacer().frame(height: 80) // Space for Banner Ad
            }
            .frame(maxWidth: 600)  // iPad: cap width
            .padding(.horizontal, 20)
            .padding(.top, 16)
        }
    }

    private var locationDeniedView: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "location.slash.fill")
                .resizable().scaledToFit().frame(width: 64, height: 64)
                .foregroundStyle(.secondary)
            Text("home.denied.title")
                .font(.title2.bold())
            Text("home.denied.body")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 32)
            Button("home.denied.pick") { showCityPicker = true }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .clipShape(Capsule())
            Spacer()
        }
    }

    private var locationDenied: Bool {
        switch location.authorizationStatus {
        case .denied, .restricted: return true
        default: return false
        }
    }

    private func slotChanged(current: ChoghadiyaSlot, day: DayChoghadiya) {
        guard lastSlotName != current.name else { return }
        lastSlotName = current.name
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        LiveActivityManager.shared.update(
            slot: current,
            next: day.nextSlot(after: now)
        )
    }

    private func reload() {
        let now = Date()
        let computed = ChoghadiyaEngine.computeDay(
            for: now,
            latitude: location.latitude,
            longitude: location.longitude
        )
        day      = computed
        kaal     = KaalEngine.compute(date: now, sunrise: computed.sunrise, sunset: computed.sunset)
        panchang = PanchangEngine.compute(date: now)
    }
}

// MARK: - Modern UI Components

struct CustomHeaderView: View {
    let city: String
    
    var body: some View {
        HStack {
            HStack(spacing: 6) {
                Image(systemName: "location.fill")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text(city)
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(.primary)
            }
            Spacer()
            NavigationLink {
                SettingsView()
            } label: {
                Image(systemName: "gearshape.fill")
                    .font(.title3)
                    .foregroundStyle(.secondary)
                    .padding(10)
                    .background(.ultraThinMaterial, in: Circle())
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 16)
        .padding(.bottom, 8)
    }
}

struct DynamicBackgroundView: View {
    let isDay: Bool
    
    var body: some View {
        LinearGradient(
            colors: isDay 
                ? [Color("AccentSaffron").opacity(0.15), Color("BackgroundPrimary")]
                : [Color.blue.opacity(0.15), Color("BackgroundPrimary")],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .animation(.easeInOut(duration: 1.0), value: isDay)
    }
}

struct CurrentSlotCard: View {
    let slot: ChoghadiyaSlot
    let now: Date
    @State private var isPulsing = false

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Circle()
                    .fill(slot.name.color)
                    .frame(width: 8, height: 8)
                    .scaleEffect(isPulsing ? 1.5 : 1.0)
                    .opacity(isPulsing ? 0.5 : 1.0)
                    .animation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true), value: isPulsing)
                    .onAppear { isPulsing = true }
                Text("home.now")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.secondary)
            }
            
            Text(slot.name.localizedName)
                .font(.system(size: 64, weight: .heavy, design: .rounded))
                .foregroundStyle(slot.name.color)
                .shadow(color: slot.name.color.opacity(0.3), radius: 10, x: 0, y: 5)
            
            Text(timeLeftText)
                .font(.title2.monospacedDigit().weight(.medium))
                .foregroundStyle(.primary)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(.ultraThinMaterial, in: Capsule())
        }
        .padding(.vertical, 32)
        .padding(.horizontal, 24)
        .frame(maxWidth: .infinity)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 32, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 32, style: .continuous)
                .strokeBorder(LinearGradient(colors: [.white.opacity(0.5), .clear], startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.05), radius: 20, x: 0, y: 10)
    }

    private var timeLeftText: String {
        let remaining = Int(slot.end.timeIntervalSince(now))
        let m = max(0, remaining / 60)
        let s = max(0, remaining % 60)
        let fmt = NSLocalizedString("home.time_left", comment: "")
        return String(format: fmt, m, s)
    }
}

struct NextSlotRow: View {
    let slot: ChoghadiyaSlot
    var body: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text("home.next")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                Text(slot.name.localizedName)
                    .font(.title3.weight(.bold))
                    .foregroundStyle(slot.name.color)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 4) {
                Text(slot.start, style: .time)
                    .font(.headline.monospacedDigit())
                    .foregroundStyle(.primary)
                Text("Start")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(20)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .strokeBorder(.white.opacity(0.2), lineWidth: 1)
        )
    }
}
