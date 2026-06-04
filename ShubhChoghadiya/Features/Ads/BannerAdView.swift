//
//  BannerAdView.swift
//
//  AdMob integration is auto-disabled when GoogleMobileAds SPM package is not installed.
//  To enable:
//    1. File → Add Package Dependencies → https://github.com/googleads/swift-package-manager-google-mobile-ads
//    2. Rebuild — the #if canImport blocks light up automatically.
//

import SwiftUI

enum AdUnits {
    /// Google's official TEST IDs. Replace with your real IDs before App Store submit.
    static let banner = "ca-app-pub-3940256099942544/2934735716"
    static let interstitial = "ca-app-pub-3940256099942544/4411468910"
}

struct BannerAdView: View {
    var body: some View {
        #if canImport(GoogleMobileAds)
        _RealBanner()
        #else
        EmptyView()
        #endif
    }
}

#if canImport(GoogleMobileAds)
import GoogleMobileAds

private struct _RealBanner: UIViewRepresentable {
    func makeUIView(context: Context) -> GADBannerView {
        let banner = GADBannerView(adSize: GADAdSizeBanner)
        banner.adUnitID = AdUnits.banner
        banner.rootViewController = UIApplication.shared
            .connectedScenes
            .compactMap { ($0 as? UIWindowScene)?.keyWindow?.rootViewController }
            .first
        banner.load(GADRequest())
        return banner
    }
    func updateUIView(_ uiView: GADBannerView, context: Context) {}
}
#endif
