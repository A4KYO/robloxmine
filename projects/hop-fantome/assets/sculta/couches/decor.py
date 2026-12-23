"""Décor en blocs biseautés à tenons, dégradés peints. python3 decor.py [modeles] -> /tmp/couches/<modele>.json
Avec VUE=1 : écrit aussi <modele>_vue.json, ramené à une hauteur de 1, pour vue.cjs.
Repère : 1 unité = 1 stud, Z en haut, façade -Y, origine au sol. Os `body`, sauf les collines : os `sol`,
peint en gris clair et multiplié par la couleur de la zone."""
from forge import *
from math import sin, cos, pi, radians as R, hypot, atan2, sqrt
from itertools import combinations

# ---------------------------------------------------------------- maillages : (p, n, i)
def maille(p, f, angle=50, oriente=True):
    """soude, oriente vers l'extérieur, normales lissées sous `angle` et pondérées par l'aire (biseaux nets)"""
    p = np.asarray(p, float); f = np.asarray(f, int)
    _, k, inv = np.unique(np.round(p, 5), axis=0, return_index=True, return_inverse=True); p = p[k]; f = inv.reshape(-1)[f]
    f = f[(f[:, 0] != f[:, 1]) & (f[:, 1] != f[:, 2]) & (f[:, 0] != f[:, 2])]
    a = np.cross(p[f[:, 1]] - p[f[:, 0]], p[f[:, 2]] - p[f[:, 0]]); g = np.linalg.norm(a, axis=1) > 1e-9; f, a = f[g], a[g]
    if oriente and ((p[f].mean(1) - p.mean(0)) * a).sum() < 0: f, a = f[:, ::-1], -a
    u = unit(a); c = cos(R(angle)); v = [[] for _ in p]
    for j, t in enumerate(f):
        for s in t: v[s].append(j)
    P, N, I, vu = [], [], [], {}
    for j, t in enumerate(f):
        r = []
        for s in t:
            w = v[s]; m = a[w][u[w] @ u[j] > c].sum(0) if angle else a[j]; m = m / (np.linalg.norm(m) + 1e-12)
            q = (s, *np.round(m, 3))
            if q not in vu: vu[q] = len(P); P.append(p[s]); N.append(m)
            r.append(vu[q])
        I.append(r)
    return np.array(P), np.array(N), np.array(I)
def coque(p, angle=50):
    """enveloppe convexe d'une vingtaine de points : plans d'appui, puis chaque face en éventail"""
    p = np.asarray(p, float); t = np.array(list(combinations(range(len(p)), 3))); a = p[t[:, 0]]; n = np.cross(p[t[:, 1]] - a, p[t[:, 2]] - a)
    g = np.linalg.norm(n, axis=1) > 1e-7; n, a = unit(n[g]), a[g]; D = n @ p.T - (n * a).sum(1)[:, None]; e = 1e-5 * np.ptp(p, axis=0).max()
    F, vu = [], set()
    for d, k in list(zip(D, n)):
        s = 1 if (d < e).all() else -1 if (d > -e).all() else 0
        if not s: continue
        q = np.where(abs(d) < e)[0]
        if tuple(q) in vu: continue
        vu.add(tuple(q)); k = k * s; c = p[q].mean(0); u = unit(p[q[0]] - c); w = np.cross(k, u); r = p[q] - c; q = q[np.argsort(np.arctan2(r @ w, r @ u))]; F += [(q[0], q[j], q[j + 1]) for j in range(1, len(q) - 1)]
    return maille(p, F, angle)
def rot(rx=0, ry=0, rz=0):
    a, b, c = R(rx), R(ry), R(rz)
    return np.array([[cos(c), -sin(c), 0], [sin(c), cos(c), 0], [0, 0, 1]]) @ np.array([[cos(b), 0, sin(b)], [0, 1, 0], [-sin(b), 0, cos(b)]]) @ np.array([[1, 0, 0], [0, cos(a), -sin(a)], [0, sin(a), cos(a)]])
def tr(m, t=(0, 0, 0), r=(0, 0, 0), s=1):
    M = rot(*r); return m[0] * s @ M.T + V(*t), m[1] @ M.T, m[2]
def sans(m, *ds):
    """retire les faces cachées tournées vers les directions ds"""
    p, n, i = m; f = unit(np.cross(p[i[:, 1]] - p[i[:, 0]], p[i[:, 2]] - p[i[:, 0]]))
    for d in ds: k = f @ unit(V(*d)) < .97; i, f = i[k], f[k]
    return p, n, i
def bloc(x, y, z, a, b, c, r=.15, h=1, hy=None, rz=0, dx=0, dy=0, sol=False):
    """bloc biseauté, base en z, centré en x, y ; h, hy : échelle du haut ; dx, dy : décalage du haut"""
    r = min(r, a * .45, b * .45, c * .45); A, B, C = a / 2, b / 2, c / 2; q = []
    for s in (-1, 1):
        for t in (-1, 1):
            for u in (-1, 1): q += [(s * (A - r), t * (B - r), u * C), (s * (A - r), t * B, u * (C - r)), (s * A, t * (B - r), u * (C - r))] if r else [(s * A, t * B, u * C)]
    q = np.array(q); k = (q[:, 2] / c + .5)
    q[:, 0] = q[:, 0] * (1 + (h - 1) * k) + dx * k; q[:, 1] = q[:, 1] * (1 + ((h if hy is None else hy) - 1) * k) + dy * k; q[:, 2] += C
    m = coque(q, 60 if r else 20); m = sans(m, (0, 0, -1)) if sol else m
    return tr(m, (x, y, z), (0, 0, rz))
def coussin(x, y, z, a, b, c, r, rz=0, seg=1, rx=0, ry=0):
    """pavé très arrondi, centré"""
    H = V(a, b, c) / 2; r = min(r, H.min() * .98); P, F = [], []
    g = lambda h: np.concatenate([np.linspace(-h, -(h - r), seg + 1), np.linspace(h - r, h, seg + 1)])
    for ax in range(3):
        u, v = (ax + 1) % 3, (ax + 2) % 3
        for s in (-1, 1):
            U, W = g(H[u]), g(H[v]); o = len(P); n = len(U)
            for i in U:
                for j in W:
                    q = np.zeros(3); q[ax] = s * H[ax]; q[u] = i; q[v] = j; d = np.clip(q, -(H - r), H - r); e = q - d; P.append(d + r * e / np.linalg.norm(e))
            for i in range(n - 1):
                for j in range(n - 1):
                    k = o + i * n + j; t = [(k, k + n, k + n + 1), (k, k + n + 1, k + 1)]; F += t if s > 0 else [w[::-1] for w in t]
    return tr(maille(P, F, 80, False), (x, y, z), (rx, ry, rz))
def anneaux(rs, angle=50, boucle=True, bouts=(True, True)):
    """peau entre anneaux de même taille"""
    n = len(rs[0]); P = np.concatenate([np.asarray(r, float) for r in rs]); F = []
    for k in range(len(rs) - 1):
        for j in range(n if boucle else n - 1):
            a, b = k * n + j, k * n + (j + 1) % n; F += [(a, b, b + n), (a, b + n, a + n)]
    P = list(P)
    for e, o in ((bouts[0], 0), (bouts[1], (len(rs) - 1) * n)):
        if e:
            c = len(P); P.append(np.mean(P[o:o + n], 0))
            F += [((o + (j + 1) % n, o + j, c) if o == 0 else (o + j, o + (j + 1) % n, c)) for j in range(n)]
    return maille(P, F, angle)
def tour(prof, seg=16, x=0, y=0, z=0, ph=0, sy=1, angle=50, rz=0, bas=False):
    """révolution ; ph en tours de facette"""
    rs = [[(r * cos(2 * pi * (j + ph) / seg), r * sy * sin(2 * pi * (j + ph) / seg), h) for j in range(seg)] for r, h in prof]
    return tr(anneaux(rs, angle, bouts=(bas, True)), (x, y, z), (0, 0, rz))
def boule(x, y, z, a, b, c, seg=12, n=7, angle=89):
    return tr((lambda m: (m[0] * V(a, b, c) / 2, unit(m[1] / V(a, b, c)), m[2]))(tour([(sin(pi * k / n), -cos(pi * k / n)) for k in range(n + 1)], seg, angle=angle)), (x, y, z))
def tube(pts, rs, seg=8, angle=60, plat=1, bouts=(True, True), ph=0):
    pts = np.array(pts, float); t = unit(np.gradient(pts, axis=0)); u = np.cross(t[0], V(0, 1, 0)); u = unit(u if np.linalg.norm(u) > .1 else V(1, 0, 0)); A = []
    for p, d, r in zip(pts, t, np.broadcast_to(rs, len(pts))):
        u = unit(u - d * (u @ d)); w = np.cross(d, u); A.append([p + r * (cos(2 * pi * (j + ph) / seg) * u + plat * sin(2 * pi * (j + ph) / seg) * w) for j in range(seg)])
    return anneaux(A, angle, bouts=bouts)
def courbe(p, n):
    """Bézier"""
    p = np.array(p, float); T = np.linspace(0, 1, n + 1); out = []
    for t in T:
        q = p
        while len(q) > 1: q = q[:-1] * (1 - t) + q[1:] * t
        out.append(q[0])
    return np.array(out)
def aire(c): c = np.asarray(c, float); d = np.roll(c, -1, 0); return (c[:, 0] * d[:, 1] - d[:, 0] * c[:, 1]).sum() / 2
def rentre(c, r):
    c = np.asarray(c, float); a, b = np.roll(c, 1, 0), np.roll(c, -1, 0); d, e = unit(c - a), unit(b - c)
    n = np.stack([-d[:, 1], d[:, 0]], 1); m = np.stack([-e[:, 1], e[:, 0]], 1); s = n + m; return c + s * (r / np.maximum((s * n).sum(1), .35))[:, None]
def oreilles(c):
    c = np.asarray(c, float); L = list(range(len(c))); F = []
    x = lambda a, b, d: (b[0] - a[0]) * (d[1] - a[1]) - (b[1] - a[1]) * (d[0] - a[0])
    while len(L) > 3:
        for k in range(len(L)):
            i, j, l = L[k - 1], L[k], L[(k + 1) % len(L)]
            if x(c[i], c[j], c[l]) <= 1e-10: continue
            if any(x(c[i], c[j], c[q]) >= 0 and x(c[j], c[l], c[q]) >= 0 and x(c[l], c[i], c[q]) >= 0 for q in L if q not in (i, j, l)): continue
            F.append((i, j, l)); L.pop(k); break
        else: L.pop(0)
    return F + [tuple(L)]
def prisme(c, y0, y1, r=0, dos=False, angle=50):
    """contour (x, z) extrudé de la façade y0 vers y1, arête avant biseautée"""
    c = np.asarray(c, float); c = c if aire(c) > 0 else c[::-1]; n = len(c); q = [(rentre(c, r), y0), (c, y0 + r), (c, y1)] if r else [(c, y0), (c, y1)]
    P = np.concatenate([np.column_stack([a[:, 0], np.full(n, y), a[:, 1]]) for a, y in q]); F = [t for t in oreilles(q[0][0])]
    for k in range(len(q) - 1):
        for j in range(n): a, b = k * n + j, k * n + (j + 1) % n; F += [(a, b + n, b), (a, a + n, b + n)]
    if dos: F += [tuple(np.array(t[::-1]) + (len(q) - 1) * n) for t in oreilles(c)]
    return maille(P, F, angle, False)
def cadre(c, e, y0, y1, r=.0):
    """bande autour du contour ouvert au centre"""
    c = np.asarray(c, float); c = c if aire(c) > 0 else c[::-1]; o = rentre(c, -e); m = lambda a, y: np.column_stack([a[:, 0], np.full(len(a), y), a[:, 1]])
    A = [m(c, y1), m(c, y0), m(o, y0), m(o, y1)]; n = len(c); F = []
    for k in range(3):
        for j in range(n): a, b = k * n + j, k * n + (j + 1) % n; F += [(a, b, b + n), (a, b + n, a + n)]
    return maille(np.concatenate(A), [f[::-1] for f in F], 40, False)
