"""Le Gouffre : monstres et décor cartoon. FBX, .blend et Config/AbyssModels.luau.
Lancer :  ~/work/bl/bin/python assets/gouffre/build_gouffre.py
1 unité = 1 stud, Z en haut, origine au sol au centre. Dans Blender la façade regarde -Y.
Conversion Blender (x, y, z) -> Roblox (-x, z, y) : rotation propre, façade -Z, droite du modèle = +X.
Le FBX est exporté après un demi-tour autour de Z (axes FBX Y-up = axes Roblox)."""
import bpy, bmesh, math, os, random
from mathutils import Vector, Matrix, noise
from mathutils.bvhtree import BVHTree

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(HERE + "/../..")
FBX = HERE + "/gouffre-modeles.fbx"
BLEND = HERE + "/gouffre-modeles.blend"
LUAU = ROOT + "/src/ReplicatedStorage/Config/AbyssModels.luau"

# ------------------------------------------------------------------ matières : nom -> (sRGB, Enum.Material)
M = {
    # blob
    "gelee": ((82, 222, 104), "SmoothPlastic"), "gelee_claire": ((206, 255, 188), "SmoothPlastic"),
    "blanc": ((255, 253, 246), "SmoothPlastic"), "noir": ((30, 22, 48), "SmoothPlastic"),
    "bouche": ((104, 24, 66), "SmoothPlastic"), "langue": ((255, 104, 140), "SmoothPlastic"),
    "joue": ((255, 140, 158), "SmoothPlastic"), "reflet": ((255, 255, 255), "Neon"),
    # chauve-souris
    "violet": ((146, 82, 222), "SmoothPlastic"), "violet_clair": ((198, 150, 255), "SmoothPlastic"),
    "membrane": ((236, 96, 190), "SmoothPlastic"), "rose": ((255, 134, 186), "SmoothPlastic"),
    # mage
    "robe": ((62, 82, 214), "Fabric"), "or": ((255, 198, 52), "Metal"), "ombre": ((24, 16, 46), "SmoothPlastic"),
    "lueur_yeux": ((255, 222, 70), "Neon"), "barbe": ((238, 240, 252), "SmoothPlastic"),
    "gant": ((150, 110, 222), "SmoothPlastic"), "bois": ((150, 88, 48), "Wood"), "cristal": ((66, 232, 255), "Neon"),
    # golems
    "pierre": ((168, 156, 190), "Slate"), "pierre_sombre": ((98, 84, 128), "Slate"),
    "pierre_claire": ((206, 200, 220), "Slate"), "mousse": ((104, 196, 62), "Grass"),
    "pierre_royale": ((116, 100, 168), "Slate"), "cristal_royal": ((255, 66, 196), "Neon"),
    "cape": ((204, 38, 62), "Fabric"),
    # coffre
    "planche": ((196, 112, 48), "Wood"), "ferrure": ((255, 194, 46), "Metal"),
    "pieces": ((255, 214, 40), "Metal"), "gemme": ((255, 70, 140), "Neon"),
    # décor (roche, roche_sombre, lueur : recolorées par biome)
    "roche": ((86, 96, 146), "Rock"), "roche_sombre": ((52, 56, 96), "Slate"), "lueur": ((70, 200, 255), "Neon"),
    "pied": ((232, 224, 204), "SmoothPlastic"), "metal_noir": ((66, 60, 82), "Metal"),
    "flamme": ((255, 112, 24), "Neon"), "flamme_coeur": ((255, 222, 70), "Neon"),
}

MODELS = {}  # modèle -> {(os, matière): bmesh}
BONES = {}   # modèle -> {os: pivot Blender}
CUR = None
rng = random.Random(1)
V = Vector


def model(name, bones):
    global CUR, rng
    CUR = MODELS[name] = {}
    BONES[name] = {k: V(v) for k, v in bones.items()}
    rng = random.Random(name)
    noise.seed_set(sum(map(ord, name)))


def T(pos=(0, 0, 0), rot=(0, 0, 0)):
    rx, ry, rz = (math.radians(a) for a in rot)
    return Matrix.Translation(pos) @ Matrix.Rotation(rz, 4, "Z") @ Matrix.Rotation(ry, 4, "Y") @ Matrix.Rotation(rx, 4, "X")


def emit(bm, bone, mat, smooth=True, angle=48, mtx=None):
    """Coque fermée -> normales vers l'extérieur, lissage, ajout au maillage (os, matière)."""
    assert mat in M and bone in BONES_CUR(), (bone, mat)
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
    dst = CUR.setdefault((bone, mat), bmesh.new())
    me = bpy.data.meshes.new("tmp"); bm.to_mesh(me); dst.from_mesh(me)
    bpy.data.meshes.remove(me); bm.free()


def BONES_CUR():
    return next(BONES[n] for n in MODELS if MODELS[n] is CUR)


# ------------------------------------------------------------------ formes de base (renvoient un bmesh)
def ball(pos, size, sub=3, rot=(0, 0, 0)):
    """Ellipsoïde ; size = diamètres."""
    bm = bmesh.new()
    if sub >= 4:
        bmesh.ops.create_icosphere(bm, subdivisions=sub, radius=0.5)
    else:
        u, v = {1: (8, 6), 2: (10, 8), 3: (16, 10)}[sub]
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


def tube(pts, radii, n=10, steps=3):
    """Tube courbe à rayon variable, bouts arrondis. radii : liste répartie le long du tube."""
    path = catmull(pts, steps)
    def radius(i):
        f = i / (len(path) - 1) * (len(radii) - 1)
        a = int(min(f, len(radii) - 2))
        return radii[a] + (radii[a + 1] - radii[a]) * (f - a)
    dirs = [(path[min(i + 1, len(path) - 1)] - path[max(i - 1, 0)]).normalized() for i in range(len(path))]
    stations = [(path[0] - dirs[0] * radius(0) * 0.5, radius(0) * 0.65, 0)]
    stations += [(p, radius(i), i) for i, p in enumerate(path)]
    last = len(path) - 1
    stations.append((path[-1] + dirs[-1] * radius(last) * 0.5, radius(last) * 0.65, last))
    bm = bmesh.new(); rings = []; up = dirs[0].orthogonal().normalized()
    for p, r, i in stations:
        d = dirs[i]
        up = (up - d * up.dot(d)).normalized()
        side = d.cross(up)
        rings.append([bm.verts.new(p + (up * math.cos(2 * math.pi * k / n) + side * math.sin(2 * math.pi * k / n)) * r)
                      for k in range(n)])
    for a, b in zip(rings, rings[1:]):
        for k in range(n):
            bm.faces.new((a[k], a[(k + 1) % n], b[(k + 1) % n], b[k]))
    bm.faces.new(rings[0][::-1]); bm.faces.new(rings[-1])
    return bm


def lathe(profile, n=20, pos=(0, 0, 0), rot=(0, 0, 0), wave=0.0, lobes=8, sx=1, sy=1):
    """Révolution de [(rayon, z)] ; rayon 0 = pointe. wave = bord ondulé (plis de tissu)."""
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


def rock(pos, size, rot=(0, 0, 0), jit=0.11, bevel=0.16, bulge=0.10):
    """Bloc de roche taillé : boîte irrégulière, faces légèrement bombées, arêtes chanfreinées."""
    sx, sy, sz = (v / 2 for v in size)
    j = lambda: 1 + rng.uniform(-jit, jit)
    bm = bmesh.new()
    for x in (-1, 1):
        for y in (-1, 1):
            for z in (-1, 1):
                bm.verts.new((x * sx * j(), y * sy * j(), z * sz * j()))
    for axis in range(3):
        for s in (-1, 1):
            p = [rng.uniform(-0.25, 0.25) * (sx, sy, sz)[i] for i in range(3)]
            p[axis] = s * (sx, sy, sz)[axis] * (1 + bulge)
            bm.verts.new(p)
    res = bmesh.ops.convex_hull(bm, input=bm.verts)
    bmesh.ops.delete(bm, geom=[v for v in bm.verts if not v.link_faces], context="VERTS")
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bmesh.ops.dissolve_limit(bm, angle_limit=math.radians(9), verts=bm.verts, edges=bm.edges)
    bmesh.ops.bevel(bm, geom=list(bm.edges), offset=min(size) * bevel, segments=1, affect="EDGES",
                    profile=0.5, clamp_overlap=True)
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


def crystal(pos, r, h, rot=(0, 0, 0), n=6, tip=0.34):
    """Cristal facetté, base en pos."""
    return lathe([(r * 0.62, 0), (r, h * 0.2), (r * 0.86, h * (1 - tip)), (0, h)], n, pos, rot)


def merged(parts, voxel, tris, smooth=2, rough=0.0, scale=0.5, floor=None):
    """Union organique : soude les coques (remaillage voxel), bruite, puis réduit à `tris` triangles."""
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
        moves = [(v, v.normal * (noise.noise(v.co * scale) * rough + noise.noise(v.co * scale * 2.7) * rough * 0.4))
                 for v in bm.verts]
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


def surface(bm):
    bm.faces.ensure_lookup_table()
    return BVHTree.FromBMesh(bm)


