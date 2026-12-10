# Contact sprites preview
Ten small hand-authored SVGs in `assets/sprites/contact/` give each fighter a distinct clean-hit effect. The preview leaves the existing impact sprite in place for disabled, blocked, unknown or Wi-Fi hits. It does not alter combat, hitboxes, networking, or any fighter/arena art.
Run the isolated preview in Godot 4.3 with `godot --path . -- --smashfrnds-contact-preview`. Verify any visual playtest separately before merging; the default test build does not include this branch.
Local Godot 4.3 import and 610 gameplay passed. `tests/contact_preview_probe.gd` passed 35 checks both with and without the flag. The vector silhouettes were independently rasterized for geometry; no graphical match or LAN sprite playback has been verified.