def ogive(x, z, w, h, n=4, k=.62):
    """arc brisé : base en z, largeur w, hauteur h"""
    f = w * k; L = [(x - w / 2, z), (x + w / 2, z)]; q = courbe([(x + w / 2, z + h - f), (x + w / 2, z + h - f * .35), (x, z + h)], n)
    return L + [tuple(a) for a in q] + [(2 * x - a[0], a[1]) for a in q[::-1][1:]]
def lame(pts, ls, ep=.12, haut=(0, 0, 1), creux=.0):
    """feuille épaisse en losange le long de pts, demi-largeurs ls"""
    pts = np.array(pts, float); t = unit(np.gradient(pts, axis=0)); A = []
    for p, d, l in zip(pts, t, ls):
        s = unit(np.cross(d, V(*haut))); n = np.cross(s, d); A.append([p - s * l - n * creux * l, p + n * ep * min(1, l * 4), p + s * l - n * creux * l, p - n * ep * min(1, l * 4)])
    return anneaux(A, 35)
def roche(x, y, z, a, b, c, g=1, n=16, rz=0, pl=.55, sol=True):
    """rocher taillé : enveloppe de points sur un pavé arrondi, base plate"""
    h = np.random.default_rng(g); k = np.arange(n) + .5; f = np.arccos(1 - 2 * k / n); t = pi * (1 + 5 ** .5) * k + g
    d = np.stack([np.cos(t) * np.sin(f), np.sin(t) * np.sin(f), np.cos(f)], 1); d = np.sign(d) * abs(d) ** pl; d *= h.uniform(.88, 1.06, (n, 1))
    d *= V(a, b, c) / 2 / abs(d).max(0); m = coque(d, 0); m = tr(m, (x, y, z + c / 2), (0, 0, rz)); return sans(m, (0, 0, -1)) if sol else m
def plante(m):
    """rabat au sol ce qui passe dessous"""
    p, n, i = m; p = p.copy(); p[:, 2] = np.maximum(p[:, 2], 0); return maille(p, i, 50, False)

# ---------------------------------------------------------------- modèle
class Deco(Modele):
    def __init__(s, src=''):
        s.parts = []; s.core = sculta(AIDES + src) if src else {}; s.os = 'body'
    def pose(s, m, col, glow=0, lo=None, hi=None, os=None):
        p, n, i = m
        if callable(col): c = col(p, n)
        else:
            col = [col] if np.ndim(col) == 1 else col; col = list(col) * (2 if len(col) == 1 else 1); z = p[:, 2]; lo = z.min() if lo is None else lo; hi = z.max() if hi is None else hi
            c = ramp(col, (z - lo) / (hi - lo + 1e-9))
        s.add(os or s.os, p, n, i, c if glow else c * (.92 + .12 * n[:, 2:3]), glow)
    def tenons(s, o, U, W, nu, nv, col, lo=None, hi=None, t=.52, h=.13, rond=False, saut=None, clair=1.13, carre=False):
        """grille de tenons sur le parallélogramme o, o+U, o+W ; normale U x W"""
        o, U, W = V(*o), V(*U), V(*W); u, v = unit(U), unit(W); n = unit(np.cross(U, W)); a, b = np.linalg.norm(U) / nu * t / 2, np.linalg.norm(W) / nv * t / 2
        if carre: a = b = min(a, b)
        f = (lambda p, q: (col(p, q) if callable(col) else ramp(col if np.ndim(col) > 1 else [col, col], (p[:, 2] - lo) / (hi - lo))) * clair)
        for i in range(nu):
            for j in range(nv):
                c = o + U * (i + .5) / nu + W * (j + .5) / nv
                if saut and saut(i, j, c): continue
                s.tenon(c, u, v, a, b, h, f, rond)
    def tenon(s, c, u, v, a, b, h, f, rond=False):
        n = unit(np.cross(u, v)); k = min(a, b) * .45; e = min(h * .7, min(a, b) * .35)
        q = [(-1, -1), (1, -1), (1, 1), (-1, 1)]
        def anneau(a, b, k, z):
            if not rond: return [c + u * x * a + v * y * b + n * z for x, y in q]
            return [c + u * x + v * y + n * z for x, y in [(-a + k, -b), (a - k, -b), (a, -b + k), (a, b - k), (a - k, b), (-a + k, b), (-a, b - k), (-a, -b + k)]]
        r = anneau(a, b, k, -.02) + anneau(a - e, b - e, k * .8, h); m = len(r) // 2
        F = [(m, m + j, m + j + 1) for j in range(1, m - 1)]
        for j in range(m): l = (j + 1) % m; F += [(j, l, l + m), (j, l + m, j + m)]
        s.pose(maille(r, F, 60 if rond else 0, False), f)
    def fini(s, nom):
        p = np.concatenate([x[1] for x in s.parts]); a, b = p.min(0), p.max(0)
        print(f'{nom:16}{s.tris():6} triangles   x {a[0]:7.2f} {b[0]:6.2f}   y {a[1]:7.2f} {b[1]:6.2f}   z {a[2]:6.2f} {b[2]:6.2f}', flush=True); s.json(nom + '.json')
        if os.environ.get('VUE'):
            e = max(b[2], (b[0] - a[0]) * .8, (b[1] - a[1]) * .7); g = s.parts; s.parts = [(o, q / e, *r) for o, q, *r in g]; s.json(nom + '_vue.json'); s.parts = g
K = lambda *c: list(c)
MUR = K((58, 44, 112), (100, 80, 178), (152, 130, 226)); PIERRE = K((82, 78, 122), (142, 138, 188), (204, 200, 236)); ARDOISE = K((34, 24, 84), (62, 46, 140), (104, 84, 200))
OR = K((255, 138, 30), (255, 196, 64), (255, 244, 168)); SOMBRE = K((36, 24, 66), (62, 46, 104)); BOIS = K((84, 44, 34), (142, 82, 48), (186, 118, 70)); LAITON = K((206, 120, 24), (255, 206, 74))
LAVE = K((255, 70, 10), (255, 140, 20), (255, 226, 90)); BASALTE = K((34, 22, 44), (66, 46, 78), (108, 82, 122)); MENTHE = K((40, 214, 190), (120, 255, 220))
VERT = K((36, 128, 44), (74, 190, 56), (158, 238, 88)); NEIGE = K((150, 196, 244), (220, 240, 255), (255, 255, 255)); FER = K((40, 32, 66), (78, 66, 118))

MODELES = {}
def modele(f): MODELES[f.__name__] = f; return f

# citrouille creusée par Sculta : la seule à garder un visage, taillé en biseaux
CITROUILLE = '''
def _pring(r, n) = [(r*(0.88+0.12*sqrt(abs(sin(8*pi*i/n))))*cos(2*pi*i/n+0.196), r*(0.88+0.12*sqrt(abs(sin(8*pi*i/n))))*sin(2*pi*i/n+0.196)) for i in range(n)]
_prof = [(0.45,0),(0.8,0.1),(0.97,0.34),(1,0.64),(0.94,0.94),(0.76,1.19),(0.5,1.31),(0.26,1.35),(0.1,1.36)]
def _pump(r, n) = loft([(h*r, _pring(f*r, n)) for (f,h) in _prof])
def _oeil(s) = extrude2d([(s*0.62,1.06),(s*0.7,0.8),(s*0.42,0.66),(s*0.13,0.72)] if s>0 else [(s*0.13,0.72),(s*0.42,0.66),(s*0.7,0.8),(s*0.62,1.06)], 0, 1.6)
_bouche = extrude2d([(-0.74,0.56),(-0.56,0.5),(-0.46,0.36),(-0.34,0.48),(-0.14,0.44),(0,0.31),(0.14,0.44),(0.34,0.48),(0.46,0.36),(0.56,0.5),(0.74,0.56),(0.6,0.3),(0.4,0.16),(0.3,0.27),(0.18,0.1),(-0.18,0.1),(-0.3,0.27),(-0.4,0.16),(-0.6,0.3)], 0, 1.6)
_nez = extrude2d([(0,0.68),(-0.09,0.54),(0.09,0.54)], 0, 1.6)
_masque = union([_oeil(1), _oeil(-1), _bouche, _nez]) | rot(90,0,0)
peau = _pump(1, %d) | cut(_masque | cut(_pump(1,%d) | move(0,0,-0.65) | scale(0.86,0.86,0.9) | move(0,0,0.65))) | decimate(faces=%d) | smooth(40)
'''
def citrouille_peau(n=48, faces=1500): return sculta(CITROUILLE % (n, n, faces))['peau']
def pose_citrouille(d, m, x, y, z, r):
    """la chair creusée devient lumineuse"""
    p, n, i = m; q = p[i].mean(1); t = 2 * pi * np.arange(400) / 400; prof = np.array([(.45, 0), (.8, .1), (.97, .34), (1, .64), (.94, .94), (.76, 1.19), (.5, 1.31), (.26, 1.35), (.1, 1.36)])
    ray = np.hypot(q[:, 0], q[:, 1]); a = np.arctan2(q[:, 1], q[:, 0]) - .196; plein = np.interp(q[:, 2], prof[:7, 1], prof[:7, 0]) * (.88 + .12 * np.sqrt(abs(np.sin(4 * a))))
    f = np.cross(p[i[:, 1]] - p[i[:, 0]], p[i[:, 2]] - p[i[:, 0]]); f = unit(f); rad = (f[:, :2] * q[:, :2]).sum(1) / (ray + 1e-9)
    zone = (q[:, 1] < -.3) & (q[:, 2] > .08) & (q[:, 2] < 1.1); dedans = zone & ((ray < plein * .945) | (rad < .4)); fond = dedans & (rad > .5); bord = dedans & ~fond
    def peau(p_, n_):
        w = p_ / r - V(x, y, z) / r; a = np.arctan2(w[:, 1], w[:, 0]) - .196; s = np.sqrt(abs(np.sin(4 * a)))[:, None]
        return ramp(K((176, 52, 10), (246, 112, 16), (255, 176, 52)), w[:, 2] / 1.3) * (.72 + .3 * s)
    P = p * r + V(x, y, z)
    for k, c, g in ((~dedans, peau, 0), (bord, K((255, 120, 10), (255, 170, 30)), 1), (fond, K((255, 176, 30), (255, 236, 110), (255, 250, 190)), 1)):
        if k.any(): d.pose((P, n, i[k]), c, g, z, z + r * 1.1) if not callable(c) else d.pose((P, n, i[k]), c)
def queue(d, x, y, z, r):
    d.pose(tube(courbe([(x, y, z), (x, y, z + r * .28), (x + r * .06, y, z + r * .45), (x + r * .32, y - r * .05, z + r * .5)], 4), [r * .2, r * .14, r * .115, r * .11, r * .13], 6, 40), K((60, 96, 34), (130, 160, 60)))

def fenetre(d, x, z, w, h, y, place=None, barres=2, n=4, seuil=True):
    """arc brisé doré, cadre épais, croisillons, rebord ; façade du mur en y"""
    t = place or (lambda m: m); c = ogive(x, z, w, h, n)
    d.pose(t(prisme(c, y - .12, y + .1)), OR, 1, z, z + h); d.pose(t(cadre(c, .42, y - .5, y + .1)), SOMBRE)
    d.pose(t(bloc(x, y - .3, z, .26, .2, h * .97, 0)), SOMBRE)
    for k in range(1, barres + 1): d.pose(t(bloc(x, y - .3, z + h * .68 * k / barres - .13, w, .2, .26, 0)), SOMBRE)
    if seuil: d.pose(t(sans(bloc(x, y - .4, z - .9, w + 1.5, 1.1, .65, .16), (0, 1, 0))), PIERRE)
