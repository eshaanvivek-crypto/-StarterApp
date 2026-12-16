# LA Weather for iOS

This folder contains the native SwiftUI app and its Xcode project.

## Run it on iPhone or iPad
1. Install Xcode on a Mac and open `ios/StarterApp.xcodeproj`.
2. Connect an iPhone or iPad, unlock it, and trust the Mac if prompted.
3. In **Signing & Capabilities**, select your Apple ID team. Keep automatic signing enabled.
4. Select the connected device as the run destination and press **Run**.

A free Apple ID can install a development build on your own iPhone without a paid Apple Developer membership. Free provisioning is temporary and must be renewed periodically; it is not a permanent distributable `.ipa`.

The app supports iPhone and iPad running iOS 17 or newer, including iPad (10th generation). Its layout adapts to wide screens and iPad multitasking.

## Distribution
- App Store/TestFlight distribution requires the paid Apple Developer Program.
- Ad Hoc distribution also requires paid membership, device registration, and provisioning.

## Sideloadly IPA
The **iOS Sideloadly IPA** workflow builds an unsigned `StarterApp.ipa` for a physical iPhone and uploads it as the `StarterApp-IPA` Actions artifact. It runs automatically when iOS source changes or can be started manually from the repository's **Actions** tab. Download the artifact from the completed workflow run, extract `StarterApp.ipa`, then open it in Sideloadly and sign/install it with your Apple ID. The IPA is unsigned by design; signing and installation are handled by Sideloadly.

## Current implementation
The app loads current conditions, a 24-hour forecast, and a 10-day forecast. Apple WeatherKit is used when the app's Apple Developer App ID has the WeatherKit capability enabled and the signed build has its matching entitlement. Otherwise, the app falls back to Open-Meteo and identifies that source in the interface. WeatherKit data includes Apple's required attribution and legal link.

Search for cities, neighborhoods, and landmarks with Apple MapKit; selected locations are saved on the device and can be switched with the animated Liquid Glass location control. Weather refreshes on launch, every five minutes while the app is active, when the app returns to the foreground, and on pull-to-refresh. Weather conditions choose a matching scenic photo background, with a contrast overlay behind the forecast.

The layout stacks vertically in portrait and changes to a compact two-column dashboard on wide landscape iPad screens, including the 10th-generation iPad in landscape; it remains scrollable when the available height is constrained. Liquid Glass is used for controls on iOS 26 and later, with a compatible material fallback on earlier iOS versions.
