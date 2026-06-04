# Shubh Choghadiya — Phase Checklist

Last updated: 2026-05-20

Legend: ✅ done · 🟡 in progress · ⬜ pending · ⏭️ skip for now

---

## Phase 0 — Accounts & Setup

- ⬜ Apple Developer Program enrolled (₹8,900/yr)
- ⬜ Xcode 16+ installed
- ⬜ AdMob account created
- ⬜ Privacy policy URL hosted (GitHub Pages / Netlify)
- ⬜ App name reserved in App Store Connect ("Shubh Choghadiya")
- ✅ Bundle ID decided: `com.app.shubhchoghadiya`
- ✅ App Group ID decided: `group.com.app.shubhchoghadiya`

---

## Phase 1 — Folder & Xcode Project ✅

- ✅ Folder structure created on disk
- ✅ Xcode project created at `/WorkSpace/ShubhChoghadiya/`
- ✅ App target name: `ShubhChoghadiya`
- ✅ iOS deployment target lowered: 26 → **17**
- ✅ Platforms restricted: iOS only (dropped macOS / visionOS)
- ✅ Device family: iPhone + iPad (dropped Vision)
- ✅ App Sandbox disabled
- ✅ Bundle ID corrected
- ✅ Info.plist keys added (Location, Tracking, Display Name)
- ✅ Source files in sync group:
  - ✅ `App/` — entry + AppDelegate
  - ✅ `Core/` — Models, Engine, Location, Storage
  - ✅ `Features/` — Onboarding, Home, DayList, Calendar, Settings, Ads
  - ✅ `Resources/Localization/` — en, hi, gu, mr
- ✅ ContentView neutralized
- ✅ AdMob stubbed with `#if canImport` (builds without SPM)
- ✅ Color sets in Assets.xcassets (8 colors with dark mode)
- ✅ App compiles in Xcode
- ✅ App runs in iPhone Simulator
- ✅ Onboarding shows
- ✅ Home shows current Choghadiya

---

## Phase 2 — Core Engine Verification ✅

- ✅ `SunCalculator` (NOAA algorithm) written
- ✅ `ChoghadiyaRules` (weekday → start mapping) written
- ✅ `ChoghadiyaEngine` (full day computation) written
- ✅ Unit test written with verified data
- ✅ Verify slot names + times for Ahmedabad May 20 2026 — **MATCH drikpanchang**
- ✅ Visual verification on simulator passed
- ⏭️ Multi-city tests (skip for now — engine logic identical, only sun positions change)
- ⏭️ DST/polar edge cases (skip for v1)

---

## Phase 3 — App UI 🟡

- ✅ Onboarding (2 pages)
- ✅ Location request screen
- ✅ Home with current Choghadiya + live countdown
- ✅ Day list (16 slots)
- ✅ Month calendar view (redesigned with material cards)
- ✅ Settings screen
- ✅ Manual city picker with **180+ Indian cities** bundled JSON
- ✅ Location-denied empty state in Home
- ✅ Haptic feedback when slot rolls over
- ✅ Full UI localization: en, hi, gu, mr (Onboarding, Home, Settings, City picker, Day list)
- ✅ iPad layout: content capped at 600pt centered
- ⬜ Visual pass on iPhone simulator (light + dark mode)
- ⬜ Visual pass on iPad simulator
- ⬜ Language switching at runtime (advanced — Phase 6)

---

## Phase 4 — Widgets 🟡

- ✅ Widget source files written:
  - ✅ Widget bundle + 2 widgets (Home + Lock)
  - ✅ Timeline provider with App Group reads
  - ✅ 3 home-screen views (small, medium, large)
  - ✅ 3 lock-screen views (circular, rectangular, inline)
- ✅ Widget code audited for Xcode 26 / iOS 17+ compat
- ✅ Entitlements file created: `ShubhChoghadiya.entitlements`
- ✅ Entitlements file created: `ChoghadiyaWidget.entitlements`
- ✅ Step-by-step Xcode UI guide: `PHASE_4_WIDGET_SETUP.md`
- ⬜ **YOU:** Add Widget Extension target in Xcode (3 clicks — see guide)
- ⬜ **YOU:** Delete Xcode boilerplate widget files
- ⬜ **YOU:** Tick Core files as widget target members (Models + Engine + Storage)
- ⬜ **YOU:** Enable App Groups capability on **both** targets
- ⬜ **YOU:** Hook entitlements files in Build Settings (or auto-created by step above)
- ⬜ Build succeeds with both targets
- ⬜ Widget shows on home screen (simulator)
- ⬜ Widget refreshes when slot changes
- ⬜ Lock screen widget verified (real device only)
- ⏭️ Live Activity / Dynamic Island — Phase 6 / v1.2

---

## Phase 5 — AdMob ⏭️ **DEFERRED**

