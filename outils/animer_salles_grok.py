"""Anime les salles du jeu une par une avec Grok Bot (application de bureau), en contrôlant la qualité.

Demande de l'utilisateur (2026-11-15) : un outil qui regarde toutes les salles non animées, demande à Grok Bot de les
animer une par une (surtout les flammes et les particules), compare chaque résultat aux salles de référence avant de
le valider et de passer à la suivante, et lui demande de recommencer si ce n'est pas ce qu'on attend.

Déroulement, pour chaque salle sans ``decor_video`` (donnees/salles_peintes/*.json) :
1. son image fixe (celle sur laquelle le sol et les sorties sont tracés) est copiée dans DOSSIER/<id>/ ;
2. un message est écrit dans la fenêtre « Grok Bot » (fenêtre mise au premier plan, clic dans la zone de saisie,
   coller, Entrée) : image à animer, exemples réussis (les grandes salles animées), consignes, chemin du fichier
   à écrire ;
3. l'outil attend que la vidéo apparaisse (taille stable) ; sans rien après ATTENTE minutes, il relance Grok une fois ;
4. la vidéo est jugée par ``outils/qualite_animation.py`` (bornes tirées des références) ; une planche de contrôle est
   écrite à côté (image fixe | vidéo | ce qui bouge, flammes en rouge) ;
5. bonne : convertie en Theora dans ``images/salles_peintes/<id>/decor.ogv`` et ajoutée au .json (``decor_video``) ;
   mauvaise : Grok reçoit les raisons du refus et recommence, jusqu'à MAX_TENTATIVES essais, puis la salle est
   marquée « échec » et l'outil passe à la suivante.
L'avancement est gardé dans DOSSIER/etat.json (on peut arrêter et relancer) et raconté dans DOSSIER/journal.txt.

Usage (depuis le dossier godot) :
    python outils/animer_salles_grok.py --liste            # salles à animer et état
    python outils/animer_salles_grok.py --calibrer         # capture de Grok Bot avec l'endroit où l'outil clique
    python outils/animer_salles_grok.py --simuler [--une ID]  # écrit les messages sans rien envoyer
    python outils/animer_salles_grok.py [--dossier DOSSIER] [--une ID] [--filtre grande] [--max N]
                                        [--attente MIN] [--tentatives N]
    (DOSSIER : seulement les salles dont l'image d'origine vient de ce dossier, entre guillemets)
    python outils/animer_salles_grok.py --evaluer ID       # rejuge le dernier essai d'une salle
    python outils/animer_salles_grok.py --rebrancher       # remet decor_video aux salles validées (après un import)

Pendant l'envoi d'un message (quelques secondes), l'outil se sert de la souris et du clavier : ne pas y toucher.
Arrêt d'urgence : envoyer la souris dans un coin de l'écran (sécurité de pyautogui) ou Ctrl+C dans la console.
"""
import argparse
import datetime
import glob
import json
import os
import shutil
import sys
import time

ICI = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ICI, "outils"))
import qualite_animation as qualite  # noqa: E402

DONNEES = os.path.join(ICI, "donnees", "salles_peintes")
IMAGES = os.path.join(ICI, "images", "salles_peintes")
DOSSIER = r"C:\ia image\Salle de donjon\animations_grok"
TITRE_FENETRE = "Grok Bot"
MAX_TENTATIVES = 3
ATTENTE = 40            # minutes avant de relancer Grok, puis autant avant d'abandonner l'essai
SONDAGE = 10            # secondes entre deux regards dans le dossier
# Tailles (2026-11-15, demande de l'utilisateur : « que les images soient grandes pour éviter d'avoir à les
# remodifier par la suite ») : Grok reçoit l'image agrandie par IA (Swin2SR, comme les fond_hd) et rend une vidéo de
# cette taille, gardée telle quelle dans DOSSIER ; le jeu en reçoit une copie à TAILLE_JEU (celle des images nettes).
TAILLE_DEMANDEE = (1536, 1024)
TAILLE_JEU = (1152, 768)
# Zone de saisie de Grok Bot : au milieu, à SAISIE_BAS pixels du bas de la fenêtre (à vérifier avec --calibrer)
SAISIE_BAS = 48


