//
//  City.swift
//

import Foundation

public struct City: Identifiable, Hashable, Codable {
    public let name: String
    public let state: String
    public let lat: Double
    public let lon: Double

    public var id: String { "\(name)|\(state)" }
}

public enum CityCatalog {
    public static let all: [City] = {
        guard
            let url = Bundle.main.url(forResource: "IndianCities", withExtension: "json"),
            let data = try? Data(contentsOf: url),
            let cities = try? JSONDecoder().decode([City].self, from: data)
        else {
            return []
        }
        return cities.sorted { $0.name < $1.name }
    }()

    public static func search(_ query: String) -> [City] {
        let q = query.lowercased().trimmingCharacters(in: .whitespaces)
        guard !q.isEmpty else { return all }
        return all.filter {
            $0.name.lowercased().contains(q) || $0.state.lowercased().contains(q)
        }
    }
}
