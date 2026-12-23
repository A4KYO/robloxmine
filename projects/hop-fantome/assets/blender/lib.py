"""Primitives, matières, registre de modèles et aperçus de Hop Fantôme (bpy en module Python).

Repère : 1 unité = 1 stud, Z en haut, façade -Y, origine au sol au centre. Côté « L » = +X Blender.

Usage dans un fichier (animaux.py, decor.py) :
    import lib as L
    L.materials({"bois": ((150, 88, 48), "Wood")})     # nom -> (sRGB, Enum.Material) ; noms globaux
    L.model("caisse", {"body": (0, 0, 0.5)})           # ouvre un modèle : os -> pivot
    L.emit(L.box((0, 0, 0.5), (1, 1, 1)), "body", "bois")   # coque fermée -> maillage (os, matière)
    info = L.finalize(["caisse"])                      # crée les objets Blender
Script autonome / export : L.reset() (scène vide) puis build() de chaque fichier.

Formes (renvoient un bmesh) : ball, tube, lathe, ring, box, rock, crystal, slab, merged.
Détails : surface(bm) -> BVH, decal (plaque qui épouse la surface), oval, eye.
Manifeste : info[modele] = {"bones": {os: {"pivot": (x,y,z) Roblox, "pivot_bl", "parent"}},
    "parts": [{"name","bone","mat","size","offset" (Roblox),"color" (r,g,b),"material","ob","tris","lo","hi" (Blender)}]}
Aperçu : render(info, rows, path, samples) avec rows = [(y, [(modele, texte, x, pose, rz)])],
pose = {os: (rx, ry, rz) degrés, repère Blender, autour du pivot}.
"""
import bpy, bmesh, math, random
from mathutils import Vector, Matrix, noise
from mathutils.bvhtree import BVHTree

V = Vector
MATS = {}     # nom -> (sRGB, matériau Roblox)
MODELS = {}   # modèle -> {"bones": {os: Vector}, "meshes": {(os, matière): bmesh}}
_cur = None
rng = random.Random(1)


def materials(table):
    for name, spec in table.items():
        spec = (tuple(spec[0]), spec[1])
        if MATS.get(name, spec) != spec:
            raise ValueError(f"matière {name} déjà définie autrement : {MATS[name]}")
        MATS[name] = spec


materials({"oeil_blanc": ((255, 253, 248), "SmoothPlastic"), "oeil_noir": ((28, 20, 46), "SmoothPlastic"),
           "reflet": ((255, 255, 255), "Neon")})


def parent_of(bone):
    if bone == "body" or bone.startswith("leg"):
        return None
    return "head" if bone.startswith("ear") or bone == "trunk" else "body"


def model(name, bones):
    global _cur
    _cur = MODELS[name] = {"bones": {k: V(v) for k, v in bones.items()}, "meshes": {}}
    rng.seed(name)
    noise.seed_set(sum(map(ord, name)) or 1)


def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    MODELS.clear()


def T(pos=(0, 0, 0), rot=(0, 0, 0)):
    rx, ry, rz = (math.radians(a) for a in rot)
    return Matrix.Translation(pos) @ Matrix.Rotation(rz, 4, "Z") @ Matrix.Rotation(ry, 4, "Y") @ Matrix.Rotation(rx, 4, "X")


def emit(bm, bone, mat, smooth=True, angle=50, mtx=None):
    """Coque fermée -> normales vers l'extérieur, lissage, ajout au maillage (os, matière) du modèle courant."""
    assert mat in MATS and bone in _cur["bones"], (bone, mat)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    if bm.calc_volume(signed=True) < 0:
        bmesh.ops.reverse_faces(bm, faces=bm.faces)
    if mtx:
        bm.transform(mtx)
    bm.normal_update()
    for f in bm.faces:
        f.smooth = smooth
    for e in bm.edges:
        e.smooth = not (len(e.link_faces) == 2 and e.calc_face_angle(0) > math.radians(angle))
    dst = _cur["meshes"].setdefault((bone, mat), bmesh.new())
    me = bpy.data.meshes.new("tmp"); bm.to_mesh(me); dst.from_mesh(me)
    bpy.data.meshes.remove(me); bm.free()


