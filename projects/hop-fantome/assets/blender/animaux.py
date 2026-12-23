"""Les 12 animaux et le fantôme.  python3 assets/blender/animaux.py [feuille|poses|tout] [échantillons]

Chaque animal est dessiné à hauteur 1 (façade -Y, côté L = +X) puis mis à la hauteur d'Animals.luau.
build() ajoute les modèles à la scène courante (vide : lib.reset()) et renvoie le manifeste de lib.finalize."""
import math, os, re, sys
sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import lib as L
from lib import V, ball, tube, merged, emit, decal, oval, eye, slab, surface, lathe
from mathutils import Matrix

ROOT = os.path.abspath(HERE + "/../..")
HEIGHTS = {m[1]: float(m[2]) for m in re.finditer(r'id = "(\w+)".*?height = ([\d.]+)', open(
    ROOT + "/src/ReplicatedStorage/Config/Animals.luau", encoding="utf-8").read())}
HEIGHTS["fantome"] = 2.0

S = "SmoothPlastic"
L.materials({k: (v, S) for k, v in {
    "souris_gris": (158, 160, 190), "souris_rose": (255, 150, 176), "souris_ventre": (232, 230, 244),
    "lapin_creme": (248, 236, 218), "lapin_rose": (255, 148, 176),
    "laine": (255, 252, 244), "mouton_peau": (72, 62, 84), "mouton_rose": (255, 140, 165),
    "renard_roux": (245, 118, 30), "renard_blanc": (255, 244, 228), "renard_brun": (86, 46, 48),
    "singe_brun": (138, 82, 46), "singe_beige": (248, 206, 160),
    "sanglier_brun": (128, 82, 66), "sanglier_sombre": (66, 44, 48), "sanglier_groin": (232, 138, 128),
    "ivoire": (255, 244, 208),
    "pingouin_bleu": (40, 52, 94), "pingouin_blanc": (250, 250, 255), "pingouin_orange": (255, 162, 30),
    "ours_blanc": (236, 242, 252), "ours_gris": (64, 72, 98), "ours_echarpe": (232, 62, 74),
    "girafe_jaune": (255, 200, 72), "girafe_brun": (160, 84, 34), "girafe_museau": (255, 232, 176),
    "elephant_gris": (138, 156, 190), "elephant_rose": (240, 160, 186),
    "aigle_brun": (118, 70, 38), "aigle_sombre": (66, 40, 30), "aigle_blanc": (252, 250, 242),
    "aigle_jaune": (255, 184, 24),
    "dragon_violet": (146, 50, 206), "dragon_orange": (255, 158, 32), "dragon_aile": (236, 84, 168),
    "fantome_corps": (222, 240, 255), "fantome_joue": (255, 150, 180),
}.items()})

NOIR = "oeil_noir"
SIDES = (("L", 1), ("R", -1))


# ---------------------------------------------------------------- aides
def B(x, y, z, a, b=None, c=None, sub=3, rot=(0, 0, 0)):
    """Ellipsoïde : centre (x, y, z), diamètres (a, b, c)."""
    return ball((x, y, z), (a, a if b is None else b, a if c is None else c), sub, rot)


def skin(parts, bone, mat, tris, voxel=0.018, smooth=11):
    """Union lisse, émise ; renvoie son BVH pour y poser yeux et détails."""
    if bone == "body" and mat != "laine":
        smooth = 28
    bm = merged(parts, voxel, tris, smooth)
    tree = surface(bm)
    emit(bm, bone, mat, True, 75)
    return tree


def on_front(tree, x, z, out=0.0):
    hit = tree.ray_cast(V((x, -50, z)), V((0, 1, 0)))[0]
    if hit is None:
        hit = tree.find_nearest(V((x, -50, z)))[0]
    return V((x, hit.y - out, z))


def line(tree, pts, r, bone, mat=NOIR):
    """Trait (bouche, sourcil) posé sur la face avant : pts = [(x, z)]."""
    path = [on_front(tree, x, z, r * 0.35) for x, z in pts]
    emit(tube(path, [r * 0.6] + [r] * (len(path) - 2) + [r * 0.6] if len(path) > 2 else [r, r], 6, 2), bone, mat)


def smile(tree, z, w, depth, bone, r=0.009, x=0.0):
    line(tree, [(x - w / 2, z), (x - w / 4, z - depth * 0.8), (x, z - depth), (x + w / 4, z - depth * 0.8), (x + w / 2, z)],
         r, bone)


def eyes(tree, x, z, w, h, bone, look=0.06, turn=16, lift=0.36, **kw):
    for s in (1, -1):
        eye(tree, s * x, z, w, h, bone, look=(-s * look, -0.02), lift=lift, turn=s * turn, lod=1, **kw)


def leg(bone, mat, top, foot, r_top, r_foot, paw, tris=220, toes=False):
    """Patte d'un seul bloc : cuisse dans le corps -> patte/sabot posé au sol."""
    top, foot = V(top), V((foot[0], foot[1], paw[2] * 0.5))
    mid = top.lerp(foot, 0.55)
    parts = [tube([top, mid, foot], [r_top, (r_top + r_foot) / 2, r_foot], 10),
             B(foot.x, foot.y - (paw[1] - 2 * r_foot) * 0.4, foot.z, *paw)]
    if toes:
        parts += [B(foot.x + dx * paw[0] * 0.3, foot.y - paw[1] * 0.55, paw[2] * 0.3, paw[0] * 0.34, paw[1] * 0.3,
                    paw[2] * 0.6, 2) for dx in (-1, 0, 1)]
    bm = merged(parts, 0.014, tris, 3, floor=0.0)
    emit(bm, bone, mat, True, 75)


def four_legs(mat, x, yf, yb, top, r_top, r_foot, paw, **kw):
    for side, s in SIDES:
        for tag, y in (("F", yf), ("B", yb)):
            leg("leg" + tag + side, mat, (s * x * 0.85, y, top), (s * x, y), r_top, r_foot, paw, **kw)


def leg_bones(x, yf, yb, z):
    return {"leg" + t + side: (s * x, y, z) for side, s in SIDES for t, y in (("F", yf), ("B", yb))}


def ntris(bm):
    return sum(len(f.verts) - 2 for f in bm.faces)


def slim(name, budget=5850):
    """Réduit les grandes surfaces (pas les yeux) jusqu'au budget de l'animal."""
    meshes = L.MODELS[name]["meshes"]
    fragile = ("oeil_blanc", "oeil_noir", "reflet", "girafe_brun", "pingouin_blanc", "souris_ventre", "singe_beige")
    keys = [k for k, bm in meshes.items() if k[1] not in fragile and ntris(bm) > 250]
    total = sum(ntris(b) for b in meshes.values())
    if total <= budget:
        return
    big = sum(ntris(meshes[k]) for k in keys)
    ratio = max(0.4, 1 - (total - budget) / big)
    for k in keys:
        me = L.bpy.data.meshes.new("d"); meshes[k].to_mesh(me); meshes[k].free()
        ob = L.bpy.data.objects.new("d", me); L.bpy.context.scene.collection.objects.link(ob)
        mod = ob.modifiers.new("d", "DECIMATE"); mod.ratio = ratio; mod.use_collapse_triangulate = True
        new = L.bpy.data.meshes.new_from_object(ob.evaluated_get(L.bpy.context.evaluated_depsgraph_get()))
        bm = L.bmesh.new(); bm.from_mesh(new); meshes[k] = bm
        L.bpy.data.objects.remove(ob); L.bpy.data.meshes.remove(me); L.bpy.data.meshes.remove(new)


def fit(name):
    """Met le modèle courant à la hauteur de l'espèce, pieds à Z = 0."""
    data = L.MODELS[name]
    zs = [v.co.z for bm in data["meshes"].values() for v in bm.verts]
    k = HEIGHTS[name] / (max(zs) - min(zs))
    m = Matrix.Scale(k, 4) @ Matrix.Translation((0, 0, -min(zs)))
    for bm in data["meshes"].values():
        bm.transform(m)
    data["bones"] = {b: m @ p for b, p in data["bones"].items()}


