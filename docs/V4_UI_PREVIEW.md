# V4 UI preview

This worktree branches from the V3 Arcade Night prototype. It is not a release,
and it does not replace the V2 demo.

- Fighter select uses the chosen arena as a backdrop, one face-off, an explicit
  P1/Opponent editing choice and a shared ten-fighter roster. A thumbnail
  changes only the active slot. Backing selections stay compatible with local
  match setup and the opt-in LAN preview.
- Startup uses the existing SmashFrnds mark. Match loading uses the existing
  roster art and fills wide windows. See [startup branding](V4_STARTUP_BRANDING.md).
- Mobile Pause has a larger hit target, outside the movable action area. The
  existing pause menu and custom control layouts remain intact.

```sh
godot --headless --path . --editor --import
godot --headless --path . --script tests/fighter_select_probe.gd
godot --headless --path . --script tests/fighter_select_probe.gd -- --phone
godot --headless --path . --fixed-fps 60 --script tests/startup_branding_probe.gd
godot --headless --path . --script tests/iphone_touch_probe.gd
```

The phone probe uses simulated input/layout; test real APK installation, touch,
device safe area, and first launch before release. Windows, Mac, and iPhone
assets also need clean native startup checks. No new art, balance changes, or
iPhone signing were added in this UI preview.