def fleche(d, x, y, z, r, h, seg=8, rangs=5, sy=1, ph=.5, col=ARDOISE):
    """toit pointu d'ardoise à assises, égout évasé, boule de laiton"""
    P = [(r * .8, z - .5), (r * 1.14, z - .5), (r * 1.2, z - .1), (r * 1.17, z + .35)]; f = lambda t: r * (1.1 * (1 - t) ** 1.18)
    for k in range(rangs):
        a, b = k / rangs, (k + 1) / rangs; P += [(f(a) * .97, z + .4 + h * a), (max(f(b), 0) + r * .085 * (k < rangs - 1), z + .4 + h * b - .12)]
    P[-1] = (.16, z + h); d.pose(tour(P, seg, x, y, 0, ph, sy, 25, bas=True), col, 0, z - .5, z + h)
    d.pose(boule(x, y, z + h + .25, 1.0, 1.0, 1.0, 8, 5), LAITON)
def lanterne(d, x, y, z, s=1):
    d.pose(bloc(x, y, z, 1.0 * s, 1.0 * s, .25 * s, .06 * s), FER); d.pose(bloc(x, y, z + .2 * s, .72 * s, .72 * s, 1.2 * s, .1 * s, 1.15), OR, 1); d.pose(tour([(.2 * s, 0), (.85 * s, 0), (.8 * s, .18 * s), (.3 * s, .55 * s), (.0, .85 * s)], 4, x, y, z + 1.35 * s, .5, angle=30, bas=True), FER)
    for a in (-1, 1):
        for b in (-1, 1): d.pose(bloc(x + a * .4 * s, y + b * .4 * s, z + .2 * s, .13 * s, .13 * s, 1.2 * s, 0), FER)

@modele
def manoir(d):
    zm = (1.5, 23)
    # socle et marches
    d.pose(bloc(0, 1.3, 0, 47, 13, 2.2, .4, sol=True), PIERRE); d.tenons((-23, -5.22, .3), (46, 0, 0), (0, 0, 1.6), 20, 1, PIERRE, 0, 2.2, rond=True, saut=lambda i, j, c: abs(c[0]) < 9)
    d.pose(bloc(0, -6.6, 0, 17.5, 3.8, .7, .2, sol=True), PIERRE); d.pose(bloc(0, -6.0, .6, 14.6, 3.2, .7, .2), PIERRE); d.pose(bloc(0, -5.6, 1.2, 12, 2.4, .7, .2), PIERRE)
    # corps
    d.pose(sans(bloc(0, 1.3, 1.6, 45.8, 11.4, 21, .3, .985), (0, 0, -1)), MUR); y = -4.4
    aire_f = [(x, 4.6, 3.4, 6.0) for x in (-17, -10.4, 10.4, 17)] + [(x, 14.4, 3.0, 5.4) for x in (-17, -10.4, 10.4, 17)]
    def libre(i, j, c): return abs(c[0]) < 7 or any(abs(c[0] - x) < w / 2 + 1.15 and z - 1.6 < c[2] < z + h + 1.0 for x, z, w, h in aire_f) or 11.2 < c[2] < 13.6
    d.tenons((-20, y + .02, 2.4), (40, 0, 0), (0, .02, 18.8), 20, 9, MUR, *zm, rond=True, saut=libre, t=.56, h=.17)
    for x, z, w, h in aire_f: fenetre(d, x, z, w, h, y + .03)
    d.pose(sans(bloc(0, 1.2, 11.7, 46.2, 12.4, 1.1, .3), (0, 0, -1)), PIERRE)
    for x in (-21, -13.7, 13.7, 21): # contreforts
        d.pose(sans(bloc(x, -4.9, 1.8, 1.7, 1.5, 9.9, .25, .92), (0, 0, -1), (0, 1, 0)), PIERRE, lo=0, hi=22); d.pose(sans(bloc(x, -4.6, 12.7, 1.3, 1.0, 8.6, .2), (0, 0, -1), (0, 1, 0)), PIERRE, lo=0, hi=22)
        d.tenons((x - .8, -5.68, 2.6), (1.6, 0, 0), (0, 0, 8.4), 1, 4, PIERRE, 0, 22, rond=True, h=.14, t=.6)
    d.pose(sans(bloc(0, 1.2, 21.2, 46.4, 13.2, 1.0, .3), (0, 0, 1)), PIERRE)
    # grand toit : assises posées en écailles
    d.pose(tr(prisme([(-7.4, 22), (6.8, 22), (0, 30)], -22.6, 22.6, 0, True), (0, .9, 0), (0, 0, 90)), ARDOISE)
    for c in (1, -1):
        a = V(0, 1.2 - c * 7.0, 21.9) if c > 0 else V(0, 7.3, 21.9); f = V(0, 1.2, 30.7); L = np.linalg.norm(f - a); e = unit(f - a); g = np.degrees(atan2(e[2], e[1] * c))
        for k in range(5):
            q = a + e * L * k / 5; m = bloc(0, 0, 0, 46.8, L / 5 + .5, .75, .2, 1, 1); m = (m[0] + V(0, L / 10, 0), m[1], m[2]); m = tr(m, (0, 0, 0), (g - 5, 0, 0)); m = m if c > 0 else tr(m, r=(0, 0, 180)); m = tr(m, q)
            d.pose(m, [tuple(np.array(x) * (1.1 if k % 2 else .94)) for x in ARDOISE], lo=20, hi=32)
            if c > 0:
                w = rot(g - 5, 0, 0); n = w @ V(0, 0, 1); d.tenons(q + n * .75 + w @ V(-23, .35, 0), (46, 0, 0), w @ V(0, L / 5 - .3, 0), 18, 1, [tuple(np.array(x) * (1.1 if k % 2 else .94)) for x in ARDOISE], 20, 32, rond=False, h=.17, t=.6, saut=lambda i, j, c_: abs(c_[0]) < 6.4 or (9.6 < abs(c_[0]) < 16.4 and c_[2] < 28.6))
    d.pose(bloc(0, 1.2, 30.5, 47.4, 1.3, .9, .3), LAITON)
    for x in (-16.8, 16.8): # cheminées
        d.pose(sans(bloc(x, 3.4, 26, 2.8, 2.8, 7.2, .3), (0, 0, -1)), MUR); d.pose(bloc(x, 3.4, 32.9, 3.6, 3.6, 1.0, .25), PIERRE); d.tenons((x - 1.4, 2.0, 28.6), (2.8, 0, 0), (0, 0, 4), 2, 3, MUR, 24, 34, rond=True)
    # lucarnes
    for x in (-13, 13):
        d.pose(sans(bloc(x, -2.6, 21.8, 5.2, 5.6, 4.6, .25), (0, 0, -1)), MUR, lo=14, hi=28); fenetre(d, x, 22.8, 2.3, 3.6, -5.42, barres=1, seuil=False)
        d.pose(prisme([(x - 3.5, 26.0), (x + 3.5, 26.0), (x + 3.2, 26.8), (x, 31.0), (x - 3.2, 26.8)], -6.1, 1.0, .25), ARDOISE, lo=24, hi=31); d.pose(prisme([(x - 1.9, 26.9), (x + 1.9, 26.9), (x, 29.4)], -6.3, -6.0, .1), MUR, lo=22, hi=29)
    # tour centrale
    d.pose(sans(bloc(0, -1.4, 1.6, 12.6, 9, 28, .35, .97), (0, 0, -1)), MUR); yc = -5.85
    for z in (15.2, 22.6): d.pose(sans(bloc(0, -1.4, z, 13.4, 9.7, 1.0, .28), (0, 0, -1)), PIERRE)
    for s in (-1, 1):
        d.pose(sans(bloc(s * 5.75, -5.6, 1.8, 1.9, 1.7, 27.4, .28, .95), (0, 0, -1), (0, 1, 0)), PIERRE, lo=0, hi=31); d.tenons((s * 5.7 - .9, -6.44, 16.6), (1.8, 0, 0), (0, .05, 12), 1, 6, PIERRE, 0, 31, rond=True, h=.14, t=.6)
    fenetre(d, -1.75, 17.4, 2.5, 5.2, yc + .1, seuil=False); fenetre(d, 1.75, 17.4, 2.5, 5.2, yc + .1, seuil=False); d.pose(sans(bloc(0, -6.2, 16.4, 8.6, 1.3, .8, .2), (0, 1, 0)), PIERRE)
    c = [(2.1 * cos(2 * pi * k / 20), 26.35 + 2.1 * sin(2 * pi * k / 20)) for k in range(20)] # rosace
    d.pose(prisme(c, yc - .12, yc + .4), OR, 1); d.pose(cadre(c, .6, yc - .6, yc + .4), LAITON)
    for k in range(4): d.pose(tr(bloc(0, 0, -2.15, .24, .24, 4.3, 0), (0, yc - .25, 26.35), (0, 45 * k, 0)), SOMBRE)
    d.pose(tr(prisme([(.85 * cos(2 * pi * k / 8), .85 * sin(2 * pi * k / 8)) for k in range(8)], -.45, .1, .12), (0, yc, 26.35)), LAITON)
    d.pose(bloc(0, -1.4, 29.3, 13.8, 10.2, 1.0, .3), PIERRE)
    fleche(d, 0, -1.4, 30.7, 7.3, 9.1, 4, 5, .74)
    for s in (-1, 1): # clochetons d'angle
        X, Y = s * 6.7, -6.2; d.pose(tour([(.5, 25.2), (1.25, 26.8), (1.25, 30.6)], 8, X, Y, 0, .5, angle=30), PIERRE, lo=10, hi=31); d.pose(tour([(1.0, 30.4), (1.62, 30.4), (1.66, 30.7), (1.2, 31.6), (1.28, 31.7), (.62, 33.2), (.66, 33.3), (.1, 35.2)], 8, X, Y, 0, .5, angle=25, bas=True), ARDOISE, lo=29, hi=38); d.pose(boule(X, Y, 35.35, .6, .6, .6, 6, 4), LAITON)
    # tours latérales
    for s in (-1, 1):
        X, Y, r = s * 28, -1.6, 5.35
        d.pose(tour([(6.2, 0), (6.2, 1.9), (5.8, 2.4)], 8, X, Y, 0, .5, angle=30), PIERRE); d.pose(tour([(r, 2), (r * .94, 27.6)], 8, X, Y, 0, .5, angle=30), MUR, lo=1, hi=28)
        for z in (12.6, 26.2): d.pose(tour([(r * .9, z), (r * 1.07, z), (r * 1.1, z + .3), (r * 1.1, z + 1), (r * .9, z + 1.3)], 8, X, Y, 0, .5, angle=30, bas=True), PIERRE)
        for k in range(8): # arêtes, tenons, fenêtres
            a = pi / 8 + k * pi / 4; d.pose(tube([(X + r * cos(a), Y + r * sin(a), 2.2), (X + r * .945 * cos(a), Y + r * .945 * sin(a), 27)], [.5, .46], 6, 60, bouts=(False, False)), PIERRE, lo=0, hi=28)
        for g in (0, -45, 45):
            t = lambda m, g=g: tr(m, (X, Y, 0), (0, 0, g)); f = r * cos(pi / 8)
            if g == 0:
                fenetre(d, 0, 5.0, 2.3, 5.6, -f * .985, t); fenetre(d, 0, 16.6, 2.3, 6.2, -f * .96, t); W = [(2.6, 1), (24.0, 1)]
            else:
                fenetre(d, 0, 17.2, 1.7, 5.0, -f * .96, t); W = [(3, 5), (14.2, 1), (24.0, 1)]
            for z, n in W:
                o = rot(0, 0, g) @ V(-1.75, -f * (1 - .06 * (z - 2) / 25.6), 0) + V(X, Y, z); e = rot(0, 0, g) @ V(0, f * .06 * 1.85 * n / 25.6, 0); d.tenons(o, rot(0, 0, g) @ V(3.5, 0, 0), e + V(0, 0, 1.85 * n), 2, n, MUR, 1, 28, rond=True, h=.16, t=.56)
        fleche(d, X, Y, 28.2, 5.3, 10.2, 8, 5)
    # porte, arche de pierre
    d.pose(prisme(ogive(0, 1.8, 7.4, 10.4, 6), -6.15, -5.4, .1), K((74, 20, 58), (138, 40, 92), (188, 66, 112))); c = ogive(0, 1.8, 7.4, 10.4, 6); d.pose(cadre(c, 1.1, -7.0, -5.4), PIERRE)
    for x in (-1.85, 0, 1.85): d.pose(bloc(x, -6.18, 1.9, .16, .16, 9.2 if x == 0 else 8.2, 0), K((50, 12, 44)))
    for z in (4.0, 8.4): d.pose(bloc(0, -6.25, z, 7.2, .25, .6, .08), LAITON)
    for s in (-1, 1): d.pose(boule(s * .75, -6.45, 6.2, .7, .5, .7, 8, 5), LAITON); lanterne(d, s * 6.0, -7.1, 7.2, 1.25); d.pose(bloc(s * 6.0, -6.7, 6.9, .4, 1.2, .35, .08), FER)
    # auvent rayé à festons
    n = 9; w = 18.0 / n
    for k in range(n):
        x = -9 + w * (k + .5); C = K((104, 40, 196), (150, 78, 244)) if k % 2 == 0 else K((214, 204, 246), (255, 252, 255)); q = V(0, -8.05, 13.0); f = V(0, -5.3, 15.9); L = f - q; g = np.degrees(atan2(L[2], L[1])); T = np.linalg.norm(L)
        m = bloc(0, T / 2, 0, w, T, .55, .1); m = tr(m, q + V(x, 0, 0), (g, 0, 0)); d.pose(m, C); M = rot(g, 0, 0); d.tenons(q + V(x - w / 2, 0, 0) + M @ V(0, .1, .55), (w, 0, 0), M @ V(0, T - .2, 0), 1, 2, C, 13, 16.4, rond=True, h=.13, t=.55)
        d.pose(prisme([(x + w / 2, 13.5), (x - w / 2, 13.5), (x - w / 2, 12.5)] + [(x - w / 2 * cos(pi * j / 6), 12.5 - .85 * sin(pi * j / 6)) for j in range(1, 6)] + [(x + w / 2, 12.5)], -8.45, -8.0, .08, True), C, lo=10.5, hi=13.5)
    for s in (-1, 1): d.pose(bloc(s * 8.4, -7.5, .3, 1.0, 1.0, 12.8, .18), BOIS); d.pose(bloc(s * 8.4, -7.5, 0, 1.7, 1.7, 1.2, .22, sol=True), PIERRE); d.tenons((s * 8.4 - .5, -8.0, 1.6), (1, 0, 0), (0, 0, 10), 1, 5, BOIS, 0, 13, rond=True, h=.1, t=.6)

