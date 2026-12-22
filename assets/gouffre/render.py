"""Aperçus. ~/work/bl/bin/python assets/gouffre/render.py monstres|decor|poses [échantillons]"""
import bpy, math, os, sys
from mathutils import Vector, Matrix
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import build_gouffre as B

OUT = B.ROOT + "/assets/apercus"
info = B.build()
sc = None


def hide_sources():
    for c in bpy.context.scene.collection.children:
        bpy.context.view_layer.layer_collection.children[c.name].exclude = True


def inst(name, loc, rz=0, pose=None, scale=1):
    """pose = {os: (rx, ry, rz) en degrés} autour du pivot (repère Blender)."""
    base = Matrix.Translation(loc) @ Matrix.Rotation(math.radians(rz), 4, "Z") @ Matrix.Scale(scale, 4)
    for p in info[name]:
        ob = p["ob"].copy()
        m = Matrix.Identity(4)
        if pose and p["bone"] in pose:
            pv = B.BONES[name][p["bone"]]
            m = Matrix.Translation(pv) @ B.T(rot=pose[p["bone"]]) @ Matrix.Translation(-pv)
        ob.matrix_world = base @ m
        bpy.context.scene.collection.objects.link(ob)


def sun(energy, color, rot, angle=8):
    l = bpy.data.lights.new("s", "SUN"); l.energy = energy; l.color = color; l.angle = math.radians(angle)
    o = bpy.data.objects.new("s", l); bpy.context.scene.collection.objects.link(o)
    o.rotation_euler = tuple(math.radians(a) for a in rot)


def setup(w, h, samples, top, bottom, floor):
    s = bpy.context.scene
    s.render.engine = "CYCLES"; s.cycles.samples = samples; s.cycles.use_denoising = True
    s.render.resolution_x, s.render.resolution_y = w, h
    s.view_settings.view_transform = "Standard"
    wo = bpy.data.worlds.new("w"); s.world = wo; wo.use_nodes = True
    nt = wo.node_tree; bg = nt.nodes["Background"]
    bg.inputs["Color"].default_value = (*B.lin(bottom), 1); bg.inputs["Strength"].default_value = 0.9
    sun(2.7, (1.0, 0.93, 0.84), (48, 0, -30))
    sun(0.9, (0.62, 0.72, 1.0), (68, 0, 62))
    sun(2.2, (0.66, 0.5, 1.0), (-52, 0, 28))  # contre-jour
    me = bpy.data.meshes.new("f"); k = 900
    me.from_pydata([(-k, -k, -0.03), (k, -k, -0.03), (k, k, -0.03), (-k, k, -0.03)], [], [(0, 1, 2, 3)])
    m = bpy.data.materials.new("_floor"); m.use_nodes = True
    p = m.node_tree.nodes["Principled BSDF"]; p.inputs["Base Color"].default_value = (*B.lin(floor), 1)
    p.inputs["Roughness"].default_value = 0.95; p.inputs["Specular IOR Level"].default_value = 0.1
    me.materials.append(m)
    s.collection.objects.link(bpy.data.objects.new("f", me))


def camera(ortho, el):
    cam = bpy.data.cameras.new("c"); cam.type = "ORTHO"; cam.ortho_scale = ortho; cam.clip_end = 3000
    o = bpy.data.objects.new("c", cam); bpy.context.scene.collection.objects.link(o)
    e = math.radians(el)
    d = Vector((0, -math.cos(e), math.sin(e)))
    o.location = d * 500
    o.rotation_euler = (-d).to_track_quat("-Z", "Y").to_euler()
    bpy.context.scene.camera = o
    return o


def label(text, loc, size, cam):
    cu = bpy.data.curves.new("t", "FONT"); cu.body = text; cu.size = size; cu.align_x = "CENTER"
    m = bpy.data.materials.get("_txt")
    if not m:
        m = bpy.data.materials.new("_txt"); m.use_nodes = True
        nt = m.node_tree; em = nt.nodes.new("ShaderNodeEmission"); em.inputs[0].default_value = (0.9, 0.9, 1.0, 1)
        nt.links.new(em.outputs[0], nt.nodes["Material Output"].inputs[0])
    cu.materials.append(m)
    ob = bpy.data.objects.new("t", cu); bpy.context.scene.collection.objects.link(ob)
    ob.location = loc; ob.rotation_euler = cam.rotation_euler
    ob.visible_shadow = False; ob.visible_diffuse = False; ob.visible_glossy = False


def sheet(rows, path, width, height, samples, el=14, az=28, floor=(62, 56, 100), bg=(44, 40, 82)):
    """rows = [(hauteur_unités, [(modèle, texte, x, pose, rz)])], coordonnées écran en studs."""
    setup(width, height, samples, bg, bg, floor)
    total_h = sum(h for h, _ in rows)
    view_w = max(max(x for _, _, x, _, _ in items) - min(x for _, _, x, _, _ in items) for _, items in rows)
    e = math.radians(el)
    cam = camera(1, el)
    y, placed = 0.0, []
    for h, items in rows:
        placed.append((y, h, items))
        y -= h / math.sin(e) * 1.0
    xs = [x for _, items in rows for _, _, x, _, _ in items]
    return cam, placed


