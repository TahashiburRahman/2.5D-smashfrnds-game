---
name: astra-design-council
description: Use for a significant SmashFrnds character, UI or game-feel iteration that needs independent evidence-backed review before development integration.
---

# SmashFrnds design council

1. Pin one source commit and one agreed capture fixture for both the control and the candidate. Record the arena, view size, inputs, exact build and whether it ran on hardware, in an emulator or in simulated geometry.
2. Ask independent reviewers to score first, without seeing each other's notes or the target score. Use three separate lenses: player and accessibility, visual identity at phone size, and animation/combat readability. Do not present a simulated review as human or contest evidence.
3. Swap evidence, not names or scores, for a short challenge round. Ask a different reviewer to reproduce each substantive issue. Preserve disagreement instead of averaging it away.
4. Make a decision at the evidence level: redesign, retain, or test further. Prioritize failures that make controls misleading, affect play, hide the action, or confuse fighter identities. Don't change an approved design to chase a score without a concrete example.
5. Implement the smallest effective change. For a fighter, verify the name-hidden silhouette, key pose/prop continuity, feet, Hero Select, HUD, match and special on actual Godot frames. For UI, check locked/ready/spent, touch hit areas and navigation on compact and wide aspect ratios.
6. Capture matched before and after and rescore on the same rubric. Keep appearance, usability and playability distinct. Say what wasn't tested. Never merge, tag or publish from a review workflow without the user's separate approval.
7. Record concrete findings with reproducible steps, severity, and release decision. Verify motion and locked controls in real play; a static capture can establish contrast or clipping but not animation or input correctness. Keep performance, CPU balance and physical-device validation as separate claims.