@modele
def autel(d):
    d.pose(tour([(8, 0), (8, .12), (7.8, .26), (0, .26)], 32), PIERRE, lo=-.3, hi=.5)
    for k in range(10):
        c = [(4.95, -1.42), (7.72, -2.2), (7.9, 0), (7.72, 2.2), (4.95, 1.42)]; m = prisme([(a, b) for a, b in c], -.46, 0, .12); m = tr(m, r=(-90, 0, 0)); m = tr(m, r=(0, 0, 36 * k))
        d.pose(m, lambda p, n: mix((112, 104, 168), (206, 200, 240), sm(np.hypot(p[:, 0], p[:, 1]), 5, 7.9)))
        M = rot(0, 0, 36 * k); d.tenons(M @ V(5.6, -1.45, .46), M @ V(1.75, 0, 0), M @ V(0, 2.9, 0), 1, 2, lambda p, n: mix((128, 120, 186), (206, 200, 240), sm(np.hypot(p[:, 0], p[:, 1]), 5, 7.9)), h=.09, rond=True, t=.6)
    d.pose(tour([(4.95, .2), (4.95, .34), (0, .34)], 32), lambda p, n: mix((46, 30, 104), (92, 66, 176), sm(np.hypot(p[:, 0], p[:, 1]), 5, 0)))
    def cercle(r, e, z): return anneaux([[(q * cos(2 * pi * j / 32), q * sin(2 * pi * j / 32), h) for j in range(32)] for q, h in ((r - e, z - .1), (r - e, z), (r + e, z), (r + e, z - .1))], 40, bouts=(False, False))
    for r, e in ((4.55, .16), (3.35, .1)): d.pose(cercle(r, e, .43), K((110, 255, 220)), 1)
    plat = lambda c, z: tr(prisme(c, -z, -.3, 0), r=(-90, 0, 0))
    e = [((2.9 if k % 2 == 0 else 1.25) * V(cos(pi * k / 4 + pi / 8 * 0), sin(pi * k / 4))) for k in range(8)]; d.pose(plat(e, .42), K((86, 240, 214)), 1); d.pose(plat([.5 * q for q in e], .47), K((236, 255, 250)), 1)
    for k in range(8): d.pose(tr(plat([(3.95 + a * .22, b * .42) for a, b in ((-1, 0), (0, -1), (1, 0), (0, 1))], .42), r=(0, 0, 45 * k + 22.5)), K((170, 255, 236)), 1)

@modele
def arche(d):
    B2 = K((66, 36, 96), (112, 68, 158), (156, 106, 206))
    d.pose(bloc(0, 0, 20, 57, 1.9, 6, .22), B2)
    for z in (19.75, 25.55): d.pose(bloc(0, 0, z, 58, 2.5, .75, .2), LAITON)
    for y, u in ((-.95, 1), (.95, -1)):
        for s in (-1, 1): d.tenons((s * 25.4 - u * 2.7, y, 20.8), (u * 5.4, 0, 0), (0, 0, 4.5), 3, 2, B2, 20, 26, rond=False, h=.13)
    d.tenons((-27, -1.2, 26.3), (54, 0, 0), (0, 2.4, 0), 14, 1, LAITON, 25.5, 26.4, h=.14, carre=True, saut=lambda i, j, c: abs(c[0]) < 3.6)
    m = citrouille_peau(32, 480)
    for s in (-1, 1):
        x = s * 30; d.pose(bloc(x, 0, 0, 3.7, 3.7, 1.5, .3, sol=True), PIERRE); d.pose(bloc(x, 0, 1.4, 3.2, 3.2, 1.0, .25), PIERRE); d.pose(bloc(x, 0, 2.2, 2.5, 2.5, 24.6, .3), B2)
        for y, u in ((-1.25, 1), (1.25, -1)): d.tenons((x - u * 1.1, y, 3.4), (u * 2.2, 0, 0), (0, 0, 15.6), 1, 7, B2, 2, 27, rond=False, h=.15, t=.58)
        for z in (2.3, 18.9): d.pose(bloc(x, 0, z, 2.95, 2.95, .8, .2), LAITON)
        d.pose(bloc(x, 0, 26.5, 3.6, 3.6, 1.0, .25), PIERRE); pose_citrouille(d, m, x, 0, 27.4, 1.85); queue(d, x, 0, 29.75, 1.85)
    # écusson : croissant de lune
    d.pose(bloc(0, 0, 26.2, 6.4, 2.0, .9, .2), PIERRE); c = [(2.3 * cos(t), 2.3 * sin(t)) for t in np.linspace(R(-150), R(120), 15)]; c += [(-.65 + 1.75 * cos(t), .4 + 1.75 * sin(t)) for t in np.linspace(R(108), R(-138), 13)]
    d.pose(tr(prisme(c, -.45, .45, .12, True), (-.2, 0, 29.2)), K((255, 176, 40), (255, 240, 150)), 1)
    # guirlande de losanges sous la poutre
    P = [(x, 0, 19.6 - 1.5 * abs(sin(pi * (x + 28.5) / 19))) for x in np.linspace(-28.5, 28.5, 25)]; d.pose(tube(P, .1, 3, 60), FER)
    C = [(255, 74, 84), (255, 196, 40), (70, 214, 96), (64, 150, 255), (190, 90, 255)]
    for k in range(1, 24):
        if k % 8 == 0: continue
        c = C[k % 5]; x, _, z = P[k]; d.pose(tour([(.0, -1.35), (.52, -.6), (0, 0)], 4, x, 0, z, angle=0), K(np.array(c) * .8, np.array(c) * .5 + 127), 1)

@modele
def lampadaire(d):
    d.pose(bloc(0, 0, 0, 2.8, 2.8, .8, .2, sol=True), PIERRE); d.pose(bloc(0, 0, .75, 2.0, 2.0, .8, .2, .8), PIERRE)
    for g in range(4): M = rot(0, 0, 90 * g); d.tenons(M @ V(-1.2, -1.4, .12), M @ V(2.4, 0, 0), (0, 0, .56), 2, 1, PIERRE, 0, .8, rond=True, h=.09)
    d.pose(bloc(0, 0, 1.4, .95, .95, 6.0, .22, .82), FER)
    for g in range(4): M = rot(0, 0, 90 * g); d.tenons(M @ V(-.4, -.47, 1.9), M @ V(.8, 0, 0), M @ V(0, .06, 5), 1, 4, FER, 1, 8, rond=True, h=.07, t=.6)
    d.pose(bloc(0, 0, 4.3, 1.3, 1.3, .5, .16), LAITON); d.pose(bloc(0, 0, 7.2, 1.35, 1.35, .45, .15), LAITON); d.pose(bloc(0, 0, 7.55, 1.5, 1.5, .5, .15, 1.45), FER)
    d.pose(bloc(0, 0, 8.0, 1.6, 1.6, 1.95, .15, 1.22), OR, 1)
    for a in (-1, 1):
        for b in (-1, 1): d.pose(tube([(a * .82, b * .82, 7.95), (a * .98, b * .98, 10.0)], .15, 4, 20, ph=.5), FER)
    d.pose(tour([(1.0, 9.85), (2.35, 9.85), (2.4, 10.02), (2.2, 10.25), (1.45, 10.62), (1.5, 10.7), (.75, 11.2), (.7, 11.25), (.2, 11.6)], 4, ph=.5, angle=25, bas=True), ARDOISE); d.pose(boule(0, 0, 11.66, .55, .55, .55, 8, 5), LAITON)

@modele
def cloture(d):
    for s in (-1, 1):
        x = s * 7.72; d.pose(bloc(x, 0, 0, 1.56, 1.56, .8, .2, sol=True), PIERRE); d.pose(bloc(x, 0, .7, 1.2, 1.2, 3.9, .18), PIERRE); d.pose(bloc(x, 0, 4.5, 1.56, 1.56, .55, .16), PIERRE)
        for g in (0, 180): M = rot(0, 0, g); d.tenons(M @ V(-.5, -.6, 0) + V(x, 0, .95), M @ V(1, 0, 0), (0, 0, 3.4), 1, 3, PIERRE, 0, 4.6, rond=True, h=.09, t=.62)
        d.pose(bloc(x, 0, 5.0, .75, .75, .9, .1, 1.12), OR, 1); d.pose(tour([(.3, 5.85), (.78, 5.85), (.74, 6.0), (0, 6.43)], 4, x, 0, 0, .5, angle=25, bas=True), FER)
    for z in (1.1, 3.5): d.pose(bloc(0, 0, z, 14.4, .42, .42, .1), FER)
    for i in range(7):
        x = -6 + 2 * i; h = 4.5 if i % 2 else 4.05; d.pose(sans(bloc(x, 0, .3, .46, .46, h - .3, .1), (0, 0, 1)), FER); d.pose(bloc(x, 0, h - .12, .66, .66, .24, .06), LAITON); d.pose(tour([(.2, 0), (.42, .3), (.0, .8)], 4, x, 0, h + .1, 0, angle=0), K((120, 100, 190), (190, 170, 250)))

