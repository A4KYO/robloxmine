import bpy, bmesh, re, math
from mathutils import Vector
import build as B
src = open(B.LUAU).read()
man = {}
for m in re.finditer(r'name = "([^"]+)", size = Vector3.new\(([^)]*)\), offset = Vector3.new\(([^)]*)\)', src):
    man[m[1]] = ([float(v) for v in m[2].split(",")], [float(v) for v in m[3].split(",")])
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.fbx(filepath=B.FBX)
obs = [o for o in bpy.context.scene.objects if o.type == 'MESH']
print("imported", len(obs), "manifest", len(man), "names equal", {o.name for o in obs} == set(man))
worst = 0; tri = {}; bad = []; nonman = {}; dup = 0; inward = 0; biggest = 0
for o in obs:
    cos = [o.matrix_world @ v.co for v in o.data.vertices]
    lo = Vector([min(c[a] for c in cos) for a in range(3)]); hi = Vector([max(c[a] for c in cos) for a in range(3)])
    s, c = hi-lo, (hi+lo)/2
    size, off = man[o.name]
    err = max(max(abs(a-b) for a,b in zip((s.x,s.z,s.y), size)), max(abs(a-b) for a,b in zip((c.x,c.z,-c.y), off)))
    worst = max(worst, err)
    o.data.calc_loop_triangles(); n = len(o.data.loop_triangles); biggest = max(biggest, n)
    name = o.name.split("__")[0]; tri[name] = tri.get(name, 0) + n
    bm = bmesh.new(); bm.from_mesh(o.data)
    k = sum(1 for e in bm.edges if not e.is_manifold)
    if k: nonman[o.name] = k
    seen = set()
    for f in bm.faces:
        key = frozenset(tuple(round(x,3) for x in v.co) for v in f.verts)
        if key in seen: print("DUP", o.name, [round(x,2) for x in f.calc_center_median()])
        dup += key in seen; seen.add(key)
    # signed volume per shell (negative = inside out)
    todo = set(bm.faces)
    while todo:
        stack = [todo.pop()]; vol = 0
        while stack:
            f = stack.pop()
            p = [v.co for v in f.verts]
            for i in range(1, len(p)-1): vol += p[0].dot(p[i].cross(p[i+1]))/6
            for e in f.edges:
                for g in e.link_faces:
                    if g in todo: todo.remove(g); stack.append(g)
        inward += vol < -1e-4
    bm.free()
print(f"max size/offset error {worst:.4f} studs | max tris/mesh {biggest}")
print("duplicate faces", dup, "| inward shells", inward, "| non-manifold", nonman)
print("tris", tri, "total", sum(tri.values()))
def budget(n):
    if re.match(r"b\d\d$", n): return 2500
    if n.startswith("crystal"): return 500
    return {"pickaxe":800, "island":6000, "mine_island":6000, "bridge":1500}.get(n, 600)
print("over budget", {n:(t, budget(n)) for n,t in tri.items() if t > budget(n)})
# animated parts: spinning pieces must be centred on their axis; all buildings inside 12x12
for name, (s, o) in man.items():
    if name.endswith("__spin"): print("spin", name, "offset", o)
for n in [f"b{i:02d}" for i in range(1,15)]:
    ps = [v for k, v in man.items() if k.startswith(n+"__")]
    m = max(max(abs(o[a])+s[a]/2 for s, o in ps) for a in (0,2))
    if m > 6.001: print("FOOTPRINT", n, m)
# island top: every up-facing vertex inside the walkable rectangle is at z = 0, nothing above
for o in obs:
    if o.name.startswith(("island__","mine_island__")):
        print(o.name, "max z", round(max((o.matrix_world@v.co).z for v in o.data.vertices),4))
