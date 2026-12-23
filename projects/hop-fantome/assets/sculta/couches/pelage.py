"""Aides pour souris, lapin, mouton et sanglier : lames souples posées sur la peau, yeux moulés sur le crâne, oreilles creuses."""
from forge import *
from math import sin, cos, pi, radians as R
def courbe(pts, k):
    """Catmull-Rom : k points régulièrement répartis"""
    p = np.array(pts, float); q = np.vstack([2 * p[0] - p[1], p, 2 * p[-1] - p[-2]]); o = []
    for u in np.linspace(0, len(p) - 1 - 1e-9, k * 6):
        j = int(u); f = u - j; a, b, c, d = q[j:j + 4]
        o.append(.5 * (2 * b + (c - a) * f + (2 * a - 5 * b + 4 * c - d) * f * f + (3 * b - a - 3 * c + d) * f ** 3))
    o = np.array(o); s = np.r_[0, np.cumsum(np.linalg.norm(np.diff(o, axis=0), axis=1))]
    return np.stack([np.interp(np.linspace(0, s[-1], k), s, o[:, j]) for j in range(o.shape[1])], 1)
def normales(p, i):
    f = np.cross(p[i[:, 1]] - p[i[:, 0]], p[i[:, 2]] - p[i[:, 0]]); n = np.zeros_like(p)
    for j in range(3): np.add.at(n, i[:, j], f)
    return unit(n)
FORMES = dict( # demi-largeur relative selon t
    feuille=lambda t: np.interp(t, [0, .04, .14, .4, .62, .8, .92, 1], [0, .42, .78, 1, .86, .54, .24, 0]),
    ronde=lambda t: (.8 + .2 * t) * np.sqrt(np.clip(1 - np.clip((t - .5) / .5, -1, 1) ** 4 * np.where(t < .5, .5, 1), 0, 1)),
    corne=lambda t: 1 - .93 * t ** 1.5, boule=lambda t: np.sqrt(np.clip(1 - (2 * t - 1) ** 2, 0, 1)))
