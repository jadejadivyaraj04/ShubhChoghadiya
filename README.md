# Shubh Choghadiya — Xcode Setup

This folder contains all source files. The `.xcodeproj` will be created by you in Xcode (Apple recommends this rather than checking generated project files into git first).

---

## 1. Create the Xcode project

1. Open **Xcode** → File → New → Project
2. iOS → **App** → Next
3. Settings:
   - Product Name: `ShubhChoghadiya`
   - Team: (your Apple Developer team)
   - Organization Identifier: `com.app`
   - Bundle Identifier (auto): `com.app.ShubhChoghadiya`
   - Interface: **SwiftUI**
   - Language: **Swift**
   - Storage: **None**
   - Include Tests: ✅
4. Save the project **INSIDE this folder** so it sits next to the existing source folders.
5. Delete the default `ContentView.swift` Xcode created (we have our own).

---

## 2. Add the source files

In Xcode left sidebar, right-click `ShubhChoghadiya` group → **Add Files to "ShubhChoghadiya"...**
Select these folders one by one and tick **Create groups** + **Add to target: ShubhChoghadiya**:

- `App/` (delete the default `ShubhChoghadiyaApp.swift` Xcode made first)
- `Core/`
- `Features/`
- `Resources/`

For `Tests/`:
- Add to **target: ShubhChoghadiyaTests** instead.

---

## 3. Add the Widget Extension

1. File → New → Target → **Widget Extension**
2. Product Name: `ChoghadiyaWidget`
3. Include Configuration Intent: **NO** (use Static for v1)
4. Activate scheme when prompted: **Yes**
5. Delete the boilerplate `ChoghadiyaWidget.swift` and `ChoghadiyaWidgetBundle.swift` Xcode created
6. Right-click the new `ChoghadiyaWidget` group → Add Files → select **everything under `ShubhChoghadiya/ChoghadiyaWidget/`** → Target: **ChoghadiyaWidget**

### Share Core with the Widget

The widget needs `Core/Models`, `Core/Engine`, and `Core/Storage` files.
Select each `.swift` file under those folders → File Inspector (right panel) → tick **Target Membership: ChoghadiyaWidget** as well as the main app.

---

## 4. App Groups (required so widget reads location)

For **both** the App target AND the Widget target:

1. Project Navigator → target → **Signing & Capabilities** tab
2. `+ Capability` → **App Groups**
3. Click `+` under App Groups
4. Add: `group.com.app.shubhchoghadiya`
5. Tick the checkbox so it's enabled on both targets

---

## 5. Add AdMob via Swift Package Manager

1. File → Add Package Dependencies
2. URL: `https://github.com/googleads/swift-package-manager-google-mobile-ads`
3. Add to **App target only** (NOT widget — Apple rejects ads in widgets)

Then in Xcode, **Info.plist** for the App target:
- `GADApplicationIdentifier` (String) = your AdMob App ID
- `NSUserTrackingUsageDescription` (String) = "Your data will be used to show you personalized ads."
- `NSLocationWhenInUseUsageDescription` (String) = "Location used to compute accurate sunrise & sunset based Choghadiya."
- `SKAdNetworkItems` (Array) — paste Google's full list from https://developers.google.com/admob/ios/ios14

> While developing, keep the **test ad unit IDs** in `BannerAdView.swift`. Swap to your real ones only just before App Store submission.

---

## 6. Asset Catalog

Open `Assets.xcassets`. Add the color sets and AppIcon as listed in `App/Assets.xcassets.README.md`.

For a quick 1024×1024 icon: use [icon.kitchen](https://icon.kitchen) or generate in Figma.

---

## 7. Build & run

1. Select scheme: `ShubhChoghadiya` → run on a **real device** (widgets work poorly in simulator)
2. Grant location permission
3. Long-press home screen → `+` → search "Choghadiya" → add widget
4. Lock the phone → long-press lock screen → Customize → add a Choghadiya lock widget

---

## 8. Run tests

```bash
xcodebuild test -scheme ShubhChoghadiya \
  -destination 'platform=iOS Simulator,name=iPhone 15'
```

Or just press **⌘U** in Xcode.

---

## Folder map

```
ShubhChoghadiya/
├── App/                  → main app entry, AppDelegate
├── Core/
│   ├── Models/           → Choghadiya, ChoghadiyaSlot, DayChoghadiya
│   ├── Engine/           → SunCalculator, ChoghadiyaEngine, ChoghadiyaRules
│   ├── Location/         → LocationManager (CoreLocation)
│   └── Storage/          → AppGroup, SettingsStore
├── Features/
│   ├── Onboarding/       → 2-page intro + location request
│   ├── Home/             → current + countdown
│   ├── DayList/          → 16 slots view
│   ├── Calendar/         → date picker → day view
│   ├── Settings/         → location, language, theme
│   └── Ads/              → BannerAdView, InterstitialAdManager
├── Resources/
│   └── Localization/     → en, hi, gu, mr
├── ChoghadiyaWidget/     → Widget extension target
│   ├── ChoghadiyaWidget.swift  (@main WidgetBundle)
│   ├── Provider/
│   └── Views/            → 3 home + 3 lock-screen variants
└── Tests/
```

---

## Next phase

Once everything compiles and you can see a widget on your real device, ping me and we'll move to **Phase 2 — verify the engine against drikpanchang.com sample dates** and tighten the math.
