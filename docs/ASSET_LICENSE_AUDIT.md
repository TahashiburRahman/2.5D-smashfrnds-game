# Asset licensing audit — 2026-12-10

Status: **Owner authorization recorded; independent rights and provider eligibility review pending.** The owner reports the whole game was built with AI and the artwork was created by the owner with Google Gemini. On 2026-12-10 the owner expressly authorized GPL-3.0-only licensing for all such original artwork to the extent they hold the rights. See [LICENSING.md](../LICENSING.md) and [LICENSE](../LICENSE). This supersedes earlier pending media-license notes. No image bytes were changed.

| Component | Evidence | Rights status |
| --- | --- | --- |
| Ten portraits (assets/characters/*.png) | roster.json; owner provenance statement | GPL-3.0-only for owner-created Gemini-assisted originals, to extent rights held |
| Ten HD atlases (assets/characters/animations/*_animations.png) | animations.json, beta_manifest.json, animation README; owner statement | Same GPL grant; processing and hashes documented |
| Forest Ruins, Golden Bazaar, Neon Rooftop backgrounds | scripts/catalog.gd, tests/check_assets.py; owner statement | Same GPL grant |
| Cinematic loading art (assets/ui/loading_roster.webp) | release documentation; owner statement | Same GPL grant |
| Four screenshots (docs/screenshots/) | README gallery | Derived from game; underlying material's rights apply |
| Other media/fonts/audio, if present | full tracked inventory still required | Not independently verified; no blanket third-party grant |
| Godot 4.3 export template | official upstream CI template | MIT and third-party notices retained; SignPath export eligibility pending |

The authorization is a grant of rights held by the owner, not proof that every asset is copyrightable, that third-party inputs were cleared, or that the entire repository is exclusively GPL. Google does not claim ownership of original generated content under its general Terms of Service (https://policies.google.com/terms?hl=en-US); applicable Gemini product terms and input/reference rights should still be checked. ChatGPT was used for development, not assumed to be the artwork provider. Retain generation records and original editable inputs where available; identify any third-party references and applicable licenses. Files and hashes establish inventory/integrity, not ownership.

Before asserting SignPath eligibility, review full tracked inventory, corresponding-source availability, dependencies and networking/telemetry; confirm maintainer roles and MFA; ask SignPath about artwork license acceptance, project reputation and Godot-derived executable/installer eligibility. Do not assert approval or sign until provider requirements are met. Published v1.5.0 remains unchanged.
