# Campaign balance review

At ed5d215 on Godot 4.7.2, all 50 fixed starting boards have verified wins
using ordinary swaps. Replay with `godot --headless -s tools/simulate.gd`.
This also checks that every playable slot belongs to exactly one gravity
lane with the expected portal crossing.

Run `godot --headless -s tools/simulate.gd -- balance` for ten seeded
random legal move sequences per level. Random wins per 100 attempts were
89, 66, 36, 22 and 27 in worlds 1 through 5. The benchmark checks selected
moves, blocked cells, holes, lock removal, delivery progress and chocolate
limits. These small samples identify playtest priorities. They cannot
predict player completion rates or isolate the effect of individual mechanics.

| Levels | Observations and next playtest |
| --- | --- |
| 19–20 | One win in 20 attempts. Check whether players notice the six-color collection goal and can target the right color. |
| 25, 27, 29, 30, 43, 47 | Chocolate reached the eight-cell cap on every board in at least one run. Test whether players understand how to stop its spread, especially on 27, 43 and 47 with zero random wins. |
| 34, 40 | Both have four locks plus 20 or 36 layers. The recorded paths leave four and two moves respectively. Check whether corner layers on 40 are visible and reachable without boosters. |
| 37, 46 | Delivery won six and three times respectively. On 46 only one run reached the exit before the secondary score goal. Test whether the HUD explains why play continues. |
| 41, 45, 49 | Five colors and portal collection goals gave 24 wins in 30 attempts. Check whether players can follow crossed lanes. Compare with zero wins on 50, which adds corner holes and requires 15 special creations. |

Across all 80 trials with secondary goals, only the single run on 46 waited
for score. Before increasing the score threshold, collect human attempts,
moves remaining, primary-goal scores and explanations of failures. Replay
all changes and retest without ads or boosters.
