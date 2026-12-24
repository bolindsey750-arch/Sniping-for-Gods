# Progress

Last updated: 2026-12-23

The game was rebuilt around the Passage. The rebuild is on `finn` and waits for Bo's and Ted's approval before it reaches `main`. Bo's branch `bo` now carries that rebuild plus aim, barrier, spawn, cursor and catch-reveal changes. Those changes have passed automated tests and have not been played in Studio yet. Buying a zone from Fortuna now lets that zone be shot. Locked zones are closed by a pulsing black barrier, and gods past it show no stats.

## Done

| System | Automated tests | Seen in Studio (one player, PC) |
|---|---|---|
| Registry with 117 preserved god models | yes | many gods, not all 111 in the new game |
| Walking gods, portals, six zones | yes | yes; the far zones only from a distance |
| Shooting, head shots, scope, wheel zoom | yes (zoom: no) | yes, before the capsule hitboxes and hidden cursor |
| Rolls, true odds, reveal | yes | yes, up to a 1 in 1.66M Secret |
| Inventory, temple, income, travel | yes | yes |
| Rifles, zones, expanding | yes | windows seen; buying with earned Glory only in tests |
| Index, odds, settings, help | yes | Index seen; the other three only in tests |
| Announcements | yes | yes |
| Saving, offline income, save lock | yes | no |
| Hall of Fame (all-time) | partly | needs a published game |
| Phone layout | yes, simulated | no |
| Gamepad | no | no |

## Needs checking in Studio

1. Two players: both see the same gods, both can catch them, temples and announcements appear for both.
2. Phone emulator: buttons, reveal text, windows.
3. Saving with API access turned on.
4. The full path from the first shot to the second zone without admin tools. Is it fun, and does it take the right time?
5. Every zone up close with the best rifle.
6. Sound: volume and variety over ten minutes.
7. Bo's aim fixes: body and head hits, half-transparent walls on locked zones, fewer gods at once, and a slower scoped look.
8. Catch show: smooth camera zoom, other gods hidden, odds climbing only upward, smooth god growth, stronger aura and effects, sky beams on very rare results.
9. Cursor: free while looking around, locked and hidden while the sniper is scoped or a shot is held.

## Known gaps

- Studio's output shows one asset (`2514413595`) that fails to load. No visible effect found yet.
- The old issues #3 to #6 and the shared Google Doc describe the island game.
- No music.

## Next steps

1. Play the `bo` build in Studio: hits, locked-zone walls, god count, sniper look and cursor. Then Bo and Ted review the pull request.
2. The group decides the branch question in `DECISIONS.md` and splits up new work.
3. Tune prices after a real playthrough (`tests/simulate.luau` helps).
4. Pick which systems return: trading, bosses in the Passage, seasons, Robux items.