def lame(m, os, P, N, W, E, col, forme='feuille', n=8, glow=0, arete=.12, ouvert=False, anneaux=0):
    """volume souple le long de P (k,3), face visible vers N ; W, E : demi-largeur et demi-épaisseur"""
    P = np.array(P, float); k = len(P); N = np.broadcast_to(np.array(N, float), P.shape); t = np.linspace(0, 1, k)
    if forme in ('ronde', 'boule', 'feuille'): # anneaux resserrés vers la pointe
        t2 = np.sin(t * pi / 2) ** .9 if forme != 'boule' else (1 - np.cos(t * pi)) / 2
        P = np.stack([np.interp(t2, t, P[:, j]) for j in range(3)], 1); N = np.stack([np.interp(t2, t, N[:, j]) for j in range(3)], 1); t = t2
    T = unit(np.gradient(P, axis=0)); y = unit(N - T * (N * T).sum(1)[:, None]); x = np.cross(T, y); w = FORMES[forme](t)
    a = np.linspace(0, 2 * pi, n, endpoint=False) + pi / 2
    e = E * np.sqrt(np.clip(w, 0, 1)) if forme != 'corne' else E * w
    if forme == 'boule': e = E * w
    if anneaux: v = 1 + .075 * (1 - t) ** .5 * np.cos(np.arange(k) * pi); w = w * v; e = e * v # bourrelets de corne
    p = (P[:, None] + x[:, None] * (W * w)[:, None, None] * np.cos(a)[None, :, None] + y[:, None] * e[:, None, None] * np.sin(a)[None, :, None]).reshape(-1, 3)
    p = np.vstack([p, P[0], P[-1]]); I = []
    for r in range(k - 1):
        for j in range(n):
            A, B_, C, D = r * n + j, r * n + (j + 1) % n, (r + 1) * n + j, (r + 1) * n + (j + 1) % n; I += [(A, B_, D), (A, D, C)]
    for j in range(n): I += [(k * n, (j + 1) % n, j), (k * n + 1, (k - 1) * n + j, (k - 1) * n + (j + 1) % n)]
    I = np.array(I); ar = np.linalg.norm(np.cross(p[I[:, 1]] - p[I[:, 0]], p[I[:, 2]] - p[I[:, 0]]), axis=1); I = I[ar > 1e-10]
    if ouvert: up = np.r_[np.tile(np.sin(a), k), -1, 1] > -.3; I = I[up[I].any(1)] # dessous enfoui dans la peau : retiré
    g = p.mean(0); q = p[I].mean(1); f = np.cross(p[I[:, 1]] - p[I[:, 0]], p[I[:, 2]] - p[I[:, 0]])
    r_ = np.minimum((I.min(1) // n), k - 1)
    if ((q - P[r_]) * f).sum() < 0: I = I[:, ::-1]
    h = np.r_[np.tile(np.sin(a), k), 0, 0]; tt = np.r_[np.repeat(t, n), 0, 1]
    m.add(os, p, normales(p, I), I, ramp(col, tt) * (1 + arete * h[:, None]), glow)
def coulee(m, os, coque, c, p0, d, L, W, E, col, k=6, enf=.3, leve=.0, tombe=(0, 0, 0), forme='feuille', n=8, **kw):
    """lame qui épouse la coque depuis p0 (projeté depuis c) dans la direction d ; leve : décollement de la pointe"""
    c = V(*c); p = V(*p0); d = unit(V(*d)); P, N = [], []
    for j in range(k):
        h = m.out(coque, c, p - c)
        if h is None: return
        q, nn = h; P.append(q); N.append(nn); d = unit(d - nn * (d @ nn) + V(*tombe) / k); p = q + d * L / (k - 1)
    t = np.linspace(0, 1, k)[:, None]; N = np.array(N); N[1:-1] = unit(N[:-2] + 2 * N[1:-1] + N[2:]); P = np.array(P); P[1:-1] = (P[:-2] + 2 * P[1:-1] + P[2:]) / 4
    lame(m, os, P + N * (E * (enf - 1.3 * (1 - t) ** 2.5) + leve * t ** 2), N, W, E, col, forme, n, **kw)
def oeil(m, coque, s, x, z, L, H, inc, iris, orbite=((44, 22, 48), (30, 14, 36)), os='head', vers=(.45, 1, 0), haut=.55, eclat=(-.12, .12), marge=.26):
    """œil moulé sur le crâne : orbite sombre, iris lumineux, éclat. L, H : longueur et hauteur ; inc : inclinaison ; haut : aplatissement de la paupière"""
    d = unit(V(-s * vers[0], vers[1], vers[2])); u = unit(np.cross(d, V(0, 0, 1))) * 1.0; u = u if u[0] * s > 0 else -u; w = np.cross(u, d); w = w if w[2] > 0 else -w
    g = V(0, 0, 0); h0 = m.hit(coque, (s * x, -2, z), (0, 1, 0)); g = h0[0]; nm = h0[1]
    a = np.linspace(0, 2 * pi, 20, endpoint=False)
    U = np.cos(a); Vv = np.sin(a); Vv = np.where(Vv > 0, Vv * haut * (1 - .25 * U), Vv * (.95 + .25 * U)) * (1 - .42 * abs(U) ** 3); ci, si = cos(inc), sin(inc)
    def couche(k, du, dv, off, col, glow, bord):
        rg = [(1.0, 0), (.96, 1), (.62, 1), (0, 1)]; P = []
        for r, f in rg:
            for j in range(len(a) if r else 1):
                U_ = U[j] * L / 2 * k * r + du * L; V_ = Vv[j] * H / 2 * k * r + dv * H
                if k > 1: U_ = U[j] * (L / 2 + marge * H * .55) * r; V_ = Vv[j] * (H / 2 + marge * H * .8) * r
                q = g + u * (U_ * ci - V_ * si) + w * (U_ * si + V_ * ci); h = m.hit(coque, q - d * 1.0, d); P.append((h[0] if h else q) + (h[1] if h else nm) * (off if f else -.004))
        P = np.array(P); n = len(a); I = []
        for r in range(2):
            for j in range(n): A, B_, C, D = r * n + j, r * n + (j + 1) % n, (r + 1) * n + j, (r + 1) * n + (j + 1) % n; I += [(A, B_, D), (A, D, C)]
        for j in range(n): I.append((2 * n + j, 2 * n + (j + 1) % n, 3 * n))
        I = np.array(I); N = normales(P, I)
        if (N @ d).sum() > 0: I = I[:, ::-1]; N = -N
        t = np.r_[np.repeat([1, 1, .5], n), 0]; m.add(os, P, N, I, ramp(col, t), glow)
    couche(1.3, 0, 0, .004, orbite, 0, 1); couche(1, 0, 0, .009, iris, 1, 0); couche(.36, *eclat, .0125, [(255, 255, 255)] * 2, 1, 0)
def arcade(m, coque, pts, W, E, col, os='head', k=9, sort=.35, n=8, arete=.12):
    """sourcil sculpté : suit la peau par projection de face ; pts = (x, z)"""
    P, N = [], []
    for x, z in courbe([(*p,) for p in pts], k):
        h = m.hit(coque, (x, -2, z), (0, 1, 0))
        if h is None: continue
        P.append(h[0] + h[1] * E * sort); N.append(h[1])
    lame(m, os, P, unit(np.array(N) + V(0, 0, .25)), W, E, col, 'feuille', n, arete=arete)
def rotm(rx, ry, rz):
    a, b, c = R(rx), R(ry), R(rz)
    return V([cos(c), -sin(c), 0], [sin(c), cos(c), 0], [0, 0, 1]) @ V([cos(b), 0, sin(b)], [0, 1, 0], [-sin(b), 0, cos(b)]) @ V([1, 0, 0], [0, cos(a), -sin(a)], [0, sin(a), cos(a)])
def fin(m, nom):
    o = {l: sum(len(x[3]) for x in m.parts if x[0] == l) for l in sorted({x[0] for x in m.parts})}; print(nom, m.tris(), 'triangles', o); m.json(nom + '.json')
def oreille(m, os, pts, N, larg, dos, creux, col, rose, k=11, ourlet=.8, glow=0):
    """oreille creuse le long de pts (racine -> pointe), pavillon tourné vers N ; larg(t) demi-largeur, dos/creux épaisseurs relatives à la largeur ; col(p) et rose(t, u) couleurs"""
    t = (1 - np.cos(np.linspace(0, pi, k))) / 2; t = .35 * np.linspace(0, 1, k) + .65 * t; C = courbe(pts, 40); P = np.stack([np.interp(t, np.linspace(0, 1, 40), C[:, j]) for j in range(3)], 1)
    T = unit(np.gradient(P, axis=0)); N = np.broadcast_to(np.array(N, float), P.shape); y = unit(N - T * (N * T).sum(1)[:, None]); x = np.cross(T, y); w = np.array([larg(u) for u in t]); E = w.max()
    a = np.linspace(0, pi, 8); ext = [(ourlet, .10)] + [(cos(b), -dos * sin(b)) for b in a] + [(-ourlet, .10)]
    f = [ourlet, .6, .36, .12, -.12, -.36, -.6, -ourlet]; inn = [(u, .10 - (creux + .1) * (1 - (u / ourlet) ** 2)) for u in f][::-1]
    def nappe(S, c, inverse):
        n = len(S); p = np.concatenate([P + x * (w * s[0])[:, None] + y * (np.minimum(w, E) * s[1])[:, None] for s in S]).reshape(n, k, 3); I = []
        for i in range(n - 1):
            for j in range(k - 1): A, B_, C_, D = i * k + j, i * k + j + 1, (i + 1) * k + j, (i + 1) * k + j + 1; I += [(A, B_, D), (A, D, C_)]
        I = np.array(I); p = p.reshape(-1, 3); ar = np.linalg.norm(np.cross(p[I[:, 1]] - p[I[:, 0]], p[I[:, 2]] - p[I[:, 0]]), axis=1); I = I[ar > 1e-10]; nn = normales(p, I)
        ref = np.concatenate([np.broadcast_to(x * s[0] + y * s[1], P.shape) for s in S]) if not inverse else np.tile(y, (n, 1))
        if (nn * ref).sum() < 0: I = I[:, ::-1]; nn = -nn
        m.add(os, p, nn, I, c(p, nn, np.tile(t, n), np.repeat([s[0] for s in S], k)), glow)
    nappe(ext, lambda p, n, t, u: col(p, n), False); nappe(inn, lambda p, n, t, u: rose(t, u / ourlet), True)
