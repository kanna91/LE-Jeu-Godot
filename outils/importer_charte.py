"""Salles de la charte d'images (prisons v2, 2026-12-15) → banc d'essai jouable ``tests/essai_charte.tscn``.

Chaque image de la charte a été générée à partir d'un plan en volumes connu au centimètre
(``C:\\IA\\pont-blender\\charte_images\\fiches\\pv*.json``) vu par une caméra connue (plan large / moyen / serré).
Tout ce que le moteur demande se calcule donc sur ce plan, sans détourage :
- « marche » : le sol (y compris derrière les piliers), moins les emprises des objets, les trous et les murs ;
- « obstacles » : les îlots non praticables au milieu du sol ;
- masque de premier plan (``masque.png`` + ``piliers.json``) : chaque objet posé, au pixel près, avec la ligne de
  l'image de son pied (le héros passe derrière quand ses pieds sont plus haut) ;
- perspective : taille exacte d'un héros de 1,80 m à chaque ligne ;
- sorties : les portes de la fiche, reliées aux salles voisines selon les schémas des prisons.
L'image générée ne suit pas toujours le plan au mètre près (le banc sert justement à le voir : F1).

Usage : ``python outils/importer_charte.py`` (toutes les salles)  ou  ``... pv1_1_nef`` ;
contrôle : ``C:\\IA\\pont-blender\\essai_charte_godot\\<id>.png``.
Sorties : ``donnees/essai_charte/<id>_v<n>.json`` (une par variante), ``donnees/essai_charte/index.json``,
``images/essai_charte/<id>/`` (fond.jpeg 768×512, fond_hd.png = image générée, masque.png, piliers.json).
Ces salles ne sont PAS dans ``donnees/salles_peintes`` : le jeu ne les tire jamais dans un étage.
"""
import glob
import json
import math
import os
import re
import shutil
import sys

import cv2
import numpy as np
from PIL import Image, ImageDraw

CHARTE = r"C:\IA\pont-blender\charte_images"
sys.path.insert(0, CHARTE)
import composer  # noqa: E402
import salle  # noqa: E402

ICI = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DONNEES = os.path.join(ICI, "donnees", "essai_charte")
IMAGES = os.path.join(ICI, "images", "essai_charte")
CONTROLE = r"C:\IA\pont-blender\essai_charte_godot"
W, H = salle.W, salle.H          # 1152 × 768 : images générées
L, HJ = 768, 512                 # pixels du jeu
K = L / W                        # 2/3
HEROS = 1.8
CORPS = (0.15, 1.7)              # tranche de hauteur où un objet gêne le passage (m)
RES = 0.1                        # maille du plan vu de dessus (m)
X0, X1, Y0, Y1 = -60.0, 60.0, -6.0, 90.0
NOMS_PRISONS = ["Prison A — La Geôle des Pénitents", "Prison B — Le Bagne", "Prison C — Les Oubliettes",
                "Prison D — Les Cages"]
# Copie de prisons_v2.SCHEMAS (liens entre numéros de salles, salle du réveil, salles vers les cryptes)
SCHEMAS = [
    dict(liens=[(1, 2), (1, 3), (1, 4)], reveil=3, cryptes=[4]),
    dict(liens=[(1, 2), (1, 3), (3, 4), (1, 5)], reveil=4, cryptes=[5]),
    dict(liens=[(1, 2), (2, 3), (1, 4), (1, 5)], reveil=3, cryptes=[5]),
    dict(liens=[(1, 2), (1, 3), (2, 4), (1, 5), (5, 6), (5, 7)], reveil=6, cryptes=[7]),
]
# Salles vues de l'intérieur d'une cage (le sol visible est dehors, le héros serait derrière la caméra) : on regarde,
# on ne marche pas ; Entrée prend la porte.
VUES_SEULES = {"pv4_6_cage_basse"}
PLANS = {1: "plan large", 2: "plan moyen", 3: "plan serré"}
# 26 couleurs du masque, écartées de 0,5 au moins (tolérance du moteur : 0,3)
COULEURS = [(r, g, b) for r in (0, 128, 255) for g in (0, 128, 255) for b in (0, 128, 255) if (r, g, b) != (0, 0, 0)]


