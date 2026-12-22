"""Ile Miniere: all 3D models, FBX export, Roblox manifest. Run:  v/bin/python build.py
1 unit = 1 stud, Z up, origin at base centre, front = -Y.  Roblox = (x, z, -y)."""
import bpy, bmesh, math, random, os, sys
from mathutils import Vector, Matrix, noise

PROJ = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
FBX = PROJ + "/assets/ile-miniere-modeles.fbx"
BLEND = PROJ + "/assets/ile-miniere-modeles.blend"
LUAU = PROJ + "/src/ReplicatedStorage/Config/Models.luau"

# ---------------------------------------------------------------- materials (sRGB, Enum.Material)
M = {
 "wood": ((184,116,62),"Wood"), "wood_dark": ((118,70,40),"Wood"), "plank": ((233,184,112),"WoodPlanks"),
 "iron": ((168,178,196),"Metal"), "iron_dark": ((64,66,88),"Metal"), "steel": ((220,228,240),"Metal"),
 "brass": ((245,186,62),"Metal"), "copper": ((222,116,60),"Metal"), "gold": ((255,205,55),"Metal"),
 "red": ((232,62,68),"SmoothPlastic"), "red_dark": ((172,38,62),"Slate"), "white": ((255,246,230),"SmoothPlastic"),
 "yellow": ((255,200,36),"SmoothPlastic"), "blue": ((42,140,240),"SmoothPlastic"), "blue_dark": ((34,82,178),"Metal"),
 "purple": ((156,86,232),"SmoothPlastic"), "purple_dark": ((100,52,170),"SmoothPlastic"),
 "stone": ((170,164,190),"Slate"), "stone_light": ((235,232,245),"Marble"), "rock": ((146,112,142),"Rock"),
 "rock_dark": ((88,68,108),"Rock"), "dirt": ((192,122,74),"Slate"), "mine_top": ((158,146,178),"Slate"),
 "grass": ((112,208,72),"Grass"), "grass_dark": ((70,168,64),"Grass"), "leaf": ((76,190,82),"Grass"),
 "leaf_light": ((150,222,70),"Grass"), "pine": ((34,142,100),"Grass"), "rope": ((214,166,104),"Fabric"),
 "leather": ((150,60,52),"Fabric"), "pink": ((255,112,170),"SmoothPlastic"),
 "glow": ((255,214,80),"Neon"), "glow_orange": ((255,128,36),"Neon"), "water": ((70,200,255),"Glass"),
 "water_light": ((180,240,255),"Neon"), "neon_blue": ((60,190,255),"Neon"), "neon_cyan": ((60,235,230),"Neon"),
 "neon_purple": ((196,96,255),"Neon"),
 "quartz": ((184,212,255),"Glass"), "quartz_hi": ((236,246,255),"Glass"),
 "amethyste": ((160,74,240),"Glass"), "amethyste_hi": ((214,140,255),"Neon"),
 "saphir": ((34,92,245),"Glass"), "saphir_hi": ((84,176,255),"Neon"),
 "emeraude": ((18,176,96),"Glass"), "emeraude_hi": ((70,245,140),"Neon"),
 "stellaire": ((255,170,30),"Glass"), "stellaire_hi": ((255,214,52),"Neon"),
}

MODELS = {}          # name -> {(mat, anim): bmesh}
ORDER = []
CUR = None
rng = random.Random(1)

def model(name):
    global CUR, rng
    CUR = MODELS[name] = {}
    ORDER.append(name)
    rng = random.Random(name)

def T(x=0, y=0, z=0, rx=0, ry=0, rz=0):
    return Matrix.Translation((x, y, z)) @ Matrix.Rotation(math.radians(rz), 4, 'Z') @ \
        Matrix.Rotation(math.radians(ry), 4, 'Y') @ Matrix.Rotation(math.radians(rx), 4, 'X')

def emit(bm, mat, anim=None, mtx=None, smooth=False):
    """Close-shell bmesh -> fix normals, transform, merge into the current model bucket."""
    assert mat in M, mat
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    if bm.calc_volume(signed=True) < 0:
        bmesh.ops.reverse_faces(bm, faces=bm.faces)
    if mtx:
        bm.transform(mtx)
    for f in bm.faces:
        f.smooth = smooth
    if smooth:
        bm.normal_update()
        for e in bm.edges:
            if len(e.link_faces) == 2 and e.calc_face_angle(0) > math.radians(40):
                e.smooth = False
    dst = CUR.setdefault((mat, anim), bmesh.new())
    me = bpy.data.meshes.new("tmp"); bm.to_mesh(me); dst.from_mesh(me)
    bpy.data.meshes.remove(me); bm.free()

# ---------------------------------------------------------------- primitives (all bevelled / tapered)
def box(mat, size, pos=(0,0,0), rot=(0,0,0), bevel=None, taper=(1,1), jit=0.0, anim=None, base=False, shift=(0,0)):
    """Bevelled box. taper scales the top face, shift moves it, base=True puts origin at bottom."""
    sx, sy, sz = size
    bm = bmesh.new()
    z0 = 0 if base else -sz/2
    vs = []
    for k, (z, tx, ty) in enumerate(((z0, 1, 1), (z0+sz, taper[0], taper[1]))):
        for a, b in ((-1,-1),(1,-1),(1,1),(-1,1)):
            j = Vector((rng.uniform(-jit,jit), rng.uniform(-jit,jit), rng.uniform(-jit,jit)))
            vs.append(bm.verts.new(Vector((a*sx/2*tx + k*shift[0], b*sy/2*ty + k*shift[1], z)) + j))
    for f in ((0,3,2,1),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)):
        bm.faces.new([vs[i] for i in f])
    bv = min(size)*0.18 if bevel is None else bevel
    if bv > 0:
        bmesh.ops.bevel(bm, geom=list(bm.edges), offset=bv, segments=1, affect='EDGES', profile=0.5, clamp_overlap=True)
    emit(bm, mat, anim, T(*pos, *rot))

def lathe(mat, profile, n=12, pos=(0,0,0), rot=(0,0,0), anim=None, smooth=False, jit=0.0, twist=0.0, sx=1, sy=1, wave=0.0):
    """Surface of revolution from [(radius, z)...]; radius 0 = pointed end, otherwise capped."""
    bm = bmesh.new()
    rings = []
    for i, (r, z) in enumerate(profile):
        if r <= 1e-4:
            rings.append([bm.verts.new((0, 0, z))])
            continue
        ring = []
        for k in range(n):
            a = 2*math.pi*(k + 0.5)/n + twist*i
            rr = r*(1 + rng.uniform(-jit, jit))*(1 + (wave if k % 2 else -wave))
            ring.append(bm.verts.new((rr*math.cos(a)*sx, rr*math.sin(a)*sy, z)))
        rings.append(ring)
    for a, b in zip(rings, rings[1:]):
        for k in range(n):
            j = (k+1) % n
            if len(a) == 1: bm.faces.new((a[0], b[j], b[k]))
            elif len(b) == 1: bm.faces.new((a[k], a[j], b[0]))
            else: bm.faces.new((a[k], a[j], b[j], b[k]))
    if len(rings[0]) > 1: bm.faces.new(rings[0][::-1])
    if len(rings[-1]) > 1: bm.faces.new(rings[-1])
    emit(bm, mat, anim, T(*pos, *rot), smooth)

def cyl(mat, r, h, pos=(0,0,0), rot=(0,0,0), n=10, r2=None, bevel=None, anim=None, centre=False, **kw):
    """Chamfered (optionally tapered) cylinder, base at pos unless centre=True."""
    r2 = r if r2 is None else r2
    b = min(r, r2, h/2)*0.2 if bevel is None else bevel
    z0 = -h/2 if centre else 0
    lathe(mat, [(r-b, z0), (r, z0+b), (r2, z0+h-b), (r2-b, z0+h)], n, pos, rot, anim, **kw)

def ring(mat, R, r, pos=(0,0,0), rot=(0,0,0), n=14, m=6, anim=None, smooth=True):
    bm = bmesh.new()
    V = [[bm.verts.new(((R + r*math.cos(2*math.pi*j/m))*math.cos(2*math.pi*i/n),
                        (R + r*math.cos(2*math.pi*j/m))*math.sin(2*math.pi*i/n),
                        r*math.sin(2*math.pi*j/m))) for j in range(m)] for i in range(n)]
    for i in range(n):
        for j in range(m):
            bm.faces.new((V[i][j], V[(i+1)%n][j], V[(i+1)%n][(j+1)%m], V[i][(j+1)%m]))
    emit(bm, mat, anim, T(*pos, *rot), smooth)

def tube(mat, pts, r, n=6, anim=None, smooth=True, taper=1.0):
    """Capped tube along a polyline (ropes, pipes, arms)."""
    pts = [Vector(p) for p in pts]
    bm = bmesh.new(); rings = []
    up = None
    for i, p in enumerate(pts):
        d = (pts[min(i+1, len(pts)-1)] - pts[max(i-1, 0)]).normalized()
        if up is None:
            up = d.orthogonal().normalized()
        else:
            up = (up - d*up.dot(d)).normalized()
        side = d.cross(up)
        rr = r*(1 + (taper-1)*i/(len(pts)-1))
        rings.append([bm.verts.new(p + (up*math.cos(2*math.pi*k/n) + side*math.sin(2*math.pi*k/n))*rr) for k in range(n)])
    for a, b in zip(rings, rings[1:]):
        for k in range(n):
            bm.faces.new((a[k], a[(k+1)%n], b[(k+1)%n], b[k]))
    bm.faces.new(rings[0][::-1]); bm.faces.new(rings[-1])
    emit(bm, mat, anim, None, smooth)

