# Session handoff

- **Date:** 2026-12-23
- **Agent:** Claude Code
- **Branch:** `feature/initial-project-import`
- **Author / developer:** The agent that built the first version of the game, for the project owner

## Summary of changes

Imported the complete first version of Sniping for Gods with its tests, developer tools and documentation. The game was built in one continuous effort from the owner's written brief. The automated tests pass. It ran in a real Roblox Studio session, which revealed problems the tests couldn't. Those were fixed, but the last fixes haven't been confirmed in Studio.

Game code in `src/` and `default.project.json` was imported unchanged.

## Development history

1. **Research.** Looked at how popular Roblox collection games handle first minutes, reward loops, rarity, events and shops, and at current Roblox rules on odds, paid random items and publishing. Lessons were used, not assets or exact mechanics.
2. **Core loop.** Island, zones, rifles, sightings, shot checking, captures, collection.
3. **Progression.** Upgrades, luck, rifles, bases, themes, decorations.
4. **Long-term systems.** Trading with a crash-safe ledger, selling, index, quests, achievements, Ascending, charms.
5. **Live systems.** Seasons, automatic and admin events, leaderboards, Robux shop.
6. **Polish.** Effects, zone moods, phone layout, sounds, performance limits.
7. **Testing tools.** A simulated Roblox engine, an economy simulator, and preview pictures of gods, island and screens.
8. **Balance.** The first economy was finished in about 90 minutes, so it was rebuilt around the simulator.
9. **Studio playtest, partial.** Two sessions, described below.

## Current working state

- Builds with Rojo into a place with 71 scripts.
- 57 rules, 141 server, 39 PC client and 39 phone client checks pass.
- [PROGRESS.md](../PROGRESS.md) has a table of what has been seen in Studio and what has not.

### What the Studio playtest showed

**Session 1** (an earlier build): the place opened and ran. Island, gods, guide characters, rifle, interface, leaderboards, tutorial, treasure, shooting, capturing, placing gods and upgrades all worked. No script errors. Problems found and later fixed: missing sounds, blocky path, grass that looked like fur, muddy gold, old chat system covering the menu, tutorial card in the way, too much brightness, oversized rifle, large name plates, and the pointer staying locked after scoping.

**Session 2** (with those fixes): loaded with no sound errors, correct colours, smooth path and new chat. The session ended early, before menus were opened. It revealed the chat window covering Shop and Gods, and the tutorial hand covering its card. **Both were fixed afterwards and haven't been seen in Studio.** The pointer moved freely outside the game window after a scope test, but opening a menu afterwards wasn't confirmed.

## Not obvious from the code

- **The Studio edit view is empty.** `Main.server.luau` builds the world at run time. Don't "fix" this by adding parts by hand.
- **`CharacterAutoLoads` is false** in the project file, so nobody falls through a world that isn't there yet. The server turns it on.
- **`Data` starts last.** Other services must be listening before players load.
- **`clientReady`** is set by the `hello` request. No state is sent before it.
- **The clock matters.** Shots use `workspace:GetServerTimeNow()` on both sides. Using `os.clock()` or `tick()` for god movement breaks aiming.
- **Slots are text keys** (`"1"`, `"2"`), because DataStores turn sparse number keys into something else.
- **God ids, rifle ids and other config ids are permanent**, because saves contain them.
- **Christmas sits on top of Winter.** `Season.mainId()` is the season with tokens and shop. `Season.lookId()` decides decorations.
- **Event gods are "normalized".** They count hits and ignore power.
- **`Gods.Info[id].short`** is the name before the comma. Use it where space is tight.
- **Button text lives in a child label called `Words`.** Setting `.Text` on the button does nothing useful.
- **Camera sway and recoil** are removed before Roblox's camera script and added again after it. Changing the order makes the view drift.
- **`_G.SFG`** exposes every service in the Studio server command bar.
- **Everyone is an admin in Studio.** In the live game it's the owner, listed users, and high ranks of the owning or listed group.
- **Weekend and season results depend on the date**, so tests set the clock (`M.epoch`).

