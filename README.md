# WhatsWSH

SwiftUI prototype for local privacy preferences and device-authenticated vault UI.

> Important: This app is a standalone prototype. It does not connect to WhatsApp and cannot modify WhatsApp read receipts, online status, or other in-app behavior on iOS.

## Build

Open `WhatsWSH.xcodeproj` in Xcode and build for an iOS simulator or a properly signed device target.

The GitHub Actions workflow in `.github/workflows/build-unsigned-ipa.yml` attempts an unsigned archive/package. An unsigned IPA is not directly installable on a normal iPhone; it must be signed with a valid provisioning profile and certificate.
