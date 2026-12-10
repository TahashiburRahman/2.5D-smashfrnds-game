# Asset licensing audit — 2026-12-10

Status: **UNVERIFIED / signing blocked**. Owner approved GPL-3.0-only for own code, not artwork. Files and hashes establish inventory/integrity, not ownership.

| Component | Evidence | Rights status |
| --- | --- | --- |
| Ten portraits (assets/characters/*.png) | roster.json | Creator, source and redistribution license unverified |
| Ten HD atlases (assets/characters/animations/*_animations.png) | animations.json, beta_manifest.json, animation README | Processing and hashes documented; original source/rights unverified |
| Forest Ruins, Golden Bazaar, Neon Rooftop backgrounds | scripts/catalog.gd and tests/check_assets.py | Creator and license unverified |
| Cinematic loading art (assets/ui/loading_roster.webp) | release documentation | Creator and license unverified |
| Four screenshots (docs/screenshots/) | README gallery | Derived from game artwork; underlying rights unverified |
| Other media/fonts/audio, if present | full local git inventory still required | Not verified |
| Godot 4.3 export template | existing CI downloads official templates | Upstream MIT and third-party notices retained; ask SignPath about signing Godot-based export |

Reviewed available asset records, README, roster, animation metadata and manifest; no asset license or author attribution found in the retrieved records. This is a partial audit, not a legal clearance or finding of infringement.

For each asset or batch record: exact path, creator/provider, original URL or generation record, reference inputs and their rights, license text/version, attribution requirements, permission to modify and redistribute (including commercial redistribution), and evidence retained. For AI-generated assets record provider, generation date/terms and whether third-party references were supplied; do not claim copyright or exclusive rights without evidence. If the owner holds appropriate rights, ask them to expressly choose an eligible asset license; otherwise obtain permission or replace assets with compatible originals. Confirm SignPath accepts the chosen media license and the Godot-derived executable before asserting all-component eligibility.

Check full tracked inventory with git ls-files, audit networking/telemetry and dependencies, confirm contributors and MFA, and obtain owner approval before updating the readiness flag. Do not submit a misleading eligibility claim. No artwork has been relicensed or changed.
