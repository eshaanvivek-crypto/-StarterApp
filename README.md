# Carnival Firenze Cruise Companion

An independent, fan-made cruise-planning companion inspired by Carnival Firenze. The GitHub Pages website and native SwiftUI iOS app include an illustrative sample itinerary and a packing checklist. Neither connects to bookings or provides live sailing information, and neither is affiliated with Carnival Cruise Line.

## Website

Open the [Firenze Cruise Companion](https://eshaanvivek-crypto.github.io/-StarterApp/) on desktop or mobile. The packing checklist is saved in the current browser.

## Download the iOS app

Visit the [Firenze app download page](https://eshaanvivek-crypto.github.io/-StarterApp/) or download the latest [`Carnival-Firenze.ipa`](https://github.com/eshaanvivek-crypto/-StarterApp/releases/latest/download/Carnival-Firenze.ipa). The IPA is unsigned and must be signed and installed with Sideloadly; it cannot be installed directly from Safari.

## Build on a Mac

1. Open `ios/StarterApp.xcodeproj` in Xcode on a Mac.
2. Select your Apple ID team under **Signing & Capabilities**.
3. Choose an iPhone run destination and press **Run**.

The **Carnival Firenze iOS IPA** GitHub Actions workflow builds an unsigned IPA on macOS when iOS source changes or when started manually. Download the IPA from the workflow run or its release. Use Sideloadly to sign and install it with your Apple ID. App Store and TestFlight distribution require the Apple Developer Program.

All itinerary content is illustrative. Confirm sailing dates, port calls, onboard services, and travel requirements through your booking and official Carnival Cruise Line channels.
