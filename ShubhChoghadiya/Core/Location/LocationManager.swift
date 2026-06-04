//
//  LocationManager.swift
//  Core
//

import Foundation
import CoreLocation
import Combine
import WidgetKit

public final class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    public static let shared = LocationManager()

    @Published public var latitude: Double = 23.0225   // Default: Ahmedabad
    @Published public var longitude: Double = 72.5714
    @Published public var city: String = "Ahmedabad"
    @Published public var authorizationStatus: CLAuthorizationStatus = .notDetermined

    private let manager = CLLocationManager()
    private let geocoder = CLGeocoder()

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyKilometer
        authorizationStatus = manager.authorizationStatus
        loadSaved()
    }

    public func requestPermission() {
        manager.requestWhenInUseAuthorization()
    }

    public func requestLocation() {
        manager.requestLocation()
    }

    public func setManual(latitude: Double, longitude: Double, city: String) {
        self.latitude = latitude
        self.longitude = longitude
        self.city = city
        persist()
        WidgetCenter.shared.reloadAllTimelines()
    }

    // MARK: - Delegate

    public func locationManager(_ manager: CLLocationManager,
                                didChangeAuthorization status: CLAuthorizationStatus) {
        authorizationStatus = status
        if status == .authorizedWhenInUse || status == .authorizedAlways {
            manager.requestLocation()
        }
    }

    public func locationManager(_ manager: CLLocationManager,
                                didUpdateLocations locations: [CLLocation]) {
        guard let loc = locations.first else { return }
        latitude = loc.coordinate.latitude
        longitude = loc.coordinate.longitude
        reverseGeocode(loc)
        persist()
        WidgetCenter.shared.reloadAllTimelines()
    }

    public func locationManager(_ manager: CLLocationManager,
                                didFailWithError error: Error) {
        print("Location error:", error.localizedDescription)
    }

    private func reverseGeocode(_ location: CLLocation) {
        geocoder.reverseGeocodeLocation(location) { [weak self] placemarks, _ in
            if let name = placemarks?.first?.locality {
                DispatchQueue.main.async { self?.city = name; self?.persist() }
            }
        }
    }

    // MARK: - Persistence

    private func persist() {
        let d = AppGroup.defaults
        d.set(latitude, forKey: "loc.lat")
        d.set(longitude, forKey: "loc.lon")
        d.set(city, forKey: "loc.city")
        d.synchronize()   // Flush immediately so widget reads fresh data on real device
    }

    private func loadSaved() {
        let d = AppGroup.defaults
        if d.object(forKey: "loc.lat") != nil {
            latitude = d.double(forKey: "loc.lat")
            longitude = d.double(forKey: "loc.lon")
            city = d.string(forKey: "loc.city") ?? "Ahmedabad"
        }
    }
}
