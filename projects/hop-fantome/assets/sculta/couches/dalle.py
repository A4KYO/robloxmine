"""Dalle de sol 100 x 85 studs : damier clair/foncé et plots en relief, en gris clair (teintée par zone)."""
from forge import *
P = sculta('plot = loft([(0, rect2d(2.7, 2.7)), (0.25, rect2d(2.3, 2.3))]) | flat()')['plot']; p, n, i = P
fn = np.cross(p[i[:, 1]] - p[i[:, 0]], p[i[:, 2]] - p[i[:, 0]]); i = i[unit(fn)[:, 2] > -.5]  # dessous caché
m = Modele.__new__(Modele); m.core = {}; m.parts = []
for a in range(10):
    for b in range(10):
        x, y, clair = -45 + 10 * a, -38.25 + 8.5 * b, (a + b) % 2
        g = 250 if clair else 214
        q = np.array([[-5, -4.25, 0], [5, -4.25, 0], [5, 4.25, 0], [-5, 4.25, 0]], float) + [x, y, 0]
        m.add('sol', q, np.tile([0, 0, 1.], (4, 1)), np.array([[0, 1, 2], [0, 2, 3]]), np.full((4, 3), g * 1.))
        for dx in (-2.5, 2.5):
            for dy in (-2.1, 2.1):
                c = np.where(p[:, 2:3] > .2, min(255, g + 12), g - 34) * np.ones((1, 3))
                m.add('sol', p + [x + dx, y + dy, -.02], n, i, c)
print('dalle', m.tris(), 'triangles'); m.json('dalle.json')
