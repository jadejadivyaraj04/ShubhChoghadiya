//
//  ChoghadiyaActivities.swift
//

import Foundation

public struct ActivityItem: Identifiable {
    public let nameKey: String
    public let systemImage: String
    public var id: String { nameKey }
}

extension Choghadiya {

    /// Recommended (do) and cautioned (avoid) activities for this muhurat.
    public var recommendations: (good: [ActivityItem], avoid: [ActivityItem]) {
        switch self {
        case .amrit:
            return (
                good: [
                    .init(nameKey: "activity.travel",    systemImage: "airplane"),
                    .init(nameKey: "activity.business",  systemImage: "briefcase.fill"),
                    .init(nameKey: "activity.marriage",  systemImage: "heart.fill"),
                    .init(nameKey: "activity.education", systemImage: "book.fill"),
                    .init(nameKey: "activity.medicine",  systemImage: "cross.fill"),
                    .init(nameKey: "activity.worship",   systemImage: "hands.sparkles.fill"),
                    .init(nameKey: "activity.new_work",  systemImage: "sparkles"),
                ],
                avoid: []
            )
        case .shubh:
            return (
                good: [
                    .init(nameKey: "activity.marriage",  systemImage: "heart.fill"),
                    .init(nameKey: "activity.worship",   systemImage: "hands.sparkles.fill"),
                    .init(nameKey: "activity.shopping",  systemImage: "cart.fill"),
                    .init(nameKey: "activity.social",    systemImage: "person.2.fill"),
                    .init(nameKey: "activity.education", systemImage: "book.fill"),
                ],
                avoid: []
            )
        case .labh:
            return (
                good: [
                    .init(nameKey: "activity.business",  systemImage: "briefcase.fill"),
                    .init(nameKey: "activity.finance",   systemImage: "banknote.fill"),
                    .init(nameKey: "activity.shopping",  systemImage: "cart.fill"),
                    .init(nameKey: "activity.new_work",  systemImage: "sparkles"),
                ],
                avoid: []
            )
        case .chal:
            return (
                good: [
                    .init(nameKey: "activity.travel",  systemImage: "airplane"),
                    .init(nameKey: "activity.daily",   systemImage: "list.bullet"),
                    .init(nameKey: "activity.social",  systemImage: "person.2.fill"),
                ],
                avoid: [
                    .init(nameKey: "activity.marriage",   systemImage: "heart.fill"),
                    .init(nameKey: "activity.contracts",  systemImage: "doc.fill"),
                    .init(nameKey: "activity.new_work",   systemImage: "sparkles"),
                ]
            )
        case .udveg:
            return (
                good: [
                    .init(nameKey: "activity.government", systemImage: "building.columns.fill"),
                ],
                avoid: [
                    .init(nameKey: "activity.business",  systemImage: "briefcase.fill"),
                    .init(nameKey: "activity.travel",    systemImage: "airplane"),
                    .init(nameKey: "activity.marriage",  systemImage: "heart.fill"),
                    .init(nameKey: "activity.new_work",  systemImage: "sparkles"),
                ]
            )
        case .kaal:
            return (
                good: [],
                avoid: [
                    .init(nameKey: "activity.marriage",  systemImage: "heart.fill"),
                    .init(nameKey: "activity.business",  systemImage: "briefcase.fill"),
                    .init(nameKey: "activity.finance",   systemImage: "banknote.fill"),
                    .init(nameKey: "activity.travel",    systemImage: "airplane"),
                    .init(nameKey: "activity.new_work",  systemImage: "sparkles"),
                ]
            )
        case .rog:
            return (
                good: [
                    .init(nameKey: "activity.medicine", systemImage: "cross.fill"),
                ],
                avoid: [
                    .init(nameKey: "activity.business",  systemImage: "briefcase.fill"),
                    .init(nameKey: "activity.travel",    systemImage: "airplane"),
                    .init(nameKey: "activity.marriage",  systemImage: "heart.fill"),
                    .init(nameKey: "activity.social",    systemImage: "person.2.fill"),
                ]
            )
        }
    }
}
