"""Icônes des menus Grimoire, Stats et Sac (demande de l'utilisateur, 2026-12-28).

Dessins originaux, inspirés de ses trois modèles (grimoire à ferrures, cristal serti, besace en cuir), sans en reprendre les pixels :
cuir sombre, vieil or biseauté, lumière venue du haut à gauche. Les pierres et les runes prennent les teintes de ses rubis et saphirs
(touches de déplacement), selon la couleur de l'interface. Formes simples et larges : l'icône fait une cinquantaine de pixels à l'écran.
Croix des cases à cocher : croix_{rouge,bleu}.png.
Sortie : images/interface/gemmes/menu_{magie,caracteristiques,inventaire}_{rouge,bleu}.png (256 x 256).
    python outils/generer_icones_menus.py
"""
import os
import numpy as np
from PIL import Image, ImageDraw
from scipy.ndimage import distance_transform_edt, gaussian_filter

ICI = os.path.dirname(os.path.abspath(__file__))
DOSSIER = os.path.join(os.path.dirname(ICI), "images", "interface", "gemmes")
T, SUR = 256, 3
N = T * SUR
K = N / 100.0                                   # le dessin est fait sur une grille de 100
Y, X = (np.mgrid[0:N, 0:N] + .5) / K
LUMIERE = np.array((-.52, -.66, .54)) / np.linalg.norm((-.52, -.66, .54))
OR = [(0, (16, 9, 5)), (.25, (64, 41, 20)), (.5, (142, 102, 50)), (.74, (214, 172, 100)), (1, (255, 244, 208))]
CUIR = [(0, (8, 5, 5)), (.35, (43, 26, 21)), (.65, (88, 56, 42)), (1, (176, 128, 98))]
PAGES = [(0, (58, 44, 28)), (.5, (150, 124, 84)), (1, (232, 212, 164))]


def bruit(graine, *echelles):
    g = np.random.default_rng(graine)
    t = 0
    for e, p in echelles:
        b = gaussian_filter(g.normal(size=(N, N)), e * K, mode="wrap")
        t = t + p * b / b.std()
    return t


def peau(graine):
    """Grain du cuir : fines craquelures sombres et légères usures."""
    fin, large = bruit(graine, (.9, 1)), bruit(graine + 50, (3.5, 1))
    return .035 * large - .13 * np.exp(-(fin / .13) ** 2) + .02 * bruit(graine + 9, (.25, 1))


def rampe(v, points):
    v = np.clip(v, 0, 1)
    xs = [p[0] for p in points]
    return np.stack([np.interp(v, xs, [p[1][i] / 255 for p in points]) for i in range(3)], -1)


def masque(*formes, trous=()):
    im = Image.new("L", (N, N))
    d = ImageDraw.Draw(im)
    for f in formes:
        d.polygon([tuple(np.array(p) * K) for p in f], fill=255)
    for f in trous:
        d.polygon([tuple(np.array(p) * K) for p in f], fill=0)
    return np.asarray(im) > 127


def courbe(points, pas=14):
    """Contour lisse passant par les points ; un point noté (x, y, 1) est un angle vif."""
    n, sortie = len(points), []
    for i in range(n):
        p0, p1, p2, p3 = (np.array(points[(i + k) % n][:2], float) for k in (-1, 0, 1, 2))
        vif1, vif2 = len(points[i]) > 2, len(points[(i + 1) % n]) > 2
        t1 = (p2 - p1) if vif1 else (p2 - p0) / 2
        t2 = (p2 - p1) if vif2 else (p3 - p1) / 2
        for s in np.linspace(0, 1, pas, endpoint=False):
            sortie.append(tuple((2 * s ** 3 - 3 * s ** 2 + 1) * p1 + (s ** 3 - 2 * s ** 2 + s) * t1 + (3 * s ** 2 - 2 * s ** 3) * p2 + (s ** 3 - s ** 2) * t2))
    return sortie


def tourner(points, angle, centre=(50, 50)):
    a, c = np.radians(angle), np.array(centre)
    r = np.array([[np.cos(a), -np.sin(a)], [np.sin(a), np.cos(a)]])
    return [tuple(r @ (np.array(p[:2]) - c) + c) + tuple(p[2:]) for p in points]


