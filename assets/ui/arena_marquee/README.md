# SmashFrnds: Arena Marquee

An original editable vector kit for the fight setup and fighter selection screens. No prior game UI or external art is included. SVG paths, gradients and fills were authored from scratch for SmashFrnds; the references informed fit, legibility and what gets priority, not the shapes or screen composition. No fonts, copied graphics, external links or embedded raster assets are shipped. Preview labels are not part of the SVGs.

- `ready_normal`, `ready_hover`, `ready_pressed`: 360 × 88 warm brass button backgrounds; draw READY / FIGHT text separately in dark ink (`#171416`) for localization. Use all 3 states with the same hit rectangle. `ready_focus` is a high-contrast overlay, not a replacement background. Keep the aspect ratio or use a texture style box with 22 px inset margins to protect the cut corners.
- `selection_p1`, `selection_p2`: transparent 192 × 108 colored frames. Keep visible P1 / P2 labels; don't rely on color alone.
- `glyph_close`, `glyph_gear`, `glyph_next`, `glyph_back`: transparent 32 × 32 line art. Keep hit areas bigger than glyphs. Use Settings / Exit text alongside glyphs where space allows. Do not present Exit on iOS.

The SVGs contain no fonts. The integration separately uses unmodified **Barlow Condensed ExtraBold Italic**, copyright 2017 The Barlow Project Authors ([upstream](https://github.com/jpt/barlow)). The binary came from [Google Fonts](https://github.com/google/fonts/tree/main/ofl/barlowcondensed); SHA-256 `331783dae9ec0c398f4d32c9fd5a56d4c602caa0c1628c2b9cbfe93f48eb68c9`. The full [SIL OFL 1.1 notice](../../fonts/barlow/OFL.txt) must travel with any redistributed binary.
