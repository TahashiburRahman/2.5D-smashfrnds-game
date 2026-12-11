# Coinlight — optional SmashFrnds menu loop
Original note sequence, percussion patterns and locally synthesized waveforms made for SmashFrnds. No external tracks, recordings, samples, models or services were used. This contribution (OGG and generator) is offered under CC0 1.0 Universal (https://creativecommons.org/publicdomain/zero/1.0/); no attribution required.
Rebuild with Python 3 + NumPy and local FFmpeg built with libvorbis: run `python /path/to/docs/generate_coinlight.py` from an output directory. Use the OGG with native looping enabled, start at 0 s and keep optional. Duck or disable during speech if necessary; no voice clip was used in this rendering.

## Run the preview
Normal launches are silent. To opt in for one session, append `-- --smashfrnds-menu-music` to the game command. From source: `godot --path . -- --smashfrnds-menu-music`. Add `--smashfrnds-fighter-dialogue` after the same separator to test caption ducking. Coinlight plays only on the visible normal fighter selection screen, ducks 14 dB while a fighter caption is shown, and stops before loading or fighting. No setting persists and no menu controls are added.
