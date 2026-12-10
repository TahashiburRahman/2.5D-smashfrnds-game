# SmashFrnds v1.5.0 — published stable release

Published 2026-12-10 09:39 UTC. Stable tag v1.5.0 at 560036a6d48c3e8d60f57877c2843d095c9c78cc. [Release](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/releases/tag/v1.5.0) · [Successful release workflow](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/actions/runs/48516309898). All ten HD atlas hashes and final asset gate passed; Linux source, Windows source and Windows standalone EXE each passed 593/593 checks; 45/45 graphical crossmatches (1,413/1,413 checks), 38/38 UI checks, 57/57 animation render checks and 180/180 balance simulations completed. Both downloadable executable and ZIP SHA-256 verified. Legacy branch deletion succeeded.

## Downloads and integrity

| Asset | Size (decimal MB) | SHA-256 |
| --- | ---: | --- |
| SmashFrnds-v1.5.0.exe | 107.85 | `90fa1cdaac90cf3f5d8db1efe856aa499783f21e1e3d8919cdfe822c32a3d35c` |
| SmashFrnds-v1.5.0-windows-x64.zip | 54.67 | `51227a93b7431b3ee9a08c08e8c4223e118975d7581940fa7cee7089309d9ae9` |

[EXE](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/releases/download/v1.5.0/SmashFrnds-v1.5.0.exe) · [ZIP](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/releases/download/v1.5.0/SmashFrnds-v1.5.0-windows-x64.zip) · [Checksums](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/releases/download/v1.5.0/SHA256SUMS.txt).

Standalone unsigned Windows x64 executable with embedded resources. No Godot installation required. Use PowerShell `Get-FileHash .\SmashFrnds-v1.5.0.exe -Algorithm SHA256` to verify a downloaded copy.

The earlier CRLF checksum parsing failure is resolved. The final workflow verified both hashes, published the stable release and retired the legacy branch. Preserve the published tag and assets. Future development must use a new version for a new release. Graphical CI is software-rendered, not a guarantee of real-world frame rate or pixel-perfect appearance.