def blob(mat, size, pos, sub=2, jit=0.14, rot=(0,0,0), anim=None, flat_bottom=None, smooth=False):
    """Lumpy icosphere (rocks, foliage). flat_bottom = lowest z kept, in world units."""
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=sub, radius=1)
    for v in bm.verts:
        v.co *= 1 + rng.uniform(-jit, jit)
        v.co.x *= size[0]/2; v.co.y *= size[1]/2; v.co.z *= size[2]/2
    bm.transform(T(*pos, *rot))
    if flat_bottom is not None:
        for v in bm.verts:
            if v.co.z < flat_bottom: v.co.z = flat_bottom
        bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=0.02)
        bmesh.ops.dissolve_degenerate(bm, edges=bm.edges, dist=0.01)
    emit(bm, mat, anim, None, smooth)

def prism(mat, poly, th, pos=(0,0,0), rot=(0,0,0), bevel=0.12, anim=None):
    """Extrude a 2D polygon drawn in the XZ plane (facing -Y), thickness th along Y."""
    bm = bmesh.new()
    a = [bm.verts.new((x, -th/2, z)) for x, z in poly]
    b = [bm.verts.new((x, th/2, z)) for x, z in poly]
    n = len(poly)
    bm.faces.new(a); bm.faces.new(b[::-1])
    for i in range(n):
        j = (i+1) % n
        bm.faces.new((a[j], a[i], b[i], b[j]))
    if bevel > 0:
        bmesh.ops.bevel(bm, geom=list(bm.edges), offset=bevel, segments=1, affect='EDGES', profile=0.5, clamp_overlap=True)
    emit(bm, mat, anim, T(*pos, *rot))

def gem(mat, r, h, pos=(0,0,0), rot=(0,0,0), n=6, tip=0.3, anim=None, sy=1.0, belly=1.1, jit=0.06):
    """Faceted pointed crystal, base at pos."""
    lathe(mat, [(r*0.72, 0), (r*belly, h*(1-tip)*0.55), (r*0.92, h*(1-tip)), (0, h)], n, pos, rot, anim, jit=jit, sy=sy)

def arc(cx, cz, R, a0, a1, n, y=0):
    return [(cx + R*math.cos(math.radians(a0 + (a1-a0)*i/n)), y, cz + R*math.sin(math.radians(a0 + (a1-a0)*i/n))) for i in range(n+1)]

def rocks(spots, mat="rock", sub=1):
    for x, y, s in spots:
        blob(mat, (s*1.25, s*1.1, s), (x, y, s*0.32), sub=sub, jit=0.2, rot=(0,0,rng.uniform(0,180)), flat_bottom=0.0)

def tuft(x, y, s=1.0, mat="leaf"):
    for k in range(3):
        a = k*2.1 + rng.random()
        lathe(mat, [(0.16*s, 0), (0.09*s, 0.5*s), (0, 0.95*s)], 4, (x+0.18*s*math.cos(a), y+0.18*s*math.sin(a), 0),
              (-math.sin(a)*22, math.cos(a)*22, 0))

def flower(x, y, h, mat, s=1.0):
    tube("leaf", [(x, y, 0), (x+0.08, y, h*0.6), (x, y, h)], 0.08*s, n=4)
    lathe(mat, [(0.12*s, -0.05), (0.5*s, 0.14*s), (0.34*s, 0.2*s), (0, 0.06*s)], 8, (x, y, h), (14, 0, 0), wave=0.28)
    blob("glow", (0.3*s,)*3, (x, y, h+0.14*s), sub=1, jit=0)

# ================================================================ BUILDINGS
def b01():  # hand-crank drill
    model("b01")
    cyl("wood_dark", 5.2, 0.7, n=10)
    for i in range(-3, 4):
        w = 2*math.sqrt(max(4.7**2 - (i*1.3)**2, 1))
        box("wood", (w, 1.18, 0.35), (0, i*1.3, 0.78), jit=0.05, bevel=0.1)
    for s in (-1, 1):   # A-frame
        for t in (-1, 1):
            box("wood_dark", (0.95, 0.95, 7.2), (s*3.0, t*1.9, 0.7), base=True, shift=(-s*0.7, -t*1.5), taper=(0.8, 0.8))
        box("wood", (0.6, 3.3, 0.5), (s*2.7, 0, 3.6))
        cyl("iron", 0.3, 0.3, (s*2.32, -0.65, 7.75), (90,0,0), n=6)
    box("wood", (6.2, 1.6, 1.2), (0, 0, 8.0), jit=0.06)
    for x in (-2.3, 2.3):
        box("iron", (0.5, 1.85, 1.45), (x, 0, 8.0))
    cyl("iron", 0.55, 6.2, (0, 0, 2.6), n=8)
    lathe("iron", [(0, 0.6), (0.7, 1.6), (0.45, 1.75), (1.05, 2.6), (0.7, 2.75), (1.35, 3.7), (1.35, 4.0), (0.7, 4.1)], 8, twist=0.2)
    for k in range(10):  # gear
        a = k*36
        box("brass", (0.5, 0.55, 0.45), (1.55*math.cos(math.radians(a)), 1.55*math.sin(math.radians(a)), 8.95), (0,0,a))
    cyl("brass", 1.45, 0.55, (0, 0, 8.65), n=12)
    # spinning capstan wheel
    cyl("red", 0.55, 0.9, (0,0,9.2), anim="spin", n=8)
    for k in range(4):
        a = math.radians(k*90)
        tube("red", [(0.3*math.cos(a), 0.3*math.sin(a), 9.75), (2.9*math.cos(a), 2.9*math.sin(a), 9.75)], 0.22, n=6, anim="spin")
        blob("red", (0.85,0.85,0.85), (2.95*math.cos(a), 2.95*math.sin(a), 9.75), sub=1, jit=0, anim="spin")
    ring("red", 2.0, 0.2, (0,0,9.75), anim="spin", n=16, m=5)
    rocks([(3.7,-3.6,1.7), (4.6,-2.2,1.0), (2.5,-4.5,0.9)])
    for x, y, z, ry in ((3.6,-3.6,1.2,20), (4.2,-3.0,0.9,45), (2.9,-4.0,0.8,-35)):
        gem("neon_cyan", 0.36, 1.2, (x,y,z), (ry*0.5, ry, 0), n=5)

def b02():  # plank path
    model("b02")
    for i in range(-2, 3):
        y = i*2.2
        x = -4.35
        parts = [rng.uniform(3.2, 5.4)]; parts.append(8.7 - parts[0])
        for k, w in enumerate(parts):
            box("plank" if (i + k) % 2 else "wood", (w-0.14, 1.88, 0.42), (x + w/2, y + rng.uniform(-.08,.08), 0.23),
                (0, 0, rng.uniform(-1.6, 1.6)), bevel=0.14, jit=0.05)
            x += w
    for s in (-1, 1):
        box("wood_dark", (0.6, 11.0, 0.55), (s*4.75, 0, 0.3), bevel=0.14)
        for y in (-5.45, 0, 5.45):
            cyl("wood_dark", 0.45, 0.7, (s*5.1, y, 0), n=7, r2=0.38)
            cyl("plank", 0.5, 0.25, (s*5.1, y, 0.63), n=7)
    rocks([(-5.45,-3,0.8), (5.4,2.6,0.9), (5.35,3.5,0.6)], "stone")
    for x, y in ((-5.5,2.8), (5.5,-2.8), (-5.45,-3.8), (5.45,4.5)):
        tuft(x, y, 0.9)

def b03():  # steam drill
    model("b03")
    for s in (-1, 1):   # skids + wheels
        for x in (-2.6, 1.6):
            cyl("iron_dark", 1.25, 0.7, (x, s*2.35, 1.25), (90,0,0), n=12, centre=True, bevel=0.2)
            cyl("brass", 0.45, 0.9, (x, s*2.45, 1.25), (90,0,0), n=8, centre=True)
    box("iron_dark", (7.6, 3.6, 0.8), (-0.4, 0, 1.6))
    lathe("copper", [(1.7,-3.4), (2.15,-3.0), (2.3,0), (2.15,3.0), (1.7,3.4)], 14, (-0.6,0,4.0), (0,90,0), smooth=True)
    for x in (-2.7, -0.6, 1.5):
        ring("brass", 2.3, 0.2, (x, 0, 4.0), (0,90,0), n=16, m=5)
    cyl("brass", 1.3, 0.55, (2.8, 0, 4.0), (0,90,0), n=12)
    cyl("glow_orange", 0.8, 0.3, (3.3, 0, 4.0), (0,90,0), n=10)
    lathe("iron_dark", [(0.95,0), (0.75,0.4), (0.62,2.9), (1.05,3.6), (1.15,4.0), (0.85,4.0), (0.7,3.6)], 10, (-2.1,0,5.8))
    ring("brass", 0.75, 0.17, (-2.1,0,7.6), n=10, m=5)
    cyl("iron_dark", 0.95, 1.4, (0.8,0,5.8), n=10)     # piston sleeve
    cyl("brass", 1.1, 0.3, (0.8,0,7.0), n=10)
    cyl("red", 0.45, 2.2, (0.8,0,6.3), anim="bob", n=8)
    cyl("red", 0.95, 0.75, (0.8,0,8.3), anim="bob", n=10, bevel=0.2)
    # furnace door + gauge on the front
    box("iron_dark", (2.2, 0.6, 1.9), (-1.6, -2.2, 3.4), bevel=0.2)
    for k in range(3):
        box("glow_orange", (0.32, 0.2, 1.15), (-2.15 + k*0.55, -2.52, 3.4), bevel=0.06)
    cyl("brass", 0.65, 0.4, (0.5, -2.2, 4.4), (90,0,0), n=10)
    box("iron_dark", (0.12, 0.1, 0.7), (0.5, -2.65, 4.5), (0,35,0))
    # front drill
    tube("brass", [(3.0,0,3.3), (4.4,0,3.4), (4.6,0,2.6)], 0.42, n=8)
    lathe("iron", [(0,0), (0.5,0.55), (0.3,0.65), (0.8,1.35), (0.55,1.45), (1.05,2.25), (0.5,2.5)], 8, (4.6,0,0.15), twist=0.25)
    rocks([(4.6,1.5,1.0), (4.5,-1.6,1.2), (3.4,-2.6,0.7)])

