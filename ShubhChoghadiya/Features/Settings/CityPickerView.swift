//
//  CityPickerView.swift
//

import SwiftUI

struct CityPickerView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var location: LocationManager
    @State private var query: String = ""

    private var results: [City] { CityCatalog.search(query) }

    var body: some View {
        NavigationStack {
            List(results) { city in
                Button {
                    location.setManual(latitude: city.lat,
                                       longitude: city.lon,
                                       city: city.name)
                    UISelectionFeedbackGenerator().selectionChanged()
                    dismiss()
                } label: {
                    HStack(spacing: 16) {
                        Image(systemName: "mappin.and.ellipse")
                            .foregroundStyle(.blue)
                            .font(.title3)
                            
                        VStack(alignment: .leading, spacing: 4) {
                            Text(city.name)
                                .font(.headline)
                                .foregroundStyle(.primary)
                            Text(city.state)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
            .listStyle(.insetGrouped)
            .searchable(text: $query, prompt: Text("city.search"))
            .navigationTitle("city.choose")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.secondary)
                            .font(.title3)
                    }
                }
            }
        }
    }
}