def disque(x, y, r):
    a = np.linspace(0, 2 * np.pi, 60, endpoint=False)
    return [(x + r * np.cos(b), y + r * np.sin(b)) for b in a]


METAL = bruit(12, (.4, 1), (1.5, 1))


class Toile:
    def __init__(self):
        self.c, self.a = np.zeros((N, N, 3)), np.zeros((N, N))

    def poser(self, rgb, m, ombre=1.6):
        """Pose une matière ; elle projette une ombre sur ce qu'il y a dessous."""
        a = gaussian_filter(m.astype(float), 1.0)
        if ombre:
            o = np.roll(gaussian_filter(m.astype(float), ombre * K * .7), (int(ombre * K * .8), int(ombre * K * .5)), (0, 1))
            self.c *= (1 - .75 * o * (1 - a))[..., None]
        self.c = self.c * (1 - a)[..., None] + rgb * a[..., None]
        self.a = np.maximum(self.a, a)

    def relief(self, m, matiere, bord, haut=1.0, bosse=0, base=.40, eclat=.5, ombre=1.6, grain=None, doux=.18):
        """Matière en relief : biseau de largeur ``bord`` ; ``bosse`` : relief ajouté (unités de la grille)."""
        d = distance_transform_edt(m) / K
        t = np.clip(d / bord, 0, 1)
        h = np.sin(t * np.pi / 2) * bord * .62 * haut + bosse
        h = gaussian_filter(h, doux * K)
        gy, gx = np.gradient(h, 1 / K)
        n = np.stack([-gx, -gy, np.ones_like(h)], -1)
        n /= np.linalg.norm(n, axis=-1, keepdims=True)
        dif = n @ LUMIERE
        demi = LUMIERE + (0, 0, 1)
        spec = np.clip(n @ (demi / np.linalg.norm(demi)), 0, 1) ** 26
        v = base + (dif - LUMIERE[2]) * .85 + eclat * (spec - .35) * .35
        if matiere is OR:                                       # reflets du métal : un ciel clair, une bande sombre
            v = v + .13 * np.sin((X * .45 + Y) * .30 + gx * 1.5) + .03 * METAL
        if grain is not None:
            v = v + grain
        v = v - .30 * np.clip(1 - d / .7, 0, 1)                # arête sombre au contour
        self.poser(rampe(v, matiere), m, ombre)

    def lueur(self, dessin, teinte, large, force):
        """Traits lumineux : le trait, et son halo."""
        halo = gaussian_filter(dessin, large * K)
        halo = halo / max(halo.max(), 1e-6)
        s = np.clip(dessin + halo * force, 0, 1)[..., None] * (self.a > .5)[..., None]
        self.c = 1 - (1 - self.c) * (1 - np.array(teinte) * s)

    def ecrire(self, nom):
        """Fin liseré sombre autour du dessin, pour le détacher du fond, puis réduction."""
        d = distance_transform_edt(self.a < .5) / K
        cerne = np.clip(1.5 - d, 0, 1) * .85
        a = np.maximum(self.a, cerne)
        c = self.c * self.a[..., None]
        p = np.concatenate([c, a[..., None]], -1).reshape(T, SUR, T, SUR, 4).mean((1, 3))
        al = p[..., 3:]
        p = np.concatenate([np.where(al > 1e-4, p[..., :3] / np.maximum(al, 1e-4), 0), al], -1)
        Image.fromarray((p * 255).round().clip(0, 255).astype("uint8"), "RGBA").save(os.path.join(DOSSIER, nom + ".png"))


def teintes(couleur):
    """Teintes de la pierre de l'utilisateur, de la plus sombre à la plus claire."""
    p = np.asarray(Image.open(os.path.join(DOSSIER, "touche_%s_%s.png" % (couleur, "haut" if couleur == "rouge" else "bas"))).convert("RGBA")).astype(float)
    y, x = np.mgrid[0:T, 0:T]
    c = p[(p[..., 3] > 250) & (np.hypot(x - T / 2, y - (T * .60 if couleur == "rouge" else T * .40)) < T * .17)][:, :3]
    c = c[np.argsort(c.sum(1))]
    q = [c[int(k * (len(c) - 1))] for k in (.02, .3, .6, .85, .985)]
    return [(k, tuple(v)) for k, v in zip((0, .3, .55, .8, 1), q)]


