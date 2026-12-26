"""Rebuild the 200 boards with a deterministic seed and shortest-path targets."""
from collections import deque
from pathlib import Path
import re, random


def distance(board):
    queue = deque([(board, 0)])
    seen = {board}
    while queue:
        state, steps = queue.popleft()
        if all(not x or (len(x) == 3 and len(set(x)) == 1) for x in state):
            return steps
        for i, a in enumerate(state):
            if not a:
                continue
            for j, b in enumerate(state):
                if i == j or len(b) == 3 or (b and b[-1] != a[-1]):
                    continue
                n = min(len(a) - len(a.rstrip(a[-1])), 3 - len(b))
                next_state = list(state)
                next_state[i], next_state[j] = a[:-n], b + a[-n:]
                key = tuple(sorted(next_state))
                if key not in seen:
                    seen.add(key)
                    queue.append((key, steps + 1))


# Keep IDs, rewards and tube order stable: saved moves refer to tube indices.
catalog = Path('lib/levels.dart').read_text()
entries = re.findall(r"tubes: '([0-9|]+)', target: (\d+), reward: (\d+)", catalog)
assert len(entries) >= 30
entries = entries[:30]
rng = random.Random(6104)
seen = {tuple(sorted(t.split('|'))) for t,_,_ in entries}
for level in range(31,201):
    boss = level % 10 == 0
    colors = 7 if boss else min(7, 5+(level-31)//60 + (level%3==0))
    spaces = 1 if level%5==3 else 2
    water = list('0123456'[:colors]*3)
    while True:
        rng.shuffle(water)
        board = [''.join(water[j:j+3]) for j in range(0,len(water),3)]+['']*spaces
        key = tuple(sorted(board))
        if key in seen or any(len(set(t))==1 for t in board):
            continue
        target = distance(key)
        if target and target >= (16 if boss else colors*2):
            seen.add(key)
            reward = 200 if level==200 else 75 if level%50==0 else 40 if boss else 10+level//20
            entries.append(('|'.join(board),target,reward))
            break
lines = ['// Targets checked by tool/levels.py. Each tube is bottom first.',
         'const levels = <({String tubes, int target, int reward})>[']
for i, (tubes, old, reward) in enumerate(entries, 1):
    target = distance(tuple(tubes.split('|')))
    if target is None:
        raise ValueError(f"Level {i} has no solution")
    print(i, old, target)
    lines.append(f"  (tubes: '{tubes}', target: {target}, reward: {reward}),")
Path('lib/levels.dart').write_text('\n'.join(lines + ['];', '']))
