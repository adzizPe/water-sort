"""Rebuild the 30 boards with a deterministic seed and shortest-path targets."""
from collections import deque
from pathlib import Path
import re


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
assert len(entries) == 30
lines = ['// Targets checked by tool/levels.py. Each tube is bottom first.',
         'const levels = <({String tubes, int target, int reward})>[']
for i, (tubes, old, reward) in enumerate(entries, 1):
    target = distance(tuple(tubes.split('|')))
    if target is None:
        raise ValueError(f"Level {i} has no solution")
    print(i, old, target)
    lines.append(f"  (tubes: '{tubes}', target: {target}, reward: {reward}),")
Path('lib/levels.dart').write_text('\n'.join(lines + ['];', '']))
