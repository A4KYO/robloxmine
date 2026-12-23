"""Aides communes à elephant.py, aigle.py et dragon.py : tubes, plaques, plumes, yeux, dalles projetées."""
from forge import *
from math import sin, cos, pi, radians as R
# mèche sobre : même silhouette que « douce » avec moins de tranches
_p, _n, _i = sculta('''
def S(w, d) = [(0, -d), (0.5*w, -0.35*d), (w, 0.25*d), (0, 0.45*d), (-w, 0.25*d), (-0.5*w, -0.35*d)]
sobre = loft([(0, S(0.42,0.44)), (0.42, S(0.5,0.5)), (0.74, S(0.38,0.4)), (0.92, S(0.16,0.2)), (1, S(0.015,0.02))]) | smooth(85)
''')['sobre']
import forge as _F
_F._P['sobre'] = (_p, _n, _i); _f = unit(np.cross(_p[_i[:, 1]] - _p[_i[:, 0]], _p[_i[:, 2]] - _p[_i[:, 0]])); _F._M['sobre'] = (_p, _n, _i[(_f[:, 1] < .25) & (abs(_f[:, 2]) < .95)])
def normales(P, I):
    f = np.cross(P[I[:, 1]] - P[I[:, 0]], P[I[:, 2]] - P[I[:, 0]]); N = np.zeros_like(P)
    for k in range(3): np.add.at(N, I[:, k], f)
    return unit(N)
def volume(P, I): c = P.mean(0); return np.einsum('ij,ij->i', np.cross(P[I[:, 0]] - c, P[I[:, 1]] - c), P[I[:, 2]] - c).sum()
def pose(m, os, P, I, C, glow=0, vers=None):
    """ajoute un maillage : sens des faces trouvé par le volume (fermé) ou par `vers` (ouvert)"""
    P = np.asarray(P, float); I = np.asarray(I)
    a = np.linalg.norm(np.cross(P[I[:, 1]] - P[I[:, 0]], P[I[:, 2]] - P[I[:, 0]]), axis=1); I = I[a > 1e-10]
    s = volume(P, I) if vers is None else (normales(P, I) * vers).sum()
    if s < 0: I = I[:, ::-1]
    N = normales(P, I); C = C(P, N) if callable(C) else C; m.add(os, P, N, I, C, glow)
