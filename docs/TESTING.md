# Testing

```bash
rokit install        # once
tests/run_all.sh     # everything, stops at the first failure
```

Single suites run **from inside `tests/`**:

| Command | What it does | Result on 2026-12-23 |
|---|---|---|
| `lune run rules.luau` | registry, odds, rolls against odds, aim, progression, layout | 77 passed |
| `lune run server.luau` | real server: spawning, shots, cheating, economy, rewards, saving | 44 passed |
| `lune run client.luau` | real client against the real server: HUD, reveals, every window and button | 19 passed |
| `lune run client.luau touch` | the same on a phone, with Roblox characters unavailable | 19 passed |
| `lune run place_check.luau ../build/SnipingForGods.rbxl` | the built place contains every script | passes |
| `lune run simulate.luau 2` | plays the economy with random seed 2 and prints when each step is reached | no pass or fail |
| `./check.sh` | checks code against Roblox's real API | see below |

`mock.luau` imitates the parts of Roblox the game uses and rejects classes and members that aren't in `api.json`. `harness.luau` starts the real server and gives helpers: `H.join`, `H.act`, `H.shoot`, `H.ok`, `H.errors`. If a test reports an unknown member that does exist in Roblox, add support to `mock.luau`. To refresh the API list, run `tests/check.sh` once, then `python3 tools/build_api_json.py tests/.types/globalTypes.d.luau`.

`check.sh` prints about 20 lines like `Key 'Controllers' not found in external type 'Instance'`. Those are noise, because the checker can't follow lookups by name. Look for anything else.

**The simulated engine does not draw.** Looks, camera, input and sound need Roblox Studio.

## Studio playtest checklist

1. Build, open and press **Play**. Everyone is an admin in Studio (🛠️ Admin).
2. Shoot gods with and without the scope. The cursor stays free until the sniper is scoped or the shot button is held, then it locks and hides. Zoom with the mouse wheel. A catch should ease the camera onto that god, hide the others, and climb the odds only upward while the god grows smoothly and the effects build. Try a head shot, a miss, a god too far away and one behind a locked-zone wall.
3. Watch an ordinary card and a big reveal. Admin > "Click a god: catch it" forces one.
4. Temple: place best, go there, take a god down, expand.
5. Buy a rifle and a zone from Fortuna. The black barrier lifts, and gods in the new zone can be shot. Gods still behind a barrier show no stats. At most a few gods walk in each open zone.
6. Open every window, on PC and in the phone emulator.
7. **Test > Server & Clients** with 2 players: shared gods, temples, announcements.
8. With API access on: leave, rejoin, everything is still there.
9. **Window > Performance Summary > Render** shows the frame rate.
