"""Repère la flamme de la lanterne du geôlier dans ses images de marche (de profil et de face), pour la scène de la cachette
(``scripts/ecrans/scene_cachette.gd``). Écrit ``images/pnj/geolier_anim/lanterne.json`` : {vue: [[x, y], ...]}, en part de l'image."""
import glob
import json
import os
import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter, gaussian_filter1d

DOSSIER = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "images", "pnj", "geolier_anim")
sortie = {}
for vue in ("profil", "face"):
    points = []
    for f in sorted(glob.glob(os.path.join(DOSSIER, vue + "_*.png"))):
        a = np.asarray(Image.open(f).convert("RGBA"), float) / 255
        flamme = (a[..., 0] - .8 * a[..., 2]).clip(0) * a[..., 0] ** 3 * a[..., 3]
        flamme[: int(a.shape[0] * .5)] = 0  # les yeux brillent aussi
        flamme = gaussian_filter(flamme, 5)
        y, x = np.unravel_index(flamme.argmax(), flamme.shape)
        points.append([x / a.shape[1], y / a.shape[0]])
    p = gaussian_filter1d(np.array(points), 1, axis=0, mode="wrap")
    print(vue, len(p), "saut max", np.abs(np.diff(np.array(points), axis=0)).max().round(3), p.min(0).round(2), p.max(0).round(2))
    sortie[vue] = p.round(4).tolist()
json.dump(sortie, open(os.path.join(DOSSIER, "lanterne.json"), "w", encoding="utf8"))