def decal(tree, centre, outline, bone, mat, th=0.06, direction=(0, -1, 0), rings=3, sink=0.12):
    """Plaque fermée qui épouse une surface : contour 2D étoilé autour de (0,0), projeté le long de -direction."""
    n = V(direction).normalized()
    u = V((0, 0, 1)).cross(n)
    u = u.normalized() if u.length > 1e-3 else V((1, 0, 0))
    v = n.cross(u)
    c = V(centre)
    mid = V((sum(p[0] for p in outline) / len(outline), sum(p[1] for p in outline) / len(outline)))
    pts = []
    for a, b in zip(outline, outline[1:] + outline[:1]):  # densifie le contour
        for s in range(2):
            pts.append(V(a).lerp(V(b), s / 2))

    def project(p):
        o = c + u * p.x + v * p.y + n * 30
        hit = tree.ray_cast(o, -n)
        if hit[0] is None:
            hit = tree.find_nearest(o - n * 30)
        return hit[0]

    layers = [[[project(mid.lerp(p, k / rings)) for p in pts] for k in range(1, rings + 1)]]
    centre_hit = project(mid)
    bm = bmesh.new()
    def layer(off, taper):
        cv = bm.verts.new(centre_hit + n * off)
        rs = [[bm.verts.new(q + n * (off * (taper if k == rings - 1 else 1))) for q in row] for k, row in enumerate(layers[0])]
        m = len(pts)
        for i in range(m):
            bm.faces.new((cv, rs[0][i], rs[0][(i + 1) % m]))
        for a, b in zip(rs, rs[1:]):
            for i in range(m):
                bm.faces.new((a[i], b[i], b[(i + 1) % m], a[(i + 1) % m]))
        return rs[-1]
    front = layer(th, 0.45)
    back = layer(-sink, 1.0)
    for i in range(len(pts)):
        j = (i + 1) % len(pts)
        bm.faces.new((front[i], back[i], back[j], front[j]))
    emit(bm, bone, mat, True, 55)


def oval(w, h, n=14, tilt=0.0, cx=0.0, cy=0.0):
    c, s = math.cos(math.radians(tilt)), math.sin(math.radians(tilt))
    out = []
    for i in range(n):
        a = 2 * math.pi * i / n
        x, y = math.cos(a) * w / 2, math.sin(a) * h / 2
        out.append((cx + x * c - y * s, cy + x * s + y * c))
    return out


def eye(tree, x, z, w, h, bone, look=(0.0, 0.0), lift=0.35, white="blanc", pupil="noir", shine="reflet", turn=0.0):
    """Grand œil cartoon posé sur la surface de face : globe, iris noir, deux reflets."""
    hit = tree.ray_cast(V((x, -40, z)), V((0, 1, 0)))[0]
    d = w * 0.55
    c = V((x, hit.y + d * (0.5 - lift), z))
    emit(ball(c, (w, d, h), 3, (0, 0, turn)), bone, white)
    px, pz = c.x + look[0] * w, c.z + look[1] * h
    front = c.y - d / 2
    emit(ball((px, front + w * 0.09, pz), (w * 0.62, w * 0.3, h * 0.66), 3), bone, pupil)
    emit(ball((px - w * 0.11, front - w * 0.055, pz + h * 0.14), (w * 0.23, w * 0.1, w * 0.23), 2), bone, shine)
    emit(ball((px + w * 0.13, front - w * 0.045, pz - h * 0.14), (w * 0.1, w * 0.07, w * 0.1), 1), bone, shine)


# ================================================================== MONSTRES
def blob():
    model("blob", {"body": (0, 0, 0.3), "eyes": (0, -1.6, 2.45)})
    parts = [ball((0, 0, 1.65), (3.9, 3.7, 3.2), 4), ball((0, 0, 0.75), (4.5, 4.3, 1.7), 4),
             ball((0, 0, 2.3), (3.0, 2.9, 2.6), 4),
             tube([(0, 0, 3.0), (0.05, 0, 3.65), (0.35, 0, 4.05), (0.85, 0, 4.0)], [0.75, 0.42, 0.24, 0.16], 14),
             ball((0.95, 0, 3.92), (0.5, 0.5, 0.56), 3)]
    for a, r, s in ((20, 2.15, 0.95), (78, 2.0, 0.7), (150, 2.1, 1.05), (215, 2.2, 0.75), (322, 2.15, 0.85), (262, 1.85, 0.5)):
        parts.append(ball((r * math.cos(math.radians(a)), r * math.sin(math.radians(a)), 0.34), (s, s, 0.7), 3))
    body = merged(parts, 0.085, 2500, smooth=6, floor=0.0)
    tree = surface(body)
    # bouche rieuse, dents, langue, joues, reflets
    mouth = [(-0.82, 0.16), (-0.4, 0.04), (0, 0.0), (0.4, 0.04), (0.82, 0.16), (0.62, -0.32), (0.32, -0.62),
             (0, -0.72), (-0.32, -0.62), (-0.62, -0.32)]
    decal(tree, (0, -1.9, 1.55), mouth, "body", "bouche", th=0.05)
    decal(tree, (0, -1.9, 1.55), oval(0.72, 0.34, cy=-0.52), "body", "langue", th=0.09)
    for x in (-0.3, 0.3):
        decal(tree, (0, -1.9, 1.55), [(x - 0.14, 0.04), (x + 0.14, 0.04), (x + 0.11, -0.16), (x, -0.2), (x - 0.11, -0.16)],
              "body", "blanc", th=0.11, rings=2)
    for x in (-1.3, 1.3):
        decal(tree, (x, -1.8, 1.55), oval(0.52, 0.3), "body", "joue", th=0.045, direction=(x * 0.45, -1, 0))
    d = (-0.62, -0.62, 0.48)  # haut gauche à l'écran
    decal(tree, (-1.3, -1.25, 2.75), oval(0.42, 1.0, tilt=-42), "body", "gelee_claire", th=0.055, direction=d)
    decal(tree, (-1.3, -1.25, 2.75), oval(0.24, 0.24, cx=-0.5, cy=-0.72), "body", "gelee_claire", th=0.055, direction=d)
    for x in (-0.62, 0.62):
        eye(tree, x, 2.38, 0.98, 1.2, "eyes", look=(-x * 0.06, -0.03), lift=0.42, turn=x * 18)
    emit(body, "body", "gelee", True, 70)


def wing(bone, s):
    """s = +1 (gauche du modèle = +X Blender) ou -1."""
    P = lambda x, y, z: (s * x, y, z)
    y = 0.15
    emit(tube([P(0.7, y, 3.35), P(1.7, y, 4.25), P(2.55, y + 0.05, 4.55)], [0.27, 0.19, 0.16], 10), bone, "violet")
    tips = [(4.45, 3.9), (3.85, 2.55), (2.6, 2.05)]
    for tx, tz in tips:
        emit(tube([P(2.55, y + 0.05, 4.55), P((2.55 + tx) / 2 + 0.15, y + 0.1, (4.55 + tz) / 2 + 0.22), P(tx, y + 0.16, tz)],
                  [0.13, 0.085, 0.045], 8), bone, "violet")
    emit(tube([P(2.55, y, 4.55), P(2.72, y - 0.05, 4.98), P(2.95, y - 0.1, 5.05)], [0.13, 0.08, 0.02], 8, 3), bone, "violet")
    # membrane festonnée
    edge = [(0.75, 3.55), (1.7, 4.22), (2.55, 4.52), (3.6, 4.4), (4.45, 3.9)]
    def scallop(a, b, sag, n=6):
        for i in range(1, n + 1):
            t = i / n
            yield (a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t + sag * math.sin(math.pi * t))
    edge += list(scallop(tips[0], tips[1], 0.55))[:]
    edge += list(scallop(tips[1], tips[2], 0.55))
    edge += list(scallop(tips[2], (0.8, 2.6), 0.6))
    bm = bmesh.new()
    a = [bm.verts.new((s * x, y + 0.04 + 0.04 * x, z)) for x, z in edge]
    b = [bm.verts.new((s * x, y + 0.16 + 0.04 * x, z)) for x, z in edge]
    n = len(edge)
    bm.faces.new(a); bm.faces.new(b[::-1])
    for i in range(n):
        j = (i + 1) % n
        bm.faces.new((a[j], a[i], b[i], b[j]))
    bmesh.ops.triangulate(bm, faces=[f for f in bm.faces if len(f.verts) > 4], ngon_method="EAR_CLIP")
    emit(bm, bone, "membrane", True, 40)