# ---------------------------------------------------------------- souris : toute ronde, immenses oreilles
def souris():
    L.model("souris", {"body": (0, 0.1, 0.3), "head": (0, -0.12, 0.42), "tail": (0, 0.42, 0.24),
                       **leg_bones(0.19, -0.1, 0.3, 0.19)})
    skin([B(0, 0.14, 0.31, 0.52, 0.62, 0.46), B(0, -0.04, 0.36, 0.4, 0.4, 0.38)], "body", "souris_gris", 700)
    bt = surface(B(0, 0.14, 0.31, 0.52, 0.62, 0.46))
    decal(bt, (0, -0.2, 0.24), oval(0.3, 0.22), "body", "souris_ventre", th=0.012, direction=(0, -1, -0.45), sink=0.04,
          reach=0.6, rings=4)
    parts = [B(0, -0.24, 0.54, 0.6, 0.5, 0.48), B(0, -0.45, 0.45, 0.26, 0.24, 0.2),
             B(0.14, -0.33, 0.45, 0.24), B(-0.14, -0.33, 0.45, 0.24)]
    for s in (1, -1):
        parts.append(B(s * 0.29, -0.14, 0.82, 0.42, 0.09, 0.42, rot=(0, s * 24, s * 14)))
    head = skin(parts, "head", "souris_gris", 1500, 0.016)
    for s in (1, -1):
        decal(head, (s * 0.305, -0.2, 0.84), oval(0.27, 0.27), "head", "souris_rose", th=0.012,
              direction=(s * 0.22, -1, 0.02), sink=0.03, reach=0.5)
    eyes(head, 0.125, 0.6, 0.17, 0.2, "head", turn=18)
    nose = on_front(head, 0, 0.485)
    emit(B(0, nose.y - 0.005, 0.487, 0.1, 0.07, 0.078), "head", "souris_rose")
    smile(head, 0.415, 0.1, 0.028, "head", 0.008)
    for s in (1, -1):  # moustaches
        for dz, a in ((0.012, 0.04), (-0.028, -0.02)):
            p = on_front(head, s * 0.11, 0.45 + dz)
            emit(tube([p + V((0, 0.02, 0)), p + V((s * 0.13, -0.04, a * 0.5)), p + V((s * 0.25, -0.0, a * 1.4))],
                      [0.007, 0.005, 0.003], 5, 3), "head", NOIR)
        emit(B(s * 0.022, on_front(head, s * 0.022, 0.375).y - 0.005, 0.367, 0.036, 0.025, 0.05, 2), "head", "oeil_blanc")
    emit(tube([(0, 0.36, 0.26), (0, 0.55, 0.14), (0.14, 0.72, 0.13), (0.3, 0.72, 0.3), (0.26, 0.64, 0.46), (0.17, 0.67, 0.46)],
              [0.055, 0.045, 0.035, 0.028, 0.022, 0.016], 8, 5), "tail", "souris_rose")
    four_legs("souris_rose", 0.19, -0.1, 0.3, 0.2, 0.06, 0.042, (0.13, 0.17, 0.085), tris=180, toes=True)


# ---------------------------------------------------------------- lapin : longues oreilles (une pliée), dents
def lapin():
    L.model("lapin", {"body": (0, 0.08, 0.22), "head": (0, -0.07, 0.34), "earL": (0.1, -0.1, 0.58),
                      "earR": (-0.1, -0.1, 0.58), **leg_bones(0.14, -0.1, 0.2, 0.15)})
    skin([B(0, 0.11, 0.24, 0.4, 0.44, 0.34), B(0, -0.04, 0.3, 0.3, 0.3, 0.3), B(0, 0.34, 0.28, 0.17),
          B(0.05, 0.37, 0.3, 0.11), B(-0.04, 0.36, 0.24, 0.11), B(0.13, 0.16, 0.18, 0.2, 0.26, 0.24),
          B(-0.13, 0.16, 0.18, 0.2, 0.26, 0.24)], "body", "lapin_creme", 850, 0.012)
    head = skin([B(0, -0.14, 0.47, 0.44, 0.36, 0.33), B(0.11, -0.22, 0.42, 0.21, 0.2, 0.17),
                 B(-0.11, -0.22, 0.42, 0.21, 0.2, 0.17), B(0, -0.11, 0.57, 0.26, 0.24, 0.16),
                 tube([(0.015, -0.14, 0.62), (0.05, -0.19, 0.68)], [0.035, 0.012], 8, 2)], "head", "lapin_creme", 1300, 0.012)
    eyes(head, 0.098, 0.51, 0.125, 0.15, "head", turn=18)
    nose = on_front(head, 0, 0.445)
    emit(B(0, nose.y - 0.004, 0.447, 0.062, 0.045, 0.042), "head", "lapin_rose")
    for s in (1, -1):
        line(head, [(0, 0.428), (0, 0.4), (s * 0.028, 0.388), (s * 0.056, 0.4)], 0.0065, "head")
        emit(L.box((s * 0.022, on_front(head, s * 0.022, 0.368).y - 0.002, 0.362), (0.04, 0.02, 0.052), bevel=0.012,
                   segments=1), "head", "oeil_blanc")
        decal(head, (s * 0.165, -0.3, 0.428), oval(0.062, 0.038), "head", "lapin_rose", th=0.006, direction=(s * 0.55, -1, 0),
              sink=0.02, reach=0.3, rings=2)
    for side, s, path in (("L", 1, [(0.09, -0.11, 0.56), (0.135, -0.09, 0.72), (0.18, -0.07, 0.88), (0.2, -0.06, 1.0)]),
                          ("R", -1, [(-0.09, -0.11, 0.56), (-0.14, -0.08, 0.74), (-0.21, -0.08, 0.86), (-0.32, -0.15, 0.82)])):
        radii = [0.045, 0.09, 0.085, 0.045]
        ear = merged([tube(path, radii, 14, 4, flat=1.0)], 0.01, 420, 3)
        for v in ear.verts:  # aplatit l'oreille d'avant en arrière
            v.co.y = -0.085 + (v.co.y + 0.085) * 0.55
        tree = surface(ear)
        emit(ear, "ear" + side, "lapin_creme", True, 75)
        inner = [on_front(tree, p[0], p[2], 0.0) for p in L.catmull(path, 4)[2:-2]]
        emit(tube(inner, [0.014, 0.04, 0.036, 0.012], 8, 1), "ear" + side, "lapin_rose")
    for side, s in SIDES:
        leg("legF" + side, "lapin_creme", (s * 0.11, -0.1, 0.22), (s * 0.12, -0.15), 0.07, 0.048, (0.125, 0.16, 0.085), 210)
        leg("legB" + side, "lapin_creme", (s * 0.15, 0.18, 0.17), (s * 0.185, 0.07), 0.08, 0.05, (0.15, 0.31, 0.095), 230)


# ---------------------------------------------------------------- mouton : nuage de laine, tête sombre, air endormi
def mouton():
    L.model("mouton", {"body": (0, 0.08, 0.5), "head": (0, -0.3, 0.64), **leg_bones(0.19, -0.19, 0.31, 0.36)})
    c, r = V((0, 0.09, 0.57)), V((0.32, 0.42, 0.27))
    parts = [B(*c, r.x * 1.85, r.y * 1.85, r.z * 1.85)]
    n = 38
    for i in range(n):
        z = 1 - 2 * (i + 0.5) / n
        a = i * 2.39996
        q = math.sqrt(1 - z * z)
        parts.append(B(c.x + r.x * q * math.cos(a), c.y + r.y * q * math.sin(a), c.z + r.z * z,
                       0.17 + 0.035 * math.sin(i * 1.7), sub=2))
    parts.append(B(0, 0.54, 0.62, 0.19))
    skin(parts, "body", "laine", 2100, 0.017, 2)
    head = skin([B(0, -0.43, 0.7, 0.31, 0.3, 0.35), B(0, -0.5, 0.61, 0.25, 0.23, 0.2), B(0, -0.33, 0.67, 0.24),
                 *[tube([(s * 0.12, -0.38, 0.77), (s * 0.24, -0.39, 0.74), (s * 0.33, -0.4, 0.66)], [0.045, 0.06, 0.022], 10)
                   for s in (1, -1)]], "head", "mouton_peau", 1150, 0.015)
    skin([B(dx, -0.4 + dy, 0.87 + dz, d, sub=2) for dx, dy, dz, d in
          ((0, -0.04, 0.02, 0.18), (0.1, -0.01, -0.01, 0.14), (-0.1, -0.01, -0.01, 0.14), (0.04, 0.05, 0.02, 0.15),
           (-0.06, 0.06, 0.0, 0.14), (0.0, -0.02, 0.08, 0.11))], "head", "laine", 450, 0.014, 2)
    eyes(head, 0.078, 0.725, 0.11, 0.125, "head", turn=17, look=0.04)
    for s in (1, -1):  # paupières lourdes
        e = on_front(head, s * 0.078, 0.77)
        emit(tube([(s * 0.14, e.y - 0.022, 0.768), (s * 0.078, e.y - 0.048, 0.778), (s * 0.02, e.y - 0.028, 0.768)],
                  [0.011, 0.02, 0.011], 6, 3), "head", "mouton_peau")
        line(head, [(s * 0.012, 0.638), (s * 0.036, 0.622)], 0.0075, "head", "mouton_rose")
    smile(head, 0.586, 0.085, 0.022, "head", 0.007)
    decal(head, (0, -0.6, 0.569), oval(0.05, 0.03, cy=-0.0), "head", "mouton_rose", th=0.006, sink=0.03, reach=0.3, rings=2)
    for tag, y in (("F", -0.19), ("B", 0.31)):
        for side, s in SIDES:
            leg("leg" + tag + side, "mouton_peau", (s * 0.165, y, 0.42), (s * 0.19, y), 0.065, 0.052, (0.13, 0.14, 0.11), 200)


