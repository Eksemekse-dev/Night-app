# NightApp

SwiftUI night clock for iPad. The project is generated with XcodeGen from `project.yml`.

## Build an unsigned IPA on your Mac

Requirements:
- macOS with Xcode installed (Xcode 26 is recommended if you want to build using the iOS 26 SDK).
- Xcode Command Line Tools selected.
- Homebrew and XcodeGen.

Install XcodeGen if needed:

```bash
brew install xcodegen
```

Clone the repository and run the build script:

```bash
git clone https://github.com/Eksemekse-dev/Night-app.git
cd Night-app
bash scripts/build-unsigned-ipa.sh
```

The script generates the Xcode project, builds a Release app for a generic iOS device with code signing disabled, and packages it as:

```
build/NightApp-unsigned.ipa
```

The app bundle identifier is `dev.nightapp.clock`. The current minimum deployment target is iOS 17.0. The SDK used for compiling comes from the installed Xcode; using Xcode 26 means compiling with the iOS 26 SDK, while still allowing iOS 17+ devices unless the deployment target is changed.

No Apple Developer account, signing certificate, provisioning profile, or GitHub Actions secrets are required to create the unsigned IPA.

**Installation note:** an unsigned IPA is a build package, not an install-ready signed app. iPadOS will not install it directly through normal methods. It must be signed with a suitable certificate and provisioning profile (or signed by a compatible sideloading tool) for the target iPad.

## GitHub Actions

The workflow is `.github/workflows/build-ipa.yml`. It builds the same unsigned IPA on GitHub Actions. You can start it from **Actions → Build unsigned iPad IPA → Run workflow**. After a successful run, download the **NightApp-iPad-unsigned-IPA** artifact. It is retained for 14 days.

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