@modele
def tombe(d):
    d.pose(bloc(0, .05, 0, 5.0, 1.36, .75, .2, sol=True), PIERRE); d.tenons((-2.3, -.63, .1), (4.6, 0, 0), (0, 0, .55), 4, 1, PIERRE, 0, .8, rond=True, h=.08)
    P2 = K((92, 90, 134), (150, 148, 196), (214, 212, 244)); arc = lambda w, h, z, n: [(-w / 2, z), (w / 2, z)] + [(w / 2 * cos(pi * i / n), z + h - w / 2 + w / 2 * sin(pi * i / n)) for i in range(n + 1)]
    d.pose(prisme(arc(4.1, 4.8, .7, 10), -.48, .6, .2, True), P2); c = arc(2.9, 3.6, 1.3, 10); d.pose(cadre(c, .26, -.62, -.4), P2, lo=.6, hi=5); d.pose(prisme(c, -.5, -.4), K((66, 60, 112), (104, 98, 156)))
    # croissant gravé, lumineux, et deux lignes d'écriture
    c = [(.78 * cos(t), .78 * sin(t)) for t in np.linspace(R(-150), R(120), 10)] + [(-.22 + .6 * cos(t), .14 + .6 * sin(t)) for t in np.linspace(R(108), R(-138), 9)]
    d.pose(tr(prisme(c, -.6, -.45, 0), (-.05, 0, 3.75)), MENTHE, 1)
    for z, w in ((2.35, 1.9), (1.8, 1.3)): d.pose(bloc(0, -.55, z, w, .16, .24, .05), P2, lo=.5, hi=3)
    # tertre
    T = K((74, 44, 48), (128, 80, 66)); d.pose(bloc(0, -1.75, 0, 3.7, 2.3, .55, .22, .94, sol=True), T); d.tenons((-1.6, -2.75, .55), (3.2, 0, 0), (0, 2.0, 0), 3, 2, T, 0, .55, rond=True, h=.09)
    for x, y, a in ((-2.15, -1.0, 20), (2.2, -.9, -30), (2.05, -2.5, 60)):
        for k in (-1, 0, 1): e = rot(0, 0, a) @ V(k * .2, 0, 0); d.pose(lame([V(x, y, 0) + e, V(x, y, .45) + e * 1.5, V(x, y, .95 - .22 * abs(k)) + e * 2.6], [.13, .12, .01], .06, (0, 1, 0)), VERT)

@modele
def citrouille(d):
    pose_citrouille(d, citrouille_peau(64), 0, 0, 0, 2.62); queue(d, 0, 0, 3.35, 2.4)
    for a, l in ((200, 3.2), (-20, 3.0)):
        q = rot(0, 0, a); d.pose(lame([q @ V(1.9, 0, .5), q @ V(2.4, .1, .42), q @ V(l - .3, .15, .2), q @ V(l, .2, .06)], [.15, .62, .5, .03], .12, creux=.15), VERT)

def touffes(d, L, col, r=.9, cote=True, haut=True):
    """feuillage en gros pavés arrondis à tenons ; L = (x, y, z centre, a, b, c, rz)"""
    lo = min(q[2] - q[5] / 2 for q in L); hi = max(q[2] + q[5] / 2 for q in L)
    for x, y, z, a, b, c, g, (tx, tz) in L:
        k = min(r, min(a, b, c) * .36); d.pose(coussin(x, y, z, a, b, c, k, g), col, lo=lo, hi=hi); O = V(x, y, z)
        for e in range(4 if cote else 0):
            w, p = (a, b) if e % 2 == 0 else (b, a); M = rot(0, 0, g + 90 * e); d.tenons(O + M @ V(-w / 2 + k * .8, -p / 2 + .01, -c / 2 + k * .8), M @ V(w - 1.6 * k, 0, 0), (0, 0, c - 1.6 * k), tx, tz, col, lo, hi, h=.13, t=.56)
        if haut: M = rot(0, 0, g); d.tenons(O + M @ V(-a / 2 + k * .8, -b / 2 + k * .8, c / 2 - .01), M @ V(a - 1.6 * k, 0, 0), M @ V(0, b - 1.6 * k, 0), 2, 2, col, lo, hi, h=.13, t=.56)
def tronc(d, pts, rs, racines, col=BOIS, seg=8, lr=1.7):
    d.pose(tube(pts, rs, seg, 35, bouts=(False, False)), col, lo=-1, hi=pts[-1][2])
    for a in racines: M = rot(0, 0, a); d.pose(plante(tube([M @ V(.3, 0, 1.2), M @ V(rs[0] * .95, 0, .55), M @ V(lr, 0, .02)], [rs[0] * .55, rs[0] * .5, .26], 5, 40, bouts=(False, True))), col, lo=-1, hi=6)

@modele
def arbre_prairie(d):
    tronc(d, [(0, 0, 0), (.05, 0, 1.4), (.12, 0, 3.6), (0, 0, 6.4)], [1.2, .95, .85, .95], (20, 145, 265)); d.tenons((-.32, -.86, 1.6), (.85, 0, 0), (0, 0, 3.4), 1, 3, BOIS, -1, 6.4, h=.1, t=.6)
    touffes(d, [(0, 0, 7.2, 6.4, 5.8, 3.3, 0, (3, 1)), (.25, 0, 9.5, 4.7, 4.4, 2.8, 12, (2, 1)), (0, .1, 11.1, 2.8, 2.7, 1.7, -8, (1, 1))], VERT, 1.0)
    for x, y, z in ((-1.9, -2.95, 6.7), (1.6, -2.95, 7.6), (3.2, -.8, 6.9), (-.5, -2.25, 9.3), (-3.2, .8, 7.6), (1.0, 2.95, 7.0)): d.pose(boule(x, y, z, .85, .85, .85, 7, 5), K((176, 14, 40), (255, 66, 66), (255, 140, 110)))
@modele
def arbre_foret(d):
    S = K((14, 74, 72), (24, 128, 92), (92, 206, 128)); tronc(d, [(0, 0, 0), (0, 0, 1.5), (0, 0, 4.2)], [1.05, .8, .8], (15, 135, 255), K((60, 34, 40), (110, 66, 54), (150, 96, 70)))
    for k, (z, r, h, t) in enumerate(((3.3, 3.75, 4.2, .5), (6.3, 3.1, 3.9, .48), (9.2, 2.4, 3.4, .45), (11.8, 1.65, 3.5, .06))):
        g = 22.5 * (k % 2); C = lambda p, n, z=z, h=h, k=k: ramp(S, .12 * k + .62 * (p[:, 2] - z) / h)
        d.pose(tour([(r * .55, z + .25), (r * .92, z), (r, z + .35), (r * .97, z + .8), (r * t, z + h)], 8, ph=.5, rz=g, angle=30, bas=True), C)
        if k < 3:
            for e in range(8): M = rot(0, 0, 45 * e + g); f = cos(pi / 8); a, b = V(0, -r * .97 * f, z + .8), V(0, -r * t * f, z + h); w = r * .62; d.tenons(M @ (a * .93 + b * .07 + V(-w / 2, 0, 0)), M @ V(w, 0, 0), M @ (b - a) * .45, 1, 1, C, h=.13, t=.62)
@modele
def arbre_jungle(d):
    C = courbe([(-.5, 0, 0), (1.6, 0, 4.5), (1.0, 0, 9.5), (0, 0, 13.9)], 10); T = K((104, 60, 34), (164, 106, 56), (214, 158, 88))
    for k in range(10):
        a, b = C[k], C[k + 1]; g = np.degrees(atan2(b[0] - a[0], b[2] - a[2])); r = 1.05 - .035 * k; m = tour([(r * .78, 0), (r * 1.12, 1.2), (r * .9, 1.5)], 8, ph=.5, rz=22.5 * (k % 2), angle=25); d.pose(tr(m, a, (0, g, 0)), [tuple(np.array(c) * (1.08 if k % 2 else .92)) for c in T], lo=-3, hi=15)
    G = K((10, 108, 74), (34, 178, 84), (150, 236, 92)); top = V(0, 0, 14.1)
    def palme(a, L, h, dz, w, n=6):
        M = rot(0, 0, a); q = courbe([(0, 0, 0), (L * .3, 0, h), (L * .72, 0, h * .95), (L, 0, dz)], n); l = [.18, .8, 1, .96, .8, .5, .03]; l = l if n == 6 else l[:4] + l[5:]; m = lame([top + M @ x for x in q], [w * x for x in l], .2, creux=.38)
        rr = lambda p, k: ramp(G, np.hypot(p[:, 0], p[:, 1]) / L * .8 + .2 * (k[:, 2] > .3)); d.pose(m, rr)
    for k in range(8): palme(11 + 45 * k, 5.6 if k % 2 else 5.4, 3.0 if k % 2 else 1.9, -.4 if k % 2 else -2.6, 1.25)
    for k in range(4): palme(33 + 90 * k, 3.0, 3.2, 1.9, .85, 5)
    for x, y, z in ((-.8, -.75, 13.3), (.85, -.6, 13.2), (0, .95, 13.2)): d.pose(boule(x, y, z, 1.35, 1.35, 1.4, 8, 6), K((66, 36, 28), (140, 86, 50)))
    for x, y, a in ((-1.5, -.5, 10), (.6, -.75, -20), (-.3, 1.0, 160)):
        for k in (-1, 0, 1): e = rot(0, 0, a) @ V(k * .3, 0, 0); d.pose(lame([V(x, y, 0) + e, V(x, y, .6) + e * 1.7, V(x, y, 1.35 - .3 * abs(k)) + e * 3], [.2, .2, .01], .09, (0, 1, 0)), VERT)

def cristal(d, x, y, r, h, rx, ry, rz, C, seg=6):
    m = tour([(r * .72, 0), (r, h * .24), (r * .84, h * .7), (0, h)], seg, angle=0, rz=rz)
    d.pose(tr(m, (x, y, .2), (rx, ry, 0)), lambda p, n: ramp(C, (p[:, 2]) / 9.5 * .75 + .25 * (n @ unit(V(-.5, -.6, .5)))))
@modele
def glace(d):
    C = K((24, 96, 220), (70, 176, 255), (164, 232, 255), (246, 254, 255))
    cristal(d, .1, .25, 1.55, 9.4, -3, 4, 0, C); cristal(d, 1.5, 0, 1.05, 6.2, 3, 17, 34, C); cristal(d, -1.5, 0, 1.05, 6.0, 4, -18, 17, C); cristal(d, .6, -1.0, .8, 3.9, 20, 10, 51, C); cristal(d, -.8, -1.0, .7, 3.2, 22, -16, 10, C); cristal(d, -.2, 1.5, .95, 5.2, -17, -6, 5, C)
    for x, y, a, b, c, g in ((0, .1, 5.0, 4.4, 1.7, 0), (-2.2, -.9, 2.6, 2.4, 1.3, 15), (2.2, -.7, 2.7, 2.5, 1.2, -12), (.3, -1.75, 3.4, 1.7, .9, 4), (.9, 1.8, 2.8, 1.8, 1.3, -10)): d.pose(plante(coussin(x, y, c / 2 - .5, a, b, c + 1, .5, g)), NEIGE, lo=-.5, hi=1.7)
    for x, y, z in ((-2.4, -1.0, 1.3), (2.4, -.9, 1.2), (1.0, -1.85, .8), (1.9, 1.8, 1.3), (-1.7, 1.2, 1.7)): d.tenons((x - .45, y - .45, z - .02), (.9, 0, 0), (0, .9, 0), 1, 1, NEIGE, -.5, 1.7, rond=True, t=.8, h=.1)

