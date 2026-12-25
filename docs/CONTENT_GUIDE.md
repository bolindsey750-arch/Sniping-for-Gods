# Adding content

Run `tests/run_all.sh` after every change. `rules.luau` catches missing fields, duplicate looks and odds that don't add up.

**Never rename or reuse the id of a god, rifle or zone.** Saves refer to them.

## A god

1. Copy a file in `src/shared/GodModels` and change it. It returns `{ id, name, pantheon, lore, look, recipe }`.
   - `look`: `outfit` is an official Roblox outfit id; accessories, gear in the right and left hand (`r`, `l`), `pose`, `energy` colour.
   - `recipe`: the simple part-built version, used while the character loads.
2. Add a row to `ROWS` in `src/shared/GodRegistry.luau`: id, name, file, zone, rarity.

Spawn chance and income follow from the rarity and zone. A new god slightly lowers the chance of the others with the same rarity in that zone. Use only Roblox-made catalog items; other gear can't be loaded.

## A rifle

Add a line to `src/shared/Config/Snipers.luau`, in price order. Range and luck must rise. `style` holds its colours and parts.

## A zone

1. Add it to `Order` and `Info` in `src/shared/Config/Zones.luau`. `distance` must leave room for the zone before it.
2. Give it gods, including exactly one Secret.
3. Add its scenery as `Decor.<id>` and a statue in `src/server/World/Passage.luau`.
4. Make sure a rifle reaches it around the time it opens. The tests check this.

## Rarities, threads, sizes, variants

All in `src/shared/Config/Rarities.luau`. Sizes and variants are saved by position: add new ones at the end. A new variant needs a look in `GodRig.bless`.

## Other numbers

`src/shared/Config/Balance.luau`: hit sizes, head shot luck, how many gods may walk at once, inventory, selling, offline income, index rewards, temple levels, admins.

## A window

Add a module to `src/gui/Panels` that returns `{ title, color, w, h, build(body, ctx) }`, and a button in `Hud.luau`. Use `Common.live(ctx, keys, draw)` to redraw when the save changes, and `Kit` for every button and card.

## Sounds

`src/shared/Config/Sounds.luau`. Play one with `Sounds.play("name", pitch, volume)`.