# ---------------------------------------------------------------- renard : museau pointu, grosse queue, air malin
def renard():
    L.model("renard", {"body": (0, 0.1, 0.4), "head": (0, -0.22, 0.54), "tail": (0, 0.42, 0.44),
                       **leg_bones(0.14, -0.14, 0.34, 0.3)})
    skin([B(0, 0.13, 0.41, 0.36, 0.6, 0.33), B(0, -0.1, 0.45, 0.32, 0.3, 0.34),
          tube([(0, -0.1, 0.46), (0, -0.24, 0.59)], [0.13, 0.11], 10)], "body", "renard_roux", 800, 0.015)
    skin([B(0, -0.2, 0.42, 0.24, 0.2, 0.24), B(0, -0.21, 0.34, 0.14, 0.13, 0.15), B(0.06, -0.18, 0.47, 0.14),
          B(-0.06, -0.18, 0.47, 0.14)], "body", "renard_blanc", 320, 0.014, 3)
    parts = [B(0, -0.31, 0.68, 0.45, 0.33, 0.33), tube([(0, -0.36, 0.64), (0, -0.56, 0.615)], [0.11, 0.045], 12)]
    for s in (1, -1):
        parts.append(tube([(s * 0.12, -0.33, 0.64), (s * 0.25, -0.3, 0.6), (s * 0.31, -0.28, 0.565)], [0.1, 0.055, 0.008], 10))
        ear = merged([slab([(s * 0.06, -0.29, 0.76), (s * 0.22, -0.28, 0.73), (s * 0.245, -0.28, 0.9), (s * 0.235, -0.28, 0.99),
                            (s * 0.13, -0.29, 0.9)], 0.075, (0, 1, 0), 0.02)], 0.011, 200, 2)
        t = surface(ear)
        parts.append(ear)
        decal(t, (s * 0.17, -0.3, 0.84), [(-0.05, -0.06), (0.05, -0.065), (s * 0.04, 0.045), (s * 0.03, 0.085)], "head",
              "renard_blanc", th=0.01, sink=0.03, reach=0.3, rings=2)
        tip = [(s * 0.165, -0.285, 0.93), (s * 0.235, -0.28, 0.918), (s * 0.243, -0.28, 0.975), (s * 0.233, -0.28, 1.005),
               (s * 0.2, -0.285, 0.975)]
        emit(slab(tip, 0.09, (0, 1, 0), 0.016), "head", "renard_brun")
    head = skin(parts, "head", "renard_roux", 1350, 0.013, 3)
    # masque blanc : museau et joues
    muzzle = merged([tube([(0, -0.38, 0.6), (0, -0.565, 0.6)], [0.078, 0.034], 12), B(0.11, -0.36, 0.6, 0.18, 0.18, 0.12),
                     B(-0.11, -0.36, 0.6, 0.18, 0.18, 0.12)], 0.011, 420, 3)
    mt = surface(muzzle)
    emit(muzzle, "head", "renard_blanc", True, 75)
    eyes(head, 0.098, 0.718, 0.11, 0.12, "head", turn=21, look=0.07)
    for s in (1, -1):  # sourcils obliques : air rusé
        line(head, [(s * 0.04, 0.775), (s * 0.1, 0.8), (s * 0.155, 0.805)], 0.0095, "head", "renard_brun")
    emit(B(0, -0.597, 0.625, 0.085, 0.065, 0.062), "head", NOIR)
    line(mt, [(-0.055, 0.585), (-0.02, 0.568), (0.015, 0.566), (0.052, 0.578), (0.075, 0.602)], 0.006, "head")
    tail = [(0, 0.38, 0.43), (0.02, 0.55, 0.48), (0.07, 0.68, 0.64), (0.09, 0.69, 0.82)]
    skin([tube(tail, [0.06, 0.135, 0.165, 0.13], 14, 4)], "tail", "renard_roux", 600, 0.016, 3)
    skin([tube([(0.085, 0.69, 0.78), (0.095, 0.675, 0.9), (0.085, 0.62, 0.99)], [0.145, 0.1, 0.012], 14, 4)],
         "tail", "renard_blanc", 320, 0.013, 2)
    four_legs("renard_brun", 0.135, -0.15, 0.34, 0.33, 0.068, 0.043, (0.11, 0.15, 0.085), tris=200)


# ---------------------------------------------------------------- singe : grandes oreilles, houppette, rigolard
def singe():
    L.model("singe", {"body": (0, 0, 0.36), "head": (0, 0, 0.56), "tail": (0, 0.14, 0.26), "armL": (0.18, -0.01, 0.47),
                      "armR": (-0.18, -0.01, 0.47), "legFL": (0.12, 0, 0.22), "legFR": (-0.12, 0, 0.22)})
    body = skin([B(0, 0.01, 0.36, 0.36, 0.3, 0.4), B(0, 0, 0.28, 0.34, 0.3, 0.24), B(0, 0, 0.5, 0.24)],
                "body", "singe_brun", 650, 0.014)
    decal(body, (0, -0.3, 0.33), oval(0.23, 0.26), "body", "singe_beige", th=0.012, sink=0.035, reach=0.5, rings=4)
    parts = [B(0, -0.01, 0.73, 0.5, 0.4, 0.42),
             tube([(0, -0.04, 0.9), (0.01, -0.07, 0.98), (0.07, -0.09, 1.0)], [0.055, 0.035, 0.008], 10),
             tube([(0.02, -0.02, 0.9), (-0.04, -0.05, 0.96)], [0.045, 0.008], 8)]
    skin(parts, "head", "singe_brun", 850, 0.014)
    face = [B(0.075, -0.155, 0.775, 0.2, 0.12, 0.22), B(-0.075, -0.155, 0.775, 0.2, 0.12, 0.22),
            B(0, -0.17, 0.655, 0.34, 0.17, 0.2), B(0, -0.15, 0.72, 0.2, 0.12, 0.16)]
    for s in (1, -1):
        face.append(B(s * 0.27, 0.0, 0.73, 0.14, 0.09, 0.2))
    ft = skin(face, "head", "singe_beige", 1250, 0.012, 3)
    for s in (1, -1):
        line(ft, [(s * 0.262, 0.77), (s * 0.29, 0.74), (s * 0.272, 0.695)], 0.009, "head", "singe_brun")
        emit(B(s * 0.024, on_front(ft, s * 0.024, 0.69).y, 0.69, 0.022, 0.015, 0.018, 2), "head", NOIR)
    eyes(ft, 0.075, 0.79, 0.115, 0.14, "head", turn=14)
    mouth = [(-0.1, 0.03), (-0.04, 0.02), (0.04, 0.02), (0.1, 0.03), (0.07, -0.025), (0.02, -0.05), (-0.02, -0.05),
             (-0.07, -0.025)]
    decal(ft, (0, -0.3, 0.622), mouth, "head", NOIR, th=0.006, sink=0.03, reach=0.3, rings=3)
    decal(ft, (0, -0.3, 0.622), oval(0.1, 0.022, cy=0.013), "head", "oeil_blanc", th=0.012, sink=0.02, reach=0.3, rings=2)
    for side, s in SIDES:
        emit(merged([tube([(s * 0.14, -0.01, 0.48), (s * 0.27, -0.03, 0.39), (s * 0.32, -0.07, 0.25), (s * 0.31, -0.1, 0.15)],
                          [0.065, 0.055, 0.048, 0.044], 10)], 0.012, 260, 2), "arm" + side, "singe_brun", True, 75)
        emit(merged([B(s * 0.31, -0.11, 0.11, 0.12, 0.11, 0.13), B(s * 0.27, -0.14, 0.12, 0.05, 0.05, 0.08),
                     *[B(s * (0.31 + d), -0.135, 0.055, 0.042, 0.05, 0.07) for d in (-0.03, 0.01, 0.045)]],
                    0.009, 260, 2), "arm" + side, "singe_beige", True, 75)
        leg("legF" + side, "singe_beige" if False else "singe_brun", (s * 0.1, 0.0, 0.25), (s * 0.14, -0.04), 0.085, 0.055,
            (0.15, 0.24, 0.09), 260, toes=True)
    emit(tube([(0, 0.12, 0.25), (0, 0.29, 0.17), (0, 0.45, 0.25), (0, 0.47, 0.46), (0, 0.36, 0.57), (0, 0.27, 0.5),
               (0, 0.33, 0.44)], [0.05, 0.04, 0.036, 0.033, 0.03, 0.028, 0.022], 8, 4), "tail", "singe_brun")


