"""Pierres polies des boutons et des barres (demande de l'utilisateur, 2026-12-28 : plus lisses, vraie pierre un peu brillante, sans flou).

Sortie : images/interface/pierres/{rouge,bleu,noir,gris}.png (1536 x 768, soit 512 x 256 à l'échelle du jeu ; se répètent sans raccord).
Les teintes et le dessin suivent les boutons de l'utilisateur (images/interface/boutons) : jaspe rouge aux écailles cernées de fissures
sombres, pierre bleue aux traînées claires en biais, noir veiné des « Quitter ». Ui._pierre les affiche à la taille exacte de
l'écran et y ajoute la taille des bords et le poli.
    python outils/generer_pierres.py            (tout)
    python outils/generer_pierres.py magie      (seulement les pierres des types de magie)
    python outils/generer_pierres.py caracteristiques   (améthyste, citrine et labradorite)
    python outils/generer_pierres.py brun       (seulement la pierre brune des barres et le rouge des magies apprenables)
Types de magie (demande de l'utilisateur, 2026-12-28 : les mêmes boutons, seule la couleur change) : une pierre précieuse chacun, voir MAGIE.
"""
import os
import sys
import numpy as np
from PIL import Image
from scipy.ndimage import map_coordinates, gaussian_filter
from scipy.spatial import cKDTree

RACINE = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "images", "interface")
H, L = 768, 1536


def bruit(graine, taille, pente=1.0, biais=1.0, angle=0.0):
    """Bruit raccordable, centré, d'écart 1. ``taille`` : plus grande tache en pixels ; ``biais`` : étirement le long de ``angle``."""
    g = np.fft.fft2(np.random.default_rng(graine).standard_normal((H, L)))
    fy, fx = np.fft.fftfreq(H)[:, None], np.fft.fftfreq(L)[None]
    a = np.radians(angle)
    u, v = (fx * np.cos(a) + fy * np.sin(a)) * biais, -fx * np.sin(a) + fy * np.cos(a)
    f = np.hypot(u, v)
    f0 = 1.0 / taille
    q = np.real(np.fft.ifft2(g * (f ** 2 + f0 ** 2) ** (-(1 + pente) / 2)))
    return (q - q.mean()) / q.std()


def deforme(q, dx, dy):
    return map_coordinates(q, [Y + dy, X + dx], order=1, mode="grid-wrap")


