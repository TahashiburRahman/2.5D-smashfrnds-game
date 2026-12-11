# Neon Rooftop, responsive environment prototype

Original ImageGen artwork for SmashFrnds, refined for play instead of remapping art over the old platforms. Art direction: a continuous blue-hour South Asian rooftop, worn service steel and concrete, restrained amber lamps, readable tiers, purposeful play at both ends. No external source art, stretched edges, synthetic gutters or repeated scenery.

The unaltered 1536×1024 source is drawn once with uniform scale and natural sky/underdeck overscan. Pixel registration: floor (98,1438,665), west platform (303,551,503), east platform (984,1233,503). Floor Y is deliberately inset from the ornamental front lip. Conversion to fixed world: scale 1600/1456, x = −160 + (px − 40) × scale, y = 360 + (py − 555) × scale.

Collider bounds and camera fit are separate. Reveal/crop original overscan without clipping the playable frame where possible; in unsupported aspect extremes, the visible geometry takes priority over filling every pixel. Phone touch settings and HUD layout remain independent. Neon replaces the existing map under the same ID rather than adding another menu entry.

The prototype gates mixed old/new Same-Wi-Fi builds by incrementing the handshake version because the former has different Neon geometry at the same map index. Other arena profiles are unchanged. Native package and mixed-phone validation are still required before release.
