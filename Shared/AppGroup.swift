//
//  AppGroup.swift
//  Shared
//
//  Shared container so widget reads what app saves.
//
//  Gracefully falls back to standard UserDefaults if the App Group is not
//  registered for the current Bundle ID — typical when using a borrowed
//  bundle for dev. Widget won't see app data in that mode, but the app
//  itself runs without crashing or polluting logs.
//

import Foundation

public enum AppGroup {
    public static let identifier = "group.com.app.shubhchoghadiyabeta"

    /// Memoized after first probe.
    private static let _defaults: UserDefaults = {
        guard let suite = UserDefaults(suiteName: identifier) else {
            return .standard
        }
        // Probe write/read. If entitlement isn't granted, this round-trips fail.
        let probeKey = "_appgroup.probe"
        let probeValue = "ok"
        suite.set(probeValue, forKey: probeKey)
        if suite.string(forKey: probeKey) == probeValue {
            suite.removeObject(forKey: probeKey)
            return suite
        }
        return .standard
    }()

    public static var defaults: UserDefaults { _defaults }

    /// True when we successfully bound to the App Group; false if we fell back.
    public static var isSharedWithWidget: Bool { _defaults != .standard }
}
