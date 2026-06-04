# Xcode — Final wiring (do in this order)

All source files are now copied into your project folder. They're on **disk** but Xcode doesn't know about them yet. Follow these steps:

---

## Step 1 — Add files to the App target

In Xcode left sidebar, **right-click the yellow `ShubhChoghadiya` group** (NOT the blue project icon at top).

→ **Add Files to "ShubhChoghadiya"…**

Then in the dialog:
- Navigate to `/Users/bytes-divyarajsinh/WorkSpace/ShubhChoghadiya/ShubhChoghadiya/`
- Select these folders, holding ⌘ to multi-select:
  - `Core`
  - `Features`
  - `Resources`
  - `AppDelegate.swift`
- **At the bottom of the dialog:**
  - ✅ "Copy items if needed" → **UNCHECK** (files are already here)
  - ✅ "Create groups" → **CHECK**
  - Add to targets: ✅ **ShubhChoghadiya** only
- Click **Add**

---

## Step 2 — Delete the placeholder ContentView

- Right-click `ContentView.swift` in the sidebar → **Delete** → **Move to Trash**

---

## Step 3 — Create the Widget Extension

1. Menu: **File → New → Target…**
2. iOS → **Widget Extension** → Next
3. Settings:
   - Product Name: `ChoghadiyaWidget`
   - Include Configuration App Intent: **UNCHECK** (we use static config)
   - Include Live Activity: **UNCHECK** (add later)
   - Project: ShubhChoghadiya
   - Embed in Application: ShubhChoghadiya
4. **Finish** → when asked "Activate ChoghadiyaWidget scheme?" → **Activate**

Xcode will create boilerplate. **Delete all the .swift files Xcode generated** inside the new `ChoghadiyaWidget` group:
- `ChoghadiyaWidget.swift` (Xcode's)
- `ChoghadiyaWidgetBundle.swift`
- `AppIntent.swift` if present
- Right-click each → Delete → Move to Trash

---

## Step 4 — Add our Widget files

Right-click the (now empty) `ChoghadiyaWidget` group → **Add Files to "ShubhChoghadiya"…**

- Navigate to `/Users/bytes-divyarajsinh/WorkSpace/ShubhChoghadiya/ChoghadiyaWidget/`
- Select all files and the `Provider/` and `Views/` subfolders
- "Copy items if needed" → **UNCHECK**
- "Create groups" → **CHECK**
- Add to targets: ✅ **ChoghadiyaWidget** only (NOT the main app)
- **Add**

---

## Step 5 — Share Core files with the Widget

The widget needs access to engine + models + storage. Make them members of both targets.

In Xcode sidebar, expand `Core/` and select these files (⌘-click multi-select):

- `Core/Models/Choghadiya.swift`
- `Core/Models/ChoghadiyaSlot.swift`
- `Core/Models/DayChoghadiya.swift`
- `Core/Engine/SunCalculator.swift`
- `Core/Engine/ChoghadiyaRules.swift`
- `Core/Engine/ChoghadiyaEngine.swift`
- `Core/Storage/AppGroup.swift`

For each selected file, open the **File Inspector** (right panel, ⌥⌘1) → under **Target Membership** → also tick ✅ **ChoghadiyaWidget**.

(Faster: select all 7 at once, then tick the box — applies to all.)

---

## Step 6 — App Groups (so widget reads location)

Do this for **BOTH** targets:

### App target
1. Click blue project icon → select target **ShubhChoghadiya** → tab **Signing & Capabilities**
2. `+ Capability` → search **App Groups** → double-click
3. Under App Groups → click `+` → add: `group.com.app.shubhchoghadiya`
4. Tick the new group's checkbox

### Widget target
1. Same project → select target **ChoghadiyaWidget** → **Signing & Capabilities**
2. `+ Capability` → **App Groups**
3. Tick the **same** `group.com.app.shubhchoghadiya` (it's already created — just enable it)

---

## Step 7 — Add Info.plist keys

Select target **ShubhChoghadiya** → tab **Info** → **Custom iOS Target Properties**.

Click `+` to add each row:

| Key | Type | Value |
|---|---|---|
| Privacy - Location When In Use Usage Description | String | We use your location to calculate sunrise & sunset based Choghadiya. |
| Privacy - Tracking Usage Description | String | Your data will be used to show you personalized ads. |
| Localizations | Array | en, hi, gu, mr (add 4 items) |

> For AdMob keys (`GADApplicationIdentifier`, `SKAdNetworkItems`) — skip for now, add only when you wire AdMob in Step 9.

---

## Step 8 — Compile WITHOUT AdMob first

In `Features/Ads/BannerAdView.swift` AND `Features/Ads/InterstitialAdManager.swift` — comment out:

```swift
// import GoogleMobileAds
```

And in `Features/Home/HomeView.swift`, comment out:

```swift
// VStack { Spacer(); BannerAdView().frame(height: 50) }
```

Also in `App/AppDelegate.swift`, comment out:

```swift
// import GoogleMobileAds
// GADMobileAds.sharedInstance().start(completionHandler: nil)
```

Now press **⌘B** (Build). It should succeed with **0 errors**.

Press **⌘R** to run on simulator.

---

## Step 9 — Add AdMob (do this AFTER app runs)

1. **File → Add Package Dependencies…**
2. URL: `https://github.com/googleads/swift-package-manager-google-mobile-ads`
3. Dependency Rule: **Up to Next Major Version** → 11.0.0
4. Add to target: ✅ **ShubhChoghadiya** only (NOT ChoghadiyaWidget)
5. Wait for SPM to resolve

Then go back to the 4 files in Step 8 and **uncomment** the lines.

Get your AdMob App ID:
- admob.google.com → Apps → Add App → iOS → "Not yet on App Store"
- Copy the App ID (`ca-app-pub-XXXX~XXXX`)
- Paste it into Info.plist as `GADApplicationIdentifier`

---

## Step 10 — Run

- Scheme dropdown (top bar) → select **ShubhChoghadiya** (not the widget)
- Device dropdown → pick **iPhone 15 Pro** simulator
- **⌘R**

Expected:
1. Onboarding screen with "Shubh Choghadiya" + sun icon
2. Tap Continue → location request screen
3. Tap Skip → Home with current Choghadiya for Ahmedabad

To test widget on simulator:
- Long-press empty area on home screen → tap `+` → search "Choghadiya"
- Add the Small/Medium/Large widget

To test lock screen widget: needs **real device** (simulator lock screen widgets are broken on most Xcode versions).

---

## Common errors

| Error | Fix |
|---|---|
| `Cannot find type 'RootView' in scope` | `ShubhChoghadiyaApp.swift` didn't get the new content. Re-read this file — should start with `@UIApplicationDelegateAdaptor` |
| `No such module 'GoogleMobileAds'` | Step 8 — comment AdMob out. Or do Step 9 properly |
| `Cannot find 'AppGroup' in scope` (widget) | Step 5 — tick widget target membership on `AppGroup.swift` |
| Black screen at launch | `BackgroundPrimary` color missing — already added, just clean build (⇧⌘K) and rebuild |
| `'GADBannerView' has no member 'rootViewController'` | iOS 17 API change. Already handled — but if you see this, paste error to me |

Tell me when you reach Step 10 successfully. Then we move to **Phase 2 — verify engine math against drikpanchang.com**.
