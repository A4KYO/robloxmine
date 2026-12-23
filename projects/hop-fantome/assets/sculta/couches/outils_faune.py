"""Aides de singe, pingouin, ours et girafe : découpe nette des couleurs, tubes effilés, plaques et yeux épousant la surface."""
from forge import *
from math import sin, cos, pi, radians as R
F = lambda a: np.array(a, float)
def normales(p, i):
    f = np.cross(p[i[:, 1]] - p[i[:, 0]], p[i[:, 2]] - p[i[:, 0]]); n = np.zeros_like(p)
    for k in range(3): np.add.at(n, i[:, k], f)
    return unit(n)
def decoupe(m, nom, f, a, b):
    """coupe la coque `nom` le long de f(p) = 0 : core[a] = côté f > 0, core[b] = le reste ; bord net, sans dents"""
    p, n, i = m.core[nom]; v = f(p); v = np.where(abs(v) < 1e-7, 1e-7, v); P, N = list(p), list(n); D = {}; A, B = [], []
    def bord(j, k):
        c = (min(j, k), max(j, k))
        if c not in D:
            q, r = p[j], p[k]; s = v[j] > 0; lo, hi = 0., 1.
            for _ in range(14):
                t = (lo + hi) / 2
                if (f((q + (r - q) * t)[None])[0] > 0) == s: lo = t
                else: hi = t
            P.append(q + (r - q) * lo); N.append(unit(n[j] + (n[k] - n[j]) * lo)); D[c] = len(P) - 1
        return D[c]
    for t in i:
        s = v[t] > 0; c = s.sum()
        if c in (0, 3): (A if c else B).append(t); continue
        k = int(np.where(s == (c == 1))[0][0]); x, y, z = t[k], t[(k + 1) % 3], t[(k + 2) % 3]; e, g = bord(x, y), bord(x, z)
        U, W = (A, B) if c == 1 else (B, A); U.append((x, e, g)); W += [(e, y, z), (e, z, g)]
    for q, T_ in ((a, A), (b, B)):
        T_ = np.array(T_, int).reshape(-1, 3); u, j = np.unique(T_, return_inverse=True); m.core[q] = (F(P)[u], F(N)[u], j.reshape(-1, 3))
