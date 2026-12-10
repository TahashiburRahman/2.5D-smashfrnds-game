---
name: smashfrnds-health-release
description: Validate and bundle SmashFrnds health-only builds for Windows, macOS, and Android without regenerating assets or publishing unapproved releases.
---

# Health-only build gate

1. Read [the checkpoint](../../../docs/ANDROID_CHECKPOINT.md). Recheck the exact development commit and its diff from main. Keep multiplayer and UI polish out of the gate; preserve approved art and the existing public releases.
2. Verify source smoke and exported Windows runtime, both native Mac runners on the same universal bundle, and Android signed APK with manifest, ARM64, x86_64, checksum and emulator install/launch/match. Inspect logs for failures, not just workflow labels. Distinguish Linux source or emulator evidence from a physical phone playtest, and headless desktop tests from graphical play.
3. Require 100 HP, a KO at zero HP, 25 HP fall penalty, timeout by HP and clean rematch. Specifically cover direct, projectile and poison KOs, reflection, ordinary damage without shot invalidation, and cleanup when either fighter respawns. See the shared smoke probe; don't fork logic by platform. For real-device acceptance, replay Frost vs Volt and Nyx vs Frost, check wide-screen layout and touch control settings.
4. Download the three Actions artifact ZIPs from the same source SHA; do not use old release files. Compare each outer archive digest against GitHub metadata, then run:

```sh
python .agents/skills/smashfrnds-health-release/scripts/package_health.py \
  --sha FULL_GIT_SHA --windows windows.zip --macos mac.zip --android android.zip \
  --output SmashFrnds-Health-Windows-Mac-Android.zip
```

The helper validates embedded SHA and Mac/APK checksums, preserves Mac executable mode, and verifies the output. It is not a substitute for native app and emulator tests. If it rejects an unexpected layout, inspect the CI package rather than bypassing checks. Share the verified ZIP with the owner; do not commit binaries to Git. Label unsigned Windows, ad-hoc/non-notarized macOS and debug-signed Android accurately.
5. Promote source to main only with owner authorization, a verified same-commit bundle, and a final diff check. A documentation/packaging-only companion commit may be added if the runtime tree and build workflows are verified identical. Do not overwrite or publish a public release just because main moves. Read main's workflow triggers first.
