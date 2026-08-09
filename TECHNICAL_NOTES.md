# Technical summary

The mod contains two functional pieces:

1. `building_effects_junction_tables`: adds the visible +5/+10 Legitimacy tooltip to `vik_high_cross_1` and `vik_high_cross_2`.
2. `campaigns/vik_attila/vik_culture_mechanics_gaelic.lua`: mirrors Circenn's Souterrain calculation for Mide High Crosses.

The Lua addition:

- tracks `M_HIGH_CROSS_LEGITIMACY` (previous aggregate value),
- calculates the current aggregate at Mide turn start,
- applies `current - previous` to `G_LEGITIMACY`,
- tracks the turn's change in `G_LEGITIMACY_BUILDING`,
- adds `culture_buildings` to the Mide UI breakdown,
- saves/loads both added variables.

No High Cross III is created and no unrelated High Cross effects are modified.
