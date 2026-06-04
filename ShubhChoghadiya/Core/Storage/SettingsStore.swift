//
//  SettingsStore.swift
//  Core
//
//  Persists user prefs via UserDefaults. Language pick writes to
//  AppleLanguages so the bundle picks up the new lproj after restart.
//

import Foundation
import SwiftUI
import Combine

public enum ThemePreference: String, CaseIterable, Codable {
    case system, light, dark

    public var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light:  return .light
        case .dark:   return .dark
        }
    }
}

public final class SettingsStore: ObservableObject {
    public static let shared = SettingsStore()

    private let defaults: UserDefaults = AppGroup.defaults

    @Published public var hasCompletedOnboarding: Bool {
        didSet { defaults.set(hasCompletedOnboarding, forKey: Keys.onboarded) }
    }

    @Published public var languageCode: String {
        didSet {
            defaults.set(languageCode, forKey: Keys.language)
            applyLanguage(languageCode)
        }
    }

    @Published public var themeRaw: String {
        didSet { defaults.set(themeRaw, forKey: Keys.theme) }
    }

    public var themePreference: ThemePreference {
        get { ThemePreference(rawValue: themeRaw) ?? .system }
        set { themeRaw = newValue.rawValue }
    }

    private init() {
        self.hasCompletedOnboarding = defaults.bool(forKey: Keys.onboarded)
        self.languageCode = defaults.string(forKey: Keys.language) ?? "en"
        self.themeRaw = defaults.string(forKey: Keys.theme) ?? ThemePreference.system.rawValue

        // Apply saved language on every cold launch BEFORE views read strings.
        applyLanguage(self.languageCode)
    }

    /// Override iOS's selected app language. Takes effect on next launch.
    private func applyLanguage(_ code: String) {
        UserDefaults.standard.set([code], forKey: "AppleLanguages")
        UserDefaults.standard.synchronize()
    }

    private enum Keys {
        static let onboarded = "onboarded"
        static let language  = "language"
        static let theme     = "theme"
    }
}
