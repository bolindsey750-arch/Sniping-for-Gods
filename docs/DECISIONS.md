# Decisions

Record accepted technical decisions here. Include the date, the decision, and the reason. If a choice is still open, list it under Open questions.

Add new entries at the top of the matching section. Don't delete old entries: mark them "Replaced by ...".

## Collaboration

### 2026-12-23 — Personal branches and group approval

**Decision:** Each developer works on their own branch: `finn`, `bo` or `ted`. Changes reach `main` only through a pull request that both other developers approve. The steps are under "Branches and approval" in `AGENTS.md`.

**Reason:** Everyone can change the game freely without changing the shared version until the group agrees.

**Cost:** Work waits for two approvals, and each branch must bring in `main` regularly to avoid conflicts.

### 2026-12-23 — Direct collaboration on `main`

**Replaced by:** Personal branches and group approval.

**Decision:** `main` is the primary shared development branch. Authorized developers and their AI coding agents may commit and push directly to `main`. Feature branches and pull requests are optional. Agents must fetch and synchronize with the latest remote branch before starting work and before every push, commit and push meaningful completed changes, preserve other developers' work, and never force-push or overwrite Git history.

**Reason:** Several developers and agents need the latest shared state on GitHub without waiting for a required review path. Optional branches remain available when isolation or review is useful.

### 2026-12-23 — This repository replaces the original standalone project

**Decision:** The game was built in a standalone folder and imported here. GitHub is now the only official copy. The old folder is retired.

**Reason:** Several developers and AI agents need one shared version. Independent copies would drift apart.

### 2026-12-23 — Shared Git memory is the source of truth

**Decision:** Project knowledge lives in Git-tracked Markdown (`AGENTS.md`, `CLAUDE.md`, and `docs/`), not in any one agent's private memory or chat history.

**Reason:** Multiple developers will use Grok Build, Claude Code, Cursor, and Codex. A shared, platform-independent record lets any agent reconstruct current state without access to someone else's conversations.

### 2026-12-23 — AGENTS.md is the universal instruction file

**Decision:** `AGENTS.md` holds collaboration rules for every agent. `CLAUDE.md` imports `AGENTS.md` and adds only Claude Code notes. Cursor, Grok Build, and Codex adapters point back to the same files.

**Reason:** Separate instruction files drift. One universal file plus thin adapters keeps behavior aligned.

### 2026-12-23 — Session handoffs are separate files

**Decision:** Each significant session writes a new file under `docs/handoffs/` using `docs/handoffs/TEMPLATE.md`. Agents do not append every session to one shared log.

**Reason:** Separate files reduce merge conflicts when several developers finish work at the same time.

### 2026-12-23 — Feature branches and pull requests

**Replaced by:** Direct collaboration on `main`.

**Decision:** Work lands on feature branches and merges to `main` through pull requests. Direct commits to `main` are not the normal path.

**Reason:** Review, conflict detection, and parallel work are safer when changes are isolated until they are ready.

### 2026-12-23 — Secrets and private chats stay out of Git

**Decision:** Credentials, API keys, `.env` files, private keys, and private AI conversation histories are never committed.

**Reason:** The repository is the shared team memory. Private or secret material does not belong there.

## The rebuild (2026-12-23)

### 2026-12-23 — Capsule hits, locked-zone walls, fewer walkers
**Decision:** A shot hits a body capsule from the feet to the shoulders, or a smaller head sphere. Each locked zone is closed by a half-transparent wall across the hall. At most 3 gods walk in one zone and 14 in the whole Passage. Mouse sniping hides the cursor and uses a slower look.
**Why:** The old sphere hitboxes sat beside the characters, the veil was too faint to read as a barrier, every zone kept filling the hall, and the mouse look was too quick for sniping.
**Cost:** Far shots need a steadier aim. Spawn caps slow how often a rare god appears.

### 2026-12-23 — Catch show climbs only upward
**Decision:** After a hit, the camera zooms to the caught god and the other gods hide. The shown odds start at that god's chance and only rise until they reach the rolled result. Each step makes the god bigger and its aura stronger. Size and variant do the same. Results of 1 in 10,000 or rarer drop beams from the sky. The mouse cursor stays free except while the shot button is held.
**Why:** Bo asked for a catch that stays on the god, odds that never jump around, and a cursor that is only locked while shooting.
**Cost:** A very rare catch takes longer to show.

### 2026-12-23 — Scoped sniper locks the cursor
**Decision:** The mouse stays free while looking around. Scoping the sniper, or holding the shot button, locks the cursor to the middle and hides it. The catch camera and god growth ease instead of jumping, and each odds step throws a shockwave, burst and, later, a sky pillar.
**Why:** The scoped sniper was not locking the cursor, and the catch motion looked abrupt.
**Cost:** Menus still need the cursor back, so the lock drops while a window or reveal is open.