def b04():  # miner cabin
    model("b04")
    for y, n in ((-3.45, 4), (3.45, 3)):
        for k in range(n):
            box("stone", (8.4/n - 0.1, 0.9, 1.0), (-4.2 + 8.4/n*(k+0.5), y, 0.45), jit=0.1, bevel=0.2)
    for x in (-3.85, 3.85):
        for y in (-1.45, 1.45):
            box("stone", (0.9, 2.75, 1.0), (x, y, 0.45), jit=0.1, bevel=0.2)
    for k in range(5):   # stacked planks walls, flaring outward
        z = 1.25 + k*1.02
        box("wood", (7.5 + k*0.09, 6.5 + k*0.09, 0.98), (0, 0, z), bevel=0.2, jit=0.03)
    for x in (-3.95, 3.95):
        for y in (-3.45, 3.45):
            box("wood_dark", (0.8, 0.8, 5.4), (x, y, 0.8), base=True, taper=(1.05,1.05), shift=(x*0.04, y*0.04))
    gable = [(-3.9, 5.9), (3.9, 5.9), (0, 9.2)]
    for y in (-3.15, 3.15):
        prism("wood_dark", gable, 0.5, (0, y, 0))
    ang = math.degrees(math.atan2(3.6, 4.6))
    for s in (-1, 1):    # shingle courses
        for k in range(4):
            t = (k + 0.5)/4
            x = s*(5.2 - 5.05*t); z = 5.75 + 3.95*t + 0.05
            box("red" if k % 2 else "red_dark", (1.85, 8.2 - 0.12*(k%2), 0.5), (x, 0, z), (0, s*ang, 0), bevel=0.16)
    box("red_dark", (0.9, 8.5, 0.65), (0, 0, 9.95), bevel=0.25)
    # door (round top), windows
    door = [(-1.15,0), (1.15,0), (1.15,2.7), (0.8,3.35), (0,3.65), (-0.8,3.35), (-1.15,2.7)]
    prism("wood_dark", [(x*1.22, z*1.1) for x, z in door], 0.35, (0, -3.45, 0.85))
    prism("plank", door, 0.35, (0, -3.62, 0.85))
    blob("glow", (0.35,)*3, (0.65, -3.82, 2.5), sub=1, jit=0)
    box("stone", (3.2, 1.4, 0.45), (0, -4.3, 0.25), jit=0.08)
    for s in (-1, 1):   # side windows
        box("wood_dark", (0.3, 1.9, 1.9), (s*3.9, -0.6, 3.6), bevel=0)
        box("glow", (0.2, 1.4, 1.4), (s*4.04, -0.6, 3.6), bevel=0)
        box("wood_dark", (0.2, 0.16, 1.45), (s*4.12, -0.6, 3.6), bevel=0)
    for x in (-2.55, 2.55):
        box("wood_dark", (1.95, 0.35, 1.95), (x, -3.5, 3.7))
        box("glow", (1.45, 0.2, 1.45), (x, -3.68, 3.7), bevel=0.06)
        box("wood_dark", (0.16, 0.2, 1.5), (x, -3.8, 3.7), bevel=0)
        box("wood_dark", (1.5, 0.2, 0.16), (x, -3.8, 3.7), bevel=0)
        box("plank", (2.2, 0.7, 0.3), (x, -3.65, 2.55))
    for k, z in enumerate((7.5, 8.6, 9.7, 10.7)):   # crooked stone chimney
        box("stone", (1.45-0.06*k, 1.45-0.06*k, 1.1), (2.4 + 0.1*k, 1.6, z), (0, rng.uniform(-4,4), rng.uniform(-8,8)), jit=0.08, bevel=0.2)
    box("stone", (2.0, 2.0, 0.45), (2.75, 1.6, 11.4))
    prism("plank", [(-1.1,-0.65), (1.1,-0.65), (1.25,0), (1.1,0.65), (-1.1,0.65), (-1.25,0)], 0.3, (0, -3.55, 6.9))
    for s in (-1, 1):   # tiny crossed pickaxes on the sign
        box("wood_dark", (0.17, 0.15, 1.3), (0, -3.75, 6.85), (0, s*45, 0), bevel=0.03)
        prism("stone", [(-0.55,0.0), (0,0.24), (0.55,0.0), (0,0.08)], 0.14, (s*0.43, -3.8, 7.28), (0, s*45, 0), bevel=0.02)

def b05():  # electric drill (tesla tower)
    model("b05")
    cyl("iron_dark", 5.0, 0.9, n=8, bevel=0.3)
    cyl("yellow", 3.8, 0.45, (0,0,0.8), n=8)
    cyl("iron_dark", 3.0, 0.8, (0,0,1.1), n=8)
    lathe("blue", [(1.9,1.8), (1.5,2.4), (0.85,7.6), (1.2,8.2), (0.9,8.5)], 8)
    for k, z in enumerate((3.4, 4.9, 6.4)):
        ring("neon_blue", 1.75 - k*0.22, 0.28, (0,0,z), n=16, m=6)
    for a in (30, 150, 270):
        c, s = math.cos(math.radians(a)), math.sin(math.radians(a))
        tube("iron", [(0.7*c,0.7*s,8.3), (2.0*c,2.0*s,9.2), (2.1*c,2.1*s,10.4), (1.6*c,1.6*s,11.3)], 0.25, n=6, taper=0.6)
        tube("iron", [(3.5*c,3.5*s,0.9), (3.1*c,3.1*s,2.9), (1.3*c,1.3*s,3.9)], 0.32, n=6)
    blob("glow", (3.1,3.1,3.1), (0,0,10.6), sub=2, jit=0, smooth=False)
    ring("iron", 1.75, 0.16, (0,0,10.6), (22,0,0), n=18, m=5)
    cyl("iron", 0.3, 1.0, (0,0,11.95), n=6)
    blob("neon_blue", (0.7,)*3, (0,0,13.2), sub=1, jit=0)
    for a in (45, 135, 225, 315):     # spinning arms (4-fold: bbox centred on the axis)
        c, s = math.cos(math.radians(a)), math.sin(math.radians(a))
        box("yellow", (2.6, 0.7, 0.5), (3.0*c, 3.0*s, 2.35), (0,0,a), anim="spin", taper=(0.85,0.7))
        gem("yellow", 0.55, 1.2, (4.3*c, 4.3*s, 2.75), (180,0,0), n=4, anim="spin")
    ring("yellow", 1.85, 0.3, (0,0,2.35), anim="spin", n=12, m=4, smooth=False)
    box("blue", (2.4, 1.2, 1.8), (0, -4.3, 1.6), taper=(1,0.6), shift=(0,0.2), bevel=0.2)
    box("neon_blue", (1.5, 0.15, 0.8), (0, -4.82, 1.75), (-12,0,0), bevel=0.04)

def lantern(x, y, z, s=1.0, hang=True, frame="iron_dark"):
    """Lantern centred at z."""
    box("glow", (1.1*s, 1.1*s, 1.35*s), (x,y,z), taper=(1.18,1.18), bevel=0.16*s)
    for a in (-1, 1):
        for b in (-1, 1):
            tube(frame, [(x+a*0.54*s, y+b*0.54*s, z-0.72*s), (x+a*0.65*s, y+b*0.65*s, z+0.72*s)], 0.09*s, n=4)
    cyl(frame, 0.75*s, 0.25*s, (x,y,z-0.92*s), n=4)
    lathe(frame, [(1.12*s, 0), (0.8*s, 0.28*s), (0.22*s, 0.7*s), (0, 0.85*s)], 4, (x,y,z+0.66*s))
    if hang:
        ring(frame, 0.22*s, 0.07*s, (x,y,z+1.65*s), (90,0,0), n=8, m=4)

def b06():  # lamp post
    model("b06")
    cyl("stone", 2.0, 0.7, n=8, bevel=0.2)
    cyl("stone", 1.45, 0.8, (0,0,0.6), n=8, r2=1.15)
    lathe("iron_dark", [(0.75,1.3), (0.55,1.9), (0.75,2.2), (0.45,2.6), (0.32,9.4), (0.55,9.7), (0.3,10.1), (0.25,11.2)], 8)
    for z in (4.6, 8.8):
        ring("brass", 0.45, 0.18, (0,0,z), n=10, m=5)
    for s in (-1, 1):
        pts = [(0,0,8.8), (s*0.7,0,10.1), (s*1.7,0,10.55), (s*2.7,0,10.2), (s*3.0,0,9.45)]
        tube("iron_dark", pts, 0.2, n=6)
        tube("brass", [(s*0.25,0,7.9)] + [(s*(1.35-0.5*math.cos(t)), 0, 9.05+0.5*math.sin(t)) for t in [i*0.7 for i in range(0,8)]], 0.1, n=5)
        lantern(s*3.0, 0, 7.75, 0.95)
    lantern(0, 0, 12.0, 1.3, hang=False)
    blob("brass", (0.55,)*3, (0,0,13.3), sub=1, jit=0)
    for x, y in ((-1.7,-1.2), (1.6,1.4), (1.8,-1.0)):
        tuft(x, y, 1.0)
    flower(-1.5, 1.5, 0.8, "pink", 0.9)

