# Whats WSH iOS v0.4 — Native SwiftUI starter

This repository contains a native iOS SwiftUI prototype.

## Included
- Home, Privacy, Vault, and Activity tabs
- Local preference persistence with UserDefaults
- Device authentication with Face ID / passcode through LocalAuthentication
- Local activity log

## Important limitations
- This standalone app does not connect to WhatsApp.
- It cannot change WhatsApp read receipts, online status, or last seen on iOS.
- The Vault is currently an authentication demo; encrypted file storage is not implemented.
- The workflow produces an unsigned IPA container only. It is not installable until signed with a valid Apple certificate and provisioning profile.

## Build
Open `WhatsWSH.xcodeproj` in Xcode, select an iOS simulator or signed device target, then build.

## Cloud build
The GitHub Actions workflow at `.github/workflows/build-unsigned-ipa.yml` runs on pushes to `main`. It packages `WhatsWSH-unsigned.ipa` as the artifact `WhatsWSH-unsigned-ipa`.
