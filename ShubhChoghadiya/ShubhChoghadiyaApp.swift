//
//  ShubhChoghadiyaApp.swift
//  ShubhChoghadiya
//
//  #6 — Deep link handling.
//  Widgets post .widgetURL(URL) on tap; the system delivers it here via
//  .onOpenURL.  We broadcast it over NotificationCenter so HomeView can
//  react without needing a shared state object at this level.
//
//  Supported URLs:
//    shubhchoghadiya://home     → bring HomeView to foreground (default)
//    shubhchoghadiya://daylist  → open DayListView sheet
//

import SwiftUI

extension Notification.Name {
    /// Posted when a widget deep-link requests the Day List sheet.
    static let openDayList = Notification.Name("ShubhChoghadiya.openDayList")
}

@main
struct ShubhChoghadiyaApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @StateObject private var settings       = SettingsStore.shared
    @StateObject private var locationManager = LocationManager.shared

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(settings)
                .environmentObject(locationManager)
                .preferredColorScheme(settings.themePreference.colorScheme)
                // #6 — receive widget deep-link taps
                .onOpenURL { url in
                    handleDeepLink(url)
                }
        }
    }

    private func handleDeepLink(_ url: URL) {
        guard url.scheme == "shubhchoghadiya" else { return }
        switch url.host {
        case "daylist":
            NotificationCenter.default.post(name: .openDayList, object: nil)
        default:
            break   // "home" — app already in foreground, nothing extra needed
        }
    }
}

struct RootView: View {
    @EnvironmentObject var settings: SettingsStore

    var body: some View {
        if settings.hasCompletedOnboarding {
            HomeView()
        } else {
            OnboardingView()
        }
    }
}