def b07():  # minecart
    model("b07")
    for k in range(-3, 4):
        box("wood_dark", (1.0, 6.0, 0.4), (k*1.6, 0, 0.2), (0,0,rng.uniform(-4,4)), jit=0.05)
    for s in (-1, 1):
        box("iron_dark", (11.4, 0.45, 0.4), (0, s*2.0, 0.55), bevel=0.1)
        for x in (-2.3, 2.3):
            cyl("iron_dark", 1.2, 0.65, (x, s*2.05, 1.85), (90,0,0), n=12, centre=True, bevel=0.2)
            cyl("iron", 0.45, 0.95, (x, s*2.2, 1.85), (90,0,0), n=8, centre=True)
    box("iron_dark", (6.2, 3.3, 0.7), (0, 0, 2.1))
    box("wood", (6.0, 3.5, 2.4), (0, 0, 2.35), base=True, taper=(1.3,1.35), bevel=0.3)
    for x in (-2.35, 2.35):
        box("iron", (0.55, 3.62, 2.45), (x, 0, 2.35), base=True, taper=(1.22,1.36), shift=(x*0.29, 0), bevel=0.1)
    for s in (-1, 1):
        box("iron", (8.3, 0.55, 0.55), (0, s*2.35, 4.75))
        box("iron", (0.55, 4.6, 0.55), (s*3.95, 0, 4.75))
    blob("rock", (7.0, 4.0, 2.2), (0,0,4.5), sub=2, jit=0.18)
    for x, y, z, rx, ry, m, h in ((-2.3,-0.4,5.3,15,-30,"neon_cyan",2.3), (-1.0,0.7,5.7,-20,-8,"neon_cyan",1.9),
                                   (0.5,-0.6,5.8,18,10,"neon_purple",2.7), (1.6,0.6,5.6,-22,28,"neon_purple",2.0),
                                   (2.6,-0.5,5.3,12,45,"neon_cyan",1.8), (-0.2,0.2,6.0,0,-14,"neon_purple",1.6)):
        gem(m, 0.74, h*0.9, (x,y,z-0.55), (rx,ry,0), n=6)
    rocks([(-4.6,-3.8,1.3), (-3.5,-4.3,0.8), (4.6,3.9,1.1)])
    gem("neon_cyan", 0.35, 1.1, (-4.5,-3.8,0.8), (20,-20,0), n=5)

def b08():  # fence garden
    model("b08")
    for y in (-4.5, 4.5):
        for i in range(-2, 3):
            x = i*2.6
            h = 3.3 + rng.uniform(-0.15, 0.3)
            box("wood", (0.95, 0.95, h), (x, y, 0), (rng.uniform(-3,3), rng.uniform(-3,3), rng.uniform(-6,6)), base=True,
                taper=(0.86,0.86), bevel=0.16)
            lathe("wood_dark", [(0.72,0), (0.72,0.22), (0, 0.95)], 4, (x, y, h-0.1))
        for z in (1.35, 2.55):
            for i in range(-2, 2):
                box("plank", (2.55, 0.32, 0.55), (i*2.6+1.3, y - 0.05, z + rng.uniform(-.1,.1)), (0, rng.uniform(-4,4), 0), bevel=0.11)
        blob("leaf", (2.6, 1.7, 1.7), (-3.6 if y < 0 else 3.3, y*0.86, 0.65), jit=0.14, flat_bottom=0)
        blob("leaf", (1.7, 1.4, 1.2), (-2.3 if y < 0 else 2.0, y*0.83, 0.45), jit=0.14, flat_bottom=0)
        for k in range(3):
            x = rng.uniform(-0.6, 3.6)*(1 if y < 0 else -1); yy = y*0.82 + rng.uniform(-.3,.3)
            flower(x, yy, rng.uniform(0.7,1.3), "pink" if k % 2 else "white", 0.95)
        for x in (-5, 1.6, 4.8):
            tuft(x, y*0.93, 0.9)

def b09():  # hydraulic drill
    model("b09")
    for s in (-1, 1):    # tracks
        prism("iron_dark", [(-4.3,0.6), (-3.6,0), (3.6,0), (4.3,0.6), (3.6,1.5), (-3.6,1.5)], 1.5, (0, s*3.1, 0), bevel=0.25)
        for x in (-3.0, -1.0, 1.0, 3.0):
            cyl("steel", 0.55, 0.3, (x, s*3.9, 0.75), (90,0,0), n=8, centre=True)
    box("blue_dark", (6.6, 4.8, 1.0), (0,0,1.6), bevel=0.3)
    box("blue", (5.6, 4.6, 3.6), (0,0,2.0), base=True, taper=(0.82,0.82), bevel=0.55)
    box("iron_dark", (5.2, 4.3, 0.6), (0,0,5.8), bevel=0.2)
    box("iron_dark", (3.0, 0.4, 1.9), (0,-2.22,3.7), (-12,0,0), bevel=0.12)
    box("neon_cyan", (2.4, 0.2, 1.35), (0,-2.46,3.75), (-12,0,0), bevel=0.05)
    for x in (-1.5, -0.5, 0.5, 1.5):
        box("steel", (0.55, 0.3, 0.55), (x, -2.55, 2.35), (0,45,0), bevel=0.08)
    cyl("blue_dark", 1.55, 0.9, (0,0,5.9), n=10)
    cyl("steel", 0.85, 2.4, (0,0,6.0), n=10, anim="bob")
    cyl("yellow", 1.5, 0.8, (0,0,8.1), n=10, bevel=0.25, anim="bob")
    lathe("yellow", [(1.0,8.85), (0.75,9.4), (0,10.3)], 10, anim="bob")
    for s in (-1, 1):
        cyl("blue_dark", 0.95, 4.6, (s*4.0,0,1.8), n=10)
        cyl("steel", 1.1, 0.4, (s*4.0,0,6.0), n=10)
        box("iron_dark", (1.6, 1.3, 1.0), (s*3.0,0,3.0))
        tube("iron_dark", [(s*4.0,0.9,2.4), (s*4.6,1.9,4.0), (s*3.4,1.8,6.0), (s*2.0,1.4,6.0)], 0.28, n=6)
        cyl("steel", 0.55, 2.4, (s*4.0,0,5.0), n=8, anim="bob")
        cyl("yellow", 1.1, 1.2, (s*4.0,0,7.2), n=10, bevel=0.3, anim="bob")

def b10():  # fountain
    model("b10")
    cyl("stone", 5.9, 0.5, n=12, bevel=0.15)
    lathe("stone_light", [(5.0,0.4), (5.45,1.7), (5.85,1.8), (5.8,2.3), (4.9,2.3), (4.75,1.4)], 12)
    cyl("water", 4.95, 0.5, (0,0,1.35), n=12, bevel=0.05)
    for k in range(12):
        a = math.radians(k*30 + 15)
        blob("gold", (0.55,)*3, (5.3*math.cos(math.radians(k*30+30)), 5.3*math.sin(math.radians(k*30+30)), 2.45), sub=1, jit=0)
    lathe("stone_light", [(1.7,1.6), (1.1,2.3), (0.75,3.2), (1.0,4.0), (0.8,4.4)], 8)
    lathe("stone_light", [(0.8,4.3), (2.6,4.9), (2.95,5.3), (2.9,5.6), (2.35,5.6), (2.2,5.15)], 10)
    cyl("water", 2.4, 0.35, (0,0,5.1), n=10, bevel=0.05)
    lathe("stone_light", [(0.7,5.3), (0.45,6.2), (0.55,6.8), (1.3,7.3), (1.35,7.6), (0.95,7.6)], 8)
    ring("gold", 0.6, 0.2, (0,0,6.6), n=10, m=5)
    for k in range(6):
        a = math.radians(k*60)
        c, s = math.cos(a), math.sin(a)
        tube("water_light", [(r*c, r*s, z) for r, z in ((2.55,5.45), (3.2,5.5), (3.75,4.8), (4.05,3.6), (4.15,1.8))], 0.24, n=5, taper=0.55)
        blob("water_light", (0.9,0.9,0.4), (4.15*c, 4.15*s, 1.9), sub=1, jit=0.2)
    lathe("neon_cyan", [(0,7.95), (0.9,9.1), (0,10.8)], 6, anim="bob")
    for k in range(3):
        a = math.radians(k*120)
        lathe("neon_cyan", [(0,8.7), (0.28,9.1), (0,9.6)], 4, (1.5*math.cos(a), 1.5*math.sin(a), 0), anim="bob")