# ---------------------------------------------------------------------------
# Inventaire et état
# ---------------------------------------------------------------------------

def salles_a_animer(dossier_source=""):
    """[(id, image fixe)] des salles sans décor animé, dans l'ordre des noms ; avec ``dossier_source``, seulement
    celles dont l'image d'origine (champ « source » du .json) est dans ce dossier."""
    noms = set(os.listdir(dossier_source)) if dossier_source else None
    resultat = []
    for f in sorted(glob.glob(os.path.join(DONNEES, "*.json"))):
        with open(f, encoding="utf8") as h:
            d = json.load(h)
        video = d.get("decor_video", "")
        if video and os.path.isfile(os.path.join(ICI, video)):
            continue
        if noms is not None and os.path.basename(str(d.get("source", ""))) not in noms:
            continue
        fond = os.path.join(ICI, d.get("fond", ""))
        if d.get("fond") and os.path.isfile(fond):
            resultat.append((os.path.basename(f)[:-5], fond))
    return resultat


def image_grande(image, sortie):
    """Image fixe agrandie à TAILLE_DEMANDEE (Swin2SR × 4 sur la carte graphique, puis réduite), faite une fois."""
    if os.path.isfile(sortie):
        return sortie
    from PIL import Image
    import importer_grandes_salles as igs
    igs.TAILLE_HD = TAILLE_DEMANDEE
    igs.agrandir([Image.open(image).convert("RGB")])[0].save(sortie)
    return sortie


def lire_etat():
    chemin = os.path.join(DOSSIER, "etat.json")
    if os.path.isfile(chemin):
        with open(chemin, encoding="utf8") as f:
            return json.load(f)
    return {}


def ecrire_etat(etat):
    os.makedirs(DOSSIER, exist_ok=True)
    with open(os.path.join(DOSSIER, "etat.json"), "w", encoding="utf8") as f:
        json.dump(etat, f, ensure_ascii=False, indent=1)


def noter(texte):
    ligne = "%s  %s" % (datetime.datetime.now().strftime("%Y-%m-%d %H:%M:%S"), texte)
    print(ligne, flush=True)
    os.makedirs(DOSSIER, exist_ok=True)
    with open(os.path.join(DOSSIER, "journal.txt"), "a", encoding="utf8") as f:
        f.write(ligne + "\n")


# ---------------------------------------------------------------------------
# Grok Bot (fenêtre de l'application)
# ---------------------------------------------------------------------------

class GrokBot:
    def __init__(self, simuler=False):
        self.simuler = simuler

    def fenetre(self):
        import win32gui
        trouvees = []
        win32gui.EnumWindows(lambda h, _: trouvees.append(h) if win32gui.GetWindowText(h) == TITRE_FENETRE else None, None)
        if not trouvees:
            raise RuntimeError("fenêtre « %s » introuvable : lancer Grok Bot" % TITRE_FENETRE)
        return trouvees[0]

    def activer(self):
        """Met Grok Bot au premier plan (restaurée si réduite) ; renvoie (fenêtre, rectangle)."""
        import win32con
        import win32gui
        import pyautogui
        h = self.fenetre()
        if win32gui.IsIconic(h):
            win32gui.ShowWindow(h, win32con.SW_RESTORE)
            time.sleep(0.8)
        pyautogui.press("alt")  # Windows n'accepte SetForegroundWindow qu'après une touche
        try:
            win32gui.SetForegroundWindow(h)
        except Exception:
            win32gui.ShowWindow(h, win32con.SW_SHOW)
            win32gui.SetForegroundWindow(h)
        time.sleep(0.6)
        return h, win32gui.GetWindowRect(h)

    def capturer(self, chemin):
        from PIL import ImageGrab
        _, (x0, y0, x1, y1) = self.activer()
        ImageGrab.grab(bbox=(x0, y0, x1, y1), all_screens=True).save(chemin)
        return chemin

    def point_saisie(self, rect):
        x0, y0, x1, y1 = rect
        return (x0 + x1) // 2, y1 - SAISIE_BAS

    def envoyer(self, texte, dossier_captures):
        """Écrit ``texte`` dans Grok Bot et l'envoie ; captures avant et après l'envoi dans ``dossier_captures``."""
        os.makedirs(dossier_captures, exist_ok=True)
        horodatage = datetime.datetime.now().strftime("%H%M%S")
        with open(os.path.join(dossier_captures, "message_%s.txt" % horodatage), "w", encoding="utf8") as f:
            f.write(texte)
        if self.simuler:
            print("----- message (simulation, rien d'envoyé) -----\n" + texte + "\n-----")
            return
        import pyautogui
        import pyperclip
        import win32gui
        pyautogui.FAILSAFE = True
        avant = win32gui.GetForegroundWindow()
        _, rect = self.activer()
        x, y = self.point_saisie(rect)
        pyautogui.click(x, y)
        time.sleep(0.3)
        pyperclip.copy(texte)
        pyautogui.hotkey("ctrl", "v")
        time.sleep(0.8)
        self.capturer(os.path.join(dossier_captures, "grok_%s_avant_envoi.png" % horodatage))
        pyautogui.press("enter")
        time.sleep(2.0)
        self.capturer(os.path.join(dossier_captures, "grok_%s_apres_envoi.png" % horodatage))
        try:  # rend la main à la fenêtre d'avant
            if avant and avant != self.fenetre():
                win32gui.SetForegroundWindow(avant)
        except Exception:
            pass


