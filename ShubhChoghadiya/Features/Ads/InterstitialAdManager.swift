//
//  InterstitialAdManager.swift
//
//  No-op stub when GoogleMobileAds package is not installed.
//

import Foundation
import UIKit

final class InterstitialAdManager {
    static let shared = InterstitialAdManager()

    func preload() {
        #if canImport(GoogleMobileAds)
        _RealAds.preload()
        #endif
    }

    func maybeShow(from vc: UIViewController) {
        #if canImport(GoogleMobileAds)
        _RealAds.maybeShow(from: vc)
        #endif
    }
}

#if canImport(GoogleMobileAds)
import GoogleMobileAds

private enum _RealAds {
    private static var ad: GADInterstitialAd?
    private static var dateChangeCount = 0
    private static let delegate = _Delegate()

    static func preload() {
        GADInterstitialAd.load(withAdUnitID: AdUnits.interstitial, request: GADRequest()) { loaded, err in
            if let err = err { print("Interstitial load failed:", err); return }
            ad = loaded
            ad?.fullScreenContentDelegate = delegate
        }
    }

    static func maybeShow(from vc: UIViewController) {
        dateChangeCount += 1
        guard dateChangeCount % 3 == 0, let ad else { return }
        ad.present(fromRootViewController: vc)
    }

    private final class _Delegate: NSObject, GADFullScreenContentDelegate {
        func adDidDismissFullScreenContent(_ ad: GADFullScreenPresentingAd) {
            _RealAds.ad = nil
            _RealAds.preload()
        }
    }
}
#endif