def pierre(t, facettes, pal, graine=1, nuages=.11):
    """Pierre taillée : chaque facette a sa lumière ; arêtes claires, nuages dans la masse. ``facettes`` : [(points, clarté), ...]"""
    m = masque(*(f for f, _ in facettes))
    v = np.zeros((N, N))
    im = Image.new("L", (N, N))
    d = ImageDraw.Draw(im)
    for f, clair in facettes:
        q = masque(f)
        cx, cy = np.mean(f, 0)
        v = np.where(q, clair + ((X - cx) * .5 - (Y - cy)) * .006, v)
        d.line([tuple(np.array(p) * K) for p in list(f) + [f[0]]], fill=255, width=max(1, int(.55 * K)))
    v = v + nuages * bruit(graine, (1.6, 1), (.7, .5)) * m
    t.poser(rampe(v, pal), m, 1.0)
    arete = gaussian_filter(np.asarray(im) / 255.0, 1.2) * m
    clair = np.array(pal[-1][1]) / 255
    t.c = t.c + (clair - t.c) * (arete * .55)[..., None]


def cabochon(t, x, y, rx, ry, pal, monture=1.3):
    """Petite pierre en losange dans sa monture d'or."""
    def los(k):
        return [(x, y - ry - k * 1.3), (x + rx + k, y), (x, y + ry + k * 1.3), (x - rx - k, y)]
    t.relief(masque(los(monture)), OR, 1.1, base=.55, ombre=1.0)
    h, d, b, g = los(0)
    c = (x, y)
    pierre(t, [([h, d, c], .45), ([d, b, c], .30), ([b, g, c], .62), ([g, h, c], .92)], pal)


def etoile(x, y, r):
    """Éclat de lumière sur une pierre."""
    dx, dy = np.abs(X - x), np.abs(Y - y)
    d = np.hypot(dx, dy)
    return np.clip(np.exp(-(d / (r * .22)) ** 2) + np.exp(-dx / (r * .035) - dy / (r * .38)) + np.exp(-dy / (r * .035) - dx / (r * .38)), 0, 1)


def trace(points, ep):
    """Trait d'épaisseur variable (pleins et déliés) : masque. ``ep`` : (début, milieu, fin)."""
    im = Image.new("L", (N, N))
    d = ImageDraw.Draw(im)
    p = np.array([q[:2] for q in points], float) * K
    s = np.linspace(0, 1, len(p))
    for (x, y), r in zip(p, np.interp(s, (0, .5, 1), ep) * K / 2):
        d.ellipse([x - r, y - r, x + r, y + r], fill=255)
    return np.asarray(im) > 127


def volute(x, y, angle, r, sens=1, tours=1.35):
    """Volute de feuillage : une tige qui s'enroule."""
    s = np.linspace(0, 1, 90)
    a = np.radians(angle) + sens * s * tours * 2 * np.pi
    ray = r * (1 - s) ** .75
    cx, cy = x + r * np.cos(np.radians(angle) + np.pi), y + r * np.sin(np.radians(angle) + np.pi)
    return list(zip(cx + ray * np.cos(a), cy + ray * np.sin(a)))


