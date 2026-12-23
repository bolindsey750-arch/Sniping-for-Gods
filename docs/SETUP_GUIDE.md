# Sniping for Gods: Studio and publishing guide

For installing tools and building from source, see [ARCHITECTURE.md](ARCHITECTURE.md).

## 1. Play it (5 minutes)

1. Build the place (`rojo build default.project.json -o build/SnipingForGods.rbxl`) and open it in Roblox Studio.
2. The world looks empty at first. That's normal: the island is built by code when the game starts.
3. Press **Play** (or F5). After a few seconds you'll be on Spawn Beach.
4. Click to shoot. Right-click or press **Q** to scope.
5. Your 🛠️ **Admin** button (right side) starts any event or season. Everyone is an admin inside Studio, never in the live game.

If something looks wrong, open **View > Output**. Red lines say which script and line had the problem. Include them when you report the bug.

To test trading, use the **Test** tab: choose **Server & Clients**, 2 players, then start.

## 2. Put it on Roblox (keep it private at first)

1. **File > Publish to Roblox**, then create a new experience.
2. **Set the server size to 12.** In the Creator Dashboard open your experience, then the place, then its access or server settings. There are 12 bases, and the default server size is larger than that.
3. To test saving in Studio: **File > Experience Settings > Security > Enable Studio Access to API Services**. Until you do, a message says saving is off. The live game saves without this.

## 3. Robux items (optional)

Robux items stay hidden from players until you set them up.

1. In the Creator Dashboard, under **Monetization**, create each pass or developer product from the list in `ReplicatedStorage > Shared > Config > Store`.
2. Copy each item's ID over its `id = 0` in `src/shared/Config/Store.luau`.
3. Rebuild and publish again.

In Studio, items with no ID show a **TEST** button that gives them to you for free.

Luck boosts count as "paid random items" on Roblox. The game already shows exact odds before purchase, updates them while a boost is running, and hides luck boosts from players whose region restricts them. If you add your own random paid item, it needs the same.

## 4. Before you go public

- Fill in the **Content Ratings Questionnaire** honestly. This game has cartoon sniper rifles (nobody is hurt; gods are caught in bubbles), trading, and paid luck boosts.
- New games open to age-checked players 16 and older first.
- To reach players under 16, Roblox asks for age or ID verification, two-factor login, a publishing fee or subscription, and about 100 plays from "highly engaged" players within 60 days. Your progress is under **Publish Settings > Manage Audience**.
- Rules change, so check https://create.roblox.com/docs/en-us/production/publishing/kids-and-select before launch.

## 5. Change things

Everything you'd normally tweak is in `src/shared/Config` (`ReplicatedStorage > Shared > Config` in Studio). Change it in the repository, then rebuild. [CONTENT_GUIDE.md](CONTENT_GUIDE.md) has step-by-step instructions.

| I want to... | Open |
|---|---|
| Add or edit a god | `Gods` (copy a line, change the id and recipe) |
| Change rarity odds or colours | `Rarities` |
| Change snipers and prices | `Snipers` |
| Change upgrades | `Upgrades` |
| Change zone prices | `Zones` |
| Change overall pace, Ascension cost, potions | `Economy` |
| Change quests, daily rewards, achievements | `Quests` |
| Change event or season dates | `Events`, `Seasons` |
| Add admins | `Admins` (paste their UserId) |
| Swap sounds or add music | `Sounds` |

## 6. Where every script lives

The place file already has everything in the right spot.

| In Studio | Folder in this repository | What it does |
|---|---|---|
| ReplicatedStorage > Shared | `src/shared` | Settings, odds and price maths, god and sniper models, movement, networking |
| ServerScriptService > Server > Main | `src/server/Main.server.luau` | Starts the server |
| ServerScriptService > Server > World | `src/server/World` | Builds the terrain, landmarks and bases |
| ServerScriptService > Server > Services | `src/server/Services` | One script per system, listed below |
| StarterPlayer > StarterPlayerScripts > Client | `src/client` | Aiming, drawing gods, effects, sounds, zone moods |
| StarterGui > Interface > UI | `src/gui` | HUD, pop-ups, tutorial, and one script per window in `Panels` |

Server services: `Data` (saving), `Actions` (checks every request), `Sightings` (which gods appear), `Capture` (checks shots, rolls captures), `Base`, `Progress` (upgrades, shop, travel, Ascending), `Quests`, `Rewards`, `Season`, `Events`, `Trade`, `Store` (Robux), `Admin`, `Board` (leaderboards).

## 7. Opening a new build

If Studio already has an older build open, stop the game and close that window with **Don't Save** first. Saving it would write the old version over the new file. Studio also won't reload a file that is already open.
