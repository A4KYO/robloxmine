"""Contrôle du FBX réimporté contre AbyssModels.luau. ~/work/bl/bin/python assets/gouffre/verify.py"""
import bpy, bmesh, re, os, sys
from mathutils import Vector
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import build_gouffre as B

src = open(B.LUAU).read()
vec = r"Vector3.new\(([^)]*)\)"
man = {m[1]: (m[2], [float(v) for v in m[3].split(",")], [float(v) for v in m[4].split(",")])
       for m in re.finditer(r'name = "([^"]+)", bone = "([^"]+)", size = %s, offset = %s' % (vec, vec), src)}
pivots = {}
for block in re.finditer(r"AbyssModels\.(\w+) = \{\n\tbones = \{\n(.*?)\n\t\},", src, re.S):
    for m in re.finditer(r"(\w+) = \{ pivot = %s" % vec, block[2]):
        pivots[(block[1], m[1])] = Vector([float(v) for v in m[2].split(",")])

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.fbx(filepath=B.FBX)
obs = {o.name: o for o in bpy.context.scene.objects if o.type == "MESH"}
errors = []
if set(obs) != set(man):
    errors.append(f"noms différents : {set(obs) ^ set(man)}")
worst, tris, count, nonman, inward = 0, {}, {}, {}, 0
for name, o in obs.items():
    # Blender réimporte le Y-up du fichier en Z-up : fichier (x, y, z) = (x, z, -y) de la scène.
    co = [o.matrix_world @ v.co for v in o.data.vertices]
    co = [Vector((c.x, c.z, -c.y)) for c in co]
    lo = Vector([min(c[a] for c in co) for a in range(3)]); hi = Vector([max(c[a] for c in co) for a in range(3)])
    bone, size, off = man[name]
    worst = max(worst, max(abs(a - b) for a, b in zip((*(hi - lo), *((hi + lo) / 2)), (*size, *off))))
    model = name.split("__")[0]
    o.data.calc_loop_triangles(); n = len(o.data.loop_triangles)
    tris[model] = tris.get(model, 0) + n; count[model] = count.get(model, 0) + 1
    if n >= 5000: errors.append(f"{name} : {n} triangles")
    bm = bmesh.new(); bm.from_mesh(o.data)
    k = sum(1 for e in bm.edges if not e.is_manifold)
    if k: nonman[name] = k
    todo = set(bm.faces)
    while todo:  # volume signé de chaque coque (négatif = retournée)
        stack = [todo.pop()]; vol = 0
        while stack:
            f = stack.pop(); p = [v.co for v in f.verts]
            vol += sum(p[0].dot(p[i].cross(p[i + 1])) / 6 for i in range(1, len(p) - 1))
            for e in f.edges:
                for g in e.link_faces:
                    if g in todo: todo.remove(g); stack.append(g)
        inward += vol < -1e-4
    bm.free()
for m in B.MONSTERS:
    if tris[m] >= 8000 or count[m] > 14: errors.append(f"budget {m} : {tris[m]} tris, {count[m]} pièces")
for m in tris:
    if m not in B.MONSTERS and count[m] > 5: errors.append(f"{m} : {count[m]} pièces")
# sens des axes (repère Roblox : façade -Z, droite du modèle +X)
off = lambda n: man[n][2]
checks = {
    "yeux du blob devant": off("blob__eyes__noir")[2] < -1,
    "cape du roi derrière": off("roi__body__cape")[2] > 1,
    "serrure du coffre devant": off("coffre__body__gemme")[2] < 0,
    "bâton (arm_r) à droite": off("mage__arm_r__bois")[0] > 1,
    "orbe à gauche": off("mage__orb__cristal")[0] < -1,
    "arm_r / leg_r / wing_r à +X": all(p.x > 0 for (m, b), p in pivots.items() if b.endswith("_r")),
    "arm_l / leg_l / wing_l à -X": all(p.x < 0 for (m, b), p in pivots.items() if b.endswith("_l")),
    "charnière à l'arrière": pivots[("coffre", "lid")].z > 0,
}
errors += [k for k, ok in checks.items() if not ok]
print(f"importés {len(obs)} | manifeste {len(man)} | écart max {worst:.4f} stud | coques retournées {inward}")
print("arêtes non manifold :", nonman)
print("triangles (pièces) :", {m: (tris[m], count[m]) for m in tris})
print("axes :", checks)
print("ERREURS :", errors or "aucune")
