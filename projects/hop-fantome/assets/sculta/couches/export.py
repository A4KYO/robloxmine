"""python3 export.py [--refaire] : assemble animaux, fantôme, décor (peints) et icônes -> ../../hop-fantome-modeles.glb + Config/Models.luau.

Pièces : <modele>__<os>__peint (couleurs par sommet, Color blanc = neutre, une autre couleur teinte),
__lueur et __eclat (Neon, sans couleur de sommet), __sol (collines, teintées par zone).
Studio lit les couleurs de sommet du glTF (option « Ignore Vertex Colors » désactivée par défaut)."""
import json, os, re, subprocess, sys
from concurrent.futures import ThreadPoolExecutor
import numpy as np
ICI = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, os.path.dirname(ICI)); sys.dont_write_bytecode = True
import build
TEINTES = {'autel__body__peint': [190, 184, 210]}  # pierre claire : éblouissante en plein jour dans Roblox
S = os.environ.get('SORTIE', '/tmp/couches')
ANIMAUX = [*build.HEIGHTS]
DECOR = re.findall(r'"(\w+)"', re.search(r'NOMS\s*=\s*\[(.*?)\]', open(ICI + '/../../blender/decor.py').read(), re.S)[1]) + ['dalle']

def decoupe(nom, animal):
    """liste de (pièce, os, matière, positions Roblox, normales, indices, couleurs|None, couleur moyenne)"""
    G = json.load(open(f'{S}/{nom}.json')); a = lambda m, k: np.array(m[k], float).reshape(-1, 3)
    bas, k = 0.0, 1.0
    if animal:
        z = np.concatenate([a(m, 'p')[:, 2] for m in G]); bas, k = z.min(), build.HEIGHTS[nom] / (z.max() - z.min())
    src = open(f'{ICI}/{nom}.py').read() if animal else ''
    os_ = {m[1]: np.array([float(m[i]) for i in (2, 3, 4)]) for m in re.finditer(r'^#\s*os (\w+) (\S+) (\S+) (\S+)', src, re.M)} or {'body': np.zeros(3)}
    rbx = lambda p: np.stack([-p[:, 0], p[:, 2], p[:, 1]], 1)
    parts = []
    for m in sorted(G, key=lambda m: (list(os_).index(m['os']) if m['os'] in os_ else 99, m['g'])):
        P, N, C, I = (a(m, 'p') - [0, 0, bas]) * k, a(m, 'n'), a(m, 'c'), np.array(m['i']).reshape(-1, 3)
        sorte = [(m['os'] == 'sol' and 'sol' or 'peint', np.ones(len(I), bool))]
        if m['g']:
            blanc = C[I].min(axis=(1, 2)) > 200; sorte = [('lueur', ~blanc), ('eclat', blanc)]
        for mat, ok in sorte:
            if not ok.any(): continue
            u, inv = np.unique(I[ok], return_inverse=True); os1 = 'body' if m['os'] == 'sol' else m['os']
            assert os1 in os_, (nom, os1)
            parts.append((f'{nom}__{os1}__{mat}', os1, mat, rbx(P[u]), rbx(N[u]), inv.reshape(-1, 3), C[u] if not m['g'] else None, C[u].mean(0)))
    assert not animal or set(os_) == {p[1] for p in parts}, (nom, set(os_) ^ {p[1] for p in parts})
    piv = {o: ((v - [0, 0, bas]) * k) for o, v in os_.items()}
    return parts, {o: tuple(rbx(v[None])[0].round(3) + 0) for o, v in piv.items()}

