"""Qualité d'un décor animé, comparée aux salles de référence (les grandes salles animées, 2026-11-15).

Utilisé par ``outils/animer_salles_grok.py`` ; utilisable seul :

    python outils/qualite_animation.py <video.mp4> <image.jpeg>   # mesures et verdict
    python outils/qualite_animation.py --references               # mesures des références et bornes

Une animation est bonne quand (bornes tirées des références, BORNES) :
- elle a la taille (ou au moins les proportions) de l'image, au moins DUREE_MIN secondes, 20 à 30 images/s ;
- la caméra ne bouge pas : chaque image reste proche de l'image fixe (``ecart_image``) — le sol, les sorties et les
  piliers du jeu sont tracés sur l'image fixe ;
- ce qui bouge reste localisé (``mouvement`` : part des pixels qui bougent) et éparpillé en petits morceaux
  (``morceaux`` : particules, flammes), sans que l'image entière clignote (``scintillement``) ;
- les flammes de l'image bougent (``flammes`` : part des pixels de flamme qui bougent, si l'image en a) ;
- la boucle ne saute pas (``boucle`` : dernière image → première, comparé au pas normal entre deux images) ;
- elle reste aussi nette que l'image (``nettete``).
"""
import json
import os
import sys

import numpy as np
from PIL import Image, ImageFilter

ICI = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
REFERENCES = os.path.join(r"C:\ia image\Salle de donjon\grande salle")
# Références : vidéo → image fixe (mêmes que outils/importer_grandes_salles.py, VIDEOS)
PAIRES_REFERENCE = [
    ("01/salle1_v2_anim_20s.mp4", "01/mvpzn13rvox5oe.jpeg"),
    ("02/salle2_v3_anim_x3.mp4", "02/mvpzna9qyhcstt.jpeg"),
    ("03/salle3_anim_x3.mp4", "03/mvpznle0yyh3c8.jpeg"),
    ("04/salle4_anim_x3.mp4", "04/mvpzj1tzcelz6b.jpeg"),
    ("05/salle5_v2_anim_x3.mp4", "05/mvpzmlomrcj3r6.jpeg"),
]
CACHE_REFERENCES = os.path.join(ICI, "outils", "references_animation.json")

DUREE_MIN = 15.0
IPS = (20.0, 30.0)
ECHANTILLONS_PAR_SECONDE = 4
SEUIL_BOUGE = 6.0       # écart-type de luminance (0-255) au-delà duquel un pixel « bouge »
SEUIL_MORCEAU = 12.0    # pour compter les morceaux en mouvement (particules, flammes)
SAUT_BOUCLE_VISIBLE = 0.8  # écart moyen (0-255) fin → début en dessous duquel le raccord ne se voit pas


def _gris(a):
    """Luminance float32, légèrement floutée (ignore le bruit de compression)."""
    im = Image.fromarray(a).convert("L").filter(ImageFilter.GaussianBlur(1.5))
    return np.asarray(im, dtype=np.float32)


def _nettete(gris):
    """Variance du laplacien (plus c'est haut, plus c'est net)."""
    lap = gris[1:-1, 1:-1] * 4 - gris[:-2, 1:-1] - gris[2:, 1:-1] - gris[1:-1, :-2] - gris[1:-1, 2:]
    return float(lap.var())


def masque_flammes(image_rgb):
    """Pixels de flamme de l'image fixe : clairs et chauds (torches, braseros, bougies), un peu élargis."""
    a = image_rgb.astype(np.int32)
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    chaud = (r > 215) & (g > 130) & (b < r * 0.75) & (r > g * 1.05)  # cœur clair et orangé (pas un tapis rouge)
    from scipy import ndimage
    etiquettes, n = ndimage.label(chaud)
    if n == 0:
        return chaud
    index = range(1, n + 1)
    tailles = ndimage.sum(chaud, etiquettes, index)
    # Une flamme a un cœur presque blanc et reste petite et compacte (un tapis au soleil est long et sans cœur blanc)
    coeur = (r > 245) & (g > 190)
    avec_coeur = ndimage.maximum(coeur, etiquettes, index) > 0
    cadres = ndimage.find_objects(etiquettes)
    compacte = np.array([c is not None and c[1].stop - c[1].start <= 40 and c[0].stop - c[0].start <= 60 for c in cadres])
    garde = np.isin(etiquettes, 1 + np.nonzero((tailles >= 6) & avec_coeur & compacte)[0])
    return ndimage.binary_dilation(garde, iterations=4)


