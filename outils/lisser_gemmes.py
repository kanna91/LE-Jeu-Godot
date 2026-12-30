"""Version lisse des gemmes de l'utilisateur (demande du 2026-12-28), calculée depuis leurs pixels exacts, sans rien redessiner.

Entrée : C:/ia image/asset divers et varier/menu déroulant/{rouge,bleu}/slider-knob.png (17 x 17).
Sortie : images/interface/gemmes/{rouge,bleu}.png (544 x 544), réduites par le jeu (Ui.gemme).

Chaque carré appartient à une matière (contour noir, anneau d'or, pierre, reflet coloré, reflet blanc). Les ronds en escalier
redeviennent les cercles de même surface ; à l'intérieur, les couleurs des carrés se fondent les unes dans les autres. Une correction répétée ramène
ensuite la moyenne de chaque carré vers la couleur d'origine. Le script affiche l'écart final.
    python outils/lisser_gemmes.py
"""
import os
import numpy as np
from PIL import Image

ICI = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
N, F = 17, 32
T = N * F
yy, xx = np.mgrid[0:T, 0:T]
X, Y = (xx.ravel() + .5) / F, (yy.ravel() + .5) / F
CX, CY = [q.ravel() + .5 for q in np.meshgrid(np.arange(N), np.arange(N))]


def noyau(radial, tangent):
    """Poids de chaque carré pour chaque point : plus étalé le long du cercle que vers le centre."""
    p = np.empty((T * T, N * N), "float32")
    r = np.hypot(X - 8.5, Y - 8.5) + 1e-6
    ux, uy = (X - 8.5) / r, (Y - 8.5) / r
    # Près du centre, aucune direction n'a de sens : le noyau redevient rond
    t = radial + (tangent - radial) * np.clip(r / 4, 0, 1)
    for k in range(N * N):
        dx, dy = CX[k] - X, CY[k] - Y
        p[:, k] = np.exp(-((dx * ux + dy * uy) / radial) ** 2 / 2 - ((dx * uy - dy * ux) / t) ** 2 / 2)
    return p


OR, PIERRE, REFLET = noyau(.40, 1.45), noyau(.55, .80), noyau(.62, .62)


def disque(masque, net=.10):
    """Le cercle dont ces carrés sont la version en pixels : même centre, même surface."""
    rayon = np.sqrt(masque.sum() / np.pi)
    return np.clip((rayon - np.hypot(X - 8.5, Y - 8.5)) / net + .5, 0, 1)


def bord(masque, noy, seuil=.5, net=.10):
    """Masque lissé, au bord net (transition d'une fraction de carré)."""
    m = noy @ masque.astype("float32") / noy.sum(1)
    return np.clip((m - seuil) / net + .5, 0, 1)


def champ(coul, masque, noy):
    q = noy * masque.astype("float32")
    return (q @ coul) / np.maximum(q.sum(1), 1e-9)[:, None]


def moyenne(img):
    return img.reshape(N, F, N, F, -1).mean((1, 3)).reshape(N * N, -1)


# Épaisseur de l'anneau d'or par rapport à l'original (demandes de l'utilisateur, 2026-12-28 : moitié moins, puis encore moitié
# moins, et plus de contour noir). 1.0 = épaisseur fidèle. La gemme garde sa taille : l'or va jusqu'au bord, la pierre grandit, avec ses
# reflets, pour prendre la place libérée.
ANNEAU = .25


def affiner(img, r_plein, r_or, r_pierre):
    """Resserre l'anneau vers l'extérieur : chaque point va chercher sa couleur au bon rayon de l'image fidèle."""
    neuf = r_plein - (r_or - r_pierre) * ANNEAU
    r = np.hypot(X - 8.5, Y - 8.5)
    source = np.interp(r, [0, neuf, r_plein], [0, r_pierre, r_or - .08])     # jamais jusqu'au contour noir
    k = source / np.maximum(r, 1e-6)
    x, y = ((8.5 + (X - 8.5) * k) * F - .5).clip(0, T - 1.001), ((8.5 + (Y - 8.5) * k) * F - .5).clip(0, T - 1.001)
    i, j = x.astype(int), y.astype(int)
    fx, fy = (x - i)[:, None], (y - j)[:, None]
    q = img.reshape(T, T, -1).astype("float32")
    fin = (q[j, i] * (1 - fx) + q[j, i + 1] * fx) * (1 - fy) + (q[j + 1, i] * (1 - fx) + q[j + 1, i + 1] * fx) * fy
    fin[:, 3] = np.clip((r_plein - r) / .10 + .5, 0, 1) * 255
    return fin


def lisser(chemin):
    a = np.array(Image.open(chemin).convert("RGBA")).reshape(-1, 4).astype("float32")
    c, plein = a[:, :3], a[:, 3] > 0
    noir = plein & (c.sum(1) == 0)
    dore = plein & ~noir & (c[:, 0] > c[:, 2]) & (c[:, 1] > c[:, 2])
    pierre = plein & ~noir & ~dore
    blanc = pierre & (c.min(1) > 200)
    haut = CY < 7.4
    teinte = pierre & ~blanc & haut & (c.max(1) > 70)          # les deux carrés de couleur collés au reflet blanc
    fond = pierre & ~blanc & ~teinte
    alpha = disque(plein)
    m_or, m_pierre = disque(~noir & plein), disque(pierre)
    m_teinte, m_blanc = bord(teinte | blanc, REFLET, .33, .14), bord(blanc, REFLET, .27, .12)
    cible = c.copy()
    marge = np.where(dore, 45, np.where(fond & (c.max(1) > 90), 40, np.where(fond, 6, 0)))[:, None]   # correction permise
    for _ in range(12):
        img = np.zeros((T * T, 3), "float32")
        for masque, zone, noy in ((m_or, dore, OR), (m_pierre, fond, PIERRE), (m_teinte, teinte, REFLET), (m_blanc, blanc, REFLET)):
            img += (np.clip(champ(cible, zone, noy), 0, 255) - img) * masque[:, None]
        ecart = c - moyenne(img)
        cible = np.clip(cible + ecart * .5 * plein[:, None], np.maximum(c - marge, 0), c + marge)
    sortie = [np.concatenate([q, alpha[:, None] * 255], 1).round().clip(0, 255).astype("uint8").reshape(T, T, 4) for q in (img,)]
    r_or, r_pierre = np.sqrt((~noir & plein).sum() / np.pi), np.sqrt(pierre.sum() / np.pi)
    r_plein = np.sqrt(plein.sum() / np.pi)
    fins = [affiner(q, r_plein, r_or, r_pierre).round().clip(0, 255).astype("uint8").reshape(T, T, 4) for q in sortie]
    print("diamètre de la pierre : %.2f carrés sur 17" % (2 * (r_plein - (r_or - r_pierre) * ANNEAU)))
    return sortie[0], fins[0], a


if __name__ == "__main__":
    dossier = os.path.join(ICI, "images", "interface", "gemmes")
    os.makedirs(dossier, exist_ok=True)
    for nom in ("rouge", "bleu"):
        fidele, img, a = lisser(os.path.join("C:/ia image/asset divers et varier/menu déroulant", nom, "slider-knob.png"))
        Image.fromarray(img, "RGBA").save(os.path.join(dossier, nom + ".png"))
        p = a[:, 3] > 0
        m = moyenne(fidele.astype("float32"))
        e = np.abs(m[p, :3] - a[p, :3])
        print(f"{nom} : écart moyen avant affinage de l'anneau {e.mean():.1f} / 255, 95 % des valeurs sous {np.percentile(e, 95):.0f}, maximum {e.max():.0f}")
