# V4 launch and match-loading branding

These are three separate stages:

- **OS launcher / prelaunch:** Windows and macOS export presets and Android's main launcher icon already point to the approved SmashFrnds PNG. This patch does not change icons or signing. Android may style or mask the icon independently, especially for themed icons. On iOS, the Godot 4.3 exporter defaults storyboard images and background to the project's boot image and color unless overridden. The Xcode app icon is a separate asset catalog; a simulator or device export must be checked separately.
- **Godot boot splash:** `project.godot` now explicitly chooses `res://assets/ui/boot_illustration.png` (the illustrated banner, exported as PNG for early boot) and a dark background rather than falling back to the Godot logo. It aspect-fits and is held for at least 650 ms at engine boot so it does not vanish on a fast cold start. This sets a minimum, not an extra 650 ms after loading; it does not extend the separate OS-controlled launch screen. Godot 4.3 accepts PNG here, not the roster WebP.
- **Title:** The original illustrated artwork fills the title. Titan dashes inside an isolated strip while the game preloads. The whole strip is removed before START appears. It is not shown on rematch or a return to the menu.
- **Loading a fight:** The original illustrated artwork and a separate Titan strip accompany loading a fight. Keep its composition centered and its background covering the entire window, including a wide touch viewport. Ignore late transitions superseded by a newer screen.

## Verify

Run `godot --headless --path . --editor --import`, then `godot --headless --path . --fixed-fps 60 --script tests/startup_branding_probe.gd`. The probe checks the raw PNG, actual entry scene, loading layout and Fight transition. On graphical runners also run the existing UI render probe. On every rebuilt APK/EXE/APP, do a genuine cold start and check the launcher icon, first boot frame, menu, and Fight frame. For iOS, check the generated storyboard and simulator cold start; the simulator is not a signed physical-iPhone install. Previously shipped builds will not change until rebuilt.

References: [Godot 4.3 project splash settings](https://docs.godotengine.org/en/4.3/classes/class_projectsettings.html#class-projectsettings-property-application-boot-splash-image), [Android launcher icon rules](https://docs.godotengine.org/en/4.3/tutorials/export/exporting_for_android.html#providing-launcher-icons), [iOS storyboard export settings](https://docs.godotengine.org/en/4.3/classes/class_editorexportplatformios.html).
