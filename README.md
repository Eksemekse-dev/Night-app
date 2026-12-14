# NightApp

SwiftUI night clock for iPad. The project is generated with XcodeGen from `project.yml`.

## Build an unsigned IPA

The GitHub Actions workflow is `.github/workflows/build-ipa.yml`. It runs on pushes to `main` that change the app, and can also be started manually from **Actions → Build unsigned iPad IPA → Run workflow**.

No Apple Developer account, signing certificate, provisioning profile, or GitHub Actions secrets are required to build the unsigned IPA.

After a successful run, download the **NightApp-iPad-unsigned-IPA** artifact from the workflow run. The artifact is retained for 14 days.

The app bundle identifier is `dev.nightapp.clock`. The workflow builds the app with code signing disabled, then packages the resulting `.app` directory into an IPA archive.

**Installation note:** an unsigned IPA is a build package, not an install-ready signed app. iPadOS will not install it directly through normal methods. It must be signed with a suitable certificate and provisioning profile (or signed by a compatible sideloading tool) for the target iPad.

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
