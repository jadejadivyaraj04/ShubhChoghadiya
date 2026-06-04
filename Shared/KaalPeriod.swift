//
//  KaalPeriod.swift
//  Shared
//

import SwiftUI

/// The three classical inauspicious daily periods.
public enum KaalKind: String, CaseIterable, Codable {
    case rahuKaal   = "Rahu Kaal"
    case yamagandam = "Yamagandam"
    case gulika     = "Gulika"

    public var color: Color {
        switch self {
        case .rahuKaal:   return .red
        case .yamagandam: return .orange
        case .gulika:     return .brown
        }
    }

    public var systemImage: String {
        switch self {
        case .rahuKaal:   return "exclamationmark.triangle.fill"
        case .yamagandam: return "moon.fill"
        case .gulika:     return "circle.slash"
        }
    }

    public var localizedName: String {
        let key: String
        switch self {
        case .rahuKaal:   key = "kaal.rahu_kaal"
        case .yamagandam: key = "kaal.yamagandam"
        case .gulika:     key = "kaal.gulika"
        }
        let value = NSLocalizedString(key, comment: "")
        return value == key ? rawValue : value
    }
}

/// One inauspicious time block — start, end, and which kind.
public struct KaalPeriod: Identifiable, Codable, Hashable {
    public let id: UUID
    public let kind: KaalKind
    public let start: Date
    public let end: Date

    public init(kind: KaalKind, start: Date, end: Date) {
        self.id    = UUID()
        self.kind  = kind
        self.start = start
        self.end   = end
    }

    public func contains(_ date: Date) -> Bool {
        date >= start && date < end
    }

    public var duration: TimeInterval { end.timeIntervalSince(start) }
}