### 2026-12-23 — An open zone can be shot
**Decision:** Once a zone is bought, its gods can be shot with the rifle in hand. Rifle range no longer blocks an open zone. Each locked zone is closed by a pulsing, half-transparent black wall, and gods behind that wall show no name, rarity or odds.
**Why:** Bo bought the next zone from Fortuna and still saw "out of range". The barrier is the line that says where shooting stops.
**Cost:** A cheap rifle can shoot a far zone as soon as that zone is open. Luck on better rifles still matters.

These replace every entry under "Game decisions", "Gameplay systems" and "Money and policy" below that describes the island, shields, capture chance, sightings, Ascending, trading, seasons, events or Robux items. Those entries stay as history.

### Rebuild around the Passage
**Decision:** gods cross one long hall from portal to portal, and players snipe them from a shared balcony. Requested by Finn.
**Why:** one clear picture on the first screen, one simple action, and a random reward after every hit.

### One hit catches; the roll decides how good it is
Rarity comes from who walks out of the portal. A hit then rolls luck, size and variant. There is no failed capture.
**Why:** missing should be the player's fault, and luck should only ever add something.

### The Thread of Fate
Each catch first spins a luck multiplier (x1 to x30), then size and variant are rolled with that luck. It is our own mythological take on the genre, not a copy of another game's dice or wheel.

### Odds are computed, never written
Shown odds use the same functions as the roll. The tests compare them with real draws.

### Everyone sees the same gods, everyone can catch them
**Why:** friends can point at the same Secret god, and nobody steals from anybody.

### Head shots double luck
This keeps the team's earlier decision that head shots matter. Gods still have no halos.

### Gods are real Roblox characters
Each look in `GodModels` uses an official Roblox catalog outfit plus accessories and gear, loaded at run time. The part-built recipe is the fallback. The Humanoid stays in the model with `EvaluateStateMachine = false`, because removing it breaks skin, faces and clothes.

### New save store
`SFG_Passage_v1`, because old saves have no meaning in the new game. The old store is untouched.

### Left out on purpose
Trading, seasons, admin events, lair bosses, quests, Ascending, base themes and the Robux shop. They can return on top of the new loop. `docs/ARCHIVE.md` says where the old code is.

## Game decisions

### 2026-12-23 — Head shots replace the halo weak spot

**Decision:** Gods no longer show a halo. Double damage comes from hitting the head. Saved halo stats, quest ids and the internal `halo` event name stay the same so existing saves keep working. Player-facing text says head shots.

**Reason:** The gold ring above each god was removed, and the weak spot should sit on the visible head.

Everything from here to "Open questions" dates from the first build on 2026-12-23.

## Foundations

### Rojo project with plain files
**Why:** scripts in a `.rbxl` can't be reviewed or merged. Files in Git can.
**Cost:** Studio edits to scripts are lost unless copied back into `src/`.

### No uploaded assets
Models are built from parts by `GodForge`, `SniperForge` and `Scenery`. Sounds are Roblox's built-in files.
**Why:** the game works the moment the place opens, with no upload, moderation or ownership problems, and 87 unique gods are possible from short recipes.
**Cost:** a blockier look than meshes, more parts (up to 180 on the rarest gods), and very limited sound.

### All numbers live in `src/shared/Config`
**Why:** balance and content can change without touching systems. The interface, the server and the economy simulator read the same values, so displayed odds and prices can't drift from the real ones.

### Services share one table and an `init`, then `start` pattern
**Why:** services refer to each other (`S.Trade`, `S.Data`), and requiring each other directly would create circular requires.
**Cost:** a service must not use `S` before `init` runs.

### Our own simulated Roblox engine for tests
**Why:** Studio can't run automatically here. `tests/mock.luau` runs the real server and client code in Lune, and rejects classes and members that don't exist in Roblox's API list.
**Cost:** it doesn't simulate rendering, physics, sound, real input or real network delay. Bugs in those areas only show up in Studio, and several did.

## Gameplay systems

### God positions are calculated, not sent
`GodPath` turns a seed and the shared clock into a position.
**Why:** no network traffic for movement, and the server can check a shot against where the god really was at that moment.
**Cost:** a god can't react to a player. Movement must stay a pure function of time.

### Personal sightings, with Divine and better shared
**Why:** each player's luck matters without players stealing each other's gods, while the best gods become a server event. Helpers' chances depend on their share of the damage.

### Luck changes which god appears. A separate capture chance decides if you catch it.
**Why:** players can see a rare god before the final roll, which creates the exciting moment. Failures add 12% to the next try on that god and return only 35% of its shield, so bad luck doesn't feel cruel.

### Critical hits always capture personal gods when they break the shield
**Why:** a clear, exciting moment. It doesn't apply to shared gods, where every helper rolls.