def chauve():
    model("chauve", {"body": (0, 0, 2.7), "head": (0, 0, 3.15), "wing_l": (0.85, 0.15, 3.4), "wing_r": (-0.85, 0.15, 3.4)})
    # corps : petit ventre et pattes sous la grosse tête
    emit(merged([ball((0, 0.05, 2.45), (1.75, 1.6, 1.5), 3), ball((0, 0.6, 1.95), (0.55, 0.9, 0.45), 3)], 0.07, 500, 3),
         "body", "violet")
    belly = surface(ball((0, 0.05, 2.45), (1.75, 1.6, 1.5), 3))
    decal(belly, (0, -0.8, 2.2), oval(0.9, 0.62), "body", "violet_clair", th=0.07)
    for x in (-0.42, 0.42):
        emit(tube([(x, -0.1, 1.95), (x * 1.05, -0.2, 1.55)], [0.2, 0.17], 8, 2), "body", "violet")
        for dx in (-0.14, 0, 0.14):
            emit(tube([(x * 1.05 + dx * 0.6, -0.22, 1.55), (x + dx, -0.38, 1.4), (x + dx, -0.42, 1.24)], [0.075, 0.05, 0.015], 6, 2),
                 "body", "violet_clair")
    # tête boule + oreilles
    parts = [ball((0, 0, 3.35), (2.55, 2.3, 2.3), 4)]
    for s in (-1, 1):
        parts.append(tube([(s * 0.6, 0, 4.1), (s * 0.98, 0.02, 4.85), (s * 1.42, 0.05, 5.4)], [0.55, 0.36, 0.06], 12))
        parts.append(ball((s * 1.05, 0, 2.95), (0.5, 0.6, 0.4), 3, (0, s * 30, 0)))  # touffes de joues
    head = merged(parts, 0.062, 1450, smooth=4)
    tree = surface(head)
    for s in (-1, 1):
        d = (s * 0.1, -1, 0.1)
        decal(tree, (s * 0.98, -0.3, 4.72), [(-0.2, -0.42), (0.2, -0.42), (s * 0.12 + 0.08, 0.02), (s * 0.3, 0.5), (s * 0.12 - 0.12, 0.02)]
              if True else [], "head", "rose", th=0.05, direction=d, sink=0.1)
    for x in (-0.47, 0.47):
        eye(tree, x, 3.55, 0.76, 0.9, "head", look=(-x * 0.09, -0.02), lift=0.36, turn=x * 24)
        emit(tube([(x * 0.35, -1.27, 4.13), (x * 1.0, -1.26, 4.2), (x * 1.75, -1.0, 4.34)], [0.055, 0.085, 0.045], 8),
             "head", "noir")  # sourcils
    mouth = [(-0.58, 0.1), (0, 0.02), (0.58, 0.1), (0.38, -0.24), (0, -0.38), (-0.38, -0.24)]
    decal(tree, (0, -1.15, 2.86), mouth, "head", "bouche", th=0.05)
    decal(tree, (0, -1.15, 2.86), oval(0.44, 0.17, cy=-0.25), "head", "rose", th=0.085)
    for x in (-0.28, 0.28):
        y = tree.ray_cast(V((x, -9, 2.88)), V((0, 1, 0)))[0].y
        emit(lathe([(0, -0.4), (0.075, -0.2), (0.125, 0), (0.08, 0.07)], 10, (x, y - 0.06, 2.9)), "head", "blanc")
    for x in (-0.9, 0.9):
        decal(tree, (x, -0.9, 3.0), oval(0.36, 0.2), "head", "rose", th=0.04, direction=(x * 0.7, -1, -0.15))
    emit(head, "head", "violet", True, 70)
    wing("wing_l", 1)
    wing("wing_r", -1)


def mage():
    model("mage", {"body": (0, 0, 1.6), "head": (0, 0, 3.75), "arm_l": (0.95, 0, 3.15), "arm_r": (-0.95, 0, 3.15),
                   "orb": (2.45, -0.8, 4.0)})
    # robe évasée à plis
    emit(lathe([(1.55, 0.32), (2.0, 0.2), (1.92, 0.55), (1.45, 1.35), (1.08, 2.25), (1.0, 2.9), (1.1, 3.35), (0.72, 3.8), (0, 3.95)],
               40, wave=0.11, lobes=9, sy=0.9), "body", "robe", True, 60)
    for s in (-1, 1):  # chaussons pointus
        emit(tube([(s * 0.62, -0.5, 0.3), (s * 0.7, -1.55, 0.22), (s * 0.74, -2.05, 0.42), (s * 0.75, -2.1, 0.68)],
                  [0.34, 0.27, 0.13, 0.07], 10), "body", "robe")
        emit(ball((s * 0.75, -2.1, 0.74), (0.24, 0.24, 0.24), 2), "body", "or")
    emit(ring(1.04, 0.14, (0, 0, 2.35), n=22, m=6, sy=0.9), "body", "or")
    emit(box((0, -1.02, 2.35), (0.5, 0.2, 0.42), bevel=0.08), "body", "or")
    emit(ring(1.0, 0.13, (0, 0, 3.45), (-8, 0, 0), n=20, m=6, sy=0.92), "body", "or")
    emit(tube([(0.01 * i - 0, -1.0 - 0.0, 0) for i in (0, 1)] if False else [(0, -1.08, 2.25), (0, -1.45, 1.35), (0, -1.86, 0.45)],
              [0.1, 0.11, 0.13], 8), "body", "or")
    # tête : visage d'ombre, yeux brillants, grande barbe
    face = ball((0, 0, 4.15), (1.95, 1.75, 1.75), 3)
    tree = surface(face)
    for x in (-0.36, 0.36):
        emit(ball((x, -0.86, 4.3), (0.38, 0.2, 0.52), 2, (0, x * -28, x * 22)), "head", "lueur_yeux")
    emit(face, "head", "ombre")
    beard = [ball((0, -0.75, 3.55), (1.5, 0.8, 0.85), 3)]
    beard.append(tube([(0, -0.82, 3.5), (0, -1.18, 2.85), (0.05, -1.42, 2.25), (0.3, -1.62, 1.85)], [0.62, 0.45, 0.24, 0.05], 12))
    for s in (-1, 1):
        beard.append(tube([(s * 0.45, -0.75, 3.6), (s * 0.62, -1.0, 3.0), (s * 0.82, -1.1, 2.65)], [0.38, 0.22, 0.05], 10))
    emit(merged(beard, 0.055, 750, smooth=3), "head", "barbe", True, 65)
    for s in (-1, 1):
        emit(tube([(s * 0.04, -1.16, 3.82), (s * 0.5, -1.18, 3.66), (s * 0.95, -0.95, 3.74), (s * 1.18, -0.8, 4.02)],
                  [0.17, 0.19, 0.1, 0.03], 8), "head", "barbe")
        emit(tube([(s * 0.14, -0.86, 4.64), (s * 0.42, -0.93, 4.68), (s * 0.7, -0.74, 4.82)], [0.07, 0.11, 0.04], 6), "head", "barbe")
    emit(ball((0, -0.98, 3.95), (0.42, 0.42, 0.36), 1), "head", "barbe")
    # chapeau : large bord, cône plié
    emit(lathe([(0.85, 4.73), (1.6, 4.62), (2.02, 4.68), (2.05, 4.84), (1.6, 4.86), (0.95, 5.02), (0, 5.05)], 26,
               (0, 0.12, 0.08), (-7, 0, 0), wave=0.035, lobes=5), "head", "robe", True, 60)
    hat = tube([(0, 0.1, 4.85), (-0.05, 0.14, 5.65), (0.1, 0.22, 6.4), (0.65, 0.34, 6.82), (1.35, 0.42, 6.65)],
               [1.14, 0.8, 0.47, 0.27, 0.08], 14, 4)
    emit(hat, "head", "robe", True, 60)
    emit(ball((1.48, 0.43, 6.55), (0.42, 0.42, 0.42), 2), "head", "or")
    emit(ring(1.04, 0.15, (-0.01, 0.12, 5.24), (-4, 0, 0), n=22, m=6), "head", "or")
    star = [(0.42 if i % 2 == 0 else 0.18) for i in range(10)]
    bm = bmesh.new()
    a = [bm.verts.new((r * math.sin(i * math.pi / 5), -1.1, 5.32 + r * math.cos(i * math.pi / 5))) for i, r in enumerate(star)]
    b = [bm.verts.new((v.co.x, -0.86, v.co.z)) for v in a]
    bm.faces.new(a); bm.faces.new(b[::-1])
    for i in range(10):
        bm.faces.new((a[(i + 1) % 10], a[i], b[i], b[(i + 1) % 10]))
    emit(bm, "head", "or", False, 30)
    # manches larges + mains
    for bone, pts, hand in (
        ("arm_l", [(0.9, 0, 3.15), (1.55, -0.15, 2.85), (1.95, -0.65, 2.75)], (2.12, -0.95, 2.82)),
        ("arm_r", [(-0.9, 0, 3.15), (-1.7, -0.2, 2.7), (-2.2, -0.7, 2.7)], (-2.45, -1.02, 2.76))):
        emit(tube(pts, [0.4, 0.46, 0.7], 12), bone, "robe")
        d = (V(pts[2]) - V(pts[1])).normalized()
        rot = d.to_track_quat("Z", "Y").to_euler()
        emit(ring(0.66, 0.1, V(pts[2]) + d * 0.2, tuple(math.degrees(a) for a in rot), n=18, m=6), bone, "robe")
        emit(merged([ball(hand, (0.62, 0.6, 0.58), 3),
                     ball((hand[0], hand[1] - 0.2, hand[2] + 0.22), (0.26, 0.4, 0.24), 2)], 0.05, 260, 2), bone, "gant")
    # bâton (main droite) : bois noueux, griffe, cristal
    x, y = -2.5, -1.12
    emit(tube([(x + 0.1, y, 0.55), (x - 0.05, y, 1.8), (x, y, 2.8), (x - 0.08, y, 3.9), (x, y, 4.75)],
              [0.11, 0.15, 0.17, 0.15, 0.21], 8), "arm_r", "bois")
    for s in (-1, 1):
        emit(tube([(x, y, 4.65), (x + s * 0.48, y, 4.98), (x + s * 0.52, y, 5.5), (x + s * 0.22, y, 5.82)],
                  [0.19, 0.14, 0.1, 0.04], 6), "arm_r", "bois")
    emit(lathe([(0, -0.55), (0.36, -0.05), (0.3, 0.3), (0, 0.72)], 6, (x, y, 5.38)), "arm_r", "cristal", False)
    # orbe flottant
    emit(ball((2.45, -0.8, 4.0), (0.82, 0.82, 0.82), 2), "orb", "cristal")
    emit(ring(0.66, 0.06, (2.45, -0.8, 4.0), (68, 18, 0), n=24, m=5), "orb", "cristal")
    for k in range(3):
        a = k * 2.1
        emit(crystal((2.45 + 0.78 * math.cos(a), -0.8 + 0.3 * math.sin(a), 4.0 + 0.5 * math.sin(a + 1) - 0.18), 0.12, 0.4, n=4),
             "orb", "cristal", False)