def b11():  # derrick
    model("b11")
    H = 19.0
    def half(z): return 4.6 - 2.9*z/H
    for s in (-1, 1):
        for t in (-1, 1):
            box("iron_dark", (2.0, 2.0, 1.1), (s*4.6, t*4.6, 0.5), taper=(0.75,0.75), bevel=0.25)
            for k in range(4):    # red / white leg segments
                z0, z1 = 0.9 + k*(H-0.9)/4, 0.9 + (k+1)*(H-0.9)/4
                tube("red" if k % 2 == 0 else "white", [(s*half(z0), t*half(z0), z0), (s*half(z1), t*half(z1), z1)], 0.42, n=6, smooth=False)
    levels = [1.6, 6.0, 10.4, 14.8, H]
    for i, z in enumerate(levels):
        h = half(z)
        for a, b in (((-h,-h),(h,-h)), ((h,-h),(h,h)), ((h,h),(-h,h)), ((-h,h),(-h,-h))):
            if i: tube("iron_dark", [(a[0],a[1],z), (b[0],b[1],z)], 0.22, n=4, smooth=False)
            if i < 4:
                z2 = levels[i+1]; h2 = half(z2); f = h2/h
                tube("iron_dark", [(a[0],a[1],z), (b[0]*f,b[1]*f,z2)], 0.14, n=4, smooth=False)
    box("wood", (6.0, 6.0, 0.6), (0,0,H+0.2), bevel=0.2)
    for s in (-1, 1):
        for t in (-1, 1):
            box("iron_dark", (0.3, 0.3, 1.4), (s*2.75, t*2.75, H+0.4), base=True)
        box("yellow", (5.8, 0.28, 0.28), (0, s*2.75, H+1.8), anim=None)
        box("yellow", (0.28, 5.8, 0.28), (s*2.75, 0, H+1.8))
    cyl("iron_dark", 1.2, 2.2, (0,0,H+0.4), n=10, r2=0.9)
    cyl("white", 0.35, 3.4, (0,0,H+2.5), n=6)
    lathe("red", [(0.9,H+5.7), (0.6,H+6.3), (0,H+6.9)], 8)
    # spinning flywheel
    ring("yellow", 2.2, 0.28, (0,0,H+3.6), anim="spin", n=16, m=5, smooth=False)
    cyl("yellow", 0.65, 0.7, (0,0,H+3.25), n=8, anim="spin")
    for k in range(3):
        box("yellow", (4.3, 0.35, 0.3), (0,0,H+3.6), (0,0,k*60), anim="spin")
    cyl("steel", 0.7, 9.0, (0,0,3.3), n=8, anim="bob")
    for z in (5.0, 8.0, 11.0):
        cyl("steel", 0.95, 0.45, (0,0,z), n=8, anim="bob")
    lathe("steel", [(0,1.0), (1.3,2.9), (0.8,3.5)], 8, anim="bob", twist=0.3)
    cyl("iron_dark", 1.7, 0.7, (0,0,0), n=10)

def b12():  # decorative suspension bridge over a little stream
    model("b12")
    box("water", (4.2, 9.6, 0.35), (0,0,0.18), bevel=0.12)
    for s in (-1, 1):
        for k in range(5):
            y = -4.4 + k*2.2
            blob("stone", (1.5, 2.0, 1.2), (s*2.4, y, 0.35), sub=1, jit=0.2, flat_bottom=0)
    deck = lambda x: 2.7 - 0.95*(1 - (x/4.0)**2)
    for i in range(11):
        x = -3.75 + i*0.75
        ang = -math.degrees(math.atan(2*0.95*x/16))
        box("plank", (0.68, 3.8, 0.34), (x, 0, deck(x)), (0, ang, 0), jit=0.03, bevel=0.09)
    for s in (-1, 1):
        for t in (-1, 1):
            box("stone", (1.7, 1.5, 2.6), (s*4.75, t*2.4, 0), base=True, taper=(0.82,0.82), bevel=0.3)
            box("wood_dark", (0.95, 0.95, 6.3), (s*4.75, t*2.4, 2.3), base=True, taper=(0.8,0.8))
            lathe("glow", [(0.65,0), (0.65,0.25), (0,1.0)], 4, (s*4.75, t*2.4, 8.55))
        box("wood_dark", (0.6, 5.6, 0.55), (s*4.75, 0, 7.7))
        box("plank", (1.6, 3.8, 0.45), (s*4.75, 0, 2.5), bevel=0.12)
        box("plank", (1.1, 3.4, 0.45), (s*5.4, 0, 1.55), bevel=0.12)
        lantern(s*4.75, 0, 6.2, 0.65, frame="wood_dark")
    for t in (-1, 1):
        cable = lambda x: 4.1 + 4.3*(x/4.75)**2
        tube("rope", [(-4.75+i*9.5/12, t*2.25, cable(-4.75+i*9.5/12)) for i in range(13)], 0.18, n=5)
        tube("rope", [(-4.3+i*8.6/10, t*2.05, deck(-4.3+i*8.6/10)+1.0) for i in range(11)], 0.11, n=4)
        for i in range(1, 9):
            x = -4.0 + i*0.89
            tube("rope", [(x, t*2.25, cable(x)), (x, t*1.95, deck(x))], 0.08, n=4)

def b13():  # crystal factory
    model("b13")
    box("iron_dark", (11.6, 11.0, 0.8), (0,0,0.4), bevel=0.25)
    box("purple", (5.4, 6.4, 5.0), (-2.7,1.0,0.7), base=True, taper=(0.94,0.94), bevel=0.35)
    for k in range(3):   # sawtooth roof
        prism("purple_dark", [(-0.95,0), (0.95,0), (0.95,1.7)], 6.4, (-4.5+k*1.8, 1.0, 5.6))
        box("glow", (0.18, 5.2, 0.85), (-3.52+k*1.8, 1.0, 6.55), bevel=0.04)
    box("purple_dark", (5.0, 6.0, 7.4), (2.8,1.6,0.7), base=True, taper=(0.9,0.9), bevel=0.4)
    box("steel", (5.0, 6.0, 0.55), (2.8,1.6,8.25), bevel=0.18)
    box("purple", (7.6, 3.0, 2.8), (-0.3,-3.3,0.7), base=True, taper=(0.95,0.85), shift=(0,0.15), bevel=0.3)
    box("steel", (7.9, 3.2, 0.45), (-0.3,-3.1,3.6), bevel=0.15)
    for x in (-3.0, -0.3, 2.4):
        box("iron_dark", (1.7, 0.35, 1.7), (x,-4.75,2.05), (-4,0,0), bevel=0.14)
        box("glow", (1.2, 0.2, 1.2), (x,-4.93,2.05), (-4,0,0), bevel=0.06)
    for x, z in ((1.7,4.8), (3.9,4.8), (1.7,6.8), (3.9,6.8)):
        box("glow", (0.9, 0.4, 1.1), (x, -1.2 + (z-4.8)*0.05, z), bevel=0.1)
    lathe("steel", [(1.25,8.3), (0.95,11.6), (1.2,12.2), (1.25,12.8), (0.85,12.8), (0.75,12.2)], 10, (4.15,3.4,0))
    for z, r in ((9.5,1.2), (10.9,1.1)):
        ring("purple", r, 0.2, (4.15,3.4,z), n=10, m=5)
    tube("steel", [(-0.4,-2.6,3.6), (-0.4,-2.6,5.2), (0.3,-1.0,6.0), (0.8,-0.2,6.0)], 0.45, n=8)
    tube("iron_dark", [(-5.2,-3.3,2.6), (-5.6,-2.6,2.6), (-5.6,-1.0,2.6), (-5.0,0.0,2.6)], 0.4, n=8)
    cyl("iron_dark", 1.4, 0.7, (1.3,0.2,8.5), n=8)
    for a in range(4):
        c, s = math.cos(math.radians(a*90+45)), math.sin(math.radians(a*90+45))
        tube("iron_dark", [(1.3+1.1*c, 0.2+1.1*s, 9.0), (1.3+1.7*c, 0.2+1.7*s, 9.9), (1.3+1.45*c, 0.2+1.45*s, 10.7)], 0.2, n=5, taper=0.4)
    lathe("neon_cyan", [(0,9.3), (1.35,11.0), (0.95,12.2), (0,13.5)], 6, (1.3,0.2,0), anim="spin")
    for x, y, h in ((4.8,-3.6,2.6), (4.2,-4.5,1.6), (5.2,-4.6,1.3)):
        gem("neon_cyan", 0.55, h, (x,y,0.7), (rng.uniform(-18,18), rng.uniform(-18,18), 0))

def b14():  # lighthouse
    model("b14")
    for k in range(8):
        a = math.radians(k*45)
        blob("rock", (3.6, 3.2, 2.4), (3.8*math.cos(a), 3.8*math.sin(a), 0.7), sub=1, jit=0.18, rot=(0,0,k*45), flat_bottom=0)
    cyl("rock", 4.2, 1.9, n=10)
    R = lambda z: 3.25 - (z-1.8)*0.085
    zs = [1.8, 4.9, 7.8, 10.6, 13.3, 15.8]
    for i, (a, b) in enumerate(zip(zs, zs[1:])):
        lathe("white" if i % 2 == 0 else "red", [(R(a)-0.08, a), (R(a)+0.05, a+0.3), (R(b)+0.05, b-0.1), (R(b)-0.08, b+0.05)], 12)
    door = [(-0.95,0), (0.95,0), (0.95,2.1), (0.6,2.7), (0,2.95), (-0.6,2.7), (-0.95,2.1)]
    prism("iron_dark", [(x*1.25, z*1.12) for x, z in door], 0.9, (0,-2.95,1.8))
    prism("wood", door, 0.9, (0,-3.12,1.85))
    for z in (6.2, 11.8):
        ring("iron_dark", 0.62, 0.2, (0, -R(z)+0.06, z), (90,0,0), n=10, m=5)
        cyl("glow", 0.55, 0.3, (0, -R(z)+0.2, z), (90,0,0), n=10)
    lathe("iron_dark", [(2.1,15.6), (3.6,16.2), (3.65,16.7), (2.2,16.7)], 12)
    for k in range(12):
        a = math.radians(k*30)
        box("iron_dark", (0.2, 0.2, 1.2), (3.35*math.cos(a), 3.35*math.sin(a), 16.6), (0,0,k*30), base=True, bevel=0.04)
    ring("iron_dark", 3.35, 0.16, (0,0,17.85), n=24, m=4)
    for k in range(6):
        a = math.radians(k*60+30)
        tube("iron_dark", [(2.0*math.cos(a), 2.0*math.sin(a), 16.7), (2.0*math.cos(a), 2.0*math.sin(a), 19.8)], 0.17, n=4, smooth=False)
    cyl("glow", 0.9, 2.6, (0,0,16.9), n=8)
    for s in (-1, 1):    # rotating beam: two tapered neon blades, symmetric around the axis
        lathe("glow", [(0.16,0.85), (0.46,3.7), (0.3,4.0), (0,4.1)], 6, (0,0,18.3), (0, s*90, 0), anim="spin")
    cyl("iron_dark", 2.6, 0.4, (0,0,19.7), n=12)
    lathe("red", [(3.05,20.0), (2.7,20.6), (1.7,22.0), (0.45,23.0), (0.3,23.3)], 12)
    cyl("iron_dark", 0.18, 1.1, (0,0,23.2), n=6)
    blob("glow", (0.8,)*3, (0,0,24.6), sub=1, jit=0)

