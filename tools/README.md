# Level workshop

Run commands from the root of the checkout with Python 3.9+ and Godot 4.7.2.
No extra packages are needed.

1. Inspect a board with `python3 tools/levels.py --edit 32`. A dot is an
   unprotected candy. Numbers indicate the number of layers to clear.
2. Edit with `python3 tools/levels.py --edit 32 tile:0=1 moves=24`.
   Tile IDs run left to right from 0 to 63, starting at the top left.
   Fields accept JSON values, except objective which takes a bare word.
   Adjust target by hand if the layer count changes. Clear counts layers,
   collect counts the given zero-based color, special counts creations,
   and score counts points. Direct edits to the JSON are supported.
3. Validate the full campaign with `python3 tools/levels.py`.
4. Run `godot --headless --path . --script tools/simulate.gd -- record`.
   This searches the fixed starting seeds for a winning path using legal
   swaps only. A failed search is inconclusive. Investigate before making a
   level easier. The tool replaces wins.json only if all 50 levels pass.
5. Check the recorded paths with `godot --headless --path . --script tools/simulate.gd`
   and commit them with the changes. Each key is a level ID, each pair
   is a swap between tile IDs.
6. For a rough difficulty check append `-- balance` to the replay command.
   Ten random strategies on a fixed seed give a baseline, not a player
   completion forecast. Playtest the levels before shipping.

`--reset-all` in the Python editor regenerates the initial templates,
overwriting all custom edits. Avoid it when editing individual levels.

Terrain is defined by terrain(n) in levels.py. Update that function and the matching JSON together when changing holes, locks, chocolate, portal columns, the initial delivery tile or a secondary score goal. A portal pair crosses lanes between rows 3 and 4 (zero based). Keep delivery levels on straight full-height lanes. The validator rejects ice on missing tiles. Rerun both solver and tests after edits.
