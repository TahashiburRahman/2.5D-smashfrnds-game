---
name: smashfrnds-voice-casting
description: Write, cast, integrate, and test original fighter dialogue or optional menu music for SmashFrnds without syncing voice playback through combat.
---

# Fighter voices and menu audio

- Use established fictional biographies and artwork; distinguish confirmed identity from visual casting direction. Flag ambiguity. Give each voice a distinct rhythm and attitude without impersonating actors or other franchises. Change an individual confirmed mismatch, not the whole pack.
- Treat `assets/characters/roster.json` as the text and audio manifest. Use ten select cues and an intro, heavy-release and victory cue per fighter. Confirm exact caption/audio pairing and plain-English fallback when clips are unavailable.
- Keep audio original or licensed, note attribution, ship assets only (not local synthesis tools/weights), and audition a short A/B sample before changing a cast. Include the complete rendered line in the caption timing.
- Start on explicit interaction, throttle frequent cues, stop on leaving the screen, and keep preview-only features off unless explicitly enabled. Voice and optional music are presentation only. Lower menu music under speech and stop it before fights.
- Verify all 130 asset loads, actual playback, screen exit, singular match events, missing assets, and ordinary no-preview gameplay. Run `fighter_voice_assets_probe.gd` and `fighter_dialogue_probe.gd`; label synthetic voice review, desktop playback, and device tests honestly.

References: [Xbox subtitle guidance](https://learn.microsoft.com/en-us/gaming/accessibility/xbox-accessibility-guidelines/104) and [Godot 4.3 audio buses](https://docs.godotengine.org/en/4.3/tutorials/audio/audio_buses.html).