# ---------------------------------------------------------------- formes
def ball(pos, size, sub=3, rot=(0, 0, 0)):
    """Ellipsoïde ; size = diamètres ; sub 1..4 (48, 80, 290, 640+ triangles)."""
    bm = bmesh.new()
    if sub >= 4:
        bmesh.ops.create_icosphere(bm, subdivisions=sub, radius=0.5)
    else:
        u, v = {1: (8, 5), 2: (10, 7), 3: (16, 10)}[sub]
        bmesh.ops.create_uvsphere(bm, u_segments=u, v_segments=v, radius=0.5)
    bm.transform(Matrix.Diagonal((*size, 1)))
    bm.transform(T(pos, rot))
    return bm


def catmull(pts, steps):
    pts = [V(p) for p in pts]
    ext = [pts[0] * 2 - pts[1]] + pts + [pts[-1] * 2 - pts[-2]]
    out = []
    for i in range(1, len(ext) - 2):
        p0, p1, p2, p3 = ext[i - 1:i + 3]
        for s in range(steps):
            t = s / steps
            out.append(0.5 * (2 * p1 + (p2 - p0) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t * t
                              + (3 * p1 - p0 - 3 * p2 + p3) * t ** 3))
    out.append(pts[-1])
    return out


def tube(pts, radii, n=10, steps=3, flat=1.0):
    """Tube courbe à rayon variable, bouts arrondis. radii répartis le long ; flat < 1 aplatit la section."""
    path = catmull(pts, steps) if steps > 1 else [V(p) for p in pts]

    def radius(i):
        f = i / (len(path) - 1) * (len(radii) - 1)
        a = int(min(f, len(radii) - 2))
        return radii[a] + (radii[a + 1] - radii[a]) * (f - a)

    last = len(path) - 1
    dirs = [(path[min(i + 1, last)] - path[max(i - 1, 0)]).normalized() for i in range(len(path))]
    stations = [(path[0] - dirs[0] * radius(0) * 0.55, radius(0) * 0.6, 0)]
    stations += [(p, radius(i), i) for i, p in enumerate(path)]
    stations.append((path[-1] + dirs[-1] * radius(last) * 0.55, radius(last) * 0.6, last))
    bm = bmesh.new(); rings = []; up = dirs[0].orthogonal().normalized()
    for p, r, i in stations:
        d = dirs[i]
        up = (up - d * up.dot(d)).normalized()
        side = d.cross(up)
        rings.append([bm.verts.new(p + (up * math.cos(2 * math.pi * k / n) * flat + side * math.sin(2 * math.pi * k / n)) * r)
                      for k in range(n)])
    for a, b in zip(rings, rings[1:]):
        for k in range(n):
            bm.faces.new((a[k], a[(k + 1) % n], b[(k + 1) % n], b[k]))
    bm.faces.new(rings[0][::-1]); bm.faces.new(rings[-1])
    return bm


def lathe(profile, n=20, pos=(0, 0, 0), rot=(0, 0, 0), wave=0.0, lobes=8, sx=1, sy=1):
    """Révolution de [(rayon, z)] ; rayon 0 = pointe. wave = bord ondulé."""
    bm = bmesh.new(); rings = []
    for i, (r, z) in enumerate(profile):
        if r <= 1e-4:
            rings.append([bm.verts.new((0, 0, z))])
            continue
        w = wave * (1 - i / len(profile))
        rings.append([bm.verts.new((r * (1 + w * math.sin(lobes * a)) * math.cos(a) * sx,
                                    r * (1 + w * math.sin(lobes * a)) * math.sin(a) * sy, z))
                      for a in (2 * math.pi * k / n for k in range(n))])
    for a, b in zip(rings, rings[1:]):
        for k in range(n):
            j = (k + 1) % n
            if len(a) == 1: bm.faces.new((a[0], b[j], b[k]))
            elif len(b) == 1: bm.faces.new((a[k], a[j], b[0]))
            else: bm.faces.new((a[k], a[j], b[j], b[k]))
    if len(rings[0]) > 1: bm.faces.new(rings[0][::-1])
    if len(rings[-1]) > 1: bm.faces.new(rings[-1])
    bm.transform(T(pos, rot))
    return bm


