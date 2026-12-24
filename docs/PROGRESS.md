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
| Shooting, halo, capture, blessings | yes | yes |
| Scope | yes | yes, including menus afterwards |
| Collection, index, selling, locking | yes | no |
| Upgrades, rifles, zones, travel | yes | upgrades only |
| Base, pedestals, themes, decorations | yes | placing gods only |
| Tutorial | yes | reached step 5 of 5 |
| Treasures | yes | yes |
| Quests, achievements, streak, gifts, offline income | yes | no |
| Ascending, Star perks, charms | yes | no |
| Trading | yes | works between two players (Finn, 2026-12-23, Server & Clients). Cancel, changed offer and leaving halfway not confirmed yet |
| Trade crash recovery | yes, simulated DataStore | no, saving was off |
| Automatic and admin events | yes | no |
| Studio-only "Give Glory" and "Go to boss" buttons (`finn` branch) | yes | yes |
| Zone bosses and lairs (`finn` branch) | yes, all six beaten | all six wake, move and strike; the Kraken beaten with rewards, and a knock-out seen |
| Enterable buildings (`finn` branch) | walk check reaches every floor | the six lairs entered; stairs, towers and the smaller buildings not walked |
| New god models, 24 new gods (`finn` branch) | yes | seen in game |
| No repeats, luck refresh, zone favor (`finn` branch) | yes | seen on Spawn Beach |
| Seasons | yes | Christmas and Winter were active; not checked in detail |
| Global leaderboards | runs in tests | board shows current players; saved scores not tested |
| Robux shop | yes | no, and items have no ids yet |
| Saving, session lock | yes, simulated DataStore | no, saving was off |
| Phone layout | layout and buttons | no real device |
| Gamepad | firing and scope are bound | no; menus with a gamepad are untested |

## In progress

Work is split into three sections. Each issue lists its tasks and main files. Ask the owner before working in another section.

| Section | Owner | Issue |
|---|---|---|
| Core game, trading and saving | `isaaccoogan96-byte` | [#4](https://github.com/bolindsey750-arch/Sniping-for-Gods/issues/4) |
| World, gods and events | Bo | [#5](https://github.com/bolindsey750-arch/Sniping-for-Gods/issues/5) |
| Menus, sound and phones | Ted | [#6](https://github.com/bolindsey750-arch/Sniping-for-Gods/issues/6) |

The full playtest steps are in [#3](https://github.com/bolindsey750-arch/Sniping-for-Gods/issues/3).

To claim anything else, add a line here, then fetch and synchronize with `origin/main` before editing.

## Needs checking in Studio first

These fixes are in the code, but weren't confirmed in Studio:

1. **Pointer after scoping: confirmed in Studio on 2026-12-23** by Finn with a real mouse, on the `finn` branch. With a menu open, Q and right-click no longer open the scope. Note for AI agents: a remote-controlled pointer stays stuck in the middle after scoping even though Roblox reports it unlocked, so check this by hand.
2. **Chat box.** It should sit bottom left on PC and never cover the menu.
3. **Tutorial pointing hand.** It must not cover the tutorial card.
4. **Sounds.** The load error is gone, but nobody has listened to the new sounds. They were chosen without hearing them.

## Known bugs and unfinished parts

| Issue | Where | Notes |
|---|---|---|
| All 12 Robux items have `id = 0` | `Config/Store.luau` | Hidden from players until ids are added |
| No music | `Config/Sounds.luau`, `music = {}` | Add sound ids you have the right to use |
| Sounds are basic | `Config/Sounds.luau` | Only 6 built-in files are used, at varied pitch |
| Server size | Roblox website | Must be set to 12, because there are 12 bases |
| `tests/check.sh` prints about 25 messages | test tool | Known noise; see [TESTING.md](TESTING.md) |
| Part count nearly doubled | `Structures.luau` | About 8,700 parts, streamed. Not profiled on a phone |
| Performance is unmeasured | whole game | Never profiled on a phone or with 12 players |
| Name plates may overlap | `GodView.luau` | Made smaller, but close gods can still overlap |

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
