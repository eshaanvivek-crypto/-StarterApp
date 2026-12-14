# StarterApp Native iOS

This folder contains the native SwiftUI app and an openable Xcode project. It is separate from the GitHub Pages PWA in the repository root.

## Run it on an iPhone
1. Install Xcode on a Mac and open `ios/StarterApp.xcodeproj`.
2. Connect an iPhone 13, unlock it, and trust the Mac if prompted.
3. In **Signing & Capabilities**, select your Apple ID team. Keep automatic signing enabled.
4. Select the connected **iPhone 13** as the run destination and press **Run**.

A free Apple ID can install a development build on your own iPhone without a paid Apple Developer membership. Free provisioning is temporary and must be renewed periodically; it is not a permanent distributable `.ipa`.

The target is configured for iPhone only (`TARGETED_DEVICE_FAMILY = 1`) and supports iPhone 13 running iOS 17 or newer.

## Distribution
- App Store/TestFlight distribution requires the paid Apple Developer Program.
- Ad Hoc distribution also requires paid membership, device registration, and provisioning.
- For no-signing/no-cost installation, use the PWA at `https://eshaanvivek-crypto.github.io/-StarterApp/`.

## Free Apple ID IPA release
The `.github/workflows/ios-ipa-release.yml` workflow builds a development-signed IPA and publishes it as a prerelease when manually run. A free Personal Team profile is device-specific and expires after 7 days; include the iPhone's UDID in the profile, and rebuild/re-sign after it expires. This is for installing on registered devices, not App Store distribution.

Before running the workflow, create an Apple Development certificate and export it as a password-protected `.p12`, and obtain a development provisioning profile for `com.eshaanvivek.starterapp` that includes the target iPhone. Add these repository Actions secrets under **Settings > Secrets and variables > Actions**:

- `IOS_TEAM_ID`: the Personal Team identifier shown in Xcode.
- `IOS_CERTIFICATE_BASE64`: base64-encoded `.p12` certificate and private key.
- `IOS_CERTIFICATE_PASSWORD`: the `.p12` export password.
- `IOS_PROVISIONING_PROFILE_BASE64`: base64-encoded `.mobileprovision` file.

Keep the certificate, private key, profile, and passwords in GitHub Actions secrets; do not commit them. After merging this workflow, run **iOS IPA release** from the Actions tab with a new `x.y.z` version. The IPA will be attached to a `ios-v<version>` prerelease. Install it using a sideloading tool such as AltStore or Sideloadly; downloading the IPA alone does not install it on iPhone.

## Current implementation
Native SwiftUI tabs: Home, Courses, Assignments, Inbox, Profile. Assignments have local completion toggles. All school data is fictional demo data.

## Security and Schoology
Do not put Apple account passwords, signing certificates, API private keys, or Schoology credentials in this repository or chat. Real Schoology integration requires authorized API access and a secure backend. Never collect a Schoology password in this demo.
