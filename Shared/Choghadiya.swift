//
//  Choghadiya.swift
//  Core
//

import SwiftUI

/// The 7 Choghadiya muhurat types.
public enum Choghadiya: String, CaseIterable, Codable {
    case udveg = "Udveg"
    case chal  = "Chal"
    case labh  = "Labh"
    case amrit = "Amrit"
    case kaal  = "Kaal"
    case shubh = "Shubh"
    case rog   = "Rog"

    public enum Quality { case good, neutral, bad }

    public var quality: Quality {
        switch self {
        case .amrit, .shubh, .labh: return .good
        case .chal:                 return .neutral
        case .rog, .kaal, .udveg:   return .bad
        }
    }

    public var localizedName: String {
        let key = "choghadiya.\(rawValue.lowercased())"
        let value = NSLocalizedString(key, comment: "")
        // If the bundle doesn't contain the key (e.g. widget bundle has no
        // Localizable.strings yet), NSLocalizedString returns the key itself.
        // Fall back to the raw English name in that case.
        return value == key ? rawValue : value
    }

    public var color: Color {
        switch quality {
        case .good:    return Color("GoodGreen")
        case .neutral: return Color("NeutralYellow")
        case .bad:     return Color("BadRed")
        }
    }
}

/// Order in which Choghadiya cycle through during the day.
/// Standard hora cycle: Udveg → Chal → Labh → Amrit → Kaal → Shubh → Rog → (repeat)
public let choghadiyaDayCycle: [Choghadiya] = [
    .udveg, .chal, .labh, .amrit, .kaal, .shubh, .rog
]

/// Order in which Choghadiya cycle through during the night.
public let choghadiyaNightCycle: [Choghadiya] = [
    .shubh, .amrit, .chal, .rog, .kaal, .labh, .udveg
]
