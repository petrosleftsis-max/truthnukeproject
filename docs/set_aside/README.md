# Set aside

Game data taken out of the game but kept, in case the designer wants it back. `docs/` has a `.gdignore`, so Godot neither
imports nor exports anything here, and the glossary (which lists every passive in `data/passives/`) does not show it.

| File | What it was | Out since | To bring it back |
|---|---|---|---|
| `passives/momentum.tres`, `passives/momentum_ii.tres` | Enfina's Momentum I and II ("Planted"): +10% and +15% Output Efficiency on a turn she has not walked, at 32 and 64 | 2026-11-26, the designer: "Take planted out" | Move them back to `data/passives/` and add them to a character's or a path's passives. The designer has not decided whether Planted comes back (ledger row "Enfina: Momentum (Planted)"). |
| `card_enemies/ash_warden.tres`, `card_enemies/bellkeeper.tres`, `card_encounters/elite_ash_warden.tres`, `card_encounters/elite_bellkeeper.tres` | The card game's Ash Warden (Overtime, Burn) and Bellkeeper (Toll, Dazed) elites, after the bosses of those names | 2026-12-05, the designer: "Yes the two elites of the card game go too" | Move them back to `data/card_enemies/` and `data/card_encounters/`; `tools/build_card_ai_content.gd` no longer makes them, so the lines that did are in git history before that date. |