def boites_par_element(fiche):
    """Boîtes du composer + pour chacune l'élément de la fiche d'où elle vient (-1 : sol)."""
    boites = composer.elements(fiche)
    n_sol = len(composer.sol(fiche.get("trous", [])))
    source = [-1] * n_sol
    for i, e in enumerate(fiche["elements"]):
        n = len(composer.elements({"elements": [e], "trous": []})) - 1
        source += [i] * n
    assert len(source) == len(boites), (len(source), len(boites))
    return boites, source, n_sol


def grille_praticable(boites, n_sol):
    """Plan vu de dessus : True là où un héros peut se tenir (sol à 0, rien dans la tranche du corps)."""
    nx, ny = int((X1 - X0) / RES), int((Y1 - Y0) / RES)
    sol = np.zeros((ny, nx), bool)
    gene = np.zeros((ny, nx), bool)

    def cases(b):
        i0 = max(0, int(math.floor((b[0] - X0) / RES))); i1 = min(nx, int(math.ceil((b[1] - X0) / RES)))
        j0 = max(0, int(math.floor((b[2] - Y0) / RES))); j1 = min(ny, int(math.ceil((b[3] - Y0) / RES)))
        return slice(j0, j1), slice(i0, i1)

    for k, b in enumerate(boites):
        if k < n_sol:
            if abs(b[5]) < 1e-6:
                sol[cases(b)] = True
        elif b[4] < CORPS[1] and b[5] > CORPS[0]:
            gene[cases(b)] = True
    return sol & ~gene


