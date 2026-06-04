//
//  ChoghadiyaWidgetBundle.swift
//  ChoghadiyaWidget
//

import WidgetKit
import SwiftUI

@main
struct ChoghadiyaWidgetBundle: WidgetBundle {
    var body: some Widget {
        HomeScreenWidget()           // small / medium / large  (configurable)
        LockScreenWidget()           // accessory rectangular / inline
        PanchangLockWidget()         // accessory rectangular / inline (Tithi + Nakshatra)
        DayProgressLockWidget()      // accessory rectangular (remaining good/neutral/bad slots)
        SunriseSunsetLockWidget()    // accessory rectangular + inline (sunrise & sunset)
        ChoghadiyaLiveActivity()     // Dynamic Island / Lock Screen banner
    }
}
