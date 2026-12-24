# Session handoff

- **Date:** 2026-12-23
- **Agent:** Grok Build
- **Branch:** `bo`
- **Author / developer:** Bo

## Summary of changes

Bo asked for fixes on the Passage rebuild: hitboxes, a wall between unlocked and locked zones, fewer gods at once, slower sniping, and no cursor while sniping.

`bo` now contains Finn's Passage rebuild and these fixes. Shots use a body capsule and a head sphere that follow the walking character. Each locked zone has a half-transparent wall across the hall. The server keeps at most 3 gods in a zone and 14 in the hall, and zones spawn more slowly. Mouse sniping hides the cursor, aims from the middle of the screen, and turns more slowly.

## Decisions

See "Capsule hits, locked-zone walls, fewer walkers" in `docs/DECISIONS.md`.

## Modified files

- `src/shared/Walk.luau`
- `src/shared/Config/Balance.luau`
- `src/shared/Config/Zones.luau`
- `src/server/Services/Hunt.luau`
- `src/client/Controllers/Walkers.luau`
- `src/client/Controllers/Veils.luau`
- `src/client/Controllers/Sniper.luau`
- `src/gui/Hud.luau`
- `tests/rules.luau`
- `tests/server.luau`
- `docs/PROGRESS.md`
- `docs/ARCHITECTURE.md`
- `docs/TESTING.md`
- `docs/CONTENT_GUIDE.md`
- `docs/DECISIONS.md`
- `docs/handoffs/2026-12-23-grok-build-passage-aim.md`

## Testing results

- `tests/run_all.sh` passed: rules 77, server 44, client PC 19, client phone 19, place check.
- Not checked in Roblox Studio: hit feel, wall look, god count, cursor, and look speed. The simulated tests do not draw or take mouse input.

## Unresolved issues

- Studio playtest of these fixes is still open.
- The Passage rebuild itself is still waiting for approval before it reaches `main`.

## Recommended next steps

1. Open `build/SnipingForGods.rbxl` and play: shoot bodies and heads, look at the locked-zone walls, count the gods, and check that the cursor hides while sniping and returns in menus.
2. Tune `BodyRadius`, `HeadRadius`, `ZoneWalkers`, `MaxWalkers` and the sniper sensitivity if the playtest asks for it.
3. Open a pull request from `bo` only after that playtest, and leave approval to Finn and Ted.

## Shared memory updates

`PROGRESS.md`, `ARCHITECTURE.md`, `TESTING.md`, `CONTENT_GUIDE.md`, `DECISIONS.md`, and this handoff.