def mesurer(video, image):
    """Mesures d'une animation ``video`` par rapport à son image fixe ``image`` (chemins)."""
    import imageio_ffmpeg
    from scipy import ndimage
    fixe = Image.open(image).convert("RGB")
    taille = fixe.size
    fixe_rgb = np.asarray(fixe)
    fixe_gris = _gris(fixe_rgb)
    lecteur = imageio_ffmpeg.read_frames(video)
    meta = lecteur.__next__()
    l, h = meta["size"]
    ips = float(meta.get("fps") or 0)
    pas = max(1, round(ips / ECHANTILLONS_PAR_SECONDE)) if ips else 6
    echantillons, moyennes, pas_normaux = [], [], []
    premiere = derniere = precedente = None
    n = 0
    for brut in lecteur:
        a = np.frombuffer(brut, dtype=np.uint8).reshape(h, l, 3)
        if (l, h) != taille:
            a = np.asarray(Image.fromarray(a).resize(taille, Image.LANCZOS))
        if n % pas == 0 or premiere is None:
            g = _gris(a)
            echantillons.append(g)
            moyennes.append(float(g.mean()))
            if premiere is None:
                premiere = g
        if n % 50 == 1 and precedente is not None:  # pas normal entre deux images qui se suivent
            pas_normaux.append(float(np.abs(_gris(a) - _gris(precedente)).mean()))
        precedente = a
        n += 1
    derniere = _gris(precedente)
    duree = n / ips if ips else 0.0
    pile = np.stack(echantillons)
    ecart_type = pile.std(0)
    bouge = ecart_type > SEUIL_BOUGE
    etiquettes, morceaux = ndimage.label(ecart_type > SEUIL_MORCEAU)
    flammes = masque_flammes(fixe_rgb)
    pas_normal = float(np.median(pas_normaux)) if pas_normaux else 0.0
    milieu = pile[len(pile) // 2]
    return {
        "largeur": l, "hauteur": h, "ips": round(ips, 2), "duree": round(duree, 2), "images": n,
        "meme_proportions": abs(l / h - taille[0] / taille[1]) < 0.01,
        "ecart_image": round(max(float(np.abs(g - fixe_gris).mean()) for g in echantillons), 2),
        "mouvement": round(float(bouge.mean()) * 100, 2),
        "morceaux": int(morceaux),
        "scintillement": round(float(np.std(moyennes)), 2),
        "pixels_flamme": int(flammes.sum()),
        "flammes": round(float(bouge[flammes].mean()) * 100, 1) if flammes.sum() >= 40 else None,
        "boucle": round(float(np.abs(derniere - premiere).mean()) / max(pas_normal, 0.05), 2),
        "saut_boucle": round(float(np.abs(derniere - premiere).mean()), 2),
        "nettete": round(_nettete(milieu) / max(_nettete(fixe_gris), 1e-6), 3),
    }


def references(recalculer=False):
    """Mesures des cinq références (gardées dans CACHE_REFERENCES)."""
    if not recalculer and os.path.isfile(CACHE_REFERENCES):
        with open(CACHE_REFERENCES, encoding="utf8") as f:
            return json.load(f)
    r = {}
    for video, image in PAIRES_REFERENCE:
        r[video] = mesurer(os.path.join(REFERENCES, video), os.path.join(REFERENCES, image))
    with open(CACHE_REFERENCES, "w", encoding="utf8") as f:
        json.dump(r, f, ensure_ascii=False, indent=1)
    return r


def bornes(refs=None):
    """Bornes d'une bonne animation, tirées des références (avec de la marge)."""
    refs = refs or references()
    v = lambda cle: [m[cle] for m in refs.values() if m.get(cle) is not None]
    return {
        "ecart_image_max": max(4.0, max(v("ecart_image")) * 2.5),
        "mouvement_min": min(v("mouvement")) * 0.4,
        "mouvement_max": max(v("mouvement")) * 2.0,
        "morceaux_min": int(min(v("morceaux")) * 0.3),
        "scintillement_max": max(v("scintillement")) * 2.0 + 0.5,
        "flammes_min": min(v("flammes")) * 0.5 if v("flammes") else 10.0,
        "boucle_max": max(4.0, max(v("boucle")) * 1.5),
        "nettete_min": min(v("nettete")) * 0.8,
    }


def juger(m, b=None, taille_min=None):
    """Raisons du refus (en clair, pour Grok), liste vide si l'animation est bonne. ``taille_min`` : (largeur,
    hauteur) en dessous de laquelle la vidéo est refusée (None : pas de minimum)."""
    b = b or bornes()
    raisons = []
    if not m["meme_proportions"]:
        raisons.append("la vidéo fait %d × %d : elle doit garder exactement le cadrage et les proportions de l'image "
                       "(3 × 2)" % (m["largeur"], m["hauteur"]))
    elif taille_min and (m["largeur"] < taille_min[0] or m["hauteur"] < taille_min[1]):
        raisons.append("la vidéo fait %d × %d : il la faut en %d × %d, la taille de l'image donnée"
                       % (m["largeur"], m["hauteur"], taille_min[0], taille_min[1]))
    if m["duree"] < DUREE_MIN:
        raisons.append("elle dure %.1f s : il faut au moins %d s" % (m["duree"], DUREE_MIN))
    if not IPS[0] <= m["ips"] <= IPS[1]:
        raisons.append("elle est à %.1f images/s : il faut 24 images/s" % m["ips"])
    if m["ecart_image"] > b["ecart_image_max"]:
        raisons.append("l'image s'éloigne trop de l'image fixe (écart %.1f, maximum %.1f) : la caméra bouge, zoome "
                       "ou le décor change ; la caméra doit rester parfaitement fixe et le décor identique"
                       % (m["ecart_image"], b["ecart_image_max"]))
    if m["mouvement"] < b["mouvement_min"]:
        raisons.append("presque rien ne bouge (%.1f %% des pixels, il en faut au moins %.1f %%) : animer les flammes "
                       "et ajouter des particules qui flottent" % (m["mouvement"], b["mouvement_min"]))
    if m["mouvement"] > b["mouvement_max"]:
        raisons.append("trop de choses bougent (%.1f %% des pixels, maximum %.1f %%) : n'animer que les flammes et "
                       "les particules, le reste du décor doit rester immobile" % (m["mouvement"], b["mouvement_max"]))
    if m["morceaux"] < b["morceaux_min"]:
        raisons.append("le mouvement n'est pas éparpillé (%d zones, il en faut au moins %d) : il manque des "
                       "particules (poussière, braises) un peu partout dans l'air" % (m["morceaux"], b["morceaux_min"]))
    if m["scintillement"] > b["scintillement_max"]:
        raisons.append("toute l'image clignote ou change de luminosité (%.1f, maximum %.1f) : seule la lumière des "
                       "flammes peut vaciller, localement" % (m["scintillement"], b["scintillement_max"]))
    if m["flammes"] is not None and m["flammes"] < b["flammes_min"]:
        raisons.append("les flammes de l'image ne bougent presque pas (%.0f %% de leurs pixels, il en faut au moins "
                       "%.0f %%) : elles doivent danser" % (m["flammes"], b["flammes_min"]))
    if m["boucle"] > b["boucle_max"] and m.get("saut_boucle", 99) > SAUT_BOUCLE_VISIBLE:
        raisons.append("la boucle saute (fin → début %.1f fois plus que d'une image à l'autre, maximum %.1f) : la "
                       "dernière image doit raccorder avec la première" % (m["boucle"], b["boucle_max"]))
    if m["nettete"] < b["nettete_min"]:
        raisons.append("la vidéo est plus floue que l'image (netteté %.2f, minimum %.2f) : garder tous les détails"
                       % (m["nettete"], b["nettete_min"]))
    return raisons


def planche(video, image, sortie, m=None):
    """Planche de contrôle : image fixe | image du milieu de la vidéo | carte de ce qui bouge (rouge : flammes)."""
    import imageio_ffmpeg
    fixe = Image.open(image).convert("RGB")
    taille = fixe.size
    images = []
    lecteur = imageio_ffmpeg.read_frames(video)
    meta = lecteur.__next__()
    l, h = meta["size"]
    for k, brut in enumerate(lecteur):
        if k % 6 == 0:
            images.append(np.asarray(Image.fromarray(np.frombuffer(brut, dtype=np.uint8).reshape(h, l, 3)).resize(taille)))
    pile = np.stack([_gris(a) for a in images])
    carte = np.clip(pile.std(0) * 8, 0, 255).astype(np.uint8)
    carte_rgb = np.stack([carte] * 3, -1)
    carte_rgb[masque_flammes(np.asarray(fixe)), 0] = 255
    pl = Image.new("RGB", (taille[0] * 3, taille[1]))
    pl.paste(fixe, (0, 0))
    pl.paste(Image.fromarray(images[len(images) // 2]), (taille[0], 0))
    pl.paste(Image.fromarray(carte_rgb), (taille[0] * 2, 0))
    pl.save(sortie)


if __name__ == "__main__":
    if sys.argv[1:] == ["--references"]:
        refs = references(recalculer=True)
        for k, m in refs.items():
            print(k, m)
        print("bornes :", bornes(refs))
    elif len(sys.argv) == 3:
        m = mesurer(sys.argv[1], sys.argv[2])
        print(m)
        r = juger(m)
        print("BONNE" if not r else "REFUSÉE :\n- " + "\n- ".join(r))
    else:
        print(__doc__)