# ---------------------------------------------------------------- sanglier : bosse, crinière en pointes, défenses, grognon
def sanglier():
    L.model("sanglier", {"body": (0, 0.08, 0.45), "head": (0, -0.23, 0.5), "tail": (0, 0.55, 0.57),
                         **leg_bones(0.21, -0.19, 0.38, 0.3)})
    skin([B(0, -0.05, 0.53, 0.6, 0.55, 0.59), B(0, 0.2, 0.47, 0.54, 0.66, 0.5), B(0, 0.38, 0.45, 0.42, 0.4, 0.42)],
         "body", "sanglier_brun", 800, 0.02)
    for i, (y, z, h) in enumerate(((-0.14, 0.78, 0.2), (-0.01, 0.8, 0.23), (0.13, 0.76, 0.2), (0.27, 0.7, 0.16),
                                    (0.39, 0.64, 0.12))):
        emit(tube([(0, y - 0.01, z - 0.06), (0, y + 0.03, z + h * 0.45), (0, y + 0.11, z + h * 0.8)], [0.07, 0.045, 0.004], 8,
                  3), "body", "sanglier_sombre")
    parts = [B(0, -0.36, 0.53, 0.48, 0.42, 0.43), tube([(0, -0.42, 0.48), (0, -0.62, 0.43)], [0.16, 0.12], 14)]
    for s in (1, -1):
        parts.append(tube([(s * 0.15, -0.3, 0.68), (s * 0.24, -0.28, 0.79), (s * 0.34, -0.27, 0.86)], [0.085, 0.06, 0.008], 10))
    head = skin(parts, "head", "sanglier_brun", 1150, 0.016, 3)
    for s in (1, -1):
        line(head, [(s * 0.215, 0.73), (s * 0.255, 0.79), (s * 0.29, 0.825)], 0.014, "head", "sanglier_groin")
    snout = lathe([(0, -0.03), (0.135, -0.025), (0.15, 0.03), (0.135, 0.07), (0, 0.075)], 20, (0, -0.64, 0.43), (90, 0, 0), sy=0.82)
    st = surface(snout)
    emit(snout, "head", "sanglier_groin", True, 50)
    for s in (1, -1):
        emit(B(s * 0.052, on_front(st, s * 0.052, 0.435).y + 0.006, 0.435, 0.044, 0.035, 0.07, 2), "head", "sanglier_sombre")
        emit(tube([(s * 0.12, -0.52, 0.37), (s * 0.2, -0.62, 0.37), (s * 0.225, -0.64, 0.46), (s * 0.2, -0.63, 0.53)],
                  [0.05, 0.038, 0.025, 0.006], 8, 4), "head", "ivoire")
    eyes(head, 0.11, 0.625, 0.11, 0.115, "head", turn=20)
    for s in (1, -1):  # gros sourcils froncés
        p = [on_front(head, s * x, z, 0.035) for x, z in ((0.035, 0.668), (0.105, 0.71), (0.175, 0.715))]
        emit(tube(p, [0.018, 0.03, 0.016], 8, 3), "head", "sanglier_sombre")
    emit(tube([(0, 0.53, 0.55), (0, 0.63, 0.61), (0.0, 0.67, 0.53)], [0.028, 0.022, 0.016], 8, 4), "tail", "sanglier_sombre")
    emit(B(0.0, 0.67, 0.49, 0.07, 0.07, 0.11, 2), "tail", "sanglier_sombre")
    four_legs("sanglier_sombre", 0.21, -0.19, 0.38, 0.35, 0.095, 0.058, (0.13, 0.14, 0.12), tris=200)


# ---------------------------------------------------------------- pingouin : œuf, masque blanc, houppette, joyeux
def pingouin():
    L.model("pingouin", {"body": (0, 0, 0.35), "head": (0, 0, 0.62), "wingL": (0.26, 0, 0.57), "wingR": (-0.26, 0, 0.57),
                         "legFL": (0.14, 0, 0.14), "legFR": (-0.14, 0, 0.14)})
    body = skin([B(0, 0, 0.37, 0.62, 0.55, 0.6), B(0, 0, 0.52, 0.5, 0.45, 0.45),
                 tube([(0, 0.2, 0.2), (0, 0.38, 0.14)], [0.09, 0.012], 8)], "body", "pingouin_bleu", 750, 0.018)
    decal(body, (0, -0.4, 0.36), oval(0.44, 0.5, 20), "body", "pingouin_blanc", th=0.014, sink=0.04, reach=0.6, rings=6)
    head = skin([B(0, -0.01, 0.74, 0.5, 0.45, 0.43), B(0, 0, 0.63, 0.45, 0.4, 0.3),
                 tube([(0, 0.0, 0.93), (-0.01, 0.0, 1.0), (0.07, 0.0, 1.04)], [0.04, 0.026, 0.006], 8),
                 tube([(0.02, 0.02, 0.93), (0.09, 0.04, 0.99)], [0.035, 0.006], 8)], "head", "pingouin_bleu", 850, 0.014)
    for s in (1, -1):
        decal(head, (s * 0.092, -0.4, 0.785), oval(0.2, 0.23), "head", "pingouin_blanc", th=0.013, sink=0.04, reach=0.5, rings=4)
    decal(head, (0, -0.4, 0.69), oval(0.34, 0.15), "head", "pingouin_blanc", th=0.011, sink=0.04, reach=0.5, rings=4)
    eyes(head, 0.098, 0.795, 0.13, 0.15, "head", turn=17, lift=0.42)
    for mat_z, tip in ((0.69, -0.39), (0.655, -0.33)):
        up = mat_z > 0.67
        beak = tube([(0, -0.18, mat_z), (0, -0.29, mat_z), (0, tip, mat_z - (0.012 if up else 0.0))],
                    [0.085 if up else 0.06, 0.055 if up else 0.038, 0.008], 12, 3)
        for v in beak.verts:
            v.co.z = mat_z + (v.co.z - mat_z) * (0.62 if up else 0.42)
        emit(beak, "head", "pingouin_orange")
    for side, s in SIDES:
        path = [(s * 0.22, 0, 0.58), (s * 0.34, -0.01, 0.47), (s * 0.41, -0.02, 0.33), (s * 0.47, -0.03, 0.26)]
        wing = tube(path, [0.065, 0.095, 0.075, 0.02], 14, 4)
        for v in wing.verts:
            v.co.y *= 0.5
        emit(wing, "wing" + side, "pingouin_bleu")
        parts = [tube([(s * 0.13, 0, 0.17), (s * 0.15, -0.04, 0.05)], [0.055, 0.04], 10),
                 B(s * 0.15, -0.09, 0.035, 0.17, 0.2, 0.07)]
        parts += [B(s * 0.15 + dx, -0.18 - (0.02 if dx == 0 else 0), 0.028, 0.072, 0.13, 0.056, 2) for dx in (-0.055, 0, 0.055)]
        emit(merged(parts, 0.01, 300, 2, floor=0.0), "legF" + side, "pingouin_orange", True, 70)


# ---------------------------------------------------------------- ours polaire : massif, petit air doux, écharpe rouge
def ours():
    L.model("ours", {"body": (0, 0.1, 0.45), "head": (0, -0.23, 0.6), **leg_bones(0.23, -0.19, 0.37, 0.34)})
    skin([B(0, 0.18, 0.49, 0.62, 0.72, 0.54), B(0, -0.07, 0.54, 0.6, 0.48, 0.55), B(0, 0.54, 0.55, 0.17)],
         "body", "ours_blanc", 900, 0.02)
    emit(L.ring(0.225, 0.055, (0, -0.265, 0.565), (38, 0, 0), n=22, m=8, sy=0.9), "body", "ours_echarpe")
    end = [(0.11, -0.4, 0.45), (0.15, -0.455, 0.35), (0.17, -0.445, 0.24)]
    scarf = tube(end, [0.055, 0.062, 0.062], 10, 3)
    for v in scarf.verts:
        v.co.y = -0.44 + (v.co.y + 0.44) * 0.55
    emit(scarf, "body", "ours_echarpe")
    parts = [B(0, -0.33, 0.75, 0.48, 0.41, 0.41), B(0, -0.33, 0.65, 0.38, 0.35, 0.22)]
    for s in (1, -1):
        parts.append(B(s * 0.19, -0.27, 0.94, 0.18, 0.11, 0.18))
    head = skin(parts, "head", "ours_blanc", 1200, 0.015, 3)
    for s in (1, -1):
        decal(head, (s * 0.195, -0.4, 0.95), oval(0.085, 0.085), "head", "ours_gris", th=0.008, sink=0.025, reach=0.3, rings=3)
    mz = merged([B(0, -0.52, 0.69, 0.25, 0.2, 0.17), B(0, -0.48, 0.68, 0.24, 0.17, 0.17)], 0.011, 420, 3)
    mt = surface(mz)
    emit(mz, "head", "ours_blanc", True, 75)
    emit(B(0, on_front(mt, 0, 0.725).y - 0.002, 0.726, 0.11, 0.07, 0.072), "head", "ours_gris")
    line(mt, [(0, 0.7), (0, 0.66)], 0.0075, "head")
    smile(mt, 0.668, 0.1, 0.028, "head", 0.0075)
    eyes(head, 0.11, 0.805, 0.1, 0.115, "head", turn=18, look=0.04)
    for s in (1, -1):
        line(head, [(s * 0.065, 0.882), (s * 0.11, 0.897), (s * 0.155, 0.882)], 0.009, "head", "ours_gris")
    four_legs("ours_blanc", 0.22, -0.2, 0.37, 0.4, 0.155, 0.098, (0.24, 0.29, 0.15), tris=250, toes=True)


