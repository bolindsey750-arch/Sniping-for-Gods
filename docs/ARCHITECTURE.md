# Architecture

## Technology

| Part | Choice | Version |
|---|---|---|
| Game language | Luau, on Roblox | current Roblox |
| Files to place file | [Rojo](https://rojo.space) | 7.8.1 |
| Test runner | [Lune](https://github.com/lune-org/lune) | 0.11.2 |
| Type checker | [luau-lsp](https://github.com/JohnnyMorganz/luau-lsp) | 1.71.0 |
| Tool installer | [Rokit](https://github.com/rojo-rbx/rokit), reads `rokit.toml` | any recent |

The game has **no third-party Luau packages and no uploaded assets**. Gods wear official Roblox catalog characters loaded at run time, everything else is built from parts in code, and sounds are Roblox's built-in files. It needs **no environment variables or secrets**, so there is no `.env.example`.

Optional variable for developers: `ROBLOX_TYPES` (your own type definitions file for `tests/check.sh`).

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
default.project.json   Rojo project: where each folder lands in Roblox, plus lighting and chat settings
src/shared/            -> ReplicatedStorage.Shared (server and client)
  GodModels/           one file per god: character look, part recipe, lore. Never delete one
  GodRegistry.luau     the central list: id, name, model, zone, rarity, spawn chance, income
  Config/              every balance number: Rarities (threads, sizes, variants), Zones, Snipers, Balance
  Odds.luau            the rolls, and the true chance of every result; income and selling price
  Walk.luau            where a walking god is at any moment
  Layout.luau          where the balcony, temples and pedestals stand
  GodModel.luau        builds a god: real Roblox character parts, dressed from the look
  GodRig.luau          poses, held gear, walk cycle, variant looks
  GodForge.luau        part-built version of every god, used while a character loads or if it can't
  SniperForge, PartKit, NumberFormat, Net
src/server/            -> ServerScriptService.Server
  Main.server.luau     builds the world, starts the services, answers `hello`
  World/               Passage (zones, portals), Balcony (shops, avenue), Temples, Props, Gear
  Services/            one module per system, below
src/client/            -> StarterPlayerScripts.Client
  Controllers/         State, Walkers, Sniper, Stage, TempleView, Veils, Effects, Sounds
src/gui/               -> StarterGui.Interface.UI
  Kit.luau             the shared look: buttons, cards, windows, 3D icons
  Hud, Reveal, Panels/ (one module per window)
tests/                 simulated Roblox engine and test suites
docs/                  shared project memory, workflows and handoffs
AGENTS.md              rules for every AI agent; the tool folders (.agents .claude .cursor .grok) point to it
```

## Server services

`Main` puts all services in one table `S`, calls every `init(S)`, then every `start()`.

| Service | Job |
|---|---|
| `Data` | loads, saves and locks profiles; Glory and god inventory; sends changed keys to the client; pays income |
| `Actions` | the only door for requests: checks argument types and cooldowns |
| `Hunt` | sends gods across the Passage, checks shots, rolls and hands out rewards |
| `Temple` | placing, selling, expanding |
| `Rifle` | the rifle in hand, buying rifles and zones, travel, settings, tutorial |
| `Fame` | announcements of very rare finds, today's best and the all-time board |
| `Admin` | test tools; everyone in Studio, otherwise the owner and `Balance.Admins` |

## Client modules

| Module | Job |
|---|---|
| `State` | the client's copy of the save, plus messages from the server |
| `Walkers` | draws the walking gods; `pick` answers what is under the crosshair |
| `Sniper` | shooting, scope, zoom, touch and gamepad. Mouse sniping hides the cursor and slows the look |
| `gui/Reveal` + `Stage` | the reward show in the Loom, a small 3D room far away from the map |
| `TempleView`, `Veils` | gods on pedestals; a half-transparent wall in front of locked zones and the shop prompts |

## Client and server messages

| Remote | Direction | Use |
|---|---|---|
| `Action` (RemoteFunction) | client to server | every request, answered with `ok, result` |
| `Shot` (RemoteEvent) | client to server | walker id, origin, direction, time |
| `Event` (RemoteEvent) | server to client | named messages |
| `Fx` (UnreliableRemoteEvent) | server to client | other players' tracers |

**Actions:** `hello`, `place`, `placeBest`, `sell`, `expand`, `buySniper`, `equipSniper`, `unlockZone`, `go`, `setting`, `tutorial`. Admin only: `adminSend`, `adminGlory`, `adminUnlock`, `adminLuck`, `adminCatch`.

**Event names:** `state`, `gods`, `walk`, `omen`, `reveal`, `shot`, `feat`, `temple`, `toast`.

Adding a request:

```lua
S.Actions.on("myAction", { "id", "int?" }, function(p, id, count)
	-- p is the player's profile. Look up prices and rules here, never trust the client.
	return true, "Done!"
end, 0.3) -- cooldown in seconds
```

On the client: `local ok, result = State.act("myAction", id, count)`. A refusal with a text is shown to the player automatically.

## From walking god to reward

1. `Hunt.send` draws a god with `GodRegistry.pick(zone, r)` and tells every client its start time, lane and speed. A zone keeps at most `Balance.ZoneWalkers` gods, and the hall at most `Balance.MaxWalkers`. Positions are never sent: `Walk.position` gives the same answer everywhere, so both sides use `workspace:GetServerTimeNow()` and `Walk` stays a pure function.
2. All players see the same gods. Everyone can catch each of them once.
3. The client picks the target, plays effects and sends the shot. `Hunt.shoot` checks reload, origin, direction, time, zone, range and aim **at that time**. A hit is a ray against the body capsule or the head sphere in `Walk.aim`.
4. `Odds.roll` spins the Thread of Fate (a luck multiplier), then size and variant. Luck = rifle x index x 2 for a head shot x thread.
5. The displayed odds are `1 / (spawn chance in this zone x chance of this size and variant at the player's luck)`, over all threads. They are stored with the god.
6. The client plays `Reveal`. A catch still in the hall zooms the camera onto that god, hides the others, and climbs the odds from the god's own chance up to the rolled result. The god grows and its aura strengthens on each step. A result of 1 in 10,000 or rarer adds beams from the sky. If that walker is gone, a card or the Loom is used instead.

## Saved data

| Store | Key | Contents |
|---|---|---|
| `SFG_Passage_v1` | `u_<userId>` | `{ data, lock = { job, t } }` |

- The shape is `TEMPLATE` in `Data.luau`. New fields are filled in for old saves.
- An owned god is `{ g = id, s = size, v = variant, o = odds, t = time }` under a unique id.
- **Session lock:** a server claims a save and renews the claim at each save, so two servers never write the same player.
- Never play on a save that failed to load.
- The island game used `SFG_Players_v1`. The rebuild neither reads nor changes it.
- Change `p.data`, then call `S.Data.touch(p, "key")`. Gods and Glory go through `Data.addGod`, `removeGod`, `addGlory`, `spend`.

## Performance choices

- No streaming: the whole Passage has to be visible from the balcony.
- Gods exist only on the clients. Phones and "Simple graphics" use less detail, and far zones animate every second frame.
- Measured in Studio on Finn's PC on 2026-12-23: 60 FPS (Studio's cap), about 5 ms of work per frame, 970 draw calls.

## Shared memory architecture

Project knowledge lives in Git, not in any agent's private conversation store.

- `AGENTS.md` is the instruction source of truth.
- `CLAUDE.md` imports `AGENTS.md` so Claude Code loads the same rules.
- `docs/` holds durable project facts.
- `docs/handoffs/` stores session context in separate files to reduce merge conflicts.
- Native skills and commands for each agent point at `docs/workflows/` instead of copying a second procedure.

## How to update this file

When structure, dependencies, network messages, saved data or setup steps change, update this file in the same change.
