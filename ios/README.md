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
The app loads current conditions and the next six hours of weather for central Los Angeles from the Open-Meteo API. It refreshes on launch, every 15 minutes while open, and on pull-to-refresh. The API request uses Los Angeles coordinates and local time, and the app credits Open-Meteo in the interface.

Liquid Glass is used only for the refresh control on iOS 26 and later; standard SwiftUI content surfaces remain in the content layer, with a compatible fallback for earlier iOS versions.
