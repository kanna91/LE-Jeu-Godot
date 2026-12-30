"""Touches de déplacement : les quatre triangles sertis de l'utilisateur (outils/sources/fleches_directionnelles.jpg, 2026-12-28).

La monture et le contour de la pierre sont les siens, sans déformation ; la monture est seulement affinée (FINESSE), à sa demande.
L'intérieur de la pierre est retaillé (2026-12-28, sa demande : « refaire leur brillant, leur intensité et leur profondeur », à la façon des
rubis de Warcraft) : cœur presque noir, facettes contrastées, reflet blanc net en haut à gauche, braise à l'opposé. La lumière vient du même
côté pour les quatre. Rubis (interface rouge), saphir (interface bleue), ou pierre éteinte (pas de passage).
Sortie : images/interface/gemmes/touche_{rouge,bleu,grise}_{haut,bas,gauche,droite}.png (256 x 256).
    python outils/generer_touches.py
"""
import os
import numpy as np
from PIL import Image
from scipy.ndimage import binary_closing, binary_fill_holes, binary_opening, gaussian_filter, label, map_coordinates

from generer_pierre_centrale import PIERRES, degrade

ICI = os.path.dirname(os.path.abspath(__file__))
DOSSIER = os.path.join(os.path.dirname(ICI), "images", "interface", "gemmes")
IMAGE = np.asarray(Image.open(os.path.join(ICI, "sources", "fleches_directionnelles.jpg")).convert("RGB")).astype(float) / 255
T, SUR = 256, 3
FINESSE = .68            # épaisseur de la monture, par rapport au modèle
# direction : (axe de la pointe, teinte de la pierre, demi-largeur de teinte)
SENS = {"haut": ((0, -1), 0.0, .06), "bas": ((0, 1), .62, .09), "gauche": ((-1, 0), .42, .10), "droite": ((1, 0), .76, .09)}
H, L = IMAGE.shape[:2]


def gris(c):
    return (c * (.30, .55, .15)).sum(-1)


def lire(direction):
    """Le triangle dans son image : centre du cercle inscrit, normales des côtés, rayon ; masques de la pierre et du bijou."""
    (ax, ay), teinte, ecart = SENS[direction]
    y, x = np.mgrid[0:H, 0:L].astype(float)
    zone = (((x - L / 2) * ax + (y - H / 2) * ay) > (300 if ax else 150)) & (np.abs((x - L / 2) * ay + (y - H / 2) * ax) < 190)
    yy, xx = np.nonzero(zone & (IMAGE.max(-1) > .34))
    g, w = xx * ax + yy * ay, xx * -ay + yy * ax
    s = np.array([(xx[i], yy[i]) for i in (g.argmax(), (w - g).argmax(), (-w - g).argmax())], float)
    cotes = np.array([np.hypot(*(s[(i + 1) % 3] - s[(i + 2) % 3])) for i in range(3)])
    c = (s * cotes[:, None]).sum(0) / cotes.sum()
    normales, rayon = [], []
    for i in range(3):
        d = s[(i + 1) % 3] - s[i]
        n = np.array([d[1], -d[0]]) / np.hypot(*d)
        k = n @ (s[i] - c)
        normales.append(n * np.sign(k))
        rayon.append(abs(k))
    r, v, b = np.moveaxis(IMAGE, -1, 0)
    haut, bas = IMAGE.max(-1), IMAGE.min(-1)
    e = np.maximum(haut - bas, 1e-6)
    t = np.where(haut == r, ((v - b) / e) % 6, np.where(haut == v, (b - r) / e + 2, (r - v) / e + 4)) / 6
    vif = zone & (np.abs((t - teinte + .5) % 1 - .5) < ecart) & (e / np.maximum(haut, 1e-6) > .45) & (haut > .12)
    niveau = (np.stack([(x - c[0]) * n[0] + (y - c[1]) * n[1] for n in normales]) / np.mean(rayon)).max(0)
    # la pierre : tout ce qui a sa teinte, et les facettes sombres ou presque blanches qu'elle entoure
    pierre = binary_fill_holes(binary_closing(binary_opening(vif, iterations=1) & (niveau < .9) | (niveau < .5), iterations=9))
    pierre = binary_opening(pierre, iterations=3)
    # le bijou : le triangle, et les griffes qui en dépassent
    lots, _ = label((zone & (IMAGE.max(-1) > .2) & (niveau < 1.12)) | (niveau < .985))
    bijou = lots == lots[int(c[1]), int(c[0])]
    bord = np.percentile(niveau[pierre], 99.5)
    return dict(c=c, n=normales, r=np.mean(rayon), bord=bord, s=s,
                pierre=gaussian_filter(pierre.astype(float), 1.0), bijou=gaussian_filter(bijou.astype(float), .8))


