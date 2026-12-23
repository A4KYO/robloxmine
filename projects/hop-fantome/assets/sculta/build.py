"""Construit les modèles de Hop Fantôme avec Sculta (https://github.com/wrong-nebula/sculta).

    python3 build.py renard mouton     # vérifie ces modèles, aperçus dans apercus/
    python3 build.py --tout            # tous + ../hop-fantome-modeles.glb + Config/Models.luau

Un fichier par modèle : animaux/<modele>.sculta (dessiné à hauteur 1, remis à l'échelle ici) et
decor/<modele>.sculta (1 unité = 1 stud). commun.sculta est ajouté devant.
Lignes lues ici :  #os <nom> x y z   (pivot, repère Sculta : Z en haut, façade -Y, côté L = +X)
Pièces : <modele>__<os>__<matiere> ; couleur et matière viennent de matieres.json. Aides : _nom.
Binaire : variable SCULTA, sinon « sculta » du PATH."""
import array, json, os, re, struct, subprocess, sys
from concurrent.futures import ThreadPoolExecutor

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(HERE + "/../..")
SCULTA = os.environ.get("SCULTA", "sculta")
MATS = json.load(open(HERE + "/matieres.json", encoding="utf-8"))
HEIGHTS = {m[1]: float(m[2]) for m in re.finditer(r'id = "(\w+)".*?height = ([\d.]+)', open(
    ROOT + "/src/ReplicatedStorage/Config/Animals.luau", encoding="utf-8").read())}
HEIGHTS["fantome"] = 2.0
OS = "body head tail wingL wingR armL armR earL earR trunk legFL legFR legBL legBR".split()


def parent(bone):
    if bone == "body" or bone.startswith("leg"):
        return None
    return "head" if bone.startswith("ear") or bone == "trunk" else "body"


def matvec(m, v, w):
    return [m[0][i] * v[0] + m[1][i] * v[1] + m[2][i] * v[2] + m[3][i] * w for i in range(3)]


def node_matrix(n):
    if "matrix" in n:
        m = n["matrix"]
        return [m[i:i + 4] for i in range(0, 16, 4)]
    x, y, z, w = n.get("rotation", (0, 0, 0, 1))
    s, t = n.get("scale", (1, 1, 1)), n.get("translation", (0, 0, 0))
    r = [[1 - 2 * (y * y + z * z), 2 * (x * y + z * w), 2 * (x * z - y * w)],
         [2 * (x * y - z * w), 1 - 2 * (x * x + z * z), 2 * (y * z + x * w)],
         [2 * (x * z + y * w), 2 * (y * z - x * w), 1 - 2 * (x * x + y * y)]]
    return [[c * s[i] for c in r[i]] + [0] for i in range(3)] + [[*t, 1]]


def read_glb(path):
    """{nom: (positions, normales, indices)} en repère glTF (x, z, -y)."""
    data = open(path, "rb").read()
    n = struct.unpack("<I", data[12:16])[0]
    doc, blob = json.loads(data[20:20 + n]), data[28 + n:]

    def acc(i):
        a = doc["accessors"][i]
        v = doc["bufferViews"][a["bufferView"]]
        code = {5126: "f", 5125: "I", 5123: "H", 5121: "B"}[a["componentType"]]
        width = {"SCALAR": 1, "VEC3": 3}[a["type"]]
        size = struct.calcsize(code)
        assert v.get("byteStride", size * width) == size * width, "glTF entrelacé"
        start = v.get("byteOffset", 0) + a.get("byteOffset", 0)
        out = array.array(code, blob[start:start + size * width * a["count"]])
        return list(out) if width == 1 else [out[k:k + 3] for k in range(0, len(out), 3)]

    out = {}
    for node in doc["nodes"]:
        assert "children" not in node, "groupe inattendu"
        if "mesh" not in node:
            continue
        m = node_matrix(node)
        pos, nor, idx = [], [], []
        for p in doc["meshes"][node["mesh"]]["primitives"]:
            base = len(pos)
            pos += [matvec(m, v, 1) for v in acc(p["attributes"]["POSITION"])]
            for v in acc(p["attributes"]["NORMAL"]):
                q = matvec(m, v, 0)
                l = sum(c * c for c in q) ** 0.5 or 1
                nor.append([c / l for c in q])
            idx += [base + i for i in acc(p["indices"])]
        out[node["name"]] = (pos, nor, idx)
    return out


