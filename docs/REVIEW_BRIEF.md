# Review prompt: SmashFrnds 4.0.6

Please independently assess this game-jam submission. Give a short verdict, three strengths, three priorities for improvement, and a platform/test-evidence table. Separate **observed in public artifacts**, **inferred from source**, **reported by CI**, and **personally played**. If something cannot be opened, name that limit rather than guessing whether the project is private.

## Public material

- [Repository and README](https://github.com/TahashiburRahman/2.5D-smashfrnds-game) · [raw README](https://raw.githubusercontent.com/TahashiburRahman/2.5D-smashfrnds-game/main/README.md)
- [4.0.6 Responsive Arenas release](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/releases/tag/v4.0.6) · [exact tagged source](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/tree/2df696b71a71ecd2db3ade5e363a6ea345337ed0)
- [Actions: native, emulator and same-Wi-Fi results](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/actions/runs/48767584446)
- [Game scene and moving deck setup](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/blob/2df696b71a71ecd2db3ade5e363a6ea345337ed0/scripts/main.gd#L1482-L1570) · [arena catalog](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/blob/2df696b71a71ecd2db3ade5e363a6ea345337ed0/scripts/catalog.gd) · [same-Wi-Fi implementation](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/blob/2df696b71a71ecd2db3ade5e363a6ea345337ed0/scripts/network/lan_game.gd)

| Package | Public download | Evidence and limits |
| --- | --- | --- |
| Android | [SmashFrnds-V4-Android-Touch.apk](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/releases/download/v4.0.6/SmashFrnds-V4-Android-Touch.apk) | Android 14 emulator installed exact APK and opened Neon, Forest, and Storm matches. Debug-signed. |
| Windows | [SmashFrnds-V4.exe](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/releases/download/v4.0.6/SmashFrnds-V4.exe) | Unsigned EXE; native exported smoke passed 643 checks. |
| macOS | [SmashFrnds-V4-macOS.zip](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/releases/download/v4.0.6/SmashFrnds-V4-macOS.zip) | Universal app; native exported checks passed on Apple Silicon and Intel; ad-hoc signed, not notarized. |
| iPhone | [SmashFrnds-V4-iPhone-UNSIGNED.ipa](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/releases/download/v4.0.6/SmashFrnds-V4-iPhone-UNSIGNED.ipa) | Unsigned IPA. Device binary compiled, but install and physical iPhone play were not verified. |
| Four-platform ZIP | [SmashFrnds-V4-Four-Platform.zip](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/releases/download/v4.0.6/SmashFrnds-V4-Four-Platform.zip) | Same tagged source across package files. |

[SHA-256 checksums](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/releases/download/v4.0.6/SHA256SUMS.txt)

## Questions to assess

1. Does the README convey what the game is and how to try it quickly?
2. What evidence shows that the five centered arenas work at different screen sizes and that the Forest and Storm platforms move in a real match?
3. What can the same-Wi-Fi tests establish, and what requires two physical devices? Both players must use a matching build; there is no internet matchmaking.
4. Which improvement would most benefit a short judge demo? Judge the project, not the AI model used to make it.

This brief links to public evidence; it is not an independent review or a claim that you tested a binary.