def golem_shape(name, K):
    """Golem (K=1) et base du Roi Golem (K=2)."""
    king = name == "roi"
    stone = "pierre_royale" if king else "pierre"
    dark = "pierre_sombre"
    gem = "cristal_royal" if king else "cristal"
    P = lambda x, y, z: V((x * K, y * K, z * K))
    S = lambda x, y, z: (x * K, y * K, z * K)
    model(name, {"body": P(0, 0, 2.7), "head": P(0, -0.35, 6.25), "arm_l": P(2.85, 0, 5.75), "arm_r": P(-2.85, 0, 5.75),
                 "leg_l": P(1.25, 0, 2.55), "leg_r": P(-1.25, 0, 2.55)})
    R = lambda bone, mat, pos, size, rot=(0, 0, 0), **kw: emit(rock(P(*pos), S(*size), rot, **kw), bone, mat, False)
    # bassin, ventre, poitrail
    R("body", stone, (0, 0.05, 2.85), (2.9, 2.2, 1.35))
    R("body", stone, (0, 0.05, 3.7), (2.5, 2.0, 1.1), (0, 0, 8))
    chest = rock(P(0, 0.05, 5.1), S(5.0, 3.1, 2.75), (0, 0, 0), jit=0.07, bevel=0.2, bulge=0.12)
    tree = surface(chest)
    emit(chest, "body", stone, False)
    R("body", stone, (-1.15, 0.6, 6.45), (2.3, 2.3, 1.2), (8, -12, 10))
    R("body", stone, (1.25, 0.75, 6.35), (2.1, 2.1, 1.1), (6, 14, -14))
    # cœur de cristal et veines
    def vein(pts, w):
        fine = []
        for p, q in zip(pts, pts[1:]):
            fine += [V(p).lerp(V(q), t / 3) for t in range(3)]
        fine.append(V(pts[-1]))
        path = [tree.ray_cast(P(p.x, -6, 5.1 + p.y), V((0, 1, 0)))[0] for p in fine]
        path = [h for h in path if h is not None]
        emit(tube(path, [w * K * 0.55, w * K * 0.4, w * K * 0.08], 5, 1), "body", gem, False)
    vein([(-0.6, -0.05), (-1.1, 0.3), (-1.15, 0.65), (-1.6, 0.85)], 0.2)
    vein([(0.55, -0.2), (1.1, -0.45), (1.3, -0.8), (1.75, -0.9)], 0.2)
    vein([(0.4, 0.45), (0.95, 0.75), (1.0, 1.1)], 0.16)
    heart = tree.ray_cast(P(0, -6, 5.05), V((0, 1, 0)))[0]
    emit(ring(0.68 * K, 0.22 * K, heart + V((0, 0.02 * K, 0)), (90, 0, 0), n=8, m=6), "body", "or" if king else dark, False)
    emit(lathe([(0, -0.3 * K), (0.6 * K, -0.02 * K), (0.34 * K, 0.34 * K), (0, 0.4 * K)], 8, heart, (90, 0, 0)), "body", gem, False)
    # tête (agrandie autour du cou, un peu relevée pour le roi)
    H, lift = 1.16, (0.45 if king else 0.12)
    Q = lambda x, y, z: (x * H, -0.55 + (y + 0.55) * H - (0.12 if king else 0), 6.25 + (z - 6.25) * H + lift)
    HS = lambda x, y, z: S(x * H, y * H, z * H)
    head = rock(P(*Q(0, -0.55, 7.15)), HS(2.45, 2.15, 1.75), (0, 0, 0), jit=0.06, bevel=0.2, bulge=0.1)
    htree = surface(head)
    emit(head, "head", stone, False)
    R("head", stone, Q(0, -0.6, 6.5), (2.0 * H, 1.95 * H, 0.7 * H))          # mâchoire
    for s in (-1, 1):
        R("head", stone, Q(s * 0.6, -1.55, 7.66), (1.3 * H, 0.7 * H, 0.42 * H), (0, s * 17, s * 9))  # arcades froncées
        e = htree.ray_cast(P(*Q(s * 0.55, -6, 7.2)), V((0, 1, 0)))[0]
        emit(ball(e + V((0, -0.02 * K, 0)), HS(0.62, 0.3, 0.5), 2, (0, s * 16, 0)), "head", gem, False)
    for x, h in ((-0.55, 0.42), (0.0, 0.25), (0.55, 0.42)):     # crocs de pierre
        emit(rock(P(*Q(x, -1.57, 6.72)), HS(0.3, 0.3, h), (0, 0, 0), bevel=0.2), "head", "pierre_claire" if king else stone, False)
    # bras et poings énormes
    for s, side in ((1, "l"), (-1, "r")):
        bone = "arm_" + side
        R(bone, stone, (s * 3.15, 0, 5.85), (2.35, 2.3, 2.15), (0, s * 18, s * 8), bevel=0.22)
        R(bone, dark if not king else stone, (s * 3.55, -0.05, 4.4), (1.3, 1.35, 1.7), (0, s * -12, 0))
        R(bone, stone, (s * 3.95, -0.2, 3.05), (1.95, 2.0, 1.7), (0, s * -16, s * -6))
        fist = stone if king else dark
        R(bone, fist, (s * 4.15, -0.35, 1.55), (2.6, 2.6, 1.9), (0, s * -8, s * 6), jit=0.06, bevel=0.2)
        for k in range(3):
            R(bone, fist, (s * (4.15 + (k - 1) * 0.82), -1.62, 1.35), (0.72, 0.62, 1.0), (rng.uniform(-6, 6), 0, 0), bevel=0.24)
        R(bone, fist, (s * 3.0, -1.05, 1.8), (0.8, 1.2, 0.75), (0, s * 20, s * 25), bevel=0.24)
        # jambes
        leg = "leg_" + side
        R(leg, dark, (s * 1.25, 0, 2.35), (1.5, 1.55, 1.5))
        R(leg, dark, (s * 1.4, -0.05, 1.45), (1.35, 1.4, 1.2), (0, s * -8, 0))
        R(leg, dark, (s * 1.55, -0.35, 0.56), (2.0, 2.55, 1.05), (0, 0, s * 9), jit=0.05, bevel=0.22)
    return R, tree, P, S


def moss(P, S, bone, pos, size):
    """Coussin de mousse qui coule sur les bords."""
    x, y, z = pos; w, d = size
    parts = [ball(P(x, y, z), S(w, d, 0.5), 3)]
    for k in range(9):
        a = k * 2 * math.pi / 9 + rng.uniform(-0.2, 0.2)
        r = rng.uniform(0.32, 0.62)
        parts.append(ball(P(x + math.cos(a) * w * 0.43, y + math.sin(a) * d * 0.43, z - rng.uniform(0.0, 0.22)),
                          S(r, r, r * rng.uniform(0.7, 1.5)), 2))
    emit(merged(parts, 0.09 * P(1, 0, 0).x, 340, smooth=1), bone, "mousse", True, 70)


def golem():
    R, tree, P, S = golem_shape("golem", 1)
    moss(P, S, "body", (-1.45, 0.45, 7.02), (2.0, 2.0))
    moss(P, S, "head", (0.35, -0.45, 8.45), (2.1, 1.8))
    moss(P, S, "body", (1.55, -1.2, 6.4), (1.3, 0.9))
    for pos, r, h, rot in (((1.3, 0.8, 6.6), 0.42, 1.9, (-12, 22, 0)), ((1.95, 0.7, 6.4), 0.28, 1.2, (-8, 48, 0)),
                           ((0.7, 1.0, 6.7), 0.26, 1.1, (-28, -6, 0))):
        emit(crystal(P(*pos), r, h, rot), "body", "cristal", False)


