"""Fontaines de vie après que le héros a bu (2026-12-30, demande de l'utilisateur) : l'eau perd sa magie et redevient ordinaire.

Calculé depuis les pixels des images de l'utilisateur, rien n'est redessiné : tout ce qui est turquoise (l'eau, sa lueur sur la pierre et dans l'air)
perd l'essentiel de sa couleur et de son éclat ; le feu, le tapis, la pierre et le lierre ne changent pas.

Écrit ``fond_ecran_bue.webp`` à côté de ``fond_ecran.webp`` (jamais modifié) ; à relancer si celui-ci change.
Usage : ``python outils/ternir_fontaines.py``
"""
import os

import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter

IMAGES = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "images", "salles_peintes")
# Par image : part de la couleur turquoise gardée, éclat gardé au-dessus du genou, genou (lumière au-delà de laquelle la lueur est réduite),
# teinte de l'eau ordinaire.
REGLAGES = {3: (0.20, 0.55, 0.25, (0.80, 1.0, 1.14))}


def ternir(im, couleur, eclat, genou, teinte):
    a = np.asarray(im.convert("RGB")).astype(float) / 255
    r, v, b = a[..., 0], a[..., 1], a[..., 2]
    haut = np.maximum(v, b)
    # Turquoise : vert et bleu proches, tous deux nettement au-dessus du rouge (le lierre a peu de bleu, le feu beaucoup de rouge)
    ecart = np.clip((np.minimum(v, b) - r) / np.maximum(haut, 0.04), 0, 1)
    part = np.clip((ecart + 0.10) / 0.34, 0, 1)
    part = part * part * (3 - 2 * part)
    # Cœur presque blanc des jets : entouré de turquoise, il est terni aussi
    echelle = im.width / 768
    autour = gaussian_filter(part * haut, 5 * echelle) / np.maximum(gaussian_filter(haut, 5 * echelle), 1e-3)
    froid = np.clip((np.minimum(v, b) - r + 0.02) / 0.06, 0, 1)
    part = np.maximum(part, np.clip((autour - 0.35) / 0.3, 0, 1) * froid)
    part = gaussian_filter(part, 0.8 * echelle)[..., None]
    lum = (a @ np.array([0.30, 0.50, 0.20]))[..., None]
    terne = np.where(lum > genou, genou + (lum - genou) * eclat, lum)
    eau = terne * np.array(teinte) * (1 - couleur) + a * (terne / np.maximum(lum, 1e-4)) * couleur
    return Image.fromarray((np.clip(a * (1 - part) + eau * part, 0, 1) * 255).round().astype(np.uint8))


if __name__ == "__main__":
    for k, reglage in REGLAGES.items():
        d = os.path.join(IMAGES, "fontaine%d" % k)
        ternir(Image.open(os.path.join(d, "fond_ecran.webp")), *reglage).save(os.path.join(d, "fond_ecran_bue.webp"), quality=92, method=6)
    print("Fontaines ternies :", len(REGLAGES))
