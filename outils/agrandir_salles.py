"""Agrandit par IA les images des salles pour qu'elles remplissent l'écran (2026-12-28, demande de l'utilisateur).

Une salle peinte est en 3:2 et l'écran en 16:9 : l'image occupe maintenant toute la largeur (SallePeinte.cadrer), sans bandes sur les
côtés. Pour rester nette, elle est refaite depuis son image d'origine (``fond.jpeg``, 768 x 512) en 1920 x 1280 avec
l'agrandisseur des grandes salles (Swin2SR, ``importer_grandes_salles.agrandir``).

Écrit ``images/salles_peintes/<id>/fond_ecran.webp`` ; les originaux et ``fond_hd.png`` ne changent pas.
Usage : ``python outils/agrandir_salles.py [--refaire] [id ...]`` (sans id : toutes les salles qui n'en ont pas encore, ~9 s chacune).
"""
import json
import os
import sys

ICI = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ICI, "outils"))
from PIL import Image
import importer_grandes_salles as grandes

TAILLE = (1920, 1280)


def main():
    refaire = "--refaire" in sys.argv
    ids = [a for a in sys.argv[1:] if not a.startswith("--")]
    if not ids:
        ids = sorted(f[:-5] for f in os.listdir(os.path.join(ICI, "donnees", "salles_peintes")) if f.endswith(".json"))
    grandes.TAILLE_HD = TAILLE
    a_faire = []
    for i in ids:
        sortie = os.path.join(ICI, "images", "salles_peintes", i, "fond_ecran.webp")
        if refaire or not os.path.exists(sortie):
            d = json.load(open(os.path.join(ICI, "donnees", "salles_peintes", i + ".json"), encoding="utf8"))
            a_faire.append((os.path.join(ICI, d["fond"]), sortie))
    for k in range(0, len(a_faire), 10):  # par dizaines : rien n'est perdu si on arrête
        lot = a_faire[k:k + 10]
        for (_, sortie), im in zip(lot, grandes.agrandir([Image.open(f) for f, _ in lot])):
            im.save(sortie, quality=92, method=6)
        print("%d / %d" % (min(k + 10, len(a_faire)), len(a_faire)), flush=True)


if __name__ == "__main__":
    main()
