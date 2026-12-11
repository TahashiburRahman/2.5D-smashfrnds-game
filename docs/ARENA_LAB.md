# Arena Lab: Ferry Ghat at Dusk and Storm Observatory

This follow-up is local and experimental. The standard roster still offers
Neon Rooftop, Forest Ruins, and Golden Bazaar, and a Wi-Fi match still uses
those three arenas with the existing protocol. The Taal Lab's offline arena
picker adds Ferry Ghat at Dusk and Storm Observatory only when both map
textures are installed. On desktop, the standard roster can also open the
two in offline mode:

```sh
godot --path . -- --smashfrnds-arena-lab
```

If the art pair is missing, the lab keeps the original three; no blank or
temporary image is selectable. For the standard roster, Wi-Fi and Arcade
Night take priority over this extra flag.

## Art and ground alignment

Both original experimental backgrounds are 1920 × 1080 WebPs (q92), generated for this follow-up and stored under `extras/arena_lab/art/`. The full-size PNG generation originals remain separate from the runtime pack. No external stock imagery or downloaded assets were used. In the fixed composition, Ferry Ghat has a harbor landing and warm ferry decks; Storm Observatory has a mountain bridge and cool metal platforms. In each image, the two ledge collisions align to the visible top lips rather than the ornamental panels below.

| Arena | Lower floor | Left ledge | Right ledge |
| --- | --- | --- | --- |
| Ferry Ghat at Dusk | 45–1235 at y470 | 220–462 at y277 | 816–1058 at y277 |
| Storm Observatory | 45–1235 at y470 | 229–462 at y278 | 817–1052 at y278 |

## Regression test

The collision entries in `scripts/catalog.gd` use projected 1280 × 720
coordinates. Fighter feet meet each painted surface's top edge. Each upper
platform is one-way; dropping through it or walking off to the lower floor
does not cost HP. Falling off the actual lower floor costs 25 HP, and a
surviving fighter respawns across the stage, facing inward.

```sh
godot --headless --path . --editor --import
godot --headless --path . --fixed-fps 60 --script tests/ramp_collision_probe.gd -- --arena-lab-only --smashfrnds-lan-preview
```

The test checks that the standard picker and LAN still have three stages,
then uses the offline lab for the two new stages. The matrix includes
both ledges and both edges for each of 11 fighters, including Taal. It also verifies that both ledges are reachable with the existing double jump.
