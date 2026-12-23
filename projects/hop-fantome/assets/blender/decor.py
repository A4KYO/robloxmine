"""Décor de Hop Fantôme : manoir, autel, arche, objets des zones, collines, habillage, volcan, nuage.

Repère de lib.py : 1 unité = 1 stud, Z en haut, façade -Y, origine au sol au centre ; os unique "body".
Collines : la falaise regarde +X Blender (= -X Roblox). Posée telle quelle du côté +X du couloir,
tournée d'un demi-tour du côté -X. Les deux bouts (Y = ±17) ont le même profil : a et b s'enchaînent.

Aperçus :  python3 assets/blender/decor.py [feuille ...]   (manoir, objets, zones, sol, fond)
"""
import math, os, sys

import bpy  # avant bmesh
import bmesh
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import lib as L

V = Vector
PI = math.pi

# Préfixe d_ : aucun risque de collision avec les matières des animaux. sol / sol_clair : recolorées par zone.
MATIERES = {
    "sol": ((92, 150, 92), "SmoothPlastic"), "sol_clair": ((150, 222, 100), "Grass"),
    "d_mur": ((132, 108, 190), "SmoothPlastic"), "d_mur_fonce": ((92, 72, 142), "SmoothPlastic"),
    "d_toit": ((70, 44, 112), "SmoothPlastic"), "d_toit_clair": ((124, 80, 178), "SmoothPlastic"),
    "d_bois": ((132, 82, 66), "Wood"), "d_bois_fonce": ((86, 52, 58), "Wood"), "d_porte": ((168, 74, 92), "Wood"),
    "d_pierre": ((170, 164, 202), "Slate"), "d_pierre_fonce": ((112, 102, 150), "Slate"),
    "d_lueur": ((255, 202, 84), "Neon"), "d_menthe": ((126, 255, 214), "Neon"),
    "d_blanc": ((244, 247, 255), "SmoothPlastic"), "d_noir": ((34, 24, 54), "SmoothPlastic"),
    "d_rose": ((255, 128, 176), "SmoothPlastic"), "d_or": ((255, 198, 56), "Metal"),
    "d_metal": ((66, 56, 92), "Metal"), "d_orange": ((255, 134, 30), "SmoothPlastic"),
    "d_rouge": ((232, 62, 74), "SmoothPlastic"), "d_jaune": ((255, 222, 70), "SmoothPlastic"),
    "d_feuille": ((112, 204, 82), "Grass"), "d_feuille_claire": ((176, 236, 104), "Grass"),
    "d_sapin": ((38, 126, 92), "Grass"), "d_sapin_clair": ((74, 172, 112), "Grass"),
    "d_palme": ((30, 168, 108), "Grass"), "d_liane": ((134, 190, 60), "Grass"),
    "d_tronc": ((146, 98, 66), "Wood"),
    "d_glace": ((132, 208, 255), "Ice"), "d_glace_claire": ((204, 240, 255), "Ice"), "d_neige": ((244, 250, 255), "Snow"),
    "d_roche": ((208, 138, 86), "Sandstone"), "d_roche_claire": ((236, 176, 108), "Sandstone"),
    "d_sec": ((198, 190, 72), "Grass"), "d_os": ((248, 236, 208), "SmoothPlastic"),
    "d_cactus": ((76, 178, 104), "SmoothPlastic"),
    "d_basalte": ((72, 56, 80), "Basalt"), "d_basalte_clair": ((112, 86, 112), "Basalt"),
    "d_lave": ((255, 108, 24), "Neon"), "d_lave_coeur": ((255, 204, 50), "Neon"),
    "d_fumee": ((176, 164, 190), "SmoothPlastic"), "d_nuage": ((250, 246, 255), "SmoothPlastic"),
}
L.materials(MATIERES)

NOMS = ["manoir", "autel", "arche", "lampadaire", "cloture", "tombe", "citrouille",
        "arbre_prairie", "arbre_foret", "arbre_jungle", "glace", "rocher_savane", "pic_volcan",
        "colline_a", "colline_b", "fleurs", "herbe", "champignons", "buisson", "neige_tas", "igloo",
        "squelette_cotes", "cactus", "lave_flaque", "rocher_fume", "volcan", "nuage"]


# ------------------------------------------------------------------ aides
def open_model(name):
    L.model(name, {"body": (0, 0, 0)})


def E(bm, mat, smooth=True, angle=50):
    L.emit(bm, "body", mat, smooth, angle)


def box(mat, pos, size, rot=(0, 0, 0), bevel=0.2, seg=1):
    E(L.box(pos, size, rot, bevel, seg), mat)


def ball(mat, pos, size, sub=2, rot=(0, 0, 0)):
    E(L.ball(pos, size, sub, rot), mat)


def tube(mat, pts, radii, n=8, steps=3, flat=1.0, smooth=True):
    E(L.tube(pts, radii, n, steps, flat), mat, smooth, 60)


def lathe(mat, profile, n=16, pos=(0, 0, 0), rot=(0, 0, 0), angle=45, **kw):
    E(L.lathe(profile, n, pos, rot, **kw), mat, True, angle)


def loft(rings, mat, angle=45, cap=True):
    """Coque fermée à partir d'anneaux de points de même longueur (bouts bouchés)."""
    bm = bmesh.new()
    vs = [[bm.verts.new(p) for p in r] for r in rings]
    n = len(vs[0])
    for a, b in zip(vs, vs[1:]):
        for k in range(n):
            bm.faces.new((a[k], a[(k + 1) % n], b[(k + 1) % n], b[k]))
    if cap:
        ends = [bm.faces.new(vs[0][::-1]), bm.faces.new(vs[-1])]
        bm.normal_update()
        bmesh.ops.triangulate(bm, faces=ends, ngon_method="EAR_CLIP")
    E(bm, mat, True, angle)