def ring(R, r, pos, rot=(0, 0, 0), n=24, m=8, sx=1, sy=1):
    bm = bmesh.new()
    vs = [[bm.verts.new(((R + r * math.cos(b)) * math.cos(a) * sx, (R + r * math.cos(b)) * math.sin(a) * sy, r * math.sin(b)))
           for b in (2 * math.pi * j / m for j in range(m))] for a in (2 * math.pi * i / n for i in range(n))]
    for i in range(n):
        for j in range(m):
            bm.faces.new((vs[i][j], vs[(i + 1) % n][j], vs[(i + 1) % n][(j + 1) % m], vs[i][(j + 1) % m]))
    bm.transform(T(pos, rot))
    return bm


def box(pos, size, rot=(0, 0, 0), bevel=0.12, segments=2):
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1)
    bm.transform(Matrix.Diagonal((*size, 1)))
    if bevel:
        bmesh.ops.bevel(bm, geom=list(bm.edges), offset=min(bevel, min(size) * 0.45), segments=segments,
                        affect="EDGES", profile=0.5, clamp_overlap=True)
    bm.transform(T(pos, rot))
    return bm


def rock(pos, size, rot=(0, 0, 0), jit=0.11, bevel=0.16, bulge=0.10):
    """Bloc taillé : boîte irrégulière, faces bombées, arêtes chanfreinées (tirage : L.rng)."""
    h = [v / 2 for v in size]
    j = lambda: 1 + rng.uniform(-jit, jit)
    bm = bmesh.new()
    for x in (-1, 1):
        for y in (-1, 1):
            for z in (-1, 1):
                bm.verts.new((x * h[0] * j(), y * h[1] * j(), z * h[2] * j()))
    for axis in range(3):
        for s in (-1, 1):
            p = [rng.uniform(-0.25, 0.25) * h[i] for i in range(3)]
            p[axis] = s * h[axis] * (1 + bulge)
            bm.verts.new(p)
    bmesh.ops.convex_hull(bm, input=bm.verts)
    bmesh.ops.delete(bm, geom=[v for v in bm.verts if not v.link_faces], context="VERTS")
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bmesh.ops.dissolve_limit(bm, angle_limit=math.radians(9), verts=bm.verts, edges=bm.edges)
    bmesh.ops.bevel(bm, geom=list(bm.edges), offset=min(size) * bevel, segments=1, affect="EDGES",
                    profile=0.5, clamp_overlap=True)
    bm.transform(T(pos, rot))
    return bm


def crystal(pos, r, h, rot=(0, 0, 0), n=6, tip=0.34):
    """Cristal facetté, base en pos."""
    return lathe([(r * 0.62, 0), (r, h * 0.2), (r * 0.86, h * (1 - tip)), (0, h)], n, pos, rot)


