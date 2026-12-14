# NightApp

SwiftUI night clock for iPad. The project is generated with XcodeGen from `project.yml`.

## Build an installable IPA

The GitHub Actions workflow is `.github/workflows/build-ipa.yml`. It runs on pushes to `main` that change the app, and can also be started manually from **Actions → Build iPad IPA → Run workflow**.

Before running it, add these repository Actions secrets:

- `IOS_CERTIFICATE_BASE64`: base64-encoded Apple Distribution certificate exported as a password-protected `.p12`.
- `IOS_CERTIFICATE_PASSWORD`: password for that `.p12`.
- `IOS_PROVISIONING_PROFILE_BASE64`: base64-encoded Ad Hoc provisioning profile.
- `APPLE_TEAM_ID`: Apple Developer Team ID.
- `KEYCHAIN_PASSWORD`: temporary password used by the CI keychain.

The provisioning profile must be named **NightApp Ad Hoc**, use bundle ID `dev.eksemekse.nightapp`, include the matching Apple Distribution certificate, and include the iPad UDIDs on which the IPA will be installed. An Ad Hoc IPA cannot be installed on devices that are not in that profile.

On macOS, base64-encode the files with:

```sh
base64 -i signing.p12 | pbcopy
base64 -i profile.mobileprovision | pbcopy
```

After a successful run, download the `NightApp-iPad-IPA` artifact from the workflow run. The artifact is retained for 14 days.

## Current implementation

- Large digital clock and date.
- Configurable sleep and wake times, with an in-app night dimming overlay.
- Morning greeting while the app is open at the configured wake time.
- Custom shortcut buttons with SF Symbols icons; shortcut names and icons persist locally.
- Shortcut taps show the current date and time.
- Local weather via device location and Open-Meteo.

## iOS limitations

iPadOS does not let a normal third-party app change system-wide display brightness, force the device to wake after the screen has locked, or guarantee that code runs at a scheduled time while suspended. The dimming and morning greeting therefore operate inside the app while it is active. The app currently requests location permission to retrieve local weather.

The interface uses SwiftUI materials for a frosted-glass appearance. The SF Symbols picker uses Apple's system symbol library; it does not provide Apple's trademark logo as a selectable app icon.
