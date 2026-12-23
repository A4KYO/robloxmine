"""Sculpture en couches : masses faites par Sculta, mèches/plumes (modèle Sculta) posées en rangs, couleurs peintes en dégradé."""
import json, os, re, struct, subprocess, sys, tempfile
import numpy as np
ICI = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, os.path.dirname(ICI))
SORTIE = os.environ.get('SORTIE', '/tmp/couches'); os.makedirs(SORTIE, exist_ok=True)
sys.dont_write_bytecode = True
from build import read_glb
V = lambda *a: np.array(a, float)
def unit(v): return v / (np.linalg.norm(v, axis=-1, keepdims=True) + 1e-9)
def sculta(src):
    glb = tempfile.mktemp(suffix='.glb')
    r = subprocess.run(['sculta', 'eval', '--strict', '--scene', '--no-fs', '--out', glb, '-'], input=src, capture_output=True, text=True)
    if r.returncode: sys.exit((r.stdout + r.stderr)[-900:])
    out = {}
    for k, (p, n, i) in read_glb(glb).items():
        f = lambda a: np.array([list(v) for v in a], float)[:, [0, 2, 1]] * [1, -1, 1]
        out[k] = (f(p), f(n), np.array(i).reshape(-1, 3))
    os.remove(glb); return out
AIDES = '''
def B(x, y, z, a, b, c, n=24) = sphere(0.5, segs=n) | scale(a, b, c) | move(x, y, z)
def BR(x, y, z, a, b, c, rx, ry, rz, n=24) = sphere(0.5, segs=n) | scale(a, b, c) | rot(rx, ry, rz) | move(x, y, z)
def T(p, r, k, n=16) = sweep(circle2d(r, segs=n), p, scales=k, cap="round")
'''
# mèche : lame à arête centrale, longueur 1 selon Z, face vers -Y ; pointe effilée
_M = sculta('''
def S(w, d) = [(0, -d), (0.5*w, -0.35*d), (w, 0.25*d), (0, 0.45*d), (-w, 0.25*d), (-0.5*w, -0.35*d)]
large = loft([(0, S(0.32,0.4)), (0.36, S(0.5,0.5)), (0.72, S(0.35,0.32)), (1, S(0.012,0.012))]) | smooth(38)
douce = loft([(0, S(0.4,0.42)), (0.2, S(0.49,0.5)), (0.45, S(0.5,0.5)), (0.68, S(0.4,0.42)), (0.86, S(0.22,0.26)), (0.96, S(0.08,0.12)), (1, S(0.015,0.02))]) | smooth(85)
fine = loft([(0, S(0.4,0.5)), (0.3, S(0.5,0.5)), (1, S(0.01,0.01))]) | smooth(38)
''')
_P = dict(_M)
for _k, (_p, _n, _i) in _M.items(): # dessous caché : retiré, sauf la tranche
    _f = unit(np.cross(_p[_i[:, 1]] - _p[_i[:, 0]], _p[_i[:, 2]] - _p[_i[:, 0]])); _M[_k] = (_p, _n, _i[(_f[:, 1] < .25) & (abs(_f[:, 2]) < .95)])
def sm(x, a, b):
    t = np.clip((x - a) / (b - a), 0, 1); return (t * t * (3 - 2 * t))[:, None]
def mix(a, b, t): return np.array(a, float) * (1 - t) + np.array(b, float) * t
def ramp(c, t):
    c = np.array(c, float); t = np.clip(t, 0, 1) * (len(c) - 1); i = np.minimum(t.astype(int), len(c) - 2); f = (t - i)[:, None]
    return c[i] * (1 - f) + c[i + 1] * f
