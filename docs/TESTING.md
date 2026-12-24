# Testing

## Automated tests

```bash
rokit install        # once
tests/run_all.sh     # everything, stops at the first failure
```

Run single suites **from inside `tests/`**, because paths are relative:

| Command | What it does | Result on 2026-12-23 |
|---|---|---|
| `lune run rules.luau` | odds add up, content is complete, dates and bases are valid | 57 passed |
| `lune run server.luau` | real server: joining, shot checks, requests, economy, trades, crash safety, events, purchases, saving | 141 passed |
| `lune run client.luau` | real client against the real server on a PC screen: every window and button | 39 passed |
| `lune run client.luau - touch` | the same on a phone-sized touch screen | 39 passed |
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
| Ancient Desert | 5 min 30 s |
| Frozen Kingdom | 33 min |
| Underworld | 2 h |
| First Ascension | 3 h 15 min |
| Olympus Mountain | 8 h 20 min |
| Celestial Island | 20 h 40 min |
| Infinity Sniper | not reached in 100 h |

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

**World:** in each zone check lighting, gods, the relic, and lifts to the summit and sky. Also walk the named points of interest: Tide Pools, Campfire Circle, Shell Garden, Standing Stones, Hunter Shrine, Moss Grotto, Caravan Camp, Fallen Colossus, Oasis Well, Ice Fishing Hut, Frozen Falls, Aurora Shrine, Bone Garden, Broken Gate, Lost Altar, Fallen Titan, Olive Shrine and Moon Garden. Paths, spawn and bases should stay clear. In Studio, give yourself Glory from the **server** command bar:

```lua
for _, p in pairs(_G.SFG.Data.all()) do _G.SFG.Data.addGlory(p, 1e15) end
```

**Events:** every button in the Admin window, each season, then "auto"

**Two players:** Test tab, Server & Clients, 2 players
- [ ] Trade: offer, change (countdown must cancel), complete, cancel, leave halfway
- [ ] Visit, inspect and like the other base
- [ ] Both shoot a shared god and the boss

**Saving:** publish privately and turn on Studio API access
- [ ] Leave and rejoin; everything is still there
- [ ] Trade, then both leave at once and rejoin
