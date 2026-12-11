# SmashFrnds V4 iPhone validation

The **iOS V4 Xcode Project** Godot 4.3 preset exports the same V4 runtime and
10 playable fighters in an unsigned, project-only form. It includes the LAN
preview, V4 fighter dialogue, and the Local Network permission explanation.
It does not produce an iPhone app installation file. Run the helper with
`--project-only` for an unsigned Xcode project with both landscape directions;
it stages this iOS-only change without touching Android's shared configuration. The preset's
`AAAAAAAAAA` Team ID is an exporter placeholder, not signing credentials.

## Free simulator check on an Apple Silicon Mac

1. Install Xcode and an iOS Simulator runtime, then create at least one
   available iPhone simulator in Xcode so a supported runtime and model can be
   selected. Install the official Godot 4.3 Mac editor and its matching export
   templates using **Editor > Manage Export Templates**. No paid Apple
   Developer membership is needed for the simulator.
2. From a committed checkout run `GODOT=/path/to/Godot.app/Contents/MacOS/Godot
   bash tools/verify-ios-simulator.sh`; omit `GODOT=...` for
   `/Applications/Godot.app`. The script copies that exact commit, exports the
   Xcode project, links an unsigned arm64 simulator app, and uses a fresh
   temporary simulator. It prints the directory for logs and a screenshot.
3. Inspect the screenshot. This is a launch smoke test, not a gameplay or
   mixed-device LAN result. It does not verify iPhone Local Network dialogs,
   notch ergonomics, multitouch, GPU performance, or physical Wi-Fi.

Project generation and asset loading may be checked on Linux, but native
simulator linking and launch still need the Mac described above. An actual
iPhone installation needs normal Apple signing and a compatible physical
device; do not apply simulator signing overrides to that path.

## Unsigned iPhoneOS compile-only check for the final f70eb63 handoff

This is separate from the simulator check and only needs a Mac with full
Xcode and the iPhoneOS SDK. It does not require a paid Apple Developer
account. Run the following against the extracted exact V4 Xcode project:

```sh
bash tools/build-unsigned-iphoneos.sh /path/to/extracted/Xcode-project
```

The helper builds the arm64 iPhoneOS target without signing, checks both
the binary's Mach-O platform and Xcode's bundle platform, compares the
embedded game pack to the original, and only then packages the real
device-format app as an explicitly unsigned IPA. It does not install,
launch, attempt provisioning, or change Apple/device settings. A later
install or distribution build requires normal Apple signing.