def lisse_pts(pts, k):
    """courbe de Catmull-Rom passant par pts, k segments par intervalle (toutes les colonnes)"""
    p = F(pts); q = np.vstack([2 * p[0] - p[1], p, 2 * p[-1] - p[-2]]); o = []
    for j in range(1, len(q) - 2):
        a, b, c, d = q[j - 1:j + 3]
        for t in np.arange(k) / k: o.append(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    return F(o + [p[-1]])
def tube(m, os, pts, ray, col, larg=(1, 0, 0), plat=1.0, seg=8, k=2, glow=0, fn=None):
    """tube effilé fermé ; larg : axe de la largeur, plat : épaisseur / largeur ; col : dégradé le long, ou fn(p, n)"""
    a = lisse_pts(np.c_[F(pts), F(ray)], k); c, r = a[:, :3], np.maximum(a[:, 3], .001); T_ = unit(np.gradient(c, axis=0)); L = V(*larg); P = []
    for j in range(len(c)):
        x = unit(L - T_[j] * (L @ T_[j])); y = np.cross(T_[j], x); w = 2 * pi * np.arange(seg) / seg
        P.append(c[j] + r[j] * (np.outer(np.cos(w), x) + plat * np.outer(np.sin(w), y)))
    n_ = len(c); I = []
    for j in range(n_ - 1):
        for q in range(seg): u, w = j * seg + q, j * seg + (q + 1) % seg; I += [(u, w, w + seg), (u, w + seg, u + seg)]
    P = np.vstack(P + [c[0] - T_[0] * r[0] * .5, c[-1] + T_[-1] * r[-1] * .5]); e = n_ * seg
    for q in range(seg): I += [(e, (q + 1) % seg, q), (e + 1, e - seg + q, e - seg + (q + 1) % seg)]
    I = np.array(I); N = normales(P, I); t = np.r_[np.repeat(np.linspace(0, 1, n_), seg), 0, 1]
    cc = fn(P, N) if fn else ramp(col, t); m.add(os, P, N, I, cc if glow else cc * (.9 + .13 * N[:, 2:3]), glow)
def plaque(m, os, coque, q, n, x, contour, haut, col, bombe=0., jupe=.012, ann=(.5, 1), glow=0, fn=None):
    """plaque dont le contour 2D (repère x, y autour du point q de normale n) est plaqué sur la coque, à `haut` au-dessus"""
    n = unit(V(*n)); x = unit(V(*x) - n * (V(*x) @ n)); y = np.cross(n, x); C = F(contour); K = len(C); pts, rr = [V(0, 0)], [0]
    for a in ann: pts += list(C * a); rr += [a] * K
    P, N = [], []
    for u, r in zip(pts, rr):
        o = q + x * u[0] + y * u[1]; h = m.hit(coque, o + n * .12, -n)
        if h is None or abs((h[0] - o) @ n) > .09: h = (o, n)
        P.append(h[0] + unit(h[1] + n) * (haut + bombe * (1 - r * r))); N.append(h[1])
    J = [P[-K + j] - unit(N[-K + j] + n) * (haut + jupe) + unit(P[-K + j] - P[0]) * haut * .6 for j in range(K)]
    P = F(P + J); I = [(0, 1 + j, 1 + (j + 1) % K) for j in range(K)]
    for g in range(len(ann)):
        for j in range(K): a, b = 1 + g * K + j, 1 + g * K + (j + 1) % K; I += [(a, a + K, b + K), (a, b + K, b)]
    I = np.array(I); g = normales(P, I); I = I if (g[0] @ n) > 0 else I[:, ::-1]; g = normales(P, I); t = np.r_[rr, [1] * K]
    c = fn(P, g) if fn else ramp(col, t); m.add(os, P, g, I, c if glow else c * (.9 + .13 * g[:, 2:3]), glow)
def amande(L, H, k=16, pointe=1.0):
    """contour d'œil : coin intérieur bas et pointu, dessus tendu, coin extérieur effilé"""
    t = np.linspace(0, 1, k // 2, endpoint=False); X = np.r_[t, 1 - t] - .5
    e = lambda s: np.sin(pi * s ** .8) ** pointe
    return np.c_[X * L, np.r_[-e(t) * H * .58, e(1 - t) * H * .42]]
def oeil(m, coque, s, x, z, L, H, iris, orbite, pente=.45, dehors=1.0, os='head', o=(0, 1, 0), bord=.02):
    """œil lumineux : orbite sombre, iris, éclat, tous plaqués sur la tête ; s = côté"""
    q, n = m.hit(coque, (s * x, -1, z), o); d = V(s * dehors, 0, pente)
    # repère : x vers l'extérieur du visage, y vers le haut
    up = np.cross(n, unit(d - n * (d @ n)))[2]
    c = amande(L, H) * [1, 1 if up > 0 else -1]; e = 1 + 2 * bord / F([L, H])
    plaque(m, os, coque, q, n, d, c * e, .004, [orbite, orbite], .002, ann=(.6, 1))
    plaque(m, os, coque, q, n, d, c, .0085, iris, .002, jupe=.004, ann=(.38, .75, 1), glow=1)
    r = min(L, H) * .5; w = 2 * pi * np.arange(8) / 8; dx = unit(d - n * (d @ n)); q2 = q + V(0, 0, H * .13) + dx * L * .02
    plaque(m, os, coque, q2, n, d, np.c_[np.cos(w) * r * .5, np.sin(w) * r * .36], .0125, [(255, 255, 255)] * 2, .001, jupe=.004, ann=(1,), glow=1)
def arcade(m, coque, pts, ray, col, os='head', plat=.7, enf=.3, seg=8, k=3):
    """bourrelet de sourcil posé sur la coque : pts (x, z) vus de face"""
    P = []
    for (x, z), r in zip(pts, ray): q, n = m.hit(coque, (x, -1, z), (0, 1, 0)); P.append(q + n * r * plat * (1 - enf) * .6)
    tube(m, os, P, ray, col, (0, 0, 1), plat, seg, k)
_PROF = [(0, .6), (.2, .92), (.4, 1), (.64, .76), (.85, .38), (1, .03)]
def feuille(m, os, coque, q, n, dir, L, W, E, col, haut=.004, leve=.02, courbe=0., enf=.03, glow=0):
    """mèche large qui épouse la coque : l'échine marche sur la surface, bords fermés jusqu'à la peau ; leve : décollement de la pointe"""
    d = V(*dir); p, n = q.copy(), n.copy(); P, S, T_, t0 = [], [], [], 0.; G = [(-1, .25), (-.55, .72), (0, 1), (.55, .72), (1, .25)]
    for t, w in _PROF:
        z = unit(d - n * (d @ n)); o = p + z * (t - t0) * L; t0 = t; h = m.hit(coque, o + n * .08, -n)
        if h is not None and abs((h[0] - o) @ n) < .07 and h[1] @ n > .3: p, n = h[0], unit(h[1] * .5 + n * .5)
        else: p = o
        z = unit(d - n * (d @ n)); x = np.cross(z, n); c = p + x * courbe * L * t * t
        for u, e in G:
            o = c + x * u * w * W * .5; h = m.hit(coque, o + n * .07, -n)
            b = h[0] if h is not None and abs((h[0] - o) @ n) < .05 else o
            P.append(b + n * (haut + leve * t * t + E * e * w ** .5 * min(1, .35 + t * 3))); S.append(b - n * enf * (.4 + .6 * (1 - t))); T_.append(t)
    K = len(_PROF); I = []
    for j in range(K - 1):
        for k in range(4): a = j * 5 + k; I += [(a, a + 1, a + 6), (a, a + 6, a + 5)]
    B = [j * 5 for j in range(K)] + [(K - 1) * 5 + k for k in (1, 2, 3)] + [j * 5 + 4 for j in range(K - 1, -1, -1)]; b0 = len(P)
    P = F(P + [P[j] for j in B] + [S[j] for j in B]); T_ = np.r_[T_, F(T_)[B], F(T_)[B]]; k = len(B)
    for j in range(k - 1): a, b = b0 + j, b0 + j + 1; I += [(a, b, b + k), (a, b + k, a + k)]
    I = np.array(I); g = normales(P, I)
    if g[7] @ n < 0: I = I[:, ::-1]; g = -g
    c = ramp(col, T_) * np.r_[np.tile([.9, 1, 1.07, 1, .9], K), np.full(2 * k, .8)][:, None]
    m.add(os, P, g, I, c if glow else c * (.92 + .1 * g[:, 2:3]), glow)
def disque(rx, rz, k=14): w = 2 * pi * np.arange(k) / k; return np.c_[np.cos(w) * rx, np.sin(w) * rz]
def fin(m, nom):
    d = {l: sum(len(x[3]) for x in m.parts if x[0] == l) for l in sorted({x[0] for x in m.parts})}
    print(nom, m.tris(), 'triangles', d); m.json(nom + '.json')
