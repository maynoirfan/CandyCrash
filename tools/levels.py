"""Generate, inspect, edit and validate the campaign. Python 3.9+, no dependencies."""
from pathlib import Path
import argparse
import json

ROOT = Path(__file__).resolve().parents[1] / 'data' / 'levels'
def terrain(n):
    return dict(holes=[0,7,8,15] if n in (38,42,46,50) else [],
                locks=[18,21,42,45] if n in (32,34,36,38,40,44,48) else [],
                chocolate=[27,36] if n in (25,27,29,30,43,47) else [],
                portals=[2,5] if n in (41,45,49,50) else [],
                delivery=19 if n in (37,46) else -1,
                score_goal=2500 if n>=41 and n%4!=3 else 0)


RULES = {'delivery','score', 'special', 'collect', 'clear'}


def layout(index, layers):
    # One quadrant mirrored in two axes, with rotational symmetry.
    shapes = (
        [(3, 3)], [(2, 2), (3, 3)], [(1, 3), (2, 3), (3, 3)],
        [(1, 1), (1, 2), (2, 1)], [(0, 3), (1, 2), (2, 1), (3, 0)],
        [(2, 2), (2, 3), (3, 2), (3, 3)], [(0, 1), (1, 0), (2, 3), (3, 2)],
        [(0, 0), (1, 1), (2, 2), (3, 3)], [(2, i) for i in range(4)] + [(3, 2)],
        [(i, j) for i in range(4) for j in range(4) if (i + j) % 3 == 0]
    )
    cells = [0] * 64
    for k, (x, y) in enumerate(shapes[index]):
        for _ in range(4):
            cells[8*y+x] = layers if k % 2 == 0 else 1
            x, y = 7-y, x
    return cells


def campaign(n):
    world, i = divmod(n-1, 10)
    colors = 5 if n < 18 or n % 4 == 1 or n == 30 else 6
    blocks = layout(i, 1 if world == 2 else 2) if world >= 2 else [0]*64
    for i_hole in terrain(n)["holes"]: blocks[i_hole]=0
    rule = ['score', 'collect', 'clear', 'clear',
            ['collect', 'special', 'score', 'clear'][i % 4]][world]
    if n in (5, 8, 14, 18, 28, 39):
        rule = 'special'
    target = {'score': (2200 + i*900 if not world else 13500 + i*1000), 'collect': (19+i if world == 1 else 35+i),
              'clear': sum(blocks), 'special': (2 + i//2 + world if world < 4 else 11+i//2)}[rule]
    if terrain(n)["delivery"]>=0: rule, target = "delivery", 5
    moves = [12+i, 18+i//2, 18+i, 22+i, 21+i][world]
    base = target if rule == 'score' else 250*moves
    return dict(id=n, world=world+1, colors=colors, moves=moves, seed=27011+n*89,
                objective=rule, target=target, color=n % colors, blocks=blocks,
                star_scores=[base, base*3//2, base*2], **terrain(n))


def validate(n, d):
    def check(ok, key):
        if not ok:
            raise ValueError(f'Level {n}: invalid {key}')
    check(d.keys() == campaign(n).keys(), 'fields')
    for key in ['id', 'world', 'seed', 'colors', 'moves', 'target', 'color']:
        check(type(d[key]) is int, key)
    check(d['id'] == n and d['world'] == (n-1)//10+1, 'id/world')
    check(4 <= d['colors'] <= 6 and 0 <= d['color'] < d['colors'], 'palette')
    check(0 < d['seed'] < 2**31, 'seed')
    check(d['objective'] in RULES, 'objective')
    check(0 < d['moves'] <= 99 and d['target'] > 0, 'moves/target')
    for key in terrain(n):
        check(d[key] == terrain(n)[key], key)
    check((d['objective']=='delivery') == (d['delivery']>=0), 'delivery')
    b = d['blocks']
    check(len(b) == 64 and all(type(x) is int and 0 <= x <= 2 for x in b), 'blocks')
    check(all(b[h]==0 for h in d['holes']), 'layer on hole')
    check(d['objective'] != 'clear' or d['target'] <= sum(b), 'clear target')
    stars = d['star_scores']
    check(len(stars) == 3 and all(type(x) is int for x in stars)
          and 0 < stars[0] < stars[1] < stars[2], 'star_scores')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    group = parser.add_mutually_exclusive_group()
    group.add_argument('--reset-all', action='store_true', help='Replace all custom levels with defaults')
    group.add_argument('--edit', type=int, choices=range(1, 51), metavar='LEVEL')
    parser.add_argument('edits', nargs='*', help='field=JSON, objective=collect, tile:0=2')
    args = parser.parse_args()
    if args.edits and not args.edit:
        parser.error('use --edit LEVEL before edits')
    for n in [args.edit] if args.edit else range(1, 51):
        file = ROOT / f'{n:02d}.json'
        d = campaign(n) if args.reset_all else json.loads(file.read_text())
        for edit in args.edits:
            key, raw = edit.split('=', 1)
            if key.startswith('tile:'):
                idx = int(key[5:])
                if not 0 <= idx < 64:
                    parser.error('tile index must be 0..63')
                d['blocks'][idx] = int(raw)
            else:
                d[key] = raw if key == 'objective' else json.loads(raw)
        validate(n, d)
        if args.reset_all or args.edits:
            file.write_text(json.dumps(d) + '\n')
        if args.edit:
            print({k: v for k, v in d.items() if k != 'blocks'})
            for row in range(0, 64, 8):
                print(' '.join('.12'[v] for v in d['blocks'][row:row+8]))
    print('Validation passed.')


if __name__ == '__main__':
    main()
