"""Cadres « queue de dragon » en pierre taillée (demande de l'utilisateur, 2026-12-28).

    images/interface/dragon_carte.png       1880 x 940  (carte complète, 940 x 470 à l'écran)
    images/interface/dragon_mini_carte.png   460 x 370  (mini-carte 210 x 165 et marge de 10)

Deux queues partent du milieu du bas, s'enroulent autour de la barre du cadre (devant, puis derrière) et finissent en pointe
près du milieu du haut. Seule la moitié gauche est dessinée ; l'autre est son reflet.
    python outils/generer_queue_dragon.py
"""
import math
import os
import numpy as np
from PIL import Image, ImageDraw

SORTIE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "images", "interface")
ENCRE = (20, 12, 8)
OR, OR_CLAIR, OR_SOMBRE = (190, 138, 58), (246, 212, 128), (96, 62, 24)


def chemin(x0, y0, x1, y1, rayon, milieu, debut, fin):
    """Moitié gauche du cadre, du bas au haut : points tous les 0,1 et normales vers l'extérieur."""
    pts = []
    for x in np.arange(milieu - debut, x0 + rayon, -.1): pts.append((x, y1, 0, 1))
    for a in np.arange(math.pi / 2, math.pi, .1 / rayon):
        pts.append((x0 + rayon + rayon * math.cos(a), y1 - rayon + rayon * math.sin(a), math.cos(a), math.sin(a)))
    for y in np.arange(y1 - rayon, y0 + rayon, -.1): pts.append((x0, y, -1, 0))
    for a in np.arange(math.pi, math.pi * 1.5, .1 / rayon):
        pts.append((x0 + rayon + rayon * math.cos(a), y0 + rayon + rayon * math.sin(a), math.cos(a), math.sin(a)))
    for x in np.arange(x0 + rayon, milieu - fin, .1): pts.append((x, y0, 0, -1))
    return np.array(pts)


