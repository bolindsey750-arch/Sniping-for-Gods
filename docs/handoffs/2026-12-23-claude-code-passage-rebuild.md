# Session handoff

- **Date:** 2026-12-23
- **Agent:** Claude Code
- **Branch:** `finn`
- **Author / developer:** Finn

## Summary of changes

The whole game was rebuilt around a new loop: gods walk through the Passage from portal to portal, players snipe them from a balcony, and every hit rolls luck, size and variant with true odds. All 117 god models were kept, one file each, behind a central registry.

## Decisions

See "The rebuild" in `docs/DECISIONS.md`. Finn's brief asked for direct work on `main` and for the other branches to be removed. The group's approval rule was merged while this session was running, so the work went to `finn` with a pull request, and no branch was deleted.

## Modified files

- New: `src/shared/GodModels/`, `GodRegistry`, `Odds`, `Walk`, `Layout`, `Config/Balance`; services `Hunt`, `Temple`, `Rifle`, `Fame`; world `Passage`, `Balcony`, `Temples`; client `Walkers`, `Stage`, `TempleView`, `Veils`; `gui/Reveal` and most windows
- Rewritten: `Data`, `Admin`, `Sniper`, `Effects`, `Hud`, `Config/Rarities`, `Zones`, `Snipers`, all tests, all game docs
- Removed: island terrain, sightings, capture, trading, seasons, events, quests, shop, bosses, preview tools (in Git history, see `docs/ARCHIVE.md`)

The branch also contains merges of the older branches that keep their history but none of their files, so nothing is lost if a branch is ever removed.

## Testing results

- `tests/run_all.sh` passes.
- Checked in Roblox Studio with one player on a PC: hall, catching, ordinary and very rare reveals, rifles, index, zones and temple windows, placing, income, travel, scope and zoom. 60 FPS.
- Not checked: two players, phones, gamepad, saving in Roblox, a full playthrough without admin tools.

## Unresolved issues

- See "Known gaps" in `docs/PROGRESS.md`.
- Bo's map and Ted's menus belonged to the island game and are not in the new one.

## Recommended next steps

1. Bo and Ted play it and review the pull request.
2. The group answers the open questions in `docs/DECISIONS.md`.

## Shared memory updates

`AGENTS.md`, `README.md` and every file in `docs/` except the workflows.
