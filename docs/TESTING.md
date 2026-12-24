# Testing

## Automated tests

```bash
rokit install        # once
tests/run_all.sh     # everything, stops at the first failure
```

Run single suites **from inside `tests/`**, because paths are relative:

| Command | What it does | Result on 2026-12-23 |
|---|---|---|
| `lune run rules.luau` | odds add up, content is complete, dates and bases are valid | 114 passed |
| `lune run server.luau` | real server: joining, shot checks, requests, economy, trades, crash safety, events, purchases, saving | 224 passed |
| `lune run client.luau` | real client against the real server on a PC screen: every window and button | 82 passed |
| `lune run client.luau - touch` | the same on a phone-sized touch screen | 82 passed |
| `lune run place_check.luau ../build/SnipingForGods.rbxl` | the built place contains every script | passes |
| `lune run simulate.luau 7 100` | plays 100 hours of the economy with random seed 7 | prints milestones, no pass or fail |
| `./check.sh` | checks code against Roblox's real API definitions | see below |

### How the simulated engine works

`mock.luau` imitates the parts of Roblox the game uses: instances, services, remotes, DataStores, time and interface layout. It rejects classes and members that aren't in `api.json`. `harness.luau` starts the real server and gives helpers: `H.join`, `H.act`, `H.shoot`, `H.ok`, `H.errors`.

If a test fails with "unknown member", first check that the member exists in Roblox. If it does, add support to `mock.luau`. To refresh the API list, run `tests/check.sh` once, then `python3 tools/build_api_json.py tests/.types/globalTypes.d.luau`.

### Reading `check.sh`

It prints about 25 messages of the form `Key 'Controllers' not found in external type 'Instance'`, plus similar ones for `Kit`, `Hud`, `Notices`, `Panels`, `Tutorial`, `UIStroke` and `Position`. **Those are noise:** the checker can't follow lookups by name. Look for anything else, especially `Unknown global`, `UnknownType`, or a key missing from a specific Roblox class.

The first run downloads Roblox type definitions into `tests/.types/`.

### Balance changes

Run `simulate.luau` before and after changing `Config`, and compare. Current milestones with seed 7:

| Milestone | Active play time |
|---|---|
| Basic Sniper | 50 seconds |
| 10 pedestals | 3 min |
| Ancient Desert | 4 min 45 s |
| Frozen Kingdom | 28 min |
| Underworld | 1 h 37 min |
| First Ascension | 2 h 27 min |
| Olympus Mountain | 6 h 17 min |
| Celestial Island | 17 h 22 min |
| Infinity Sniper | not reached in 100 h |

### Can players walk through the buildings?

After changing `Structures.luau` or `Places.luau`, run this inside `tests/` (needs Python with numpy):

```bash
mkdir -p out && lune run world_dump.luau && python3 walk.py
```

It floods the floor from every front door and reports any room, balcony or tower top a player couldn't reach. Add `-v` to see where it got stuck. It can't see how Roblox smooths terrain, so also look at the building in Studio.

## Preview pictures without Studio (optional)

```bash
cd tools/preview
npm install
npx playwright install chromium   # or set CHROME_PATH to an installed Chrome
npm run dump                      # needs lune
npm run gods                      # every god and rifle
npm run world                     # the island from 15 viewpoints
npm run ui                        # every screen, PC size
npm run ui:touch                  # every screen, phone size
```

Pictures land in `tools/preview/out/`. The interface preview also reports text that doesn't fit. These are approximations: lighting, materials and particles differ from Roblox.

## Studio playtest checklist

Build, open the place, press **Play**, and keep **Output** open. Red lines are bugs. The orange "Saving is OFF" line is expected until API access is on.

**Basics**
- [ ] Loading screen clears; you stand by your base
- [ ] Shoot, hit a halo, capture, see the reveal
- [ ] Scope with Q and with right-click, un-scope, then click a menu button
- [ ] The tutorial can be finished

**Menus:** Shop, Gods, Upgrade, Quests, Ascend, Map, Base, Trade, Settings, Rewards, Admin, odds (click the luck counter)

**World:** in each zone check lighting, gods, the relic, and lifts to the summit and sky. To unlock things quickly, open **Admin** and use the **Give Glory** buttons. They exist only in Studio.

**Bosses:** Admin window, **Go to boss** (Studio only)
- [ ] Beat each of the six bosses; the reward appears and the sign says when it returns
- [ ] Stand in the red on purpose until you are knocked out
- [ ] Walk every staircase and tower

**Events:** every button in the Admin window, each season, then "auto"

**Two players:** Test tab, Server & Clients, 2 players
- [ ] Trade: offer, change (countdown must cancel), complete, cancel, leave halfway
- [ ] Visit, inspect and like the other base
- [ ] Both shoot a shared god and the boss

**Saving:** publish privately and turn on Studio API access
- [ ] Leave and rejoin; everything is still there
- [ ] Trade, then both leave at once and rejoin
