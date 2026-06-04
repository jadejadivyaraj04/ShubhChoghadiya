//
//  PanchangData.swift
//

import Foundation

// MARK: - Paksha (lunar fortnight)

public enum Paksha: String, Codable, Hashable {
    case shukla   // bright / waxing
    case krishna  // dark  / waning

    public var localizedName: String {
        switch self {
        case .shukla:  return NSLocalizedString("paksha.shukla",  comment: "")
        case .krishna: return NSLocalizedString("paksha.krishna", comment: "")
        }
    }
}

// MARK: - Tithi (lunar day)

public struct TithiInfo: Codable, Hashable {
    /// 1–30  (1–15 Shukla, 16–30 Krishna)
    public let number: Int
    public let paksha: Paksha
    /// When this tithi ends (nil = beyond the 2-day search window)
    public let end: Date?

    private static let names: [String] = [
        "pratipada", "dvitiya",    "tritiya",    "chaturthi", "panchami",
        "shashthi",  "saptami",    "ashtami",    "navami",    "dashami",
        "ekadashi",  "dvadashi",   "trayodashi", "chaturdashi",
        "purnima",   // tithi 15
        "pratipada", "dvitiya",    "tritiya",    "chaturthi", "panchami",
        "shashthi",  "saptami",    "ashtami",    "navami",    "dashami",
        "ekadashi",  "dvadashi",   "trayodashi", "chaturdashi",
        "amavasya"   // tithi 30
    ]

    public var nameKey: String {
        let idx = min(max(0, number - 1), 29)
        return "tithi.\(Self.names[idx])"
    }

    public var localizedName: String {
        NSLocalizedString(nameKey, comment: "")
    }
}

// MARK: - Nakshatra (lunar mansion)

public struct NakshatraInfo: Codable, Hashable {
    /// 1–27
    public let number: Int
    /// When this nakshatra ends (nil = beyond the 2-day search window)
    public let end: Date?

    private static let names: [String] = [
        "ashwini",           "bharani",           "krittika",
        "rohini",            "mrigashira",         "ardra",
        "punarvasu",         "pushya",             "ashlesha",
        "magha",             "purva_phalguni",     "uttara_phalguni",
        "hasta",             "chitra",             "swati",
        "vishakha",          "anuradha",           "jyeshtha",
        "moola",             "purva_ashadha",      "uttara_ashadha",
        "shravana",          "dhanishta",          "shatabhisha",
        "purva_bhadrapada",  "uttara_bhadrapada",  "revati"
    ]

    public var nameKey: String {
        let idx = min(max(0, number - 1), 26)
        return "nakshatra.\(Self.names[idx])"
    }

    public var localizedName: String {
        NSLocalizedString(nameKey, comment: "")
    }
}

// MARK: - PanchangDay

public struct PanchangDay: Codable, Hashable {
    public let date: Date
    public let tithi: TithiInfo
    public let nakshatra: NakshatraInfo
}
