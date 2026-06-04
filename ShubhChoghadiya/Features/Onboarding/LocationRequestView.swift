//
//  LocationRequestView.swift
//

import SwiftUI
import CoreLocation

struct LocationRequestView: View {
    @EnvironmentObject var location: LocationManager
    let onContinue: () -> Void

    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            Image(systemName: "location.circle.fill")
                .resizable().scaledToFit().frame(width: 100, height: 100)
                .foregroundStyle(Color("AccentSaffron"))
            Text("onboarding.location.title")
                .font(.title.bold())
            Text("onboarding.location.body")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 32)
            Spacer()
            VStack(spacing: 12) {
                Button("onboarding.location.allow") {
                    if location.authorizationStatus != .notDetermined {
                        onContinue()
                    } else {
                        location.requestPermission()
                    }
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)

                Button("onboarding.location.skip") {
                    onContinue()
                }
                .foregroundStyle(.secondary)
            }
            .padding(.bottom, 40)
        }
        .onChange(of: location.authorizationStatus) { _, status in
            if status != .notDetermined {
                onContinue()
            }
        }
    }
}
