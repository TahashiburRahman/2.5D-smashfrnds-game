# Round Current — SmashFrnds battle music
- Ogg Vorbis stereo, 44.1 kHz, 259 KiB; 16 bars at 132 BPM (29.090907 seconds).
- Original sequence created for SmashFrnds. The sound sources are mathematical oscillators and reproducible, seeded noise. No samples, lyrics, vocals, MIDI files, third-party tracks, recorded performances, or reproduced melodies were used.
- The dhol-inspired low and high drum voices are synthesized approximations, not dhol recordings. The score leaves headroom for game effects.
- Event and echo tails wrap around the loop boundary. The decoded duration is exactly 1,282,909 samples per channel. The seam step is 0.001244 on a [-1,1] scale, below the 95th percentile step within the loop (0.005861); measured integrated loudness is -18.1 LUFS and true peak is -5.8 dBTP. Enable loop on the playing stream; the Ogg does not include a loop point tag.
- `tools/audio/synthesize_round_current.py` is the repeatable sequence and synthesizer. It uses Python, NumPy, SciPy and FFmpeg. Technical result verified by decoding and measuring the generated file, not by listening on a phone.

Generation source: [tools/audio/synthesize_round_current.py](../tools/audio/synthesize_round_current.py).
Effect sources: [scripts/battle_audio.gd](../scripts/battle_audio.gd) synthesizes original light/heavy impact, block, jump, dash, and KO cues using oscillators, decay envelopes and a dedicated seeded PRNG. No audio feeds from the host, third-party sound libraries, or recorded samples are used.

## Menu and winner cues

[UiAudio](../scripts/ui_audio.gd) renders four short original signals from mathematical sine oscillators and an attack/decay envelope, with no samples or imported melodies. Focus, confirm and cancel are under 150 ms; the winner sting is 490 ms. All four are local to the device and respect the saved SFX and Master levels. No generated UI audio is stored as a separate binary, and there is no effect on match logic or the network protocol.
