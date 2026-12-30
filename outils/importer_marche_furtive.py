r"""Importe la marche furtive du héros (images de l'utilisateur, 2026-12-30), 8 directions de 8 images, pour les passages discrets.

Source : ``C:\ia image\personnage pour donjon\marche furtive\frames\<vue>\frame_NN.png`` (448 x 448, pieds sur la même ligne que les
autres images du héros ; jamais modifiée). Sortie : ``images/salles_peintes/heros/furtif/<direction>/sneak_<direction>_N.png``.
Le contour clair laissé par le détourage (2 pixels) brillait dans le noir : ces pixels prennent la couleur de l'étoffe juste à côté.

Usage : ``python outils/importer_marche_furtive.py``, puis ``godot --headless --path . --import``.
"""
import os

import numpy as np
from PIL import Image
from scipy.ndimage import binary_erosion, distance_transform_edt

SOURCE = r"C:\ia image\personnage pour donjon\marche furtive\frames"
SORTIE = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "images", "salles_peintes", "heros", "furtif")
VUES = {"profil_droite": "right", "semi_profil_avant_droite": "down_right", "face": "down", "semi_profil_avant_gauche": "down_left",
        "profil_gauche": "left", "semi_profil_arriere_gauche": "up_left", "dos": "up", "semi_profil_arriere_droite": "up_right"}
CONTOUR = 3


def nettoyer(image):
    a = np.asarray(image.convert("RGBA")).copy()
    plein = binary_erosion(a[..., 3] > 250, iterations=CONTOUR, structure=np.ones((3, 3)))
    ou = distance_transform_edt(~plein, return_distances=False, return_indices=True)
    couleur = a[..., :3][ou[0], ou[1]]
    a[..., :3] = np.where(plein[..., None], a[..., :3], np.minimum(a[..., :3], couleur))
    return Image.fromarray(a, "RGBA")


if __name__ == "__main__":
    for vue, direction in VUES.items():
        dossier = os.path.join(SORTIE, direction)
        os.makedirs(dossier, exist_ok=True)
        for k in range(8):
            nettoyer(Image.open(os.path.join(SOURCE, vue, "frame_%02d.png" % k))).save(os.path.join(dossier, "sneak_%s_%d.png" % (direction, k)))
    print("64 images écrites dans", SORTIE)