def roi():
    K = 1.9
    R, tree, P, S = golem_shape("roi", K)
    # couronne
    PH = lambda x, y, z: P(x, y - 0.15, z + 0.72)
    PB = lambda x, y, z: P(x, y - 0.22, z + 0.42)
    emit(lathe([(1.32 * K, 0), (1.45 * K, 0.08 * K), (1.5 * K, 0.6 * K), (1.34 * K, 0.66 * K), (1.2 * K, 0.6 * K),
                (1.12 * K, 0.08 * K)], 24, PH(0, -0.5, 7.92), sy=0.92), "head", "or", False)
    emit(ring(1.45 * K, 0.11 * K, PH(0, -0.5, 8.35), n=20, m=5, sy=0.92), "head", "or")
    for k in range(7):
        a = math.radians(-90 + k * 360 / 7)
        x, y = 1.36 * math.cos(a), -0.5 + 1.36 * 0.92 * math.sin(a)
        h = 1.45 if k == 0 else 1.05
        emit(lathe([(0.36 * K, 0), (0.2 * K, h * K * 0.6), (0, h * K)], 6, PH(x, y, 8.45),
                   (-math.sin(a) * 14, math.cos(a) * 14, 0)), "head", "or", False)
        emit(ball(PH(x * 1.1, -0.5 + (y + 0.5) * 1.1, 8.45 + h), S(0.26, 0.26, 0.26), 1), "head", "cristal_royal", False)
    for k in range(5):
        a = math.radians(-90 + (k - 2) * 38)
        emit(lathe([(0, -0.2 * K), (0.23 * K, 0), (0, 0.24 * K)], 6, PH(1.5 * math.cos(a), -0.5 + 1.38 * math.sin(a), 8.24),
                   (90, 0, math.degrees(a) + 90)), "head", "cristal_royal", False)
    # barbe et moustache de pierre
    for x, z, w, h, t in ((0, 5.95, 1.3, 1.4, 0), (-0.8, 6.15, 0.85, 1.15, 22), (0.8, 6.15, 0.85, 1.15, -22)):
        emit(lathe([(0, -h * K * 0.75), (w * K * 0.36, -h * K * 0.2), (w * K * 0.55, h * K * 0.3), (w * K * 0.3, h * K * 0.5)],
                   6, PB(x, -1.72, z), (0, t, 0), sy=0.6), "head", "pierre_claire", False)
    for s in (-1, 1):
        emit(tube([PB(s * 0.1, -1.82, 6.72), PB(s * 0.85, -1.9, 6.55), PB(s * 1.45, -1.6, 6.25)], [0.28 * K, 0.22 * K, 0.04 * K], 7, 3),
             "head", "pierre_claire", False)
    # épaulières royales (sur le corps : elles restent en place quand le bras frappe)
    for s, side in ((1, "l"), (-1, "r")):
        bone = "arm_" + side
        dome = lathe([(1.62 * K, 0), (1.72 * K, 0.18 * K), (1.45 * K, 0.75 * K), (0.85 * K, 1.12 * K), (0, 1.25 * K)],
                     12, P(s * 3.3, 0, 6.3), (0, s * 24, 0))
        emit(dome, "body", "or", False)
        emit(ring(1.66 * K, 0.17 * K, P(s * 3.33, 0, 6.35), (0, s * 24, 0), n=18, m=6), "body", "or", False)
        for dx, h, tilt in ((0.55, 1.9, 40), (-0.25, 1.35, 12)):
            emit(crystal(P(s * (3.3 + dx), 0, 7.25 - dx * 0.25), 0.36 * K, h * K, (0, s * tilt, 0)), "body", "or", False)
        emit(ring(1.18 * K, 0.25 * K, P(s * 4.05, -0.28, 2.55), (0, s * -12, 0), n=12, m=6), bone, "or", False)
    # cristaux dans le dos
    for x, z, h, rx, ry in ((-0.9, 6.3, 3.9, -26, -22), (0.9, 6.3, 3.9, -26, 22), (-1.7, 6.0, 3.4, -22, -46),
                            (1.7, 6.0, 3.4, -22, 46), (0, 5.2, 2.4, -62, 0)):
        emit(crystal(P(x, 1.25, z), 0.5 * K, h * K, (rx, ry, 0)), "body", "cristal_royal", False)
    # ceinture et pendentif
    emit(ring(1.5 * K, 0.24 * K, P(0, 0.05, 3.2), n=16, m=6, sy=0.78), "body", "or", False)
    emit(box(P(0, -1.2, 3.15), S(1.0, 0.45, 0.95), bevel=0.3 * K, segments=1), "body", "or", False)
    emit(ball(P(0, -1.45, 3.15), S(0.52, 0.3, 0.52), 1), "body", "cristal_royal", False)
    # col doré et cape
    for s in (-1, 1):
        emit(tube([P(s * 0.45, -1.62, 6.0), P(s * 1.6, -1.45, 6.45), P(s * 2.1, -0.5, 6.75)], [0.2 * K, 0.24 * K, 0.22 * K], 8),
             "body", "or")
    cols, rows = 16, 9
    bm = bmesh.new()
    layers = []
    for off in (0.0, 0.16):
        g = []
        for j in range(rows + 1):
            t = j / rows
            row = []
            for i in range(cols + 1):
                u = i / cols * 2 - 1
                w = 2.3 + 1.7 * t
                fold = math.sin(u * math.pi * 3.5) * 0.28 * t
                yy = 1.55 + 1.15 * t - 0.55 * u * u + fold + off
                zz = 6.65 - 6.2 * t + (0.28 * abs(math.sin(u * math.pi * 3)) if j == rows else 0)
                row.append(bm.verts.new(P(u * w, yy, zz)))
            g.append(row)
        layers.append(g)
    a, b = layers
    for j in range(rows):
        for i in range(cols):
            bm.faces.new((a[j][i], a[j][i + 1], a[j + 1][i + 1], a[j + 1][i]))
            bm.faces.new((b[j][i], b[j + 1][i], b[j + 1][i + 1], b[j][i + 1]))
    for i in range(cols):
        bm.faces.new((a[0][i], b[0][i], b[0][i + 1], a[0][i + 1]))
        bm.faces.new((a[rows][i], a[rows][i + 1], b[rows][i + 1], b[rows][i]))
    for j in range(rows):
        bm.faces.new((a[j][0], a[j + 1][0], b[j + 1][0], b[j][0]))
        bm.faces.new((a[j][cols], b[j][cols], b[j + 1][cols], a[j + 1][cols]))
    emit(bm, "body", "cape", True, 60)


def coffre():
    W, D, H = 3.8, 2.6, 1.85
    model("coffre", {"body": (0, 0, 0.9), "lid": (0, D / 2, H)})
    B = lambda pos, size, mat="planche", bone="body", bevel=0.09, **kw: emit(box(pos, size, bevel=bevel, segments=1, **kw), bone, mat, False)
    B((0, 0, 0.45), (W - 0.3, D - 0.3, 0.3))
    for k in range(3):  # parois en planches
        z = 0.5 + k * 0.45
        for y in (-D / 2 + 0.16, D / 2 - 0.16):
            B((0, y, z), (W, 0.32, 0.43))
        for x in (-W / 2 + 0.16, W / 2 - 0.16):
            B((x, 0, z), (0.32, D - 0.5, 0.43))
    for x in (-W / 2 + 0.12, W / 2 - 0.12):
        for y in (-D / 2 + 0.12, D / 2 - 0.12):
            B((x, y, 1.02), (0.42, 0.42, 1.72), "ferrure", bevel=0.14)
            emit(ball((x, y, 0.2), (0.56, 0.56, 0.42), 2), "body", "ferrure")
    for y in (-D / 2, D / 2):
        B((0, y, H - 0.06), (W + 0.08, 0.2, 0.22), "ferrure")
        B((0, y, 0.4), (W + 0.08, 0.2, 0.22), "ferrure")
    for x in (-W / 2, W / 2):
        B((x, 0, H - 0.06), (0.2, D, 0.22), "ferrure")
    for x in (-1.05, 1.05):
        B((x, -D / 2 - 0.03, 1.05), (0.36, 0.14, 1.65), "ferrure")
        for z in (0.75, 1.45):
            emit(ball((x, -D / 2 - 0.11, z), (0.17, 0.12, 0.17), 2), "body", "ferrure")
    # serrure
    B((0, -D / 2 - 0.08, 1.35), (0.82, 0.2, 0.92), "ferrure", bevel=0.22)
    emit(ball((0, -D / 2 - 0.19, 1.45), (0.3, 0.12, 0.3), 2), "body", "gemme")
    # trésor : tas de pièces et gemmes
    emit(ball((0, 0, 1.4), (W - 0.7, D - 0.7, 0.95), 3), "body", "pieces", False)
    for i in range(46):
        x, y = rng.uniform(-1.35, 1.35), rng.uniform(-0.75, 0.75)
        z = 1.4 + 0.46 * math.sqrt(max(0, 1 - (x / 1.55) ** 2 - (y / 0.95) ** 2)) + rng.uniform(-0.02, 0.12)
        emit(lathe([(0.21, -0.045), (0.25, 0), (0.21, 0.045)], 9, (x, y, z), (rng.uniform(-30, 30), rng.uniform(-30, 30), 0)),
             "body", "pieces", False)
    for x, y, s in ((-0.75, -0.25, 0.34), (0.55, 0.15, 0.28), (1.05, -0.45, 0.22), (-0.1, 0.45, 0.24)):
        emit(lathe([(0, -s), (s, 0), (s * 0.6, s * 0.55), (0, s * 0.62)], 6, (x, y, 1.82), (rng.uniform(-25, 25), rng.uniform(-25, 25), 0)),
             "body", "gemme", False)
    # couvercle bombé (voûte creuse), pivot = charnière arrière
    def arch(x0, x1, r0, r1, mat, a0=0, a1=180, n=14, zk=0.92):
        bm = bmesh.new()
        secs = []
        for i in range(n + 1):
            a = math.radians(a0 + (a1 - a0) * i / n)
            secs.append([bm.verts.new((x, -math.cos(a) * r, H + 0.02 + math.sin(a) * r * zk))
                         for x, r in ((x0, r1), (x1, r1), (x1, r0), (x0, r0))])
        for p, q in zip(secs, secs[1:]):
            for k in range(4):
                bm.faces.new((p[k], p[(k + 1) % 4], q[(k + 1) % 4], q[k]))
        bm.faces.new(secs[0][::-1]); bm.faces.new(secs[-1])
        emit(bm, "lid", mat, True, 25)
    for k in range(5):
        arch(-W / 2 + 0.02, W / 2 - 0.02, D / 2 - 0.28, D / 2, "planche", k * 36 + 0.8, k * 36 + 35.2, 4)
    for x in (-W / 2, W / 2):  # flancs
        bm = bmesh.new()
        pts = [(-math.cos(math.radians(a)) * (D / 2 - 0.1), H + 0.02 + math.sin(math.radians(a)) * (D / 2 - 0.1) * 0.92)
               for a in range(0, 181, 12)]
        a_ = [bm.verts.new((x - 0.12, y, z)) for y, z in pts]
        b_ = [bm.verts.new((x + 0.12, y, z)) for y, z in pts]
        bm.faces.new(a_); bm.faces.new(b_[::-1])
        for i in range(len(pts)):
            j = (i + 1) % len(pts)
            bm.faces.new((a_[j], a_[i], b_[i], b_[j]))
        emit(bm, "lid", "planche", False)
        arch(x - 0.19, x + 0.19, D / 2 - 0.2, D / 2 + 0.11, "ferrure")
    for x in (-1.05, 1.05):
        arch(x - 0.18, x + 0.18, D / 2 - 0.06, D / 2 + 0.09, "ferrure")
    for y in (-D / 2 + 0.02, D / 2 - 0.02):
        B((0, y, H + 0.1), (W + 0.12, 0.24, 0.2), "ferrure", "lid")
    B((0, -D / 2 - 0.08, H + 0.14), (0.52, 0.18, 0.55), "ferrure", "lid", bevel=0.16)


