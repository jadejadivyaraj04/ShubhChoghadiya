//
//  SettingsView.swift
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var settings: SettingsStore
    @EnvironmentObject var location: LocationManager
    @State private var showCityPicker = false
    @State private var showRestartAlert = false

    var body: some View {
        Form {
            Section {
                LabeledContent {
                    Text(location.city)
                        .foregroundStyle(.primary)
                } label: {
                    Label("settings.city", systemImage: "map.fill")
                        .foregroundStyle(.blue)
                }
                
                LabeledContent {
                    Text(String(format: "%.4f", location.latitude))
                        .monospacedDigit()
                } label: {
                    Label("settings.lat", systemImage: "location.north.line.fill")
                        .foregroundStyle(.secondary)
                }
                
                LabeledContent {
                    Text(String(format: "%.4f", location.longitude))
                        .monospacedDigit()
                } label: {
                    Label("settings.lon", systemImage: "location.north.line.fill")
                        .foregroundStyle(.secondary)
                }
                
                Button {
                    location.requestLocation()
                } label: {
                    Label("settings.use_gps", systemImage: "location.circle.fill")
                }
                
                Button {
                    showCityPicker = true
                } label: {
                    Label("settings.pick_city", systemImage: "magnifyingglass.circle.fill")
                }
            } header: {
                Text("settings.location")
            }
            
            Section {
                Picker(selection: Binding(
                    get: { settings.themePreference },
                    set: { settings.themePreference = $0 })) {
                    Text("settings.theme.system").tag(ThemePreference.system)
                    Text("settings.theme.light").tag(ThemePreference.light)
                    Text("settings.theme.dark").tag(ThemePreference.dark)
                } label: {
                    Label("settings.theme", systemImage: "circle.lefthalf.filled")
                        .foregroundStyle(.purple)
                }
            } header: {
                Text("settings.appearance")
            }
            
            Section {
                Picker(selection: Binding(
                    get: { settings.languageCode },
                    set: { newCode in
                        guard newCode != settings.languageCode else { return }
                        settings.languageCode = newCode
                        showRestartAlert = true
                    })) {
                    Text("English").tag("en")
                    Text("हिन्दी").tag("hi")
                    Text("ગુજરાતી").tag("gu")
                    Text("मराठी").tag("mr")
                    Text("தமிழ்").tag("ta")
                    Text("తెలుగు").tag("te")
                    Text("ಕನ್ನಡ").tag("kn")
                    Text("বাংলা").tag("bn")
                    Text("ਪੰਜਾਬੀ").tag("pa")
                } label: {
                    Label("settings.language", systemImage: "globe")
                        .foregroundStyle(.green)
                }
            } header: {
                Text("settings.language")
            } footer: {
                Text("settings.language.restart_hint")
            }
            
            Section {
                LabeledContent {
                    Text("1.0.0")
                        .foregroundStyle(.secondary)
                } label: {
                    Label("settings.version", systemImage: "info.circle.fill")
                        .foregroundStyle(.gray)
                }
                
                Link(destination: URL(string: "https://example.com/privacy")!) {
                    Label("settings.privacy", systemImage: "lock.shield.fill")
                }
            } header: {
                Text("settings.about")
            }
        }
        .navigationTitle("settings.title")
        .navigationBarTitleDisplayMode(.large)
        .sheet(isPresented: $showCityPicker) {
            CityPickerView()
        }
        .alert("settings.restart.title",
               isPresented: $showRestartAlert) {
            Button("settings.restart.ok", role: .cancel) {}
        } message: {
            Text("settings.restart.body")
        }
    }
}