def grimoire(pal, vif):
    """Deuxième version (2026-12-28, « trop simpliste ») : cuir repoussé, encadrement ciselé, volutes, ferrures ajourées à pierres,
    grand médaillon central et sa pierre, deux cercles de runes, nerfs du dos dorés, tranche dorée, fermoir et signet."""
    t = Toile()
    cuir = peau(3)
    fils = np.exp(-(bruit(77, (2.2, 1)) / .045) ** 2) * np.clip(bruit(78, (6, 1)), 0, 1)       # craquelures où l'or affleure

    def tr(p):
        return tourner(p, -7)

    def or_(m, bord=1.2, base=.52, ombre=.7, **k):
        t.relief(m, OR, bord, base=base, ombre=ombre, **k)

    # signet de soie qui dépasse des pages
    t.relief(masque(courbe(tr([(58, 84, 1), (64, 84, 1), (65, 99, 1), (61.5, 95.5, 1), (58, 99, 1)]))), pal, 1.4, base=.42, ombre=.6)
    # plat du dessous, tranche des pages, plat du dessus
    t.relief(masque(courbe(tr([(18, 15, 1), (88, 15, 1), (88, 95, 1), (18, 95, 1)]))), CUIR, 1.8, base=.20, grain=cuir)
    v = X * np.sin(np.radians(7)) + Y * np.cos(np.radians(7))
    raies = .15 * np.sin(v * 7.5 + bruit(5, (1.2, 1)) * .5) + .10 * np.sin(v * 2.1)
    t.relief(masque(tr([(21, 14), (85, 14), (85, 92), (21, 92)])), PAGES, .9, base=.50, grain=raies, ombre=0)
    plat = masque(courbe(tr([(14, 6, 1), (82, 6, 1), (82, 86, 1), (14, 86, 1)])))
    t.relief(plat, CUIR, 2.6, base=.40, grain=cuir)
    t.c = t.c + (np.array((.62, .40, .20)) - t.c) * (fils * plat * .45)[..., None]
    # champ en creux du plat : le cuir y est plus sombre et teinté de la couleur de la pierre
    champ = masque(courbe(tr([(32, 13.5, 1), (75.5, 13.5, 1), (75.5, 78.5, 1), (32, 78.5, 1)])))
    dc = distance_transform_edt(champ) / K
    t.c *= (1 - .50 * champ * np.exp(-dc / 3.2) - .14 * champ)[..., None]
    c = np.array(tr([(53.7, 46)])[0])
    d, a = np.hypot(X - c[0], Y - c[1]), np.degrees(np.arctan2(Y - c[1], X - c[0])) + 7
    t.c = 1 - (1 - t.c) * (1 - np.array(vif) * (.30 * champ * np.exp(-(d / 17) ** 2))[..., None])
    # dos arrondi, nerfs dorés et petits fleurons entre eux
    t.relief(masque(courbe(tr([(11, 6, 1), (25, 6, 1), (25, 86, 1), (11, 86, 1)]))), CUIR, 7, haut=1.15, base=.42, grain=cuir, ombre=1.2)
    for y in (9.5, 82.5):
        or_(masque(tr([(10.8, y - .8), (25, y - .8), (25, y + .8), (10.8, y + .8)])), .8, .46, .4)
    for y in (20, 36, 56, 72):
        or_(masque(courbe(tr([(9.6, y - 2.6), (25.6, y - 2.6), (25.6, y + 2.6), (9.6, y + 2.6)]))), 2.6, .46, 1.2)
        t.c *= (1 - .55 * masque(tr([(10, y - .35), (25.4, y - .35), (25.4, y + .35), (10, y + .35)])))[..., None]
    for y in (28, 46, 64):
        or_(masque(tr([(17.5, y - 3.4), (20, y), (17.5, y + 3.4), (15, y)])), 1.2, .55, .4)
    # encadrement : un jonc, un filet perlé, un jonc fin
    def cadre(m1, m2, bord, base):
        x0, y0, x1, y1 = 28.5, 10, 79, 82
        e = tr([(x0 + m1, y0 + m1), (x1 - m1, y0 + m1), (x1 - m1, y1 - m1), (x0 + m1, y1 - m1)])
        i = tr([(x0 + m2, y0 + m2), (x1 - m2, y0 + m2), (x1 - m2, y1 - m2), (x0 + m2, y1 - m2)])
        or_(masque(e, trous=[i]), bord, base, .5)
    cadre(0, 1.35, .75, .50)
    cadre(3.3, 3.95, .40, .46)
    perles = [(x, y) for x in np.arange(31.5, 77, 2.05) for y in (12.3, 79.7)] + [(x, y) for y in np.arange(14.3, 79, 2.05) for x in (30.8, 76.7)]
    or_(masque(*[tr(disque(x, y, .62)) for x, y in perles]), .6, .56, .3)
    # volutes de feuillage dans les quatre angles du champ
    for sx, sy in ((1, 1), (-1, 1), (1, -1), (-1, -1)):
        def pose(p):
            return tr([(53.7 + (q[0] - 53.7) * sx, 46 + (q[1] - 46) * sy) for q in p])
        for v_ in (volute(45.2, 17.4, -60, 3.5, 1, 1.15), volute(36.2, 26.4, 150, 3.0, -1, 1.1), volute(51.0, 16.8, -80, 2.1, 1, 1.0)):
            or_(trace(pose(v_), (1.5, 1.0, .9)), .55, .56, .5)
    # deux cercles de runes, gravés puis allumés
    def rayon(r, l):
        return np.exp(-((d - r) / l) ** 2)
    trait = rayon(20.2, .40) + rayon(15.2, .34)
    g = np.random.default_rng(21)
    for k in range(16):
        b = 22.5 * k
        u = ((a - b + 180) % 360 - 180) * np.pi / 180 * 17.7
        w = d - 17.7
        for _ in range(3):                                      # chaque rune : trois traits droits
            p, q = g.choice([-1.0, 0, 1.0], 2) * 1.15, g.choice([-1.0, 0, 1.0], 2) * 1.5
            v0, v1 = np.array((p[0], q[0])), np.array((p[1], q[1] if q[1] != q[0] else -q[0] + .7))
            e = v1 - v0
            s = np.clip(((u - v0[0]) * e[0] + (w - v0[1]) * e[1]) / max(e @ e, 1e-6), 0, 1)
            trait = np.maximum(trait, .95 * np.exp(-(np.hypot(u - v0[0] - s * e[0], w - v0[1] - s * e[1]) / .34) ** 2))
    t.c *= (1 - .55 * gaussian_filter(np.clip(trait, 0, 1), .5 * K))[..., None]
    t.lueur(np.clip(trait, 0, 1) * champ, vif, 1.3, .75)
    # médaillon : étoile à huit pointes, anneau torsadé, grande pierre taillée
    etoile8 = []
    for k in range(32):
        r = {0: 15.6 if k % 8 == 0 else 12.6, 1: 8.6, 2: 9.9, 3: 8.6}[k % 4]
        b = np.radians(k * 11.25 - 97)
        etoile8.append((c[0] + r * np.cos(b), c[1] + r * np.sin(b)))
    or_(masque(etoile8), 1.7, .50, 1.6)
    anneau = (d < 8.9) & (d > 6.3)
    t.relief(anneau, OR, 1.3, base=.56, bosse=.35 * np.sin(np.radians(a) * 22 + d * 1.6), ombre=.9)
    t.poser(np.broadcast_to(np.array(pal[0][1]) / 255 * .25, (N, N, 3)).copy(), d < 6.3, 0)
    ext = [(c[0] + 6.4 * np.cos(np.radians(k * 45 - 74.5)), c[1] + 6.4 * np.sin(np.radians(k * 45 - 74.5))) for k in range(8)]
    tab = [(c[0] + 3.3 * np.cos(np.radians(k * 45 - 52)), c[1] + 3.3 * np.sin(np.radians(k * 45 - 52))) for k in range(8)]
    fac = [(tab, .30)]
    for k in range(8):
        lum = .42 - .36 * np.cos(np.radians(k * 45 - 52 - 45)) + (.10 if k % 2 else -.06)
        fac.append(([ext[k], ext[(k + 1) % 8], tab[k]], float(np.clip(lum + .02, .04, .90))))
        fac.append(([tab[k - 1], tab[k], ext[k]], float(np.clip(lum - .14, .02, .85))))
    pierre(t, fac, pal, 8, .05)
    # braise au fond de la pierre, éclat vif en haut à gauche
    m = d < 6.3
    t.c = 1 - (1 - t.c) * (1 - np.array(vif) * (m * .85 * np.exp(-(((X - c[0] - 2.2) / 2.6) ** 2 + ((Y - c[1] - 2.6) / 2.2) ** 2)))[..., None])
    # ferrures d'angle ajourées, avec leur petite pierre et leurs rivets
    for ox, oy, sx, sy in ((26.5, 5, 1, 1), (83, 5, -1, 1), (26.5, 87, 1, -1), (83, 87, -1, -1)):
        def coin(p):
            return tr([(ox + q[0] * sx, oy + q[1] * sy) + tuple(q[2:]) for q in p])
        corps = [(0, 0, 1), (22, 0, 1), (18.6, 3.6), (19.2, 6.4, 1), (14.4, 5.6), (11.6, 8.4, 1), (12.2, 12.2, 1), (8.4, 11.6, 1), (5.6, 14.4), (6.4, 19.2, 1), (3.6, 18.6), (0, 22, 1)]
        jour = [[(11.4, 2.4), (15.4, 2.2, 1), (13.4, 3.9)], [(2.4, 11.4), (2.2, 15.4, 1), (3.9, 13.4)]]
        or_(masque(courbe(coin(corps)), trous=[courbe(coin(j)) for j in jour]), 1.9, .52, 1.5)
        cabochon(t, *coin([(6.0, 6.0)])[0], 1.9, 2.5, pal, .85)
        or_(masque(coin(disque(18.6, 1.9, .85)), coin(disque(1.9, 18.6, .85))), .8, .66, .4)
    # fleurons au milieu des grands côtés
    for y, s in ((6.6, 1), (85.4, -1)):
        f = [(46, 0, 1), (61.4, 0, 1), (59, 2.6), (56.6, 3.4, 1), (55.4, 6.6), (53.7, 11.2, 1), (52, 6.6), (50.8, 3.4, 1), (48.4, 2.6)]
        or_(masque(courbe(tr([(p[0], y + p[1] * s) + tuple(p[2:]) for p in f]))), 1.6, .54, 1.2)
        cabochon(t, *tr([(53.7, y + 3.6 * s)])[0], 1.25, 1.8, pal, .6)
    # fermoir : sangle de cuir, plaque ciselée, pierre
    t.relief(masque(courbe(tr([(74, 42.5, 1), (90, 42.5, 1), (90, 50.5, 1), (74, 50.5, 1)]))), CUIR, 2.0, base=.50, grain=cuir, ombre=1.4)
    f = [(66.5, 46.5, 1), (71, 42.4), (72.6, 38.4, 1), (76, 40.6), (80, 38.8, 1), (82, 41.4), (86.4, 40.6, 1), (86.4, 52.4, 1), (82, 51.6), (80, 54.2, 1), (76, 52.4), (72.6, 54.6, 1), (71, 50.6)]
    or_(masque(courbe(tr(f))), 1.9, .52, 1.4)
    or_(masque(courbe(tr([(85.4, 41, 1), (90.6, 41), (90.6, 52), (85.4, 52, 1)]))), 2.4, .50, .9)
    for y in (44.6, 48.4):
        t.c *= (1 - .55 * masque(tr([(85.4, y - .3), (91, y - .3), (91, y + .3), (85.4, y + .3)])))[..., None]
    cabochon(t, *tr([(77, 46.5)])[0], 2.7, 3.7, pal, 1.0)
    t.lueur(etoile(c[0] - 2.3, c[1] - 2.7, 8.5), (1, .97, .94), .7, .15)
    t.lueur(etoile(*(np.array(tr([(76.3, 45)])[0])), 3.6), (1, .97, .94), .4, .1)
    return t


