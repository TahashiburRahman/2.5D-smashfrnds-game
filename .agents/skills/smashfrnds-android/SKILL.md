---
name: smashfrnds-android
description: Build and validate SmashFrnds Android, mobile touch UX, and zero-cost private multiplayer on develop/android-multiplayer.
---
# Scope and constraints
Owner explicitly authorized develop/android-multiplayer only; do not merge main, publish a release, configure billable hosting, or purchase anything without owner approval. Existing desktop releases and art are immutable. Read the original smashfrnds skill and AGENTS.md for gameplay invariants.
## Android export
Use Godot 4.3 stable editor and matching templates; JDK 17; SDK build-tools 34.0.0 / Android 34. Compatibility renderer, 1280x720 logical viewport, landscape. Export Android debug APK with isolated .dev application ID, ARM64 and x86_64 for emulator. Verify signature, manifest, native libraries, assets and SHA256. CI artifacts are test-only; ephemeral debug keys may require uninstall before reinstall. Never put a production signing key in Git. Later stable release requires owner-approved secure signing key and separate version.
Reference: https://docs.godotengine.org/en/4.3/tutorials/export/exporting_for_android.html
## Mobile input and performance
Reuse existing p1 actions, do not fork combat logic. Track finger ownership independently, preserve movement+jump+attack, clear held states on pause/end/focus loss. Keep desktop layout and inputs unchanged. Profile actual Android devices, including high aspect ratio, safe areas, memory, atlas size, frame time, heat, battery; reduce cosmetic quality only. Test Android Back, resume, multitouch, all fighters/maps, repeated rematches and orientation.
Reference: https://docs.godotengine.org/en/4.3/classes/class_input.html
## Networking sequence
First pass offline APK and device test; then LAN host/client with ENet and no internet dependency. Define tick-numbered inputs and authoritative match state before implementing online. Validate damage, knockback, match timers, HP/KO and respawn generations, RNG, projectiles and status effects. Use latency/loss simulation. Do not promise deterministic Godot physics across devices; test state serialization and reconciliation before rollback. Private room codes, guest names, version negotiation, disconnect handling and rematches. Prefer direct peer connections and free signaling; relay is optional only within verified no-charge limits; no paid hosting or billing credentials. Never expose long-lived service keys in APK; validate signaling payloads, limit room lifetime and requests. Treat host-authority cheating risk explicitly. Consider Tailscale only for private testing, not a public service dependency.
References: https://docs.godotengine.org/en/4.3/tutorials/networking/high_level_multiplayer.html ; https://docs.godotengine.org/en/4.3/classes/class_webrtcpeerconnection.html
## QA and handoff
Run source smoke and asset checks, mobile input probe, APK signature/ABI checks, emulator install/launch, then physical phones for responsiveness, real GPU and networking. Keep exact commit and CI evidence separate from estimates. Upload APK as an Actions artifact, not a GitHub release. Document pending gates and phone download procedure. Never call a test APK release-ready without runtime evidence.