@modele
def rocher_savane(d):
    S = lambda p, n: ramp(K((150, 66, 40), (222, 124, 62), (255, 190, 104)), p[:, 2] / 5.6) * (.9 + .16 * (np.sin(p[:, 2] * 3.1) > .2))[:, None]
    for x, y, z, r, h, t, g, n in ((-.1, 0, 0, 2.9, 1.7, .93, 0, 9), (-.1, .1, 1.6, 2.55, 1.6, .9, 20, 8), (.25, .1, 3.1, 2.0, 1.6, .85, 5, 8), (2.75, -1.1, 0, 1.12, 1.5, .8, 10, 7), (-2.3, -1.4, 0, .95, 1.0, .8, 30, 7)): d.pose(tour([(r * .94, z), (r, z + .25), (r * (1 + t) / 2, z + h * .75), (r * t * .86, z + h)], n, x, y, 0, sy=.88, rz=g, angle=22), S)
    for a, z, r in ((-90, .85, 2.5), (-50, .85, 2.5), (-130, .85, 2.5), (-75, 2.3, 2.1), (-115, 2.3, 2.1), (-90, 3.8, 1.55)):
        M = rot(0, 0, a + 90); d.tenon(V(-.1 + r * cos(R(a)) * 1.02, r * sin(R(a)) * .97, z), M @ V(1, 0, 0), V(0, 0, 1), .38, .25, .14, lambda p, n: S(p, n) * 1.12, True)
    d.pose(tube(courbe([(.3, .2, 4.5), (-.2, .2, 5.4), (-.8, .2, 7.2)], 4), [.42, .32, .28, .25, .2], 6, 50), BOIS); d.pose(tube(courbe([(-.1, .2, 5.4), (.7, .2, 6.0), (1.6, .2, 7.1)], 3), [.24, .2, .17, .14], 5, 50), BOIS)
    A = K((104, 130, 30), (178, 190, 48), (232, 228, 96))
    touffes(d, [(-1.1, .2, 7.2, 4.1, 3.6, .95, 0, (3, 1)), (1.95, .2, 7.15, 2.7, 2.4, .8, 8, (2, 1)), (-.7, .2, 7.75, 2.4, 2.2, .6, 12, (1, 1))], A, .4, cote=False)
    for x, y in ((1.3, -2.55), (-1.0, -2.6), (3.45, .5)):
        for k in (-1, 0, 1): d.pose(lame([(x + k * .18, y, 0), (x + k * .32, y, .55), (x + k * .6, y, 1.15 - .25 * abs(k))], [.14, .13, .01], .06, (0, 1, 0)), A)

def colonne(d, x, y, r, h, rx=0, ry=0, rz=0, C=BASALTE, lo=0, hi=9, seg=6): d.pose(plante(tr(tour([(r * 1.06, -.4), (r, h - .3 * r - .1), (r * .8, h)], seg, rz=rz, angle=20), (x, y, 0), (rx, ry, 0))), C, lo=lo, hi=hi)
@modele
def pic_volcan(d):
    colonne(d, 0, 0, 2.0, 5.4, rz=12); colonne(d, 0, .1, 1.5, 7.8, rz=12); P = [(1.12, 6), (1.1, 9.0), (1.3, 9.3), (1.25, 9.75), (.85, 9.85), (.75, 9.4), (0, 9.4)]; d.pose(tour(P, 6, 0, .1, rz=12, angle=20), BASALTE, lo=0, hi=9)
    d.pose(tour([(.86, 9.45), (.8, 9.72), (0, 9.8)], 8, 0, .1, angle=20), LAVE, 1); d.pose(boule(.05, .05, 9.85, 1.15, 1.15, .95, 8, 5), K((255, 170, 30), (255, 246, 170)), 1)
    for x, y, z, a in ((.35, -.1, 10.45, .3), (-.3, .1, 10.72, .28)): d.pose(coussin(x, y, z, a, a, a, .1, 25), K((255, 190, 50), (255, 246, 170)), 1)
    for a in ((2.05, .3, 1.05, 5.4, 0, 7, 35), (-2.0, .1, 1.1, 4.5, 0, -8, 10), (-1.2, -1.65, .8, 2.5, 9, -5, 0), (1.4, -1.55, .9, 3.0, 8, 6, 20), (.2, 1.9, 1.05, 4.0, -8, 0, 0), (-2.75, -1.2, .6, 1.3, 0, -10, 25), (2.85, -1.0, .55, 1.1, 0, 10, 5)): colonne(d, *a)
    def coulee(P, w, y):
        P = np.array(P, float); G = [(x - l, z) for (x, z), l in zip(P, w)] + [(x + l, z) for (x, z), l in list(zip(P, w))[::-1]]; q = len(P)
        for k in range(q - 1):
            m = prisme([G[k], G[2 * q - 1 - k], G[2 * q - 2 - k], G[k + 1]], 0, 1.0); p, n, i = m; yy = np.interp(p[:, 2], [2.4, 5.3, 5.5, 7.7, 7.9, 9.6], y); d.pose((p + np.outer(yy, V(0, 1, 0)), n, i), K((255, 84, 8), (255, 120, 14), (255, 214, 70)), 1, 2.4, 9.8)
    coulee([(.1, 9.6), (.3, 8.6), (-.15, 7.6), (.25, 6.5), (-.2, 5.4), (.2, 4.3), (-.05, 3.4), (.15, 2.5)], [.3, .26, .24, .3, .3, .26, .2, .06], [-2.0, -1.95, -1.6, -1.5, -1.25, -1.35])
    for x, y, z in ((-2.0, -.82, 2.8), (2.35, -.5, 3.4), (1.45, -2.3, 1.4)): d.tenon(V(x, y, z), V(1, 0, 0), V(0, 0, 1), .26, .34, .14, lambda p, n: ramp(BASALTE, p[:, 2] / 9) * 1.2, True)

def colline(d, g):
    """terrasses à tenons, falaise vers +X ; gris clair multiplié par la couleur de la zone"""
    d.os = 'sol'; h = np.random.default_rng(g); HERBE = lambda p, n: ramp(K((206,) * 3, (240,) * 3), (p[:, 2] - 4) / 20); FAL = lambda lo, hi: K((112, 112, 126), (166, 166, 178), (206, 206, 214))
    for k, (x0, x1, z0, z1) in enumerate(((9, 20.7, 0, 9.05), (2, 13.3, 8, 17.05), (-9, 6.4, 16, 23.4))):
        C = FAL(z0, z1); H = (z1 - z0 - 1.4) / 2; d.pose(sans(bloc((x0 + x1 - 1.6) / 2, 0, 0, x1 - 1.6 - x0, 33.7 - .25 * k, z1 - 1, 0), (0, 0, -1), (0, 0, 1), (-1, 0, 0)), C, lo=z0, hi=z1)
        for i in range(2): # falaise en gros moellons décalés
            c = [-17] + [q + h.uniform(-.8, .8) for q in ((-8.5, 0, 8.5) if (i + k) % 2 else (-12.5, -4.2, 4.2, 12.5))] + [17]
            for y0, y1 in zip(c, c[1:]):
                e = x1 - .75 + h.uniform(-.45, .3); d.pose(sans(bloc(e - 1.5, (y0 + y1) / 2, z0 + i * H, 3, y1 - y0, H, .38), (0, 0, -1), (-1, 0, 0)), C, lo=z0 - 1, hi=z1)
                if y1 - y0 > 5: d.tenons((e, (y0 + y1) / 2 - 2.9, z0 + i * H + .5), (0, 5.8, 0), (0, 0, H - 1), 1, 1, C, z0 - 1, z1, h=.28, t=.66, clair=1.07)
        n = 8
        for j in range(n): # bord d'herbe épais, franges de longueurs variées
            y = -17 + 34 * (j + .5) / n; e = x1 + (h.uniform(-.55, .55)); b = (2.6, 1.6, 2.1)[(j + k + g) % 3]; t = z1 + (.18 if (j + g) % 2 else 0)
            d.pose(sans(bloc((x0 + e) / 2, y, t - b, e - x0, 34 / n, b, .32), (-1, 0, 0), (0, 0, -1)), HERBE); a = (13.6, 6.8, -7)[k]; d.tenons((max(a, x0), y - 2.0, t), (e - .4 - max(a, x0), 0, 0), (0, 4, 0), 3 if k < 2 else 5, 1, HERBE, h=.24, t=.6, carre=True, clair=1.1)
    # versant arrière en gradins
    for x0, x1, z in ((-15, -8, 18.4), (-19, -14, 12), (-22, -18, 5.6)): d.pose(sans(bloc((x0 + x1) / 2, 0, 0, x1 - x0, 34, z, .4), (0, 0, -1)), lambda p, n: ramp(K((130,) * 3, (236,) * 3), p[:, 2] / 20))
    # rochers et buissons posés sur les terrasses
    for x, y, z, a, c in (((17.4, -9.6, 9.0, 3.4, 1.7), (17.2, 8.4, 9.0, 2.6, 1.3), (10.2, 4.8, 17.0, 3.2, 1.6), (-2, -4.4, 23.3, 5.0, 2.1), (-1, 7, 23.3, 3.6, 1.6)) if g == 1 else ((17.6, 2.8, 9.0, 3.2, 1.6), (10.0, -9.8, 17.0, 3.4, 1.7), (10.4, 11.4, 17.0, 2.4, 1.2), (-2, 6.4, 23.3, 4.6, 1.6))): d.pose(coussin(x, y, z + c / 2 - .2, a, a * 1.1, c + .4, .55, 10 * g), K((214,) * 3, (255,) * 3))
    for x, y, a, b, c, s in ((20.1, -4.2 * (1.5 - g) * 2, 3.4, 4.0, 3.0, 3), (20.3, 9.5 * (1.5 - g) * 2, 2.8, 3.0, 2.0, 5)): d.pose(roche(x, y, 0, a, b, c, s + g), K((126, 126, 140), (190, 190, 200)))
@modele
def colline_a(d): colline(d, 1)
@modele
def colline_b(d): colline(d, 2)

@modele
def fleurs(d):
    for x, y, z, r, C, g in ((-1.15, -.45, 1.35, .58, ((226, 40, 120), (255, 130, 190)), 0), (-.1, -.55, 1.0, .55, ((206, 206, 236), (255, 255, 255)), 20), (1.05, -.35, 1.4, .6, ((255, 150, 10), (255, 226, 70)), 10), (.35, .6, 1.72, .62, ((226, 40, 120), (255, 130, 190)), 30), (-.75, .75, 1.6, .55, ((130, 70, 240), (190, 140, 255)), 5)):
        d.pose(sans(bloc(x, y, 0, .2, .2, z, 0), (0, 0, -1), (0, 0, 1)), VERT); M = rot(24, 0, g * .3); O = V(x, y, z)
        for k in range(5): a = 72 * k + g; Q = M @ rot(0, 0, a); m = bloc(0, 0, 0, r * .92, r * .82, .2, .07, .85); d.pose(((m[0] + V(r * .58, 0, 0)) @ Q.T + O, m[1] @ Q.T, m[2]), lambda p, n, C=C, O=O, r=r: mix(C[0], C[1], sm(np.linalg.norm(p - O, axis=1), r * .25, r * .95)))
        m = bloc(0, 0, .05, r * .7, r * .7, .3, .1); d.pose((m[0] @ M.T + O, m[1] @ M.T, m[2]), K((255, 176, 20), (255, 236, 110)) if C[0][0] != 255 else K((214, 84, 10), (255, 150, 40)))
        s = 1 if x < 0 else -1; d.pose(lame([(x, y, .15), (x + s * .3, y - .1, .5), (x + s * .62, y - .15, .62)], [.06, .18, .01], .06), VERT)
@modele
def herbe(d):
    h = np.random.default_rng(3)
    for k in range(17):
        a = 2.4 * k; r = .16 * sqrt(k); x, y = r * cos(a), r * sin(a); L = 1.7 - .045 * k + h.uniform(-.1, .1); o = .25 + r * .9; w = .2; q = V(cos(a), sin(a), 0)
        d.pose(lame([V(x, y, 0), V(x, y, L * .5) + q * o * .3, V(x, y, L * .85) + q * o * .72, V(x, y, L) + q * o], [w * .8, w, w * .7, .015], .07, q + V(0, 0, .2)), K((24, 116, 40), (70, 190, 56), (190, 246, 96)))
