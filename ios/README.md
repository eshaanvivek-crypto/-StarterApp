# Carnival Firenze Cruise Companion

This folder contains the native SwiftUI app and its Xcode project. The app is an independent planning concept, not an official Carnival product. It has no booking integration or live itinerary data.

## Run it on iPhone or iPad
1. Install Xcode on a Mac and open `ios/StarterApp.xcodeproj`.
2. Connect an iPhone or iPad, unlock it, and trust the Mac if prompted.
3. In **Signing & Capabilities**, select your Apple ID team. Keep automatic signing enabled.
4. Select the connected device as the run destination and press **Run**.

A free Apple ID can install a development build on your own iPhone without a paid Apple Developer membership. Free provisioning is temporary and must be renewed periodically; it is not a permanent distributable `.ipa`.

The app supports iPhone and iPad running iOS 17 or newer.

## Distribution
- App Store/TestFlight distribution requires the paid Apple Developer Program.
- Ad Hoc distribution also requires paid membership, device registration, and provisioning.

## Sideloadly IPA
The **Carnival Firenze iOS IPA** workflow builds an unsigned `Carnival-Firenze.ipa` for a physical iPhone and publishes it as a workflow artifact and release asset. It runs automatically when iOS source changes or can be started manually from the repository's **Actions** tab. Download the IPA from the completed workflow run or release, then open it in Sideloadly and sign/install it with your Apple ID.

## Current implementation
The app includes a ship-inspired landing page, an illustrative four-day sample itinerary, a ship information page, and a packing checklist that is saved on-device. It runs without a network connection; dates, routes, ship information, and services are not live data and should be verified with official Carnival channels.
