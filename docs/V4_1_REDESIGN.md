# SmashFrnds 4.1.0 redesign

This branch is a development preview. The public 4.0.9 release and `main` stay as they are until Tahashibur reviews in-game screenshots and explicitly approves merging.

## Direction

Redesign all eleven existing SmashFrnds fighters from scratch. Keep names, backstories, and gameplay identities where they still fit; create new silhouettes, clothing, poses, and in-game sprites rather than recoloring or reusing the old design. The first branch preview used new posing on the established costumes to validate the animation pipeline. It is not the finished roster. Use classic arcade fighters as a reference for presentation, timing, and clarity, without borrowing characters, sprites, stages, or branding. Keep SmashFrnds' platform movement, ring-outs, and original cast.

## First playable review

- Integrate a redesigned fighter pair with HD art and in-engine animations.
- Put that pair into a redesigned Neon Rooftop with clear platform edges and undistorted framing.
- Show character select, a live fight, and a finish on desktop and a wide phone layout.
- Test animation timing, hit readability, touch controls, and moving-platform and LAN regressions before broadening to all eleven fighters and five arenas.
- Label every capture with its build or source and its test environment; concept art is not gameplay evidence.

No release is scheduled from this branch. Changes can be reviewed without modifying the current downloads.

## Roster acceptance

For all 11 fighters, verify that the new art appears in Hero Select, the HUD, and combat, with consistently planted feet, readable animation and distinct silhouettes. Each fighter must launch and play a match, including their own command special. Use GPT-6.3 Astra for development and independent testing; report what actually ran and distinguish simulated phone geometry from an APK or physical-device test.
