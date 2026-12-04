//
//  LocationManager.swift
//  SnapSpend
//
//  Created by Rafael Eskinazi on 12/3/26.
//

import Foundation
import CoreLocation

// Gets the phone's location once, to save where an expense was added
@Observable
class LocationManager: NSObject, CLLocationManagerDelegate {

    var location: CLLocation?

    private let manager = CLLocationManager()

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
    }

    // Asks for permission the first time, then asks for one location
    func requestLocation() {
        switch manager.authorizationStatus {
        case .notDetermined:
            manager.requestWhenInUseAuthorization()
        case .authorizedWhenInUse, .authorizedAlways:
            manager.requestLocation()
        default:
            // The user said no, the expense is saved without a location
            break
        }
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        if manager.authorizationStatus == .authorizedWhenInUse || manager.authorizationStatus == .authorizedAlways {
            manager.requestLocation()
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        location = locations.last
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("Error getting the location: \(error)")
    }
}