class Modele:
    def __init__(s, src):
        s.core = sculta(AIDES + src); s.parts = []   # (os, pos, nor, idx, col 0-255, lueur)
    def add(s, os, p, n, i, c, glow=0): s.parts.append((os, p, n, i, np.clip(np.broadcast_to(c, p.shape), 0, 255), glow))
    def base(s, name, os, col, axis=2, lo=None, hi=None, glow=0):
        p, n, i = s.core[name]; t = p[:, axis]; lo = t.min() if lo is None else lo; hi = t.max() if hi is None else hi
        c = ramp(col, (t - lo) / (hi - lo)) * (0.86 + 0.14 * np.clip(n[:, 2:3] * .5 + .5, 0, 1) * 1.3)
        s.add(os, p, n, i, c, glow)
    def peint(s, name, os, fn, glow=0):
        p, n, i = s.core[name]; s.add(os, p, n, i, fn(p, n) * (0.9 + 0.13 * n[:, 2:3]), glow)
    def hit(s, name, o, d):
        """premier point touché depuis l'extérieur : rayon o + t d ; renvoie point, normale"""
        p, n, i = s.core[name]; o, d = V(*o), unit(V(*d)); a, b, c = p[i[:, 0]], p[i[:, 1]], p[i[:, 2]]
        e1, e2 = b - a, c - a; h = np.cross(d, e2); det = (e1 * h).sum(1); det[abs(det) < 1e-12] = 1e-12
        q = o - a; u = (q * h).sum(1) / det; w = np.cross(q, e1); v = (w @ d) / det; t = (e2 * w).sum(1) / det
        ok = (u >= -1e-6) & (v >= -1e-6) & (u + v <= 1 + 1e-6) & (t > 0)
        if not ok.any(): return None
        k = np.where(ok)[0][np.argmin(t[ok])]; nn = unit(np.cross(e1[k], e2[k])); nn = nn if nn @ d < 0 else -nn
        return o + d * t[k], nn
    def out(s, name, c, d): # depuis un point intérieur, vers l'extérieur
        d = unit(V(*d)); return s.hit(name, V(*c) + d * 3, -d)
    def meche(s, os, pos, dir, nor, L, W, E, col, plie=0.0, forme='large', cote=0.0, glow=0, dos=False):
        """pos racine, dir direction, nor face visible ; plie > 0 : la pointe s'écarte vers nor ; cote : courbure latérale"""
        p, n, i = (_P if dos else _M)[forme]; z = unit(V(*dir)); y = V(*nor); y = unit(y - z * (y @ z)); x = np.cross(z, y) * -1
        t = p[:, 2]; b = plie * t ** 2; c = cote * t ** 2
        P = np.outer(p[:, 0] * W + c * L, x) + np.outer(-p[:, 1] * E + b * L, y) + np.outer(t * L, z) + V(*pos)
        N = np.outer(n[:, 0] / W, x) + np.outer(-n[:, 1] / E, y) + np.outer(n[:, 2] / L - 2 * plie * t * (-n[:, 1] / E), z)
        i2 = i if np.linalg.det(np.stack([x, y * -1, z])) > 0 else i[:, ::-1]
        cc = ramp(col, t) ; cc = cc * (1 + .16 * np.clip(-p[:, 1:2] / .5, -1, 1)) # arête éclaircie, bord assombri
        if dos: cc = cc * np.where(n[:, 1:2] > .5, .72, 1)
        s.add(os, P, unit(N), i2, cc, glow)
    def rang(s, os, coque, centre, angles, plan, tomb, L, W, E, col, plie=.2, enf=.02, var=.12, **k):
        """rang de mèches autour de `centre` : plan(a) -> direction du rayon ; tomb(a) -> direction de la mèche"""
        for j, a in enumerate(angles):
            h = s.out(coque, centre, plan(a))
            if h is None: continue
            p, n = h; m = 1 + var * np.sin(j * 2.4 + len(s.parts))
            s.meche(os, p - n * enf, tomb(a), n, L * m, W, E, col, plie, **k)
    def tris(s): return sum(len(x[3]) for x in s.parts)
    def json(s, nom):
        G = {}
        for o_, p, n, i, c, g in s.parts: G.setdefault((o_, g), []).append((p, n, i, c))
        out = []
        for (o_, g), L in G.items():
            off = np.cumsum([0] + [len(l[0]) for l in L]); out.append(dict(os=o_, g=g, p=np.round(np.concatenate([l[0] for l in L]), 4).ravel().tolist(),
              n=np.round(np.concatenate([l[1] for l in L]), 3).ravel().tolist(), i=np.concatenate([l[2] + o for l, o in zip(L, off)]).ravel().tolist(), c=np.round(np.concatenate([l[3] for l in L])).astype(int).ravel().tolist()))
        json.dump(out, open(os.path.join(SORTIE, nom), 'w'))
