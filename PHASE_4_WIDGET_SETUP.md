# Phase 4 — Widget Extension Setup

All Swift files, entitlements, and color assets are already in place. You just need to wire the Widget Extension target in Xcode (Xcode 26 makes this easy).

---

## Step 1 — Add Widget Extension target

1. In Xcode: **File → New → Target…** (`⌘⇧N`)
2. Filter: **Widget Extension** (iOS)
3. Click **Next**
4. Settings:
   - Product Name: **ChoghadiyaWidget** *(must match folder name)*
   - Team: your Apple ID (or "None")
   - Bundle Identifier: leave default → `com.app.shubhchoghadiya.ChoghadiyaWidget`
   - Include Configuration App Intent: **UNCHECK** (we use static config)
   - Include Live Activity: **UNCHECK** (add later in v1.2)
   - Project: **ShubhChoghadiya**
   - Embed in Application: **ShubhChoghadiya**
5. Click **Finish**
6. Popup "Activate ChoghadiyaWidget scheme?" → **Activate**

Xcode now creates `ChoghadiyaWidget/` folder with boilerplate files.

---

## Step 2 — Replace boilerplate with our code

Xcode creates these defaults inside the new folder. **Delete them all** (right-click → Delete → Move to Trash):

- `ChoghadiyaWidget.swift`
- `ChoghadiyaWidgetBundle.swift`
- `AppIntent.swift` (if present)
- `ChoghadiyaWidgetControl.swift` (if present)
- `ChoghadiyaWidgetLiveActivity.swift` (if present)
- `Info.plist` (Xcode 26 auto-generates anyway)

**DO NOT** delete the `Assets.xcassets` Xcode created for the widget — keep it.

Now our real widget files at `/WorkSpace/ShubhChoghadiya/ChoghadiyaWidget/` already exist. Xcode's File System Sync should auto-include them since the target name matches the folder.

If they don't appear automatically:
- Right-click the `ChoghadiyaWidget` group in Project Navigator → **Add Files to "ShubhChoghadiya"…**
- Select all files inside `/WorkSpace/ShubhChoghadiya/ChoghadiyaWidget/`
- "Copy items if needed" → **UNCHECK**
- Add to targets: ✅ **ChoghadiyaWidget** only

---

## Step 3 — Share Core code with widget

The widget needs Models, Engine, and Storage. Select these files (⌘-click multi-select in Project Navigator):

- `Core/Models/Choghadiya.swift`
- `Core/Models/ChoghadiyaSlot.swift`
- `Core/Models/DayChoghadiya.swift`
- `Core/Engine/SunCalculator.swift`
- `Core/Engine/ChoghadiyaRules.swift`
- `Core/Engine/ChoghadiyaEngine.swift`
- `Core/Storage/AppGroup.swift`

For each (or all-at-once if Xcode allows multi-select):
- Open **File Inspector** (right panel, `⌥⌘1`)
- Under **Target Membership** → tick ✅ **ChoghadiyaWidget**
  (keep ✅ ShubhChoghadiya too)

> Note: synchronized groups in Xcode 26 sometimes prevent target-checkbox on individual files. If that's the case, you'll need to make `Core` a regular group (not sync) OR move shared files into a folder that's added to both targets. Tell me which behavior you see.

---

## Step 4 — App Groups capability (CRITICAL)

App AND widget must share the same App Group so the widget can read your location.

### On App target

1. Click blue project icon → select target **ShubhChoghadiya**
2. Tab **Signing & Capabilities**
3. Click **+ Capability** → search **App Groups** → double-click
4. Under App Groups → click `+` (small plus button)
5. Type: `group.com.app.shubhchoghadiya`
6. Tick the new group's checkbox

### On Widget target

1. Select target **ChoghadiyaWidget**
2. Tab **Signing & Capabilities**
3. Click **+ Capability** → **App Groups**
4. The same group should be auto-listed → tick it

---

## Step 5 — Add entitlements files (I created them)

For each target → **Signing & Capabilities** → search field **"Code Signing Entitlements"** in **Build Settings**:

- App target: set to `ShubhChoghadiya/ShubhChoghadiya.entitlements`
- Widget target: set to `ChoghadiyaWidget/ChoghadiyaWidget.entitlements`

If Xcode already created entitlements files when you added App Groups in Step 4 → just verify they contain `group.com.app.shubhchoghadiya` and you're done.

---

## Step 6 — Build

1. Top scheme selector → **ShubhChoghadiya** (not the widget scheme)
2. Device → iPhone 15 Pro simulator
3. **⌘B**

If you see compile errors in widget files about missing types (e.g. "Cannot find 'ChoghadiyaEngine'") → go back to Step 3, you missed a target-membership tick.

---

## Step 7 — Add widget on simulator

1. ⌘R to run the app
2. Long-press empty space on Home Screen
3. Tap `+` (top-left)
4. Search **"Choghadiya"**
5. You should see:
   - **Choghadiya** (small / medium / large)
   - **Choghadiya Lock** (circular / rectangular / inline)
6. Add the medium home widget
7. It should show: **Current slot name + countdown + next 3**

If it shows "Placeholder" forever → the timeline provider can't read location. Open the app once with location granted, kill, reopen home screen.

For **lock screen widgets** in simulator — they're flaky. Test on real device for real verification.

---

## Step 8 — Tell me when it works

Ping me with:
- ✅ "Widget shows on home screen"
- ❌ paste any compile error

Then we move to **Phase 5 — real AdMob integration**.