def cristal(pal, vif):
    t = Toile()
    # monture : quatre branches creusées, à pointes
    q = [(50, 2, 1), (55, 14), (66, 14, 1), (66.5, 25), (79, 27, 1), (78, 40), (94, 50, 1), (78, 60), (79, 73, 1), (66.5, 75), (66, 86, 1), (55, 86),
         (50, 98, 1), (45, 86), (34, 86, 1), (33.5, 75), (21, 73, 1), (22, 60), (6, 50, 1), (22, 40), (21, 27, 1), (33.5, 25), (34, 14, 1), (45, 14)]
    trou = courbe([(50, 11, 1), (62.5, 27), (72, 50, 1), (62.5, 73), (50, 89, 1), (37.5, 73), (28, 50, 1), (37.5, 27)])
    t.relief(masque(courbe(q), trous=[trou]), OR, 2.2, base=.50)
    # sillon émaillé au milieu de la monture
    d = distance_transform_edt(masque(courbe(q), trous=[trou])) / K
    t.poser(rampe(.25 + .25 * METAL * .3 + (50 - X) * .004, CUIR), d > 2.9, 0)
    fond = masque(trou)
    t.poser(np.broadcast_to(np.array(pal[0][1]) / 255 * .35, (N, N, 3)).copy(), fond, 0)
    # le cristal
    H, B, G, D = (50, 12), (50, 88), (31, 49), (69, 49)
    a, b, c, d, e = (43, 38), (56, 34), (59, 55), (47, 63), (39, 52)
    pierre(t, [([H, a, G], .50), ([H, b, a], .78), ([H, D, b], .28), ([b, D, c], .16), ([a, b, c, d, e], .44), ([a, e, G], .62), ([G, e, B], .16),
               ([e, d, B], .40), ([d, c, B], .66), ([c, D, B], .10)], pal, 4)
    m = masque([H, D, B, G])
    lum = np.exp(-(((X - 52) / 9) ** 2 + ((Y - 66) / 13) ** 2)) * m
    t.c = 1 - (1 - t.c) * (1 - np.array(vif) * (lum * .45)[..., None])
    t.lueur(etoile(45, 33, 15), (1, .95, .93), .9, .12)
    for x, y in ((50, 9), (50, 91)):
        cabochon(t, x, y, 2.5, 3.6, pal, 1.6)
    for x in (16.5, 83.5):
        t.relief(masque(disque(x, 50, 5.6)), OR, 1.7, base=.50)
        t.relief(masque(disque(x, 50, 3.2)), pal, 3.4, base=.45, ombre=.6)
    return t


