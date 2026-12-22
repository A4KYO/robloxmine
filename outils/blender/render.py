"""Previews. usage: v/bin/python render.py sheet|cristaux|scene|one <names...>  [samples]"""
import bpy, math, os, sys
from mathutils import Vector, Matrix
import build as B

OUT = B.PROJ + "/assets/apercus"
os.makedirs(OUT, exist_ok=True)
info = B.build()

def inst(name, loc, rz=0, scale=1):
    for p in info[name]:
        ob = p["ob"].copy(); ob.location = loc; ob.rotation_euler = (0,0,math.radians(rz)); ob.scale = (scale,)*3
        bpy.context.scene.collection.objects.link(ob)

def hide_sources():
    for c in bpy.context.scene.collection.children:
        bpy.context.view_layer.layer_collection.children[c.name].exclude = True

def setup(w, h, samples, ground=None):
    sc = bpy.context.scene
    sc.render.engine = 'CYCLES'; sc.cycles.samples = samples; sc.cycles.use_denoising = True
    sc.render.resolution_x, sc.render.resolution_y = w, h
    sc.view_settings.view_transform = 'Standard'; sc.view_settings.exposure = -0.08
    wo = bpy.data.worlds.new("w"); sc.world = wo; wo.use_nodes = True
    nt = wo.node_tree; bg = nt.nodes["Background"]
    tc = nt.nodes.new("ShaderNodeTexCoord"); sep = nt.nodes.new("ShaderNodeSeparateXYZ")
    mr = nt.nodes.new("ShaderNodeMapRange"); mr.inputs["From Min"].default_value = -0.5; mr.inputs["From Max"].default_value = 0.35
    ramp = nt.nodes.new("ShaderNodeValToRGB")
    els = ramp.color_ramp.elements
    els[0].position = 0; els[0].color = (*B.lin((196,160,235)),1)
    els[1].position = 1; els[1].color = (*B.lin((72,146,245)),1)
    e = els.new(0.55); e.color = (*B.lin((188,232,255)),1)
    nt.links.new(tc.outputs["Generated"], sep.inputs[0]); nt.links.new(sep.outputs["Z"], mr.inputs["Value"])
    nt.links.new(mr.outputs[0], ramp.inputs[0]); nt.links.new(ramp.outputs[0], bg.inputs["Color"])
    bg.inputs["Strength"].default_value = 0.82
    sun = bpy.data.lights.new("sun", 'SUN'); sun.energy = 3.1; sun.color = (1.0, 0.93, 0.82); sun.angle = math.radians(6)
    so = bpy.data.objects.new("sun", sun); sc.collection.objects.link(so)
    so.rotation_euler = (math.radians(46), 0, math.radians(-34))

def camera(target, az, el, dist, lens=50, ortho=None):
    cam = bpy.data.cameras.new("c"); cam.lens = lens
    if ortho: cam.type = 'ORTHO'; cam.ortho_scale = ortho
    co = bpy.data.objects.new("c", cam); bpy.context.scene.collection.objects.link(co)
    a, e = math.radians(az), math.radians(el)
    d = Vector((math.sin(a)*math.cos(e), -math.cos(a)*math.cos(e), math.sin(e)))
    co.location = Vector(target) + d*dist
    co.rotation_euler = (-d).to_track_quat('-Z','Y').to_euler()
    cam.clip_end = 3000
    bpy.context.scene.camera = co
    return co

def label(text, loc, size, cam):
    cu = bpy.data.curves.new("t", 'FONT'); cu.body = text; cu.size = size; cu.align_x = 'CENTER'
    m = bpy.data.materials.get("_txt")
    if not m:
        m = bpy.data.materials.new("_txt"); m.use_nodes = True
        nt = m.node_tree; em = nt.nodes.new("ShaderNodeEmission"); em.inputs[0].default_value = (0.02,0.015,0.05,1)
        nt.links.new(em.outputs[0], nt.nodes["Material Output"].inputs[0])
    cu.materials.append(m)
    ob = bpy.data.objects.new("t", cu); bpy.context.scene.collection.objects.link(ob)
    ob.location = loc; ob.rotation_euler = cam.rotation_euler
    ob.visible_shadow = False