# ---------------------------------------------------------------- girafe : long cou, taches, cils, sourire
def spot(tree, at, r, bone, turn=0.0, mat="girafe_brun"):
    hit, normal = tree.find_nearest(V(at))[:2]
    pts = []
    for i in range(8):
        a = turn + 2 * math.pi * i / 8
        k = r * (1 + 0.2 * math.sin(3 * a + turn * 5) + 0.08 * math.cos(2 * a))
        pts.append((math.cos(a) * k, math.sin(a) * k))
    decal(tree, hit, pts, bone, mat, th=0.0045, direction=normal, rings=2, sink=0.012, reach=0.11, split=1)


def girafe():
    L.model("girafe", {"body": (0, 0.06, 0.42), "head": (0, -0.11, 0.49), "tail": (0, 0.27, 0.46),
                       **leg_bones(0.095, -0.09, 0.21, 0.37)})
    body = skin([B(0, 0.07, 0.43, 0.34, 0.46, 0.28), B(0, -0.07, 0.47, 0.28, 0.24, 0.27)], "body", "girafe_jaune", 650, 0.011)
    for s in (1, -1):
        for i, (y, z, r) in enumerate(((-0.08, 0.47, 0.036), (0.02, 0.425, 0.043), (0.07, 0.5, 0.034), (0.15, 0.45, 0.042),
                                       (0.21, 0.4, 0.028))):
            spot(body, (s * 0.24, y, z), r * 1.15, "body", i * 1.3 + s)
    for i, y in enumerate((-0.02, 0.1, 0.2)):
        spot(body, (0.012 * (-1) ** i, y, 0.66), 0.044, "body", i * 2.1)
    neck = [(0, -0.07, 0.45), (0, -0.14, 0.56), (0, -0.19, 0.68), (0, -0.23, 0.81)]
    ears = [tube([(s * 0.08, -0.22, 0.89), (s * 0.18, -0.21, 0.91), (s * 0.26, -0.2, 0.885)], [0.03, 0.045, 0.007], 10)
            for s in (1, -1)]
    head = skin([tube(neck, [0.115, 0.085, 0.07, 0.072], 16, 4), B(0, -0.26, 0.87, 0.25, 0.21, 0.19),
                 B(0, -0.33, 0.83, 0.17, 0.18, 0.12), *ears], "head", "girafe_jaune", 1300, 0.0095, 3)
    for k, (t, a) in enumerate(((0.12, 40), (0.2, 150), (0.27, -30), (0.36, 80), (0.42, -100), (0.5, 20), (0.56, 135),
                                (0.63, -55), (0.7, 70), (0.76, -125), (0.3, 180 + 35), (0.55, 215))):
        path = L.catmull(neck, 12)
        p = path[int(t * (len(path) - 1))]
        d = V((math.sin(math.radians(a)), -math.cos(math.radians(a)), 0))
        spot(head, p + d * 0.11, 0.035 - 0.01 * t, "head", k * 0.9)
    for i in range(9):  # crinière
        path = L.catmull(neck, 8)
        p = path[int((0.14 + i * 0.096) * (len(path) - 1))]
        q = head.ray_cast(p, V((0, 0.93, 0.36)).normalized())[0]
        q = q or head.find_nearest(p + V((0, 0.08, 0.03)))[0]
        emit(B(0, q.y + 0.005, q.z, 0.036, 0.056, 0.064, 1), "head", "girafe_brun")
    for s in (1, -1):
        emit(tube([(s * 0.045, -0.235, 0.94), (s * 0.065, -0.23, 1.02)], [0.018, 0.016], 8, 2), "head", "girafe_jaune")
        emit(B(s * 0.068, -0.229, 1.04, 0.062, sub=2), "head", "girafe_brun")
        line(head, [(s * 0.17, 0.902), (s * 0.215, 0.897)], 0.008, "head", "girafe_brun")
    mz = B(0, -0.395, 0.81, 0.17, 0.14, 0.105)
    mt = surface(mz)
    emit(mz, "head", "girafe_museau", True, 75)
    for s in (1, -1):
        emit(B(s * 0.036, on_front(mt, s * 0.036, 0.828).y + 0.002, 0.828, 0.022, 0.016, 0.018, 2), "head", NOIR)
    smile(mt, 0.797, 0.095, 0.02, "head", 0.0058)
    eyes(head, 0.064, 0.898, 0.092, 0.108, "head", turn=24, lift=0.44, look=0.05)
    for s in (1, -1):  # cils
        e = on_front(head, s * 0.066, 0.92)
        for k, (dx, dz) in enumerate(((0.035, 0.022), (0.02, 0.034), (0.002, 0.04))):
            emit(tube([(s * (0.068 + dx * 0.7), e.y - 0.048, 0.928 + dz * 0.5), (s * (0.07 + dx * 1.6), e.y - 0.058,
                      0.934 + dz * 1.2)], [0.0065, 0.003], 5, 1), "head", NOIR)
    emit(tube([(0, 0.25, 0.47), (0, 0.32, 0.4), (0, 0.335, 0.29)], [0.016, 0.012, 0.01], 8, 3), "tail", "girafe_brun")
    emit(tube([(0, 0.335, 0.3), (0, 0.345, 0.24), (0, 0.34, 0.2)], [0.012, 0.033, 0.004], 10, 3), "tail", "girafe_brun")
    for side, s in SIDES:
        for tag, y in (("F", -0.09), ("B", 0.21)):
            bm = merged([tube([(s * 0.08, y, 0.42), (s * 0.095, y, 0.22), (s * 0.098, y, 0.05)], [0.066, 0.042, 0.037], 10),
                         B(s * 0.095, y, 0.22, 0.096), lathe([(0, 0), (0.058, 0.004), (0.048, 0.062), (0, 0.068)], 12,
                                                             (s * 0.098, y - 0.008, 0))], 0.0075, 220, 2, floor=0.0)
            emit(bm, "leg" + tag + side, "girafe_jaune", True, 60)