def block(mat, bottom, top, bevel=0.35):
    """Hexaèdre de travers : 4 coins du bas puis du haut, dans le même ordre."""
    bm = bmesh.new()
    a = [bm.verts.new(p) for p in bottom]
    b = [bm.verts.new(p) for p in top]
    bm.faces.new(a[::-1]); bm.faces.new(b)
    for i in range(4):
        j = (i + 1) % 4
        bm.faces.new((a[i], a[j], b[j], b[i]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bmesh.ops.bevel(bm, geom=list(bm.edges), offset=bevel, segments=2, affect="EDGES", profile=0.5, clamp_overlap=True)
    E(bm, mat)


def rect(x0, x1, y0, y1, z):
    return [(x0, y0, z), (x1, y0, z), (x1, y1, z), (x0, y1, z)]


def arch_pts(x, z, w, h, y, n=8):
    """Contour d'une ouverture en plein cintre, base en z, dans le plan y."""
    r = w / 2
    pts = [(x - r, y, z), (x + r, y, z)]
    pts += [(x + r * math.cos(PI * i / n), y, z + h - r + r * math.sin(PI * i / n)) for i in range(n + 1)]
    return pts


def panel(mat, pts, y0, y1, bevel=0.12):
    """Plaque verticale entre y0 (devant) et y1 (derrière) à partir d'un contour en x, z."""
    E(L.slab([(p[0], (y0 + y1) / 2, p[2]) for p in pts], abs(y1 - y0), (0, 1, 0), bevel), mat, True, 40)


def window(x, z, w, h, y, frame="d_bois_fonce", sill=True, mullions=True):
    """Fenêtre chaude en ogive, façade à la profondeur y (vers -Y)."""
    panel(frame, arch_pts(x, z - 0.45, w + 1.0, h + 0.95, y, 6), y - 0.35, y + 0.6, 0)
    panel("d_lueur", arch_pts(x, z, w, h, y, 6), y - 0.5, y + 0.3, 0)
    if mullions:
        box(frame, (x, y - 0.52, z + h / 2), (0.28, 0.18, h - 0.1), bevel=0)
        box(frame, (x, y - 0.52, z + h - w / 2), (w - 0.05, 0.18, 0.28), bevel=0)
    if sill:
        box("d_pierre", (x, y - 0.45, z - 0.55), (w + 1.5, 0.9, 0.5), bevel=0.18)


def cute_ghost(x, y, z, s, mat="d_blanc"):
    """Petit fantôme : base ondulée en z, hauteur 2.4*s, regard vers -Y."""
    lathe(mat, [(0.95 * s, 0), (0.82 * s, 0.45 * s), (0.85 * s, 1.2 * s), (0.72 * s, 1.85 * s), (0.42 * s, 2.25 * s),
                (0, 2.4 * s)], 16, (x, y, z), wave=0.2, lobes=5, sy=0.8)
    for side in (-1, 1):
        ball("d_noir", (x + side * 0.3 * s, y - 0.66 * s, z + 1.55 * s), (0.3 * s, 0.2 * s, 0.42 * s), 1)
        ball("d_blanc", (x + side * 0.3 * s - 0.05 * s, y - 0.77 * s, z + 1.65 * s), (0.1 * s,) * 3, 1)
        ball("d_rose", (x + side * 0.52 * s, y - 0.62 * s, z + 1.2 * s), (0.3 * s, 0.14 * s, 0.18 * s), 1)
    ball("d_noir", (x, y - 0.71 * s, z + 1.12 * s), (0.22 * s, 0.14 * s, 0.26 * s), 1)


def puffs(mat, spots, voxel, tris, floor=None, smooth=3):
    """Amas de boules soudées : (x, y, z, dx, dy, dz)."""
    bm = L.merged([L.ball(s[:3], s[3:], 3) for s in spots], voxel, tris, smooth, floor=floor)
    E(bm, mat, True, 70)


def stone(mat, pos, size, rot=(0, 0, 0), bevel=0.2, floor=0.0, smooth=False):
    bm = L.rock(pos, size, rot, jit=0.12, bevel=bevel, bulge=0.2)
    if floor is not None:
        for v in bm.verts:
            v.co.z = max(v.co.z, floor)
    bmesh.ops.dissolve_degenerate(bm, edges=bm.edges, dist=0.02)
    E(bm, mat, smooth, 50)


# ------------------------------------------------------------------ manoir
def hat(x, y, z, r, tip_dx, tip_dy, top, mat="d_toit", band="d_toit_clair", n=12):
    """Chapeau pointu tordu : large bord retroussé, cône qui plie."""
    lathe(mat, [(r * 0.75, -0.3), (r, -0.15), (r * 1.02, 0.35), (r * 0.8, 0.75), (0, 0.9)], n, (x, y, z), wave=0.04, lobes=6)
    h = top - z
    pts = [(x, y, z + 0.6), (x - tip_dx * 0.08, y, z + h * 0.42), (x + tip_dx * 0.18, y + tip_dy * 0.3, z + h * 0.74),
           (x + tip_dx * 0.65, y + tip_dy * 0.7, z + h * 0.93), (x + tip_dx, y + tip_dy, z + h * 0.87)]
    tube(mat, pts, [r * 0.74, r * 0.45, r * 0.23, r * 0.13, 0.12], n, 3)
    E(L.ring(r * 0.62, r * 0.1, (x - tip_dx * 0.01, y, z + h * 0.14), (0, 3 if tip_dx > 0 else -3, 0), n, 6), band)
    ball("d_lueur", (x + tip_dx * 1.02, y + tip_dy, z + h * 0.84), (r * 0.22,) * 3, 1)


def manoir():
    open_model("manoir")
    # socle de pierre
    box("d_pierre_fonce", (0, 1.2, 1.0), (47, 13.0, 2.0), bevel=0.4)
    # corps de travers
    block("d_mur", rect(-22.5, 22.5, -4.6, 7.4, 1.6), rect(-21.2, 22.0, -4.2, 7.0, 22.0), 0.5)
    box("d_mur_fonce", (0, 1.4, 12.2), (44.8, 12.6, 1.0), bevel=0.3)
    for x, lean in ((-21.3, -1.5), (-13.6, 2), (13.6, -2), (21.3, 1.5)):  # colombages
        box("d_mur_fonce", (x, -4.55, 7.0), (0.8, 0.8, 10.4), (0, lean, 0), 0.2)
    # toit à faîte creux, de travers
    def roof_ring(x):
        t = x / 25.0
        ridge = 28.6 + 1.6 * t * t - 0.5 * t
        eave = 21.0 + 0.8 * t * t
        return [(x, -6.4, eave), (x, -6.4, eave + 0.8), (x, -2.0, eave + 0.55 * (ridge - eave)), (x, 1.4, ridge),
                (x, 5.0, eave + 0.55 * (ridge - eave)), (x, 7.9, eave + 0.8), (x, 7.9, eave), (x, 1.4, eave + 0.3)]
    loft([roof_ring(x) for x in (-23.6, -18, -12, -6, 0, 6, 12, 18, 23.6)], "d_toit")
    for frac, y in ((0.02, -6.35), (0.3, -3.95), (0.58, -1.7), (0.86, 0.35)):  # rangs de tuiles
        pts = []
        for i in range(9):
            x = -23.4 + 46.8 * i / 8
            r = roof_ring(x)
            a, b, c = V(r[1]), V(r[2]), V(r[3])
            p = a.lerp(b, frac / 0.55) if frac < 0.55 else b.lerp(c, (frac - 0.55) / 0.45)
            pts.append((x, p.y - 0.1, p.z + 0.05))
        tube("d_toit_clair", pts, [0.34, 0.34], 5, 1)
    tube("d_toit_clair", [(x, 1.4, roof_ring(x)[3][2] + 0.1) for x in (-23.6, -12, 0, 12, 23.6)], [0.6, 0.6], 6, 2)
    # cheminées penchées
    for x, z, lean in ((-16.5, 29.0, -9), (9.5, 29.4, 11)):
        box("d_mur_fonce", (x, 2.4, z - 0.4), (2.4, 2.4, 6.0), (0, lean, 0), 0.25)
        box("d_pierre", (x + math.sin(math.radians(lean)) * 3.1, 2.4, z + 2.7), (3.2, 3.2, 0.9), (0, lean, 0), 0.25)
    # lucarnes
    for x, lean in ((-13.0, -4), (13.0, 5)):
        block("d_mur", rect(x - 2.8, x + 2.8, -5.3, -1.0, 21.8), rect(x - 2.5 + lean * 0.05, x + 2.5 + lean * 0.05, -5.3, 0.4, 26.0), 0.25)
        window(x, 22.6, 2.4, 3.2, -5.4, sill=False)
        hat(x, -3.2, 26.1, 3.4, lean * 0.45, 0, 32.5, n=10)
    # tour centrale à horloge lunaire
    block("d_mur", rect(-6.6, 6.6, -5.4, 3.0, 20.0), rect(-5.5, 6.3, -5.2, 2.8, 31.0), 0.45)
    box("d_mur_fonce", (0.1, -1.2, 22.4), (14.0, 9.4, 0.9), bevel=0.3)
    E(L.ring(2.75, 0.5, (0.2, -5.45, 26.6), (90, 0, 0), 20, 6), "d_bois_fonce")
    E(L.slab([(0.2 + 2.6 * math.cos(2 * PI * i / 20), -5.4, 26.6 + 2.6 * math.sin(2 * PI * i / 20)) for i in range(20)], 0.6), "d_lueur")
    for a, ln in ((90, 1.9), (10, 1.35)):
        c, s = math.cos(math.radians(a)), math.sin(math.radians(a))
        tube("d_noir", [(0.2, -5.85, 26.6), (0.2 + c * ln, -5.85, 26.6 + s * ln)], [0.2, 0.1], 6, 1)
    ball("d_noir", (0.2, -5.85, 26.6), (0.55, 0.4, 0.55), 1)
    hat(0.3, -1.2, 31.1, 7.0, 4.2, -0.5, 40.0, n=14)
    # tours latérales
    for s in (-1, 1):
        cx, cy = s * 28.0, -1.6
        lathe("d_pierre_fonce", [(6.0, 0), (6.2, 0.4), (6.1, 2.0), (5.7, 2.5), (0, 2.5)], 14, (cx, cy, 0))
        rings = []
        for z, r, dx in ((2.0, 5.5, 0), (9, 4.9, -0.35), (16, 4.7, 0.05), (23, 5.0, 0.4), (27.6, 5.5, 0.5)):
            rings.append([(cx + s * dx + r * math.cos(2 * PI * k / 16), cy + r * math.sin(2 * PI * k / 16), z) for k in range(16)])
        loft(rings, "d_mur", 40)
        E(L.ring(5.0, 0.45, (cx - s * 0.15, cy, 13.0), (0, s * 2, 0), 16, 5), "d_mur_fonce")
        hat(cx + s * 0.5, cy, 27.8, 5.9, s * 3.6, 0, 39.5 if s < 0 else 38.0)
        window(cx - s * 0.3, 5.0, 2.8, 4.6, cy - 5.05)
        window(cx + s * 0.25, 18.0, 2.8, 4.8, cy - 4.9)
    # fenêtres de la façade
    for x in (-17.4, -10.4, 10.4, 17.4):
        window(x, 4.4, 3.6, 5.4, -4.65)
    for x in (-17.2, -9.6, 9.6, 17.2):
        window(x, 14.6, 3.0, 4.6, -4.5, mullions=x != 9.6)
    cute_ghost(9.6, -4.95, 14.8, 1.25)  # un curieux à la fenêtre
    window(0.0, 16.2, 4.6, 5.0, -4.55)
    # porche : marches, poteaux tordus, auvent
    box("d_pierre", (0, -6.2, 0.5), (16.0, 3.6, 1.0), bevel=0.25)
    box("d_pierre", (0, -5.7, 1.25), (13.0, 2.6, 0.8), bevel=0.22)
    for s in (-1, 1):
        tube("d_bois", [(s * 6.6, -7.0, 1.0), (s * 6.2, -7.0, 4.5), (s * 6.8, -7.0, 8.5), (s * 6.5, -7.0, 12.3)], [0.65, 0.48, 0.5, 0.7], 8, 2)
        box("d_pierre_fonce", (s * 6.6, -7.0, 1.4), (1.8, 1.8, 0.9), bevel=0.25)
    loft([[(x, -8.0, 11.7 + d), (x, -8.0, 12.5 + d), (x, -4.0, 15.4), (x, -4.0, 14.4)]
          for x, d in ((-8.6, 0.6), (-4.3, -0.05), (0, -0.2), (4.3, -0.05), (8.6, 0.6))], "d_toit")
    for i in range(9):  # festons
        x = -8.0 + i * 2.0
        ball("d_toit_clair", (x, -7.85, 11.75 + 0.6 * (x / 8.6) ** 2), (1.7, 0.5, 1.2), 1)
    # porte et heurtoir fantôme
    panel("d_pierre", arch_pts(0, 1.4, 9.4, 11.0, -4.7, 10), -5.25, -4.2, 0.25)
    panel("d_porte", arch_pts(0, 1.6, 7.8, 10.0, -4.7, 10), -5.45, -4.6, 0.12)
    for x in (-1.95, 0, 1.95):
        box("d_bois_fonce", (x, -5.47, 5.6), (0.14, 0.1, 7.6), bevel=0.03, seg=1)
    for z in (3.4, 8.6):
        box("d_metal", (0, -5.5, z), (7.6, 0.2, 0.55), bevel=0.08, seg=1)
    cute_ghost(0, -5.9, 5.9, 1.15)
    E(L.ring(0.85, 0.2, (0, -6.55, 5.6), (80, 0, 0), 16, 6), "d_or")
    ball("d_or", (2.8, -5.7, 5.2), (0.75, 0.6, 0.75), 2)
    # lanternes du porche
    for s in (-1, 1):
        box("d_lueur", (s * 5.4, -5.0, 8.0), (1.0, 0.9, 1.4), bevel=0.25)
        lathe("d_metal", [(0.95, 0), (0, 0.8)], 8, (s * 5.4, -5.0, 8.75))


# ------------------------------------------------------------------ devant le manoir
def autel():
    open_model("autel")
    lathe("d_pierre_fonce", [(8.0, 0), (7.95, 0.14), (7.7, 0.26), (0, 0.26)], 40, angle=35)
    for k in range(10):  # dalles
        a = 2 * PI * k / 10
        box("d_pierre", (6.45 * math.cos(a), 6.45 * math.sin(a), 0.24), (2.0, 3.5, 0.3), (0, 0, math.degrees(a)), 0.12)
    lathe("d_toit", [(5.4, 0), (5.4, 0.3), (5.2, 0.36), (0, 0.36)], 40, angle=35)
    for R, r in ((4.8, 0.2), (3.4, 0.13)):
        E(L.ring(R, r, (0, 0, 0.36), n=40, m=6), "d_menthe")
    for k in range(8):  # croissants et points
        a = 2 * PI * (k + 0.5) / 8
        c, s = math.cos(a), math.sin(a)
        ball("d_menthe", (4.1 * c, 4.1 * s, 0.37), (0.55, 0.55, 0.2), 1)
        tube("d_menthe", [(5.0 * c, 5.0 * s, 0.38), (5.45 * c, 5.45 * s, 0.38)], [0.12, 0.08], 6, 1)
    # grande rune : un fantôme (tête vers +Y)
    ghost = [(-1.9, -2.2), (-1.25, -1.6), (-0.62, -2.35), (0, -1.65), (0.62, -2.35), (1.25, -1.6), (1.9, -2.2),
             (1.95, 0.6), (1.6, 1.8), (0.9, 2.5), (0, 2.75), (-0.9, 2.5), (-1.6, 1.8), (-1.95, 0.6)]
    E(L.slab([(x, y, 0.4) for x, y in ghost], 0.18, (0, 0, 1), 0.05), "d_menthe", True, 40)
    for x in (-0.7, 0.7):
        ball("d_noir", (x, 0.7, 0.48), (0.65, 0.95, 0.16), 2)
    ball("d_noir", (0, -0.45, 0.48), (0.6, 0.5, 0.16), 2)


def pumpkin_body(x, y, z, r, lobes=10, n=40):
    rings = []
    for f, zz in ((0.42, 0.0), (0.74, 0.1), (0.95, 0.34), (1.0, 0.62), (0.94, 0.92), (0.74, 1.2), (0.42, 1.34), (0.16, 1.28)):
        ring = []
        for k in range(n):
            a = 2 * PI * k / n
            rr = r * f * (0.9 + 0.1 * abs(math.sin(lobes * a / 2 + 0.6)) ** 0.5)
            ring.append((x + rr * math.cos(a), y + rr * math.sin(a), z + zz * r))
        rings.append(ring)
    bm_name = "d_orange"
    loft(rings, bm_name, 45)


def jack(x, y, z, r, face=True):
    pumpkin_body(x, y, z, r, n=40 if face else 30)
    tube("d_bois", [(x, y, z + 1.22 * r), (x + 0.08 * r, y, z + 1.55 * r), (x + 0.34 * r, y, z + 1.72 * r)],
         [0.18 * r, 0.13 * r, 0.11 * r], 7, 3, smooth=False)
    if not face:
        return
    tree = L.surface(L.ball((x, y, z + 0.66 * r), (1.93 * r, 1.93 * r, 1.45 * r), 4))
    c = (x, y - r, z + 0.66 * r)
    def mark(pts):
        L.decal(tree, c, [(px * r, pz * r) for px, pz in pts], "body", "d_lueur", th=0.05 * r, sink=0.12 * r, rings=3)
    for s in (-1, 1):
        mark([(s * 0.2, 0.08), (s * 0.58, 0.12), (s * 0.36, 0.44)])
    mark([(-0.6, -0.12), (-0.34, -0.2), (-0.22, -0.1), (-0.1, -0.22), (0.1, -0.22), (0.22, -0.1), (0.34, -0.2),
          (0.6, -0.12), (0.4, -0.4), (0.16, -0.5), (0.06, -0.4), (-0.06, -0.4), (-0.16, -0.5), (-0.4, -0.4)])
    mark([(-0.07, -0.02), (0.07, -0.02), (0, 0.1)])


def citrouille():
    open_model("citrouille")
    jack(0, 0, 0, 2.6)
    for x, y, rz, s in ((-2.3, -0.9, 30, 1), (2.4, -0.5, -40, 0.8)):  # feuilles
        E(L.ball((x, y, 0.16), (2.0 * s, 1.1 * s, 0.32 * s), 2, (0, 0, rz)), "d_feuille")
    tube("d_liane", [(0.3, 0, 3.3), (-0.6, -0.1, 3.9), (-1.2, 0, 3.6), (-0.9, 0, 3.25)], [0.13, 0.1, 0.08, 0.05], 6, 4)


def arche():
    open_model("arche")
    box("d_bois", (0, 0, 23.0), (58.0, 1.9, 6.0), bevel=0.25)           # face plane pour le nom de la zone
    box("d_bois_fonce", (0, 0, 26.35), (60.4, 2.5, 0.75), bevel=0.3)
    for s in (-1, 1):
        x = s * 30.0
        stone("d_pierre_fonce", (x, 0, 1.0), (3.3, 3.3, 2.4), (0, 0, 8 * s), 0.18)
        box("d_pierre", (x, 0, 2.5), (3.2, 3.2, 0.7), bevel=0.25)
        tube("d_bois_fonce", [(x, 0, 2.4), (x + s * 0.3, 0, 9), (x - s * 0.15, 0, 17), (x, 0, 27.4)], [1.4, 1.15, 1.2, 1.35], 12, 4)
        for z in (5.0, 20.0, 26.0):
            E(L.ring(1.3, 0.28, (x + s * (0.15 if z < 10 else 0), 0, z), n=14, m=6), "d_metal")
        box("d_metal", (x, 0, 27.9), (3.6, 3.6, 0.6), bevel=0.2)
        jack(x, 0, 28.2, 1.9)
        tube("d_liane", [(x - s * 1.2, -1.0, 27), (x + s * 1.3, -0.8, 22), (x - s * 0.6, -1.35, 17), (x + s * 1.2, -0.7, 12),
                         (x, -1.3, 7)], [0.22, 0.18, 0.2, 0.16, 0.05], 6, 5)
    # fantôme et chauves-souris au sommet
    cute_ghost(0, 0, 26.7, 1.9)
    for s in (-1, 1):
        bx, bz = s * 8.0, 28.4
        ball("d_toit_clair", (bx, 0, bz), (1.7, 1.3, 1.6), 2)
        for e in (-1, 1):
            ball("d_lueur", (bx + e * 0.35, -0.65, bz + 0.15), (0.36, 0.2, 0.4), 1)
            lathe("d_toit_clair", [(0.34, 0), (0, 0.85)], 6, (bx + e * 0.45, 0, bz + 0.55), (0, e * 20, 0))
            wing = [(0.5, 0.1), (1.7, 1.0), (3.2, 0.8), (2.6, 0.25), (2.1, 0.0), (1.7, -0.5), (1.2, -0.15), (0.6, -0.55)]
            E(L.slab([(bx + e * px, 0, bz + pz) for px, pz in wing], 0.3, (0, 1, 0), 0.06), "d_toit", True, 40)
        tube("d_metal", [(bx, 0, 26.5), (bx, 0, 27.8)], [0.12], 6, 1)


def lampadaire():
    open_model("lampadaire")
    lathe("d_metal", [(1.3, 0), (1.25, 0.35), (0.7, 0.8), (0.42, 1.4), (0, 1.4)], 12)
    tube("d_metal", [(0, 0, 1.0), (0.14, 0, 3.6), (-0.1, 0, 6.2), (0, 0, 8.0)], [0.36, 0.27, 0.25, 0.3], 8, 4)
    E(L.ring(0.4, 0.16, (0.08, 0, 4.4), n=12, m=6), "d_or")
    for s in (-1, 1):
        tube("d_metal", [(0, 0, 6.3), (s * 0.9, 0, 6.7), (s * 1.4, 0, 7.5), (s * 1.0, 0, 8.0), (s * 0.7, 0, 7.6)], [0.14, 0.13, 0.11, 0.09, 0.07], 6, 4)
    lathe("d_metal", [(0.35, 7.8), (1.05, 8.1), (1.0, 8.35), (0, 8.35)], 8)
    lathe("d_lueur", [(0.85, 8.25), (1.2, 9.9), (0, 9.95)], 8, angle=30)
    for k in range(4):
        a = PI / 4 + k * PI / 2
        c, s = math.cos(a), math.sin(a)
        tube("d_metal", [(0.9 * c, 0.9 * s, 8.3), (1.24 * c, 1.24 * s, 9.95)], [0.11], 6, 1)
    lathe("d_toit", [(1.7, 9.85), (1.55, 10.15), (0.7, 10.7), (0.28, 11.3), (0, 11.4)], 12, wave=0.06, lobes=6)
    tube("d_toit", [(0, 0, 11.1), (0.25, 0, 11.75), (0.75, 0, 11.8)], [0.26, 0.15, 0.06], 7, 3)
    ball("d_or", (0.82, 0, 11.75), (0.35, 0.35, 0.35), 1)


def cloture():
    open_model("cloture")
    for z, dz in ((1.4, 0.12), (3.9, -0.1)):
        tube("d_metal", [(-8.0, 0.0, z), (-3, 0.0, z - dz), (3, 0.0, z + dz), (8.0, 0.0, z)], [0.19], 6, 4)
    heights = (4.3, 4.8, 4.4, 5.0, 4.6, 4.9, 4.35)
    for i, h in enumerate(heights):
        x = -6.0 + i * 2.0
        lean = (0.2, -0.15, 0.05, -0.2, 0.18, -0.05, 0.12)[i]
        tube("d_metal", [(x, 0, 0), (x + lean * 0.3, 0, h * 0.55), (x + lean, 0, h)], [0.23, 0.19, 0.17], 6, 2)
        lathe("d_toit_clair", [(0.12, 0), (0.42, 0.3), (0, 1.1)], 6, (x + lean, 0, h - 0.05), angle=30)
    for s in (-1, 1):
        x = s * 7.75
        box("d_pierre_fonce", (x, 0, 0.35), (1.5, 1.5, 0.7), bevel=0.2)
        box("d_pierre", (x, 0, 2.7), (1.1, 1.1, 4.4), bevel=0.22)
        box("d_pierre_fonce", (x, 0, 5.05), (1.5, 1.5, 0.45), bevel=0.18)
        jack(x, 0, 5.25, 0.62, face=False)
        E(L.ring(0.55, 0.11, (x - s * 1.4, 0, 2.6), (90, 0, 0), 14, 6), "d_metal")


def tombe():
    open_model("tombe")
    panel("d_pierre", arch_pts(0, 0.2, 3.9, 5.0, 0, 12), -0.55, 0.65, 0.22)
    panel("d_pierre_fonce", arch_pts(0, 0.9, 2.9, 3.8, 0, 10), -0.66, -0.3, 0.06)
    # visage endormi gravé
    for s in (-1, 1):
        tube("d_noir", [(s * 0.3, -0.72, 3.35), (s * 0.6, -0.74, 3.12), (s * 0.95, -0.72, 3.35)], [0.11], 6, 3)
        ball("d_rose", (s * 0.95, -0.66, 2.65), (0.55, 0.16, 0.32), 1)
    ball("d_noir", (0, -0.66, 2.45), (0.42, 0.18, 0.5), 2)
    puffs("d_feuille", [(-1.1, 0.0, 5.0, 1.4, 1.5, 0.8), (-0.3, -0.1, 5.2, 1.3, 1.6, 0.6), (-1.7, -0.1, 4.45, 0.8, 1.4, 1.0),
                        (0.45, -0.3, 5.15, 0.7, 0.9, 0.5)], 0.14, 420)
    puffs("d_bois_fonce", [(0, -1.5, 0.05, 3.4, 2.6, 1.1), (0.5, -2.0, 0.05, 2.0, 1.8, 0.9)], 0.2, 320, floor=0.0)
    for x, y, rz in ((-2.0, -0.8, 20), (2.1, -0.4, -30), (1.6, -1.8, 50)):
        for k, a in enumerate((-22, 0, 24)):
            lathe("d_feuille", [(0.17, 0), (0, 1.1 - abs(k - 1) * 0.3)], 5, (x + (k - 1) * 0.22, y, 0), (0, a, rz))


# ------------------------------------------------------------------ obstacles (r = 3, s = 1)
def trunk_face(z, y, s=1.0):
    for side in (-1, 1):
        ball("d_noir", (side * 0.38 * s, y, z), (0.48 * s, 0.3 * s, 0.66 * s), 2)
        ball("d_blanc", (side * 0.38 * s - 0.08, y - 0.16 * s, z + 0.14), (0.16 * s,) * 3, 1)
    ball("d_noir", (0, y, z - 0.7 * s), (0.4 * s, 0.25 * s, 0.34 * s), 2)


def arbre_prairie():
    open_model("arbre_prairie")
    tube("d_tronc", [(0, 0, 0.3), (0.2, 0, 2.6), (-0.1, 0, 5.0), (0, 0, 7.4)], [1.25, 0.95, 0.9, 0.7], 12, 3)
    for a in (20, 140, 265):
        c, s = math.cos(math.radians(a)), math.sin(math.radians(a))
        tube("d_tronc", [(0.6 * c, 0.6 * s, 1.0), (1.4 * c, 1.4 * s, 0.3), (2.0 * c, 2.0 * s, 0.14)], [0.6, 0.35, 0.14], 7, 2)
    trunk_face(3.2, -0.98)
    puffs("d_feuille", [(0, 0, 8.0, 6.0, 5.8, 4.8), (-2.1, 0.2, 7.2, 3.4, 3.4, 3.0), (2.2, -0.2, 7.5, 3.2, 3.4, 3.0),
                        (0.3, 1.6, 7.6, 3.6, 3.0, 3.2)], 0.28, 1700)
    puffs("d_feuille_claire", [(0.2, -0.1, 10.5, 4.2, 4.0, 3.2), (-1.4, -0.3, 10.0, 2.4, 2.4, 2.2), (1.5, 0.2, 10.2, 2.2, 2.4, 2.0)],
          0.22, 900)
    for x, y, z in ((-2.3, -1.7, 7.3), (1.4, -2.75, 7.0), (2.9, -1.2, 8.3), (-0.6, -2.85, 8.6), (0.9, -1.8, 10.4)):
        ball("d_rouge", (x, y, z), (0.8, 0.8, 0.85), 2)


def arbre_foret():
    open_model("arbre_foret")
    tube("d_tronc", [(0, 0, 0.3), (0.1, 0, 2.5), (0, 0, 5.5)], [1.15, 0.9, 0.7], 10, 3)
    trunk_face(2.4, -0.95, 0.85)
    for i, (z, r, h) in enumerate(((3.9, 3.6, 4.2), (6.4, 3.05, 3.9), (8.9, 2.5, 3.6), (11.2, 1.95, 3.4))):
        mat = "d_sapin" if i % 2 == 0 else "d_sapin_clair"
        lathe(mat, [(r * 0.35, z + 0.5), (r * 0.94, z), (r, z + 0.3), (r * 0.62, z + h * 0.42), (r * 0.25, z + h * 0.82), (0, z + h)],
              27, wave=0.11, lobes=9, angle=55)
    tube("d_sapin_clair", [(0, 0, 14.0), (0.15, 0, 15.0), (0.8, 0, 15.3)], [0.42, 0.22, 0.08], 8, 3)
    ball("d_lueur", (0.95, 0, 15.3), (0.5, 0.5, 0.5), 2)


def frond(base, a, length, droop, mat, w=1.15):
    c, s = math.cos(a), math.sin(a)
    b = V(base)
    d = V((c, s, 0))
    pts = [b, b + d * length * 0.34 + V((0, 0, 1.1)), b + d * length * 0.7 + V((0, 0, 0.7)), b + d * length + V((0, 0, -droop))]
    # feuille plate (section aplatie) à bords dentelés
    path = L.catmull(pts, 4)
    rings = []
    for i, p in enumerate(path):
        t = i / (len(path) - 1)
        half = w * math.sin(PI * min(0.96, 0.1 + 0.9 * t)) * (1.0 if i % 2 else 0.74)
        side = V((-s, c, 0)) * half
        rings.append([p + side + V((0, 0, -0.35 * half)), p + V((0, 0, 0.3)), p - side + V((0, 0, -0.35 * half)), p + V((0, 0, -0.08))])
    loft(rings, mat, 60)


def arbre_jungle():
    open_model("arbre_jungle")
    spine = L.catmull([(0, 0, 0.0), (0.9, 0, 3.6), (1.2, 0, 7.6), (0.5, 0, 11.0), (0, 0, 13.8)], 3)
    for i, (a, b) in enumerate(zip(spine, spine[1:])):  # tronc annelé
        r = 1.15 - 0.5 * i / len(spine)
        d = (b - a)
        q = d.to_track_quat("Z", "Y").to_euler()
        lathe("d_tronc", [(r * 0.8, -0.15), (r * 1.08, d.length * 0.85), (r * 0.92, d.length + 0.1), (0, d.length + 0.1)], 10, a,
              tuple(math.degrees(t) for t in q))
    top = V((0, 0, 14.0))
    for k in range(8):
        a = 2 * PI * k / 8 + 0.2
        frond(top, a, 6.2 if k % 2 else 5.2, 1.8 if k % 2 else 0.6, "d_palme" if k % 2 else "d_feuille", 1.35)
    for k in range(4):
        a = 2 * PI * k / 4 + 0.8
        frond(top + V((0, 0, 0.5)), a, 3.2, -1.6, "d_feuille_claire", 0.8)
    for x, y, z in ((-0.7, -0.6, 13.2), (0.7, -0.5, 13.1), (0, 0.8, 13.1)):
        ball("d_bois_fonce", (x, y, z), (1.25, 1.25, 1.35), 2)
    for pts in ([(-3.6, -1.6, 14.0), (-3.9, -1.7, 11), (-3.5, -1.6, 8.4)], [(3.9, -0.8, 13.8), (4.0, -0.8, 11.5), (3.6, -0.9, 10.0)],
                [(-0.4, -0.8, 12.6), (2.0, -0.6, 9.5), (-0.2, -1.2, 7.0), (1.9, -0.5, 4.5), (0.0, -1.1, 2.0), (0.4, -1.0, 0.3)]):
        tube("d_liane", pts, [0.2, 0.17, 0.12], 6, 6)
        for p in L.catmull(pts, 2)[1::2]:
            ball("d_liane", p + V((0.25, -0.1, 0)), (0.75, 0.3, 0.45), 1)
    for x, y in ((-1.4, -0.8), (1.7, -0.5), (0.3, 1.5)):
        for k in range(3):
            frond(V((x, y, 0.1)), math.atan2(y, x) + (k - 1) * 0.8, 1.8, 0.0, "d_palme", 0.5)


def glace():
    open_model("glace")
    for i, (x, y, r, h, rx, ry) in enumerate(((0.1, 0.2, 1.5, 9.4, -3, 4), (-1.75, -0.2, 0.95, 5.6, 4, -20),
                                              (1.8, 0.0, 1.0, 6.2, 2, 18), (0.7, -1.5, 0.75, 3.6, 22, 14),
                                              (-0.9, -1.4, 0.6, 2.8, 26, -18), (-0.3, 1.6, 0.9, 5.2, -20, -8))):
        E(L.crystal((x, y, 0.2), r, h, (rx, ry, 17 * i)), "d_glace" if i % 2 == 0 else "d_glace_claire", False)
    puffs("d_neige", [(0, 0, 0.2, 6.0, 5.4, 2.2), (-2.0, -0.9, 0.3, 2.4, 2.4, 1.8), (2.1, -0.6, 0.2, 2.2, 2.2, 1.6),
                      (0.8, 1.7, 0.4, 2.6, 2.2, 1.8)], 0.22, 1100, floor=0.0)


def rocher_savane():
    open_model("rocher_savane")
    stone("d_roche", (-0.2, 0, 1.6), (5.4, 4.8, 3.6), (0, -5, 12), 0.24)
    stone("d_roche_claire", (0.5, 0.1, 4.0), (3.6, 3.3, 2.0), (4, 8, -20), 0.24, None)
    stone("d_roche", (2.5, -1.0, 0.9), (2.2, 2.0, 1.9), (0, 0, 35), 0.22)
    stone("d_roche_claire", (-2.5, -1.3, 0.55), (1.6, 1.5, 1.2), (0, 0, -20), 0.22)
    # petit acacia planté au sommet
    tube("d_bois_fonce", [(0.2, 0.3, 4.6), (-0.4, 0.3, 5.9), (-0.9, 0.3, 7.0)], [0.34, 0.25, 0.18], 7, 3)
    tube("d_bois_fonce", [(-0.3, 0.3, 5.7), (0.7, 0.2, 6.3), (1.3, 0.2, 7.1)], [0.2, 0.15, 0.1], 6, 3)
    puffs("d_sec", [(-1.1, 0.3, 7.35, 3.8, 3.4, 1.1), (0.1, 0.2, 7.55, 2.6, 2.6, 0.9)], 0.16, 520)
    puffs("d_sec", [(1.5, 0.2, 7.45, 2.2, 2.0, 0.8), (2.0, 0.2, 7.3, 1.5, 1.6, 0.6)], 0.14, 280)
    for x, y in ((1.2, -2.7), (-1.0, -2.7), (3.0, 0.9)):
        for k, a in enumerate((-28, 0, 26)):
            lathe("d_sec", [(0.16, 0), (0, 1.3 - abs(k - 1) * 0.35)], 5, (x + (k - 1) * 0.24, y, 0), (0, a, 0))


def crack(tree, start, z_pts, mat, w, standoff=0.1):
    """Fissure lumineuse collée à la surface : z_pts = [(x, z)] projetés depuis -Y."""
    path = []
    fine = []
    for p, q in zip(z_pts, z_pts[1:]):
        fine += [V(p).lerp(V(q), t / 3) for t in range(3)]
    fine.append(V(z_pts[-1]))
    for p in fine:
        hit = tree.ray_cast(V((p.x, -60, p.y)), V((0, 1, 0)))
        if hit[0] is not None:
            path.append(hit[0] + V((0, -standoff, 0)))
    if len(path) > 2:
        tube(mat, path, [w * 0.55, w, w * 0.4], 5, 1, smooth=False)


def hex_column(mat, x, y, r, h, lean=(0, 0), turn=0):
    lathe(mat, [(r * 1.05, 0), (r * 0.94, h - 0.35), (r * 0.72, h), (0, h + 0.25)], 6, (x, y, 0), (lean[0], lean[1], turn), angle=30)


def pic_volcan():
    open_model("pic_volcan")
    main = L.lathe([(2.05, 0), (1.7, 3.0), (1.3, 6.0), (0.85, 8.2), (0.5, 8.9), (0, 8.7)], 7, (0, 0, 0), (0, 3, 12), wave=0.08, lobes=3)
    tree = L.surface(main)
    E(main, "d_basalte", False)
    for x, y, r, h, lean, turn in ((-2.0, 0.1, 1.05, 4.6, (0, -9), 10), (2.0, 0.3, 1.0, 5.6, (0, 8), 35),
                                   (-1.1, -1.7, 0.75, 2.6, (10, -6), 0), (1.3, -1.6, 0.85, 3.1, (8, 7), 20),
                                   (0.2, 1.9, 1.0, 4.0, (-9, 0), 0), (-2.6, -1.3, 0.55, 1.4, (0, -12), 25)):
        hex_column("d_basalte_clair" if h < 5 else "d_basalte", x, y, r, h, lean, turn)
    crack(tree, None, [(-0.25, 8.4), (0.25, 7.1), (-0.35, 5.8), (0.35, 4.6), (-0.1, 3.4), (0.3, 2.4)], "d_lave", 0.27)
    crack(tree, None, [(0.3, 4.6), (0.95, 3.8), (0.9, 2.9)], "d_lave", 0.18)
    ball("d_lave_coeur", (0.45, 0, 8.95), (1.15, 1.15, 0.9), 2)
    lathe("d_lave", [(0.45, 8.7), (0.85, 8.95), (0.55, 9.1), (0, 9.1)], 10, (0.45, 0, 0))
    for x, y, z, d in ((0.9, -0.3, 10.1, 0.5), (-0.1, 0, 10.7, 0.34)):
        ball("d_lave", (x, y, z), (d, d, d), 1)
    E(L.ring(2.6, 0.22, (0, 0, 0.1), n=24, m=5, sy=0.85), "d_lave")


# ------------------------------------------------------------------ collines
CLIFF1, LEDGE1, CLIFF2, LEDGE2 = 20.6, 14.0, 13.0, 6.6


def colline(name, ph, amp):
    open_model(name)
    depth, stations = 34.0, 52

    def win(y):  # 0 aux deux bouts : profil commun à toutes les collines
        return max(0.0, math.sin(PI * (y + 17) / depth)) ** 0.5

    def lobes(y, k, p):
        return win(y) * abs(math.sin(PI * k * (y + 17) / depth + p * win(y)))

    ys = [-17 + depth * i / stations for i in range(stations + 1)]
    d1 = lambda y: amp * (lobes(y, 5, ph) - 0.25 * win(y))
    d2 = lambda y: amp * (lobes(y, 4, ph + 1.7) - 0.3 * win(y))
    rise = lambda y: win(y) * math.sin(2 * PI * (y + 17) / depth + ph) * 0.55

    def body(y):
        a, b, r = d1(y), d2(y), rise(y)
        return [(-22, y, 0), (20.9 + a, y, 0), (21.1 + a, y, 1.6), (CLIFF1 - 0.7 + a * 0.6, y, 7.0), (CLIFF1 - 0.6 + a * 0.8, y, 8.2),
                (LEDGE1 + b, y, 8.4), (CLIFF2 + 0.5 + b, y, 9.6), (CLIFF2 - 0.3 + b * 0.7, y, 15.2), (CLIFF2 - 0.4 + b, y, 16.2),
                (LEDGE2, y, 16.4), (5.4, y, 20.2 + r), (0.5, y, 22.8 + r), (-6.5, y, 22.2 + r), (-13.0, y, 18.6 + r * 0.6),
                (-18.5, y, 11.5), (-22, y, 4.0)]

    loft([body(y) for y in ys], "sol", 38)

    def droop(y, k, base, amp_):
        return base + amp_ * abs(math.sin(PI * k * (y + 17) / depth)) ** 0.7

    def ledge(x_out, x_in, z, dfun, ifun, k):
        def ring(y):
            o = x_out + dfun(y)
            i = x_in + ifun(y)
            h = droop(y, k, 0.5, 1.5)
            return [(i, y, z - 0.1), (o - 0.5, y, z - 0.1), (o - 0.15, y, z - h * 0.55), (o + 0.25, y, z - h), (o + 0.85, y, z - h * 0.8),
                    (o + 0.9, y, z + 0.25), (o + 0.35, y, z + 0.85), (o - 1.2, y, z + 0.95), (i, y, z + 0.85)]
        loft([ring(y) for y in ys], "sol_clair", 55)

    ledge(CLIFF1 - 0.6, 12.4, 8.2, lambda y: d1(y) * 0.8, lambda y: d2(y) * 0.5, 9)
    ledge(CLIFF2 - 0.4, 5.6, 16.2, d2, lambda y: 0.0, 8)

    def dome(y):
        r = rise(y)
        h = droop(y, 7, 0.4, 1.2)
        top = [(LEDGE2 + 0.9, y, 17.4 - h), (LEDGE2 + 1.05, y, 17.9), (5.9, y, 21.0 + r), (0.6, y, 23.6 + r), (-6.6, y, 23.0 + r),
               (-13.4, y, 19.3 + r * 0.6), (-18.0, y, 13.2)]
        under = [(-17.6, y, 12.4), (-12.6, y, 18.0 + r * 0.6), (-6.3, y, 21.7 + r), (0.4, y, 22.3 + r), (4.9, y, 19.9 + r),
                 (6.0, y, 17.2), (6.4, y, 17.3 - h)]
        return top + under

    loft([dome(y) for y in ys], "sol_clair", 55)
    # touffes et cailloux, loin des bouts
    spots = ((17.0, -7.5, 9.3, 1.0), (10.0, 6.0, 17.3, 1.2), (-2.0, -3.5, 23.3, 1.4), (17.4, 9.0, 9.3, 0.7)) if ph < 1 else \
            ((16.8, 5.5, 9.3, 1.25), (9.6, -8.0, 17.3, 0.85), (-4.0, 6.0, 23.2, 1.2), (3.0, -9.0, 22.2, 0.8))
    for x, y, z, s in spots:
        z += 0.5 * s
        puffs("sol_clair", [(x, y, z, 3.0 * s, 3.2 * s, 2.0 * s), (x + 0.4, y - 1.5 * s, z - 0.2, 2.0 * s, 2.0 * s, 1.5 * s),
                            (x - 0.2, y + 1.5 * s, z - 0.2, 2.2 * s, 2.2 * s, 1.6 * s)], 0.3 * s, 240)
    for x, y, s in ((21.0, -5.0 + ph * 3, 4.6), (21.2, 8.0 - ph * 5, 3.0)):
        stone("sol", (x - 1.2, y, s * 0.36), (s * 0.7, s * 1.2, s * 0.85), (0, 0, 8 * s), 0.25)


# ------------------------------------------------------------------ petit habillage
def fleurs():
    open_model("fleurs")
    for i, (x, y, h, mat) in enumerate(((0, 0, 1.7, "d_rose"), (-1.1, -0.35, 1.1, "d_jaune"), (1.05, -0.5, 1.25, "d_blanc"),
                                        (0.6, 0.85, 1.5, "d_jaune"), (-0.75, 0.8, 1.3, "d_rose"))):
        tube("d_feuille", [(x, y, 0), (x + 0.08, y, h * 0.55), (x, y - 0.05, h)], [0.1, 0.075], 6, 2)
        for k in range(5):
            a = 2 * PI * k / 5 + i
            ball(mat, (x + 0.33 * math.cos(a), y + 0.33 * math.sin(a) - 0.05, h + 0.02), (0.55, 0.42, 0.2), 1, (0, 0, math.degrees(a)))
        ball("d_orange" if mat == "d_jaune" else "d_jaune", (x, y - 0.05, h + 0.08), (0.34, 0.34, 0.3), 1)
        ball("d_feuille", (x + 0.32, y, h * 0.3), (0.7, 0.3, 0.2), 1, (0, -28, i * 40))


def herbe():
    open_model("herbe")
    for k in range(13):
        a = k * 2.4
        rr = 0.95 * math.sqrt((k + 0.5) / 13)
        x, y = rr * math.cos(a), rr * math.sin(a)
        h = 1.8 - rr * 0.8 + (k % 3) * 0.15
        tube("d_feuille_claire" if k % 3 == 0 else "d_feuille", [(x, y, 0), (x * 1.25, y * 1.25, h * 0.6), (x * 1.75, y * 1.75, h)],
             [0.22, 0.14, 0.035], 5, 2, flat=0.45)


def champignons():
    open_model("champignons")
    for x, y, h, r, tilt in ((0, 0.2, 1.8, 1.25, 4), (-1.5, -0.3, 0.9, 0.75, -16), (1.4, -0.5, 1.1, 0.7, 18)):
        tube("d_os", [(x, y, 0.05), (x, y, h * 0.55), (x + math.sin(math.radians(tilt)) * 0.3, y, h)], [r * 0.4, r * 0.3, r * 0.33], 10, 2)
        top = V((x + math.sin(math.radians(tilt)) * 0.3, y, h))
        cap = L.lathe([(r * 0.3, -0.05), (r * 0.9, -r * 0.1), (r * 1.05, r * 0.08), (r * 0.85, r * 0.5), (r * 0.45, r * 0.78), (0, r * 0.86)],
                      18, top, (0, tilt, 0))
        tree = L.surface(cap)
        E(cap, "d_rouge", True, 55)
        for k, (a, f) in enumerate(((-1.9, 0.62), (-0.8, 0.45), (-2.8, 0.35), (0.4, 0.7), (1.8, 0.5), (0, 0.0))):
            hit = tree.ray_cast(top + V((r * f * math.cos(a), r * f * math.sin(a), 9)), V((0, 0, -1)))
            if hit[0] is not None:
                q = hit[1].to_track_quat("Z", "Y").to_euler()
                d = r * (0.34 if k % 2 == 0 else 0.24)
                ball("d_blanc", hit[0], (d, d, d * 0.4), 1, tuple(math.degrees(t) for t in q))
    for s in (-1, 1):
        ball("d_noir", (s * 0.22, -0.2, 0.95), (0.2, 0.14, 0.28), 1)


def buisson():
    open_model("buisson")
    puffs("d_feuille", [(0, 0, 1.3, 3.2, 2.9, 2.8), (-1.6, 0.1, 0.9, 2.3, 2.3, 2.1), (1.6, -0.1, 1.0, 2.4, 2.3, 2.2),
                        (0.4, 1.0, 1.0, 2.4, 2.0, 2.2)], 0.17, 1500, floor=0.0)
    puffs("d_feuille_claire", [(-0.4, -0.3, 2.5, 1.8, 1.6, 0.9), (0.4, -0.1, 2.55, 1.4, 1.4, 0.8)], 0.11, 350)
    for x, y, z in ((-1.9, -0.95, 1.2), (-0.7, -1.42, 0.8), (1.0, -1.3, 1.9), (2.2, -0.85, 1.1), (0.3, -1.4, 1.5)):
        ball("d_rose", (x, y, z), (0.45, 0.45, 0.45), 1)


def neige_tas():
    open_model("neige_tas")
    puffs("d_neige", [(0, 0, 0.2, 4.4, 3.6, 3.4), (-1.9, 0.2, 0.1, 3.0, 2.8, 2.0), (2.0, -0.2, 0.0, 2.8, 2.6, 1.8),
                      (0.6, -1.1, 0.0, 2.4, 2.0, 1.2)], 0.19, 1600, floor=0.0)
    puffs("d_glace_claire", [(2.9, -1.0, 0.3, 1.1, 1.0, 0.9), (3.3, -0.4, 0.2, 0.8, 0.8, 0.6)], 0.09, 250, floor=0.0)
    for s in (-1, 1):  # deux yeux qui dépassent
        ball("d_noir", (s * 0.42, -1.62, 1.15), (0.34, 0.24, 0.42), 2)
        ball("d_blanc", (s * 0.42 - 0.07, -1.75, 1.25), (0.11, 0.08, 0.11), 1)
    lathe("d_orange", [(0.2, 0), (0, 0.85)], 8, (0, -1.6, 0.8), (90, 0, 0))


def igloo():
    open_model("igloo")
    def shell(r, z):
        return math.sqrt(max(0, r * r - z * z))
    R = 4.6
    zs = (0, 1.25, 2.45, 3.45, 4.15)
    for i, (z0, z1) in enumerate(zip(zs, zs[1:])):  # assises de blocs
        n = (13, 12, 9, 6)[i]
        for k in range(n):
            a0 = 2 * PI * (k + 0.5 * (i % 2)) / n + 0.012
            a1 = a0 + 2 * PI / n - 0.024
            def ring(a):
                c, s = math.cos(a), math.sin(a)
                return [(shell(R, z0) * c, shell(R, z0) * s, z0 + 0.03), (shell(R, z1) * c, shell(R, z1) * s, z1 - 0.03),
                        (shell(R - 0.8, min(z1, R - 0.8)) * c, shell(R - 0.8, min(z1, R - 0.8)) * s, min(z1 - 0.03, R - 0.8)),
                        (shell(R - 0.8, z0) * c, shell(R - 0.8, z0) * s, z0 + 0.03)]
            bm = bmesh.new()
            rs = [[bm.verts.new(p) for p in ring(a0 + (a1 - a0) * t / 2)] for t in range(3)]
            for a, b in zip(rs, rs[1:]):
                for j in range(4):
                    bm.faces.new((a[j], a[(j + 1) % 4], b[(j + 1) % 4], b[j]))
            bm.faces.new(rs[0][::-1]); bm.faces.new(rs[-1])
            bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
            bmesh.ops.bevel(bm, geom=[e for e in bm.edges if e.calc_face_angle(0) > 0.7], offset=0.13, segments=1,
                            affect="EDGES", profile=0.5, clamp_overlap=True)
            E(bm, "d_neige" if (k + i) % 3 else "d_glace_claire", True, 35)
    lathe("d_neige", [(1.95, 3.95), (1.7, 4.45), (0.9, 4.72), (0, 4.8)], 16)
    lathe("d_glace", [(R - 0.55, 0), (shell(R - 0.55, 2.4), 2.4), (shell(R - 0.55, 3.8), 3.8), (0, R - 0.55)], 20)  # joints
    def arch(r, y):
        return [(r * math.cos(PI * i / 10), y, 0.2 + r * math.sin(PI * i / 10)) for i in range(11)]
    loft([arch(2.3, y) + arch(1.6, y)[::-1] for y in (-6.1, -5.0, -3.6)], "d_neige", 35)
    loft([arch(2.55, y) + arch(1.75, y)[::-1] for y in (-6.4, -5.8)], "d_glace_claire", 35)
    E(L.slab(arch(1.75, -4.55), 0.3), "d_noir", True, 30)
    for s in (-1, 1):
        ball("d_lueur", (s * 0.5, -4.75, 1.0), (0.42, 0.2, 0.55), 2)


def squelette_cotes():
    open_model("squelette_cotes")
    spine = [(-3.0, 0, 1.0), (-1.4, 0, 3.6), (1.0, 0, 4.0), (3.0, 0, 3.0), (4.6, 0, 1.2), (5.4, 0, 0.3)]
    tube("d_os", spine, [0.42, 0.4, 0.4, 0.34, 0.28, 0.16], 8, 4)
    for p in L.catmull(spine, 2)[1:-1:1]:
        ball("d_os", p + V((0, 0, 0.3)), (0.6, 0.7, 0.55), 1)
    for x, z, w in ((-1.5, 3.5, 2.5), (0.2, 3.95, 2.75), (1.9, 3.65, 2.45), (3.3, 2.75, 1.85)):
        for s in (-1, 1):
            tube("d_os", [(x, s * 0.2, z), (x + 0.1, s * w * 0.8, z * 0.82), (x + 0.25, s * w, z * 0.42), (x + 0.45, s * w * 0.7, 0.1)],
                 [0.34, 0.3, 0.24, 0.1], 7, 4)
    skull = L.merged([L.ball((-4.6, 0, 1.75), (2.9, 2.8, 2.7), 3), L.ball((-4.9, -0.2, 0.75), (2.0, 2.0, 1.3), 3)], 0.14, 900, 4, floor=0.0)
    E(skull, "d_os", True, 70)
    for s in (-1, 1):
        ball("d_noir", (-4.6 + s * 0.58, -1.27, 1.95), (0.82, 0.4, 0.98), 2)
        ball("d_blanc", (-4.6 + s * 0.58 - 0.16, -1.48, 2.2), (0.26, 0.14, 0.26), 1)
        ball("d_rose", (-4.6 + s * 1.0, -1.12, 1.15), (0.5, 0.25, 0.3), 1)
        tube("d_os", [(-4.6 + s * 1.0, 0, 2.7), (-4.6 + s * 1.9, 0, 3.3), (-4.6 + s * 2.0, 0, 4.1)], [0.36, 0.22, 0.06], 8, 3)
    ball("d_noir", (-4.6, -1.42, 1.25), (0.3, 0.2, 0.26), 1)
    for x in (-5.05, -4.6, -4.15):
        box("d_blanc", (x, -1.2, 0.45), (0.36, 0.25, 0.5), bevel=0.09, seg=1)


def cactus():
    open_model("cactus")
    tube("d_cactus", [(0, 0, 0.4), (0, 0, 3.5), (0, 0, 6.8)], [1.15, 1.1, 1.05], 14, 2)
    tube("d_cactus", [(-0.6, 0, 3.0), (-2.2, 0, 3.1), (-2.45, 0, 4.2), (-2.4, 0, 5.5)], [0.68, 0.66, 0.64, 0.6], 10, 4)
    tube("d_cactus", [(0.6, 0, 2.0), (2.0, 0, 2.1), (2.3, 0, 3.0), (2.25, 0, 3.8)], [0.62, 0.6, 0.58, 0.55], 10, 4)
    for x, y, z in ((0, 0, 8.05), (-2.4, 0, 6.45)):
        for k in range(5):
            a = 2 * PI * k / 5
            ball("d_rose", (x + 0.35 * math.cos(a), y + 0.35 * math.sin(a), z), (0.6, 0.45, 0.3), 1, (0, 0, math.degrees(a)))
        ball("d_jaune", (x, y, z + 0.1), (0.4, 0.4, 0.35), 1)
    for s in (-1, 1):
        ball("d_noir", (s * 0.42, -1.04, 5.3), (0.36, 0.24, 0.52), 2)
        ball("d_blanc", (s * 0.42 - 0.07, -1.17, 5.44), (0.13, 0.08, 0.13), 1)
        ball("d_rose", (s * 0.72, -0.9, 4.7), (0.36, 0.2, 0.22), 1)
    tube("d_noir", [(-0.3, -1.1, 4.7), (0, -1.14, 4.52), (0.3, -1.1, 4.7)], [0.08], 6, 3)
    for i in range(16):
        a, z = PI * 1.5 + (i % 4 - 1.5) * 0.75, 0.9 + i // 4 * 0.9 + (i % 2) * 0.4
        if abs(z - 4.9) < 1.0 and i % 4 in (1, 2):
            continue
        lathe("d_os", [(0.09, 0), (0, 0.45)], 5, (1.08 * math.cos(a), 1.08 * math.sin(a), z), (90, 0, math.degrees(a) + 90))
    stone("d_roche_claire", (1.5, -0.8, 0.3), (1.2, 1.0, 0.8), (0, 0, 20))
    stone("d_roche", (-1.3, -0.9, 0.22), (0.9, 0.8, 0.6), (0, 0, -30))


def blob_ring(rx, ry, z, n=28, ph=0.0, k=0.14):
    return [(rx * (1 + k * math.sin(3 * a + ph) + k * 0.5 * math.sin(5 * a)) * math.cos(a),
             ry * (1 + k * math.sin(3 * a + ph) + k * 0.5 * math.sin(5 * a)) * math.sin(a), z)
            for a in (2 * PI * i / n for i in range(n))]


def lave_flaque():
    open_model("lave_flaque")
    loft([blob_ring(5.0, 3.9, 0), blob_ring(4.95, 3.86, 0.16), blob_ring(4.6, 3.55, 0.24)], "d_basalte", 40)
    loft([blob_ring(4.25, 3.2, 0.1), blob_ring(4.15, 3.1, 0.31)], "d_lave", 40)
    loft([blob_ring(2.4, 1.6, 0.2, ph=2.0), blob_ring(2.25, 1.45, 0.36, ph=2.0)], "d_lave_coeur", 40)
    for x, y, d in ((-2.6, 0.6, 0.9), (2.4, -1.0, 0.65), (1.4, 1.6, 0.45)):
        ball("d_lave_coeur", (x, y, 0.28), (d, d, d * 0.55), 2)
    for k in range(11):
        a = 2 * PI * k / 11 + 0.3
        stone("d_basalte_clair", (4.7 * math.cos(a), 3.6 * math.sin(a), 0.2), (1.2, 1.0, 0.5 + 0.2 * (k % 3)),
              (0, 0, math.degrees(a)), 0.25)


def rocher_fume():
    open_model("rocher_fume")
    lathe("d_basalte", [(2.7, 0), (2.4, 1.2), (1.55, 2.7), (1.05, 3.2), (0.75, 2.7), (0, 2.7)], 9, wave=0.14, lobes=4, angle=25)
    lathe("d_lave", [(0.85, 2.75), (0.8, 2.95), (0, 3.0)], 9)
    stone("d_basalte_clair", (2.2, -1.0, 0.7), (1.8, 1.7, 1.5), (0, 0, 25))
    stone("d_basalte_clair", (-2.3, -0.6, 0.5), (1.4, 1.3, 1.1), (0, 0, -40))
    tree = L.surface(L.lathe([(2.7, 0), (2.4, 1.2), (1.55, 2.7), (1.05, 3.2)], 9, wave=0.14, lobes=4))
    crack(tree, None, [(-0.2, 3.0), (0.3, 2.2), (-0.3, 1.5), (0.1, 0.7)], "d_lave", 0.17)
    for x, z, d in ((0.1, 3.9, 1.3), (0.7, 5.1, 1.9), (0.1, 6.7, 2.5)):
        puffs("d_fumee", [(x, 0, z, d, d * 0.9, d * 0.8), (x + d * 0.35, 0, z + d * 0.1, d * 0.65, d * 0.65, d * 0.6),
                          (x - d * 0.35, 0, z - d * 0.05, d * 0.6, d * 0.6, d * 0.55),
                          (x + d * 0.05, -d * 0.15, z + d * 0.33, d * 0.55, d * 0.55, d * 0.52)], d * 0.07, 420, smooth=2)


# ------------------------------------------------------------------ fond
def volcan():
    open_model("volcan")
    n = 48
    prof = ((0, 70), (6, 61), (14, 52), (24, 44.5), (36, 35.5), (48, 29), (60, 23.5), (70, 19.5), (77, 18), (80.5, 17.6))

    def rad(z, r, a):
        k = 1 - z / 110
        return r * (1 + (0.09 * abs(math.sin(4.5 * a + 0.6)) - 0.045) * k + 0.035 * math.sin(11 * a + z * 0.09) * k)

    rings = []
    for z, r in prof:
        rings.append([(rad(z, r, a) * math.cos(a), rad(z, r, a) * math.sin(a) * 0.8, z + (2.2 * math.sin(5 * a) if z > 75 else 0))
                      for a in (2 * PI * i / n for i in range(n))])
    for r, z in ((13.5, 79.0), (11.0, 71.0)):
        rings.append([(r * math.cos(a), r * math.sin(a) * 0.8, z) for a in (2 * PI * i / n for i in range(n))])
    bm = bmesh.new()
    vs = [[bm.verts.new(p) for p in ring] for ring in rings]
    for a, b in zip(vs, vs[1:]):
        for k in range(n):
            bm.faces.new((a[k], a[(k + 1) % n], b[(k + 1) % n], b[k]))
    bm.faces.new(vs[0][::-1]); bm.faces.new(vs[-1])
    bmesh.ops.triangulate(bm, faces=[f for f in bm.faces if len(f.verts) > 4])
    bm.normal_update()
    tree = L.surface(bm)
    E(bm, "d_basalte", False)
    # lave : lac du cratère, coulées, flaques au pied
    E(L.lathe([(13.0, 74), (13.6, 79.2), (8, 80.6), (0, 81.0)], 24, sy=0.8), "d_lave")
    for x, y, d in ((-4, -2, 8.0), (5, 1, 6.0), (0, 3, 9.0)):
        ball("d_lave_coeur", (x, y, 80.2), (d, d * 0.8, d * 0.45), 2)

    def on_surface(a, z):
        d = V((math.cos(a), math.sin(a) * 0.8, 0))
        o = V((d.x * 200, d.y * 200, z))
        hit = tree.ray_cast(o, -d.normalized())
        return hit[0], hit[1]

    def river(a0, z_end, w, wig, ph, mat, lift):
        rows, count = [], 22
        for i in range(count + 1):
            t = i / count
            z = 79.5 - (79.5 - z_end) * t
            a = a0 + wig * math.sin(t * 7 + ph) * min(1, t * 3)
            width = w * (0.75 + 0.6 * t) * (0.35 if i == count else 1)
            row = []
            for f, off in ((-1, -1.6), (-0.8, lift * 0.55), (0, lift), (0.8, lift * 0.55), (1, -1.6)):
                zz = max(0.3, z)
                r_here = max(10, math.hypot(*on_surface(a, zz)[0].xy))
                p, nrm = on_surface(a + f * width / r_here, zz)
                out = V((p.x, p.y, 0)).normalized()
                q = p + out * off
                q.z = max(0.0, q.z + max(0, off) * 0.35)
                row.append(q)
            rows.append(row)
        loft(rows, mat, 60)

    front = -PI / 2
    for a0, z_end, w, wig, ph in ((front - 0.22, 2, 4.2, 0.11, 0.0), (front + 0.55, 22, 3.0, 0.09, 2.0),
                                  (front - 0.95, 34, 2.6, 0.08, 4.0), (front + 1.45, 12, 3.0, 0.1, 1.0)):
        river(a0, z_end, w, wig, ph, "d_lave", 1.5)
        river(a0, z_end + 9, w * 0.34, wig, ph, "d_lave_coeur", 2.3)
    for k, (z, a0) in enumerate(((78, front - 0.22), (78.5, front + 0.55), (78, front - 0.95), (77, front + 1.45), (78, front + 0.15))):
        p, _ = on_surface(a0, z - 1)
        tube("d_lave", [(p.x * 0.72, p.y * 0.72, 80.0), (p.x * 0.98, p.y * 0.98, 81.0), (p.x * 1.05, p.y * 1.05, z - 4 - k % 2 * 4)],
             [3.2 - k % 2, 3.0 - k % 3 * 0.6, 1.1], 8, 3)
    # pics au pied
    for k, a in enumerate((front - 0.75, front + 0.2, front + 1.0, front - 1.45, 0.25, PI - 0.2, PI + 0.7)):
        r = 58 + (k % 3) * 3
        h = 16 + (k * 7) % 13
        lathe("d_basalte_clair", [(9, 0), (5.8, h * 0.55), (2.0, h * 0.92), (0, h)], 7, (r * math.cos(a), r * math.sin(a) * 0.8, 0),
              (0, 0, k * 17), wave=0.1, lobes=3, angle=20)
    # panache
    for x, z, d in ((-2, 83, 9), (4, 88.5, 13), (-4, 96, 17)):
        puffs("d_fumee", [(x, 0, z, d, d * 0.8, d * 0.66), (x + d * 0.38, 0, z + d * 0.08, d * 0.62, d * 0.6, d * 0.55),
                          (x - d * 0.36, -1, z - d * 0.04, d * 0.58, d * 0.56, d * 0.5), (x + d * 0.08, -d * 0.2, z + d * 0.32, d * 0.55, d * 0.55, d * 0.52),
                          (x - d * 0.18, -d * 0.3, z - d * 0.18, d * 0.5, d * 0.5, d * 0.46)], d * 0.06, 800, smooth=2)


def nuage():
    open_model("nuage")
    puffs("d_nuage", [(0, 0, 3.8, 13, 10, 10.4), (-8.0, 0.4, 3.3, 10, 8.5, 7.6), (7.6, -0.2, 3.5, 11, 9, 8.2),
                      (-12.3, 0, 2.2, 6, 6, 4.8), (12.2, 0.2, 2.1, 6, 6, 4.6), (3.6, 1.6, 6.6, 8, 7, 6.6), (-3.8, -1.4, 3.2, 9, 8, 6.6)],
          0.62, 2600, floor=0.0, smooth=4)


def build():
    """Crée tous les modèles de décor dans la scène courante et renvoie le manifeste de lib."""
    for fn in (manoir, autel, arche, lampadaire, cloture, tombe, citrouille,
               arbre_prairie, arbre_foret, arbre_jungle, glace, rocher_savane, pic_volcan):
        fn()
    colline("colline_a", 0.4, 1.3)
    colline("colline_b", 2.1, 1.7)
    for fn in (fleurs, herbe, champignons, buisson, neige_tas, igloo, squelette_cotes, cactus, lave_flaque, rocher_fume,
               volcan, nuage):
        fn()
    return L.finalize(NOMS)


# ------------------------------------------------------------------ contrôles et aperçus
def check(info):
    problems, seen = [], set()
    for name, m in info.items():
        total = 0
        lo = V((1e9,) * 3); hi = -lo
        for p in m["parts"]:
            total += p["tris"]
            if p["name"] in seen:
                problems.append("nom en double " + p["name"])
            seen.add(p["name"])
            if p["tris"] >= 5000:
                problems.append(f"{p['name']} : {p['tris']} triangles")
            bm = bmesh.new(); bm.from_mesh(p["ob"].data)
            bad = sum(1 for e in bm.edges if len(e.link_faces) != 2 or not e.is_contiguous)
            if bad:
                problems.append(f"{p['name']} : {bad} arêtes non manifold")
            # chaque coque doit avoir un volume positif (normales sortantes)
            todo = set(bm.faces)
            inward = 0
            while todo:
                stack = [todo.pop()]; vol = 0.0
                while stack:
                    f = stack.pop()
                    a = f.verts[0].co
                    for i in range(1, len(f.verts) - 1):
                        vol += a.dot(f.verts[i].co.cross(f.verts[i + 1].co)) / 6
                    for e in f.edges:
                        for g in e.link_faces:
                            if g in todo:
                                todo.remove(g); stack.append(g)
                inward += vol <= 0
            if inward:
                problems.append(f"{p['name']} : {inward} coques retournées ou plates")
            bm.free()
            for i in range(3):
                lo[i] = min(lo[i], p["lo"][i]); hi[i] = max(hi[i], p["hi"][i])
        s = hi - lo
        limit = 12000 if name in ("manoir", "volcan") else None
        if limit and total >= limit:
            problems.append(f"{name} : {total} triangles au total")
        print(f"{name:16s} {s.x:6.1f} x {s.y:5.1f} x {s.z:5.1f} (L x P x H)  z0={lo.z:5.2f}  {total:5d} tris  {len(m['parts'])} maillages")
    print("PROBLÈMES :" if problems else "contrôles OK", *problems, sep="\n  ")
    return problems


SHEETS = {
    "manoir": dict(el=9, rows=[(0, [("manoir", "manoir", 0, None, 0)])]),
    "objets": dict(el=20, rows=[
        (40, [("arche", "arche", 0, None, 0)]),
        (0, [("autel", "autel", -27, None, 0), ("cloture", "cloture", -8, None, 0), ("lampadaire", "lampadaire", 5, None, 0),
             ("tombe", "tombe", 13, None, 0), ("citrouille", "citrouille", 22, None, 0)])]),
    "zones": dict(el=14, rows=[
        (30, [("arbre_prairie", "arbre_prairie", -20, None, 0), ("arbre_foret", "arbre_foret", -8, None, 0),
              ("arbre_jungle", "arbre_jungle", 7, None, 0), ("glace", "glace", 20, None, 0)]),
        (0, [("rocher_savane", "rocher_savane", -17, None, 0), ("pic_volcan", "pic_volcan", -6, None, 0),
             ("cactus", "cactus", 4, None, 0), ("rocher_fume", "rocher_fume", 14, None, 0)])]),
    "habillage": dict(el=26, rows=[
        (16, [("fleurs", "fleurs", -16, None, 0), ("herbe", "herbe", -10, None, 0), ("champignons", "champignons", -4, None, 0),
              ("buisson", "buisson", 4, None, 0), ("neige_tas", "neige_tas", 14, None, 0)]),
        (0, [("igloo", "igloo", -12, None, 25), ("squelette_cotes", "squelette_cotes", 2, None, 20),
             ("lave_flaque", "lave_flaque", 15, None, 0)])]),
    "sol": dict(el=17, rows=[(0, [("colline_a", "colline_a", -30, None, -62), ("colline_b", "colline_b", 30, None, -118)])]),
    "fond": dict(el=8, rows=[(0, [("volcan", "volcan", -30, None, 0), ("nuage", "nuage (30)", 70, None, 0)])]),
}


def main(wanted):
    import bpy
    L.reset()
    info = build()
    check(info)
    out = os.path.join(HERE, "..", "apercus")
    bpy.context.scene.render.threads_mode = "FIXED"
    bpy.context.scene.render.threads = 4
    for key in wanted or SHEETS:
        if key == "aucune":
            continue
        cfg = SHEETS[key]
        L.render(info, cfg["rows"], os.path.abspath(os.path.join(out, f"decor_{key}.png")), samples=32, width=1500, el=cfg["el"],
                 floor=(96, 88, 140))


if __name__ == "__main__":
    main(sys.argv[1:])