def poser(q, echelle):
    """(couleurs, part de pierre, opacité) : monture affinée, pierre agrandie d'autant, sans déformation."""
    n = T * SUR
    y, x = np.mgrid[0:n, 0:n]
    milieu = (q["s"].min(0) + q["s"].max(0)) / 2 - q["c"]
    x, y = ((x + .5) / n - .5) * echelle + milieu[0], ((y + .5) / n - .5) * echelle + milieu[1]
    niveau = np.maximum(np.stack([x * k[0] + y * k[1] for k in q["n"]]).max(0) / q["r"], 1e-6)
    limite = 1 - (1 - q["bord"]) * FINESSE
    source = np.where(niveau < limite, niveau * q["bord"] / limite, q["bord"] + (niveau - limite) / FINESSE)
    f = source / niveau
    ou = [q["c"][1] + y * f, q["c"][0] + x * f]
    def lis(a):
        return map_coordinates(a, ou, order=1, mode="nearest")
    sommets = (q["s"] - q["c"]) * limite                        # coins de la pierre, dans le même repère que x et y
    return (np.stack([lis(IMAGE[..., i]) for i in range(3)], -1), lis(q["pierre"]), np.clip((lis(q["bijou"]) - .5) * 1.6 + .5, 0, 1),
            tailler(x / q["r"], y / q["r"], sommets / q["r"], niveau / limite))