# ================================================================== DÉCOR (os unique "body")
def shards(spots, mat="lueur"):
    """Amas de cristaux : (position, rayon, hauteur, rotation)."""
    for pos, r, h, rot in spots:
        emit(crystal(pos, r, h, rot), "body", mat, False)


def stone(parts, mat, voxel, tris, rough, floor=None, scale=0.45):
    emit(merged(parts, voxel, tris, smooth=1, rough=rough, scale=scale, floor=floor), "body", mat, False)


def paroi(name, variant):
    model(name, {"body": (0, 0, 15)})
    back = [box((0, 1.7, 15), (19.4, 3.6, 29.2), bevel=1.2)]
    for i in range(26):
        back.append(ball((rng.uniform(-8, 8), rng.uniform(-0.2, 1.2), rng.uniform(2, 28)),
                         (rng.uniform(4, 8), rng.uniform(2.5, 4), rng.uniform(3, 7)), 2))
    m = merged(back, 0.42, 2600, smooth=1, rough=0.75, scale=0.45, floor=0.0)
    for v in m.verts:
        v.co.x = max(-10.2, min(10.2, v.co.x)); v.co.z = min(v.co.z, 30.0)
    emit(m, "body", "roche_sombre", False)
    # colonnes de roche irrégulières et penchées, qui se chevauchent, puis éboulis au pied
    x, ledges = -9.2, []
    while x < 10:
        w = rng.uniform(2.6, 4.8)
        z = -1.0
        lean = rng.uniform(-11, 11)
        front = rng.uniform(-3.2, -0.8)
        while z < 28:
            h = rng.uniform(7, 14)
            h = max(4.0, min(h, 31 - z))
            f = front + rng.uniform(-0.8, 0.8)
            m = rock((x + rng.uniform(-0.6, 0.6), (f + 1.0) / 2, z + h / 2), (w * rng.uniform(1.0, 1.35), 1.0 - f, h * 1.08),
                     (rng.uniform(-7, 4), lean + rng.uniform(-5, 5), rng.uniform(-28, 28)), jit=0.24, bevel=0.13, bulge=0.32)
            top = 30 - rng.uniform(0, 1.1)  # sommets inégaux : pas de faces confondues
            for v in m.verts:
                v.co.x = max(-10.2, min(10.2, v.co.x)); v.co.z = max(0, min(top, v.co.z)); v.co.y = max(-3.5, v.co.y)
            bmesh.ops.dissolve_degenerate(m, edges=m.edges, dist=0.03)
            emit(m, "body", "roche" if rng.random() > 0.18 else "roche_sombre", False)
            if 4 < z + h < 25:
                ledges.append((x, f, z + h - 0.4, w))
            z += h - 0.8
        x += w * 0.82
    for x, sx in ((-7.2, 4.6), (-1.5, 3.2), (3.0, 2.4), (7.4, 4.0)):
        m = rock((x + variant, -2.4, sx * 0.3), (sx, 2.8, sx * 0.75), (rng.uniform(-12, 12), rng.uniform(-18, 18), rng.uniform(-30, 30)),
                 jit=0.2, bevel=0.18, bulge=0.3)
        for v in m.verts:
            v.co.x = max(-10.2, min(10.2, v.co.x)); v.co.z = max(0, v.co.z); v.co.y = max(-4, v.co.y)
        emit(m, "body", "roche", False)
    for x, y, lz, w in rng.sample(ledges, min(3, len(ledges))):  # mousse qui coule des ressauts
        parts = [ball((x, y + 0.5, lz), (w * 0.7, 1.9, 0.75), 3)]
        for k in range(7):
            parts.append(ball((x + rng.uniform(-w, w) * 0.3, y + rng.uniform(-0.2, 0.2), lz - rng.uniform(0.1, 1.1)),
                              (0.6, 0.6, rng.uniform(0.7, 1.7)), 2))
        emit(merged(parts, 0.16, 320, smooth=1), "body", "mousse", True, 70)
    wall = surface(CUR[("body", "roche")])
    groups = ([(-4.0, 14.5, -28), (3.8, 5.0, 26)] if variant == 0 else [(3.4, 18.0, 28), (-2.8, 6.0, -30)])
    for x, cz, t in groups:  # amas de cristaux qui percent la roche
        hits = [wall.ray_cast(V((x, -30, cz)), V((0, 1, 0)))[0]]
        y = (hits[0].y if hits[0] is not None else -2.0) + 0.35
        shards([((x, y, cz), 0.9, 4.0, (42, t, 0)), ((x - 0.9, y + 0.1, cz - 0.3), 0.62, 2.8, (50, t - 36, 0)),
                ((x + 0.9, y + 0.1, cz - 0.4), 0.52, 2.4, (38, t + 34, 0)), ((x + 0.1, y, cz - 0.7), 0.42, 1.7, (68, t, 0))])


def pilier():
    model("grotte_pilier", {"body": (0, 0, 15)})
    parts = [tube([(0, 0, 0.5), (0.3, -0.2, 8), (-0.25, 0.15, 15), (0.2, 0.1, 22), (0, 0, 29.5)], [2.5, 1.75, 1.45, 1.8, 2.6], 16, 4),
             ball((0, 0, 0.9), (6.0, 6.0, 2.6), 3), ball((0, 0, 29.0), (6.0, 6.0, 2.4), 3)]
    for i in range(16):
        a, z = rng.uniform(0, 6.28), rng.choice((rng.uniform(1, 8), rng.uniform(22, 29)))
        parts.append(ball((math.cos(a) * 1.8, math.sin(a) * 1.8, z), (1.8, 1.8, rng.uniform(1.6, 4)), 2))
    m = merged(parts, 0.3, 2400, smooth=1, rough=0.55, scale=0.6, floor=0.0)
    for v in m.verts:
        v.co.z = min(v.co.z, 30)
    emit(m, "body", "roche", False)
    for z, r in ((7.5, 2.1), (15.5, 1.65), (22.5, 2.05)):
        for k in range(5):
            a = k * 1.256 + z
            emit(rock((math.cos(a) * r * 0.75, math.sin(a) * r * 0.75, z + rng.uniform(-0.4, 0.4)), (1.7, 1.7, rng.uniform(0.8, 1.3)),
                      (rng.uniform(-12, 12), rng.uniform(-12, 12), math.degrees(a))), "body", "roche_sombre", False)
    for k, (a, z) in enumerate(((-110, 12.5), (40, 18), (165, 9.5))):
        c, s = math.cos(math.radians(a)), math.sin(math.radians(a))
        for j, (dz, h, t) in enumerate(((0, 2.4, 42), (-0.3, 1.5, 70), (0.4, 1.3, 18))):
            shards([((c * 1.45 + (j - 1) * 0.3, s * 1.45, z + dz), 0.45 - j * 0.07, h, (-s * t, c * t, 0))])


def stalactites():
    model("grotte_stalactites", {"body": (0, 0, 0)})
    spikes = [(0, 0, 1.5, 9.5), (-2.6, 0.6, 1.1, 6.2), (2.4, -0.5, 1.2, 7.0), (-1.0, -1.8, 0.75, 4.2), (1.2, 1.9, 0.8, 5.0),
              (-4.2, -0.6, 0.7, 3.2), (4.3, 0.8, 0.65, 3.6), (-2.8, 2.2, 0.55, 2.6), (3.0, -2.1, 0.55, 2.4)]
    parts = []
    for x, y, r, h in spikes:
        parts.append(lathe([(0, -h), (r * 0.22, -h * 0.8), (r * 0.5, -h * 0.55), (r * 0.62, -h * 0.42), (r * 0.95, -h * 0.15),
                            (r * 1.5, -0.3), (r * 1.3, 0.3)], 10, (x, y, 0)))
    for x, y in ((0, 0), (-3, 0.5), (3, 0), (0, 1.8), (0, -1.6)):
        parts.append(ball((x, y, -0.1), (4.6, 3.6, 1.3), 3))
    m = merged(parts, 0.17, 3000, smooth=1, rough=0.2, scale=1.1)
    for v in m.verts:
        v.co.z = min(v.co.z, 0.0)
    emit(m, "body", "roche", False)
    shards([((-1.6, -0.6, -0.4), 0.42, 3.2, (180, 14, 0)), ((-1.1, -0.8, -0.4), 0.3, 2.0, (170, -22, 0)),
            ((2.9, 1.3, -0.4), 0.36, 2.6, (188, -10, 0))])