# ---------------------------------------------------------------- éléphant : grandes oreilles, trompe en S, défenses
def elephant():
    L.model("elephant", {"body": (0, 0.14, 0.52), "head": (0, -0.2, 0.66), "trunk": (0, -0.51, 0.56), "tail": (0, 0.58, 0.63),
                         **leg_bones(0.23, -0.14, 0.42, 0.38)})
    skin([B(0, 0.17, 0.57, 0.7, 0.78, 0.6), B(0, -0.04, 0.6, 0.62, 0.45, 0.58), B(0, 0.36, 0.52, 0.6, 0.5, 0.52)],
         "body", "elephant_gris", 850, 0.022)
    parts = [B(0, -0.36, 0.72, 0.54, 0.46, 0.52), B(0, -0.34, 0.88, 0.36, 0.34, 0.24), B(0, -0.5, 0.6, 0.26, 0.2, 0.24),
             tube([(0, -0.355, 0.94), (0.0, -0.37, 1.01), (0.05, -0.39, 1.035)], [0.028, 0.016, 0.004], 6)]
    for s in (1, -1):
        parts += [B(s * 0.42, -0.24, 0.73, 0.4, 0.085, 0.54, rot=(0, s * -8, s * 16)),
                  B(s * 0.28, -0.27, 0.74, 0.2, 0.1, 0.42, rot=(0, 0, s * 10))]
    head = skin(parts, "head", "elephant_gris", 1800, 0.016, 3)
    for s in (1, -1):
        decal(head, (s * 0.455, -0.6, 0.725), oval(0.24, 0.39, tilt=s * 6), "head", "elephant_rose", th=0.01,
              direction=(s * 0.28, -1, 0), sink=0.03, reach=0.5, rings=4)
        emit(tube([(s * 0.11, -0.49, 0.57), (s * 0.165, -0.6, 0.45), (s * 0.19, -0.7, 0.42), (s * 0.19, -0.77, 0.48)],
                  [0.048, 0.038, 0.027, 0.008], 10, 4), "head", "ivoire")
        decal(head, (s * 0.19, -0.6, 0.63), oval(0.085, 0.052), "head", "elephant_rose", th=0.006, direction=(s * 0.45, -1, 0),
              sink=0.02, reach=0.4, rings=2)
    eyes(head, 0.13, 0.755, 0.13, 0.15, "head", turn=18)
    for s in (1, -1):
        line(head, [(s * 0.08, 0.857), (s * 0.135, 0.877), (s * 0.19, 0.862)], 0.0095, "head")
    path = [(0, -0.47, 0.63), (0, -0.62, 0.5), (0, -0.66, 0.33), (0, -0.66, 0.2), (0, -0.74, 0.13), (0, -0.83, 0.17),
            (0, -0.85, 0.27)]
    trunk = tube(path, [0.115, 0.095, 0.074, 0.062, 0.054, 0.046, 0.044], 16, 6)
    emit(trunk, "trunk", "elephant_gris", True, 75)
    full = L.catmull(path, 6)
    for i, r in ((10, 0.082), (14, 0.072), (18, 0.064), (22, 0.059)):  # plis de la trompe
        d = (full[i + 1] - full[i - 1]).normalized()
        rot = tuple(math.degrees(a) for a in d.to_track_quat("Z", "Y").to_euler())
        emit(L.ring(r - 0.002, 0.0085, full[i], rot, n=18, m=6), "trunk", "elephant_gris")
    emit(tube([(0, 0.56, 0.64), (0, 0.65, 0.54), (0, 0.66, 0.4)], [0.03, 0.022, 0.018], 8, 3), "tail", "elephant_gris")
    emit(tube([(0, 0.66, 0.42), (0, 0.675, 0.33), (0, 0.66, 0.27)], [0.022, 0.052, 0.006], 10, 3), "tail", "elephant_gris")
    for side, s in SIDES:
        for tag, y in (("F", -0.14), ("B", 0.42)):
            bm = merged([tube([(s * 0.2, y, 0.45), (s * 0.23, y, 0.24), (s * 0.235, y, 0.09)], [0.125, 0.1, 0.108], 12),
                         lathe([(0, 0), (0.128, 0.008), (0.122, 0.07), (0.1, 0.12), (0, 0.12)], 18, (s * 0.235, y, 0))],
                        0.015, 230, 2, floor=0.0)
            emit(bm, "leg" + tag + side, "elephant_gris", True, 60)
            if tag == "F":
                for x in (-0.06, 0, 0.06):
                    emit(B(s * 0.235 + x, y - 0.122 + abs(x) * 0.35, 0.04, 0.05, 0.035, 0.055, 2), "leg" + tag + side,
                         "elephant_gris")


# ---------------------------------------------------------------- aigle : tête blanche, bec crochu, ailes à plumes étagées
def wing_point(s, shoulder, u, v, lift=0.0):
    """Plan d'aile : u vers l'extérieur, v vers le bord d'attaque (haut et avant)."""
    return V((s * (shoulder[0] + u), shoulder[1] - v * 0.5 + u * 0.1 - lift, shoulder[2] + v * 0.82 + u * 0.3))


def feather(P, base, tip, width, lift, th=0.022):
    (u0, v0), (u1, v1) = base, tip
    du, dv = u1 - u0, v1 - v0
    n = math.hypot(du, dv)
    a, b = -dv / n * width / 2, du / n * width / 2
    at = lambda t, k: P(u0 + du * t + a * k, v0 + dv * t + b * k, lift)
    pts = [at(0, 0.7), at(0.55, 1), at(0.85, 0.85), at(1.0, 0.25), at(1.0, -0.25), at(0.85, -0.85), at(0.55, -1), at(0, -0.7)]
    return slab(pts, th, (0, -0.85, -0.5), 0.007)


def aigle():
    sh = (0.17, 0.04, 0.58)
    L.model("aigle", {"body": (0, 0.05, 0.45), "head": (0, -0.14, 0.64), "wingL": (0.19, 0.04, 0.58),
                      "wingR": (-0.19, 0.04, 0.58), "tail": (0, 0.3, 0.36), "legFL": (0.13, 0.02, 0.25),
                      "legFR": (-0.13, 0.02, 0.25)})
    skin([B(0, 0.04, 0.45, 0.46, 0.48, 0.5), B(0, -0.07, 0.55, 0.4, 0.34, 0.38), B(0, 0.2, 0.37, 0.3, 0.36, 0.28),
          B(0.11, 0.02, 0.28, 0.2), B(-0.11, 0.02, 0.28, 0.2)], "body", "aigle_brun", 750, 0.016)
    parts = [B(0, -0.19, 0.79, 0.37, 0.36, 0.36), B(0, -0.15, 0.69, 0.33, 0.3, 0.2)]
    for k in range(9):  # collerette blanche en pointes
        a = math.radians(-160 + k * 40)
        dx, dy = math.sin(a), -math.cos(a)
        parts.append(tube([(dx * 0.11, -0.13 + dy * 0.09, 0.69), (dx * 0.19, -0.12 + dy * 0.16, 0.6)], [0.065, 0.006], 8, 3))
    parts.append(tube([(0, -0.14, 0.93), (0, -0.09, 0.99), (0, -0.0, 0.99)], [0.045, 0.028, 0.005], 8))
    head = skin(parts, "head", "aigle_blanc", 1200, 0.012, 3)
    emit(tube([(0, -0.31, 0.765), (0, -0.44, 0.77), (0, -0.5, 0.735), (0, -0.5, 0.665)], [0.08, 0.064, 0.042, 0.006], 14, 5),
         "head", "aigle_jaune")
    emit(tube([(0, -0.3, 0.695), (0, -0.39, 0.675), (0, -0.445, 0.68)], [0.05, 0.034, 0.01], 10, 3), "head", "aigle_jaune")
    eyes(head, 0.085, 0.825, 0.11, 0.115, "head", turn=24, look=0.05)
    for s in (1, -1):  # arcades sévères
        p = [on_front(head, s * x, z, 0.036) for x, z in ((0.022, 0.858), (0.09, 0.898), (0.155, 0.905))]
        emit(tube(p, [0.012, 0.026, 0.012], 8, 3), "head", "aigle_sombre")
    for side, s in SIDES:
        P = lambda u, v, lift=0.0, s=s: wing_point(s, sh, u, v, lift)
        arm = tube([P(-0.04, 0.0), P(0.18, 0.13), P(0.4, 0.17), P(0.55, 0.14)], [0.065, 0.06, 0.042, 0.022], 10, 3)
        emit(arm, "wing" + side, "aigle_brun")
        for i, (base, tip) in enumerate((((0.5, 0.13), (0.76, 0.24)), ((0.5, 0.11), (0.82, 0.11)), ((0.47, 0.09), (0.8, -0.02)),
                                         ((0.42, 0.09), (0.72, -0.13)), ((0.36, 0.09), (0.58, -0.22)))):
            emit(feather(P, base, tip, 0.11, -0.012 * i), "wing" + side, "aigle_sombre")
        for i, u in enumerate((0.34, 0.24, 0.14, 0.04)):  # rémiges secondaires
            emit(feather(P, (u + 0.0, 0.1), (u + 0.1, -0.23 + 0.012 * i), 0.13, -0.008 * i), "wing" + side, "aigle_sombre")
        for i, u in enumerate((0.46, 0.36, 0.26, 0.16, 0.06)):  # couvertures, un étage au-dessus
            emit(feather(P, (u - 0.01, 0.13), (u + 0.08, -0.05), 0.135, 0.028 - 0.004 * i, 0.028), "wing" + side, "aigle_brun")
    for k, x in enumerate((-2, -1, 0, 1, 2)):
        a = math.radians(x * 17)
        pts = [(x * 0.02, 0.25, 0.4), (math.sin(a) * 0.2, 0.42, 0.34 + 0.006 * k), (math.sin(a) * 0.34, 0.55, 0.3)]
        t = tube(pts, [0.035, 0.075, 0.05], 10, 3)
        for v in t.verts:
            v.co.z = 0.35 + (v.co.z - 0.35) * 0.6 - x * x * 0.004
        emit(t, "tail", "aigle_blanc")
    for side, s in SIDES:
        parts = [tube([(s * 0.12, 0.02, 0.27), (s * 0.13, -0.01, 0.1), (s * 0.13, -0.02, 0.05)], [0.05, 0.035, 0.035], 10),
                 B(s * 0.13, -0.02, 0.045, 0.09, 0.09, 0.075)]
        for dx, dy in ((-0.085, -0.11), (0, -0.14), (0.085, -0.11), (0, 0.09)):
            parts.append(tube([(s * 0.13, -0.02, 0.045), (s * 0.13 + dx * 0.7, -0.02 + dy * 0.7, 0.045),
                               (s * 0.13 + dx, -0.02 + dy, 0.015)], [0.033, 0.027, 0.01], 8, 3))
        emit(merged(parts, 0.008, 330, 1, floor=0.0), "legF" + side, "aigle_jaune", True, 70)


