# Five-minute SmashFrnds demonstration

**Before the demo:** On Windows and Android, install/extract the same V2 preview from source `d18d70f4435365d536b48c69700038152506d6ad`. Use private Wi‑Fi, confirm device-to-device access, and rehearse one live match and rematch. The chosen host selects fighters and arena in the main menu before opening **Wi-Fi 1v1 Preview**. If only one device is available, use local CPU and clearly call Wi-Fi a tested preview, not a live cross-device demonstration.

| Time | What to show | What to say |
| --- | --- | --- |
| 0:00–0:20 | V2 selection, same stage on both devices if rehearsed. | “SmashFrnds is a platform fighter built around ten distinct fighters and one combat ruleset across devices.” |
| 0:20–1:40 | Frost vs Volt. Land an ice shard, show their different effects, and score a KO at zero HP. Show one arena fall costing 25 HP and respawning opposite if the fighter survives. Do not deliberately fall from an upper platform for this comparison. | “Winning is about spacing and using your fighter’s kit. An arena fall costs 25 HP; dropping to a lower platform doesn’t.” |
| 1:40–2:20 | If rehearsed, show Android joining Windows and both choosing Rematch. Otherwise show touch control placement, then one responsive move. | “This is a private Wi-Fi preview. No online matchmaking or paid relay.” |
| 2:20–4:20 | Start V3 desktop from Godot, `godot --path . -- --smashfrnds-arcade-night`. Register four entrants and show the bracket advancing. Prepare a genuine recording through the champion result if finishing three matches live is too long. | “V3 gives a group of friends a reason to play another round: a local bracket with two semis and a final.” |
| 4:20–5:00 | Optional Frost concept as design work, not a live build. Briefly mention the iPhone plan only if asked. | “We’re prototyping cleaner silhouettes. The iPhone touch path is source-tested; an installable signed build and physical cross-play aren’t ready.” |

**Evidence if a judge asks:** V2 native Windows and both Mac architectures passed 610 gameplay checks. The [same exported Android APK passed the LAN retest](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/actions/runs/48624757508): joined a Linux host, applied a snapshot, and its touch input moved the fighter on the host. Physical mixed-device play, human balance, and all-platform Wi-Fi coverage are not implied. The V3 local flow passed 22 bracket and 20 demo checks in Godot 4.3. [Clean-checkout proof](OPEN_SOURCE_REFERENCES.md) doesn't need agent instructions or chat history.

**Backup:** If Wi-Fi fails on the venue network, show V2 offline gameplay and one real pre-recorded LAN match only if you have recorded it yourself. If Godot isn't available, present the V3 bracket as an early prototype, not an installable V3 release. Don't show simulated captures as real matches.