# ================================================================ CRYSTALS
def crystal_base(w=4.4):
    blob("rock_dark", (w*0.98, w*0.92, 1.3), (0,0,0.3), sub=2, jit=0.13, flat_bottom=0)
    for k in range(4):
        a = math.radians(k*90 + rng.uniform(-15,15))
        rocks([(w*0.36*math.cos(a), w*0.36*math.sin(a), rng.uniform(0.7,1.0))], "rock")

def crystal_quartz():   # tight upright hexagonal prisms
    model("crystal_quartz"); crystal_base()
    def prismg(m, r, h, x, y, rx, ry):
        lathe(m, [(r*0.9,0), (r,h*0.72), (r*0.95,h*0.76), (0,h)], 6, (x,y,0.5), (rx,ry,0))
    prismg("quartz", 0.78, 5.3, 0, 0.1, 0, 0)
    prismg("quartz", 0.6, 4.1, 0.95, 0.35, -5, 11)
    prismg("quartz", 0.55, 3.4, -1.0, 0.3, -4, -14)
    prismg("quartz_hi", 0.45, 2.6, -0.35, -0.95, 17, -6)
    prismg("quartz_hi", 0.34, 1.9, 0.9, -0.85, 20, 18)

def crystal_amethyste():   # radiating burst of short fat points
    model("crystal_amethyste"); crystal_base()
    gem("amethyste", 0.95, 3.9, (0,0,0.4), tip=0.45)
    for k in range(6):
        a = k*60 + 15
        t = rng.uniform(34, 48)
        c, s = math.cos(math.radians(a)), math.sin(math.radians(a))
        gem("amethyste" if k % 2 else "amethyste_hi", 0.62, rng.uniform(2.3,2.9), (0.55*c, 0.55*s, 0.55), (0, t, a), n=5, tip=0.45)
    for k in range(4):
        a = k*90 + 40
        c, s = math.cos(math.radians(a)), math.sin(math.radians(a))
        gem("amethyste_hi", 0.34, 1.3, (1.35*c, 1.35*s, 0.6), (0, 28, a), n=5, tip=0.5)

def crystal_saphir():   # tall flat blades
    model("crystal_saphir"); crystal_base()
    def blade(m, w, h, x, y, ry, rz):
        lathe(m, [(w*0.45,0), (w,h*0.55), (w*0.72,h*0.78), (0,h)], 4, (x,y,0.45), (0,ry,rz), sy=0.48)
    blade("saphir", 1.25, 5.5, 0, 0, 3, 6)
    blade("saphir_hi", 0.8, 3.9, -0.7, -0.35, -24, -14)
    blade("saphir", 0.85, 3.5, 0.85, 0.2, 29, 20)
    blade("saphir_hi", 0.5, 2.2, 0.5, -0.95, 24, -35)
    blade("saphir", 0.55, 2.4, -0.3, 1.0, -16, 60)

def crystal_emeraude():   # chunky stepped columns
    model("crystal_emeraude"); crystal_base()
    def col(m, r, h, x, y, rx, ry, rz, n=6):
        lathe(m, [(r*0.85,0), (r,0.3), (r,h-r*0.75), (r*0.72,h-r*0.4), (r*0.72,h-r*0.3), (0,h)], n, (x,y,0.4), (rx,ry,rz), sy=0.82)
    col("emeraude", 1.05, 4.6, -0.35, 0.25, 0, -6, 10, 8)
    col("emeraude", 0.82, 3.4, 0.9, -0.1, 0, 17, -15)
    col("emeraude_hi", 0.7, 2.5, -0.2, -0.95, 20, -4, 0)
    col("emeraude_hi", 0.52, 2.1, -1.35, -0.4, 8, -28, 25)
    col("emeraude", 0.5, 1.6, 1.15, -1.0, 22, 20, 0)

def crystal_stellaire():   # floating eight-point star over a golden crown
    model("crystal_stellaire"); crystal_base()
    for k in range(5):
        a = k*72
        gem("stellaire", 0.42, 1.9 + (k % 2)*0.35, (1.15*math.cos(math.radians(a)), 1.15*math.sin(math.radians(a)), 0.55), (0, 24, a), n=5)
    gem("stellaire", 0.6, 1.7, (0,0,0.5), tip=0.55)
    # the star: elongated pyramidal rays around a core
    Z = 3.9
    def ray(dx, dz, L, r):
        ang = math.degrees(math.atan2(dx, dz))
        lathe("stellaire_hi", [(r,0.07), (r*0.75, L*0.25), (0,L)], 4, (0,0,Z), (0,ang,0), anim="bob", sy=0.75)
    for k in range(4):
        a = math.radians(k*90)
        ray(math.sin(a), math.cos(a), 2.05, 0.7)
    for k in range(4):
        a = math.radians(k*90+45)
        ray(math.sin(a), math.cos(a), 1.3, 0.48)
    lathe("stellaire", [(0,-0.95), (0.62,0), (0,0.95)], 8, (0,0,Z), (90,0,0), anim="bob")
    for x, z, s in ((-1.7,5.1,0.3), (1.8,2.9,0.22)):
        lathe("stellaire_hi", [(0,-s*1.6), (s,0), (0,s*1.6)], 4, (x,0,z), anim="bob")

# ================================================================ PICKAXE
def pickaxe():
    model("pickaxe")
    tube("wood", [(0,-0.45,0), (0,0.1,0), (0,0.8,0.02), (0,1.6,0), (0,2.45,0)], 0.135, n=8)
    lathe("brass", [(0.1,-0.18), (0.21,-0.08), (0.2,0.08), (0.14,0.14)], 8, (0,-0.45,0), (-90,0,0))
    for k in range(4):
        ring("leather", 0.15, 0.058, (0,-0.2+k*0.13,0), (90,0,0), n=6, m=3, smooth=False)
    # crescent head in the YZ plane, tips sweep back towards the grip
    tip = [(2.74,0.05), (2.66,0.55), (2.4,1.0), (1.84,1.42), (2.12,0.86), (2.22,0.42), (2.24,0.05)]
    prism("iron", tip, 0.24, rot=(0,0,90), bevel=0.07)
    prism("iron", [(y, -z) for y, z in reversed(tip)], 0.24, rot=(0,0,90), bevel=0.07)
    box("iron_dark", (0.42, 0.62, 0.5), (0,2.47,0), bevel=0.1)
    lathe("brass", [(0.2,0), (0.14,0.18), (0,0.34)], 6, (0,2.74,0), (-90,0,0))
    for s in (-1, 1):
        gem("neon_cyan", 0.14, 0.16, (s*0.2, 2.47, 0), (0, s*90, 0), n=6, tip=0.6, jit=0)
    for a in (-1, 1):
        ring("leather", 0.155, 0.055, (0, 2.15 + a*0.07, 0), (90,0,0), n=6, m=3, smooth=False)

# ================================================================ ISLANDS / BRIDGE
def outline_rect(w, d, rad, per_corner=5, step=7.0):
    """CCW rounded rectangle as (point, outward normal) pairs."""
    out = []
    hx, hy = w/2 - rad, d/2 - rad
    corners = [(hx,hy,0), (-hx,hy,90), (-hx,-hy,180), (hx,-hy,270)]
    for i, (cx, cy, a0) in enumerate(corners):
        for k in range(per_corner+1):
            a = math.radians(a0 + 90*k/per_corner)
            n = Vector((math.cos(a), math.sin(a), 0))
            out.append((Vector((cx,cy,0)) + n*rad, n))
        a = math.radians(a0+90); n = Vector((math.cos(a), math.sin(a), 0))
        p0 = out[-1][0]
        nx, ny, na = corners[(i+1) % 4]
        p1 = Vector((nx,ny,0)) + n*rad
        cnt = max(int((p1-p0).length/step), 1)
        for k in range(1, cnt):
            out.append((p0.lerp(p1, k/cnt), n))
    return out

