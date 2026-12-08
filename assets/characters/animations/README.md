# SmashFrnds prototype fighter animation sheets

Ten transparent 512 x 512 PNG atlases, each with 16 distinct source poses in a 4 x 4 grid of 128 x 128 cells. These are AI-generated prototype artwork, not polished high-resolution hand-animated assets. Costumes and details can differ from the original static roster. Some clips contain only one or two unique poses. No separate special or kick cycle is included.

Extract the ZIP into the repository root so these files land under `assets/characters/animations/`. Existing character portraits and maps are not replaced.

## Godot 4

Create a SpriteFrames resource and use Add frames from sprite sheet; select the fighter atlas, set horizontal and vertical to 4 each, and select cells using `animations.json` (zero-based row-major indexing). Use AnimatedSprite2D and set its offset to Vector2(0, -48) with centered enabled to place the common anchor (64,112) at the fighter origin. Mirror with flip_h. Set animation FPS and loop according to the JSON. Jump and fall use held poses; physics controls actual displacement. Attack timings, damage, hitboxes, animation transitions and collision are not included. Single-pose dodge and hit animations should be held by the gameplay state machine for the desired duration.

The artwork has not been tested in Godot. Review visual consistency, effects, edges and playback before using in a release.