def queue(nom, largeur, hauteur, retrait, rayon, tours, ampl, epais, fin_epais, barre, debut, fin, boucle=0, z=2, sur=4):
    e = z * sur
    img = Image.new("RGBA", (largeur * e // 2, hauteur * e), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    c = chemin(retrait, retrait, largeur - retrait, hauteur - retrait, rayon, largeur / 2, debut, fin)
    n = len(c)
    t = np.linspace(0, 1, n)
    larg = fin_epais + (epais - fin_epais) * (1 - t) ** .8
    phase = math.tau * tours * t ** .93 + .4
    v = ampl * (1 - .45 * t) * np.sin(phase)
    prof = np.cos(phase)                                   # > 0 : devant la barre
    px, py = c[:, 0] + c[:, 2] * v, c[:, 1] + c[:, 3] * v
    if boucle:                                             # le bout quitte la barre et s'enroule vers l'intérieur
        a = np.arange(0, math.tau * .9, .1 / boucle)
        s = a / a[-1]
        ray = boucle * (1 - .5 * s)
        xb = px[-1] + np.sin(a) * ray + boucle * .55 * s
        yb = (py[-1] + boucle) - np.cos(a) * ray
        px, py = np.concatenate([px, xb]), np.concatenate([py, yb])
        z0, nb = np.zeros(len(a)), len(a)
        larg = np.concatenate([larg * np.linspace(1, 1.0, n), larg[-1] * (1 - .35 * s)])
        prof = np.concatenate([prof, prof[-1] + (1 - prof[-1]) * np.clip(s * 6, 0, 1)])
        c = np.concatenate([c, np.stack([xb, yb, np.sin(a), -np.cos(a)], 1)])
        n += nb
    k = max(3, int(epais * 2.2))
    dx = np.gradient(np.convolve(np.pad(px, k, mode="edge"), np.ones(2 * k + 1) / (2 * k + 1), "valid"))
    dy = np.gradient(np.convolve(np.pad(py, k, mode="edge"), np.ones(2 * k + 1) / (2 * k + 1), "valid"))
    m = np.hypot(dx, dy) + 1e-9
    nx, ny = -dy / m, dx / m                               # travers du corps
    long_ = np.concatenate([[0], np.cumsum(np.hypot(np.diff(px), np.diff(py)))])
    avance = np.concatenate([[0], np.cumsum(np.diff(long_) / larg[1:])])   # longueur en « largeurs » : écailles à l'échelle

    def P(x, y): return (x * e, y * e)

    def barre_cadre():
        for ep, coul in ((barre + 1.6, ENCRE), (barre, OR_SOMBRE), (barre * .62, OR), (barre * .2, OR_CLAIR)):
            d.rounded_rectangle([(retrait - ep / 2) * e, (retrait - ep / 2) * e, (largeur + 50) * e, (hauteur - retrait + ep / 2) * e],
                                radius=int((rayon + ep / 2) * e), outline=coul, width=max(1, int(ep * e)))

    def pointe():
        """Fer de lance au bout de la queue."""
        i = n - 1
        ux, uy = dx[i] / m[i], dy[i] / m[i]
        g = max(fin_epais * 2.7, epais * .8)
        forme = [(-.1, 0), (-.45, .62), (.35, .5), (1.7, 0), (.35, -.5), (-.45, -.62)]
        for f, coul in ((1.0, ENCRE), (.84, (92, 88, 82)), (.5, (150, 144, 134))):
            cx = .35
            d.polygon([P(px[i] + g * ((cx + (a - cx) * f) * ux - b * f * uy), py[i] + g * ((cx + (a - cx) * f) * uy + b * f * ux))
                       for a, b in forme], fill=coul)

    def corps(devant):
        idx = np.nonzero((prof >= -.03) if devant else (prof < .03))[0]
        ombre = .42 + .58 * np.clip((prof + 1) / 1.5, 0, 1)    # s'assombrit en passant derrière
        # crête d'épines du côté extérieur, puis contour, puis écailles
        dernier = -9
        for i in idx:
            if avance[i] - dernier >= 1.25:
                dernier = avance[i]
                cote = 1 if nx[i] * c[i, 2] + ny[i] * c[i, 3] > 0 else -1
                w = larg[i]
                bx, by = px[i] + cote * nx[i] * w * .42, py[i] + cote * ny[i] * w * .42
                ux, uy = dx[i] / m[i], dy[i] / m[i]
                som = (bx + cote * nx[i] * w * .5 + ux * w * .55, by + cote * ny[i] * w * .5 + uy * w * .55)
                d.polygon([P(bx - ux * w * .3, by - uy * w * .3), P(*som), P(bx + ux * w * .3, by + uy * w * .3)],
                          fill=tuple(int(q * ombre[i]) for q in (128, 122, 112)), outline=ENCRE, width=max(1, int(.35 * e)))
        for i in idx:                                      # contour : une bande un peu plus large que le corps
            j = min(n - 1, i + 3)
            r, r2 = larg[i] / 2 + .6 + .02 * epais, larg[j] / 2 + .6 + .02 * epais
            d.polygon([P(px[i] - nx[i] * r, py[i] - ny[i] * r), P(px[i] + nx[i] * r, py[i] + ny[i] * r),
                       P(px[j] + nx[j] * r2, py[j] + ny[j] * r2), P(px[j] - nx[j] * r2, py[j] - ny[j] * r2)], fill=ENCRE)
        bandes = 22
        for i in idx:
            if i + 3 >= n: continue
            j = i + 3
            for b in range(bandes):
                w0, w1 = -1 + 2 * b / bandes, -1 + 2 * (b + 1) / bandes
                w = (w0 + w1) / 2
                ang = math.asin(w)
                # lumière venant du haut à gauche
                nz = math.cos(ang)
                lum = .30 + .62 * max(0, (nx[i] * w) * -.42 + (ny[i] * w) * -.62 + nz * .66)
                # écailles en quinconce
                rang = avance[i] * 1.75
                col = ang / math.pi * 4 + (.5 if int(rang) % 2 else 0)
                u, q = rang % 1, col % 1 - .5
                creux = (u - .12) - (1 - 4 * q * q) * .62
                ecaille = 1.0 if creux < 0 else 1.0
                bord = abs(creux)
                ecaille = .48 if bord < .12 else (1.18 if creux < 0 and bord < .3 else .95)
                eclat = max(0, lum - .74) * 1.7
                base = np.array((146, 137, 122))
                coul = base * lum * 1.32 * ecaille * usure(avance[i], w) + np.array((70, 66, 58)) * eclat * ecaille
                fi = fissure(avance[i], w)
                coul = coul * (.22 if fi > 0 else (1.35 if fi < 0 else 1))
                if ecaille < .6 and usure(avance[i] + 40, w) > .92:      # un peu de mousse dans les creux
                    coul = coul * np.array((.80, 1.12, .62))
                coul = tuple(int(min(255, max(0, q2 * ombre[i]))) for q2 in coul)
                a0, a1 = larg[i] / 2 * w0, larg[i] / 2 * w1
                b0, b1 = larg[j] / 2 * w0, larg[j] / 2 * w1
                d.polygon([P(px[i] + nx[i] * a0, py[i] + ny[i] * a0), P(px[i] + nx[i] * a1, py[i] + ny[i] * a1),
                           P(px[j] + nx[j] * b1, py[j] + ny[j] * b1), P(px[j] + nx[j] * b0, py[j] + ny[j] * b0)], fill=coul)

    alea = np.random.default_rng(7)
    grain = alea.random((4096, 64))
    gros = alea.random((1024, 8))
    # Fissures : une tous les 1,5 à 3,5 largeurs, en ligne brisée, sur une partie du corps seulement
    fissures, a = [], .8
    while a < avance[-1]:
        fissures.append((a, np.cumsum(alea.normal(0, .15, 9)) + np.linspace(0, alea.uniform(-.7, .7), 9),
                         alea.uniform(-1, .1), alea.uniform(.3, 1.1)))
        a += alea.uniform(1.5, 3.5)
    debuts = np.array([q[0] for q in fissures])

    def fissure(a, w):
        """1 : au fond d'une fissure ; -1 : sur son arête éclairée ; 0 : ailleurs."""
        for k in np.nonzero(np.abs(debuts - a) < 1.6)[0]:
            a0, ligne, w0, w1 = fissures[k]
            if w0 <= w <= w1:
                ec = a - a0 - np.interp(w, np.linspace(-1, 1, 9), ligne)
                if abs(ec) < .055: return 1
                if .055 <= ec < .12: return -1
        return 0

    def usure(a, w):
        """Grain de la pierre à la longueur ``a`` (en largeurs) et en travers ``w`` : fin et taches."""
        x, y = a * 1.1, (w + 1) * 3
        i, j = int(x), int(y)
        fx, fy = x - i, y - j
        q = lambda m, n: gros[(i + m) % 1024, (j + n) % 8]
        tache = (q(0, 0) * (1 - fx) + q(1, 0) * fx) * (1 - fy) + (q(0, 1) * (1 - fx) + q(1, 1) * fx) * fy
        return .50 + .62 * tache + .22 * grain[int(a * 13) % 4096, int((w + 1) * 11)]

    corps(False)
    barre_cadre()
    corps(True)
    pointe()
    entier = Image.new("RGBA", (img.width * 2, img.height))
    entier.paste(img, (0, 0)); entier.paste(img.transpose(Image.FLIP_LEFT_RIGHT), (img.width, 0))
    entier.resize((largeur * z, hauteur * z), Image.LANCZOS).save(os.path.join(SORTIE, nom))


if __name__ == "__main__":
    queue("dragon_mini_carte.png", 230, 185, 11.5, 9, 6.5, 4.4, 6.6, 2.0, 1.4, 7, 24)
    queue("dragon_carte.png", 940, 470, 22, 22, 9.5, 11.5, 16, 5, 3.4, 14, 48, sur=3)
