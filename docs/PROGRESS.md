# Progress

Last updated: 2026-12-23

**Current state:** the full first version is built. All automated tests pass. It runs in Roblox Studio without script errors, but only part of it has been playtested there. It has never been published or played by two real players.

## Completed

- Shared AI memory for Grok Build, Claude Code, Cursor and Codex: `AGENTS.md`, `CLAUDE.md`, `docs/`, session workflows, handoffs, and native skills, commands and rules.
- Import of the complete game, its tests, developer tools and documentation.
- Collaboration rules updated so authorized developers and agents may commit and push directly to `main`. Feature branches and pull requests are optional. Agents must synchronize before starting and before pushing, preserve others' work, and never force-push.
- The game systems in the next table.

## Implemented game systems

"Tests" means the simulated engine in `tests/`. "Studio" means seen working in a real Roblox Studio session.

| System | Tests | Studio |
|---|---|---|
| Island, zones, landmarks | builds without errors | Spawn Beach and plaza only |
| Gods appear, move, flee | yes | yes |
| Shooting, head shots, capture, blessings | yes | head shots replace halo weak spot in code; confirm in Studio |
| Scope | yes | opens and closes; see "Needs checking" |
| Collection, index, selling, locking | yes | no |
| Upgrades, rifles, zones, travel | yes | upgrades only |
| Base, pedestals, themes, decorations | yes | placing gods only |
| Tutorial | yes | reached step 5 of 5 |
| Treasures | yes | yes |
| Quests, achievements, streak, gifts, offline income | yes | no |
| Ascending, Star perks, charms | yes | no |
| Trading, including crash recovery | yes | no, needs two players |
| Automatic and admin events | yes | no |
| Seasons | yes | Christmas and Winter were active; not checked in detail |
| Global leaderboards | runs in tests | board shows current players; saved scores not tested |
| Robux shop | yes | no, and items have no ids yet |
| Saving, session lock | yes, simulated DataStore | no, saving was off |
| Phone layout | layout and buttons | no real device |
| Gamepad | firing, scope and menus are bound | no; menus with a gamepad are untested in Studio |

## In progress

Work is split into three sections. Each issue lists its tasks and main files. Ask the owner before working in another section.

| Section | Owner | Issue |
|---|---|---|
| Core game, trading and saving | `isaaccoogan96-byte` | [#4](https://github.com/bolindsey750-arch/Sniping-for-Gods/issues/4) |
| World, gods and events | Bo | [#5](https://github.com/bolindsey750-arch/Sniping-for-Gods/issues/5) |
| Menus, sound and phones | Ted | [#6](https://github.com/bolindsey750-arch/Sniping-for-Gods/issues/6) |

Ted's menu work, halo removal and head shots are on `main`. Name plates, controller menus, god search, the SECRET reveal and head shots still need a Studio playtest before the issue boxes are ticked.

The full playtest steps are in [#3](https://github.com/bolindsey750-arch/Sniping-for-Gods/issues/3).

To claim anything else, add a line here, then fetch and synchronize with `origin/main` before editing.

## Needs checking in Studio first

These fixes are in the code, but weren't confirmed in Studio:

1. **Pointer after scoping.** Press Q twice, then click Shop. The pointer must move freely and the window must open.
2. **Chat box.** It should sit bottom left on PC and never cover the menu.
3. **Tutorial pointing hand.** It must not cover the tutorial card.
4. **Sounds.** The load error is gone, but nobody has listened to the new sounds. They were chosen without hearing them.
5. **Name plates.** Close gods should keep readable labels. Check two gods drifting together.
6. **Controller menus.** D-pad should move through buttons, A selects, B closes.
7. **God search and rarity filter.** Open Gods and filter the collection.
8. **SECRET reveal.** Capture a SECRET god and watch the longer reveal.
9. **Head shots.** Gods should have no halo. Hitting the head should show HEAD and do double damage.
10. **Phone and store art.** A real phone playtest, music with rights, and the game icon and thumbnails are still open on issue #6.

## Known bugs and unfinished parts

| Issue | Where | Notes |
|---|---|---|
| All 12 Robux items have `id = 0` | `Config/Store.luau` | Hidden from players until ids are added |
| No music | `Config/Sounds.luau`, `music = {}` | Add sound ids you have the right to use |
| Sounds are basic | `Config/Sounds.luau` | Only 6 built-in files are used, at varied pitch |
| Server size | Roblox website | Must be set to 12, because there are 12 bases |
| `tests/check.sh` prints about 25 messages | test tool | Known noise; see [TESTING.md](TESTING.md) |
| Economy simulator prints "index n/72" | `tests/simulate.luau` | Fixed text; there are 74 permanent gods |
| Performance is unmeasured | whole game | Never profiled on a phone or with 12 players |
| Name plates may overlap | `GodView.luau` | Close plates now shift apart in the simulated client. Confirm in Studio |

## Recommended next steps

1. **Finish the Studio playtest.** Use the checklist in [TESTING.md](TESTING.md): menus, all six zones, each admin event, each season, a big reveal, the base at every level.
2. **Two-player test:** trading, visiting, liking, shared gods, boss.
3. **Saving test** in a private published copy: leave and rejoin, switch servers, trade and then leave at once.
4. **Phone test** on a cheap device, then profile. Watch part counts near bases and in the Celestial zone.
5. **Sound pass:** listen to everything, then add proper effects and music.
6. **Create the Robux items** and paste in their ids. Test purchases before release.
7. **Release tasks** in [SETUP_GUIDE.md](SETUP_GUIDE.md): server size, content questionnaire, icon and thumbnails.
8. **Private soft launch.** Compare real progress with the simulator and adjust `Config`.

### Ideas for later

- A continuous check on GitHub that runs `tests/run_all.sh` for every pull request.
- Analytics for tutorial drop-off, first Ascension time and retention.
- More gods and zones. [CONTENT_GUIDE.md](CONTENT_GUIDE.md) explains how.
- Mesh versions of the rarest gods.
- Friend bonuses and group perks.

## Notes for the next session

Read the newest file in `docs/handoffs/` before starting. Fetch and synchronize with the latest `origin/main` first. Say clearly whether something was checked in the simulated tests or in real Roblox Studio.
