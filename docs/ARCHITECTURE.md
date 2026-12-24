# Architecture

## Technology

| Part | Choice | Version |
|---|---|---|
| Game language | Luau, on Roblox | current Roblox |
| Files to place file | [Rojo](https://rojo.space) | 7.8.1 |
| Test runner | [Lune](https://github.com/lune-org/lune) | 0.11.2 |
| Type checker | [luau-lsp](https://github.com/JohnnyMorganz/luau-lsp) | 1.71.0 |
| Tool installer | [Rokit](https://github.com/rojo-rbx/rokit), reads `rokit.toml` | any recent |
| Preview pictures (optional) | Node, three.js, Playwright | `tools/preview/package.json` |

The game has **no third-party Luau packages and no uploaded assets**. Models are built from parts in code, and sounds are Roblox's built-in files. It needs **no environment variables or secrets**, so there is no `.env.example`.

Optional variables for developer tools only: `ROBLOX_TYPES` (your own type definitions file for `tests/check.sh`) and `CHROME_PATH` (a browser for the preview tools).

## Install, run, build, test

```bash
rokit install                                              # rojo, lune and luau-lsp

mkdir -p build
rojo build default.project.json -o build/SnipingForGods.rbxl   # build the place file

tests/run_all.sh                                           # all tests, then a checked build
tests/check.sh                                             # check code against Roblox's real API
```

On Windows, run the `.sh` files from Git Bash.

To play: open `build/SnipingForGods.rbxl` in Roblox Studio and press **Play**. For live syncing, run `rojo serve` and connect with the Rojo Studio plugin. More detail: [SETUP_GUIDE.md](SETUP_GUIDE.md) for Studio and publishing, [TESTING.md](TESTING.md) for tests.

**Edit the files in `src/`, not scripts inside Studio.** Changes made only in Studio are lost at the next build.

## Directory map

```text
default.project.json   Rojo project: where each folder lands in Roblox, plus Lighting, streaming and chat settings
rokit.toml             pinned tool versions
src/shared/            -> ReplicatedStorage.Shared (used by server and client)
  Config/              all game data and balance numbers; most content changes happen here
  Formulas.luau        odds, stats, prices, income
  GodPath.luau         where a god is at any moment
  Heightmap.luau       the island's shape as a function
  BaseLayout.luau      positions of plots, floors and pedestals
  GodForge.luau        builds a god's model from its recipe
  SniperForge.luau     builds rifle models
  PartKit.luau, NumberFormat.luau, Net.luau
src/server/            -> ServerScriptService.Server
  Main.server.luau     entry point: builds the world, starts services
  World/               Terrain, Scenery (landmarks, characters, boards), Structures (buildings you can enter), Plots (bases)
  Services/            one module per system
src/client/            -> StarterPlayerScripts.Client
  Main.client.luau     entry point: loading screen, controllers, interface
  Controllers/         State, Sniper, GodView, BossView, BaseView, Effects, Sounds, Ambience
src/gui/               -> StarterGui.Interface.UI
  Kit.luau             shared look: buttons, cards, bars, windows, 3D icons
  Hud, BossBar, Notices, Tutorial
  Panels/              one module per window
tests/                 simulated Roblox engine and test suites
tools/preview/         draws gods, island and screens without Studio
tools/build_api_json.py  refreshes the Roblox API list used by the tests
docs/                  shared project memory, session workflows and handoffs
AGENTS.md              rules for every AI agent; CLAUDE.md imports it
.agents/ .claude/ .cursor/ .grok/   thin adapters for each AI tool, all pointing to AGENTS.md and docs/
```

## How the server starts

`Main.server.luau`:

1. Builds terrain and scenery (about two seconds) and sets `workspace.WorldReady`.
2. Requires every service in `ORDER`, calls `init(S)` on each, where `S` is the table of all services.
3. Turns on character spawning. `Players.CharacterAutoLoads` is false in the project file on purpose.
4. Calls `start()` on each service, with **Data last**, so players only load when everything is listening.
5. Sets `ReplicatedStorage.ServerReady`. Clients wait for it.

In Studio, `_G.SFG` holds the services for the command bar.

### Services

| Service | Job |
|---|---|
| `Actions` | Single gateway for client requests: type checks, cooldowns, error catching |
| `Data` | Saves, session lock, autosave, passive income, sending changes to clients |
| `Sightings` | Which gods appear, where and for whom |
| `Bosses` | Zone bosses: waking, strikes, knock-outs, rewards, rest times |
| `Capture` | Checks shots, applies damage, rolls captures |
| `Base` | Plots, pedestals, themes, decorations, likes, inspecting |
| `Progress` | Upgrades, rifles, zones, travel, selling, Ascending, charms, potions, settings, relics, tutorial |
| `Quests` | Daily, weekly and seasonal quests, achievements |
| `Rewards` | Daily streak, playtime gifts, offline income, treasures |
| `Season` | Which season is on, tokens, event shop, look of the island |
| `Events` | Automatic and admin events, server-wide multipliers |
| `Trade` | Trading and its crash-safe ledger |
| `Store` | Game passes, products, receipts, regional policy |
| `Admin` | Permissions, commands and logging |
| `Board` | Global leaderboards |

### Client modules

| Module | Job |
|---|---|
| `State` | Read-only copy of the save; `State.on(key, fn)`, `State.act(name, ...)`, `State.message(name, fn)` |
| `Sniper` | Aiming, firing, scope, sway and recoil for mouse, touch and gamepad |
| `GodView` | Draws sightings and answers "what am I aiming at?" |
| `BossView` | Red strike warnings, impacts, signs over the lairs |
| `BaseView` | Draws gods in nearby bases only |
| `Effects` | Tracers, bursts, capture bubble, damage numbers, camera shake |
| `Ambience` | Zone lighting, weather, treasures, world prompts |
| `Sounds` | Plays entries from `Config/Sounds` |

## Client and server messages

`Net.luau` creates four remotes in `ReplicatedStorage.Remotes`:

| Remote | Direction | Use |
|---|---|---|
| `Action` (RemoteFunction) | client asks server | every request; returns `ok, result` |
| `Shot` (RemoteEvent) | client to server | `sightingId, origin, direction, time` |
| `Event` (RemoteEvent) | server to client | named messages |
| `Fx` (UnreliableRemoteEvent) | server to client | other players' tracers |

**Actions:** `hello`, `place`, `unplace`, `placeBest`, `upgradeBase`, `theme`, `buyDecor`, `setDecor`, `like`, `inspect`, `upgrade`, `starUpgrade`, `buySniper`, `equipSniper`, `equipSkin`, `buyZone`, `travel`, `visit`, `lift`, `sell`, `lock`, `rebirth`, `charm`, `potion`, `setting`, `relic`, `claimQuest`, `claimAch`, `claimDaily`, `claimPlay`, `claimOffline`, `treasure`, `meteor`, `seasonBuy`, `buyRobux`, `tradeRequest`, `tradeAnswer`, `tradeOffer`, `tradeReady`, `tradeCancel`. Admin only: `adminEvent`, `adminSeason`, `adminStop`, `adminSay`, `adminLog`, `adminGlory` (test Glory) and `adminLair` (jump to a boss), both refused outside Studio.

**Event names:** `state`, `gods`, `sight`, `gone`, `hit`, `shield`, `captured`, `slipped`, `base`, `events`, `season`, `zone`, `meteor`, `announce`, `toast`, `reward`, `arrived`, `trade`, `tradeAsk`, `tradeDone`, `tradeEnd`, `bosses` (state of every lair), `strike` (a warning shape and when it lands), `struck` (you were hit).

### Adding a request

```lua
S.Actions.on("myAction", { "id", "int?" }, function(p, id, count)
	-- p is the player's profile. Look up prices and rules here, never trust them from the client.
	return true, "Done!"
end, 0.3) -- cooldown in seconds
```

Argument types: `string`, `id`, `int`, `bool`, `ids`; a trailing `?` makes one optional. On the client: `local ok, result = State.act("myAction", id, count)`. When `ok` is false and the result is text, the player sees it automatically.

### Changing saved data

Change `p.data`, then call `S.Data.touch(p, "keyName")`. Changed keys are sent to the client five times a second. Gods use `Data.addGod`, `Data.removeGod` and `Data.touchGod`. Money uses `Data.addGlory` and `Data.spend`.

## How a shot works

1. The client finds the target with `GodView.pick`, plays effects at once, and sends the shot.
2. `Capture.shoot` checks the reload time. `Capture.check` then checks origin (within 14 studs of the character), direction, time (0.9 s in the past to 0.15 s ahead), range, aim against the god's position **at that time**, and walls.
3. The server rolls criticals, damage and the capture, then sends the result.

God positions are never sent over the network. `GodPath.position(s, time)` gives the same answer on server and client from a seed, so **both must use `workspace:GetServerTimeNow()`** and any change to `GodPath` must stay a pure function of its inputs.

Rejected shots are counted by reason in `Capture.Rejects`, which is useful when shots feel wrong.

## Which god appears

`Formulas.sightingOdds(zone, luck, seasons, near)` is the only source of odds. The server rolls with it and the Luck & Odds window shows it.

- Each zone has a `favor` that multiplies luck for Uncommon to Legendary gods. Mythical and rarer gods use only the player's own luck.
- `near` lists the gods already in view. They are skipped while another god of the same rarity is free, so **the chance of each rarity never changes**. The window passes the same list, so its numbers stay exact.
- If most rolls would repeat a god (`Economy.MaxRepeatChance`), the spawner waits. It decides this before rolling, so it doesn't bend the odds either.
- When a player's luck jumps, gods nobody has hit yet are replaced, so an upgrade shows at once.

## Buildings and bosses

`Config/Places.luau` lists every building: position, direction, levelled ground, treasure, boss arena and door. The terrain, scenery, spawner and bosses all read it, so **move a building only there**. `Structures.luau` builds them in local space with the front door at -Z.

Smooth terrain is drawn up to two studs above the height it is given. Buildings therefore stand on `Places.Lift`, and `Places.digAt` scoops out the ground under their floors. Without both, terrain covers the floors in Roblox even though previews look right.

`Bosses.luau` runs each lair: asleep, awake, resting. A boss is a shared sighting with `lair` set, counted in hits. Strikes are plain numbers (circles, strips, safe circles). The server plans them, sends them with a landing time, then checks `Bosses.isHit` against player positions itself. The client only draws them. A knock-out refills health and moves the player to the door, so nobody dies or loses anything. Bosses can be looked up in `Gods.Info` for their model, but are not in `Gods.Order`, so they never enter the collection, trades or normal odds.

## Saved data

Roblox DataStores used:

| Store | Key | Contents |
|---|---|---|
| `SFG_Players_v1` | `u_<userId>` | `{ data, lock = { job, t } }` |
| `SFG_Trades_v1` | `p_<userId>`, `t_<tradeId>` | trades still being settled |
| `SFG_AdminLog` | `day_<day number>` | up to 500 admin commands per day |
| `SFG_Top_glory`, `_captures`, `_rebirths` | `<userId>` | ordered stores for the boards |

MessagingService topics: `SFG_Admin` (events for all servers), `SFG_Secret` (a SECRET capture elsewhere).

- The full save shape is `TEMPLATE` in `Data.luau`. New fields added there are filled in for old saves automatically.
- An owned god is `{ id, b = blessing?, z = zone (seasonal only), k = locked?, p = caught with paid luck?, t = time }`, stored under a unique 16-character id.
- `Data.clean` removes gods that no longer exist in the config. **Renaming a god's id deletes it from every save.** Never rename or reuse ids.
- **Session lock:** a server claims a save for 10 minutes and renews it on each save (every 150 s). Another server waits up to about a minute, then asks the player to rejoin.
- **Leaderboard Glory** is stored as a logarithm, because the real values are too large for ordered stores.

## Trading safety

1. Both players are ready, the 5 second countdown ends, and every god is checked again.
2. A pointer for each player, then one trade record, are written to `SFG_Trades_v1`. **The trade is real once the record exists.**
3. The gods are swapped in memory without yielding, and both saves are written.
4. If both saves succeed, the record is removed.
5. If a server dies in between, `Trade.recover` finishes the trade when each player next joins. `data.trades` remembers finished ids so nothing is applied twice.

Read `Trade.luau` and the "Trade crash safety" tests before changing any of this.

## Purchases

`Store.receipt` grants a product once per purchase id and answers "granted" only after the save succeeds. Passes are checked at join and after a purchase prompt. `PolicyService` decides whether paid luck is offered and whether gods caught during paid luck can be traded. If the policy can't be read in a live server, the careful answer is used.

## Performance choices

- StreamingEnabled (256 minimum, 900 target).
- Gods are drawn only on each client, with less detail on phones or when the low graphics setting is on.
- Distant gods update every third frame.
- Bases draw at most 70 nearby gods (24 on phones or low graphics).
- Terrain is written in thin bands, about two seconds at server start.
- Scenery is about 8,700 parts in total, spread over the island and streamed. (`npm run dump` prints part counts by zone.)

## Shared memory architecture

Project knowledge lives in Git, not in any agent's private conversation store.

- `AGENTS.md` is the instruction source of truth.
- `CLAUDE.md` imports `AGENTS.md` so Claude Code loads the same rules.
- `docs/` holds durable project facts.
- `docs/handoffs/` stores session context in separate files to reduce merge conflicts.
- Native skills and commands for each agent point at `docs/workflows/` instead of copying a second procedure.

## How to update this file

When structure, dependencies, network messages, saved data or setup steps change, update this file in the same change.
