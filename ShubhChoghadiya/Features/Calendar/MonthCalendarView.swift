//
//  MonthCalendarView.swift
//

import SwiftUI

struct MonthCalendarView: View {
    @EnvironmentObject var location: LocationManager
    @State private var selected: Date = Date()

    private var day: DayChoghadiya {
        ChoghadiyaEngine.compute(
            date: selected,
            latitude: location.latitude,
            longitude: location.longitude
        )
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                DatePicker("", selection: $selected, displayedComponents: .date)
                    .datePickerStyle(.graphical)
                    .labelsHidden()
                    .padding(.horizontal)

                slotCard(title: "daylist.day",
                         subtitle: "\(day.sunrise.formatted(date: .omitted, time: .shortened)) → \(day.sunset.formatted(date: .omitted, time: .shortened))",
                         slots: day.daySlots)

                slotCard(title: "daylist.night",
                         subtitle: nil,
                         slots: day.nightSlots)
            }
            .padding(.vertical)
        }
        .background(Color("BackgroundPrimary").ignoresSafeArea())
        .navigationTitle(selected.formatted(date: .abbreviated, time: .omitted))
    }

    @ViewBuilder
    private func slotCard(title: LocalizedStringKey,
                          subtitle: String?,
                          slots: [ChoghadiyaSlot]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(title).font(.headline)
                Spacer()
                if let s = subtitle {
                    Text(s).font(.caption.monospacedDigit())
                        .foregroundStyle(.secondary)
                }
            }
            ForEach(slots) { SlotRow(slot: $0) }
        }
        .padding()
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))
        .padding(.horizontal)
    }
}
