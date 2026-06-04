//
//  L10n.swift
//  Shared
//
//  Runtime language switching without restart.
//  Reads SettingsStore.languageCode and looks up strings from the matching
//  .lproj bundle. Views that observe SettingsStore auto-redraw on change.
//

import Foundation
import SwiftUI

public enum L10n {

    /// Bundle to read localized strings from, based on the user's pick.
    /// Falls back to `Bundle.main` when the .lproj isn't shipped.
    public static func bundle(for code: String) -> Bundle {
        if let path = Bundle.main.path(forResource: code, ofType: "lproj"),
           let bundle = Bundle(path: path) {
            return bundle
        }
        return .main
    }

    /// Look up a key under the user's selected language.
    public static func string(_ key: String, code: String) -> String {
        bundle(for: code).localizedString(forKey: key, value: key, table: nil)
    }
}

// MARK: - SwiftUI sugar

public extension Text {
    /// Use instead of `Text("key")` when you want runtime language switching.
    /// Example: `Text(loc: "home.now", code: settings.languageCode)`
    init(loc key: String, code: String) {
        self.init(L10n.string(key, code: code))
    }
}