# ---------------------------------------------------------------------------
# Messages
# ---------------------------------------------------------------------------

def exemples():
    lignes = []
    for video, image in qualite.PAIRES_REFERENCE:
        lignes.append("- %s → %s" % (os.path.normpath(os.path.join(qualite.REFERENCES, image)),
                                      os.path.normpath(os.path.join(qualite.REFERENCES, video))))
    return "\n".join(lignes)


CONSIGNES = """Ce que je veux :
- animer surtout les FLAMMES (torches, braseros, bougies, foyers : elles dansent, leur lumière vacille un peu autour
  d'elles) et les PARTICULES (poussière, braises, cendres qui flottent doucement dans l'air, comme dans les exemples) ;
- s'il y a des rayons de lumière, de la brume ou de l'eau, ils peuvent bouger très doucement ;
- tout le reste reste parfaitement immobile : pas de mouvement de caméra, pas de zoom, pas de recadrage, pas de
  changement de couleurs, de lumière générale ni de décor. Chaque image de la vidéo doit se superposer exactement à
  l'image fixe (le jeu trace le sol et les passages sur l'image fixe) ;
- même taille que l'image donnée (1536 × 1024), 24 images par seconde, au moins 20 secondes, en boucle sans saut
  (la dernière image raccorde avec la première) ;
- aussi nette que l'image fixe."""


def message_demande(ident, image, sortie, rang, total):
    return """Bonjour Grok ! Nouvelle animation de salle pour mon jeu (salle « %s », %d sur %d).

Image à animer : %s

Exemples réussis à imiter pour le style du mouvement (image fixe → animation, en 768 × 512 ; la tienne doit être
en 1536 × 1024) :
%s

%s

Enregistre la vidéo en MP4 (H.264) exactement ici : %s
Quand le fichier est écrit, réponds simplement « TERMINÉ %s ».""" % (
        ident, rang, total, image, exemples(), CONSIGNES, sortie, ident)


def message_refus(ident, essai, raisons, sortie):
    return """La vidéo %s (salle « %s ») n'est pas acceptée, voici pourquoi :
%s

Refais-la en corrigeant ces points. Rappel :
%s

Enregistre la nouvelle vidéo en MP4 exactement ici : %s
Quand le fichier est écrit, réponds simplement « TERMINÉ %s ».""" % (
        essai, ident, "\n".join("- " + r for r in raisons), CONSIGNES, sortie, ident)


def message_relance(ident, sortie):
    return ("Où en es-tu de l'animation de la salle « %s » ? J'attends le fichier ici : %s "
            "(MP4, 1536 × 1024, 24 images/s, au moins 20 s, en boucle). Réponds « TERMINÉ %s » quand il est écrit."
            % (ident, sortie, ident))