def floor(z=-0.07):
    me = bpy.data.meshes.new("f"); s = 900
    me.from_pydata([(-s,-s,z),(s,-s,z),(s,s,z),(-s,s,z)], [], [(0,1,2,3)])
    m = bpy.data.materials.new("_floor"); m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]; b.inputs["Base Color"].default_value = (*B.lin((226,218,240)),1); b.inputs["Roughness"].default_value = 0.9
    me.materials.append(m)
    bpy.context.scene.collection.objects.link(bpy.data.objects.new("f", me))

def grid(rows, cell_w, cell_h, path, w, h, samples, el=26, az=28, names=None):
    """Lay models on a screen-aligned grid: one independent row per depth step."""
    setup(w, h, samples)
    e = math.radians(el)
    ncol = max(len(r) for r in rows)
    depth = cell_h/math.sin(e)      # world depth giving cell_h on screen
    total_w = ncol*cell_w
    cam = camera((0, 0, 0), 0, el, 800, ortho=max(total_w, len(rows)*cell_h*w/h)*1.02)
    for j, row in enumerate(rows):
        y = ((len(rows)-1)/2 - j)*depth
        for i, (name, text, scale, turn) in enumerate(row):
            x = (i - (len(row)-1)/2)*cell_w
            lift = -min(min(v.co.z for v in p['ob'].data.vertices) for p in info[name])*scale
            inst(name, (x, y, max(lift, 0)), az if turn is None else turn, scale)
            label(text, (x, y - 11.5, 0.3), cell_h*0.062, cam)
    up = Vector((0, math.sin(e), math.cos(e)))
    cam.location += up*(cell_h*0.22)
    floor()
    render(path)

def render(path):
    hide_sources()
    bpy.context.scene.render.filepath = path
    bpy.ops.render.render(write_still=True)

NAMES = ["Foreuse à manivelle","Chemin de planches","Foreuse à vapeur","Cabane du mineur","Foreuse électrique","Lampadaire",
         "Wagonnet","Clôture de bois","Foreuse hydraulique","Fontaine","Tour de forage","Pont suspendu","Usine de cristal","Phare de la mine"]