def besace(pal, vif):
    t = Toile()
    cuir = peau(9)
    def ech(p):
        return [(50 + (q[0] - 50) * .90, 9 + (q[1] - 23) * 1.16) + tuple(q[2:]) for q in p]
    def relief(forme, *a, trous=(), **k):
        t.relief(masque(ech(forme), trous=[ech(q) for q in trous]), *a, **k)
    # sangles de côté, passées dans leurs anneaux
    for s in (1, -1):
        def cote(p):
            return [(50 + (q[0] - 50) * s, q[1]) + tuple(q[2:]) for q in p]
        relief(courbe(cote([(3, 47, 1), (11, 45, 1), (11, 76), (7, 83, 1), (2, 76)])), CUIR, 2.2, base=.50, grain=cuir)
        relief(cote(disque(9, 43, 5.8)), OR, 1.6, base=.52, trous=[cote(disque(9, 43, 2.9))])
        relief(cote([(1, 58), (12, 58), (12, 63), (1, 63)]), OR, 1.6, base=.52)
    # corps, avec un pli de chaque côté
    corps = courbe([(17, 32), (50, 29), (83, 32), (89, 52), (91, 78), (83, 93), (50, 96), (17, 93), (9, 78), (11, 52)])
    plis = -1.3 * np.exp(-((X - 29 + (Y - 60) * .05) / 1.2) ** 2) - 1.3 * np.exp(-((X - 71 - (Y - 60) * .05) / 1.2) ** 2)
    relief(corps, CUIR, 8, haut=.9, bosse=plis, base=.40, grain=cuir)
    # rabat et sa couture
    rabat = ech(courbe([(13, 27), (50, 23), (87, 27), (91, 46), (81, 59), (62, 65), (50, 69), (38, 65), (19, 59), (9, 46)]))
    m = masque(rabat)
    d = distance_transform_edt(m) / K
    t.relief(m, CUIR, 7, haut=.8, bosse=-.7 * np.exp(-((d - 4.2) / .5) ** 2), base=.50, grain=cuir, ombre=2.6)
    couture = np.exp(-((d - 4.2) / .42) ** 2) * (np.sin(np.arctan2(Y - 34, (X - 50) * .55) * 34) > -.1) * m
    t.c = t.c + (np.array((.72, .55, .32)) - t.c) * (couture * .7)[..., None]
    # ferrures
    for s in (1, -1):
        def cote(p):
            return [(50 + (q[0] - 50) * s, q[1]) + tuple(q[2:]) for q in p]
        relief(courbe(cote([(9, 72, 1), (9, 85), (17, 94), (32, 96.5, 1), (28, 90), (23, 89, 1), (20, 84, 1), (16, 82, 1), (15, 77)])), OR, 2.0, base=.50)
        relief(cote(disque(17.5, 88.6, 1.7)), OR, 1.4, base=.66, ombre=.5)
        relief(courbe(cote([(11, 27.5, 1), (22, 25.5, 1), (21, 31), (26, 35, 1), (20, 37), (17, 43, 1), (14, 37), (9.5, 38, 1)])), OR, 1.8, base=.52)
    # sangle et boucle
    relief(courbe([(43, 45, 1), (57, 45, 1), (57, 83), (50, 89, 1), (43, 83)]), CUIR, 2.2, base=.58, grain=cuir)
    e = courbe([(36.5, 57, 1), (43, 58.5), (50, 55, 1), (57, 58.5), (63.5, 57, 1), (62.5, 67), (63.5, 77, 1), (57, 75.5), (50, 79, 1), (43, 75.5), (36.5, 77, 1), (37.5, 67)])
    relief(e, OR, 2.0, base=.55, trous=[courbe([(43, 62.5, 1), (57, 62.5, 1), (57, 71.5, 1), (43, 71.5, 1)])])
    relief([(48.5, 59), (51.5, 59), (51.5, 74), (48.5, 74)], OR, 1.4, base=.60, ombre=.8)
    # ornement du rabat
    relief(courbe([(50, 20, 1), (54, 28), (62, 26, 1), (60, 33), (67, 37, 1), (57, 41), (50, 53, 1), (43, 41), (33, 37, 1), (40, 33), (38, 26, 1), (46, 28)]), OR, 2.0, base=.52)
    x, y = ech([(50, 35.5)])[0]
    cabochon(t, x, y, 4.8, 7.2, pal, 1.2)
    t.lueur(etoile(x - 1.6, y - 2.8, 8), (1, .95, .92), .8, .1)
    return t


