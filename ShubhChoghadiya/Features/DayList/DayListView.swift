//
//  DayListView.swift
//

import SwiftUI

struct DayListView: View {
    let day: DayChoghadiya
    let kaal: DayKaal?
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 24, pinnedViews: [.sectionHeaders]) {
                    
                    // Day Section
                    Section {
                        VStack(spacing: 12) {
                            ForEach(day.daySlots) { SlotRow(slot: $0) }
                        }
                        .padding(.horizontal)
                    } header: {
                        SectionHeader(
                            title: NSLocalizedString("daylist.day", comment: ""),
                            icon: "sun.max.fill",
                            timeRange: "\(day.sunrise.formatted(date: .omitted, time: .shortened)) → \(day.sunset.formatted(date: .omitted, time: .shortened))",
                            color: Color("AccentSaffron")
                        )
                    }
                    
                    // Night Section
                    Section {
                        VStack(spacing: 12) {
                            ForEach(day.nightSlots) { SlotRow(slot: $0) }
                        }
                        .padding(.horizontal)
                        .padding(.bottom, 32)
                    } header: {
                        SectionHeader(
                            title: NSLocalizedString("daylist.night", comment: ""),
                            icon: "moon.stars.fill",
                            timeRange: nil,
                            color: .indigo
                        )
                    }
                }
                .padding(.top, 16)
            }
            .background(Color("BackgroundPrimary").ignoresSafeArea())
            .navigationTitle(day.date.formatted(date: .abbreviated, time: .omitted))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    ShareLink(item: ChoghadiyaShareBuilder.build(day: day, kaal: kaal)) {
                        Image(systemName: "square.and.arrow.up")
                            .font(.title3)
                            .foregroundStyle(.secondary)
                            .padding(8)
                            .background(.ultraThinMaterial, in: Circle())
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title3)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
    }
}

struct SectionHeader: View {
    let title: String
    let icon: String
    let timeRange: String?
    let color: Color
    
    var body: some View {
        HStack {
            Label {
                Text(title).font(.title3.weight(.bold))
            } icon: {
                Image(systemName: icon).foregroundStyle(color)
            }
            Spacer()
            if let tr = timeRange {
                Text(tr)
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color(UIColor.tertiarySystemFill), in: Capsule())
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(
            Rectangle()
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.05), radius: 5, y: 5)
        )
    }
}

struct SlotRow: View {
    let slot: ChoghadiyaSlot
    var body: some View {
        HStack(spacing: 16) {
            Circle()
                .fill(slot.name.color)
                .frame(width: 12, height: 12)
                .shadow(color: slot.name.color.opacity(0.5), radius: 4, x: 0, y: 2)
            
            Text(slot.name.localizedName)
                .font(.headline)
                .foregroundStyle(.primary)
            
            Spacer()
            
            VStack(alignment: .trailing) {
                Text("\(slot.start.formatted(date: .omitted, time: .shortened))")
                    .foregroundStyle(.primary)
                Text("\(slot.end.formatted(date: .omitted, time: .shortened))")
                    .foregroundStyle(.secondary)
            }
            .font(.subheadline.monospacedDigit())
        }
        .padding()
        .background(Color(UIColor.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .strokeBorder(Color(UIColor.separator).opacity(0.5), lineWidth: 0.5)
        )
    }
}