def loft(mat, rings, smooth=False):
    """Closed solid from stacked rings of equal length (first and last capped by a fan)."""
    bm = bmesh.new()
    V = [[bm.verts.new(p) for p in r] for r in rings]
    n = len(rings[0])
    for a, b in zip(V, V[1:]):
        for k in range(n):
            bm.faces.new((a[k], a[(k+1)%n], b[(k+1)%n], b[k]))
    for r, rev in ((V[0], False), (V[-1], True)):
        c = bm.verts.new(sum((v.co for v in r), Vector())/n)
        for k in range(n):
            tri = (r[k], r[(k+1)%n], c)
            bm.faces.new(tri if rev else tri[::-1])
    emit(bm, mat, None, None, smooth)

def island_body(out, top_mat, lip_mat, hw, hd, depth):
    """out: outline with normals at the walkable edge; hw/hd used to shrink the rock."""
    n = len(out)
    def off(d, z, jz=0.0, jd=0.0):
        return [p + nr*(d + rng.uniform(-jd,jd)) + Vector((0,0,z + rng.uniform(-jz,jz))) for p, nr in out]
    top = [p.copy() for p, _ in out]
    loft(top_mat, [off(-0.4, -1.4), top])                      # perfectly flat walkable slab
    # rolled lip with drips
    drip = [(-2.1 - (1.9 if k % 3 == 0 else 0.3 if k % 3 == 1 else 0.9) - rng.uniform(0,0.7)) for k in range(n)]
    lip0 = [p + Vector((0,0,-0.02)) for p, _ in out]
    lip1 = off(1.25, -0.55)
    lip2 = off(1.55, -1.9, 0.15, 0.2)
    lip3 = [p + nr*(1.0) + Vector((0,0,drip[k])) for k, (p, nr) in enumerate(out)]
    lip4 = [p + nr*(-0.3) + Vector((0,0,drip[k]+0.45)) for k, (p, nr) in enumerate(out)]
    lip5 = off(-1.2, -1.45)
    bm = bmesh.new()
    V = [[bm.verts.new(p) for p in r] for r in (lip0, lip1, lip2, lip3, lip4, lip5)]
    for i in range(6):
        a, b = V[i], V[(i+1) % 6]
        for k in range(n):
            bm.faces.new((a[k], a[(k+1)%n], b[(k+1)%n], b[k]))
    emit(bm, lip_mat)
    loft("dirt", [off(-1.2, -8.2, 1.0, 0.6), off(0.45, -5.6, 0.6, 0.45), off(-0.5, -1.2)])
    def shrink(s, z, jz, jd):
        return [Vector((p.x*s + rng.uniform(-jd,jd), p.y*s + rng.uniform(-jd,jd), z + rng.uniform(-jz,jz))) for p, _ in out]
    loft("rock", [shrink(0.5, -depth*0.55, 1.4, 1.8), shrink(0.76, -depth*0.42, 1.2, 1.8), shrink(0.95, -6.6, 0.6, 0.8)])
    loft("rock_dark", [shrink(0.14, -depth*0.83, 1.0, 1.0), shrink(0.36, -depth*0.67, 1.4, 1.6), shrink(0.58, -depth*0.5, 1.0, 1.4)])
    # hanging rock spikes (x, y as fractions of the half size, radius, top z, tip z)
    for x, y, r, top, tip in ((0,0,11,-0.72,-1.0), (-0.42,0.3,9,-0.42,-0.9), (0.45,-0.28,10,-0.42,-0.87),
                              (0.4,0.45,7,-0.34,-0.7), (-0.5,-0.42,8,-0.34,-0.74), (0.05,-0.55,6,-0.36,-0.68), (-0.65,0.05,6,-0.3,-0.63),
                              (0.68,0.1,5,-0.3,-0.6)):
        L = (top - tip)*depth
        lathe("rock_dark" if r > 6 else "rock", [(0, -L), (r*0.4, -L*0.62), (r*0.72, -L*0.25), (r, 0)], 7, (x*hw, y*hd, top*depth), jit=0.18)
    for k in range(14):   # boulders breaking up the sides
        p, nr = out[(k*n)//14]
        s = rng.uniform(5, 9)
        q = p*0.84 - Vector((0,0,rng.uniform(7.5,10.5)))
        blob("rock" if k % 2 else "dirt", (s, s, s*0.8), q, sub=1, jit=0.22)

def island():
    model("island")
    out = outline_rect(92, 84, 7, per_corner=6, step=5.0)
    island_body(out, "grass", "grass_dark", 46, 42, 26)

def mine_island():
    model("mine_island")
    out = []
    for k in range(72):
        a = 2*math.pi*k/72
        n = Vector((math.cos(a), math.sin(a), 0))
        out.append((n*64, n))
    island_body(out, "mine_top", "stone", 58, 58, 38)
    for k in range(16):
        a = k*22.5 + rng.uniform(-8,8)
        c, s = math.cos(math.radians(a)), math.sin(math.radians(a))
        R = rng.uniform(55, 60); z = rng.uniform(-10.5, -7.5)
        m = "neon_purple" if k % 2 else "neon_cyan"
        for j in range(3):
            gem(m, 1.7 - j*0.35, 9 - j*2.2, (R*c + (j-1)*1.8*-s, R*s + (j-1)*1.8*c, z - j), (0, 110 + j*14 - 10, a + (j-1)*14), n=5)

def bridge():
    model("bridge")
    L = 28.0
    N = 13
    w = L/N
    for i in range(N):
        y = -L/2 + w*(i+0.5)
        box("plank" if i % 3 else "wood", (9.3 + rng.uniform(-0.2,0.2), w-0.14, 0.55), (0, y, -0.275),
            (0, 0, rng.uniform(-1.2,1.2)), bevel=0.11)
    for s in (-1, 1):
        box("wood_dark", (0.7, L, 0.7), (s*3.4, 0, -0.85), bevel=0)
        ys = [-L/2+0.6 + i*(L-1.2)/3 for i in range(4)]
        for y in ys:
            box("wood_dark", (0.7, 0.7, 4.8), (s*4.65, y, -1.3), base=True, taper=(0.86,0.86))
            box("wood", (0.9, 0.9, 0.35), (s*4.65, y, 3.65), bevel=0)
        for z, sag, rr in ((3.3, 0.5, 0.19), (1.7, 0.3, 0.13)):   # one continuous rope
            pts = [(s*4.65, ys[0], z)]
            for a, b in zip(ys, ys[1:]):
                pts += [(s*4.65, a + (b-a)*t/3, z - sag*math.sin(math.pi*t/3)) for t in (1, 2, 3)]
            tube("rope", pts, rr, n=4)
    for y in (-10, 0, 10):
        box("wood_dark", (8.6, 0.8, 0.7), (0, y, -1.45), bevel=0)

# ================================================================ DECORATION
def tree_round():
    model("tree_round")
    tube("wood", [(0,0,0), (0.15,0,1.8), (-0.15,0.1,3.6), (0.1,0,5.2)], 0.9, n=7, smooth=False, taper=0.55)
    for k in range(5):
        a = math.radians(k*72)
        tube("wood", [(1.5*math.cos(a), 1.5*math.sin(a), 0.1), (0.4*math.cos(a), 0.4*math.sin(a), 0.9)], 0.3, n=4, smooth=False, taper=1.4)
    for x, y, z, s, m in ((0,0,7.4,6.0,"leaf"), (-2.3,0.5,6.0,3.6,"leaf"), (2.3,-0.4,6.3,3.8,"leaf_light"),
                          (0.4,-1.0,9.4,3.9,"leaf_light"), (0.2,1.8,6.2,3.0,"leaf")):
        blob(m, (s, s, s*0.82), (x,y,z), sub=2, jit=0.09)

def tree_pine():
    model("tree_pine")
    cyl("wood_dark", 0.8, 2.4, n=7, r2=0.6)
    for k, (r, z, h) in enumerate(((3.9,1.8,3.8), (3.2,3.7,3.5), (2.5,5.6,3.2), (1.7,7.5,3.1))):
        lathe("pine" if k % 2 == 0 else "leaf", [(r*0.55, z+0.35), (r, z), (r*0.55, z+h*0.42), (0, z+h)], 12, wave=0.13, twist=0.1)

def rock_a():
    model("rock_a")
    blob("rock", (4.6,4.0,3.8), (0,0,1.2), jit=0.2, sub=2, flat_bottom=0)
    blob("stone", (2.8,2.6,2.2), (2.2,-0.8,0.6), jit=0.2, sub=1, flat_bottom=0)
    blob("rock_dark", (2.0,2.2,1.6), (-2.1,-1.0,0.45), jit=0.2, sub=1, flat_bottom=0)
    blob("grass", (3.0,2.7,0.8), (-0.2,0.1,3.0), jit=0.12, sub=2)
    for x, y in ((-1.2,-2.4), (1.0,-2.2), (2.7,0.9)):
        tuft(x, y, 1.1)

def rock_b():
    model("rock_b")
    for x, y, z, sx, sz, m, rz in ((0,0,0.95,5.0,1.5,"stone",10), (0.3,0.1,2.0,3.7,1.3,"rock",35), (0.1,-0.1,2.95,2.3,1.1,"stone",60)):
        cyl(m, sx/2, sz, (x,y,z-sz/2), (rng.uniform(-6,6), rng.uniform(-6,6), rz), n=7, r2=sx/2*0.82, bevel=0.3, jit=0.1)
    gem("neon_purple", 0.45, 1.8, (2.3,-0.7,0.2), (15,25,0))
    gem("neon_purple", 0.3, 1.1, (2.1,-1.4,0.1), (30,10,0))
    for x, y in ((-2.4,-1.2), (-2.2,1.5)):
        tuft(x, y, 1.1)

def bush():
    model("bush")
    for x, y, z, s, m in ((0,0,1.2,3.2,"leaf"), (-1.5,0.2,0.8,2.2,"grass_dark"), (1.5,-0.1,0.85,2.3,"grass_dark"), (0.3,-0.9,0.7,1.9,"leaf")):
        blob(m, (s, s*0.92, s*0.85), (x,y,z), sub=2, jit=0.11, flat_bottom=0)
    for x, y, z in ((-0.5,-1.45,1.75), (0.9,-1.15,2.0), (-1.9,-0.75,1.25), (2.1,-0.9,1.0), (0.2,-0.4,2.65), (0.5,-1.8,0.9)):
        blob("red", (0.42,)*3, (x,y,z), sub=1, jit=0)

def flower_patch():
    model("flower_patch")
    spots = [(-1.6,-0.6,1.1,"pink"), (0.1,0.9,1.5,"white"), (1.5,-0.2,1.2,"red"), (-0.9,1.2,0.8,"red")]
    for x, y, h, m in spots:
        flower(x, y, h, m)
    for x, y in ((-2.1,0.5), (2.2,0.7), (0.9,-1.6), (-0.7,-0.9), (0.8,0.4)):
        tuft(x, y, 0.9)

def lantern_arch():
    model("lantern_arch")
    for s in (-1, 1):
        x = s*8.3
        box("stone", (2.7, 2.7, 1.3), (x,0,0), base=True, taper=(0.86,0.86), bevel=0.3)
        for k in range(3):
            box("stone", (2.2-0.12*k, 2.2-0.12*k, 1.15), (x,0,1.25+1.13*k), base=True, jit=0.08, bevel=0.25)
        box("wood", (1.9, 1.9, 8.4), (x,0,4.6), base=True, taper=(0.82,0.82), bevel=0.3)
        for z in (5.2, 12.0):
            box("iron_dark", (2.05, 2.05, 0.45), (x,0,z), bevel=0.1)
        tube("wood_dark", [(s*7.7,0,10.2), (s*6.7,0,11.6), (s*5.3,0,12.75)], 0.34, n=5, smooth=False)
        tube("iron_dark", [(s*9.0,0,11.0), (s*10.0,0,11.2), (s*10.4,0,10.6)], 0.14, n=5)
        lantern(s*10.4, 0, 8.95, 0.95)
        lathe("glow", [(0.8,0), (0.8,0.3), (0.4,0.6), (0.62,1.0), (0,1.55)], 6, (x,0,14.2))
    # curved beam: clear height >= 12.4 over the 14 wide opening
    pts_lo = [(x, 12.5 + 1.0*(1-(x/8.0)**2)) for x in (-9.8,-7,-3.5,0,3.5,7,9.8)]
    prism("wood", pts_lo + [(x, z+1.35) for x, z in reversed(pts_lo)], 1.5, (0,0,0), bevel=0.25)
    prism("wood_dark", [(x, z+1.3) for x, z in pts_lo] + [(x, z+1.85) for x, z in reversed(pts_lo)], 2.0, bevel=0.15)
    prism("wood_dark", [(-3.4,13.55), (3.4,13.55), (3.0,14.7), (-3.0,14.7)], 2.1, bevel=0.18)
    for s in (-1, 1):
        lathe("neon_cyan", [(0,-0.6), (0.42,0), (0,0.75)], 6, (s*1.5,-1.12,14.1), sy=0.6)
    lathe("neon_cyan", [(0,-0.85), (0.65,0.1), (0,1.15)], 6, (0,-1.12,14.2), sy=0.6)

ALL = [b01,b02,b03,b04,b05,b06,b07,b08,b09,b10,b11,b12,b13,b14,
       crystal_quartz,crystal_amethyste,crystal_saphir,crystal_emeraude,crystal_stellaire,pickaxe,
       island,mine_island,bridge,tree_round,tree_pine,rock_a,rock_b,bush,flower_patch,lantern_arch]

# ================================================================ assembly, export, manifest
def lin(c):
    return tuple((v/255/12.92 if v/255 <= 0.04045 else ((v/255+0.055)/1.055)**2.4) for v in c)

def material(key):
    mat = bpy.data.materials.get(key)
    if mat: return mat
    (rgb, rbx) = M[key]
    mat = bpy.data.materials.new(key); mat.use_nodes = True
    b = mat.node_tree.nodes["Principled BSDF"]
    col = (*lin(rgb), 1)
    mat.diffuse_color = col
    b.inputs["Base Color"].default_value = col
    b.inputs["Roughness"].default_value = {"Metal":0.34, "Glass":0.12, "Neon":0.5, "Marble":0.35, "SmoothPlastic":0.45}.get(rbx, 0.8)
    b.inputs["Metallic"].default_value = 0.45 if rbx == "Metal" else 0.0
    if rbx in ("Neon", "Glass"):
        b.inputs["Emission Color"].default_value = col
        b.inputs["Emission Strength"].default_value = 0.55 if rbx == "Neon" else 0.1
    return mat

def build():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    for fn in ALL:
        fn()
    info = {}
    for name in ORDER:
        coll = bpy.data.collections.new(name)
        bpy.context.scene.collection.children.link(coll)
        info[name] = []
        items = sorted(MODELS[name].items(), key=lambda kv: (kv[0][1] or "", list(M).index(kv[0][0])))
        for i, ((key, anim), bm) in enumerate(items, 1):
            oname = f"{name}__{i:02d}_{key}" + (f"__{anim}" if anim else "")
            bmesh.ops.triangulate(bm, faces=[f for f in bm.faces if len(f.verts) > 4])
            if name not in ("island", "mine_island", "bridge", "pickaxe"):   # nothing below the base
                for v in bm.verts:
                    v.co.z = max(v.co.z, 0.0)
            me = bpy.data.meshes.new(oname); bm.to_mesh(me); bm.free()
            me.materials.append(material(key))
            ob = bpy.data.objects.new(oname, me); coll.objects.link(ob)
            cos = [v.co for v in me.vertices]
            lo = Vector([min(c[a] for c in cos) for a in range(3)])
            hi = Vector([max(c[a] for c in cos) for a in range(3)])
            me.calc_loop_triangles()
            info[name].append(dict(name=oname, key=key, anim=anim, lo=lo, hi=hi, tris=len(me.loop_triangles), ob=ob))
    return info

def manifest(info):
    f = lambda v: f"{round(v, 3) + 0:g}"
    L = ["--!strict",
         "-- GÉNÉRÉ par outils/blender/build.py : ne pas modifier à la main.",
         "-- Axes Roblox (Y en haut), conversion Blender (x, y, z) -> (x, z, -y). offset = centre de la",
         "-- boîte englobante par rapport à l'origine du modèle (centre de la base). La façade des modèles",
         "-- regarde +Z : les tourner de 180° pour une origine dont la façade est -Z (bâtiments actuels).",
         "",
         "export type Part = {", "\tname: string,", "\tsize: Vector3,", "\toffset: Vector3,", "\tcolor: Color3,",
         "\tmaterial: Enum.Material,", '\tanim: ("Spin" | "Bob")?,', "}", "",
         "local Models: { [string]: { Part } } = {}", ""]
    for name in ORDER:
        L.append(f"Models.{name} = {{")
        for p in info[name]:
            s = p["hi"] - p["lo"]; c = (p["hi"] + p["lo"])/2
            rgb, rbx = M[p["key"]]
            anim = f', anim = "{p["anim"].capitalize()}"' if p["anim"] else ""
            L.append(f'\t{{ name = "{p["name"]}", size = Vector3.new({f(s.x)}, {f(s.z)}, {f(s.y)}), '
                     f'offset = Vector3.new({f(c.x)}, {f(c.z)}, {f(-c.y)}), color = Color3.fromRGB({rgb[0]}, {rgb[1]}, {rgb[2]}), '
                     f'material = Enum.Material.{rbx}{anim} }},')
        L += ["}", ""]
    L.append("return Models")
    open(LUAU, "w").write("\n".join(L) + "\n")

def export(info):
    os.makedirs(PROJ + "/assets/apercus", exist_ok=True)
    bpy.ops.export_scene.fbx(filepath=FBX, use_selection=False, object_types={'MESH'}, axis_forward='-Z', axis_up='Y',
        apply_unit_scale=True, apply_scale_options='FBX_SCALE_ALL', bake_space_transform=True, add_leaf_bones=False,
        bake_anim=False, mesh_smooth_type='FACE', use_mesh_modifiers=False)
    # tidy grid for the editable source
    rows = [ORDER[0:7], ORDER[7:14], ORDER[14:20], ORDER[23:30], ["island", "mine_island", "bridge"]]
    y = 0
    for i, row in enumerate(rows):
        step = 150 if i == 4 else 30
        for k, name in enumerate(row):
            for p in info[name]:
                p["ob"].location = (k*step, -y, 0)
        y += 30 if i < 3 else 110
    bpy.ops.wm.save_as_mainfile(filepath=BLEND, compress=True)

if __name__ == "__main__":
    info = build()
    manifest(info)
    export(info)
    for name in ORDER:
        ps = info[name]
        lo = [min(p["lo"][a] for p in ps) for a in range(3)]; hi = [max(p["hi"][a] for p in ps) for a in range(3)]
        print(f"{name:18s} tris={sum(p['tris'] for p in ps):5d} objs={len(ps)} x[{lo[0]:.2f},{hi[0]:.2f}] y[{lo[1]:.2f},{hi[1]:.2f}] z[{lo[2]:.2f},{hi[2]:.2f}]")
