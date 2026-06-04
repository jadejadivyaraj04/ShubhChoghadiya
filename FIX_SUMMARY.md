# What I Just Fixed

## Project settings (`project.pbxproj`)
| Before | After |
|---|---|
| iOS deployment target = **26.0** | **17.0** (wider device support) |
| Bundle ID = `com.app.shubhChoghadiya.ShubhChoghadiya` | `com.app.shubhchoghadiya` |
| Platforms = iOS + Mac + visionOS + xrsimulator | iOS only |
| Devices = iPhone + iPad + Vision | iPhone + iPad |
| `ENABLE_APP_SANDBOX = YES` | `NO` (iOS doesn't need it) |
| `SDKROOT = auto` | `iphoneos` |
| (added) Info.plist keys | Location + Tracking + Display Name |

## Source code
- **All AdMob imports guarded** with `#if canImport(GoogleMobileAds)` — project builds with OR without the SPM package
- **HomeView**: banner moved inside ZStack (NavigationStack can only have one root child)
- **AppDelegate**: AdMob init guarded

## What you DON'T need to do anymore
- ❌ Drag files into Xcode (sync groups handle it)
- ❌ Comment out AdMob lines (already auto-disabled until you add SPM)
- ❌ Delete ContentView manually (it's neutralized to empty)

---

## Now: BUILD AND RUN

1. **Close Xcode** completely (`⌘Q`)
2. Reopen: `/Users/bytes-divyarajsinh/WorkSpace/ShubhChoghadiya/ShubhChoghadiya.xcodeproj`
3. Top bar device dropdown → **iPhone 15 Pro** (or any simulator)
4. Scheme → **ShubhChoghadiya**
5. Press **⌘B** (build)

### If build succeeds
Press **⌘R** to run.
You should see:
- Splash → Onboarding ("Shubh Choghadiya" with sun icon)
- Tap Continue → Location screen
- Tap "Skip — use Ahmedabad" → Home screen with current Choghadiya

### If build fails
Copy the **first error** in the issue navigator (⌘5) and paste it to me. Don't paste warnings — only errors (red dots).

---

## Still TODO (later phases)

| Phase | What | When |
|---|---|---|
| Widget target | Create via `File → New → Target → Widget Extension` | After app runs |
| App Groups | Add capability when widget exists | With widget |
| Entitlements file | Auto-created when you add App Groups capability | With widget |
| Engine verification | Test against drikpanchang.com sample dates | Phase 2 |
| AdMob SPM | Add package + AdMob App ID | Phase 5 |
| App icon | 1024×1024 PNG into Assets.xcassets/AppIcon | Before App Store |
| Screenshots | 5 per device size | Before App Store |

Tell me build result and we move on.
