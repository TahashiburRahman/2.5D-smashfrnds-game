---
name: smashfrnds-touch-qa
description: Check SmashFrnds Android and iPhone touch layouts, individual control settings, saved preferences, and touch input without confusing simulations with device tests.
---

# Mobile touch controls QA

Use the game's pause menu and shared `scripts/mobile_controls.gd`, not a parallel set of input actions. Default clusters are mirrored diamonds: Jump/Left+Right/Down and Block/Heavy+Light/Dodge. Keep positions normalized, clamp to the usable viewport, and preserve saved custom layouts when changing defaults. Size affects the hit circle and the art; opacity affects art only.

Test from a running match: **Pause → Edit Touch Layout**, tap one button, change its size and opacity, and drag it. Confirm the other buttons do not change, the moved center and resized hit circle still trigger the exact action, Done saves, and Reset All clears overrides while retaining global defaults. Verify simultaneous movement and one action; releasing one thumb must not clear the other. Invalid saved variants should use safe defaults rather than abort loading.

Run with Godot 4.3: `tests/mobile_input_probe.gd`, `tests/mobile_custom_collision_probe.gd`, `tests/iphone_touch_probe.gd`, and `tests/iphone_adaptive_layout_probe.gd`. Include both handedness modes, asymmetric iPhone insets, and an actual gameplay capture with touch UI. A compact preview or simulated platform override is not evidence from a physical device.

Pin the runtime commit and label each result as source, emulator launch, emulator match, or hardware. A successful Simulator screenshot is not a signed or installable device IPA. On artifact collection, verify the actual output file and checksum rather than assuming a filename from the commit prefix. See [Device QA](../smashfrnds-device-qa/SKILL.md).
