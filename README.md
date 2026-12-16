# StarterApp

LA Weather is a native iOS weather app built with SwiftUI. It shows live conditions and an hourly forecast for Los Angeles using Open-Meteo. The repository contains the Xcode project under `ios/`; there is no web app or PWA. GitHub Pages provides a download page for the latest unsigned IPA.

## Download LA Weather from GitHub Pages

Visit [the LA Weather download page](https://eshaanvivek-crypto.github.io/-StarterApp/) on GitHub Pages and select **Download LA Weather IPA**. The download is the native iOS app package, not a web app. It is unsigned and must be signed and installed with Sideloadly; it cannot be installed directly from Safari.

## Run on iPhone

1. Open `ios/StarterApp.xcodeproj` in Xcode on a Mac.
2. Select your Apple ID team under **Signing & Capabilities**.
3. Choose an iPhone run destination and press **Run**.

## Build an IPA for Sideloadly

The **iOS Sideloadly IPA** workflow builds an unsigned IPA and uploads it as the `StarterApp-IPA` artifact. Run it from the repository's **Actions** tab, then download the artifact from the completed workflow run. Open `StarterApp.ipa` in Sideloadly to sign and install it with your Apple ID.

The IPA is unsigned by design; signing and installation are handled by Sideloadly. App Store and TestFlight distribution require the Apple Developer Program.
