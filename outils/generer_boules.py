"""Boules de vie et de mana : globes de verre remplis de liquide, aux reflets réalistes (demande de l'utilisateur, 2026-12-28).

Sortie dans images/interface/gemmes (544 x 544), superposées par Dessins.sphere :
    boule_rouge, boule_bleu et boule_violet.png (âmes)   le liquide, plein            boule_vide.png   l'intérieur du globe vide
    boule_verre.png                   par-dessus : reflets du verre et anneau d'or (celui de rouge.png, generer_gemmes.py)

Le verre est calculé comme une vraie sphère : chaque point renvoie ce qu'il « voit » autour de lui (une fenêtre haute à gauche, deux
torches, un sol sombre), d'autant plus fort qu'il est près du bord (loi de Fresnel). La lumière entrée en haut à gauche ressort
concentrée en bas à droite, comme dans une bille.
    python outils/generer_boules.py
"""
import os
import numpy as np
from PIL import Image

DOSSIER = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "images", "interface", "gemmes")
T, SUR = 544, 2
N = T * SUR
PIERRE = 15.68 / 17            # diamètre du globe dans l'image (le même que dans generer_gemmes.py)

y, x = np.mgrid[0:N, 0:N]
x, y = ((x + .5) / N * 2 - 1) / PIERRE, -((y + .5) / N * 2 - 1) / PIERRE
r = np.hypot(x, y)
z = np.sqrt(np.clip(1 - r ** 2, 1e-4, 1))
rc = np.minimum(r, .9999) / np.maximum(r, 1e-6)
x, y = x * rc, y * rc


def doux(a, b, v):
    t = np.clip((v - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def unite(*v):
    v = np.array(v, float)
    return v / np.linalg.norm(v)


def lobe(d, direction, largeur):
    """Tache ronde et douce autour d'une direction (largeur en degrés)."""
    c = np.clip(d[0] * direction[0] + d[1] * direction[1] + d[2] * direction[2], -1, 1)
    return np.exp(-(np.degrees(np.arccos(c)) / largeur) ** 2)


# --- Reflets sur le verre
R = (2 * z * x, 2 * z * y, 2 * z * z - 1)                        # direction renvoyée vers l'extérieur
fresnel = .045 + .955 * (1 - z) ** 5
azimut, hauteur = np.degrees(np.arctan2(R[0], R[2])), np.degrees(np.arcsin(np.clip(R[1], -1, 1)))
fenetre = doux(-92, -80, azimut) * doux(-26, -38, azimut) * doux(18, 28, hauteur) * doux(74, 62, hauteur)
fenetre *= .62 + .38 * doux(20, 70, hauteur)                     # plus claire en haut
meneaux = 1 - .80 * np.exp(-((azimut + 59) / 2.6) ** 2)          # montant de la fenêtre
eclat = np.zeros((N, N, 3))
eclat += (fenetre * meneaux * 17)[..., None] * np.array((.93, .97, 1.0))
torche_g, torche_d = unite(-.80, -.12, .10), unite(.93, .20, -.05)
eclat += (lobe(R, torche_g, 9) * 7 + lobe(R, torche_d, 11) * 7)[..., None] * np.array((1.0, .62, .28))
ciel = .30 + .55 * doux(-20, 80, hauteur)
eclat += ciel[..., None] * np.array((.55, .66, .74))
reflets = eclat * fresnel[..., None]
reflets += (lobe(R, unite(-.62, .66, .30), 3.2) * .55)[..., None]                                # point brillant
reflets = 1 - np.exp(-reflets * 1.55)


# --- Lumière dans le globe
def bruit(graine, taille):
    g = np.random.default_rng(graine).random((taille, taille)).astype("float32")
    return np.asarray(Image.fromarray(g).resize((N, N), Image.BICUBIC))


volutes = .5 * bruit(3, 5) + .3 * bruit(4, 9) + .2 * bruit(5, 17)
volutes = doux(.30, .72, volutes)
vers = (x * .66 - y * .75)                                       # 1 vers le bas à droite, à l'opposé de la lumière
caustique = np.exp(-((np.hypot(x - .34, y + .40) / .44) ** 2)) * doux(.98, .72, r)
croissant = np.exp(-((r - .80) / .115) ** 2) * doux(.30, .95, vers / np.maximum(r, .05))
bord = doux(1.0, .60, r)                                         # le bord s'assombrit
ombre_haut = .55 + .45 * doux(.95, -.35, y)


def interieur(sombre, corps, vif, clair, force, brume):
    sombre, corps, vif, clair = (np.array(q, float) / 255 for q in (sombre, corps, vif, clair))
    c = sombre + (corps - sombre) * (bord * ombre_haut * (.62 + .38 * volutes * brume + .38 * (1 - brume)))[..., None]
    lum = np.clip(caustique * .75 * (.75 + .5 * volutes * brume) + croissant * .80, 0, 1.2) * force
    c = c + (vif - c) * np.clip(lum, 0, 1)[..., None]
    c = c + (clair - c) * (np.clip(croissant * caustique * 1.5, 0, 1) * .75 * force)[..., None]
    return c * (.35 + .65 * doux(1.0, .90, r))[..., None]        # épaisseur du verre au ras de l'anneau


def ecrire(nom, rgb, alpha):
    p = np.concatenate([np.clip(rgb, 0, 1) * alpha[..., None], alpha[..., None]], -1)            # réduction sans liseré
    p = p.reshape(T, SUR, T, SUR, 4).mean((1, 3))
    a = p[..., 3:]
    c = np.where(a > 1e-4, p[..., :3] / np.maximum(a, 1e-4), 1.0)
    q = np.concatenate([c, a], -1)
    Image.fromarray((q * 255).round().clip(0, 255).astype("uint8"), "RGBA").save(os.path.join(DOSSIER, nom))


if __name__ == "__main__":
    disque = np.clip((1.012 - r) * N / 2 * PIERRE, 0, 1)         # déborde un peu sous l'anneau
    ecrire("boule_rouge.png", interieur((26, 0, 2), (128, 4, 8), (232, 22, 14), (255, 128, 84), 1, 1), disque)
    ecrire("boule_bleu.png", interieur((0, 3, 36), (6, 28, 132), (26, 104, 236), (136, 212, 255), 1, 1), disque)
    ecrire("boule_violet.png", interieur((6, 1, 12), (30, 8, 52), (72, 28, 112), (138, 88, 180), 1, 1), disque)    # les âmes
    ecrire("boule_vide.png", interieur((7, 7, 9), (30, 29, 34), (74, 74, 82), (120, 122, 130), .55, 0), disque)
    a = reflets.max(-1)
    verre = np.concatenate([reflets / np.maximum(a, 1e-4)[..., None], (a * (r < 1))[..., None]], -1)
    ecrire("boule_verre.png", verre[..., :3], verre[..., 3])
    # L'anneau d'or, repris tel quel
    v = np.array(Image.open(os.path.join(DOSSIER, "boule_verre.png"))).astype(float)
    o = np.array(Image.open(os.path.join(DOSSIER, "rouge.png"))).astype(float)
    g = np.hypot(*(np.mgrid[0:T, 0:T] + .5 - T / 2)) / (T / 2) / PIERRE
    m = np.clip((g - 1) * T / 2 * PIERRE + .5, 0, 1)[..., None]
    Image.fromarray((v * (1 - m) + o * m).round().clip(0, 255).astype("uint8"), "RGBA").save(os.path.join(DOSSIER, "boule_verre.png"))
