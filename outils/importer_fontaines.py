"""Importe la salle de soins « fontaine de vie » (image de l'utilisateur, 2026-12-30). Des trois images du dossier, il n'a gardé que la troisième.

Source : ``C:\\ia image\\Salle de donjon\\fontaine de vie\\*.jpeg`` (triées par nom ; la troisième → fontaine3 ; jamais modifiées).
Elle ne sert que dans les salles de soins (``PlanSalles.PREFIXE_FONTAINE``). Une salle de soins est un cul-de-sac dont la voisine peut
être de n'importe quel côté : les passages du fond, de gauche et de droite sont des sorties potentielles (mur invisible sans salle derrière).
Sol, obstacles et premier plan relevés à la main par Claude sur les images ; les retouches de l'éditeur de zones passent devant.

Usage : ``python outils/importer_fontaines.py``, puis ``mesurer_perspective.py --appliquer fontaine3`` et
``agrandir_salles.py fontaine3``, puis ``ternir_fontaines.py``.
"""
import glob
import json
import os
import shutil

from detourer_sols import avec_perspective, detourage
from importer_couloirs_livres import DONNEES, IMAGES, donnees

SOURCE = r"C:\ia image\Salle de donjon\fontaine de vie"
SALLES = {
    3: {
        "portes": [("devant", 206, 246, 362), ("gauche", 136, 186, 382), ("droite", 566, 628, 380)],
        "marche": [[[0, 511], [0, 446], [40, 430], [100, 425], [160, 408], [128, 388], [130, 368], [200, 354], [240, 345], [520, 345], [570, 356], [632, 370],
                    [634, 412], [690, 444], [767, 454], [767, 511]]],
        "obstacles": [[[206, 380], [236, 345], [532, 345], [553, 384], [532, 406], [380, 420], [236, 408]]],
        "premier_plan": [[[238, 352], [298, 340], [300, 328], [352, 326], [360, 300], [332, 292], [332, 276], [412, 276], [410, 294], [384, 302], [390, 326], [452, 328],
                          [452, 340], [530, 350], [530, 378], [553, 384], [532, 406], [380, 420], [236, 408], [206, 384], [238, 376]]],
    },
}


def main():
    fichiers = sorted(glob.glob(os.path.join(SOURCE, "*.jpeg")))
    for k in SALLES:
        f = fichiers[k - 1]
        ident = "fontaine%d" % k
        os.makedirs(os.path.join(IMAGES, ident), exist_ok=True)
        shutil.copyfile(f, os.path.join(IMAGES, ident, "fond.jpeg"))
        d = donnees(ident, SALLES[k]["portes"], f)
        del d["fond_hd"]
        d.update({c: SALLES[k][c] for c in ("marche", "obstacles", "premier_plan")}, source="fontaine de vie/" + os.path.basename(f))
        d.update(detourage(ident))
        avec_perspective(ident, d)
        with open(os.path.join(DONNEES, ident + ".json"), "w", encoding="utf8") as fj:
            json.dump(d, fj, ensure_ascii=False, indent=1)
    print("Fontaines importées :", len(SALLES))


if __name__ == "__main__":
    main()
