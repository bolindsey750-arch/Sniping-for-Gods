# Adding and changing content

Everything here is in `src/shared/Config`. After any change run `tests/run_all.sh`. After a price or odds change, also run the economy simulator (see [TESTING.md](TESTING.md)).

**Never rename or reuse an id.** Saves refer to ids, so a renamed god disappears from every player's collection.

## A new god: `Gods.luau`

Copy a line and change it:

```lua
g("pan", "Pan", "beach", "Common", "Greek", "Plays the flute badly, but with great confidence.",
	{ skin = "D9A066", main = "7A4E2B", trim = "8BC34A", glow = "C6FF8A", hair = "5B3718",
	  hs = "curly", beard = "short", body = "beast", crown = "horns", r = "flute" })
```

Order: id, name, zone id, rarity, mythology, one-line description, recipe. All recipe words are listed at the top of the file. `GodForge` builds the model, `Kit.godIcon` makes the icon, and the index, odds and income update by themselves.

- Seasonal gods use `sg("winter", ...)` near the end of the file.
- Give rare gods more: `scale`, `halo`, `wings`, `seat` and `x` extras. Stay under about 220 parts.
- Each zone has one SECRET god, named in `Zones.luau` as `secret`. Boss and invasion events use it.
- If the number of gods changes, review the top tiers (72 and 90) in `Quests.Milestones` and in the "index" achievement.
- Give every zone at least two gods of each common rarity, or players will see repeats.
- Preview it with `npm run gods` in `tools/preview`.

## A boss: `Bosses.luau`

One per zone. `strikes` lists its attacks in the order it uses them; the kinds are explained at the top of the file. `recipe` works like a god's, with the boss bodies `beast4`, `kraken`, `typhon` and `wyrm`. Its lair is a building in `Places.luau` with an `arena` and a `door`.

## A building: `Places.luau` and `Structures.luau`

Add its position to `Places.luau`, write a builder in `Structures.luau`, and call it for its zone. Then run the walk check in [TESTING.md](TESTING.md).

## A new rifle: `Snipers.luau`

Add a line to `list` in price order, with a `style` (colours, material, barrel length, shape). Shapes are in `SniperForge.luau`. Add a sound under `shots` in `Sounds.luau`. Players must buy rifles in order.

## A new zone

This needs code as well as data:
1. `Zones.luau`: entry in `Order` and `Info` (centre, radius, price, multipliers, arrival point, secret god).
2. `Gods.luau`: gods for it, including at least one low rarity.
3. `Heightmap.luau`: its shape and ground material, plus a path in `PATHS`.
4. `Scenery.luau`: a builder for landmarks, and its relic.
5. `Quests.Relics`: the relic's name and hint. The Clover charm currently needs 6 relics (`UNLOCK` in `Progress.luau`).
6. `Ambience.luau`: its mood in `MOOD`.

## Quests, achievements and rewards: `Quests.luau`

A quest's `event` must be one that a service reports with `S.Quests.report(p, event, amount)`. Events in use: `capture`, `rarePlus`, `epicPlus`, `legendaryPlus`, `halo`, `longshot`, `discover`, `seasonal`, `target`, `upgrade`, `treasure`, `sell`, `like`, `token`, `dailyDone`, `boss`.

Rewards everywhere use the same fields: `minutes` (of the player's own income), `glory`, `stars`, `luckPotions`, `gloryPotions`, `tokens`.

## Events: `Events.luau`

Simple events only need numbers: `luck`, `glory`, `sightings`, `seconds`. Set `auto = true` to let it happen by itself. Special behaviour (meteors, boss, invasion) lives in `Services/Events.luau`.

## Seasons: `Seasons.luau`

Dates are `{ month, day }` in UTC. A season may set colours, weather, tokens, a rifle, a charm, a decoration and a target type. Test one early from the Admin window.

## Upgrades: `Upgrades.luau`

`value(level)` is used by both the game and the screen. A brand new kind of upgrade also has to be applied in `Formulas.stats`.

## Robux items: `Store.luau`

Create the pass or product on the Creator Dashboard, then paste its id. Mark anything that affects luck with `luck = true`, so odds and regional rules apply. A new pass also needs its effect coded: search for `passes.` to see the existing ones.

## Sounds: `Sounds.luau`

`name = { id, volume, pitch }`. Rifles can have a second layer: `{ id, volume, pitch, id2, volume2, pitch2 }`. For your own audio use `"rbxassetid://<number>"`. Don't assume older `rbxasset://sounds/...` files exist: many were removed.

## A new window

Add `src/gui/Panels/<Name>.luau` returning `{ title, color, w, h, build = function(body, ctx) end }`, then open it with `Panels.open("<Name>")`. Optional functions on `ctx`: `onOpen(arg)`, `onClose()`, `tick()` (when Glory changes) and `slow()` (twice a second). Use `Kit` for every element, and add the window to the panel checks in `tests/client.luau`.