def spline(pts, M):
    p = np.array(pts, float); q = np.vstack([2 * p[0] - p[1], p, 2 * p[-1] - p[-2]]); o = []
    for u in np.linspace(0, len(p) - 1, M):
        k = min(int(u), len(p) - 2); t = u - k; a, b, c, d = q[k:k + 4]
        o.append(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    return np.array(o)
def grille(nu, nv, boucle=False):
    I = []
    for a in range(nu - 1):
        for b in range(nv if boucle else nv - 1):
            c = (b + 1) % nv; I += [(a * nv + b, a * nv + c, (a + 1) * nv + c), (a * nv + b, (a + 1) * nv + c, (a + 1) * nv + b)]
    return I
def tube(m, os, pts, ray, col, n=12, M=14, plat=1.0, ref=(1, 0, 0), rond=(1, 1), anneaux=0, amp=.0, glow=0, forme=None):
    """tube lisse le long d'une spline ; ray : rayons aux points ; plat : aplatissement perpendiculaire à ref ; col(t, a, P, N)"""
    C = spline(pts, M); t = np.linspace(0, 1, M); r = spline(np.array(ray, float)[:, None], M)[:, 0].clip(.0015)
    if anneaux: r = r * (1 + amp * (1 - 2 * ((t * anneaux) % 1)) * sm(t, .04, .12)[:, 0])
    T_ = unit(np.gradient(C, axis=0)); ref = V(*ref); rows = []; cc = []; rr = []; tt = []
    def bague(c, d, q, u): 
        x = unit(ref - d * (ref @ d)); y = np.cross(d, x); a = np.linspace(0, 2 * pi, n, endpoint=False)
        k = np.ones(n) if forme is None else forme(a); rows.append(c + np.outer(np.cos(a) * q * k, x) + np.outer(np.sin(a) * q * plat * k, y)); tt.append(np.full(n, u))
    for e in (.02, .55, .87) if rond[0] else (.02,): bague(C[0] - T_[0] * r[0] * (sin((1 - e) * pi / 2) * .8 if rond[0] else 0), T_[0], r[0] * sin(e * pi / 2) if rond[0] else r[0] * .02, 0)
    for k in range(M): bague(C[k], T_[k], r[k], t[k])
    if rond[1] == 'creux':
        for q, dz in ((.8, .3), (.55, .34), (.42, .05), (.02, -.2)): bague(C[-1] + T_[-1] * r[-1] * dz, T_[-1], r[-1] * q, 1 if q > .5 else 1.1)
    for e in () if rond[1] == 'creux' else (.87, .55, .02) if rond[1] else (.02,): bague(C[-1] + T_[-1] * r[-1] * (sin((1 - e) * pi / 2) * .8 if rond[1] else 0), T_[-1], r[-1] * sin(e * pi / 2) if rond[1] else r[-1] * .02, 1)
    P = np.vstack(rows); tt = np.concatenate(tt); A = np.tile(np.linspace(0, 2 * pi, n, endpoint=False), len(rows))
    pose(m, os, P, grille(len(rows), n, True), (lambda p, q: ramp(col, tt)) if isinstance(col, list) else (lambda p, q: col(tt, A, p, q)), glow)
def boucle(pts, N):
    """contour fermé lissé, N points répartis régulièrement"""
    p = np.array(pts, float); k = len(p); o = spline(np.vstack([p[-2:], p, p[:3]]), (k + 4) * 24 + 1)[48:48 + k * 24]
    d = np.r_[0, np.cumsum(np.linalg.norm(np.diff(np.vstack([o, o[:1]]), axis=0), axis=1))]; o = np.vstack([o, o[:1]])
    return np.stack([np.interp(np.linspace(0, d[-1], N, endpoint=False), d, o[:, j]) for j in range(o.shape[1])], 1)
def plaque(m, os, cont, centre, carte, ep, col, N=28, anneaux=(.35, .7, .9, 1), glow=0):
    """plaque fermée à bord arrondi : contour 2D, carte(uv, h) -> xyz, épaisseur ep ; col(r, face, uv) face=+1/-1"""
    c = np.array(centre, float); o = boucle(cont, N); UV, H, Rr, F = [c[None]], [ep / 2], [0.], [1.]
    for f in (1, -1):
        if f < 0: UV.append(c[None]); H.append(-ep / 2); Rr.append(0.); F.append(-1.)
        for r in anneaux:
            h = ep / 2 * (1 - max(0, (r - .7) / .3) ** 2) ** .5 * f if r < 1 else f * ep * .02
            UV.append(c + (o - c) * r); H.append(np.full(N, h)); Rr.append(np.full(N, r)); F.append(np.full(N, float(f)))
    uv = np.vstack(UV); h = np.concatenate([np.atleast_1d(x) for x in H]); r = np.concatenate([np.atleast_1d(x) for x in Rr]); f = np.concatenate([np.atleast_1d(x) for x in F])
    k = len(anneaux); D = 1 + k * N; I = []
    for d, s in ((0, 1), (D, -1)):
        J = [(d, d + 1 + (b + 1) % N, d + 1 + b) for b in range(N)] + [tuple(d + 1 + x for x in q) for q in grille(k, N, True)]; I += J if s > 0 else [q[::-1] for q in J]
    a, b = 1 + (k - 1) * N, D + 1 + (k - 1) * N
    for j in range(N): z = (j + 1) % N; I += [(a + j, b + j, b + z), (a + j, b + z, a + z)]
    pose(m, os, carte(uv, h), I, col(r, f, uv), glow)
_ST = [(0, .5), (.42, 1), (.74, .93), (.91, .56), (1, .03)]
def plume(m, os, carte, a, b, ang, L, W, h, col, ep=.02, roulis=.0, courbe=.0, st=_ST, deux=True, face=1, glow=0):
    """plume large à arête : racine (a, b), direction ang (rad) dans le plan ; carte(uv, h) -> xyz ; roulis : un bord passe au-dessus"""
    t = np.array([s[0] for s in st]); w = np.array([s[1] for s in st]) * W / 2; d = V(cos(ang), sin(ang)); p = V(-d[1], d[0]); k = len(t); biais = .16 * W * sm(t, .7, 1)[:, 0]
    for cote in (1, -1):
        for f in ((1, -1) if deux else (face,)):
            q = []; hh = []; cc = []
            for e in (0, 1): # arête, bord
                o = (courbe * L * t ** 2 + biais * -1 + e * cote * w)[:, None]; q.append(V(a, b) + np.outer(t * L, d) + o * p)
                hh.append(h + f * ep * (.5 if e == 0 else .06) * (1 - .75 * t) + roulis * e * cote * w); cc.append(ramp(col, t) * ((1.08 if e == 0 else .93) if cote > 0 else (1.0 if e == 0 else .84)))
            P = carte(np.vstack(q), np.concatenate(hh)); I = np.array(grille(2, k)); z = carte(np.vstack(q), np.concatenate(hh) + f * .01) - P
            pose(m, os, P, I, np.vstack(cc), glow, vers=z)
def dalle(m, os, coque, centre, dirs, nu, nv, haut, col, glow=0):
    """dalle posée sur une coque : dirs(u, v) -> (origine, direction) vers l'extérieur ; haut(u, v) -> relief"""
    P = []; N = []
    for u in np.linspace(0, 1, nu):
        for v in np.linspace(0, 1, nv):
            c, d = dirs(u, v); q, n = m.out(coque, c, d); P.append(q + n * 0 + unit(V(*d)) * haut(u, v)); N.append(n)
    U = np.repeat(np.linspace(0, 1, nu), nv); W = np.tile(np.linspace(0, 1, nv), nu)
    pose(m, os, np.array(P), grille(nu, nv), col(U, W), glow, vers=np.array(N))
def oeil(m, os, coque, s, x, z, taille, iris, orb, arc, d=(.92, .42, .36), arcade=1.0, dz=.022, recul=1.0):
    """œil validé du renard : orbite, iris lumineux, éclat, arcade sculptée"""
    k = taille; d = V(s * d[0], d[1], d[2]); p, n = m.hit(coque, (s * x, -2, z), (0, 1, 0)); st = p - unit(d - n * (d @ n)) * .075 * k
    m.meche(os, st - n * .004, d, n, .168 * k, .098 * k, .03 * k, orb, 0, 'douce', .08 * s)
    m.meche(os, st + unit(d) * .026 * k + n * .006 * k, d, n, .118 * k, .06 * k, .028 * k, iris, 0, 'large', .08 * s, glow=1)
    m.meche(os, st + unit(d) * .046 * k + n * .0165 * k, d, n, .05 * k, .028 * k, .014 * k, [(255, 255, 255), (255, 255, 235)], 0, 'douce', glow=1)
    if arcade:
        q, nb = m.hit(coque, (s * (x - .062 * k), -2, z + dz * k), (0, 1, 0)); e_ = d - nb * (d @ nb) * .8; m.meche(os, q - nb * .012, unit(e_) + V(0, .1, .1), nb + V(0, -.1, .35), .2 * k * arcade, .06 * k, .07 * k, arc, .02, 'douce', .08 * s, dos=True)
def sourcil(m, os, coque, s, pts, ray, col, plat=.7, enf=.25, n=7, M=6):
    """arcade massive couchée sur la peau : pts (x, z) vus de face, ray rayons"""
    P = []
    for (x, z), r in zip(pts, ray): p, q = m.hit(coque, (s * x, -2, z), (0, 1, 0)); P.append(p + q * r * (.5 - enf))
    tube(m, os, P, ray, col, n, M, plat, (0, .3, 1), rond=(1, 1))
def rangs(m, os, coque, centre, angles, L, W, E, col, incl=0., evase=.2, ecart=.06, enf=.014, forme='sobre', plie=0., dos=False):
    """rang de plumes couchées : chaque plume suit la pente de la coque"""
    for a in angles:
        p, n = m.out(coque, centre, (sin(a), -cos(a), incl)); d = V(sin(a) * evase, 0, -1); d = unit(d - n * (d @ n)) + n * ecart
        m.meche(os, p - n * enf, d, n, L, W, E, col, plie, forme, dos=dos)
def fin(m, nom):
    d = {}
    for x in m.parts: d[x[0]] = d.get(x[0], 0) + len(x[3])
    P = np.vstack([x[1] for x in m.parts]); print(nom, m.tris(), 'triangles', d, 'min', P.min(0).round(2), 'max', P.max(0).round(2)); m.json(nom + '.json')