@modele
def champignons(d):
    R_ = K((150, 12, 44), (232, 36, 58), (255, 110, 90))
    for x, y, h, r, s in ((0, .15, 1.75, 1.4, 1), (-1.55, -.35, .8, .8, 2), (1.42, -.45, .95, .78, 3)):
        d.pose(tour([(r * .4, 0), (r * .42, .2), (r * .28, h * .6), (r * .32, h + .1)], 8, x, y, angle=50), K((196, 160, 130), (255, 240, 214)))
        d.pose(tour([(r * .3, h + .12), (r * .86, h - .05), (r, h + .02)], 12, x, y, angle=50), K((255, 214, 180), (236, 170, 140))); H = r * .85
        P = [(r, h), (r * 1.02, h + H * .2), (r * .92, h + H * .52), (r * .64, h + H * .85), (r * .3, h + H * .99), (0, h + H)]; d.pose(tour(P, 12, x, y, angle=50), R_)
        for a, t in [(0, 90)] + [(k * 60 + 30 * s, 24 + 16 * (k % 2)) for k in range(6)]:
            z = H * sin(R(t)) ; q = r * (cos(R(t)) ** .72) * (1 if t < 90 else 0); n = unit(V(cos(R(a)) * cos(R(t)), sin(R(a)) * cos(R(t)), sin(R(t)))); u = unit(np.cross(V(0, 0, 1), n)) if t < 90 else V(1, 0, 0); v = np.cross(n, u); e = r * (.2 if t < 90 else .24)
            d.tenon(V(x, y, h) + V(q * cos(R(a)), q * sin(R(a)), z) - n * .04, u, v, e, e * .8, .12, lambda p, n: mix((255, 236, 226), (255, 255, 255), .5) * np.ones((len(p), 1)), True)
@modele
def buisson(d):
    L = [(0, .1, 1.15, 3.7, 3.0, 2.5, 0, (2, 1)), (-1.65, -.1, .8, 2.1, 2.3, 1.9, 12, (1, 1)), (1.65, -.1, .9, 2.1, 2.3, 2.0, -10, (1, 1)), (.1, .1, 2.35, 2.2, 2.0, 1.1, 8, (1, 1))]
    touffes(d, L, VERT, .7); d.parts = [(o, np.maximum(p, V(-99, -99, 0)), n, i, c, g) for o, p, n, i, c, g in d.parts]
    for x, y, z in ((-1.0, -1.42, 1.75), (.95, -1.42, 1.3), (-1.8, -1.28, 1.0), (1.95, -1.25, 1.35), (.3, -.95, 2.4), (2.7, .1, 1.0), (-2.65, .3, 1.1)): d.pose(boule(x, y, z, .42, .42, .42, 6, 4), K((196, 20, 110), (255, 110, 180)))
@modele
def neige_tas(d):
    for x, y, a, b, c, g in ((-.6, 0, 4.6, 3.3, 1.45, 0), (1.9, -.3, 3.2, 2.7, 1.0, -10), (-2.0, -.8, 2.6, 2.6, .85, 14), (-.5, .15, 2.9, 2.2, 1.85, 6), (.9, -1.4, 2.2, 1.7, .6, 4)): d.pose(plante(coussin(x, y, c / 2 - .3, a, b, c + .6, .5, g, 2)), NEIGE, lo=-.5, hi=1.8)
    for x, y, z in ((-1.0, .15, 1.85), (.1, .25, 1.85), (2.2, -.5, 1.0), (3.0, -.1, 1.0), (-2.5, -1.2, .85), (1.0, -1.6, .6), (1.6, .5, 1.0)): d.tenons((x - .4, y - .4, z - .02), (.8, 0, 0), (0, .8, 0), 1, 1, NEIGE, -.5, 1.8, rond=True, t=.75, h=.08)
    for x, y, r, h, ry in ((3.05, -1.35, .3, 1.35, 14), (2.6, -1.75, .22, .9, -10)): cristal(d, x, y, r, h, 8, ry, 10, K((90, 190, 255), (200, 240, 255)))
@modele
def igloo(d):
    B1, B2 = K((156, 202, 250), (222, 240, 255), (255, 255, 255)), K((104, 176, 246), (164, 218, 255), (214, 242, 255)); R0 = 4.5
    d.pose(tour([(4.34 * cos(R(e)), 4.36 * sin(R(e))) for e in (0, 17, 34, 52, 71, 90)], 20), K((84, 140, 220)))
    for i, (n, a, b) in enumerate(((13, 0, 17), (12, 17, 34), (10, 34, 52), (7, 52, 71))):
        for k in range(n):
            t0, t1 = 2 * pi * (k + .5 * (i % 2)) / n + .012, 2 * pi * (k + 1 + .5 * (i % 2)) / n - .012; am = (t0 + t1) / 2
            if i < 2 and abs(((am + pi / 2 + pi) % (2 * pi)) - pi) < (.33 if i == 0 else .28): continue
            P = [(r * cos(R(e)) * cos(t), r * cos(R(e)) * sin(t), r * sin(R(e)) * 1.02) for t, q in ((t0, .035), (t1, -.035), ((t0 + t1) / 2, 0)) for e, r in ((a + .8, R0 - .14), (a + 2.6, R0), (b - 2.6, R0), (b - .8, R0 - .14), (a + .8, 3.7), (b - .8, 3.7))]
            P = [V(*p) for p in P]; m = coque(P, 45); m = sans(m); f = unit(np.cross(m[0][m[2][:, 1]] - m[0][m[2][:, 0]], m[0][m[2][:, 2]] - m[0][m[2][:, 0]])); c = m[0][m[2]].mean(1); m = (m[0], m[1], m[2][(f * unit(c)).sum(1) > .3])
            C = B2 if (k * 7 + i * 3) % 5 == 0 else B1; d.pose(m, C, lo=0, hi=4.6)
            e = R((a + b) / 2); q = V(cos(e) * cos(am), cos(e) * sin(am), sin(e) * 1.02); u = V(-sin(am), cos(am), 0); v = np.cross(unit(q), u)
            if i < 3: d.tenon(q * (R0 * (.985 if i < 2 else .975)), u, v, .52 - .06 * i, .3, .13, lambda p, n, C=C: ramp(C, p[:, 2] / 4.6) * 1.08, True)
    d.pose(tour([(1.62, 4.1), (1.55, 4.42), (.9, 4.72), (0, 4.8)], 10, angle=40), B1, lo=0, hi=4.8)
    # tunnel
    def arc(r, z=0, n=8): return [(r * cos(pi * i / n), z + r * sin(pi * i / n)) for i in range(n + 1)]
    def voute(ro, ri, y0, y1, C, n=8):
        A = [[(x, y, z) for x, z in arc(r, .25, n)] for r, y in ((ri, y1), (ri, y0), (ro, y0), (ro, y1))]; A = [[(q[0][0], q[0][1], 0)] + q + [(q[-1][0], q[-1][1], 0)] for q in A]; m = anneaux(A, 45, False, (False, False)); p, n_, i = m
        f = np.cross(p[i[:, 1]] - p[i[:, 0]], p[i[:, 2]] - p[i[:, 0]]); k = np.argmin(p[i].mean(1)[:, 1]); d.pose(m if f[k][1] < 0 else (p, -n_, i[:, ::-1]), C, lo=0, hi=2.8)
    voute(2.35, 1.6, -6.0, -3.6, B1); voute(2.55, 1.55, -6.4, -5.7, B2)
    d.pose(prisme([(1.7, 0)] + arc(1.7, .25, 10) + [(-1.7, 0)], -4.6, -4.4), K((16, 24, 74), (40, 60, 140)))
    for a in (30, 65, 115, 150): q = V(cos(R(a)), 0, sin(R(a))); d.tenon(q * 2.33 + V(0, -4.9, .25), V(0, -1, 0), np.cross(q, V(0, -1, 0)), .34, .34, .12, lambda p, n: ramp(B1, p[:, 2] / 2.8) * 1.05, True)
    d.pose(bloc(0, -5.0, .0, 3.0, 2.2, .06, 0), K((120, 170, 240)))
@modele
def squelette_cotes(d):
    O = K((176, 128, 88), (236, 206, 158), (255, 248, 226)); S = courbe([(-4.4, 0, .6), (-2.6, 0, 4.2), (1.0, 0, 5.0), (3.6, 0, 3.6), (5.4, 0, .15)], 12)
    d.pose(tube(S, [.3] + [.36] * 7 + [.32, .28, .24, .2, .14], 6, 50), O, lo=0, hi=4.2)
    for k in range(1, 12):
        p, t = S[k], unit(S[k + 1] - S[k - 1]); g = np.degrees(atan2(-t[2], t[0])); w = 1.1 - .055 * abs(k - 4); m = bloc(0, 0, -.42 * w, .5 * w, .92 * w, .95 * w, .16, .9); d.pose(tr(m, p, (0, g, 0)), O, lo=0, hi=4.2)
    for k, w in ((2, 2.1), (3, 2.5), (4, 2.75), (5, 2.75), (6, 2.6), (7, 2.3), (8, 1.8)):
        x, _, z = S[k]
        for s in (-1, 1): q = courbe([(x, s * .2, z), (x, s * w * 1.25, z * 1.02), (x + .25, s * w * 1.3, z * .3), (x + .4, s * w * .62, .02)], 7); d.pose(tube(q, [.26, .3, .31, .3, .28, .26, .22, .1], 6, 50, .75), O, lo=0, hi=4.2)
    for s in (-1, 1): d.pose(tube(courbe([(-4.2, s * .55, .5), (-5.4, s * 1.5, .4), (-6.9, s * 1.5, 1.2), (-6.3, s * .9, 3.3)], 8), [.46, .46, .43, .4, .35, .29, .22, .14, .03], 7, 50), O, lo=0, hi=2.6); d.pose(tour([(.62, 0), (.62, .3), (.45, .45), (0, .45)], 7, -4.25, s * .7, .0, angle=30), O, lo=-1, hi=1)
    d.pose(bloc(-4.3, 0, 0, 1.3, 1.7, .9, .25, .85, sol=True), O, lo=-.5, hi=2)
@modele
def cactus(d):
    C = K((14, 92, 66), (38, 162, 84), (134, 226, 110))
    def cote(pts, rs, n=16, bout=1):
        pts = np.array(pts, float); q = pts[-1]; t = unit(q - pts[-2]); r = rs[-1]; pts = list(pts) + [q + t * r * .45, q + t * r * .8, q + t * r]; rs = list(rs) + [r * .88, r * .55, .02]
        P = np.array(pts); T = unit(np.gradient(P, axis=0)); u = V(0, 1, 0); A = []
        for p, dd, r in zip(P, T, rs): w = np.cross(dd, u); A.append([p + r * (1 if j % 2 == 0 else .82) * (cos(2 * pi * j / n) * u + sin(2 * pi * j / n) * w) for j in range(n)])
        m = anneaux(A, 45, bouts=(False, True)); d.pose(m, C, lo=0, hi=8)
    cote([(0, 0, 0), (0, 0, .5), (0, 0, 3.5), (0, 0, 7.0)], [1.0, 1.15, 1.2, 1.1]); cote(courbe([(-.5, 0, 3.0), (-2.6, 0, 2.8), (-2.4, 0, 3.6), (-2.4, 0, 5.6)], 6), [.66] * 7, 12); cote(courbe([(.5, 0, 2.0), (2.4, 0, 1.8), (2.2, 0, 2.6), (2.2, 0, 3.9)], 6), [.6] * 7, 12)
    for k in range(4): # aiguilles : petits plots clairs sur les côtes, pas de pics
        for a in (-90, -45, -135, 0, 180, 90):
            z = 1.4 + 1.6 * k + (.5 if a % 90 else 0)
            if z > 6.8 or (abs(a) in (0, 180) and z < 5): continue
            q = V(cos(R(a)), sin(R(a)), 0); d.tenon(V(0, 0, z) + q * 1.12, V(-q[1], q[0], 0), V(0, 0, 1), .11, .17, .12, lambda p, n: np.ones((len(p), 1)) * V(255, 246, 196))
    for x, z, r in ((0, 8.02, .8), (-2.4, 6.18, .62)):
        for k in range(6): M = rot(0, -24, 0); m = bloc(0, 0, 0, r * .8, r * .66, .22, .08, .85); m = (m[0] + V(r * .5, 0, 0), m[1], m[2]); d.pose(tr(tr(m, r=(0, -22, 0)), (x, 0, z), (0, 0, 60 * k)), K((226, 30, 110), (255, 130, 190)))
        d.pose(bloc(x, 0, z + .08, r * .6, r * .6, .32, .1), K((255, 180, 30), (255, 240, 120)))
    S = K((170, 88, 50), (240, 170, 96)); d.pose(roche(1.75, -.55, 0, 1.5, 1.3, .9, 3), S); d.pose(roche(-1.5, -.6, 0, 1.2, 1.1, .7, 5), S)