def slab(pts, thickness, normal=(0, 1, 0), bevel=0.0):
    """Polygone 3D (quasi plan) épaissi le long de normal : membranes, oreilles, plumes, panneaux."""
    n = V(normal).normalized() * (thickness / 2)
    bm = bmesh.new()
    a = [bm.verts.new(V(p) - n) for p in pts]
    b = [bm.verts.new(V(p) + n) for p in pts]
    bm.faces.new(a); bm.faces.new(b[::-1])
    for i in range(len(pts)):
        j = (i + 1) % len(pts)
        bm.faces.new((a[j], a[i], b[i], b[j]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    if bevel:
        bmesh.ops.bevel(bm, geom=list(bm.edges), offset=bevel, segments=1, affect="EDGES", profile=0.5, clamp_overlap=True)
    bmesh.ops.triangulate(bm, faces=[f for f in bm.faces if len(f.verts) > 4], ngon_method="EAR_CLIP")
    return bm


def merged(parts, voxel, tris, smooth=4, rough=0.0, scale=0.5, floor=None):
    """Union organique : soude les coques (remaillage voxel), lisse, bruite, réduit à `tris` triangles."""
    src = bmesh.new()
    for p in parts:
        me = bpy.data.meshes.new("p"); p.to_mesh(me); src.from_mesh(me); bpy.data.meshes.remove(me); p.free()
    me = bpy.data.meshes.new("m"); src.to_mesh(me); src.free()
    ob = bpy.data.objects.new("m", me); bpy.context.scene.collection.objects.link(ob)

    def apply(ob):
        dg = bpy.context.evaluated_depsgraph_get()
        new = bpy.data.meshes.new_from_object(ob.evaluated_get(dg))
        old = ob.data; ob.modifiers.clear(); ob.data = new; bpy.data.meshes.remove(old)

    mod = ob.modifiers.new("r", "REMESH"); mod.mode = "VOXEL"; mod.voxel_size = voxel; apply(ob)
    bm = bmesh.new(); bm.from_mesh(ob.data)
    for _ in range(smooth):
        bmesh.ops.smooth_vert(bm, verts=bm.verts, factor=0.5, use_axis_x=True, use_axis_y=True, use_axis_z=True)
    if rough:
        bm.normal_update()
        moves = [(v, v.normal * (noise.noise(v.co * scale) * rough)) for v in bm.verts]
        for v, d in moves:
            v.co += d
    if floor is not None:
        for v in bm.verts:
            v.co.z = max(v.co.z, floor)
    bm.to_mesh(ob.data); bm.free()
    ob.data.calc_loop_triangles()
    n = len(ob.data.loop_triangles)
    if n > tris:
        mod = ob.modifiers.new("d", "DECIMATE"); mod.ratio = tris / n; mod.use_collapse_triangulate = True; apply(ob)
    bm = bmesh.new(); bm.from_mesh(ob.data)
    old = ob.data; bpy.data.objects.remove(ob); bpy.data.meshes.remove(old)
    bmesh.ops.dissolve_degenerate(bm, edges=bm.edges, dist=voxel * 0.02)
    return bm


# ---------------------------------------------------------------- détails posés sur une surface
def surface(bm):
    """BVH d'une coque (à appeler avant emit, qui libère le bmesh)."""
    return BVHTree.FromBMesh(bm)


def oval(w, h, n=14, tilt=0.0, cx=0.0, cy=0.0):
    c, s = math.cos(math.radians(tilt)), math.sin(math.radians(tilt))
    out = []
    for i in range(n):
        a = 2 * math.pi * i / n
        x, y = math.cos(a) * w / 2, math.sin(a) * h / 2
        out.append((cx + x * c - y * s, cy + x * s + y * c))
    return out


def decal(tree, centre, outline, bone, mat, th=0.06, direction=(0, -1, 0), rings=3, sink=0.12, reach=30, split=2):
    """Plaque fermée qui épouse `tree` : contour 2D étoilé (x droite, y haut) projeté le long de -direction."""
    n = V(direction).normalized()
    u = V((0, 0, 1)).cross(n)
    u = u.normalized() if u.length > 1e-3 else V((1, 0, 0))
    v = n.cross(u)
    c = V(centre)
    mid = V((sum(p[0] for p in outline) / len(outline), sum(p[1] for p in outline) / len(outline)))
    pts = []
    for a, b in zip(outline, outline[1:] + outline[:1]):
        for s in range(split):
            pts.append(V(a).lerp(V(b), s / split))

    def project(p):
        o = c + u * p.x + v * p.y + n * reach
        hit = tree.ray_cast(o, -n)
        if hit[0] is None:
            hit = tree.find_nearest(o - n * reach)
        return hit[0]

    loops = [[project(mid.lerp(p, k / rings)) for p in pts] for k in range(1, rings + 1)]
    centre_hit = project(mid)
    bm = bmesh.new()

    def layer(off, taper):
        cv = bm.verts.new(centre_hit + n * off)
        rs = [[bm.verts.new(q + n * (off * (taper if k == rings - 1 else 1))) for q in row] for k, row in enumerate(loops)]
        m = len(pts)
        for i in range(m):
            bm.faces.new((cv, rs[0][i], rs[0][(i + 1) % m]))
        for a, b in zip(rs, rs[1:]):
            for i in range(m):
                bm.faces.new((a[i], b[i], b[(i + 1) % m], a[(i + 1) % m]))
        return rs[-1]

    front = layer(th, 0.4)
    back = layer(-sink, 1.0)
    for i in range(len(pts)):
        j = (i + 1) % len(pts)
        bm.faces.new((front[i], back[i], back[j], front[j]))
    emit(bm, bone, mat, True, 55)


def eye(tree, x, z, w, h, bone, look=(0.0, 0.0), lift=0.35, turn=0.0, white="oeil_blanc", pupil="oeil_noir",
        iris=0.68, lod=0):
    """Grand œil brillant posé sur la face avant de `tree` : globe, pupille, deux reflets. turn = lacet (degrés).
    Renvoie (centre du globe, face avant y)."""
    hit = tree.ray_cast(V((x, -200, z)), V((0, 1, 0)))[0]
    if hit is None:
        hit = tree.find_nearest(V((x, -200, z)))[0]
    d = w * 0.6
    c = V((x, hit.y + d * (0.5 - lift), z))
    R = Matrix.Rotation(math.radians(turn), 3, "Z")
    at = lambda dx, dy, dz: c + R @ V((dx, dy, dz))
    emit(ball(c, (w, d, h), 3 - min(lod, 1), (0, 0, turn)), bone, white)
    px, pz = look[0] * w, look[1] * h
    emit(ball(at(px, -d * 0.36, pz), (w * iris, w * 0.34, h * (iris + 0.04)), 3 - min(lod, 1), (0, 0, turn)), bone, pupil)
    emit(ball(at(px - w * 0.13, -d * 0.36 - w * 0.15, pz + h * 0.14), (w * 0.24, w * 0.12, w * 0.24), 2 - min(lod, 1),
              (0, 0, turn)), bone, "reflet")
    emit(ball(at(px + w * 0.14, -d * 0.36 - w * 0.15, pz - h * 0.14), (w * 0.11, w * 0.08, w * 0.11), 1, (0, 0, turn)),
         bone, "reflet")
    return c, c.y - d / 2


# ---------------------------------------------------------------- assemblage
def rbx(v):
    """Point Blender -> Roblox (-x, z, y)."""
    return (round(-v[0], 3) + 0, round(v[2], 3) + 0, round(v[1], 3) + 0)


def lin(c):
    return tuple((v / 255 / 12.92 if v <= 10 else ((v / 255 + 0.055) / 1.055) ** 2.4) for v in c)


def blender_material(key):
    mat = bpy.data.materials.get(key)
    if mat:
        return mat
    rgb, kind = MATS[key]
    mat = bpy.data.materials.new(key); mat.use_nodes = True
    b = mat.node_tree.nodes["Principled BSDF"]
    col = (*lin(rgb), 1)
    mat.diffuse_color = col
    b.inputs["Base Color"].default_value = col
    b.inputs["Roughness"].default_value = {"Metal": 0.32, "Neon": 0.5, "SmoothPlastic": 0.36, "Fabric": 0.85,
                                           "Glass": 0.1}.get(kind, 0.8)
    b.inputs["Metallic"].default_value = 0.4 if kind == "Metal" else 0.0
    if kind == "Neon":
        b.inputs["Emission Color"].default_value = col
        b.inputs["Emission Strength"].default_value = 0.85
    return mat


def finalize(names):
    """Crée les objets des modèles `names` (une collection par modèle) et renvoie le manifeste."""
    info = {}
    order = list(MATS)
    for name in names:
        data = MODELS[name]
        coll = bpy.data.collections.new(name)
        bpy.context.scene.collection.children.link(coll)
        bones = list(data["bones"])
        parts = []
        for bone, key in sorted(data["meshes"], key=lambda k: (bones.index(k[0]), order.index(k[1]))):
            bm = data["meshes"].pop((bone, key))
            oname = f"{name}__{bone}__{key}"
            bmesh.ops.triangulate(bm, faces=[f for f in bm.faces if len(f.verts) > 4])
            me = bpy.data.meshes.new(oname); bm.to_mesh(me); bm.free()
            me.materials.append(blender_material(key))
            ob = bpy.data.objects.new(oname, me); coll.objects.link(ob)
            lo = V([min(v.co[a] for v in me.vertices) for a in range(3)])
            hi = V([max(v.co[a] for v in me.vertices) for a in range(3)])
            me.calc_loop_triangles()
            s, c = hi - lo, (hi + lo) / 2
            parts.append(dict(name=oname, bone=bone, mat=key, size=(round(s.x, 3), round(s.z, 3), round(s.y, 3)),
                              offset=rbx(c), color=MATS[key][0], material=MATS[key][1], ob=ob,
                              tris=len(me.loop_triangles), lo=lo, hi=hi))
        info[name] = {"bones": {b: {"pivot": rbx(p), "pivot_bl": p, "parent": parent_of(b)}
                                for b, p in data["bones"].items()}, "parts": parts}
    return info


# ---------------------------------------------------------------- aperçus
def _pose_matrix(bones, bone, pose):
    m = Matrix.Identity(4)
    while bone:
        if pose and bone in pose:
            pv = bones[bone]["pivot_bl"]
            m = Matrix.Translation(pv) @ T(rot=pose[bone]) @ Matrix.Translation(-pv) @ m
        bone = bones[bone]["parent"]
    return m


def render(info, rows, path, samples=32, width=1600, el=14, floor=(72, 66, 112), bg=(58, 54, 96), pad=1.0):
    """Feuille de contact orthographique Cycles. La hauteur d'image suit le contenu."""
    sc = bpy.context.scene
    for c in sc.collection.children:
        bpy.context.view_layer.layer_collection.children[c.name].exclude = True
    temp = []

    def link(ob):
        sc.collection.objects.link(ob); temp.append(ob)
        return ob

    e = math.radians(el)
    up = V((0, math.sin(e), math.cos(e)))
    xs, ys, labels = [], [], []
    for y, items in rows:
        for name, text, x, pose, rz in items:
            base = Matrix.Translation((x, y, 0)) @ Matrix.Rotation(math.radians(rz), 4, "Z")
            for p in info[name]["parts"]:
                ob = p["ob"].copy()
                ob.matrix_world = base @ _pose_matrix(info[name]["bones"], p["bone"], pose)
                link(ob)
                for i in range(8):
                    co = ob.matrix_world @ V((p["hi" if i & 1 else "lo"].x, p["hi" if i & 2 else "lo"].y,
                                              p["hi" if i & 4 else "lo"].z))
                    xs.append(co.x); ys.append(co.dot(up))
            if text:
                front = min((base @ V((p["lo"].x, p["lo"].y, 0))).y for p in info[name]["parts"])
                labels.append((text, V((x, min(front, y) - 0.6, 0))))
    ortho = max(xs) - min(xs) + 2 * pad
    mx = (max(xs) + min(xs)) / 2
    lsize = ortho * 0.014
    for _, at in labels:
        ys.append(at.dot(up) - lsize * 1.8)
    vh = max(ys) - min(ys) + 2 * pad
    sc.render.engine = "CYCLES"; sc.cycles.samples = samples; sc.cycles.use_denoising = True
    sc.render.resolution_x, sc.render.resolution_y = width, max(64, round(width * vh / ortho))
    sc.view_settings.view_transform = "Standard"
    wo = bpy.data.worlds.new("w"); sc.world = wo; wo.use_nodes = True
    wb = wo.node_tree.nodes["Background"]
    wb.inputs["Color"].default_value = (*lin((150, 160, 205)), 1); wb.inputs["Strength"].default_value = 0.75
    for energy, color, rot in ((2.6, (1.0, 0.94, 0.86), (48, 0, -30)), (0.8, (0.66, 0.76, 1.0), (68, 0, 62)),
                               (1.8, (0.7, 0.55, 1.0), (-52, 0, 28))):
        li = bpy.data.lights.new("s", "SUN"); li.energy = energy; li.color = color; li.angle = math.radians(8)
        link(bpy.data.objects.new("s", li)).rotation_euler = tuple(math.radians(a) for a in rot)
    cam = bpy.data.cameras.new("c"); cam.type = "ORTHO"; cam.clip_end = 5000
    cam.ortho_scale = max(ortho, vh) if sc.render.resolution_y > width else ortho
    co = link(bpy.data.objects.new("c", cam))
    d = V((0, -math.cos(e), math.sin(e)))
    co.location = d * 1000 + V((mx, 0, 0)) + up * ((max(ys) + min(ys)) / 2)
    co.rotation_euler = (-d).to_track_quat("-Z", "Y").to_euler()
    sc.camera = co

    def flat(name, rgb):
        m = bpy.data.materials.new(name); m.use_nodes = True
        nt = m.node_tree; em = nt.nodes.new("ShaderNodeEmission"); em.inputs[0].default_value = (*lin(rgb), 1)
        nt.links.new(em.outputs[0], nt.nodes["Material Output"].inputs[0])
        return m

    tm = flat("_txt", (245, 242, 255))
    for text, at in labels:
        cu = bpy.data.curves.new("t", "FONT"); cu.body = text; cu.size = lsize; cu.align_x = "CENTER"; cu.align_y = "TOP"
        cu.materials.append(tm)
        ob = link(bpy.data.objects.new("t", cu)); ob.rotation_euler = co.rotation_euler
        ob.visible_shadow = False; ob.visible_diffuse = False; ob.visible_glossy = False
        ob.location = at - up * (lsize * 0.5) + d * 400
    # sol : plan uni qui reçoit les ombres ; le fond reprend la couleur `bg`
    fm = bpy.data.materials.new("_floor"); fm.use_nodes = True
    pb = fm.node_tree.nodes["Principled BSDF"]; pb.inputs["Base Color"].default_value = (*lin(floor), 1)
    pb.inputs["Roughness"].default_value = 0.95; pb.inputs["Specular IOR Level"].default_value = 0.1
    me = bpy.data.meshes.new("f"); k = 4000
    me.from_pydata([(-k, -k, -0.02), (k, -k, -0.02), (k, k, -0.02), (-k, k, -0.02)], [], [(0, 1, 2, 3)])
    me.materials.append(fm)
    link(bpy.data.objects.new("f", me))
    sc.render.filepath = path
    bpy.ops.render.render(write_still=True)
    for ob in temp:
        bpy.data.objects.remove(ob)
    for c in sc.collection.children:
        bpy.context.view_layer.layer_collection.children[c.name].exclude = False
