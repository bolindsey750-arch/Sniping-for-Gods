# Project: Sniping for Gods

## What it is

Sniping for Gods is a Roblox incremental collection game. Players explore an island, use sniper rifles to break the shields of floating mythology gods, capture them in bubbles, and display them in a personal base. Gods in the base earn Glory (the currency) every second. Glory buys better rifles, upgrades, zones and base space, which bring rarer gods.

Nobody gets hurt in the game: gods are "captured", never killed. Keep that tone. It matters for the Roblox content rating.

- **Platform:** Roblox (PC, phone, tablet, console)
- **Audience:** younger Roblox players first, so big icons, few words and short sessions that still feel rewarding
- **Status:** full first version built; automated tests pass; partly playtested in Roblox Studio; not published yet (see [PROGRESS.md](PROGRESS.md))

## Goals

1. Feel like a front-page Roblox simulator: polished, colourful, generous, easy to read.
2. Always give the player a clear next goal, with weeks of progression and no artificial slowness.
3. Make a rare capture a real event for the whole server.
4. Be social: visit bases, inspect collections, trade safely.
5. Be honest: exact odds on screen, no pay-to-win, no misleading prompts.
6. Be original. Lessons from successful collection games are welcome. Copying their assets, names or exact mechanics is not.

## The core loop

1. Spawn beside your base. Gods appear nearby, chosen by the zone and your luck.
2. Shoot to break a god's shield. Hitting the gold **halo** above its head does double damage.
3. When the shield breaks, a capture roll happens. The chance is shown under the god. A failed roll makes the next try easier.
4. The god joins your collection, sometimes with a **Blessing** (Gilded x2, Astral x5, Prismatic x15 income).
5. Place gods on pedestals. They earn Glory every second, and at half rate while you are away.
6. Spend Glory on rifles, upgrades, zones and base levels.
7. **Ascend** (rebirth): restart Glory, upgrades and rifles; keep gods, base and zones; gain Stars for permanent perks.

## Features that exist today

Every item below is implemented. [PROGRESS.md](PROGRESS.md) says how far each has been tested.

### World
Six zones, each with its own look, gods, price and one hidden relic:

| Zone | id | Unlock price | Ascensions needed |
|---|---|---|---|
| Spawn Beach | `beach` | free | 0 |
| Ancient Desert | `desert` | 6K | 0 |
| Frozen Kingdom | `frozen` | 450K | 0 |
| Underworld | `underworld` | 40M | 0 |
| Olympus Mountain | `olympus` | 6B | 1 |
| Celestial Island | `celestial` | 900B | 2 |

Also: a central plaza, 12 player bases along an avenue, shop stands, guide characters, three global leaderboards, lifts to the summit and the sky, and treasures to pick up.

The island is dressed with part-built foliage and named points of interest. Scatter skips paths, water, steep ground, the plaza, the base avenue, and each point of interest. Terrain grass decoration stays off.

| Area | Points of interest |
|---|---|
| Spawn Beach | Tide Pools, Campfire Circle, Shell Garden, plus palms, bushes, dune grass and driftwood |
| Meadow and plaza | Standing Stones, Hunter Shrine, Moss Grotto, plaza lanterns, denser trees, bushes, ferns, mushrooms and flowers |
| Ancient Desert | Caravan Camp, Fallen Colossus, Oasis Well, more cacti, reeds and desert shrubs |
| Frozen Kingdom | Ice Fishing Hut, Frozen Falls, Aurora Shrine on the east ice, more snowy pines and frost bushes |
| Underworld | Bone Garden, Broken Gate, Lost Altar, more dead trees and ash rocks |
| Olympus Mountain | Fallen Titan, Olive Shrine, more olive trees and bushes |
| Celestial Island | Moon Garden on the second sky island |

