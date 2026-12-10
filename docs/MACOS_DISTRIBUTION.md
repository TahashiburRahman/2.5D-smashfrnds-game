# macOS distribution

The existing game version 1.5.0 and Windows stable tag remain unchanged. New platform-specific release tag v1.5.0-macos.1 is reserved for the first verified notarized Mac build. Universal 2 includes x86_64 and arm64. The workflow defaults to an ad-hoc signed test artifact only; it may trigger Gatekeeper on download and is not a public release. CI runs source smoke and exported-app smoke on Intel and Apple Silicon runners; this does not prove real-device graphical performance or all macOS versions.

Bundle ID chosen: io.github.tahashiburrahman.smashfrnds. Export preset: macOS, official Godot 4.3 template. No extra gameplay or assets. ZIP preserves the app bundle, executable modes, and license notices.

For normal Gatekeeper acceptance outside the Mac App Store, enroll in the Apple Developer Program and obtain a Developer ID Application certificate. Apple's regular annual fee is USD 99. Do not share credentials in chat or commit them. Repository Settings > Secrets and variables > Actions: configure APPLE_DEVELOPER_ID_P12_BASE64, APPLE_DEVELOPER_ID_P12_PASSWORD, APPLE_SIGNING_IDENTITY (Developer ID Application common name), APPLE_TEAM_ID, APPLE_ID and APPLE_APP_SPECIFIC_PASSWORD. Review the workflow and identity before enabling. Developer ID notarization is independent of Windows SignPath.

After owner authorizes the Apple account/certificate, manually run macOS Universal build and notarized distribution on main with publish_notarized=true. The workflow imports the certificate into a temporary keychain, signs with Godot's Xcode codesign export, checks Developer ID/team/runtime, uses notarytool, staples and validates the app, checks Gatekeeper, tests both architectures and publishes only on success. The README receives the direct download link after publication. Never overwrite an existing tag. If README push fails due to concurrent changes or protections, update the link separately only after confirming the release.

References: https://docs.godotengine.org/en/4.3/tutorials/export/exporting_for_macos.html ; https://developer.apple.com/help/account/certificates/create-developer-id-certificates ; https://developer.apple.com/help/account/membership/program-enrollment/ .

## Three public downloads requested by owner

README now reserves exactly three choices: standalone Windows EXE, Mac .app delivered in a platform ZIP (GitHub release assets must be files, not directory bundles), and one combined Windows+Mac ZIP with both executable/app directly inside. The workflow packages and re-extracts the combined archive, verifies the original Windows EXE against its recorded SHA-256, verifies the Mac bundle signature, and requires notarization/Gatekeeper checks in public-release mode. The Windows EXE remains unsigned until SignPath; the combined archive will explicitly disclose this. Public Mac and combined links are added only after verified publication. Existing Windows-only ZIP remains in the historical release, not the primary download table.

First Mac CI run 48534650264 passed 593 source checks but failed Universal export because ETC2/ASTC import was disabled. Added rendering/textures/vram_compression/import_etc2_astc=true to project.godot; rerun exact CI, then test both native runners. No art or gameplay changes.

Owner now prioritizes runnable Mac app without waiting for Apple notarization. Public preview tag v1.5.0-macos-preview.1 is permitted after successful native smoke tests and combined packaging. README links will explicitly label the ad-hoc signed preview and possible Gatekeeper block. Future notarized release retains separate tag. Corrected lipo argument ordering following run 48537241194; do not claim runtime pass until observed.

## Published preview and graphics audit
Preview v1.5.0-macos-preview.1 published successfully in run 48540600485; actual native headless app tests passed 593/593 on both architectures. See the separate macos-graphics.yml workflow for windowed public app launch, rendered gameplay, source graphical probes, captures and crash logs. This workflow is read-only; it never republishes a release. Fix confirmed defects on main and publish a new version only after tests. Real device graphics/audio and Gatekeeper acceptance are not established by CI.