def champignons():
    model("grotte_champignons", {"body": (0, 0, 1)})
    stone([ball((0, 0, 0.25), (6.2, 4.6, 1.2), 3), ball((2.2, 0.9, 0.45), (2.4, 2.2, 1.5), 3), ball((-2.3, -0.3, 0.3), (2.0, 1.8, 1.0), 3)],
          "roche_sombre", 0.16, 900, 0.18, floor=0.0)
    for x, y, h, r, tx, ty in ((-0.5, 0.3, 4.4, 2.0, 5, -8), (1.7, -0.4, 2.7, 1.35, 10, 16), (-2.2, -0.6, 1.8, 0.95, 14, -22),
                               (0.7, -1.6, 1.2, 0.65, 22, 6), (2.6, 1.1, 1.7, 0.7, -8, 26)):
        top = V((x + math.sin(math.radians(ty)) * h * 0.5, y - math.sin(math.radians(tx)) * h * 0.5, h))
        emit(tube([(x, y, 0.3), ((x + top.x) / 2 - 0.12, (y + top.y) / 2, h * 0.55), top], [r * 0.34, r * 0.22, r * 0.25], 12),
             "body", "pied")
        cap = lathe([(r * 0.24, -0.02), (r * 0.82, -r * 0.12), (r * 1.04, -r * 0.04), (r * 0.98, r * 0.2), (r * 0.72, r * 0.52),
                     (r * 0.36, r * 0.7), (0, r * 0.76)], 24, top, (tx, ty, 0), wave=0.04, lobes=6)
        tree = surface(cap)
        emit(cap, "body", "lueur", True, 55)
        for k in range(6):  # pois pâles sur le chapeau
            a = k * 2.4 + rng.random()
            rr = r * rng.uniform(0.2, 0.75)
            hit = tree.ray_cast(top + V((math.cos(a) * rr, math.sin(a) * rr, 9)), V((0, 0, -1)))
            if hit[0] is not None:
                d = r * rng.uniform(0.14, 0.27)
                q = hit[1].to_track_quat("Z", "Y").to_euler()
                emit(ball(hit[0], (d, d, d * 0.35), 1, tuple(math.degrees(t) for t in q)), "body", "pied")


def cristaux():
    model("grotte_cristaux", {"body": (0, 0, 1)})
    stone([ball((0, 0, 0.3), (6.4, 5.0, 1.7), 3), ball((-2, 0.7, 0.45), (2.6, 2.4, 1.7), 3), ball((2.3, -0.3, 0.3), (2.4, 2.2, 1.3), 3)],
          "roche_sombre", 0.17, 1100, 0.28, floor=0.0)
    shards([((0, 0.2, 0.5), 1.05, 6.4, (4, -5, 0)), ((-1.3, -0.1, 0.5), 0.72, 4.2, (10, -28, 0)), ((1.35, 0.2, 0.5), 0.8, 4.6, (-6, 25, 0)),
            ((0.6, -1.1, 0.5), 0.55, 2.8, (34, 16, 0)), ((-0.8, -1.2, 0.4), 0.42, 2.0, (44, -22, 0)), ((2.3, -0.5, 0.4), 0.42, 2.1, (18, 52, 0)),
            ((-2.4, 0.2, 0.6), 0.44, 2.3, (-4, -52, 0)), ((-0.2, 1.5, 0.5), 0.6, 3.3, (-32, -6, 0))])
    for x, y, s in ((-2.7, -1.3, 1.1), (1.8, -1.8, 0.9), (3.0, 0.9, 1.2), (-1.0, 2.1, 1.0)):
        emit(rock((x, y, s * 0.36), (s * 1.2, s, s * 0.8), (rng.uniform(-10, 10), rng.uniform(-10, 10), rng.uniform(0, 90))),
             "body", "roche", False)


def rochers():
    model("grotte_rochers", {"body": (0, 0, 1)})
    for pos, size, rot in (((-0.4, 0.3, 1.7), (4.2, 3.6, 3.6), (6, -10, 18)), ((2.6, -0.4, 1.05), (2.6, 2.5, 2.2), (-5, 14, -25)),
                           ((-3.1, -0.7, 0.85), (2.3, 2.0, 1.8), (8, -6, 40))):
        m = rock(pos, size, rot, jit=0.2, bevel=0.2, bulge=0.3)
        for v in m.verts:
            v.co.z = max(v.co.z, 0.0)
        emit(m, "body", "roche", False)
    for x, y, s in ((0.9, -2.1, 1.3), (-1.7, -2.2, 0.8), (3.5, 1.2, 1.0), (1.8, 2.0, 1.5)):
        emit(rock((x, y, s * 0.34), (s * 1.3, s, s * 0.75), (rng.uniform(-10, 10), rng.uniform(-10, 10), rng.uniform(0, 90))),
             "body", "roche_sombre", False)
    tree = None
    moss_parts = [ball((-0.55, 0.4, 3.55), (2.5, 2.1, 0.55), 3)]
    for k in range(9):
        a = k * 0.7
        moss_parts.append(ball((-0.55 + math.cos(a) * 1.15, 0.4 + math.sin(a) * 0.95, 3.42), (0.6, 0.6, rng.uniform(0.4, 0.9)), 2))
    emit(merged(moss_parts, 0.11, 500, smooth=1), "body", "mousse", True, 70)


def torche():
    model("grotte_torche", {"body": (0, 0, 3)})
    stone([ball((0, 0, 0.2), (3.0, 3.0, 1.0), 3), ball((0.7, -0.4, 0.3), (1.3, 1.2, 0.9), 2), ball((-0.8, 0.5, 0.25), (1.2, 1.3, 0.8), 2)],
          "roche_sombre", 0.12, 600, 0.14, floor=0.0)
    emit(tube([(0, 0, 0.4), (0.12, 0, 2.2), (-0.06, 0, 3.8), (0, 0, 5.0)], [0.36, 0.28, 0.27, 0.33], 10), "body", "bois")
    for z in (1.4, 4.2):
        emit(ring(0.33, 0.1, (0, 0, z), n=16, m=6), "body", "metal_noir")
    emit(lathe([(0.3, 4.75), (0.55, 5.0), (0.95, 5.65), (0.92, 5.78), (0.7, 5.75), (0.45, 5.45), (0, 5.4)], 10), "body", "metal_noir", False)
    for k in range(5):
        a = k * 2 * math.pi / 5
        c, s = math.cos(a), math.sin(a)
        emit(tube([(c * 0.45, s * 0.45, 5.0), (c * 1.02, s * 1.02, 5.7), (c * 1.0, s * 1.0, 6.3)], [0.11, 0.1, 0.03], 6, 3),
             "body", "metal_noir")
    emit(merged([ball((0, 0, 6.0), (1.35, 1.35, 1.3), 3),
                 tube([(0, 0, 6.0), (0.2, 0, 7.0), (-0.12, 0, 7.75), (0.08, 0, 8.4)], [0.6, 0.38, 0.19, 0.03], 12),
                 tube([(0.3, 0, 5.9), (0.82, 0, 6.6), (0.66, 0, 7.3)], [0.36, 0.2, 0.03], 10),
                 tube([(-0.3, 0, 5.9), (-0.75, 0.05, 6.5), (-0.72, 0.05, 7.0)], [0.34, 0.18, 0.03], 10)], 0.06, 1100, 2), "body", "flamme", True, 60)
    emit(lathe([(0, 5.7), (0.42, 6.1), (0.36, 6.55), (0.14, 7.05), (0, 7.45)], 8, (0, -0.55, 0.05), sy=0.7), "body", "flamme_coeur", False)