def write_glb(path, meshes):
    """meshes = [(nom, matière, positions, normales, indices)]"""
    blob, views, accs, gm, nodes = bytearray(), [], [], [], []
    mats = sorted({m[1] for m in meshes})

    def put(code, values, kind, target, **extra):
        raw = array.array(code, values).tobytes()
        views.append({"buffer": 0, "byteOffset": len(blob), "byteLength": len(raw), "target": target})
        accs.append({"bufferView": len(views) - 1, "componentType": 5126 if code == "f" else 5125,
                     "count": len(values) // (3 if kind == "VEC3" else 1), "type": kind, **extra})
        blob.extend(raw)
        return len(accs) - 1

    for name, mat, pos, nor, idx in meshes:
        lim = {k: [f(p[a] for p in pos) for a in range(3)] for k, f in (("min", min), ("max", max))}
        at = {"POSITION": put("f", [c for p in pos for c in p], "VEC3", 34962, **lim),
              "NORMAL": put("f", [c for p in nor for c in p], "VEC3", 34962)}
        gm.append({"name": name, "primitives": [{"attributes": at, "indices": put("I", idx, "SCALAR", 34963),
                                                 "material": mats.index(mat)}]})
        nodes.append({"name": name, "mesh": len(gm) - 1})
    lin = lambda v: v / 255 / 12.92 if v <= 10 else ((v / 255 + 0.055) / 1.055) ** 2.4
    doc = {"asset": {"version": "2.0", "generator": "sculta + build.py"}, "scene": 0,
           "scenes": [{"nodes": list(range(len(nodes)))}], "nodes": nodes, "meshes": gm,
           "materials": [{"name": m, "pbrMetallicRoughness": {"baseColorFactor": [*map(lin, MATS[m][0]), 1],
                                                              "metallicFactor": 0, "roughnessFactor": 0.5}} for m in mats],
           "accessors": accs, "bufferViews": views, "buffers": [{"byteLength": len(blob)}]}
    head = json.dumps(doc, separators=(",", ":")).encode()
    head += b" " * (-len(head) % 4)
    with open(path, "wb") as f:
        f.write(struct.pack("<4sII", b"glTF", 2, 28 + len(head) + len(blob)))
        f.write(struct.pack("<I4s", len(head), b"JSON") + head + struct.pack("<I4s", len(blob), b"BIN\0") + blob)


def build(path, size=900):
    """(nom, manifeste, maillages, erreurs)"""
    name, animal = os.path.basename(path)[:-7], os.path.basename(os.path.dirname(path)) == "animaux"
    src = open(path, encoding="utf-8").read()
    bones = {m[1]: [float(m[i]) for i in (2, 3, 4)]
             for m in re.finditer(r"^#os (\w+) (\S+) (\S+) (\S+)", src, re.M)} or {"body": [0, 0, 0]}
    parts = list(dict.fromkeys(re.findall(r"^([a-z]\w*__\w+)\s*=", src, re.M)))
    errors = []
    tint = ""
    for p in parts:
        model, bone, mat = p.split("__")
        if model != name or bone not in bones or bone not in OS or mat not in MATS:
            errors.append(f"nom de pièce refusé : {p}")
            continue
        # un appel à smooth() ou flat() dans la définition de la pièce garde la main
        line = re.search(rf"^{p}\s*=.*(?:\n[ \t]+\S.*)*", src, re.M)[0]
        soft = "" if re.search(r"\b(smooth|flat)\(", line) else f" | smooth({80 if animal else 50})"
        tint += "%s = %s%s | color(%.4f, %.4f, %.4f)\n" % (p, p, soft, *(c / 255 for c in MATS[mat][0]))
    if errors:
        return name, None, [], errors
    os.makedirs(HERE + "/apercus", exist_ok=True)
    glb = f"/tmp/sculta-{name}.glb"
    common = open(HERE + "/commun.sculta", encoding="utf-8").read()
    run = subprocess.run([SCULTA, "eval", "--strict", "--scene", "--no-fs", "--out", glb, "--render",
                          f"{HERE}/apercus/{name}.png", "--size", str(size), "--aa", "-"],
                         input=common + "\n" + src + "\n" + tint, capture_output=True, text=True)
    if run.returncode:
        shift = common.count("\n") + 1
        msg = re.sub(r"line (\d+)", lambda m: f"ligne {int(m[1]) - shift}", run.stdout + run.stderr)
        return name, None, [], ["Sculta : " + msg[-900:]]
    raw = read_glb(glb)
    os.environ.get("GARDER") or os.remove(glb)
    if set(raw) != set(parts):
        errors.append(f"pièces inattendues : {sorted(set(raw) ^ set(parts))}")
    ys = [p[1] for m in raw.values() for p in m[0]]
    low, k = 0.0, 1.0
    if animal:
        low, k = min(ys), HEIGHTS[name] / (max(ys) - min(ys))
        if abs(max(ys) - min(ys) - 1) > 0.15:
            errors.append(f"hauteur dessinée {max(ys) - min(ys):.2f} au lieu d'environ 1")
    rbx = lambda x, y, z: (round(-x * k, 3) + 0, round((z - low) * k, 3) + 0, round(y * k, 3) + 0)
    info = {"bones": {b: (rbx(*p), parent(b)) for b, p in bones.items()}, "parts": []}
    meshes, total = [], 0
    for p in parts:
        if p not in raw:
            continue
        pos, nor, idx = raw[p]
        pos = [[x * k, (y - low) * k, z * k] for x, y, z in pos]
        lo, hi = ([f(q[a] for q in pos) for a in range(3)] for f in (min, max))
        _, bone, mat = p.split("__")
        tris = len(idx) // 3
        total += tris
        if tris >= 5000:
            errors.append(f"{p} : {tris} triangles (5 000 au plus)")
        info["parts"].append((p, bone, [round(max(h - l, 0.01), 3) for l, h in zip(lo, hi)],
                              (round(-(lo[0] + hi[0]) / 2, 3) + 0, round((lo[1] + hi[1]) / 2, 3) + 0,
                               round(-(lo[2] + hi[2]) / 2, 3) + 0), mat))
        meshes.append((p, mat, pos, nor, idx))
    limit = 6000 if animal else 4500 if name not in ("manoir", "volcan") else 14000
    if total >= limit:
        errors.append(f"{total} triangles au total ({limit} au plus)")
    if animal and set(bones) != {p[1] for p in info["parts"]}:
        errors.append(f"os sans pièce : {sorted(set(bones) - {p[1] for p in info['parts']})}")
    box = [round(max(p[3][a] + p[2][a] / 2 for p in info["parts"]) - min(p[3][a] - p[2][a] / 2 for p in info["parts"]), 2)
           for a in range(3)]
    print(f"{'ERREUR' if errors else 'ok':6} {name:16} {len(parts):2} pièces {total:5} tris  taille Roblox {box}", flush=True)
    return name, info, meshes, errors


def luau(models):
    path = ROOT + "/src/ReplicatedStorage/Config/Models.luau"
    types = re.search(r"export type Bone.*?export type Model = [^\n]*\n", open(path, encoding="utf-8").read(), re.S)[0]
    v = lambda t: "Vector3.new(%s)" % ", ".join("%g" % c for c in t)
    out = ["--!strict", "-- Manifeste des maillages (ReplicatedStorage.HopModeles). Généré par assets/sculta/couches/export.py : ne pas modifier.",
           "-- Axes Roblox, studs, origine au sol au centre, façade vers -Z.",
           "-- offset = centre de la boîte englobante ; pivot = articulation ; même repère.", "", types,
           "local Models: { [string]: Model } = {"]
    for name, info in models:
        out += [f"\t{name} = {{", "\t\tbones = {"]
        for b, (p, par) in info["bones"].items():
            out.append(f"\t\t\t{b} = {{ pivot = {v(p)}" + (f', parent = "{par}"' if par else "") + " },")
        out += ["\t\t},", "\t\tparts = {"]
        for p, bone, size, offset, mat in info["parts"]:
            (r, g, b), kind = MATS[mat]
            out.append(f'\t\t\t{{ name = "{p}", bone = "{bone}", size = {v(size)}, offset = {v(offset)}, '
                       f"color = Color3.fromRGB({r}, {g}, {b}), material = Enum.Material.{kind} }},")
        out += ["\t\t},", "\t},"]
    open(path, "w", encoding="utf-8").write("\n".join(out + ["}", "", "return Models", ""]))


def main(args):
    files = {f[:-7]: f"{HERE}/{d}/{f}" for d in ("animaux", "decor", "icones") for f in sorted(os.listdir(f"{HERE}/{d}")) if f.endswith(".sculta")}
    everything = "--tout" in args
    names = list(files) if everything else args
    with ThreadPoolExecutor(2) as pool:
        done = list(pool.map(lambda n: build(files[n]), names))
    bad = [(n, e) for n, _, _, errs in done for e in errs]
    for n, e in bad:
        print(f"ERREUR {n} : {e}")
    if bad:
        return 1
    if everything:
        write_glb(HERE + "/../hop-fantome-modeles.glb", [m for d in done for m in d[2]])
        luau([(n, i) for n, i, _, _ in done])
        print(f"{len(done)} modèles, {sum(len(d[2]) for d in done)} maillages, {sum(len(m[4]) // 3 for d in done for m in d[2])} triangles")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