### Ascending keeps gods, base and zones
**Why:** collections are the heart of the game. Losing them would feel terrible.

### Seasonal rifles copy your best regular rifle, plus 10% power
**Why:** they stay exciting forever but are never required.

### Event gods count hits, not damage
Applies to the boss and the Secret God Invasion.
**Why:** a new player can help as much as an advanced one.

### Rewards are paid in "minutes of your own income"
**Why:** a quest is worth doing at any stage of the game.

### Missing a day costs one streak step
**Why:** losing a whole streak punishes players and doesn't bring them back.

### Economy rebalanced after simulation
The first numbers let a player finish almost everything in about 90 minutes. Rarity odds, zone, rifle, base and upgrade prices and Ascension costs were raised. The current simulation: second zone at about 5 minutes, first Ascension at about 3 hours, Infinity Sniper still locked after 100 hours of active play.
**Limit:** the simulator plays sensibly but not like a person. Real player data should win over it.

## Safety

### The server decides everything that matters
Clients send intentions only. See "How a shot works" in [ARCHITECTURE.md](ARCHITECTURE.md).

### One `Actions` gateway for requests
**Why:** type checks, cooldowns and error handling can't be forgotten on a new feature.

### Never play on a save that failed to load
**Why:** an empty profile saved over a real one destroys it. A rejoin message is annoying but harmless.

### Trades are written to a ledger before they happen
**Why:** two DataStore saves can't succeed together as one step. The ledger lets either player's next join finish a half-saved trade. See "Trading safety" in [ARCHITECTURE.md](ARCHITECTURE.md).

### Admin powers come from the server, with everyone an admin in Studio
**Why:** testing is easy, and `StudioIsAdmin` has no effect in the live game.

## Money and policy

### Paid luck is treated as a paid random item
Exact live odds are shown, luck products are hidden in restricted regions, and gods caught during paid luck are marked (`p`) so trading rules can be applied.

### Passes give convenience or looks, with small bonuses
VIP is x1.25 Glory. Skins have no stats. Keep it that way.

### Robux items with id 0 are hidden
**Why:** players never see a button that can't work.

## Interface

### Every colour, button and window goes through `Kit`
**Why:** one place to change the look, and consistent large touch targets.

### Windows are built the first time they open
**Why:** faster joining, less memory on phones.

### Button words sit in a child label called `Words`
**Why:** a `UIGradient` on a button also tints that button's own text.

### First person only through the scope
Minimum zoom is 5 and Shift Lock is off.
**Why:** the scope locks the pointer to the centre. In Studio it stayed locked afterwards and no menu could be clicked. `Sniper.luau` also hands the pointer back every frame when not scoped.

### Chat sits bottom left on PC and top left on touch screens
**Why:** at the top it covered the Shop and Gods buttons on PC. On phones the bottom left belongs to the thumbstick.

## Tried and abandoned

| Tried | What went wrong | Now |
|---|---|---|
| Classic Roblox sound files such as `Rubber band sling shot.wav` | Current Studio doesn't ship them, so they failed to load | Six of the 11 files that do ship, at different pitches and volumes, sometimes layered |
| `WoodPlanks` and `Cobblestone` terrain for paths | Turned into a blocky trench where it met sand | Smooth `Ground` with a sandy colour |
| Terrain grass decoration | Looked like thick blue-grey fur in winter, and costs performance | Off |
| `Metal` material for gold | Looked muddy olive | `SmoothPlastic` |
| Large tutorial card in the upper middle | Hid gods and signs | Smaller card in the goal bar's place |
| Brighter lighting and stronger bloom | Washed out sand and snow | Brightness 2.1, bloom 0.3 |
| Full-size rifle | Looked oversized on the character | Scaled to 0.8 |
| Setting the server size in the project file | The property can't be set that way | Set it on the Roblox website (see the setup guide) |
| Keeping sightings after changing zones | Old gods filled the limit, so few new ones appeared | Removed on zone change |

## Known trade-offs

- Seasons and daily resets use UTC, not the player's local time.
- Each server supports 8 temples. Set the server size to 8 on the Roblox website.
- God characters load from the Roblox catalog, so a god can appear in its simple part-built form for a moment.

## Open questions

- One branch or personal branches? Finn's rebuild brief asked for a single `main` with old branches removed. The same evening the group's approval rule was merged. The approval rule stands until the group decides otherwise. All old branches are safely in the history of `finn` (see `docs/ARCHIVE.md`), so they can be deleted if everybody agrees.
- Which of the left-out systems should return first?
- Which Roblox account or group will own the published game? This decides who is an admin.
- Final Robux prices. The numbers in `Config/Store.luau` are suggestions and none are live.
- Where will proper sound effects and music come from?