def doux(a, b, v):
    t = np.clip((v - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def ecailles(graine, cote, dx, dy, allonge=1.5):
    """Cellules irrégulières : (distance au joint en pixels, numéro de la cellule)."""
    rng = np.random.default_rng(graine)
    nx, ny = round(L / cote), round(H / (cote * allonge))
    pts = np.array([((i + rng.random()) * L / nx, (j + rng.random()) * H / ny) for i in range(nx) for j in range(ny)])
    tous = np.concatenate([pts + (a * L, b * H) for a in (-1, 0, 1) for b in (-1, 0, 1)])
    x, y = (X + dx), (Y + dy)
    d, k = cKDTree(tous / (1, allonge)).query(np.stack([x, y / allonge], -1), k=2)
    return d[..., 1] - d[..., 0], k[..., 0] % len(pts)


def veine(q, largeur):
    """Filet net là où le bruit passe par zéro (largeur en pixels)."""
    gy, gx = np.gradient(q)
    return np.clip(1.2 - np.abs(q) / np.maximum(np.hypot(gx, gy), 1e-3) / largeur, 0, 1)


def teinter(v, points):
    p = np.array([a for a, _ in points])
    c = np.array([b for _, b in points], float)
    return np.stack([np.interp(v, p, c[:, i]) for i in range(3)], -1)


def taille(h, l):
    """Taille des images suivantes, et les bruits communs à toutes."""
    global H, L, Y, X, grain, nuage, gx, gy, fx, fy
    H, L = h, l
    Y, X = np.mgrid[0:H, 0:L].astype(float)
    grain = bruit(1, 5, .1)                   # cristaux fins
    nuage = bruit(2, 260, 1.0)
    gx, gy = bruit(3, 130, 2.0) * 22, bruit(4, 130, 2.0) * 22
    fx, fy = bruit(5, 34, 1.6) * 3.0, bruit(6, 34, 1.6) * 3.0


def jaspe():
    d, k = ecailles(11, 74, gx + fx, gy + fy, 1.45)
    ton = np.random.default_rng(12).random(k.max() + 1)[k]
    d2, _ = ecailles(13, 30, gx * .7 + fx * 1.3, gy * .7 + fy * 1.3, 1.2)
    fond = .30 + .22 * ton + .26 * doux(0, 34, d) + .055 * nuage + .030 * bruit(14, 40, .7) + .018 * grain
    fissure = np.clip(1.15 - d / 3.4, 0, 1) * (.55 + .45 * doux(-1, .6, bruit(15, 200)))
    fine = np.clip(1.1 - d2 / 1.7, 0, 1) * doux(.1, 1.1, bruit(16, 90)) * .55
    clair = veine(deforme(bruit(17, 420, 1.6), fx * 2, fy * 2), 1.5) * doux(.2, 1.1, bruit(18, 130)) * .55
    return fond, np.maximum(fissure, fine), clair


def trainees(graine, seuil=.0):
    q = deforme(bruit(graine, 230, 1.7, .30, -32), gx * 1.4, gy * 1.4)
    r = deforme(bruit(graine + 1, 100, 1.5, .30, -32), gx, gy)
    fond = .37 + .10 * q + .055 * r + .020 * grain
    fissure = veine(deforme(bruit(graine + 2, 300, 1.4, .5, -32), gx + fx, gy + fy), 1.9) * doux(-.2, .9, bruit(graine + 3, 150)) * .6
    clair = veine(r - 1.0, 2.0) * doux(.1, 1.4, q) * .55 + veine(q - .9, 1.3) * .35
    return fond, fissure, np.clip(clair, 0, 1)


def ecrire(nom, champs, points, creux, eclat, paillettes=None):
    fond, fissure, clair = champs
    c = teinter(fond, points)
    c = c + (np.array(creux, float) - c) * (fissure * .85)[..., None]
    c = c + (np.array(eclat, float) - c) * (clair * .62)[..., None]
    # Relief très léger : lumière en haut à gauche, sur le bord des fissures
    h = gaussian_filter(fissure, .8, mode="wrap")
    c *= (1 + np.clip((np.roll(h, (-1, -1), (0, 1)) - np.roll(h, (1, 1), (0, 1))) * -.55, -.3, .5))[..., None]
    if paillettes:
        g = bruit(40, 4, .0)
        c = c + (np.array(paillettes, float) - c) * (doux(3.0, 3.7, g) * .8)[..., None]
    Image.fromarray(c.round().clip(0, 255).astype("uint8")).save(os.path.join(RACINE, "pierres", nom + ".png"))


# Pierre de chaque type de magie : (dessin « ecailles » du bouton rouge ou « trainees » du bleu, teintes, creux, éclat).
# Feu et chaos sont tous deux des rubis (demande de l'utilisateur) : vif pour le feu, sombre et pourpré pour le chaos.
MAGIE = {
    "feu": ("ecailles", [(.1, (74, 0, 6)), (.35, (134, 2, 14)), (.6, (190, 8, 24)), (.85, (232, 34, 44)), (1, (255, 86, 78))], (44, 0, 4), (255, 150, 130)),
    "froid": ("trainees", [(0, (2, 8, 60)), (.3, (6, 26, 118)), (.5, (14, 52, 172)), (.75, (44, 100, 222)), (1, (110, 166, 250))], (2, 6, 48), (186, 216, 255)),
    "foudre": ("trainees", [(0, (92, 46, 0)), (.3, (152, 88, 2)), (.5, (200, 132, 8)), (.75, (238, 180, 34)), (1, (255, 224, 110))], (78, 38, 0), (255, 246, 190)),
    "arcane": ("trainees", [(0, (70, 38, 118)), (.3, (108, 68, 166)), (.5, (142, 100, 202)), (.75, (180, 142, 230)), (1, (222, 196, 252))], (58, 30, 104), (244, 230, 255)),
    "chaos": ("ecailles", [(.1, (28, 0, 6)), (.35, (62, 0, 13)), (.6, (98, 1, 22)), (.85, (142, 8, 36)), (1, (190, 36, 60))], (12, 0, 3), (232, 90, 104)),
    "ombre": ("trainees", [(0, (12, 2, 28)), (.3, (28, 8, 54)), (.5, (44, 16, 80)), (.75, (72, 32, 116)), (1, (112, 62, 160))], (8, 0, 20), (150, 100, 200)),
    "lumière": ("opale", [(0, (176, 180, 194)), (.3, (208, 210, 220)), (.5, (228, 230, 236)), (.75, (244, 245, 248)), (1, (255, 255, 255))], (160, 164, 184), (255, 255, 255)),
    "tranchant": ("trainees", [(0, (36, 42, 50)), (.3, (70, 80, 92)), (.5, (104, 116, 130)), (.75, (148, 162, 176)), (1, (206, 218, 230))], (26, 30, 38), (238, 246, 255)),
    "perforant": ("trainees", [(0, (0, 36, 20)), (.3, (2, 74, 42)), (.5, (8, 112, 64)), (.75, (36, 156, 94)), (1, (112, 214, 152))], (0, 26, 14), (190, 250, 214)),
    "contondant": ("trainees", [(0, (34, 16, 4)), (.3, (72, 38, 12)), (.5, (108, 62, 22)), (.75, (152, 96, 38)), (1, (206, 150, 76))], (22, 10, 2), (240, 200, 130)),
}


# Autres teintes proposées à l'utilisateur pour tranchant, perforant et contondant (il n'a pas encore choisi ; « trainees » aussi)
PROPOSITIONS = {
    2: {"tranchant (aigue-marine)": [(0, (20, 74, 80)), (.3, (44, 118, 124)), (.5, (80, 160, 164)), (.75, (132, 204, 206)), (1, (200, 246, 244))],
        "perforant (péridot)": [(0, (44, 52, 0)), (.3, (82, 96, 6)), (.5, (118, 136, 18)), (.75, (162, 182, 50)), (1, (212, 228, 120))],
        "contondant (obsidienne)": [(0, (4, 4, 6)), (.3, (16, 16, 20)), (.5, (30, 30, 36)), (.75, (58, 58, 68)), (1, (110, 110, 124))]},
    3: {"tranchant (argent)": [(0, (112, 116, 126)), (.3, (150, 156, 166)), (.5, (182, 188, 198)), (.75, (212, 218, 226)), (1, (248, 250, 255))],
        "perforant (bronze)": [(0, (56, 24, 10)), (.3, (104, 52, 24)), (.5, (148, 82, 42)), (.75, (192, 120, 70)), (1, (240, 180, 126))],
        "contondant (fer brut)": [(0, (22, 20, 20)), (.3, (44, 40, 38)), (.5, (66, 60, 57)), (.75, (98, 90, 85)), (1, (148, 138, 130))]},
}


def opale():
    """Opale blanche : le même dessin, avec ses reflets roses, verts et bleus au fond de la pierre."""
    p = [deforme(bruit(g, 70, 1.6), gx, gy) for g in (61, 62, 63)]
    return sum(np.stack([doux(.25, 1.7, q)] * 3, -1) * np.array(c, float) for q, c in zip(p, ((-2, -34, -20), (-38, -3, -20), (-36, -19, 3))))


def ecrire_magie(pierres, prefixe="magie_"):
    dessins = {"ecailles": jaspe(), "trainees": trainees(21)}
    for nom, (dessin, points, creux, eclat) in pierres.items():
        sortie = prefixe + nom.replace("è", "e")
        ecrire(sortie, dessins.get(dessin, dessins["trainees"]), points, creux, eclat)
        if dessin == "opale":
            chemin = os.path.join(RACINE, "pierres", sortie + ".png")
            c = np.asarray(Image.open(chemin)).astype(float) + opale()
            Image.fromarray(c.round().clip(0, 255).astype("uint8")).save(chemin)


# Brun des barres (2026-12-29) : le dessin du gris et du rouge, dans la teinte choisie par l'utilisateur. BRUN : force de la couleur.
BRUN = 0.73


def ecrire_brun():
    taille(768, 1536)
    teinte = np.array((1.0, .77, .54)) * BRUN
    ecrire("brun", jaspe(), [(p, teinte * v) for p, v in ((.1, 30), (.4, 58), (.7, 84), (1, 118))], teinte * 16, teinte * 140)


def ecrire_rouge_veine():
    """Le rouge avec les traînées exactes du bleu (magies apprenables ; demande de l'utilisateur, 2026-12-30)."""
    taille(768, 1536)
    ecrire("rouge_veine", trainees(21), [(.0, (22, 0, 1)), (.3, (56, 2, 3)), (.5, (94, 6, 7)), (.75, (138, 17, 15)), (1, (178, 46, 38))],
           (18, 0, 0), (226, 112, 92), (206, 184, 120))


def facettes(graine, cote):
    """Facettes planes d'une pierre taillée, raccordables : (lumière de chaque facette, inclinée, de 0 à 1 ; distance à l'arête en pixels)."""
    rng = np.random.default_rng(graine)
    nx, ny = round(L / cote), round(H / cote)
    pts = np.array([((i + .15 + .7 * rng.random()) * L / nx, (j + .15 + .7 * rng.random()) * H / ny) for i in range(nx) for j in range(ny)])
    tous = np.concatenate([pts + (a * L, b * H) for a in (-1, 0, 1) for b in (-1, 0, 1)])
    d, k = cKDTree(tous).query(np.stack([X, Y], -1), k=2)
    n = k[..., 0] % len(pts)
    angle, ton = rng.random(len(pts)) * 2 * np.pi, rng.random(len(pts))
    pente = ((X - tous[k[..., 0], 0]) * np.cos(angle[n]) + (Y - tous[k[..., 0], 1]) * np.sin(angle[n])) / cote
    return np.clip(ton[n] * .75 + .125 + pente * .55, 0, 1), d[..., 1] - d[..., 0]


def gemme(nom, points, arete):
    """Pierre précieuse transparente : les facettes du dessus, et celles du fond vues au travers."""
    dessus, bord = facettes(91, 62)
    fond, bord_fond = facettes(92, 34)
    v = np.clip(.06 + .56 * dessus * (.40 + 1.0 * fond) + .34 * doux(.72, 1, fond) * doux(.35, .9, dessus), 0, 1)
    c = teinter(v, points)
    vif = np.clip(1.2 - bord / 2.2, 0, 1) * (.04 + .34 * dessus ** 2) + np.clip(1.1 - bord_fond / 1.8, 0, 1) * .05
    c = c + (np.array(arete, float) - c) * np.clip(vif, 0, 1)[..., None]
    Image.fromarray(c.round().clip(0, 255).astype("uint8")).save(os.path.join(RACINE, "pierres", nom + ".png"))


def ecrire_caracteristiques():
    """Pierres précieuses transparentes des caractéristiques (demandes de l'utilisateur, 2026-12-30)."""
    taille(384, 768)
    gemme("carac_amethyste", [(0, (14, 0, 40)), (.25, (48, 2, 108)), (.5, (92, 14, 176)), (.75, (146, 52, 232)), (1, (214, 150, 255))], (226, 178, 255))
    gemme("carac_citrine", [(0, (92, 42, 0)), (.25, (164, 92, 0)), (.5, (220, 146, 0)), (.75, (252, 196, 26)), (1, (255, 238, 130))], (255, 240, 170))
    gemme("carac_emeraude", [(0, (0, 24, 12)), (.25, (0, 66, 34)), (.5, (0, 116, 62)), (.75, (22, 176, 98)), (1, (136, 244, 178))], (178, 255, 210))
    # Labradorite : gemme gris-bleu dont les facettes s'allument, du bleu au vert d'eau puis à l'or
    gemme("carac_labradorite", [(0, (6, 9, 14)), (.25, (20, 26, 36)), (.5, (38, 48, 62)), (.75, (70, 86, 100)), (1, (140, 160, 170))], (190, 226, 236))
    chemin = os.path.join(RACINE, "pierres", "carac_labradorite.png")
    c = np.asarray(Image.open(chemin)).astype(float)
    dessus, _ = facettes(91, 62)
    fond, _ = facettes(92, 34)
    nuance = np.clip(.06 + .62 * fond + .34 * dessus, 0, 1)
    feu = teinter(nuance, [(0, (24, 66, 200)), (.35, (10, 136, 214)), (.6, (26, 186, 164)), (.8, (150, 184, 74)), (1, (236, 176, 56))])
    force = (np.clip(.10 + .85 * doux(.35, .75, facettes(93, 48)[0]), 0, 1) * (.45 + .55 * dessus))[..., None]
    c = c * (1 - force * .5) + feu * force
    Image.fromarray(c.round().clip(0, 255).astype("uint8")).save(chemin)


if __name__ == "__main__":
    os.makedirs(os.path.join(RACINE, "pierres"), exist_ok=True)
    ecrire_caracteristiques()
    if "caracteristiques" in sys.argv[1:]:
        sys.exit()
    ecrire_brun()
    ecrire_rouge_veine()
    if "brun" in sys.argv[1:]:
        sys.exit()
    taille(384, 768)                          # petits boutons : une image plus petite suffit
    ecrire_magie(MAGIE)
    if "magie" in sys.argv[1:]:
        sys.exit()
    taille(768, 1536)
    j = jaspe()
    ecrire("rouge", j, [(.1, (26, 1, 1)), (.35, (58, 2, 3)), (.6, (94, 6, 6)), (.85, (134, 17, 12)), (1, (160, 34, 22))], (16, 0, 0), (214, 96, 62))
    ecrire("bleu", trainees(21), [(.0, (1, 2, 20)), (.3, (2, 8, 50)), (.5, (6, 22, 84)), (.75, (16, 50, 126)), (1, (44, 94, 168))],
           (1, 2, 18), (104, 158, 224), (206, 184, 120))
    ecrire("noir", trainees(31), [(.0, (5, 5, 6)), (.35, (19, 19, 21)), (.6, (36, 36, 39)), (.85, (70, 70, 74)), (1, (110, 110, 114))],
           (2, 2, 3), (164, 164, 170))
    ecrire("gris", j, [(.1, (30, 28, 27)), (.4, (58, 55, 53)), (.7, (84, 80, 77)), (1, (118, 113, 108))], (16, 15, 14), (140, 135, 128))
    # Bruit de fumée de l'ombre (scripts/interface/ombre.gdshader) : 4 nuages raccordables dans les 4 canaux
    taille(512, 512)
    canaux = []
    for g, t, p in ((51, 170, .95), (52, 170, .95), (53, 60, .9), (54, 300, 1.3)):
        q = bruit(g, t, p)
        canaux.append(np.argsort(np.argsort(q, None)).reshape(H, L) / (H * L - 1) * 255)   # valeurs réparties de 0 à 1
    Image.fromarray(np.stack(canaux, -1).round().astype("uint8"), "RGBA").save(os.path.join(RACINE, "..", "effets", "fumee.png"))