## Known issues and how to reproduce them

| Issue | How to see it |
|---|---|
| Robux items invisible to players | Expected while `id = 0`. In Studio, open Shop and use the TEST buttons |
| "Saving is OFF" message | Press Play in Studio without API access. Expected |
| A 13th player has no base | Set the server size above 12 and fill it |
| Name plates can overlap | Stand where two gods drift close together |
| No music | `music = {}` in `Config/Sounds.luau` |
| Red text about a sound file | Only if a sound that Roblox doesn't ship is added to `Config/Sounds.luau` |
| Old version keeps appearing in Studio | The file was already open. Close it with Don't Save, then open the new build |

The full list, including unmeasured risks, is in [PROGRESS.md](../PROGRESS.md).

## Approaches that failed

See "Tried and abandoned" in [DECISIONS.md](../DECISIONS.md). The most expensive lessons:

- **Passing tests hid real problems.** Sounds, terrain look, materials, chat and pointer locking only failed in real Studio. Playtest after any change to input, camera, looks or sound.
- **Economy by intuition was far off.** Simulate first.
- **A test that presses every button also switches settings off**, which made later checks fail for the wrong reason. Restore settings in tests.

## Decisions

- This repository replaces the original standalone project folder.
- Every important decision from the first build, including abandoned approaches, is now in `docs/DECISIONS.md`. Existing entries were kept.

## Modified files

Added:

- `default.project.json`, `rokit.toml`, `.gitattributes`
- `src/`: the game
- `tests/`: `run_all.sh` is new. `check.sh` now downloads its type definitions and uses a temporary folder instead of fixed paths
- `tools/`: the preview tools and API list builder, changed to work from any folder
- `docs/SETUP_GUIDE.md`, `docs/TESTING.md`, `docs/CONTENT_GUIDE.md`
- This handoff

Updated:

- `README.md`, `.gitignore`, `docs/PROJECT.md`, `docs/ARCHITECTURE.md`, `docs/DECISIONS.md`, `docs/PROGRESS.md`
- `AGENTS.md`, `CLAUDE.md`, `docs/workflows/`, `.cursor/rules/shared-memory.mdc`, `.grok/rules/shared-memory.md` and `.github/pull_request_template.md`: GitHub as the only official copy, synchronize first, push often, never force-push

The skills and commands in `.agents/`, `.claude/`, `.cursor/` and `.grok/` are unchanged. They already point to the shared workflows.

Left out on purpose: built `.rbxl` files, generated pictures and data, `node_modules`, downloaded tools and conversation transcripts.

## Testing results

Run on the imported folder, not the original:

- `tests/run_all.sh`: all suites passed, place built and checked
- `tests/check.sh`: only the known noise described in [TESTING.md](../TESTING.md)
- `tests/simulate.luau 7 100`: milestones as listed in [TESTING.md](../TESTING.md)
- `tools/preview`: installed from its manifest and produced gods, world and PC interface pictures
- Search for credentials and machine-specific paths: none found

Not checked: installing tools through Rokit from a clean computer. The three pinned versions exist as published releases.

## Unresolved issues

- Four fixes need checking in Studio. See "Needs checking in Studio first" in [PROGRESS.md](../PROGRESS.md).
- Most menus, five of the six zones, events, two-player trading and real saving have never been tried in Studio.
- Robux items have no ids, so the shop's Robux section is hidden from players.
- Performance has never been measured on a phone or with a full server.

## Recommended next steps

1. Rebuild, open in Studio, and check the four fixes.
2. Work through the playtest checklist in [TESTING.md](../TESTING.md).
3. Test trading with two players, then saving in a private published copy.
4. Follow the priorities in [PROGRESS.md](../PROGRESS.md).

## Shared memory updates

All four project docs, three new guides, the agent instructions and both session workflows, as listed under "Modified files".