### Gods
- 87 gods: 74 permanent and 13 seasonal, each with its own code-built 3D model.
- 9 rarities: Common, Uncommon, Rare, Epic, Legendary, Mythical, Divine, Celestial, SECRET.
- Divine and better gods appear to the **whole server**, and everyone who helps gets their own capture roll.
- The Destiny Meter gives one x10-luck sighting after every 60 captures.
- Collection index with luck milestones, and +25% income for completing a zone's set.

### Rifles and upgrades
- 12 regular rifles from Wooden to Infinity, plus 4 seasonal rifles that always match your best regular rifle x1.1 power.
- 9 Glory upgrades: luck, power, capture Glory, shrine income, capture chance, reload speed, critical chance, range, move speed.
- 7 permanent Star perks, 10 charms (equipment), 6 rifle skins (5 plus the original look).

### Base
5, 10, 20, 35 and 50 pedestals across up to three floors; 6 themes; 13 decorations; likes; visiting; inspecting another player's collection.

### Trading and selling
Two-sided trade window, up to 8 gods each, both players must be ready, then a 5 second countdown that any change cancels. Locked gods can't be sold or traded. Placed and locked gods can't be sold.

### Retention
Five-step tutorial, daily and weekly quests, 13 achievement lines, 7-day streak (a missed day costs one step, not everything), playtime gifts, offline income, relics.

### Live events
- **Seasons, by date (UTC):** Winter Dec 1 to Feb 28, Christmas Dec 14 to Jan 4 (on top of Winter), Easter Mar 20 to Apr 28, Summer Jun 1 to Aug 31, Halloween Oct 10 to Nov 3. Each brings gods, tokens, quests, targets, a shop and decorations.
- **Automatic events every 12 minutes:** Lucky Breeze, Glory Rush or God Parade. Weekends have x1.5 luck.
- **Admin events:** Massive God Spawn, 10X Luck, Golden Island, Meteor Shower, Secret God Invasion, Raining Gods, Giant God Boss. The server checks permission and logs every use.

### Robux shop
7 passes and 5 products are coded. **Every Roblox item id is still 0**, so players can't see them. In Studio they appear as free TEST purchases.

## Requirements to protect

These come from the original brief. Treat them as rules.

- The server decides currency, luck, captures and trades. The client only asks and displays.
- No dead buttons and no placeholder features presented as finished.
- Paid luck counts as a paid random item on Roblox: show exact odds before purchase, and hide it where the player's region restricts it.
- Free players must be able to finish everything. Paid skins never give stats.
- Admin commands must be permission-checked on the server and logged.
- Players must never lose a god by accident or through a crash.
- Phones are a first-class target: large buttons, readable text, sensible draw distances.
- Rare gods need spectacular looks and announcements.
- Performance matters more than decoration.

## Expected behaviour worth knowing

- The place looks **empty in Studio's edit view**. The server builds the island when the game starts.
- Players only spawn once the island exists. A loading screen covers the wait.
- A new player's first five gods are fixed (`FIRST` in `Sightings.luau`) so the first minute always goes well. The odds screen says so.
- If a save can't be read, the player is asked to rejoin. They never play on an empty save.
- In Studio without API access, saving is off and the game says so.

## Planned

Nothing is in development right now. Priorities are in [PROGRESS.md](PROGRESS.md).

## Words used in the code

| Word | Meaning |
|---|---|
| Glory | Main currency |
| Stars | Permanent currency from Ascending, quests and achievements |
| Sighting | A god (or event target) currently in the world |
| Shield, `resolve` | A god's health |
| Bind | The capture roll after a shield breaks |
| Blessing | A bonus rolled at capture that multiplies income |
| Ascend | Rebirth (the code says `rebirth`) |
| Attuned | A seasonal rifle that copies your best regular rifle |
| Tokens | Seasonal currency (Snowflakes, Seashells, Candy, Eggs) |
| Destiny | The meter that guarantees a high-luck sighting |

## How to update this file

When goals or requirements change, edit this file in the same change as the work that depends on them. Keep statements factual. If something is proposed but not accepted, put it in `docs/DECISIONS.md` as an open question instead of listing it here as a requirement.