# ---------------------------------------------------------------------------
# Attente, jugement, branchement
# ---------------------------------------------------------------------------

def attendre_video(chemin, minutes):
    """Vrai quand ``chemin`` existe, a une taille stable et se lit comme une vidéo ; faux après ``minutes``."""
    import imageio_ffmpeg
    fin = time.time() + minutes * 60
    taille = -1
    while time.time() < fin:
        if os.path.isfile(chemin):
            t = os.path.getsize(chemin)
            if t > 0 and t == taille:
                try:
                    lecteur = imageio_ffmpeg.read_frames(chemin)
                    lecteur.__next__()
                    lecteur.close()
                    return True
                except Exception:
                    pass
            taille = t
        time.sleep(SONDAGE)
    return False


def juger(ident, video, image):
    m = qualite.mesurer(video, image)
    raisons = qualite.juger(m, taille_min=TAILLE_DEMANDEE)
    planche = os.path.splitext(video)[0] + "_controle.png"
    try:
        qualite.planche(video, image, planche, m)
    except Exception as e:
        noter("%s : planche de contrôle impossible (%s)" % (ident, e))
    return m, raisons


def brancher(ident, video):
    """Convertit la vidéo validée en Theora TAILLE_JEU et l'ajoute au .json de la salle (seulement decor_video)."""
    import subprocess
    import imageio_ffmpeg
    sortie = os.path.join(IMAGES, ident, "decor.ogv")
    os.makedirs(os.path.dirname(sortie), exist_ok=True)
    subprocess.run([imageio_ffmpeg.get_ffmpeg_exe(), "-y", "-loglevel", "error", "-i", video, "-an",
                    "-vf", "scale=%d:%d:flags=lanczos" % TAILLE_JEU, "-c:v", "libtheora", "-q:v", "9", sortie], check=True)
    chemin = os.path.join(DONNEES, ident + ".json")
    with open(chemin, encoding="utf8") as f:
        salle = json.load(f)
    salle["decor_video"] = "images/salles_peintes/%s/decor.ogv" % ident
    with open(chemin, "w", encoding="utf8") as f:
        json.dump(salle, f, ensure_ascii=False, indent=1)


def animer(grok, ident, image, rang, total, etat, tentatives, attente):
    dossier = os.path.join(DOSSIER, ident)
    os.makedirs(dossier, exist_ok=True)
    copie = os.path.join(dossier, ident + os.path.splitext(image)[1])  # image du jeu : sert au jugement
    shutil.copy2(image, copie)
    grande = image_grande(copie, os.path.join(dossier, "%s_%dx%d.png" % ((ident,) + TAILLE_DEMANDEE)))
    if grok.simuler:  # rien n'est envoyé : l'état ne change pas
        sortie = os.path.join(dossier, "%s_essai1.mp4" % ident)
        grok.envoyer(message_demande(ident, grande, sortie, rang, total), os.path.join(dossier, "captures"))
        return
    e = etat.setdefault(ident, {"statut": "a_faire", "essais": []})
    e["statut"] = "en_cours"
    ecrire_etat(etat)
    raisons = None
    for n in range(len(e["essais"]) + 1, len(e["essais"]) + tentatives + 1):
        sortie = os.path.join(dossier, "%s_essai%d.mp4" % (ident, n))
        if raisons is None:
            message = message_demande(ident, grande, sortie, rang, total)
        else:
            message = message_refus(ident, e["essais"][-1]["video"], raisons, sortie)
        noter("%s : essai %d demandé à Grok → %s" % (ident, n, sortie))
        grok.envoyer(message, os.path.join(dossier, "captures"))
        if not attendre_video(sortie, attente):
            noter("%s : rien après %d min, relance" % (ident, attente))
            grok.envoyer(message_relance(ident, sortie), os.path.join(dossier, "captures"))
            if not attendre_video(sortie, attente):
                grok.capturer(os.path.join(dossier, "captures", "sans_reponse_essai%d.png" % n))
                e["essais"].append({"video": sortie, "raisons": ["aucune vidéo reçue"]})
                raisons = ["je n'ai reçu aucune vidéo à l'emplacement demandé"]
                ecrire_etat(etat)
                continue
        m, raisons = juger(ident, sortie, copie)
        e["essais"].append({"video": sortie, "mesures": m, "raisons": raisons})
        ecrire_etat(etat)
        if not raisons:
            brancher(ident, sortie)
            e["statut"] = "valide"
            e["video"] = sortie
            ecrire_etat(etat)
            noter("%s : VALIDÉE (essai %d) et branchée au jeu" % (ident, n))
            return
        noter("%s : essai %d refusé : %s" % (ident, n, " ; ".join(raisons)))
    e["statut"] = "echec"
    ecrire_etat(etat)
    noter("%s : ÉCHEC après %d essais, salle suivante" % (ident, tentatives))