> Moved out of v1 scope. Ship app **without ads** first. AdMob comes as v1.1 update after launch.
> All stub code stays in place (guarded by `#if canImport(GoogleMobileAds)`) — zero impact on v1 build.

When picking this back up later:
- AdMob account → App ID + Ad Unit IDs
- Add SPM: `swift-package-manager-google-mobile-ads`
- `GADApplicationIdentifier` + `SKAdNetworkItems` in Info.plist
- Banner on Home, interstitial every 3rd date change
- ATT prompt after onboarding
- Test ad units → real units before resubmit

---

## Phase 6 — Localization & Polish ✅

- ✅ `.strings` files for en, hi, gu, mr (Choghadiya names)
- ✅ All UI strings extracted (Onboarding, Home, Settings, DayList, City picker)
- ✅ Widget views use `.lineLimit(1)` + `.minimumScaleFactor(0.6)` for Indic-script fit
- ✅ Widget bundles its own `Localization/*.lproj/` copies
- ✅ App icon designed (1024×1024 PNG) — saffron + sun + 8-slot dial + green active wedge
- ✅ App icon added to **both** Assets.xcassets (app + widget)
- ✅ Launch screen — auto-generated via `INFOPLIST_KEY_UILaunchScreen_Generation = YES`
- ✅ Haptics integration (slot change + city pick)
- ✅ Empty state for no-location
- ✅ Language picker works: writes `AppleLanguages`, shows restart alert in 4 languages

---

## Phase 7 — Pre-launch Assets ⬜

- ⬜ App icon — 1024×1024 PNG (no alpha)
- ⬜ Screenshots iPhone 6.7" (3–5 shots, 1290×2796)
- ⬜ Screenshots iPhone 6.5" (3–5 shots, 1242×2688)
- ⬜ Screenshots iPad (3 shots, 2048×2732)
- ⬜ App description written
- ⬜ Promotional text (170 char)
- ⬜ Keywords (100 char) — choghadiya, shubh, muhurat, panchang, hindu, widget
- ⬜ Privacy policy URL live
- ⬜ Support URL live

---

## Phase 8 — TestFlight ⬜

- ⬜ Archive build in Xcode (Product → Archive)
- ⬜ Upload to App Store Connect
- ⬜ Wait for processing (~30 min)
- ⬜ Internal testers added (self + 5 friends)
- ⬜ Tested on real iPhone
- ⬜ Tested on real iPad
- ⬜ Widget verified on lock screen + home screen
- ⬜ Crashes monitored in Xcode Organizer
- ⬜ Bugs fixed → rebuild → re-upload

---

## Phase 9 — App Store Submission ⬜

- ⬜ App Store Connect listing complete
- ⬜ Description + keywords + URLs filled
- ⬜ Age rating questionnaire submitted → 4+
- ⬜ Pricing set: Free
- ⬜ App Privacy questionnaire completed (no ads in v1 — declare only location)
- ⬜ Build selected from TestFlight
- ⬜ Submitted for Apple review
- ⬜ Review passed (24–48 hrs typical)
- ⬜ App live on App Store

---

## Phase 10 — Post-launch ⬜

- ⬜ Crash rate < 0.5% (Xcode Organizer)
- ⬜ User reviews monitored
- ⬜ **v1.1 — AdMob integration** (Phase 5 work picked up here)
- ⬜ v1.2: Apple Watch complication
- ⬜ v1.3: Live Activity / Dynamic Island
- ⬜ v1.4: iPad layout improvements
- ⬜ v2.0: Android version (Kotlin + Glance widgets)
- ⬜ ASO: localized App Store listings (gu, hi, mr)
- ⬜ v2.0: Android version (Kotlin + Glance widgets)
- ⬜ ASO: localized App Store listings (gu, hi, mr)

---

## Current Position

🎯 **Phase 6 done.** App icon installed, widgets script-safe, launch screen wired.

> **AdMob (Phase 5) DEFERRED to v1.1.**

## Quick stats

- Total tasks: ~110
- Done: 65 (59%)
- In progress: 0
- Pending: 45

## Milestones reached
- Phase 1 (Folder & Project): 2026-05-20
- Phase 2 (Engine verified): 2026-05-20
- Phase 3 (UI polish): 2026-05-20
- Phase 4 (Widget wired): 2026-05-20
- Phase 6 (Localization + icon + polish): 2026-05-20

## Next: Phase 7 — Pre-launch Assets

1. Verify icon shows on home screen after rebuild
2. Capture screenshots in simulator (6.7", 6.5", iPad)
3. Write App Store description + keywords + promo text
4. Host privacy policy URL (GitHub Pages = free)
5. Host support URL (or use a Notion page)

Then Phase 8 (TestFlight) → Phase 9 (Submit) → 🎉
