# Info.plist keys to add in Xcode (App target)

| Key | Type | Value |
|---|---|---|
| `NSLocationWhenInUseUsageDescription` | String | "We use your location to calculate accurate sunrise & sunset based Choghadiya." |
| `NSUserTrackingUsageDescription` | String | "Your data will be used to show you personalized ads." |
| `GADApplicationIdentifier` | String | `ca-app-pub-XXXXXXXXXXXXXXXX~XXXXXXXXXX` (from AdMob) |
| `SKAdNetworkItems` | Array | Paste Google's list from https://developers.google.com/admob/ios/ios14 |
| `CFBundleLocalizations` | Array | en, hi, gu, mr |
| `UIBackgroundModes` | Array | (optional) `processing` for widget refresh |

## App Groups capability

- Add capability **App Groups** to both **App** and **Widget** targets
- Group ID: `group.com.app.shubhchoghadiya`

## Required entitlements

- Push Notifications: NOT needed for v1
- Background Modes: NOT needed unless you add Live Activity later