def main():
    if '--refaire' in sys.argv:
        with ThreadPoolExecutor(3) as x: list(x.map(lambda n: subprocess.run([sys.executable, f'{ICI}/{n}.py'], check=True, stdout=subprocess.DEVNULL), ANIMAUX + ['decor', 'dalle']))
    blob, vues, accs, meshes, noeuds, modeles, total = bytearray(), [], [], [], [], [], 0
    def pose(arr, dtype, genre, cible=34962, **kw):
        raw = np.asarray(arr, dtype).tobytes(); vues.append(dict(buffer=0, byteOffset=len(blob), byteLength=len(raw), target=cible)); blob.extend(raw)
        accs.append(dict(bufferView=len(vues) - 1, componentType={'f4': 5126, 'u4': 5125}[dtype], count=len(arr), type=genre, **kw)); return len(accs) - 1
    def ajoute(nom, P, N, I, C):  # P en axes Roblox ; glTF = demi-tour (x, y, z) -> (-x, y, -z), que le jeu redresse (MeshModels.IMPORT)
        d = np.array([-1, 1, -1]); P, N = P * d, N * d; N = N / (np.linalg.norm(N, axis=1, keepdims=True) + 1e-9)
        t = np.cross(P[I[:, 1]] - P[I[:, 0]], P[I[:, 2]] - P[I[:, 0]]); f = (t * N[I].sum(1)).sum(1) < 0
        if f.mean() > .5: I = I[:, ::-1]
        at = dict(POSITION=pose(P, 'f4', 'VEC3', min=P.astype('f4').min(0).tolist(), max=P.astype('f4').max(0).tolist()), NORMAL=pose(N, 'f4', 'VEC3'))
        if C is not None:
            c = C / 255; lin = np.where(c <= .04045, c / 12.92, ((c + .055) / 1.055) ** 2.4); at['COLOR_0'] = pose(np.c_[lin, np.ones(len(lin))], 'f4', 'VEC4')
        meshes.append(dict(name=nom, primitives=[dict(attributes=at, indices=pose(I.ravel(), 'u4', 'SCALAR', 34963), material=0)])); noeuds.append(dict(name=nom, mesh=len(meshes) - 1))
    for nom in ANIMAUX + DECOR:
        parts, piv = decoupe(nom, nom in ANIMAUX); info = dict(bones={o: (p, build.parent(o)) for o, p in piv.items()}, parts=[]); n = 0
        for p, o, mat, P, N, I, C, moy in parts:
            ajoute(p, P, N, I, C); n += len(I); lo, hi = P.min(0), P.max(0)
            build.MATS[p] = ([int(v) for v in moy.round()], 'Neon') if C is None else (TEINTES.get(p, [255, 255, 255]), 'SmoothPlastic')
            info['parts'].append((p, o, np.maximum(hi - lo, .01).round(3).tolist(), (((hi + lo) / 2).round(3) + 0).tolist(), p))
            if len(I) >= 20000: sys.exit(f'{p} : {len(I)} triangles')
        total += n; modeles.append((nom, info))
    ic = sorted(f for f in os.listdir(ICI + '/../icones') if f.endswith('.sculta'))
    with ThreadPoolExecutor(3) as x:
        for nom, info, ms, err in x.map(lambda f: build.build(f'{ICI}/../icones/{f}'), ic):
            if err: sys.exit(f'{nom} {err}')
            modeles.append((nom, info))
            for p, _, P, N, I in ms: ajoute(p, np.array([list(v) for v in P]) * [-1, 1, -1], np.array([list(v) for v in N]) * [-1, 1, -1], np.array(I).reshape(-1, 3), None); total += len(I) // 3
    doc = dict(asset=dict(version='2.0', generator='sculta + export.py'), scene=0, scenes=[dict(nodes=list(range(len(noeuds))))], nodes=noeuds, meshes=meshes,
               materials=[dict(name='peint', pbrMetallicRoughness=dict(baseColorFactor=[1, 1, 1, 1], metallicFactor=0, roughnessFactor=.6))], accessors=accs, bufferViews=vues, buffers=[dict(byteLength=len(blob))])
    h = json.dumps(doc, separators=(',', ':')).encode(); h += b' ' * (-len(h) % 4); st = build.struct
    with open(ICI + '/../../hop-fantome-modeles.glb', 'wb') as f:
        f.write(st.pack('<4sII', b'glTF', 2, 28 + len(h) + len(blob)) + st.pack('<I4s', len(h), b'JSON') + h + st.pack('<I4s', len(blob), b'BIN\0') + blob)
    build.luau(modeles); print(len(modeles), 'modèles', len(meshes), 'maillages', total, 'triangles')
main()
