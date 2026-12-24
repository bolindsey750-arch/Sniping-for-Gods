# Archive: the island game

Until 2026-12-23 this project was a different game: an island to explore, gods with shields, capture chances, trading and seasons. It was replaced by the Passage. **Nothing was deleted from Git history.** Every version below is reachable from the branch that holds the rebuild.

| What | Commit |
|---|---|
| The approved island game on `main`, with Ted's menus, name plates and head shots | `99131ce` |
| Finn's version: boss lairs, enterable buildings, real god characters | `4dda946` |
| Bo's map upgrade | `84cee55` |
| The first import | `4d25886` |

Look at an old file with `git show 99131ce:src/server/Services/Trade.luau`, or open a whole version with `git worktree add ../old-game 99131ce`.

## Where useful parts are

| Feature | File at `99131ce` |
|---|---|
| Crash-safe trading | `src/server/Services/Trade.luau` |
| Robux items, paid-luck policy checks | `src/server/Services/Store.luau` |
| Seasons and server events | `src/server/Services/Season.luau`, `Events.luau` |
| Quests, streaks, playtime gifts | `src/server/Services/Quests.luau`, `Rewards.luau` |
| Controller menus | `src/gui/Pad.luau` |
| Lair bosses (at `4dda946`) | `git ls-tree -r --name-only 4dda946 src` |

## The gods

All of them were carried over: 111 walk the Passage. The six lair monsters (Kraken, Ammit, Fenrir, Cerberus, Typhon, Bakunawa) are kept as models in `src/shared/GodModels` and listed in `GodRegistry.Retired`, ready to be used again.
