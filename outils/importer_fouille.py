r"""Importe les animations de fouille du héros (images de l'utilisateur), 8 directions de 12 images (debout) ou 23 (accroupi).

Source : ``<dossier>\frames\<vue>\frame_NN.png`` (448 x 448, pieds sur la même ligne que les autres images du héros ; jamais modifiée).
Sortie : ``images/salles_peintes/heros/fouille_<genre>/<direction>/search_<direction>_N.png``. Le contour clair laissé par le détourage
prend la couleur moyenne de l'étoffe ou de la peau juste à côté.

Usage : ``python outils/importer_fouille.py debout`` (dossier « fouille debout »), ou
``python outils/importer_fouille.py accroupi "C:\ia image\personnage pour donjon\<dossier>"``. Rien à changer dans le jeu : il montre le geste
« accroupi » dès que ses images existent (SallePeinte.fouiller_a).
"""
import os
import sys

import numpy as np
from PIL import Image
from scipy.ndimage import binary_erosion, distance_transform_edt, gaussian_filter

from importer_marche_furtive import VUES

RACINE = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "images", "salles_peintes", "heros")
CONTOUR = 2
NOMBRES = {"debout": 12, "accroupi": 23}


def nettoyer(image):
    a = np.asarray(image.convert("RGBA")).copy()
    plein = binary_erosion(a[..., 3] > 250, iterations=CONTOUR, structure=np.ones((3, 3)))
    ou = distance_transform_edt(~plein, return_distances=False, return_indices=True)
    poids = gaussian_filter(plein.astype(float), 1.5)
    couleur = np.stack([gaussian_filter(a[..., k] * plein.astype(float), 1.5) / np.maximum(poids, 1e-6) for k in range(3)], -1)
    couleur = np.where(poids[..., None] > 0.02, couleur, a[..., :3][ou[0], ou[1]])
    a[..., :3] = np.where(plein[..., None], a[..., :3], np.minimum(a[..., :3], couleur)).astype(np.uint8)
    return Image.fromarray(a, "RGBA")


if __name__ == "__main__":
    genre = sys.argv[1] if len(sys.argv) > 1 else "debout"
    source = sys.argv[2] if len(sys.argv) > 2 else r"C:\ia image\personnage pour donjon\fouille debout"
    for vue, direction in VUES.items():
        dossier = os.path.join(RACINE, "fouille_" + genre, direction)
        os.makedirs(dossier, exist_ok=True)
        for k in range(NOMBRES[genre]):
            nettoyer(Image.open(os.path.join(source, "frames", vue, "frame_%02d.png" % k))).save(os.path.join(dossier, "search_%s_%d.png" % (direction, k)))
    print("%d images écrites :" % (8 * NOMBRES[genre]), genre)
