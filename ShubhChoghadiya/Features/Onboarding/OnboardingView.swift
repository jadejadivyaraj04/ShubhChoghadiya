//
//  OnboardingView.swift
//

import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var settings: SettingsStore
    @State private var page = 0

    var body: some View {
        TabView(selection: $page) {
            page1.tag(0)
            LocationRequestView(onContinue: complete).tag(1)
        }
        .tabViewStyle(.page)
        .indexViewStyle(.page(backgroundDisplayMode: .always))
    }

    private var page1: some View {
        VStack(spacing: 24) {
            Spacer()
            Image(systemName: "sun.max.fill")
                .resizable().scaledToFit().frame(width: 120, height: 120)
                .foregroundStyle(Color("AccentSaffron"))
            Text("onboarding.title")
                .font(.largeTitle.bold())
            Text("onboarding.tagline")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 32)
            Spacer()
            Button("onboarding.continue") { page = 1 }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .padding(.bottom, 40)
        }
    }

    private func complete() {
        settings.hasCompletedOnboarding = true
        AppDelegate.requestTrackingAuthorization()
    }
}