def tailler(x, y, coins, s):
    """La pierre retaillée : (valeur dans le dégradé, reflet blanc, halo). Unité : rayon du cercle inscrit ; ``s`` : 0 au centre, 1 au bord."""
    table = [c * .40 for c in coins]
    milieux = [(coins[i] + coins[(i + 1) % 3]) / 2 for i in range(3)]
    fond = np.array((.10, .08))                                 # pointe de la pierre, vue à travers la table, un peu de biais
    facettes = []
    for i in range(3):
        j = (i + 1) % 3
        facettes += [(table[i], table[j], milieux[i]), (table[i], milieux[i], coins[i]), (table[j], coins[j], milieux[i])]
        m = (table[i] + table[j]) / 2
        facettes += [(table[i], m, fond), (m, table[j], fond)]
    lum = np.array((-.7071, -.7071))
    alea = np.random.default_rng(5).random(len(facettes))
    v, arete = np.full(x.shape, .10), np.full(x.shape, 9.0)
    for k, f in enumerate(facettes):
        p = np.array(f)
        g = p.mean(0)
        signes, d = [], []
        for a in range(3):
            e = p[(a + 1) % 3] - p[a]
            n = np.array((e[1], -e[0])) / np.hypot(*e)
            n = -n if n @ (g - p[a]) < 0 else n
            d.append((x - p[a][0]) * n[0] + (y - p[a][1]) * n[1])
        dedans = np.minimum.reduce(d)
        vers = (g / np.hypot(*g)) @ lum
        if k % 5 < 3:                                           # couronne : claire du côté de la lumière, allumée de l'intérieur à l'opposé
            base = .17 + .30 * max(0, vers) ** 1.5 + .36 * max(0, -vers) ** 1.3 + .26 * (alea[k] - .5)
        else:                                                   # sous la table : le fond, sombre, avec quelques éclats
            base = .03 + .30 * alea[k] ** 2 + .30 * max(0, -vers) ** 2
        pente = ((x - g[0]) * -lum[0] + (y - g[1]) * -lum[1]) * .16
        m = dedans >= -.004
        v = np.where(m, np.clip(base + pente, .02, 1), v)
        arete = np.where(m, np.abs(dedans), arete)
    cote = (x * lum[0] + y * lum[1]) / np.maximum(np.hypot(x, y), 1e-6)
    v = v + np.exp(-(arete / .022) ** 2) * (.08 + .30 * np.abs(cote) ** 2) * np.clip(s / .45, .35, 1)
    v = v + .30 * np.exp(-((s - .66) / .20) ** 2) * np.clip(-cote, 0, 1) ** 3      # braise en croissant, en bas à droite
    v = v * (1 - .72 * np.exp(-((s - 1.0) / .09) ** 2))                            # la pierre s'enfonce dans sa monture
    # Reflet : le long du bord le plus proche de la lumière, à l'intérieur
    def marge(p):                                              # distance de p au côté le plus proche
        r = []
        for i in range(3):
            e = coins[(i + 1) % 3] - coins[i]
            n = np.array((e[1], -e[0])) / np.hypot(*e)
            r.append(abs(coins[i] @ n) - (p @ n) * np.sign(coins[i] @ n))
        return min(r)
    c = max((np.array((-.7071, -.7071)) * k + np.array((.7071, -.7071)) * h for k in np.linspace(.1, 1.1, 21) for h in np.linspace(-.5, .5, 21)),
            key=lambda p: (p @ lum) - 6 * max(0, .33 - marge(p)) - .45 * abs(p @ np.array((.7071, -.7071))))
    e = min((coins[(i + 1) % 3] - coins[i] for i in range(3)), key=lambda e: abs(e @ lum) / np.hypot(*e))   # le long du côté éclairé
    e = e / np.hypot(*e)
    u, w = (x - c[0]) * e[0] + (y - c[1]) * e[1], (x - c[0]) * -e[1] + (y - c[1]) * e[0]
    w = w * np.sign(np.array((-e[1], e[0])) @ -c)
    reflet = 1 / (1 + np.exp(((np.abs(u / .31) ** 2.6 + np.abs(w / .115) ** 2.6) - 1).clip(None, 20) * 8))
    halo = np.exp(-((u / .52) ** 2 + ((w - .06) / .30) ** 2))
    b = -c * 1.5
    ex, ey = x - b[0], y - b[1]                                # petite étincelle sur la braise
    etoile = np.exp(-(ex ** 2 + ey ** 2) / .005) + .8 * np.exp(-np.abs(ex) / .15 - np.abs(ey) / .016) + .8 * np.exp(-np.abs(ey) / .15 - np.abs(ex) / .016)
    return np.clip(v, 0, 1), reflet, halo, np.clip(etoile, 0, 1)


def reduire(rgb, alpha):
    p = np.concatenate([rgb * alpha[..., None], alpha[..., None]], -1).reshape(T, SUR, T, SUR, 4).mean((1, 3))
    a = p[..., 3:]
    p = np.concatenate([np.where(a > 1e-4, p[..., :3] / np.maximum(a, 1e-4), .1), a], -1)
    return Image.fromarray((p * 255).round().clip(0, 255).astype("uint8"), "RGBA")


if __name__ == "__main__":
    lus = {d: lire(d) for d in SENS}
    echelle = max(np.ptp(q["s"], 0).max() for q in lus.values()) * 1.05
    poses = {d: poser(q, echelle) for d, q in lus.items()}

    for direction, (c, p, o, (v, reflet, halo, etoile)) in poses.items():
        l = gris(c)
        for nom in ("rouge", "bleu", "grise"):
            if nom == "grise":                                  # éteinte : ni braise ni étincelle, un reflet terne
                pierre = np.array((.92, .95, 1.06)) * (.05 + .34 * v + .30 * reflet + .05 * halo)[..., None]
            else:
                pierre = degrade(PIERRES[nom], v) + halo[..., None] * PIERRES[nom][3] * .42
                pierre = pierre + reflet[..., None] * (np.array((1, .99, .97)) - pierre) * .97 + etoile[..., None]
            metal = c if nom != "grise" else (.35 * c + .65 * l[..., None]) * .62
            image = metal * (1 - p[..., None]) + pierre.clip(0, 1) * p[..., None]
            reduire(image, o).save(os.path.join(DOSSIER, "touche_%s_%s.png" % (nom, direction)))
        print(direction, "bord de la pierre", round(lus[direction]["bord"], 3))