def portail():
    model("portail_arche", {"body": (0, 0, 7)})
    # ouverture : 12 de large, 14 de haut (piédroits droits jusqu'à 8, puis voûte elliptique de flèche 6)
    for s in (-1, 1):
        z = 0.0
        for k, (h, w) in enumerate(((1.7, 4.3), (2.2, 3.4), (2.1, 3.15), (2.0, 3.35))):
            if k == 0:
                emit(rock((s * 8.2, 0, 0.85), (4.0, 4.6, 1.7), (0, 0, 0), jit=0.03, bevel=0.2, bulge=0.04), "body", "roche_sombre", False)
            else:
                x = s * (6.1 + w / 2 + 0.05)
                m = rock((x, 0, z + h / 2), (w, 3.3, h - 0.08), (0, 0, rng.uniform(-3, 3)), jit=0.045, bevel=0.14, bulge=0.04)
                for v in m.verts:  # ne jamais empiéter sur l'ouverture
                    v.co.x = s * max(6.0, s * v.co.x)
                emit(m, "body", "roche", False)
            z += h
    n = 11
    for i in range(n):
        a0, a1 = math.pi * i / n + 0.008, math.pi * (i + 1) / n - 0.008
        key = i == n // 2
        bm = bmesh.new()
        depth = 3.9 if key else 3.0 + (i % 2) * 0.35
        out = 4.1 if key else 2.9 + rng.uniform(-0.2, 0.35)
        vs = []
        for y in (-depth / 2, depth / 2):
            vs.append([bm.verts.new((math.cos(a) * rx, y, 8 + math.sin(a) * rz)) for a, rx, rz in
                       ((a0, 6, 6), (a1, 6, 6), (a1, 6 + out, 6 + out), (a0, 6 + out, 6 + out))])
        f, b = vs
        for q in ((f[0], f[1], f[2], f[3]), (b[3], b[2], b[1], b[0])):
            bm.faces.new(q)
        for k in range(4):
            bm.faces.new((f[(k + 1) % 4], f[k], b[k], b[(k + 1) % 4]))
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        bmesh.ops.bevel(bm, geom=list(bm.edges), offset=0.22, segments=1, affect="EDGES", profile=0.5, clamp_overlap=True)
        emit(bm, "body", "roche_sombre" if (key or i % 2) else "roche", False)
    # runes : traits brillants sur les piédroits et la voûte
    def stroke(cx, y, cz, ax, az, bx, bz, w=0.2):
        a, b = V((ax, az)), V((bx, bz))
        d = b - a
        ang = math.degrees(math.atan2(d.y, d.x))
        emit(box((cx + (ax + bx) / 2, y, cz + (az + bz) / 2), (d.length + w, 0.3, w), (0, -ang, 0), bevel=0.06, segments=1),
             "body", "lueur", False)
    RUNES = [[(0, -.55, 0, .55), (0, .55, .35, .2), (0, .05, .35, -.3)], [(-.3, -.55, 0, .55), (0, .55, .3, -.55), (-.18, -.1, .18, -.1)],
             [(-.3, .5, .3, -.5), (.3, .5, -.3, -.5), (0, -.55, 0, .55)], [(-.3, -.5, -.3, .5), (-.3, .5, .3, 0), (.3, 0, -.3, -.5)]]
    for s in (-1, 1):
        for k, cz in enumerate((2.8, 4.9, 7.0)):
            for seg in RUNES[(k + (s > 0) * 2) % 4]:
                stroke(s * 7.75, -1.74, cz, *seg)
    for i in (1, 3, 7, 9):
        a = math.pi * (i + 0.5) / n
        for seg in RUNES[i % 4]:
            stroke(math.cos(a) * 7.35, -1.88, 8 + math.sin(a) * 7.35, *[v * 0.95 for v in seg])
    emit(lathe([(0, -1.25), (0.85, 0), (0.55, 0.75), (0, 1.0)], 6, (0, -1.95, 16.0), sy=0.6), "body", "lueur", False)
    emit(ring(1.15, 0.22, (0, -1.85, 15.95), (90, 0, 0), n=8, m=6), "body", "or", False)
    shards([((-8.9, -1.2, 1.5), 0.6, 2.9, (20, -34, 0)), ((-9.7, -1.0, 1.4), 0.42, 1.9, (12, -58, 0)),
            ((9.0, -1.2, 1.5), 0.55, 2.6, (22, 30, 0)), ((8.3, -1.6, 1.5), 0.36, 1.5, (38, 6, 0))])
    for x, z, w in ((-7.6, 12.6, 2.6), (6.2, 14.9, 2.2), (8.2, 8.15, 1.7)):
        parts = [ball((x, -0.2, z), (w, 3.2, 0.75), 3)]
        for k in range(6):
            parts.append(ball((x + rng.uniform(-w, w) * 0.45, rng.uniform(-1.7, -0.9), z - rng.uniform(0.1, 0.8)),
                              (0.55, 0.55, rng.uniform(0.6, 1.3)), 2))
        emit(merged(parts, 0.14, 300, smooth=1), "body", "mousse", True, 70)


ALL = [blob, chauve, mage, golem, roi, coffre,
       lambda: paroi("grotte_paroi_a", 0), lambda: paroi("grotte_paroi_b", 1), pilier, stalactites,
       champignons, cristaux, rochers, torche, portail]
MONSTERS = ("blob", "chauve", "mage", "golem", "roi", "coffre")


# ================================================================== assemblage, manifeste, export
def lin(c):
    return tuple((v / 255 / 12.92 if v <= 10 else ((v / 255 + 0.055) / 1.055) ** 2.4) for v in c)


def material(key):
    mat = bpy.data.materials.get(key)
    if mat:
        return mat
    rgb, rbx = M[key]
    mat = bpy.data.materials.new(key); mat.use_nodes = True
    b = mat.node_tree.nodes["Principled BSDF"]
    col = (*lin(rgb), 1)
    mat.diffuse_color = col
    b.inputs["Base Color"].default_value = col
    b.inputs["Roughness"].default_value = {"Metal": 0.32, "Neon": 0.5, "SmoothPlastic": 0.38, "Fabric": 0.85}.get(rbx, 0.8)
    b.inputs["Metallic"].default_value = 0.4 if rbx == "Metal" else 0.0
    if rbx == "Neon":
        b.inputs["Emission Color"].default_value = col
        b.inputs["Emission Strength"].default_value = 0.85
    return mat


def build():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    MODELS.clear(); BONES.clear()
    for fn in ALL:
        fn()
    info = {}
    for name, meshes in MODELS.items():
        coll = bpy.data.collections.new(name)
        bpy.context.scene.collection.children.link(coll)
        info[name] = []
        bones = list(BONES[name])
        for bone, key in sorted(meshes, key=lambda k: (bones.index(k[0]), list(M).index(k[1]))):
            bm = meshes[(bone, key)]
            oname = f"{name}__{bone}__{key}"
            bmesh.ops.triangulate(bm, faces=[f for f in bm.faces if len(f.verts) > 4])
            me = bpy.data.meshes.new(oname); bm.to_mesh(me); bm.free()
            me.materials.append(material(key))
            ob = bpy.data.objects.new(oname, me); coll.objects.link(ob)
            cos = [v.co for v in me.vertices]
            lo = V([min(c[a] for c in cos) for a in range(3)])
            hi = V([max(c[a] for c in cos) for a in range(3)])
            me.calc_loop_triangles()
            info[name].append(dict(name=oname, bone=bone, key=key, lo=lo, hi=hi, tris=len(me.loop_triangles), ob=ob))
    return info


def rbx(v):
    f = lambda a: f"{round(a, 3) + 0:g}"
    return f"Vector3.new({f(-v.x)}, {f(v.z)}, {f(v.y)})"


def manifest(info):
    L = ["--!strict",
         "-- GÉNÉRÉ par assets/gouffre/build_gouffre.py : ne pas modifier à la main.",
         "-- Axes Roblox, studs, origine au sol au centre (stalactites : au plafond), façade vers -Z.",
         "-- offset = centre de la boîte englobante ; pivot = articulation ; même repère.", "",
         "export type Bone = { pivot: Vector3, parent: string? }",
         "export type Part = {", "\tname: string,", "\tbone: string,", "\tsize: Vector3,", "\toffset: Vector3,",
         "\tcolor: Color3,", "\tmaterial: Enum.Material,", "}",
         "export type Model = { bones: { [string]: Bone }, parts: { Part } }", "",
         "local AbyssModels: { [string]: Model } = {}", ""]
    for name, parts in info.items():
        L += [f"AbyssModels.{name} = {{", "\tbones = {"]
        for bone, pivot in BONES[name].items():
            parent = "" if bone == "body" else ', parent = "body"'
            L.append(f"\t\t{bone} = {{ pivot = {rbx(pivot)}{parent} }},")
        L += ["\t},", "\tparts = {"]
        for p in parts:
            s = p["hi"] - p["lo"]; c = (p["hi"] + p["lo"]) / 2
            rgb, rm = M[p["key"]]
            size = f"Vector3.new({round(s.x, 3):g}, {round(s.z, 3):g}, {round(s.y, 3):g})"
            L.append(f'\t\t{{ name = "{p["name"]}", bone = "{p["bone"]}", size = {size}, offset = {rbx(c)}, '
                     f'color = Color3.fromRGB({rgb[0]}, {rgb[1]}, {rgb[2]}), material = Enum.Material.{rm} }},')
        L += ["\t},", "}", ""]
    L.append("return AbyssModels")
    open(LUAU, "w").write("\n".join(L) + "\n")


def export(info):
    turn = Matrix.Rotation(math.pi, 4, "Z")
    obs = [p["ob"] for parts in info.values() for p in parts]
    for ob in obs:
        ob.data.transform(turn)
    bpy.ops.export_scene.fbx(filepath=FBX, use_selection=False, object_types={"MESH"}, axis_forward="-Z", axis_up="Y",
                             apply_unit_scale=True, apply_scale_options="FBX_SCALE_ALL", bake_space_transform=True,
                             add_leaf_bones=False, bake_anim=False, mesh_smooth_type="FACE", use_mesh_modifiers=False)
    for ob in obs:
        ob.data.transform(turn)
    x = 0
    for name, parts in info.items():  # source éditable rangée en ligne (façade -Y)
        lo = min(p["lo"].x for p in parts); hi = max(p["hi"].x for p in parts)
        for p in parts:
            p["ob"].location = (x - lo, 0, 0)
        x += hi - lo + 4
    bpy.ops.wm.save_as_mainfile(filepath=BLEND, compress=True)
    if os.path.exists(BLEND + "1"):
        os.remove(BLEND + "1")


if __name__ == "__main__":
    info = build()
    manifest(info)
    export(info)
    for name, ps in info.items():
        lo = [min(p["lo"][a] for p in ps) for a in range(3)]; hi = [max(p["hi"][a] for p in ps) for a in range(3)]
        print(f"{name:20s} tris={sum(p['tris'] for p in ps):5d} max={max(p['tris'] for p in ps):5d} pieces={len(ps):2d} "
              f"x[{lo[0]:.2f},{hi[0]:.2f}] y[{lo[1]:.2f},{hi[1]:.2f}] z[{lo[2]:.2f},{hi[2]:.2f}]")