# ---------------------------------------------------------------- dragon : cornes, plaques, ailes membraneuses, queue à piques
def dragon():
    sh = (0.14, 0.07, 0.57)
    L.model("dragon", {"body": (0, 0.05, 0.4), "head": (0, -0.14, 0.55), "wingL": (0.15, 0.08, 0.58),
                       "wingR": (-0.15, 0.08, 0.58), "tail": (0, 0.28, 0.33), **leg_bones(0.17, -0.1, 0.22, 0.25)})
    body = skin([B(0, 0.07, 0.37, 0.43, 0.5, 0.42), B(0, -0.06, 0.45, 0.36, 0.34, 0.4),
                 tube([(0, -0.07, 0.48), (0, -0.17, 0.62), (0, -0.2, 0.7)], [0.13, 0.09, 0.085], 14, 4)],
                "body", "dragon_violet", 900, 0.014)
    for i, (z, w, h) in enumerate(((0.555, 0.13, 0.05), (0.49, 0.18, 0.055), (0.42, 0.23, 0.062), (0.345, 0.25, 0.064),
                                   (0.27, 0.22, 0.062), (0.205, 0.15, 0.05))):
        decal(body, (0, -0.6, z), [(-w / 2, h * 0.5), (-w * 0.2, h * 0.36), (w * 0.2, h * 0.36), (w / 2, h * 0.5),
                                   (w * 0.46, -h * 0.3), (w * 0.2, -h * 0.55), (-w * 0.2, -h * 0.55), (-w * 0.46, -h * 0.3)],
              "body", "dragon_orange", th=0.016, sink=0.025, reach=0.8, rings=3, split=2)
    for y, z, h in ((-0.09, 0.7, 0.075), (0.04, 0.6, 0.1), (0.16, 0.56, 0.095), (0.27, 0.49, 0.08)):
        p = body.find_nearest(V((0, y + 0.03, z + 0.05)))[0]
        emit(tube([p + V((0, -0.01, -0.035)), p + V((0, 0.02, h * 0.45)), p + V((0, 0.075, h * 0.8))], [0.04, 0.026, 0.003], 8, 2),
             "body", "dragon_orange")
    parts = [B(0, -0.24, 0.775, 0.34, 0.29, 0.25), B(0, -0.39, 0.735, 0.21, 0.25, 0.14), B(0, -0.45, 0.75, 0.2, 0.13, 0.12),
             B(0, -0.34, 0.69, 0.22, 0.22, 0.09)]
    for s in (1, -1):
        parts += [B(s * 0.085, -0.31, 0.845, 0.15, 0.13, 0.11), B(s * 0.062, -0.485, 0.775, 0.065),
                  tube([(s * 0.12, -0.23, 0.74), (s * 0.22, -0.19, 0.75), (s * 0.27, -0.14, 0.79)], [0.07, 0.035, 0.004], 8),
                  tube([(s * 0.13, -0.21, 0.79), (s * 0.23, -0.16, 0.85), (s * 0.29, -0.09, 0.89)], [0.055, 0.026, 0.004], 8)]
    head = skin(parts, "head", "dragon_violet", 1600, 0.011, 3)
    eyes(head, 0.082, 0.835, 0.115, 0.115, "head", turn=22, look=0.03, white="dragon_orange", iris=0.56)
    for s in (1, -1):
        p = [on_front(head, s * x, z, 0.038) for x, z in ((0.022, 0.868), (0.085, 0.907), (0.148, 0.912))]
        emit(tube(p, [0.012, 0.026, 0.014], 8, 3), "head", "dragon_violet")
        emit(B(s * 0.065, -0.512, 0.787, 0.028, 0.02, 0.022, 2), "head", NOIR)
        horn = [(s * 0.09, -0.21, 0.86), (s * 0.16, -0.14, 0.97), (s * 0.23, -0.04, 0.95), (s * 0.27, -0.06, 0.84),
                (s * 0.29, -0.15, 0.82), (s * 0.31, -0.18, 0.89)]
        emit(tube(horn, [0.058, 0.05, 0.04, 0.03, 0.019, 0.004], 10, 4), "head", "dragon_orange")
    line(head, [(-0.082, 0.722), (-0.045, 0.703), (0, 0.7), (0.045, 0.703), (0.082, 0.722)], 0.0065, "head")
    for s in (1, -1):
        p = on_front(head, s * 0.05, 0.701)
        emit(lathe([(0, -0.045), (0.012, -0.02), (0.018, 0), (0.011, 0.01)], 10, (p.x, p.y - 0.008, 0.703)), "head", "dragon_orange")
    emit(tube([(0, -0.3, 0.9), (0, -0.33, 0.95), (0, -0.3, 0.975)], [0.035, 0.018, 0.003], 8, 3), "head", "dragon_orange")
    for side, s in SIDES:
        P = lambda u, v, lift=0.0, s=s: wing_point(s, sh, u, v, lift)
        wrist, tips = (0.33, 0.3), [(0.8, 0.33), (0.74, 0.01), (0.51, -0.13)]
        edge = [(-0.04, 0.03), (0.13, 0.19), wrist, (0.56, 0.4), tips[0]]
        def scallop(a, b, sag, n=6):
            mx, my = (a[0] + b[0]) / 2, (a[1] + b[1]) / 2
            cx, cy = mx + (wrist[0] - mx) * sag, my + (wrist[1] - my) * sag
            return [((1 - t) ** 2 * a[0] + 2 * t * (1 - t) * cx + t * t * b[0],
                     (1 - t) ** 2 * a[1] + 2 * t * (1 - t) * cy + t * t * b[1]) for t in (i / n for i in range(1, n + 1))]
        edge += scallop(tips[0], tips[1], 0.42) + scallop(tips[1], tips[2], 0.45) + scallop(tips[2], (0.01, -0.12), 0.45)
        emit(slab([P(u, v) for u, v in edge], 0.016, (0, -0.85, -0.5)), "wing" + side, "dragon_aile")
        emit(tube([P(-0.03, 0.01), P(0.14, 0.2, 0.01), P(*wrist, 0.012)], [0.06, 0.042, 0.037], 10, 3), "wing" + side, "dragon_aile")
        for tx, ty in tips:
            emit(tube([P(*wrist, 0.012), P((wrist[0] + tx) / 2, (wrist[1] + ty) / 2 + 0.035, 0.012), P(tx, ty, 0.004)],
                      [0.031, 0.021, 0.005], 8, 3), "wing" + side, "dragon_aile")
        emit(tube([P(*wrist, 0.012), P(0.345, 0.39, 0.012), P(0.4, 0.43, 0.012)], [0.028, 0.017, 0.002], 8, 3), "wing" + side,
             "dragon_aile")
    tail = [(0, 0.25, 0.34), (0.02, 0.46, 0.2), (0.14, 0.62, 0.14), (0.33, 0.66, 0.2), (0.44, 0.59, 0.34)]
    tt = skin([tube(tail, [0.13, 0.095, 0.07, 0.048, 0.03], 14, 5)], "tail", "dragon_violet", 520, 0.012, 2)
    full = L.catmull(tail, 8)
    for i, h in ((8, 0.095), (14, 0.08), (19, 0.068), (24, 0.055)):
        p = full[i]
        top = tt.ray_cast(p, V((0, 0, 1)))[0] or p
        d = (full[i + 1] - full[i - 1]).normalized()
        emit(tube([top - V((0, 0, 0.022)), top + V((0, 0, h * 0.5)) + d * 0.02, top + V((0, 0, h * 0.8)) + d * 0.06],
                  [0.032, 0.02, 0.002], 8, 2), "tail", "dragon_orange")
    end = full[-1]
    a, d = V(end), (full[-1] - full[-4]).normalized()
    side = d.cross(V((0, 1, 0))).normalized()
    emit(slab([a - d * 0.01, a + side * 0.1 + d * 0.02, a + d * 0.19, a - side * 0.1 + d * 0.02], 0.035,
              d.cross(side), 0.01), "tail", "dragon_orange")
    for side_, s in SIDES:
        for tag, y, r, paw in (("F", -0.13, 0.072, (0.13, 0.17, 0.095)), ("B", 0.2, 0.1, (0.15, 0.23, 0.1))):
            bone = "leg" + tag + side_
            leg(bone, "dragon_violet", (s * 0.15, y, 0.29 if tag == "B" else 0.31), (s * 0.19, y - 0.04), r, 0.05, paw, 250,
                toes=True)