# ---------------------------------------------------------------------------
# Commandes
# ---------------------------------------------------------------------------

def calibrer():
    from PIL import ImageDraw, Image
    grok = GrokBot()
    os.makedirs(DOSSIER, exist_ok=True)
    chemin = grok.capturer(os.path.join(DOSSIER, "calibrage.png"))
    _, rect = grok.activer()
    x, y = grok.point_saisie(rect)
    im = Image.open(chemin)
    d = ImageDraw.Draw(im)
    cx, cy = x - rect[0], y - rect[1]
    d.line((cx - 20, cy, cx + 20, cy), fill="red", width=3)
    d.line((cx, cy - 20, cx, cy + 20), fill="red", width=3)
    im.save(chemin)
    print("Capture : %s (croix rouge : là où l'outil cliquera pour écrire)" % chemin)


def main():
    p = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    p.add_argument("--liste", action="store_true")
    p.add_argument("--calibrer", action="store_true")
    p.add_argument("--simuler", action="store_true")
    p.add_argument("--evaluer")
    p.add_argument("--rebrancher", action="store_true")
    p.add_argument("--une")
    p.add_argument("--filtre", default="")
    p.add_argument("--dossier", default="", help="seulement les salles dont l'image vient de ce dossier")
    p.add_argument("--max", type=int, default=0)
    p.add_argument("--attente", type=int, default=ATTENTE)
    p.add_argument("--tentatives", type=int, default=MAX_TENTATIVES)
    a = p.parse_args()
    etat = lire_etat()
    if a.calibrer:
        return calibrer()
    if a.rebrancher:
        for ident, e in etat.items():
            if e.get("statut") == "valide" and os.path.isfile(e.get("video", "")):
                brancher(ident, e["video"])
                print("rebranchée :", ident)
        return
    if a.evaluer:
        e = etat.get(a.evaluer, {})
        if not e.get("essais"):
            return print("aucun essai pour", a.evaluer)
        video = e["essais"][-1]["video"]
        image = glob.glob(os.path.join(DOSSIER, a.evaluer, a.evaluer + ".*"))[0]
        m, raisons = juger(a.evaluer, video, image)
        print(m)
        return print("BONNE" if not raisons else "REFUSÉE :\n- " + "\n- ".join(raisons))
    salles = [s for s in salles_a_animer(a.dossier) if s[0].startswith(a.filtre) and (not a.une or s[0] == a.une)]
    salles = [s for s in salles if etat.get(s[0], {}).get("statut") not in ("valide", "echec") or a.une]
    if a.liste:
        statuts = {}
        for ident, _ in salles_a_animer(a.dossier):
            statuts.setdefault(etat.get(ident, {}).get("statut", "a_faire"), []).append(ident)
        for s, l in statuts.items():
            print("%s (%d) : %s" % (s, len(l), ", ".join(l)))
        return
    if a.max:
        salles = salles[:a.max]
    if not salles:
        return print("Aucune salle à animer.")
    qualite.references()  # mesures des références (une fois)
    grok = GrokBot(simuler=a.simuler)
    noter("Début : %d salle(s) à animer%s" % (len(salles), " (simulation)" if a.simuler else ""))
    for k, (ident, image) in enumerate(salles, 1):
        animer(grok, ident, image, k, len(salles), etat, a.tentatives, a.attente)
    noter("Fin.")


if __name__ == "__main__":
    main()