def grid(rows, path, samples, ortho, width, height, el=14, floor=(70, 62, 112), bg=(46, 40, 86)):
    """Chaque rangée : (y_profondeur, [(modèle, texte, x, pose, rz)])."""
    setup(width, height, samples, bg, bg, floor)
    cam = camera(ortho, el)
    zs = []
    e = math.radians(el)
    for y, items in rows:
        for name, text, x, pose, rz in items:
            z = -min(p["lo"].z for p in info[name]) if name == "grotte_stalactites" else 0
            inst(name, (x, y, z), rz, pose)
            if text:
                front = min(p["lo"].y for p in info[name])
                label(text, (x, y - 8, 0.15), ortho * 0.014, cam)
    up = Vector((0, math.sin(e), math.cos(e)))
    ys = []
    for y, items in rows:
        for name, text, x, pose, rz in items:
            top = max(p["hi"].z for p in info[name]) - (min(p["lo"].z for p in info[name]) if name == "grotte_stalactites" else 0)
            ys += [Vector((0, y, top + 1)).dot(up), Vector((0, y - 9.5, -0.5)).dot(up)]
    mid = (max(ys) + min(ys)) / 2
    cam.location += up * mid
    hide_sources()
    bpy.context.scene.render.filepath = path
    bpy.ops.render.render(write_still=True)


what = sys.argv[1]
samples = int(sys.argv[2]) if len(sys.argv) > 2 else 24
if what == "monstres":
    grid([(34, [("golem", "Golem", -14.5, None, 26), ("roi", "Roi Golem", 8, None, 20)]),
          (0, [("blob", "Blob", -19, None, 22), ("chauve", "Chauve-souris", -10, None, 18), ("mage", "Mage de cristal", 1, None, 22),
               ("coffre", "Coffre", 10.5, None, 32), ("coffre", "Coffre ouvert", 18, {"lid": (-72, 0, 0)}, 32)])],
         OUT + "/gouffre-monstres.png", samples, 46, 1600, 1100, el=13)
elif what == "decor":
    grid([(62, [("grotte_paroi_a", "Paroi A", -30, None, 16), ("grotte_paroi_b", "Paroi B", -7, None, 16),
                 ("grotte_pilier", "Pilier", 11, None, 0), ("portail_arche", "Portail", 30, None, 14)]),
          (0, [("grotte_stalactites", "Stalactites", -33, None, 0), ("grotte_champignons", "Champignons", -18, None, 12),
               ("grotte_cristaux", "Cristaux", -3, None, 10), ("grotte_rochers", "Rochers", 12, None, 16),
               ("grotte_torche", "Torche", 26, None, 0), ("blob", "Blob (échelle)", 36, None, 16)])],
         OUT + "/gouffre-decor.png", samples, 86, 1600, 1000, el=13)
elif what == "poses":
    arms = lambda a, b=0: {"arm_l": (a, b, 0), "arm_r": (a, -b, 0)}
    grid([(46, [("roi", "Roi : bras levés 60°, tête tournée", -22, {**arms(-60), "head": (0, 0, 35), "leg_l": (-30, 0, 0), "leg_r": (30, 0, 0)}, 25),
                ("golem", "Golem : frappe 60°", 4, {**arms(-60), "head": (15, 0, 0), "leg_l": (-35, 0, 0), "leg_r": (35, 0, 0)}, 25),
                ("golem", "Golem : vu de dos", 22, arms(40), 205)]),
          (0, [("chauve", "Ailes hautes", -27, {"wing_l": (0, -55, 0), "wing_r": (0, 55, 0), "head": (0, 0, 40)}, 15),
               ("chauve", "Ailes basses", -16, {"wing_l": (0, 55, 0), "wing_r": (0, -55, 0), "head": (-30, 0, 0)}, 15),
               ("mage", "Mage : bras à 60°", -4, {**arms(-60), "head": (20, 0, 25)}, 22),
               ("mage", "Mage : bras écartés", 8, {**arms(0, -55), "head": (-20, 0, -25), "orb": (0, 0, 60)}, 0),
               ("blob", "Blob : yeux", 18, {"eyes": (0, 0, 20)}, 40), ("coffre", "Couvercle à 100°", 26, {"lid": (-100, 0, 0)}, 55)])],
         OUT + "/gouffre-poses.png", samples, 68, 1600, 1000, el=14)
elif what == "un":
    names = sys.argv[3].split(",")
    x = 0; items = []
    for n in names:
        lo = min(p["lo"].x for p in info[n]); hi = max(p["hi"].x for p in info[n])
        items.append((n, None, x - lo, None, float(os.environ.get("RZ", 20))))
        x += hi - lo + 1.5
    items = [(n, t, px - x / 2, p, r) for n, t, px, p, r in items]
    grid([(0, items)], "/tmp/un.png", samples, max(x * 1.12, 8), 1200, int(os.environ.get("H", 800)), el=float(os.environ.get("EL", 14)))