def croix(pal, vif):
    """Croix des cases à cocher : quatre lames taillées dans la pierre, serties d'un filet d'or."""
    t = Toile()
    def point(angle, r, w=0.0):
        a = np.radians(angle)
        return (50 + r * np.cos(a) - w * np.sin(a), 50 + r * np.sin(a) + w * np.cos(a))
    lames, contour = [], []
    for a, clair in ((-135, (.95, .62)), (-45, (.72, .40)), (45, (.42, .16)), (135, (.55, .80))):
        g, d, b = point(a - 45, 12), point(a + 45, 12), point(a, 56)
        p, q = point(a, 27, -12), point(a, 27, 12)
        lames += [([(50, 50), g, p, b], clair[0]), ([(50, 50), b, q, d], clair[1])]
        contour += [g, p, b, q]
    m = masque(contour)
    t.relief(distance_transform_edt(~m) / K < 3.0, OR, 2.2, base=.60, ombre=1.0)
    pierre(t, lames, pal, 6, .02)
    t.lueur(etoile(41, 40, 20), (1, .95, .93), .9, .12)
    return t


if __name__ == "__main__":
    for couleur, vif in (("rouge", (1.0, .16, .12)), ("bleu", (.16, .42, 1.0))):
        pal = teintes(couleur)
        for nom, dessin in (("magie", grimoire), ("caracteristiques", cristal), ("inventaire", besace)):
            dessin(pal, vif).ecrire("menu_%s_%s" % (nom, couleur))
        croix(pal, vif).ecrire("croix_" + couleur)
