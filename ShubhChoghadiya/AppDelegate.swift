//
//  AppDelegate.swift
//  ShubhChoghadiya
//

import UIKit
import AppTrackingTransparency

final class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        #if canImport(GoogleMobileAds)
        GoogleMobileAdsBootstrap.start()
        #endif
        return true
    }

    static func requestTrackingAuthorization() {
        if #available(iOS 14.5, *) {
            ATTrackingManager.requestTrackingAuthorization { _ in }
        }
    }
}

#if canImport(GoogleMobileAds)
import GoogleMobileAds
enum GoogleMobileAdsBootstrap {
    static func start() { GADMobileAds.sharedInstance().start(completionHandler: nil) }
}
#endif