def scene(samples, w=1600, h=900):
    setup(w, h, samples)
    # island-local Roblox (x, z) -> Blender (x, -z); fronts face the central path
    cols = [-22, 22, -36, 36]; rows = [-28, -12, 4, 20]
    inst("island", (0,0,0))
    for i in range(14):
        x, z = cols[i % 4], rows[i // 4]
        inst(f"b{i+1:02d}", (x, -z, 0), 90 if x < 0 else -90)
    inst("lantern_arch", (0, 40, 0), 180)
    inst("bridge", (0, 56, -0.02))
    inst("mine_island", (0, 132, -0.04))
    for k, (n, x, y, s) in enumerate((("tree_round",-41,35,1.25), ("tree_pine",-32,38,1.1), ("tree_pine",16,39,1.0), ("tree_round",-20,39,0.9),
            ("tree_pine",-42,-36,1.3), ("tree_round",-30,-37,1.2), ("tree_round",40,-35,1.35), ("tree_pine",30,-38,1.1), ("tree_pine",-13,-38,0.9),
            ("tree_round",13,-37,0.95), ("rock_a",-9,36,0.9), ("rock_b",12,34,1.0), ("bush",-17,36,1.2), ("bush",20,38,1.1),
            ("rock_b",-43,-22,1.1), ("rock_a",43,-20,1.0), ("bush",-12,-22,1.0), ("bush",12,-30,1.1), ("rock_a",2,-38,1.0))):
        inst(n, (x, y, 0), k*67, s)
    for k, (x, y) in enumerate(((-7,30),(7,30),(-7,18),(7,4),(-7,-4),(7,-18),(-7,-30),(29,30),(-29,30),(13,18),(-13,4),(29,-30),(-29,-30))):
        inst("flower_patch", (x, y, 0), k*53, 0.85)
    # walkway and pads (game parts, preview only)
    def slab(x, y, sx, sy, sz, key):
        B.model("_s" + str(len(B.ORDER))); B.box(key, (sx, sy, sz), (x, y, sz/2), bevel=0.04)
        for (k, a), bm in B.CUR.items():
            me = bpy.data.meshes.new("s"); bm.to_mesh(me); me.materials.append(B.material(k))
            bpy.context.scene.collection.objects.link(bpy.data.objects.new("s", me))
    B.M["_path"] = ((236,212,160), "Slate")
    slab(0, 0, 10, 83.6, 0.08, "_path")
    slab(0, -24, 8, 8, 0.4, "neon_blue"); slab(0, 8, 9, 9, 0.6, "gold"); slab(11, -9, 6, 6, 0.6, "red")
    # a few crystals on the mine island
    zs = ["crystal_quartz","crystal_amethyste","crystal_saphir","crystal_emeraude","crystal_stellaire"]
    for i, n in enumerate(zs):
        a = math.radians(90 + i*72)
        cx, cz = math.cos(a)*42, math.sin(a)*42
        for k in range(7):
            b = k*2.4
            inst(n, (cx + math.cos(b)*(3+k), 132 - cz + math.sin(b)*(3+k), 0), k*40, 1.1)
    so = bpy.data.objects["sun"]; so.rotation_euler = (math.radians(48), 0, math.radians(148))
    fl = bpy.data.lights.new("fill", 'SUN'); fl.energy = 0.7; fl.color = (0.75,0.82,1.0)
    fo = bpy.data.objects.new("fill", fl); bpy.context.scene.collection.objects.link(fo); fo.rotation_euler = (math.radians(65), 0, math.radians(-100))
    mr = next(n for n in bpy.context.scene.world.node_tree.nodes if n.type == 'MAP_RANGE'); mr.inputs["From Min"].default_value = -0.85
    camera((0, 14, -4), 180-24, 25, 186, lens=47)
    render(OUT + "/scene.png")

if __name__ == "__main__":
    what = sys.argv[1]
    if what == "sheet":
        rows = [[(f"b{i+1:02d}", NAMES[i], 1, None) for i in range(a, a+7)] for a in (0, 7)]
        grid(rows, 16.5, 29, OUT + "/batiments.png", 1900, 1100, int(sys.argv[2]), el=24, az=32)
    elif what == "cristaux":
        rows = [[(f"crystal_{n}", t, 1.6, 0) for n, t in (("quartz","Quartz"),("amethyste","Améthyste"),("saphir","Saphir"),("emeraude","Émeraude"),("stellaire","Stellaire"))] + [("pickaxe","Pioche",2.6,90)],
                [("tree_round","Arbre",0.8,20), ("tree_pine","Sapin",0.8,20), ("rock_a","Rocher A",1.4,10), ("rock_b","Rocher B",1.4,10), ("bush","Buisson",1.6,10), ("flower_patch","Fleurs",1.6,10)],
                [("bridge","Pont",0.42,62), ("lantern_arch","Arche",0.48,20), ("island","Île joueur",0.11,35), ("mine_island","Île mine",0.08,20)]]
        grid(rows, 12.5, 13.5, OUT + "/cristaux.png", 1600, 1000, int(sys.argv[2]), el=22)
    elif what == "scene":
        scene(int(sys.argv[2]))
    elif what == "one":
        names = sys.argv[3:]
        rows = [[(n, n, 1, None) for n in names[a:a+3]] for a in range(0, len(names), 3)]
        grid(rows, 14, 17, "/tmp/one.png", 1500, 500*len(rows), int(sys.argv[2]))