@modele
def lave_flaque(d):
    f = lambda a, ph: 1 + .13 * sin(3 * a + ph) + .06 * sin(5 * a); A = lambda rx, ry, z, ph=0, n=28: [(rx * f(2 * pi * i / n, ph) * cos(2 * pi * i / n), ry * f(2 * pi * i / n, ph) * sin(2 * pi * i / n), z) for i in range(n)]
    d.pose(anneaux([A(5.0, 3.85, 0), A(4.9, 3.75, .22), A(4.4, 3.35, .24)], 40, bouts=(False, True)), BASALTE, lo=-.2, hi=.6)
    d.pose(anneaux([A(4.3, 3.25, .1), A(4.2, 3.15, .32), A(3.3, 2.4, .36, .5), A(2.2, 1.5, .4, 1.2), A(1.2, .8, .42, 1.8)], 60, bouts=(False, True)), lambda p, n: ramp(K((255, 232, 110), (255, 190, 40), (255, 120, 14), (240, 56, 8)), np.hypot(p[:, 0] / 4.6, p[:, 1] / 3.5)), 1)
    for k in range(13): a = 2 * pi * k / 13 + .2; q = f(a, 0); e = 1.35 - .2 * (k % 3); d.pose(roche(4.55 * q * cos(a), 3.45 * q * sin(a), 0, e, e * .85, .5 + .13 * (k % 3), k + 2, 14, 30 * k), BASALTE, lo=-.3, hi=.75)
    for x, y, r in ((-2.3, .5, .85), (2.1, -.9, .7), (1.2, 1.2, .5)): d.pose(tour([(r * .5, .3), (r * .5, .4), (r * .36, .56), (0, .62)], 8, x, y, angle=60), K((255, 190, 50), (255, 250, 190)), 1)
@modele
def rocher_fume(d):
    for z, r, h, g in ((0, 2.75, 1.4, 0), (1.25, 2.2, 1.3, 22), (2.4, 1.65, 1.1, 5)): d.pose(tour([(r * .97, z), (r, z + .25), (r * .9, z + h * .8), (r * .76, z + h)], 9, rz=g, angle=22), BASALTE, lo=0, hi=3.6)
    d.pose(tour([(1.05, 3.4), (1.3, 3.45), (1.25, 3.8), (.9, 3.85), (.8, 3.5)], 9, angle=22), BASALTE, lo=0, hi=3.8); d.pose(tour([(.95, 3.5), (.85, 3.7), (0, 3.78)], 9), LAVE, 1)
    for x, y, a, c, g in ((2.2, -1.2, 1.7, 1.2, 4), (-2.1, -1.4, 1.6, 1.0, 7), (-1.6, 1.7, 1.8, 1.4, 9)): d.pose(roche(x, y, 0, a, a * .9, c, g), BASALTE, lo=0, hi=2.4)
    P = [(.15, 3.7, 1.22), (-.1, 3.2, 1.45), (.3, 2.6, 1.72), (0, 2.2, 2.05), (.3, 1.5, 2.42), (.05, .9, 2.72), (.25, .3, 2.88)] # filet de lave
    for (x, z, y), (X, Z, Y), w, W in zip(P, P[1:], (.32, .3, .27, .26, .22, .18), (.3, .27, .26, .22, .18, .06)): d.pose(coque([(x - w, -y, z), (x + w, -y, z), (X - W, -Y, Z), (X + W, -Y, Z), (x - w, -y + .8, z), (x + w, -y + .8, z), (X - W, -Y + .8, Z), (X + W, -Y + .8, Z)], 0), LAVE, 1, 0, 3.8)
    F = K((112, 96, 146), (178, 166, 208), (236, 230, 250))
    for x, y, z, a in ((0, 0, 4.45, 1.3), (.35, 0, 5.35, 1.8), (-.35, .1, 5.7, 1.4), (-.1, 0, 6.65, 2.3), (.75, .1, 7.1, 1.7), (-.8, 0, 7.25, 1.6)): d.pose(coussin(x, y, z, a, a * .9, a * .8, a * .33, 12 * x * 10, 2), F, lo=3.8, hi=8.1)

@modele
def volcan(d):
    h = np.random.default_rng(4); n = 40; ph = h.uniform(0, 6.28, 6)
    Z = [0, 7, 9, 20, 22, 34, 36, 48, 50, 62, 64, 76, 84.5]; Rz = [72, 63, 59, 49.5, 46, 38.5, 35.5, 30, 27.8, 23.6, 21.8, 18.8, 17.8]
    def ray(a, z):
        r = np.interp(z, Z, Rz); k = 1 - z / 95; return r * (1 + k * (.045 * sin(9 * a + ph[0]) + .03 * sin(5 * a + ph[1])))
    def pt(a, z, e=0): r = ray(a, z) + e; return V(r * cos(a), r * .78 * sin(a), z)
    CO = lambda p, n: ramp(K((30, 18, 44), (58, 38, 78), (92, 62, 112), (150, 92, 120), (210, 96, 70)), p[:, 2] / 90) * (.86 + .22 * np.clip(n[:, 2:3], 0, 1) + .0 * p[:, :1])
    cr = lambda j: 84.5 + (2.8 if j % 4 in (0, 1) else -.6); A = [[pt(2 * pi * j / n, z) for j in range(n)] for z in Z[:-1]]
    A += [[pt(2 * pi * j / n, 84.5) * V(1, 1, 0) + V(0, 0, cr(j)) for j in range(n)], [pt(2 * pi * j / n, 84.5) * V(.78, .78, 0) + V(0, 0, cr(j) - .3) for j in range(n)], [pt(2 * pi * j / n, 84.5) * V(.7, .7, 0) + V(0, 0, 76) for j in range(n)]]
    d.pose(anneaux(A, 24, bouts=(False, False)), CO)
    d.pose(tour([(13.6, 76), (13.4, 80.6), (7, 81.4), (0, 82)], 24, sy=.8), lambda p, n: ramp(K((255, 240, 140), (255, 180, 40), (255, 90, 10)), np.hypot(p[:, 0], p[:, 1] / .8) / 13.5), 1)
    # coulées : ruban épais, chenal sombre dessous, cœur clair
    av = -pi / 2; S = [(av - .12, .16, 9, .22), (av + .52, -.12, 22, .17), (av - .8, .12, 30, .17), (av + 1.25, .1, 36, .15), (av - 1.6, .1, 40, .14)]
    ang = lambda s, z: s[0] + s[1] * sin(z * .11 + s[0]) * (1 - z / 100)
    def coulee(s, w, e, ep, C, zb, g):
        zs = [z for z in [83.8] + list(np.arange(80, zb, -4.0)) + [zb]]; Q = []
        for k, z in enumerate(zs):
            t = (83.8 - z) / (83.8 - zb); l = w * (.75 + .9 * t) * (1 + .18 * sin(k * 1.9 + s[0])) * (1 if k < len(zs) - 1 else .55); r = ray(ang(s, z), z); a = ang(s, z); c = pt(a, z); u = unit(V(-sin(a), .78 * cos(a), 0)); m = unit(V(cos(a) * .78, sin(a), .35))
            # suit la paroi point par point pour ne jamais s'y enfoncer
            q = []
            for f, o in ((-1, -.8), (-.86, ep * .7), (-.4, ep), (.4, ep), (.86, ep * .7), (1, -.8)): b = a + f * l / r; q.append(pt(b, z) + m * (e + o))
            Q.append(q)
        M = anneaux(Q, 50, False, (False, False)); p, nn, i = M; f = np.cross(p[i[:, 1]] - p[i[:, 0]], p[i[:, 2]] - p[i[:, 0]]); c = p[i].mean(1) * V(1, 1, 0)
        d.pose(M if (f * c).sum() > 0 else (p, -nn, i[:, ::-1]), C, g)
    for s in S:
        coulee(s, 4.0, .2, 1.1, K((52, 18, 34), (120, 40, 40)), s[2] - 2.5, 0); coulee(s, 2.7, .9, 1.3, lambda p, n: ramp(K((236, 44, 6), (255, 110, 12), (255, 176, 36)), p[:, 2] / 84), s[2], 1); coulee(s, 1.05, 1.9, .9, lambda p, n: ramp(K((255, 150, 24), (255, 206, 60), (255, 250, 170)), p[:, 2] / 84), s[2] + 5, 1)
    # tenons géants sur les gradins
    for k, (a, b) in enumerate(((9, 20), (22, 34), (36, 48), (50, 62), (64, 76))):
        m = (26, 22, 18, 14, 10)[k]
        for j in range(m):
            t = -pi + 2 * pi * (j + .5 * (k % 2)) / m
            if sin(t) > .75: continue
            for q in ((.3, .7) if k < 3 else (.5,)):
                z = a + (b - a) * q
                if any(abs(((t - ang(s, z) + pi) % (2 * pi)) - pi) * ray(t, z) < 8.8 - k * .6 and z > s[2] - 7 for s in S): continue
                e = .03; u = unit(pt(t + e, z) - pt(t - e, z)); v = unit(pt(t, z + 1) - pt(t, z - 1)); l = 2 * pi * ray(t, z) / m; d.tenon(pt(t, z, .05), u, v, min(l * .27, 3.6), 1.9 - .15 * k, 1.0, lambda p, n: CO(p, n) * 1.16, True)
    # blocs de basalte et orgues au pied
    for k, a in enumerate((av - 1.0, av - .55, av + .16, av + .36, av + .75, av + 1.15, av - 1.35, .35, pi - .2, pi + .5, 1.2, 2.0)):
        for j, (o, r, H) in enumerate(((-.05, 4.6, 15 + (k * 7) % 9), (.045, 3.9, 9 + (k * 5) % 6), (0, 3.2, 5 + k % 4))):
            q = pt(a + o, 0, -7 + (5 if j == 2 else 0)); colonne(d, q[0] * .97, q[1] * .97, r, H, rz=k * 20 + j * 15, C=K((48, 30, 66), (96, 70, 122), (152, 118, 176)), hi=22)
    # panache
    F = K((110, 82, 130), (176, 150, 196), (240, 228, 250))
    for x, y, z, a in ((-1, 0, 85, 9), (4, 0, 88, 11), (-4, 1, 90, 10), (1, -1, 93, 14), (8, 0, 95.5, 11), (-7, 0, 97, 12), (1, 0, 100.2, 14)): d.pose(coussin(x, y, z, a * 1.1, a * .9, a * .8, a * .34, x * 5, 2), F, lo=81, hi=106)
@modele
def nuage(d):
    N = K((150, 184, 246), (226, 238, 255), (255, 255, 255))
    for x, y, z, a, b, c in ((0, 0, 4.2, 12, 9.6, 8.2), (-7.4, .2, 3.1, 9.6, 8, 6), (7.6, 0, 3.4, 9.8, 8.2, 6.6), (-12.0, 0, 2.1, 6.2, 5.6, 4), (12.2, .1, 2.2, 6, 5.6, 4.2), (-3.2, .2, 6.8, 7, 6.4, 6), (3.9, .1, 6.2, 6.6, 6.2, 5.8)): d.pose(plante(coussin(x, y, z, a, b, c, min(a, b, c) * .49, 0, 2)), N, lo=0, hi=8.5)

if __name__ == '__main__':
    for nom in sys.argv[1:] or MODELES: d = Deco(); MODELES[nom](d); d.fini(nom)
