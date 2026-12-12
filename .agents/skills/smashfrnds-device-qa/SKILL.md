---
name: smashfrnds-device-qa
description: Verify exact SmashFrnds builds and actual launches across Android emulators, iPhone Simulator, and native Windows or Mac CI; diagnose startup and capture evidence.
---

# Device evidence

Before starting, record the tested Git commit, source tree, export preset, OS/architecture, and artifact SHA. CI may rebuild the same source and still yield different bytes (notably Android debug signing). A checksummed archive, a menu launch, an offline match, and a mixed-device LAN match are four different claims.

- **Android:** Install the pinned APK, resolve its package and launch activity, record logcat and the PID, and require a game menu marker before claiming launch. For offline coverage, start a match through the UI and require an actual match marker plus a clean frame. If the initial emulated portrait-to-landscape rotation recreates the activity before the game starts, record it separately; a confirmed stable-landscape retry is narrower coverage, not proof of a general fix. Do not confuse a normal full-screen tutorial with the game's own menu.
- **iPhone:** A hardware-target IPA and a simulator app are different binaries. Require an actual Simulator install, launch, surviving PID and screenshot before claiming simulator support. An unsigned iPhoneOS IPA is not installable. A simulator screenshot is not a phone run or match unless those were checked.
- **Windows and Mac:** Run the exported build on its actual OS for packaged behavior. Headless gameplay and native graphical captures are separate. For a universal Mac app, distinguish separately tested Intel and Apple Silicon paths.
- Attach a real screenshot only when it contains the named build/scene. A Linux phone-sized mock viewport is useful layout evidence but is not an Android or iOS launch. When an emulator fails, preserve the initial failure and any narrower successful retry.

- **Input and mixed runtime:** For a joystick claim, demonstrate press, visible motion and return to neutral. Exercise a separate attack touch, cancellation, focus changes, and rematch where applicable. Label host and guest runtimes. An Android emulator peer plus a native Linux host establishes a mixed-runtime loopback path, not every pairing or physical Wi-Fi.
- **Promotion evidence:** Save exact job links, identities and check results before updating public links. Inspect harness failures separately from defects. Keep the last known working release visible until the replacement is verified.

References: [Godot 4.3 command line](https://docs.godotengine.org/en/4.3/tutorials/editor/command_line_tutorial.html), [Godot 4.3 application notifications](https://docs.godotengine.org/en/4.3/classes/class_mainloop.html), [Apple distribution on registered devices](https://developer.apple.com/documentation/xcode/distributing-apps-to-your-development-devices).
