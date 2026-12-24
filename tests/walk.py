#!/usr/bin/env python3
"""Checks that a player can really walk through the buildings.
Reads tests/out/world.json (made by world_dump.luau), then floods from each front door over a half-stud grid.
A step up may be at most 2.2 studs, and there must be 5 studs of headroom.   python3 walk.py [place ...]"""
import json, math, sys
from collections import deque
import numpy as np

W = json.load(open('out/world.json')) if not sys.argv[1:2] == ['--help'] else sys.exit(__doc__)
S, UP, DOWN, HEAD = 0.5, 2.2, 14, 5
# place: start (local x, z), then goals { name: (x, y, z) } in the building's own space, y = floor height
GOALS = {
 'tides': [(0, -48), {'arena': (0, 1, 0), 'balcony': (0, 13, 32), 'left stairs': (-31, 13, 6)}],
 'galleon': [(-22, -15), {'hold': (0, 1, -12), 'deck': (0, 12.5, 6), 'cabin': (2, 12.5, 18), 'cabin roof': (2, 22, 20)}],
 'lighthouse': [(0, -18), {'inside': (0, 1, -8.6), 'lamp room': (0, 59, 13)}],
 'pyramid': [(0, -92), {'arena': (0, 1, 0), 'walkway': (0, 15.7, 38), 'left walkway': (-40, 15.7, 20)}],
 'tomb': [(0, -48), {'first room': (0, 1, -14), 'left room': (-15, 1, -2), 'right room': (15, 1, 0), 'treasure': (6, 1, 14)}],
 'castle': [(0, -72), {'yard': (0, 1, -24), 'hall': (0, 1.6, 10), 'balcony': (10, 18.4, 42), 'left balcony': (-34, 18.4, 25), 'wall walk': (51, 25, 30), 'gate walk': (0, 25, -53), 'roof': (10, 42.6, 10), 'behind the hall': (20, 1, 55)}],
 'skull': [(0, -56), {'arena': (0, 1, 0), 'left eye': (-14, 15.4, -34), 'right eye': (14, 15.4, -34)}],
 'judgement': [(0, -26), {'hall': (0, 1, 0), 'roof': (4, 20.4, 8)}],
 'crypt1': [(0, -14), {'inside': (0, 1, -4)}], 'crypt2': [(0, -14), {'inside': (0, 1, -4)}],
 'nyxtower': [(0, -16), {'inside': (0, 1, -8.4), 'top': (0, 51, 13)}],
 'colosseum': [(0, -56), {'arena': (0, 1, 0), 'far gate': (0, 1, 54), 'seats': (31.5, 5, 6), 'upper floor': (44, 17, -8), 'rim': (0, 33.4, 46.6)}],
 'observatory': [(0, -38), {'arena': (0, 1, 0), 'gallery': (6, 14, 29)}],
 'library': [(0, -22), {'inside': (0, 1, -8), 'upper floor': (15, 13, 0), 'other side': (-15, 13, 8)}],
}
parts = [p for p in W['parts'] if p.get('k')]
pos = np.array([p['f'][:3] for p in parts]); rot = np.array([p['f'][3:] for p in parts]).reshape(-1, 3, 3); size = np.array([p['z'] for p in parts]) / 2
shape = np.array([p['s'] for p in parts])
bad = 0
for name in ([a for a in sys.argv[1:] if a != '-v'] or GOALS):
    start, goals = GOALS[name]
    X, Y, Z, turn = W['places'][name]; t = math.radians(turn); c, s = math.cos(t), math.sin(t)
    R = max([abs(start[0]), abs(start[1])] + [max(abs(g[0]), abs(g[2])) for g in goals.values()]) + 14
    n = int(2 * R / S) + 1; g = np.linspace(-R, R, n); gx, gz = np.meshgrid(g, g, indexing='ij')
    wx, wz = X + gx * c + gz * s, Z - gx * s + gz * c
    # ground: the height map (building sites are level; the sky islands are flat discs)
    if Y > 300: ground = np.full((n, n), float(Y) - 1.5)
    else:
        hs = np.array(W['h']).reshape(W['n'], W['n']); fx, fz = (wx + 1000) / 8, (wz + 1000) / 8
        i, j = np.floor(fx).astype(int), np.floor(fz).astype(int); a, b = fx - i, fz - j
        ground = hs[i, j] * (1 - a) * (1 - b) + hs[i + 1, j] * a * (1 - b) + hs[i, j + 1] * (1 - a) * b + hs[i + 1, j + 1] * a * b
    ground += 0.6  # Roblox draws terrain a little above its height map
    spans = [[[] for _ in range(n)] for _ in range(n)]
    near = np.where((np.hypot(pos[:, 0] - X, pos[:, 2] - Z) < R * 1.5 + np.linalg.norm(size, axis=1)))[0]
    for k in near:
        # where does a vertical line through each cell enter and leave this part?
        d = rot[k].T @ np.array([0, 1, 0.0]); ox, oz = wx - pos[k, 0], wz - pos[k, 2]
        o = [rot[k][0, q] * ox + rot[k][2, q] * oz for q in range(3)]
        lo, hi = np.full((n, n), -1e9), np.full((n, n), 1e9); h = size[k]
        def slab(ov, dv, half):
            global lo, hi
            if abs(dv) < 1e-6: hi[np.abs(ov) > half] = -1e9
            else:
                t0, t1 = (-half - ov) / dv, (half - ov) / dv
                lo[:] = np.maximum(lo, np.minimum(t0, t1)); hi[:] = np.minimum(hi, np.maximum(t0, t1))
        if shape[k] == 'Cylinder':
            slab(o[0], d[0], h[0]); A = d[1] ** 2 + d[2] ** 2; B = o[1] * d[1] + o[2] * d[2]; C = o[1] ** 2 + o[2] ** 2 - h[1] ** 2
            if A < 1e-9: hi[C > 0] = -1e9
            else:
                q = B * B - A * C; hi[q < 0] = -1e9; q = np.sqrt(np.maximum(q, 0)); lo[:] = np.maximum(lo, (-B - q) / A); hi[:] = np.minimum(hi, (-B + q) / A)
        else:
            for q in range(3): slab(o[q], d[q], h[q])
            if shape[k] == 'Wedge':  # keep only y/hy <= z/hz
                ov, dv = o[1] / h[1] - o[2] / h[2], d[1] / h[1] - d[2] / h[2]
                if dv > 1e-6: hi[:] = np.minimum(hi, -ov / dv)
                elif dv < -1e-6: lo[:] = np.maximum(lo, -ov / dv)
                else: hi[ov > 0] = -1e9
        for i, j in zip(*np.where(hi - lo > 0.02)): spans[i][j].append((pos[k, 1] + lo[i, j], pos[k, 1] + hi[i, j]))
    def surfaces(i, j):
        sp = sorted(spans[i][j]); out = []
        for top in [ground[i, j]] + [q[1] for q in sp]:
            if top < ground[i, j] - 0.01: continue
            if all(q[1] <= top + 0.05 or q[0] >= top + HEAD for q in sp): out.append(top)
        return sorted(set(round(v, 2) for v in out))
    surf = [[surfaces(i, j) for j in range(n)] for i in range(n)]
    cell = lambda x, z: (int(round((x + R) / S)), int(round((z + R) / S)))
    i, j = cell(*start); seen = {(i, j, surf[i][j][0])} if surf[i][j] else set(); q = deque(seen)
    while q:
        i, j, y = q.popleft()
        for di, dj in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            a, b = i + di, j + dj
            if 0 <= a < n and 0 <= b < n:
                for v in surf[a][b]:
                    if -DOWN <= v - y <= UP and (a, b, v) not in seen: seen.add((a, b, v)); q.append((a, b, v))
    miss = []
    for label, (x, y, z) in goals.items():
        i, j = cell(x, z)
        if not any((a, b, v) in seen for a in range(i - 3, i + 4) for b in range(j - 3, j + 4) if 0 <= a < n and 0 <= b < n for v in surf[a][b] if abs(v - (Y + y)) < 1.8):
            miss.append(f"{label} (floors there: {[float(round(v - Y, 1)) for v in surf[i][j]]})")
    if miss and '-v' in sys.argv:
        tops = sorted(seen, key=lambda t: -t[2])[:4000]
        for low in range(0, 60, 3):
            layer = [(round(a * S - R, 1), round(b * S - R, 1), round(v - Y, 1)) for a, b, v in seen if low <= v - Y < low + 3]
            if layer: print('   height', low, 'reached', len(layer), 'cells, e.g.', layer[0], layer[len(layer) // 2])
    bad += len(miss); print(('ok   ' if not miss else 'FAIL ') + name, '; '.join(miss) if miss else ', '.join(goals))
sys.exit(1 if bad else 0)
