"""Rubis et saphir au centre des flèches de déplacement (2026-12-28, demandes de l'utilisateur).

Pierre taillée en brillant, dessin original calculé. Deuxième version (la première faisait « plastique ») : cœur presque noir, reflet
blanc net en haut à gauche et braise vive à l'opposé, comme les rubis qu'il a donnés en exemple ; facettes très contrastées, monture d'or
fine. Écrit ``images/interface/gemmes/pierre_centrale_{rouge,bleu}.png`` (256 x 256). Usage : ``python outils/generer_pierre_centrale.py``.
"""
import os
import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter

DOSSIER = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "images", "interface", "gemmes")
T, SUR = 256, 4
OR = np.array([[.10, .05, .02], [.38, .22, .06], [.74, .52, .16], [1, .84, .42], [1, .98, .85]])
PIERRES = {"rouge": np.array([[.05, 0, .005], [.24, 0, .012], [.58, .003, .02], [.93, .03, .04], [1, .30, .20], [1, .80, .70]]),
           "bleu": np.array([[.0, .005, .06], [.005, .02, .27], [.01, .08, .62], [.05, .24, .98], [.30, .58, 1], [.80, .93, 1]])}


def degrade(couleurs, v):
    x = np.linspace(0, 1, len(couleurs))
    return np.stack([np.interp(v, x, couleurs[:, i]) for i in range(3)], -1)


def dessiner(nom):
    n = T * SUR
    y, x = (np.mgrid[0:n, 0:n] + .5) / n * 2 - 1
    ax, ay = np.abs(x), np.abs(y)
    d = np.maximum(np.maximum(ax, ay), (ax + ay) / 1.5) / .97  # octogone ; 1 = bord de la monture
    pierre = .90
    # Facettes du brillant : arêtes en étoile ; chaque pan a sa normale, donc son propre éclat
    r, th = np.hypot(x, y), np.arctan2(y, x)
    pas = np.pi / 4
    k = np.floor(th / pas + .5)
    dans = np.abs(th - k * pas) / (pas / 2)               # 0 au milieu du pan, 1 à l'arête
    table = r * np.cos(th - k * pas) < .40
    etoile = ~table & (r * (1 + .55 * dans) < .70)
    demi = np.where(th > k * pas, 1, 0)
    alea = np.random.default_rng(11).random((3, 16))
    tour = (k.astype(int) % 8) * 2 + demi
    numero = np.where(table, 0, np.where(etoile, 1, 2))
    cote = np.where(table, 0, 1)
    ang = k * pas + (demi - .5) * pas * .5 * (numero == 2)
    braise = np.cos(ang - np.pi / 4)                       # les pans à l'opposé de la lumière s'allument de l'intérieur
    v = np.where(cote == 1, .20 + .34 * braise.clip(0) ** 1.5 + .22 * (alea[numero, tour] - .45), .20)
    v = np.where((cote == 1) & (braise < -.80), .40 + .25 * alea[numero, tour], v)
    # Table : reflets brisés du fond de la pierre
    fond = np.floor((th + np.pi / 8 + r * .6) / pas).astype(int) % 16
    v = np.where(table, .08 + .26 * alea[0, fond] + .30 * (x + y).clip(0), v)
    # Braise en croissant, en bas à droite
    v += .62 * np.exp(-((r - .55) / .20) ** 2) * np.cos(th - np.pi / 4).clip(0) ** 3
    couleur = degrade(PIERRES[nom], v.clip(0, 1))
    # Arêtes vives : claires du côté de la lumière et de la braise, noires ailleurs
    bord = np.minimum(np.abs(r * np.cos(th - k * pas) - .40), np.where(table, 9, np.abs(r * (1 + .55 * dans) - .70) * .7))
    bord = np.minimum(bord, np.where(etoile, (1 - dans) * r * pas / 2, np.where(table, 9, dans * r * pas / 2)))
    arete = np.exp(-(bord / .011) ** 2)[..., None]
    couleur += arete * (degrade(PIERRES[nom], (.45 + .5 * np.abs(np.cos(th - np.pi / 4))).clip(0, 1)) - couleur) * .75
    couleur *= (1 - .75 * np.exp(-((d - pierre) / .05) ** 2))[..., None]
    # Reflet blanc net, incliné, doublé d'un halo de la couleur de la pierre
    u, w = (x + .30) * .7071 - (y + .32) * .7071, (x + .30) * .7071 + (y + .32) * .7071
    reflet = 1 / (1 + np.exp(((np.abs(u / .27) ** 2.6 + np.abs(w / .105) ** 2.6) - 1).clip(None, 20) * 9))
    halo = np.exp(-((u / .36) ** 2 + ((w - .05) / .20) ** 2))
    couleur += halo[..., None] * PIERRES[nom][3] * .55
    couleur += reflet[..., None] * (np.array([1, .99, .97]) - couleur) * .97
    # Petite étincelle sur la braise
    ex, ey = x - .42, y - .40
    star = np.exp(-(ex ** 2 + ey ** 2) / .0022) + .8 * np.exp(-np.abs(ex) / .085 - np.abs(ey) / .009) + .8 * np.exp(-np.abs(ey) / .085 - np.abs(ex) / .009)
    couleur += star.clip(0, 1)[..., None]
    # Monture d'or bombée, coup de lumière net
    m = ((d - pierre) / (1 - pierre)).clip(0, 1)
    vers = -np.cos(th - np.pi / 4)
    relief = .30 + .36 * vers * np.cos(m * np.pi) + .30 * np.sin(m * np.pi) + .45 * np.exp(-((vers - 1) / .10) ** 2) * np.sin(m * np.pi)
    rgb = np.where((d > pierre)[..., None], degrade(OR, relief.clip(0, 1)), couleur).clip(0, 1)
    alpha = (d <= 1).astype(float)
    p = np.concatenate([rgb * alpha[..., None], alpha[..., None]], -1).reshape(T, SUR, T, SUR, 4).mean((1, 3))
    a = p[..., 3:]
    p = np.concatenate([np.where(a > 1e-4, p[..., :3] / np.maximum(a, 1e-4), .1), a], -1)
    Image.fromarray((p * 255).round().astype("uint8"), "RGBA").save(os.path.join(DOSSIER, "pierre_centrale_%s.png" % nom))


if __name__ == "__main__":
    for couleur_pierre in ("rouge", "bleu"):
        dessiner(couleur_pierre)