# ---------------------------------------------------------------- fantôme : goutte ronde, bas ondulé, petites mains
def fantome():
    L.model("fantome", {"body": (0, 0, 0.45), "armL": (0.28, -0.02, 0.46), "armR": (-0.28, -0.02, 0.46)})
    n, waves = 60, 6
    profile = [(0.2, 0.2), (0.32, 0.1), (0.372, 0.055), (0.394, 0.09), (0.392, 0.16), (0.384, 0.22), (0.372, 0.3),
               (0.36, 0.44), (0.368, 0.58), (0.352, 0.72), (0.3, 0.85), (0.21, 0.94), (0.11, 0.99), (0, 1.0)]
    bm = lathe(profile, n)
    for v in bm.verts:  # ourlet ondulé
        if v.co.z < 0.29:
            a = math.atan2(v.co.y, v.co.x)
            k = min(1.0, (0.3 - v.co.z) / 0.24)
            w = math.cos(waves * (a + math.pi / 2))
            v.co.z += -0.06 * w * k
            v.co.x *= 1 + 0.09 * w * k
            v.co.y *= 1 + 0.09 * w * k
    bm.normal_update()
    tree = surface(bm)
    emit(bm, "body", "fantome_corps", True, 70)
    emit(tube([(0, 0.0, 0.97), (0.01, 0.0, 1.07), (0.08, 0.0, 1.12), (0.16, 0, 1.08)], [0.075, 0.05, 0.03, 0.008], 12, 4),
         "body", "fantome_corps")
    eyes(tree, 0.135, 0.66, 0.18, 0.235, "body", turn=18, lift=0.3, look=0.05)
    mouth = [(-0.11, 0.035), (-0.05, 0.015), (0.05, 0.015), (0.11, 0.035), (0.085, -0.035), (0.035, -0.075), (-0.035, -0.075),
             (-0.085, -0.035)]
    decal(tree, (0, -0.6, 0.47), mouth, "body", NOIR, th=0.008, sink=0.04, reach=0.5, rings=3)
    decal(tree, (0, -0.6, 0.47), oval(0.085, 0.042, cy=-0.04), "body", "fantome_joue", th=0.014, sink=0.02, reach=0.5, rings=2)
    for s in (1, -1):
        decal(tree, (s * 0.24, -0.5, 0.51), oval(0.11, 0.062), "body", "fantome_joue", th=0.008, direction=(s * 0.7, -1, 0),
              sink=0.03, reach=0.4, rings=3)
    for side, s in SIDES:
        arm = merged([tube([(s * 0.3, -0.02, 0.48), (s * 0.44, -0.07, 0.44), (s * 0.52, -0.12, 0.48)], [0.085, 0.07, 0.062], 12),
                      B(s * 0.51, -0.13, 0.535, 0.055, 0.055, 0.08)], 0.012, 320, 3)
        emit(arm, "arm" + side, "fantome_corps", True, 75)


ALL = [souris, lapin, mouton, renard, singe, sanglier, pingouin, ours, girafe, elephant, aigle, dragon, fantome]
NAMES = [f.__name__ for f in ALL]


def build(only=None):
    names = []
    for fn in ALL:
        if only is None or fn.__name__ in only:
            fn()
            fit(fn.__name__)
            slim(fn.__name__)
            names.append(fn.__name__)
    return L.finalize(names)


# ---------------------------------------------------------------- aperçus
TITLES = {"souris": "Souris", "lapin": "Lapin", "mouton": "Mouton", "renard": "Renard", "singe": "Singe",
          "sanglier": "Sanglier", "pingouin": "Pingouin", "ours": "Ours", "girafe": "Girafe", "elephant": "Éléphant",
          "aigle": "Aigle", "dragon": "Dragon", "fantome": "Fantôme"}


def shown(info, name, x, unit, rz=25, pose=None, text=True, y=0.0):
    """Copie d'un modèle ramenée à `unit` de haut, pour des planches à taille égale."""
    k = unit / HEIGHTS[name]
    key = f"{name}@{unit}"
    if key not in info:
        parts = []
        for p in info[name]["parts"]:
            ob = p["ob"].copy(); ob.data = ob.data.copy(); ob.data.transform(Matrix.Scale(k, 4))
            parts.append(dict(p, ob=ob, lo=p["lo"] * k, hi=p["hi"] * k))
        info[key] = {"bones": {b: dict(d, pivot_bl=d["pivot_bl"] * k) for b, d in info[name]["bones"].items()}, "parts": parts}
    return (key, TITLES[name] if text else "", x, pose, rz)


def sheets(info, what, samples):
    out = ROOT + "/assets/apercus"
    rows4 = [["souris", "lapin", "mouton", "renard", "singe"], ["sanglier", "pingouin", "ours", "fantome"],
             ["girafe", "elephant", "aigle", "dragon"]]
    widths = {"elephant": 1.3, "aigle": 1.8, "dragon": 1.7, "girafe": 0.9, "sanglier": 1.2, "ours": 1.15}
    if what in ("feuille", "tout"):
        for i, names in enumerate(rows4):
            x, items, back = 0.0, [], []
            for n in names:
                w = widths.get(n, 1.05) * 4.4
                items.append(shown(info, n, x + w / 2, 4, 28))
                back.append(shown(info, n, x + w / 2, 4, 208, text=False))
                x += w
            L.render(info, [(0, items), (19, back)], f"{out}/animaux-{i + 1}.png", samples, 1700, el=15, pad=0.4)
        x, items = 0.0, []
        for n in NAMES:  # à l'échelle du jeu
            w = max(p["hi"].x for p in info[n]["parts"]) - min(p["lo"].x for p in info[n]["parts"])
            items.append((n, TITLES[n], x + w / 2, None, 20))
            x += w + 1.6
        L.render(info, [(0, items)], f"{out}/animaux-echelle.png", samples, 2000, el=8, pad=1)
    if what in ("poses", "tout"):
        legs = lambda a: {"legFL": (a, 0, 0), "legBR": (a, 0, 0), "legFR": (-a, 0, 0), "legBL": (-a, 0, 0)}
        wings = lambda a: {"wingL": (0, a, 0), "wingR": (0, -a, 0)}
        rows = [[("souris", {**legs(40), "head": (0, 0, 35), "tail": (0, 0, 35)}), ("lapin", {**legs(45), "earL": (40, 0, 0), "earR": (-40, 0, 0)}),
                 ("mouton", {**legs(45), "head": (25, 0, -30)}), ("renard", {**legs(45), "head": (0, 0, 40), "tail": (0, 0, -40)}),
                 ("singe", {"armL": (-45, 0, 0), "armR": (45, 0, 0), "legFL": (-45, 0, 0), "legFR": (45, 0, 0), "head": (0, 0, 35)})],
                [("sanglier", {**legs(45), "head": (20, 0, 25)}), ("pingouin", {**wings(-45), "legFL": (-35, 0, 0), "legFR": (35, 0, 0), "head": (0, 0, 35)}),
                 ("ours", {**legs(45), "head": (-20, 0, 30)}), ("fantome", {"armL": (0, -45, 0), "armR": (0, -30, 0)}),
                 ("girafe", {**legs(45), "head": (30, 0, 25)})],
                [("elephant", {**legs(45), "trunk": (-45, 0, 0), "head": (0, 0, 25)}), ("aigle", {**wings(-45), "legFL": (45, 0, 0), "legFR": (45, 0, 0), "head": (0, 0, 30)}),
                 ("aigle", wings(45)), ("dragon", {**wings(40), **legs(45), "head": (0, 0, 35), "tail": (0, 0, 35)})]]
        placed = []
        for r, row in enumerate(rows):
            x, items = 0.0, []
            for n, pose in row:
                w = widths.get(n, 1.1) * 4.6
                items.append(shown(info, n, x + w / 2, 4, 55 if n not in ("aigle", "pingouin", "fantome") else 25, pose))
                x += w
            placed.append(([(n, t, ix - x / 2, p, rz) for n, t, ix, p, rz in items]))
        for r, items in enumerate(placed):
            L.render(info, [(0, items)], f"{out}/animaux-poses-{r + 1}.png", max(12, samples // 2), 1600, el=12, pad=0.4)


if __name__ == "__main__":
    what = sys.argv[1] if len(sys.argv) > 1 else "tout"
    samples = int(sys.argv[2]) if len(sys.argv) > 2 else 40
    only = sys.argv[3].split(",") if len(sys.argv) > 3 else None
    L.reset()
    info = build(only)
    for name in [n for n in NAMES if n in info]:
        ps = info[name]["parts"]
        print(f"{name:9s} tris={sum(p['tris'] for p in ps):5d} max={max(p['tris'] for p in ps):5d} maillages={len(ps):2d} "
              f"h={max(p['hi'].z for p in ps) - min(p['lo'].z for p in ps):.3f}")
    if only:
        items = [shown(info, n, i * 5.5, 4, 28) for i, n in enumerate(only)]
        back = [shown(info, n, i * 5.5, 4, 90, text=False) for i, n in enumerate(only)]
        L.render(info, [(0, items), (11, back)], "/tmp/only.png", samples, min(1600, 520 * len(only) + 200), el=12, pad=0.4)
    elif what != "rien":
        sheets(info, what, samples)
