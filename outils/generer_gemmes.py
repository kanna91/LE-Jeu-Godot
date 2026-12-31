"""Gemmes rouge et bleue serties d'un fil d'or (demande de l'utilisateur, 2026-12-31 : dessins originaux, proches des anciennes gemmes).

Sortie : images/interface/gemmes/{rouge,bleu}.png (544 x 544), réduites par le jeu (Ui.gemme). Aucune image n'est lue : une pierre
bombée et un anneau rond (tore) sont éclairés par le calcul, lumière en haut à gauche. Elle se reflète sur la pierre, la traverse et
ressort en croissant à l'opposé.
Relancer ensuite outils/generer_boules.py : l'anneau des boules de vie, de mana et d'âmes est celui de rouge.png.
    python outils/generer_gemmes.py
"""
import os
import numpy as np
from PIL import Image

DOSSIER = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "images", "interface", "gemmes")
T, SUR = 544, 3
N = T * SUR
BORD = .9926                   # rayon de la gemme entière (1 = bord de l'image)
PIERRE = 15.68 / 17            # rayon de la pierre : le même que dans generer_boules.py

y, x = np.mgrid[0:N, 0:N].astype("float32")
x, y = (x + .5) / N * 2 - 1, -((y + .5) / N * 2 - 1)
r = np.hypot(x, y)
angle = np.degrees(np.arctan2(y, x))


def doux(a, b, v):
    t = np.clip((v - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def melange(a, b, t):
    return a + (b - a) * t[..., None]


def arc(centre, demi, rayon, epais, flou):
    """Trait courbe aux bouts ronds, qui suit le bombé de la pierre."""
    e = np.radians(np.clip((angle - centre + 180) % 360 - 180, -demi, demi) + centre)
    d = np.hypot(x - rayon * np.cos(e), y - rayon * np.sin(e))
    return doux(epais + flou, epais - flou, d)


def degrade(points, v):
    p = np.array([q[0] for q in points])
    return np.stack([np.interp(v, p, [q[1][k] for q in points]) for k in range(3)], -1)


def anneau():
    """Fil d'or rond : lumière en haut à gauche, creux sombres de chaque côté."""
    t = np.clip((r - (BORD + PIERRE) / 2) / ((BORD - PIERRE) / 2), -1, 1)
    nz = np.sqrt(1 - t ** 2)
    vers = np.cos(np.radians(angle - 140))
    lum = .50 * nz + .20 * vers * (.45 + .55 * nz) - .12 * np.clip(t, 0, 1) + .10
    lum += .30 * np.exp(-((t + .15) / .30) ** 2) * doux(.35, 1, vers) + .07 * np.exp(-((t - .1) / .4) ** 2) * doux(.7, 1, -vers)
    return degrade([(.05, (62, 28, 4)), (.28, (124, 74, 8)), (.50, (176, 134, 18)), (.72, (218, 188, 34)), (.98, (255, 240, 142))], lum)


def pierre(nuit, corps, lueur, vif):
    nuit, corps, lueur, vif = (np.array(q, float) for q in (nuit, corps, lueur, vif))
    q = r / PIERRE
    c = melange(corps, nuit, .85 * np.exp(-((np.hypot(x - .05, y - .10) / .42) ** 2)))        # cœur profond
    c = melange(c, nuit * .7, .55 * doux(.90, 1.0, q))                                        # ombre au ras de l'or
    ouverture = np.abs((angle + 40 + 180) % 360 - 180)
    largeur = .215 * (1 - .45 * np.clip(ouverture / 62, 0, 1))
    croissant = np.exp(-((q - .64) / largeur) ** 2) * doux(74, 6, ouverture)
    c = melange(c, lueur, np.clip(croissant, 0, 1))
    c = melange(c, vif, .45 * np.clip(croissant, 0, 1) ** 4)
    c = melange(c, lueur, .92 * arc(131, 14, .580, .116, .034))                               # reflet coloré autour du blanc
    return melange(c, np.array((238., 236, 232)), arc(134, 12, .612, .076, .020))             # éclat de la lumière


def gemme(nom, *couleurs):
    c = melange(pierre(*couleurs), anneau(), np.clip((r - PIERRE) * N / 2 / SUR + .5, 0, 1))
    a = np.clip((BORD - r) * N / 2 / SUR + .5, 0, 1)[..., None]
    p = np.concatenate([c * a, a * 255], -1).reshape(T, SUR, T, SUR, 4).mean((1, 3))
    p[..., :3] /= np.maximum(p[..., 3:] / 255, 1e-3)
    p[p[..., 3] < .5] = 0
    Image.fromarray(p.round().clip(0, 255).astype("uint8"), "RGBA").save(os.path.join(DOSSIER, nom + ".png"))


if __name__ == "__main__":
    gemme("rouge", (54, 0, 0), (74, 0, 1), (206, 2, 2), (232, 26, 14))
    gemme("bleu", (0, 0, 52), (0, 2, 74), (34, 104, 172), (70, 146, 204))