def traiter(chemin_fiche, prison, numero, voisins):
    fiche = json.load(open(chemin_fiche, encoding="utf-8"))
    ident = fiche["id"]
    plan = fiche["plan"]
    s, f, yh = salle.camera(plan)
    hc = s["hc"]
    boites, source, n_sol = boites_par_element(fiche)
    t, genre, index, (dx, dz, o) = salle.photographier([b[:7] for b in boites], plan, avec_index=True)
    praticable = grille_praticable(boites, n_sol)

    # --- Sol vu par la caméra : point du sol (plan z = 0) sous chaque pixel, praticable et pas caché par un mur
    with np.errstate(divide="ignore", invalid="ignore"):
        tsol = np.where(dz < -1e-6, hc / -dz, np.inf)
    xs, ys = dx * tsol, tsol
    ok = np.isfinite(tsol) & (ys < Y1 - 1) & (xs > X0 + 1) & (xs < X1 - 1)
    gi = np.clip(np.nan_to_num((xs - X0) / RES), 0, praticable.shape[1] - 1).astype(int)
    gj = np.clip(np.nan_to_num((ys - Y0) / RES), 0, praticable.shape[0] - 1).astype(int)
    sur_sol = ok & praticable[gj, gi]
    # Ce que l'on voit à ce pixel : le sol lui-même, ou un objet qui le cache (premier plan) ; pas un mur
    objet = np.zeros(len(boites), bool)
    devant = []  # boîtes qui peuvent passer devant le héros
    # Murs, voûte et encadrements de portes ne passent jamais devant le héros (il les longe, il ne passe pas derrière)
    portes = {so["nom"] for so in fiche.get("sorties", [])}
    exclus = {i for i, e in enumerate(fiche["elements"]) if e.get("groupe") in {"Murs", "Voûte"} | portes}
    for k, b in enumerate(boites):
        if k < n_sol or source[k] in exclus:
            continue
        prof, larg = b[3] - b[2], b[1] - b[0]
        if prof <= 4.0 and larg <= 8.0 and b[3] > 0.3:
            objet[k] = True
    vu = index >= 0
    idx = np.maximum(index, 0)
    sol_visible = t >= tsol * 0.985
    cache_par_objet = vu & objet[idx]
    masque_sol = sur_sol & (sol_visible | cache_par_objet)

    # --- Passage aux pixels du jeu (768 × 512), composante reliée au bas de l'image
    m = cv2.resize(masque_sol.astype(np.uint8) * 255, (L, HJ), interpolation=cv2.INTER_AREA) > 127
    m = cv2.morphologyEx(m.astype(np.uint8), cv2.MORPH_OPEN, np.ones((3, 3), np.uint8)).astype(bool)
    n, etiq, stats, _ = cv2.connectedComponentsWithStats(m.astype(np.uint8), 8)
    bas = [e for e in range(1, n) if (etiq[HJ - 3:, :] == e).any()]
    principale = max(bas or range(1, n), key=lambda e: stats[e, cv2.CC_STAT_AREA])
    m = etiq == principale

    def monde_vers_jeu(x, y, z=0.0):
        u = W / 2 + f * x / y - 0.5
        v = yh - f * (z - hc) / y - 0.5
        return u * K, v * K

    def jeu_vers_monde(u, v):
        U, V = (u + 0.5) / K, (v + 0.5) / K
        ddz = -(V + 0.5 - yh) / f
        if ddz >= -1e-6:
            return None
        tt = hc / -ddz
        return (U + 0.5 - W / 2) / f * tt, tt

    # --- Sorties : zone de 1 m de rayon au sol devant chaque porte, sur la partie praticable la plus proche
    ys_m, xs_m = np.nonzero(m)
    sorties, noms, dirs, types, destinations = [], [], [], [], []
    depart = None
    for so in fiche.get("sorties", []):
        nom = so["nom"]
        if so["y"] < 0:
            poly = [[0, 499], [767, 499], [767, 517], [0, 517]]
            direction = "bas"
        else:
            yv = max(so["y"], 0.8)
            u, v = monde_vers_jeu(so["x"], yv)
            u, v = min(max(u, -200), L + 200), min(max(v, -200), HJ + 200)
            # point praticable le plus proche (dans l'image), mesuré en mètres au sol
            cand = np.argmin((xs_m - u) ** 2 + ((ys_m - v) * 2.0) ** 2)
            cu, cv = xs_m[cand], ys_m[cand]
            p = jeu_vers_monde(cu, cv)
            poly = []
            for a in np.linspace(0, 2 * math.pi, 14, endpoint=False):
                q = monde_vers_jeu(p[0] + 1.0 * math.cos(a), max(p[1] + 1.0 * math.sin(a), 0.6))
                poly.append([round(float(q[0]), 1), round(float(min(q[1], 517)), 1)])
            direction = "gauche" if so["x"] < -3 and cu < L * 0.3 else "droite" if so["x"] > 3 and cu > L * 0.7 else "devant"
        sorties.append(poly)
        noms.append(nom)
        dirs.append(direction)
        types.append("porte")
        destinations.append(voisins.get(nom))

    # --- Départ : au bas, au plus près du milieu, avec la place du héros (sondes du moteur : ±0,1 de sa taille)
    def taille(v):
        q = jeu_vers_monde(L / 2, v)
        return f * HEROS / q[1] * K if q else 0.0
    for v in range(HJ - 12, HJ // 2, -3):
        r = int(math.ceil(taille(v) * 0.13)) + 1
        haut = max(0, v - int(r * 0.4) - 1)
        lig = [x for x in range(r, L - r) if m[v, x - r:x + r + 1].all() and m[haut, x]]
        if lig:
            depart = [int(min(lig, key=lambda x: abs(x - L // 2))), v]
            break

    # --- Contours : sol (niveau 0) et trous dedans (obstacles)
    contours, hier = cv2.findContours(m.astype(np.uint8), cv2.RETR_CCOMP, cv2.CHAIN_APPROX_SIMPLE)
    marche, obstacles = [], []
    for c, h in zip(contours, hier[0]):
        c = cv2.approxPolyDP(c, 1.2, True)[:, 0, :]
        if len(c) < 3 or cv2.contourArea(c) < 12:
            continue
        pts = [[int(x), int(y)] for x, y in c]
        # le sol touche le bas de l'image : le prolonger sous le bord (sortie « retour »)
        pts = [[x, 520 if y >= HJ - 2 else y] for x, y in pts]
        (obstacles if h[3] >= 0 else marche).append(pts)

    # --- Masque de premier plan : chaque objet vu, couleur = ligne de son pied
    bases = {}
    for k in np.unique(index[vu & objet[idx]]):
        b = boites[k]
        y0 = max(b[2], 0.35)
        v = monde_vers_jeu((b[0] + b[1]) / 2, y0)[1]
        bases[int(k)] = min(v, HJ + 40)
    # regroupe par lignes proches jusqu'à 26 couleurs
    groupes = sorted({round(v / 3) * 3 for v in bases.values()})
    while len(groupes) > len(COULEURS):
        ecarts = [groupes[i + 1] - groupes[i] for i in range(len(groupes) - 1)]
        i = int(np.argmin(ecarts))
        groupes[i:i + 2] = [groupes[i + 1]]
    def groupe_de(v):
        return min(range(len(groupes)), key=lambda g: abs(groupes[g] - v))
    masque = np.zeros((H, W, 4), np.uint8)
    piliers = []
    for g, base in enumerate(groupes):
        piliers.append({"couleur": "#%02X%02X%02X" % COULEURS[g], "pilier": f"objets_{g}",
                        "base": {"x": L // 2, "y": round(float(base), 1)}})
    for k, v in bases.items():
        g = groupe_de(v)
        pix = vu & (index == k)
        masque[pix, :3] = COULEURS[g]
        masque[pix, 3] = 255

    # --- Perspective exacte
    y_h = yh * K
    table = []
    for v in list(range(int(y_h) + 4, HJ, 6)) + [HJ - 1]:
        p = jeu_vers_monde(0, v)
        if p is None:
            continue
        table.append([v, round(f * HEROS / p[1] * K, 1)])

    # --- Fichiers
    dossier_img = os.path.join(IMAGES, ident)
    os.makedirs(dossier_img, exist_ok=True)
    Image.fromarray(masque, "RGBA").save(os.path.join(dossier_img, "masque.png"))
    json.dump(piliers, open(os.path.join(dossier_img, "piliers.json"), "w", encoding="utf8"), ensure_ascii=False, indent=1)
    variantes = sorted(glob.glob(os.path.join(CHARTE, "generation", ident, "combo05_g*.png")))
    base = {
        "perspective": {"y_horizon": round(y_h, 1), "hauteur_par_pixel": 1.0, "vitesse": 1.8,
                        "compression_profondeur": 0.6, "table_hauteur": table},
        "depart": depart, "marche": marche, "obstacles": obstacles, "premier_plan": [],
        "sorties": sorties, "noms_sorties": noms, "directions_sorties": dirs, "types_sorties": types,
        "masque_piliers": f"images/essai_charte/{ident}/masque.png",
        "piliers": f"images/essai_charte/{ident}/piliers.json",
        "ips": 24, "source": f"charte_images/fiches/{ident}.json",
        "charte": {"id": ident, "nom": fiche.get("nom", ident), "prison": NOMS_PRISONS[prison], "numero": numero,
                   "plan": PLANS.get(plan, str(plan)), "recit": fiche.get("recit", ""), "destinations": destinations,
                   "vue_seule": ident in VUES_SEULES},
    }
    fichiers = []
    for n_var, chemin_img in enumerate(variantes, 1):
        im = Image.open(chemin_img).convert("RGB")
        im.save(os.path.join(dossier_img, f"fond_hd_v{n_var}.png"))
        im.resize((L, HJ), Image.LANCZOS).save(os.path.join(dossier_img, f"fond_v{n_var}.jpeg"), quality=92)
        d = dict(base)
        d["fond"] = f"images/essai_charte/{ident}/fond_v{n_var}.jpeg"
        d["fond_hd"] = f"images/essai_charte/{ident}/fond_hd_v{n_var}.png"
        nom = f"{ident}_v{n_var}"
        json.dump(d, open(os.path.join(DONNEES, nom + ".json"), "w", encoding="utf8"), ensure_ascii=False)
        fichiers.append(nom)
    controle(ident, variantes[0], marche, obstacles, sorties, noms, destinations, masque, table, depart)
    return fichiers, base["charte"]


def controle(ident, chemin_img, marche, obstacles, sorties, noms, destinations, masque, table, depart):
    im = Image.open(chemin_img).convert("RGBA").resize((L, HJ), Image.LANCZOS)
    cal = Image.new("RGBA", (L, HJ))
    dr = ImageDraw.Draw(cal)
    mq = Image.fromarray(masque, "RGBA").resize((L, HJ), Image.NEAREST)
    a = np.array(mq)
    a[..., 3] = (a[..., 3] > 0) * 90
    cal = Image.alpha_composite(cal, Image.fromarray(a, "RGBA"))
    dr = ImageDraw.Draw(cal)
    for p in marche:
        dr.polygon([tuple(q) for q in p], fill=(0, 255, 0, 60), outline=(0, 255, 0, 255))
    for p in obstacles:
        dr.polygon([tuple(q) for q in p], fill=(255, 0, 0, 90), outline=(255, 0, 0, 255))
    for p, nom, dest in zip(sorties, noms, destinations):
        dr.polygon([tuple(q) for q in p], fill=(255, 230, 0, 110), outline=(255, 230, 0, 255))
        c = np.mean(np.array(p), 0)
        dr.text((c[0] - 30, min(c[1], 490) - 12), f"{nom[:28]} -> {dest or '—'}", fill=(255, 255, 255, 255))
    # héros de 1,80 m à quelques lignes
    tab = dict((v, h) for v, h in table)
    for v, h in table[:: max(1, len(table) // 5)]:
        dr.line([(40, v), (40, v - h)], fill=(255, 60, 255, 255), width=3)
    if depart:
        dr.ellipse([depart[0] - 5, depart[1] - 5, depart[0] + 5, depart[1] + 5], outline=(255, 255, 255, 255), width=2)
    Image.alpha_composite(im, cal).convert("RGB").save(os.path.join(CONTROLE, ident + ".png"))


# Portes de chaque salle → salle voisine (d'après les schémas des prisons, prisons_v2.SCHEMAS) ; « cryptes » : passage
# vers le niveau des cryptes (pas dans le banc) ; absente : porte condamnée ou retour vers l'étage.
PORTES = {
    "pv1_1_nef": {"Porte du greffe (gauche)": "pv1_2_greffe", "Couloir des cellules (droite)": "pv1_3_reveil",
                  "Porte des repentis (fond gauche)": "pv1_4_repentis"},
    "pv1_2_greffe": {"Porte vers la nef (gauche)": "pv1_1_nef", "Entrée par le bas (depuis la nef)": "pv1_1_nef"},
    "pv1_3_reveil": {"Grille entrouverte (droite)": "pv1_1_nef", "Grille vers la nef": "pv1_1_nef"},
    "pv1_4_repentis": {"Entrée par le bas (depuis la nef)": "pv1_1_nef", "Escalier vers les cryptes": "cryptes"},
    "pv2_1_treuil": {"Porte de la forge (gauche)": "pv2_2_forge", "Porte du dortoir (droite, en haut)": "pv2_3_dortoir",
                     "Galerie de la mine (fond gauche)": "pv2_5_mine"},
    "pv2_2_forge": {"Porte vers le carreau (fond droite)": "pv2_1_treuil",
                    "Entrée par le bas (depuis le carreau)": "pv2_1_treuil"},
    "pv2_3_dortoir": {"Porte basse du cachot (fond droite)": "pv2_4_cachot",
                      "Entrée par le bas (depuis l'escalier du carreau)": "pv2_1_treuil"},
    "pv2_4_cachot": {"Porte derrière (vers le dortoir)": "pv2_3_dortoir"},
    "pv2_5_mine": {"Escalier vers les cryptes (fond gauche)": "cryptes",
                   "Entrée par le bas (depuis le carreau)": "pv2_1_treuil"},
    "pv3_1_sceaux": {"Porte des archives (coursive gauche)": "pv3_2_archives", "Porte du cabinet (gauche)": "pv3_4_cabinet",
                     "Porte du puits des morts (droite)": "pv3_5_puits"},
    "pv3_2_archives": {"Porte de la coursive (gauche, en haut)": "pv3_1_sceaux",
                       "Couvercle vers la basse-fosse": "pv3_3_basse_fosse", "Entrée par le bas": "pv3_1_sceaux"},
    "pv3_3_basse_fosse": {"Trappe (on remonte par la corde et l'échelle)": "pv3_2_archives"},
    "pv3_4_cabinet": {"Porte vers les Sceaux (fond gauche)": "pv3_1_sceaux",
                      "Entrée par le bas (depuis les Sceaux)": "pv3_1_sceaux"},
    "pv3_5_puits": {"Entrée par le bas": "pv3_1_sceaux", "Escalier vers les cryptes": "cryptes",
                    "Monte-charge vers les cryptes": "cryptes"},
    "pv4_1_cages": {"Porte du corps de garde (gauche)": "pv4_2_garde", "Porte du greffe (droite)": "pv4_3_greffe",
                    "Herse de la passerelle (fond droite)": "pv4_5_passerelle"},
    "pv4_2_garde": {"Porte de la salle d'armes (droite)": "pv4_4_armes",
                    "Entrée par le bas (depuis la salle des cages)": "pv4_1_cages"},
    "pv4_3_greffe": {"Porte vers la salle des cages (fond gauche)": "pv4_1_cages",
                     "Entrée par le bas (depuis la salle des cages)": "pv4_1_cages"},
    "pv4_4_armes": {"Entrée par le bas (depuis les niches)": "pv4_2_garde"},
    "pv4_5_passerelle": {"Arche du pont des cryptes (fond droite)": "pv4_7_pont",
                         "Entrée (depuis la salle des cages)": "pv4_1_cages", "Cage basse": "pv4_6_cage_basse"},
    "pv4_6_cage_basse": {"Porte de la cage (on l'ouvre de l'intérieur)": "pv4_5_passerelle"},
    "pv4_7_pont": {"Porte des cryptes (fond gauche)": "cryptes", "Entrée par le bas (depuis la passerelle)": "pv4_5_passerelle",
                   "Porte des cryptes": "cryptes"},
}


def main():
    os.makedirs(DONNEES, exist_ok=True)
    os.makedirs(CONTROLE, exist_ok=True)
    os.makedirs(IMAGES, exist_ok=True)
    gd = os.path.join(IMAGES, ".gdignore")
    if not os.path.exists(gd):
        open(gd, "w").close()
    choix = [a for a in sys.argv[1:] if not a.startswith("--")]
    index = {"prisons": []}
    for p in range(4):
        chemins = sorted(glob.glob(os.path.join(CHARTE, "fiches", f"pv{p + 1}_*.json")))
        fiches = {int(os.path.basename(c).split("_")[1]): json.load(open(c, encoding="utf-8")) for c in chemins}
        reveil = fiches[SCHEMAS[p]["reveil"]]["id"]
        salles = []
        for n in sorted(fiches):
            c = os.path.join(CHARTE, "fiches", fiches[n]["id"] + ".json")
            ident = fiches[n]["id"]
            if choix and ident not in choix:
                variantes = sorted(os.path.basename(x)[:-5] for x in glob.glob(os.path.join(DONNEES, ident + "_v*.json")))
                salles.append({"id": ident, "nom": fiches[n]["nom"], "variantes": variantes})
                continue
            fichiers, info = traiter(c, p, n, PORTES[ident])
            salles.append({"id": ident, "nom": info["nom"], "variantes": fichiers})
            print(ident, info["plan"], "portes :", info["destinations"])
        index["prisons"].append({"nom": NOMS_PRISONS[p], "reveil": reveil, "salles": salles})
    json.dump(index, open(os.path.join(DONNEES, "index.json"), "w", encoding="utf8"), ensure_ascii=False, indent=1)
    print("fini :", sum(len(p["salles"]) for p in index["prisons"]), "salles")


if __name__ == "__main__":
    main()
