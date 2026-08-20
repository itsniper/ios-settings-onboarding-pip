# ios-settings-onboarding-pip

A runnable iOS demo of a floating keyboard-setup card that stays on top of Settings.

Inspired by the [Wispr](https://wisprflow.ai) iOS app’s onboarding overlay that remains visible while you enable the keyboard in Settings. This is an independent demo, not affiliated with Wispr.

![Floating setup card over iOS Settings](screenshot.jpg)

On iOS 16+ Picture in Picture is composited out of process, so injecting UIKit into `PGHostedWindow` never appears in the floating window. This app uses Apple’s **video-call PiP content controller** and also paints the step card into **sample buffers** so the remote compositor has real pixels.

1. Tap **Open Settings with floating guide**.
2. A video-call PiP session starts with `GuidePipViewController` as its content.
3. The same card is rendered to `CMSampleBuffer`s and enqueued on an `AVSampleBufferDisplayLayer`.
4. Settings opens while the dark four-step card stays on top.
5. A dummy **Flow Guide** keyboard extension is included so you can add it and turn on **Allow Full Access**.

## Run on a device (the real overlay)

PiP cannot float over Settings in Simulator. Use a physical iPhone:

1. Open `SettingsOverlay.xcodeproj` in Xcode.
2. Select your development team on the **SettingsOverlay** and **SettingsOverlayKeyboard** targets.
3. Plug in your iPhone, choose it as the run destination, and Run.
4. Tap **Open Settings with floating guide**.
5. In Settings → General → Keyboard → Keyboards, add **Flow Guide** and enable **Allow Full Access**, following the floating card.
6. Return to the app. Drag or close the PiP window as needed.

Required capability: **Background Modes → Audio** (already in `Info.plist`). iOS needs an active playback session for PiP to stay alive in the background.

## Run in Simulator

The app still launches and is fully interactive. Because PiP is unavailable, **Open Settings with floating guide** opens the in-app Settings replica with the same floating card. You can toggle **Allow Full Access**, confirm the system-style alert, and go back.

## Project

- `SettingsOverlay/` — SwiftUI app, guide card, PiP controller
- `SettingsOverlayKeyboard/` — keyboard extension (`RequestsOpenAccess = YES`)
- `screenshot.jpg` — the floating card over Settings on device
