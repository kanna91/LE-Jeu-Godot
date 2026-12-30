# Textures des menus « aventure fantastique » (2026-12-28), dessinées par calcul : cuir sombre, pierre taillée (en gris, teintée
# par le jeu), cadres de bronze. Écrit dans images/interface. Relancer après un réglage, puis laisser Godot réimporter.
import os
import numpy as np
from PIL import Image, ImageFilter
rng = np.random.default_rng(12)
D = 'images/interface'
os.makedirs(D, exist_ok=True)

def bruit(h, l, tailles, poids):
    """Bruit doux raccordable (se répète sans couture)."""
    t = np.zeros((h, l))
    for n, p in zip(tailles, poids):
        petit = rng.random((max(2, h // n), max(2, l // n)))
        im = Image.fromarray((np.tile(petit, (3, 3)) * 255).astype('uint8')).resize((l * 3, h * 3), Image.BICUBIC)
        t += p * np.asarray(im)[h:2 * h, l:2 * l] / 255.0
    return t / sum(poids)

def fissures(h, l, n):
    """Joints entre des blocs irréguliers (cellules de Voronoï raccordables), 1 au joint, 0 au cœur."""
    pts = rng.random((n, 2)) * [h, l]
    y, x = np.mgrid[0:h, 0:l]
    d = []
    for py, px in pts:
        dy = np.abs(y - py); dy = np.minimum(dy, h - dy)
        dx = np.abs(x - px); dx = np.minimum(dx, l - dx)
        d.append(np.hypot(dy * 1.1, dx))
    d = np.sort(np.array(d), axis=0)
    return np.clip(1 - (d[1] - d[0]) / 3.0, 0, 1)

def sauver(rvb, a, nom):
    im = np.dstack([np.clip(rvb, 0, 255), np.clip(a, 0, 255)]).astype('uint8')
    Image.fromarray(im, 'RGBA').save(f'{D}/{nom}.png')

# Cuir sombre des panneaux
h, l = 540, 960  # aussi grand que l'écran : chaque panneau en montre un morceau, sans raccord
g = bruit(h, l, [60, 20, 6, 2], [2.2, 2, 1.5, 1.2])
g = (g - g.mean()) / g.std()
base = np.array([33, 23, 16.0])
cuir = base * (1 + 0.16 * g)[..., None]
sauver(cuir, np.full((h, l), 255), 'cuir')

# Pierre taillée, en gris clair : biseau éclairé en haut à gauche, ombré en bas à droite
h, l, m = 60, 180, 5
g = bruit(h, l, [24, 8, 3], [2, 1.5, 1]); g = (g - g.mean()) / g.std()
p = 168 + 15 * g - 46 * fissures(h, l, 14)
p = np.pad(p, m, mode='wrap')  # l'intérieur se répète sans raccord, les bords sont en plus
h, l = h + 2 * m, l + 2 * m
y, x = np.mgrid[0:h, 0:l]
for k in range(m):
    haut = (y == k) & (x >= k) & (x < l - k) | (x == k) & (y >= k) & (y < h - k)
    bas = (y == h - 1 - k) & (x >= k) & (x < l - k) | (x == l - 1 - k) & (y >= k) & (y < h - k)
    if k < 1:
        p = np.where(haut | bas, 34, p)
    else:
        f = 1 - (k - 1) / (m - 1)
        p = np.where(haut, p + 58 * f, p); p = np.where(bas, p - 70 * f, p)
sauver(np.repeat(p[..., None], 3, 2), np.full((h, l), 255), 'pierre')

# Cadres de bronze : grand (coins ouvragés, 18 px de marge) et petit (6 px)
def couleur_bronze(lum):
    return np.stack([lum * 1.0, lum * .74, lum * .40], -1)

n, e = 96, 4            # dessiné en 4 fois plus grand puis réduit
N = n * e
y, x = np.mgrid[0:N, 0:N] / e
bord = np.minimum(np.minimum(x, n - x), np.minimum(y, n - y))
lum = np.zeros((N, N)); a = np.zeros((N, N))
def filet(d0, d1, clair):
    global lum, a
    z = (bord >= d0) & (bord < d1); t = (bord - d0) / (d1 - d0)
    lum = np.where(z, clair * (0.55 + 0.75 * np.sin(np.pi * np.clip(t, 0, 1))), lum); a = np.where(z, 255, a)
z = bord < 4.6; a = np.where(z, 235, a); lum = np.where(z, 14, lum)
filet(.8, 3.4, 150); filet(4.6, 5.4, 95)
rvb = couleur_bronze(lum)                                # coins nus : le jeu y pose les gemmes (Ui._cadre)
def reduire(rvb, a, n):
    im = Image.fromarray(np.dstack([np.clip(rvb, 0, 255), a]).astype('uint8'), 'RGBA')
    return im.resize((n, n), Image.LANCZOS)
reduire(rvb, a, n).save(f'{D}/cadre.png')
n = 32; N = n * e
y, x = np.mgrid[0:N, 0:N] / e
bord = np.minimum(np.minimum(x, n - x), np.minimum(y, n - y))
lum = np.zeros((N, N)); a = np.zeros((N, N))
z = bord < 3; a = np.where(z, 220, a); lum = np.where(z, 12, lum)
filet(.6, 2.4, 235)
gris = np.repeat(lum[..., None], 3, 2)                    # en gris : teinté par le jeu (bronze, or, rouge...)
reduire(gris, a, n).save(f'{D}/petit_cadre.png')
