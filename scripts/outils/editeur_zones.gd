extends Control
## Éditeur des zones des salles peintes, dans le moteur du jeu (même salle, même héros, mêmes règles).
##
## Demande de l'utilisateur (2026-10-27) : pouvoir définir soi-même les zones de chaque salle. Lancer
## ``editeur_zones.bat`` (ou ``Godot --path . res://scenes/outils/editeur_zones.tscn [-- <salle>]``).
##
## Couches : 1 sol où l'on marche (vert), 2 obstacles (rouge), 3 premier plan qui passe devant le héros (bleu),
## 4 sorties (jaune), 5 prisonniers (violet : **zones de dialogue** — quand le héros entre dans une de ces zones,
## il peut parler au prisonnier peint dans l'image ; 2026-11-01), 6 cachettes (turquoise, 2026-11-01 : zones où le héros
## ne peut être ni vu ni entendu ; les ennemis ne l'y poursuivent pas, sauf s'ils l'ont vu y entrer tout près de lui).
## Sorties (2026-11-01, demande de l'utilisateur) : on peut en tracer de nouvelles (direction devinée d'après leur
## place : bas de l'image = retour, bords = gauche / droite, sinon le fond ; touche D sur une sortie pour la
## changer), les supprimer (clic droit dedans) et les déplacer d'un bloc (glisser l'intérieur, comme les prisonniers).
## Sorties potentielles (2026-11-03, demande de l'utilisateur) : touche O sur une sortie pour la rendre potentielle
## (orange, « potentielle ») ou ordinaire. On peut en tracer plusieurs d'un même côté (gauche, droite, fond) : à la
## génération de l'étage, une seule d'entre elles est ouverte s'il faut une salle de ce côté, les autres deviennent
## un mur invisible (PlanSalles). Une salle sert ainsi à plus de formes d'étage.
## Changer de salle : boutons ◀ ▶ et liste en haut à droite, ou Page préc. / suiv. ; la salle quittée est
## enregistrée automatiquement si elle a été modifiée.
## Onglet « Butin » (2026-11-03, demande de l'utilisateur ; touche 7 ou onglet en haut à droite) : poser du butin à
## un endroit précis (clic), le déplacer (glisser), le retirer (clic droit). Le module à droite définit le butin choisi
## (et celui des prochains posés) : or (montant, 0 = au hasard), potion (sorte), arme, équipement (armure / bijou),
## objet divers, nourriture, ingrédient (objet précis du catalogue ou au hasard), nombre, rang. Enregistré dans la clé
## « butins » du .json de la salle ; dans le jeu, il se ramasse avec E (Fouille.ramasser).
## Onglet « Feux » (touche 8), 2026-11-03 : des **zones** tracées au sol près des torches, comme les autres zones
## (clic : point, Entrée ou 1er point : fermer ; glisser un point ou l'intérieur ; clic droit : retirer). Dans le jeu,
## le héros dans une de ces zones peut allumer du bois à la torche (pas de cuisson directe à la torche) ; une
## indication « Torche : allumer du bois (K) » s'affiche. Les anciens points deviennent de petites zones.
## Onglet « Eau » (touche 9), même principe (2026-11-04) : des zones au bord des points d'eau ; le héros dans une de
## ces zones peut remplir son seau (Cuisine), avec l'indication « Point d'eau : remplir le seau (K) ». Clés « feux »
## et « eaux » du .json de la salle (polygones ; les anciens points deviennent de petites zones).
## Menu Données › Ennemis (F4, 2026-11-04) : compétences, altérations, IA et butin des ennemis (EditeurEnnemis).
## Menu « Dialogues » (2026-11-04, bouton en haut à droite ou F3) : modifier les dialogues de tous les personnages
## (``donnees/dialogues.json`` et ``donnees/prisonniers.json``), voir ``EditeurDialogues``.
## Enregistrer (Ctrl+S) écrit ``donnees/salles_peintes/<id>.json`` et ``outils/zones_manuelles/<id>.json`` ;
## ce second fichier est relu par les importeurs et le détourage automatique, qui ne l'écrasent plus.
## Refonte du 2026-11-04 (demande de l'utilisateur : « plus ergonomique, avec des menus déroulants ») : une barre de
## menus en haut (Fichier, Édition, Couche, Affichage, Données), le choix de la salle et le bouton Édition / Marche à
## droite ; le panneau de droite change selon la couche (Butin, Ennemis). Les raccourcis clavier restent.
## Couche « Ennemis » (touche E, 2026-11-04) : cocher les ennemis permis dans la salle ; un ennemi décoché n'y est
## jamais posé et n'y entre pas (clé « ennemis_interdits », Aventure.interdite_a).
## En marchant, Maj fait courir le héros (bascule, comme dans le jeu ; 2026-11-04).
## Couches « Coffres » (touche C) et « Fouilles » (touche F), 2026-11-11, demande de l'utilisateur : poser un coffre
## (image provisoire en attendant la sienne ; « Ouvrir (E) » dans le jeu) ou un point de fouille invisible sur un meuble
## peint (« Fouiller (E) » ou « Ouvrir (E) », au choix). Chacun a un contenu : une liste de butins réglés comme un
## butin au sol, avec le panneau de droite (Ajouter / Retirer un objet). Clés « coffres » et « fouilles » du .json
## (Fouille.CONTENANTS).
## Couche « Perspective » (touche V), 2026-11-15, demande de l'utilisateur : régler la taille du héros selon la
## profondeur, sa vitesse et l'écrasement en profondeur, avec les silhouettes du héros et des ennemis (OutilPerspective).

const COUCHES := ["marche", "obstacles", "premier_plan", "sorties", "prisonniers", "cachettes", "feux", "eaux"]
const NOMS := {"marche": "Sol (marche)", "obstacles": "Obstacles", "premier_plan": "Premier plan", "sorties": "Sorties",
	"prisonniers": "Prisonniers (zones de dialogue)", "cachettes": "Cachettes (le héros y est invisible)",
	"feux": "Feux (zones de torche)", "eaux": "Eau (zones de point d'eau)"}
const COULEURS := {"marche": Color(0.25, 1, 0.35), "obstacles": Color(1, 0.25, 0.2),
	"premier_plan": Color(0.3, 0.6, 1), "sorties": Color(1, 0.9, 0.15), "prisonniers": Color(0.85, 0.45, 1),
	"cachettes": Color(0.2, 0.95, 0.9), "feux": Color(1, 0.45, 0.1),
	"eaux": Color(0.25, 0.6, 1)}
## Couches qu'on déplace d'un bloc en glissant leur intérieur (les autres : un clic dedans commence un tracé).
const DEPLACABLES := ["sorties", "prisonniers", "feux", "eaux"]
## Données parallèles aux sorties (une valeur par sortie, dans le même ordre).
const INFOS_SORTIES := ["noms_sorties", "directions_sorties", "types_sorties", "sorties_potentielles"]
## Couleur des sorties potentielles.
const COULEUR_POTENTIELLE := Color(1, 0.55, 0.1)
const DIRECTIONS := ["devant", "gauche", "droite", "bas"]
const NOMS_DIRECTIONS := {"devant": "fond", "gauche": "gauche", "droite": "droite", "bas": "retour"}
## Distance (pixels de l'écran) pour attraper un point ou une arête.
const PRISE := 9.0
const ZOOM_MAX := 6.0
const COULEUR_BUTIN := Color(1, 0.8, 0.2)
## Onglets de zones (2026-11-03) : couche, numéro de l'onglet, message, aide.
const ONGLETS_ZONES := {
	"feux": {"onglet": 2, "nom": "Feux",
		"message": "Feux : tracez au sol, près de chaque torche, la zone d'où le héros peut s'en servir",
		"aide": "Onglet Feux — tracez au sol la zone d'où le héros peut se servir de la torche : clic : ajouter un point (Entrée ou 1er point : fermer)\n" \
			+ "glisser un point ou l'intérieur : déplacer   Maj+clic sur un bord : nouveau point   clic droit : retirer point / zone\n" \
			+ "dans le jeu, dans cette zone : « Torche : allumer du bois (K) » (pas de cuisson à même la torche)   1-6 : zones   7 : butin   9 : eau   Ctrl+Z / Ctrl+S   F1 : aide"},
	"eaux": {"onglet": 3, "nom": "Eau",
		"message": "Eau : tracez au sol, au bord de chaque point d'eau (puits, fontaine, bassin…), la zone d'où le héros peut puiser",
		"aide": "Onglet Eau — tracez au sol la zone d'où le héros peut puiser de l'eau : clic : ajouter un point (Entrée ou 1er point : fermer)\n" \
			+ "glisser un point ou l'intérieur : déplacer   Maj+clic sur un bord : nouveau point   clic droit : retirer point / zone\n" \
			+ "dans le jeu, dans cette zone : « Point d'eau : remplir le seau (K) »   1-6 : zones   7 : butin   8 : feux   Ctrl+Z / Ctrl+S   F1 : aide"},
}
## Couches du menu « Couche » : zones, puis Butin et Ennemis (panneaux à droite).
const LISTE_COUCHES := ["marche", "obstacles", "premier_plan", "sorties", "prisonniers", "cachettes", "feux", "eaux",
	"butin", "coffres", "fouilles", "ennemis", "perspective"]
const RACCOURCIS_COUCHES := {"marche": "1", "obstacles": "2", "premier_plan": "3", "sorties": "4", "prisonniers": "5",
	"cachettes": "6", "butin": "7", "coffres": "C", "fouilles": "F", "feux": "8", "eaux": "9", "ennemis": "E", "perspective": "V"}
## Coffres et points de fouille (couches à contenu, Fouille.CONTENANTS) : couleur, nom.
const COULEURS_CONTENANTS := {"coffres": Color(0.95, 0.6, 0.25), "fouilles": Color(0.45, 0.95, 0.75)}
const NOMS_CONTENANTS := {"coffres": "coffre", "fouilles": "point de fouille"}
const PLURIELS_CONTENANTS := {"coffres": "coffres", "fouilles": "points de fouille"}
const NOMS_VERBES := ["Fouiller", "Ouvrir"]
const AIDE_CONTENANTS := "Couche %s — clic : en poser un (contenu réglé à droite)   clic dessus : le choisir   glisser : le déplacer   clic droit : le retirer\n" \
	+ "à droite : Ajouter un objet / Retirer l'objet, puis régler l'objet choisi dans la liste (comme un butin)   Échap : ne rien choisir\n" \
	+ "molette : zoom   clic milieu : déplacer la vue   0 : vue entière   Ctrl+Z : annuler   Ctrl+S : enregistrer   F1 : replier l'aide"
const COULEUR_ENNEMIS := Color(1, 0.4, 0.45)
const AIDE_ENNEMIS := "Couche Ennemis — cochez dans le panneau de droite les ennemis qui peuvent se trouver dans cette salle\n" \
	+ "un ennemi décoché n'y est jamais posé, n'y entre pas en rôdant ni en poursuivant le héros (un groupe : si un de ses membres est décoché)\n" \
	+ "Ctrl+S : enregistrer   Ctrl+Z : annuler   menus en haut : autres couches, salles, affichage   F1 : replier l'aide"
## Identifiants des entrées des menus déroulants.
enum {M_ENREGISTRER, M_SALLE_PREC, M_SALLE_SUIV, M_RECHARGER, M_ANNULER = 10, M_MODE, M_DEPART, M_VUE = 30, M_ZONES,
	M_HEROS, M_AIDE, M_DIALOGUES = 40, M_DONNEES_ENNEMIS, M_COUCHE = 100}
const POTIONS := ["", "pv", "mana", "mixte"]
const NOMS_POTIONS := ["Au hasard", "Soin", "Mana", "Régénération"]
const EQUIPEMENTS := ["", "armure", "bijou"]
const NOMS_EQUIPEMENTS := ["Au hasard", "Armure", "Bijou"]
const AIDE_BUTIN := "Onglet Butin — clic : poser un butin (réglé dans le module à droite)   clic sur un butin : le choisir   glisser : le déplacer\n" \
	+ "clic droit : le retirer   le module change le butin choisi (et les suivants)   Échap : ne rien choisir   1-6 : retour aux zones\n" \
	+ "molette : zoom   clic milieu : déplacer la vue   0 : vue entière   Ctrl+Z : annuler   Ctrl+S : enregistrer   F1 : replier l'aide"

var salle: SallePeinte
var calque: Calque
var texte: Label
var aide: Label
var liste_salles: OptionButton
var salles: Array = []
var numero := 0
var couche := "marche"
var edition := true
var voir_zones := true
## Héros visible pendant l'édition (H) ; caché par défaut pour ne pas masquer la salle.
var heros_en_edition := false
var trace := PackedVector2Array()
## Point déplacé : [couche, polygone, point] ; zone déplacée d'un bloc : [couche, polygone, -1, départ, copie].
var glisse: Array = []
var deplacement := false  # vue déplacée au clic du milieu
var annulations: Array = []
var modifie := false
var message := ""
var echelle_base := Vector2.ONE
var position_base := Vector2.ZERO
var zoom := 1.0
## Aide détaillée affichée (F1 pour la replier ; affichée par défaut, demande de l'utilisateur).
var aide_complete := true
## Onglet « Butin » actif (sinon : zones).
var mode_butin := false
## Couche « Ennemis » active (panneau des ennemis permis).
var mode_ennemis := false
## Couche à contenu active : « coffres », « fouilles » ou « » (aucune).
var mode_contenant := ""
## Coffre ou point de fouille choisi (index dans sa liste, -1 : aucun), objet choisi dans son contenu, glissé.
var contenant_choisi := -1
var contenu_choisi := -1
var glisse_contenant := -1
## Verbe et sorte de meuble du prochain point de fouille posé.
var modele_verbe := "fouiller"
var modele_meuble := "divers"
var choix_meuble: OptionButton
var etiquette_meuble: Label
var case_hasard: CheckBox
var titre_module: Label
var boite_contenant: VBoxContainer
var choix_verbe: OptionButton
var etiquette_verbe: Label
var liste_contenu: ItemList
var bouton_retirer: Button
var menus := {}  # nom → MenuButton
var bouton_mode: Button
var module_ennemis: PanelContainer
var cases_ennemis := {}  # sorte → CheckBox
var module: PanelContainer
var choix_categorie: OptionButton
var choix_objet: OptionButton
var etiquette_objet: Label
var choix_quantite: SpinBox
var etiquette_quantite: Label
var choix_rang: SpinBox
var etiquette_rang: Label
var etiquette_choisi: Label
## Butin choisi (index dans salle.donnees["butins"], -1 : aucun) ; butin glissé (-1 : aucun).
var butin_choisi := -1
var glisse_butin := -1
## Réglages du prochain butin posé.
var modele_butin := {"categorie": "or", "objet": "", "quantite": 0, "potion": "", "rang": 0}
var _maj_module := false
var dialogues: EditeurDialogues
## Couche « Perspective » active, son outil, la perspective telle qu'enregistrée et si elle a été retouchée.
var mode_perspective := false
var perspective: OutilPerspective
var perspective_enregistree := {}
var perspective_modifiee := false
var donnees_ennemis: EditeurEnnemis
const AIDE := "Tab : éditer / marcher   1-6 : zones   7 : butin   C : coffres   F : fouilles   8 : feux   9 : eau   E : ennemis (ou menu Couche)
" 	+ "clic : ajouter un point (Entrée ou 1er point : fermer)   glisser un point : le déplacer   Maj+clic sur un bord : nouveau point
" 	+ "clic droit : retirer point / zone   sorties, prisonniers : glisser l'intérieur = déplacer   D : direction   O : sortie potentielle
" 	+ "molette : zoom   clic milieu : déplacer la vue   0 : vue entière   H : héros   P : poser le héros   Ctrl+Z / Ctrl+S   F1 : replier"


func _ready() -> void:
	RenderingServer.set_default_clear_color(Color8(20, 18, 26))
	salles = SallePeinte.salles_disponibles()
	var demande := OS.get_cmdline_user_args()
	var derniere := FileAccess.get_file_as_string("user://editeur_zones_derniere_salle.txt").strip_edges()
	if derniere in salles:  # rouvre la dernière salle travaillée
		numero = salles.find(derniere)
	for a in demande:
		if a in salles:
			numero = salles.find(a)
	salle = SallePeinte.new()
	salle.image_entiere = true
	add_child(salle)
	calque = Calque.new()
	calque.editeur = self
	texte = _etiquette(Vector2(12, 34), 15)
	aide = _etiquette(Vector2(12, 520), 12)
	_barre_menus()
	_creer_module()
	_creer_module_ennemis()
	perspective = OutilPerspective.new(self)
	_charger()
	for a in demande:  # --couche=ennemis : couche choisie au départ (captures)
		if a.begins_with("--couche="):
			choisir_couche(a.trim_prefix("--couche="))
		if a.begins_with("--ennemis="):  # --ennemis=3 : données des ennemis ouvertes sur l'onglet 3 (captures)
			ouvrir_donnees_ennemis()
			await get_tree().process_frame
			donnees_ennemis.onglets.current_tab = int(a.trim_prefix("--ennemis="))
			if donnees_ennemis.onglets.current_tab == 0:
				donnees_ennemis.choisir_competence("Perforation")
			elif donnees_ennemis.onglets.current_tab == 1:
				donnees_ennemis.choisir_alteration("saignement")
	if "--capture" in demande:  # vérification hors écran
		for _i in 20:
			await get_tree().process_frame
		get_viewport().get_texture().get_image().save_png("res://tests/captures/62_editeur_zones.png")
		get_tree().quit()


func _etiquette(p: Vector2, taille: int) -> Label:
	var l := Label.new()
	l.position = p
	l.add_theme_font_size_override("font_size", taille)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", 5)
	l.z_index = 100
	add_child(l)
	return l


## Barre du haut : menus déroulants à gauche, salle (◀ liste ▶) et mode Édition / Marche à droite.
func _barre_menus() -> void:
	var fond := PanelContainer.new()
	fond.position = Vector2.ZERO
	fond.custom_minimum_size = Vector2(960, 0)
	fond.z_index = 100
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.09, 0.08, 0.12, 0.95)
	style.border_color = Color(0.35, 0.3, 0.45)
	style.border_width_bottom = 1
	style.content_margin_left = 4
	style.content_margin_right = 4
	fond.add_theme_stylebox_override("panel", style)
	var theme_barre := Theme.new()
	theme_barre.default_font_size = 13
	fond.theme = theme_barre
	add_child(fond)
	var barre := HBoxContainer.new()
	fond.add_child(barre)
	var fichier := _menu(barre, "Fichier")
	fichier.add_item("Enregistrer   (Ctrl+S)", M_ENREGISTRER)
	fichier.add_separator()
	fichier.add_item("Salle précédente   (Page préc.)", M_SALLE_PREC)
	fichier.add_item("Salle suivante   (Page suiv.)", M_SALLE_SUIV)
	fichier.add_item("Recharger la salle (oublie les modifications)", M_RECHARGER)
	var edit := _menu(barre, "Édition")
	edit.add_item("Annuler   (Ctrl+Z)", M_ANNULER)
	edit.add_item("Éditer / marcher   (Tab)", M_MODE)
	edit.add_item("Héros au départ de la salle   (R)", M_DEPART)
	var couches := _menu(barre, "Couche")
	for k in LISTE_COUCHES.size():
		if LISTE_COUCHES[k] == "butin":
			couches.add_separator()
		couches.add_radio_check_item("%s   (%s)" % [nom_couche(LISTE_COUCHES[k]), RACCOURCIS_COUCHES[LISTE_COUCHES[k]]], M_COUCHE + k)
	var vue := _menu(barre, "Affichage")
	vue.add_item("Vue entière   (0)", M_VUE)
	vue.add_check_item("Zones visibles en marchant   (F2)", M_ZONES)
	vue.add_check_item("Héros visible pendant l'édition   (H)", M_HEROS)
	vue.add_check_item("Aide détaillée en bas   (F1)", M_AIDE)
	var donnees := _menu(barre, "Données")
	donnees.add_item("Dialogues des personnages   (F3)", M_DIALOGUES)
	donnees.add_item("Ennemis : compétences, altérations, IA, butin   (F4)", M_DONNEES_ENNEMIS)
	var vide := Control.new()
	vide.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	barre.add_child(vide)
	var prec := Button.new()
	prec.text = "◀"
	prec.focus_mode = Control.FOCUS_NONE
	prec.tooltip_text = "Salle précédente (Page préc.)"
	prec.pressed.connect(func(): changer_salle(numero - 1))
	barre.add_child(prec)
	liste_salles = OptionButton.new()
	liste_salles.focus_mode = Control.FOCUS_NONE
	liste_salles.custom_minimum_size = Vector2(170, 0)
	liste_salles.fit_to_longest_item = false
	for id in salles:
		liste_salles.add_item(id)
	liste_salles.item_selected.connect(func(k): changer_salle(k))
	barre.add_child(liste_salles)
	var suiv := Button.new()
	suiv.text = "▶"
	suiv.focus_mode = Control.FOCUS_NONE
	suiv.tooltip_text = "Salle suivante (Page suiv.)"
	suiv.pressed.connect(func(): changer_salle(numero + 1))
	barre.add_child(suiv)
	bouton_mode = Button.new()
	bouton_mode.focus_mode = Control.FOCUS_NONE
	bouton_mode.custom_minimum_size = Vector2(118, 0)
	bouton_mode.tooltip_text = "Tab : éditer les zones ou marcher dans la salle"
	bouton_mode.pressed.connect(basculer_mode)
	barre.add_child(bouton_mode)


func _menu(barre: HBoxContainer, titre: String) -> PopupMenu:
	var m := MenuButton.new()
	m.text = titre + " ▾"
	m.flat = true
	m.switch_on_hover = true
	m.focus_mode = Control.FOCUS_NONE
	barre.add_child(m)
	menus[titre] = m
	var popup := m.get_popup()
	popup.id_pressed.connect(_menu_choisi)
	return popup


## Nom lisible d'une couche du menu « Couche ».
static func nom_couche(c: String) -> String:
	return {"butin": "Butin", "coffres": "Coffres", "fouilles": "Fouilles (fouiller / ouvrir)",
		"ennemis": "Ennemis permis", "perspective": "Perspective (taille et vitesse)"}.get(c, NOMS.get(c, c))


## Entrée d'un menu déroulant choisie.
func _menu_choisi(id: int) -> void:
	message = ""
	if id >= M_COUCHE:
		choisir_couche(LISTE_COUCHES[id - M_COUCHE])
		return
	match id:
		M_ENREGISTRER:
			_enregistrer()
		M_SALLE_PREC:
			changer_salle(numero - 1)
		M_SALLE_SUIV:
			changer_salle(numero + 1)
		M_RECHARGER:
			modifie = false
			_charger()
			message = "Salle rechargée (modifications oubliées)"
		M_ANNULER:
			_annuler()
		M_MODE:
			basculer_mode()
		M_DEPART:
			salle.heros.position = salle.sur_le_sol(Vector2(salle.donnees["depart"][0], salle.donnees["depart"][1]))
			heros_en_edition = true
			salle.heros.visible = true
			message = "Héros remis au départ"
		M_VUE:
			_vue(1.0, Vector2.ZERO)
		M_ZONES:
			voir_zones = not voir_zones
		M_HEROS:
			heros_en_edition = not heros_en_edition
			salle.heros.visible = heros_en_edition or not edition
		M_AIDE:
			aide_complete = not aide_complete
		M_DIALOGUES:
			ouvrir_dialogues()
		M_DONNEES_ENNEMIS:
			ouvrir_donnees_ennemis()
	_maj_menus()


## Coches des menus et texte du bouton de mode, d'après l'état de l'éditeur.
func _maj_menus() -> void:
	if menus.is_empty():
		return
	var vue: PopupMenu = menus["Affichage"].get_popup()
	vue.set_item_checked(vue.get_item_index(M_ZONES), voir_zones)
	vue.set_item_checked(vue.get_item_index(M_HEROS), heros_en_edition)
	vue.set_item_checked(vue.get_item_index(M_AIDE), aide_complete)
	var c: PopupMenu = menus["Couche"].get_popup()
	var active := couche_active()
	for k in LISTE_COUCHES.size():
		c.set_item_checked(c.get_item_index(M_COUCHE + k), LISTE_COUCHES[k] == active)
	menus["Couche"].text = "Couche : %s ▾" % nom_couche(active).get_slice(" (", 0)
	bouton_mode.text = "✎ Édition" if edition else "🚶 Marche"


func basculer_mode() -> void:
	edition = not edition
	_appliquer_mode()
	_maj_menus()


## Ouvre l'éditeur des données des ennemis (compétences, altérations, IA, butin), par-dessus la salle.
func ouvrir_donnees_ennemis() -> void:
	if donnees_ennemis == null:
		donnees_ennemis = EditeurEnnemis.new()
		add_child(donnees_ennemis)
		donnees_ennemis.ferme.connect(func(): message = "Données des ennemis fermées")
	else:
		donnees_ennemis.charger()
	donnees_ennemis.visible = true


## Ouvre le menu des dialogues des personnages (par-dessus la salle).
func ouvrir_dialogues() -> void:
	if dialogues == null:
		dialogues = EditeurDialogues.new()
		add_child(dialogues)
		dialogues.ferme.connect(func(): message = "Dialogues fermés")
	else:
		dialogues.charger()
	dialogues.visible = true


## Passe à la salle ``k`` (la salle quittée est enregistrée si elle a été modifiée).
func changer_salle(k: int) -> void:
	var avant := ""
	if modifie:
		_enregistrer()
		avant = message + " — "
	numero = posmod(k, salles.size())
	_charger()
	message = avant + message


func _charger() -> void:
	var id: String = salles[numero]
	# Dernière salle travaillée (pas pendant les tests : ils ne doivent pas changer celle de l'utilisateur)
	if get_tree().current_scene == self:
		var f := FileAccess.open("user://editeur_zones_derniere_salle.txt", FileAccess.WRITE)
		if f != null:
			f.store_string(id)
			f.close()
	salle.charger(id, -1, false)
	salle.murer(range(salle.donnees["sorties"].size()))
	# Prisonniers : zones (polygones) ; les anciens points d'essai deviennent de petites zones carrées
	var zones := []
	for z in salle.donnees.get("prisonniers", []):
		if z is Array and z.size() == 2 and not (z[0] is Array):
			var c := Vector2(z[0], z[1])
			zones.append(PackedVector2Array([c + Vector2(-20, -10), c + Vector2(20, -10), c + Vector2(20, 10), c + Vector2(-20, 10)]))
		elif z is Array:
			var poly := PackedVector2Array()
			for p in z:
				poly.append(Vector2(p[0], p[1]))
			zones.append(poly)
	salle.donnees["prisonniers"] = zones
	# Feux et eau : zones (SallePeinte les a lues ; les anciens points sont devenus de petites zones)
	for cle in ONGLETS_ZONES:
		var polys := []
		for z in salle.donnees.get(cle, []):
			polys.append(PackedVector2Array(z))
		salle.donnees[cle] = polys
	# Données des sorties : une valeur par sortie (complétées si elles manquent)
	var n: int = salle.donnees["sorties"].size()
	for cle in INFOS_SORTIES:
		var l: Array = salle.donnees.get(cle, []).duplicate()
		while l.size() < n:
			l.append({"noms_sorties": "sortie %d" % (l.size() + 1), "directions_sorties": "devant", "types_sorties": "passage",
				"sorties_potentielles": false}[cle])
		salle.donnees[cle] = l
	salle.donnees["arrivees"] = salle.donnees.get("arrivees", {}).duplicate()
	var butins := []
	for b in salle.donnees.get("butins", []):
		if b is Dictionary:
			butins.append(b.duplicate())
	salle.donnees["butins"] = butins
	for cle in COULEURS_CONTENANTS:
		var liste := []
		for c in salle.donnees.get(cle, []):
			if c is Dictionary:
				var copie: Dictionary = c.duplicate(true)
				if not (copie.get("contenu") is Array):
					copie["contenu"] = []
				liste.append(copie)
		salle.donnees[cle] = liste
	contenant_choisi = -1
	contenu_choisi = -1
	glisse_contenant = -1
	salle.donnees["perspective"] = Dictionary(salle.donnees.get("perspective", {})).duplicate(true)
	perspective_enregistree = salle.donnees["perspective"].duplicate(true)
	perspective_modifiee = false
	perspective.glisse = []
	perspective.maj_panneau()
	var interdits = salle.donnees.get("ennemis_interdits", [])
	salle.donnees["ennemis_interdits"] = interdits.duplicate() if interdits is Array else []
	_remplir_ennemis()
	butin_choisi = -1
	glisse_butin = -1
	_remplir_module()
	echelle_base = salle.monde.scale
	position_base = salle.monde.position
	zoom = 1.0
	if calque.get_parent() != null:
		calque.get_parent().remove_child(calque)
	calque.z_index = 50
	salle.monde.add_child(calque)
	trace.clear()
	glisse = []
	annulations.clear()
	modifie = false
	if liste_salles != null:
		liste_salles.select(numero)
	_maj_menus()
	message = "Salle %s chargée" % id
	if salle.masque_piliers != null:
		message += " — premier plan au pixel (masque) : les zones bleues ne changent pas l'affichage, seulement la vue des ennemis"
	_appliquer_mode()


func _appliquer_mode() -> void:
	salle.actif = not edition
	salle.heros.visible = heros_en_edition or not edition
	if not edition:
		trace.clear()
		glisse = []
		_vue(1.0, Vector2.ZERO)
		# Héros posé dans un obstacle ou hors du sol (touche P, zones retouchées) : remis sur le sol le plus proche
		if not salle.libre(salle.heros.position):
			salle.heros.position = salle.sur_le_sol(salle.heros.position)


func souris() -> Vector2:
	return salle.monde.get_local_mouse_position()


func echelle() -> float:
	return salle.monde.scale.x


# ---------------------------------------------------------------------------
# Entrées
# ---------------------------------------------------------------------------

func _unhandled_input(ev: InputEvent) -> void:
	if (dialogues != null and dialogues.visible) or (donnees_ennemis != null and donnees_ennemis.visible):
		return
	if ev is InputEventKey and ev.pressed and not ev.echo:
		_touche(ev)
		return
	if not edition:
		return
	if ev is InputEventMouseButton:
		_bouton(ev)
	elif ev is InputEventMouseMotion:
		if mode_perspective:
			perspective.mouvement(_borne(souris()))
			if deplacement:
				salle.monde.position += ev.relative
		elif glisse_butin >= 0 and glisse_butin < salle.donnees["butins"].size():
			var m := _borne(souris())
			salle.donnees["butins"][glisse_butin]["x"] = int(m.x)
			salle.donnees["butins"][glisse_butin]["y"] = int(m.y)
		elif mode_contenant != "" and glisse_contenant >= 0 and glisse_contenant < salle.donnees[mode_contenant].size():
			var m := _borne(souris())
			salle.donnees[mode_contenant][glisse_contenant]["x"] = int(m.x)
			salle.donnees[mode_contenant][glisse_contenant]["y"] = int(m.y)
		elif not glisse.is_empty() and glisse[2] == -1:
			# Zone déplacée d'un bloc
			var decalage: Vector2 = _borne(souris()) - glisse[3]
			var poly := PackedVector2Array()
			for p in glisse[4]:
				poly.append(_borne(p + decalage))
			salle.donnees[glisse[0]][glisse[1]] = poly
		elif not glisse.is_empty():
			var poly: PackedVector2Array = salle.donnees[glisse[0]][glisse[1]]
			poly[glisse[2]] = _borne(souris())
			salle.donnees[glisse[0]][glisse[1]] = poly
		elif deplacement:
			salle.monde.position += ev.relative


func _touche(ev: InputEventKey) -> void:
	message = ""
	if ev.ctrl_pressed and ev.keycode == KEY_S:
		_enregistrer()
		return
	if ev.ctrl_pressed and ev.keycode == KEY_Z:
		_annuler()
		return
	match ev.keycode:
		KEY_TAB:
			basculer_mode()
		KEY_SHIFT:  # en marchant : courir ou marcher (bascule, comme dans le jeu)
			if not edition:
				salle.course = not salle.course
				message = "Le héros court (Maj : marcher)" if salle.course else "Le héros marche (Maj : courir)"
		KEY_F4:
			ouvrir_donnees_ennemis()
		KEY_F2:
			voir_zones = not voir_zones
			_maj_menus()
		KEY_F3:
			ouvrir_dialogues()
		KEY_F1:
			aide_complete = not aide_complete
			_maj_menus()
		KEY_PAGEDOWN:
			changer_salle(numero + 1)
		KEY_PAGEUP:
			changer_salle(numero - 1)
		KEY_ESCAPE:
			trace.clear()
			butin_choisi = -1
			contenant_choisi = -1
			contenu_choisi = -1
			_remplir_module()
		KEY_R:  # en marchant : le héros revient au point de départ de la salle
			if not edition:
				salle.heros.position = salle.sur_le_sol(Vector2(salle.donnees["depart"][0], salle.donnees["depart"][1]))
				message = "Héros remis au départ"
	if not edition:
		return
	match ev.keycode:
		KEY_1, KEY_KP_1, KEY_2, KEY_KP_2, KEY_3, KEY_KP_3, KEY_4, KEY_KP_4, KEY_5, KEY_KP_5, KEY_6, KEY_KP_6:
			var n := {KEY_1: 0, KEY_KP_1: 0, KEY_2: 1, KEY_KP_2: 1, KEY_3: 2, KEY_KP_3: 2, KEY_4: 3, KEY_KP_4: 3,
				KEY_5: 4, KEY_KP_5: 4, KEY_6: 5, KEY_KP_6: 5}
			choisir_couche(COUCHES[n[ev.keycode]])
		KEY_7, KEY_KP_7:
			choisir_onglet(true)
		KEY_E:
			choisir_couche("ennemis")
		KEY_V:
			choisir_couche("perspective")
		KEY_C:
			choisir_couche("coffres")
		KEY_F:
			choisir_couche("fouilles")
		KEY_8, KEY_KP_8:
			choisir_feux()
		KEY_9, KEY_KP_9:
			choisir_eau()
		KEY_ENTER, KEY_KP_ENTER:
			_fermer_trace()
		KEY_0, KEY_KP_0:
			_vue(1.0, Vector2.ZERO)
		KEY_D:  # direction de la sortie sous la souris
			if couche == "sorties":
				var i := _zone_sous("sorties", _borne(souris()))
				if i >= 0:
					_memoriser()
					var dirs: Array = salle.donnees["directions_sorties"]
					dirs[i] = DIRECTIONS[(DIRECTIONS.find(dirs[i]) + 1) % DIRECTIONS.size()]
					_change()
					message = "Sortie %d : %s" % [i + 1, NOMS_DIRECTIONS[dirs[i]]]
		KEY_O:  # sortie potentielle ou ordinaire (sortie sous la souris)
			if couche == "sorties":
				var i := _zone_sous("sorties", _borne(souris()))
				if i >= 0:
					_memoriser()
					var pot: Array = salle.donnees["sorties_potentielles"]
					pot[i] = not bool(pot[i])
					_change()
					if pot[i]:
						message = "Sortie %d potentielle : ouverte seulement si l'étage a besoin d'une salle de ce côté (une seule par côté)" % (i + 1)
					else:
						message = "Sortie %d ordinaire" % (i + 1)
		KEY_H:  # montrer ou cacher le héros pendant l'édition
			heros_en_edition = not heros_en_edition
			salle.heros.visible = heros_en_edition
			_maj_menus()
		KEY_P:  # poser le héros sous la souris (et le montrer)
			heros_en_edition = true
			salle.heros.visible = true
			salle.heros.position = salle.sur_le_sol(_borne(souris()))


func _bouton(ev: InputEventMouseButton) -> void:
	var m := _borne(souris())
	if ev.button_index == MOUSE_BUTTON_WHEEL_UP and ev.pressed:
		_vue(zoom * 1.2, ev.position)
	elif ev.button_index == MOUSE_BUTTON_WHEEL_DOWN and ev.pressed:
		_vue(zoom / 1.2, ev.position)
	elif ev.button_index == MOUSE_BUTTON_MIDDLE:
		deplacement = ev.pressed
	elif mode_butin:
		_bouton_butin(ev, m)
	elif mode_contenant != "":
		_bouton_contenant(ev, m)
	elif mode_ennemis:
		return  # la couche Ennemis se règle dans le panneau de droite
	elif mode_perspective:
		perspective.bouton(ev, _borne(souris()))
	elif ev.button_index == MOUSE_BUTTON_LEFT and ev.pressed:
		if not trace.is_empty():
			if trace.size() >= 3 and m.distance_to(trace[0]) * echelle() < PRISE:
				_fermer_trace()
			else:
				trace.append(m)
			return
		var s := _point_proche(m)
		if not s.is_empty():
			_memoriser()
			glisse = s
			return
		if ev.shift_pressed:
			var a := _arete_proche(m)
			if not a.is_empty():
				_memoriser()
				var poly: PackedVector2Array = salle.donnees[couche][a[0]]
				poly.insert(a[1] + 1, m)
				salle.donnees[couche][a[0]] = poly
				glisse = [couche, a[0], a[1] + 1]
				return
		if couche in DEPLACABLES:
			var i := _zone_sous(couche, m)
			if i >= 0:
				_memoriser()
				glisse = [couche, i, -1, m, PackedVector2Array(salle.donnees[couche][i])]
				return
		trace.append(m)
	elif ev.button_index == MOUSE_BUTTON_LEFT and not ev.pressed:
		if not glisse.is_empty():
			glisse = []
			_change()
	elif ev.button_index == MOUSE_BUTTON_RIGHT and ev.pressed:
		_clic_droit(m)


func _clic_droit(m: Vector2) -> void:
	if not trace.is_empty():
		trace.remove_at(trace.size() - 1)
		return
	var s := _point_proche(m)
	if not s.is_empty():
		var poly: PackedVector2Array = salle.donnees[s[0]][s[1]]
		if poly.size() > 3:
			_memoriser()
			poly.remove_at(s[2])
			salle.donnees[s[0]][s[1]] = poly
			_change()
		else:
			message = "Une zone garde au moins 3 points (clic droit dans la zone pour la retirer)"
		return
	var i := _zone_sous(couche, m)
	if i < 0:
		return
	_memoriser()
	if couche == "sorties":
		_retirer_sortie(i)
		message = "Sortie retirée : la salle perd ce passage (Ctrl+Z pour annuler)"
	else:
		salle.donnees[couche].remove_at(i)
		message = "Zone retirée (Ctrl+Z pour annuler)"
	_change()


func _fermer_trace() -> void:
	if trace.size() < 3:
		message = "Il faut au moins 3 points"
		return
	_memoriser()
	if couche == "sorties":
		_ajouter_sortie(PackedVector2Array(trace))
	else:
		salle.donnees[couche].append(PackedVector2Array(trace))
	trace.clear()
	_change()


## Nouvelle sortie : direction devinée d'après sa place (bas = retour, bords = gauche / droite, sinon le fond).
func _ajouter_sortie(poly: PackedVector2Array) -> void:
	var c := Vector2.ZERO
	for p in poly:
		c += p
	c /= poly.size()
	var largeur := float(salle.fond.get_width())
	var direction := "devant"
	if c.y > float(salle.fond.get_height()) - 40:
		direction = "bas"
	elif c.x < largeur * 0.16:
		direction = "gauche"
	elif c.x > largeur * 0.84:
		direction = "droite"
	salle.donnees["sorties"].append(poly)
	var n: int = salle.donnees["sorties"].size()
	salle.donnees["noms_sorties"].append("passage %d" % n)
	salle.donnees["directions_sorties"].append(direction)
	salle.donnees["types_sorties"].append("passage")
	salle.donnees["sorties_potentielles"].append(false)
	message = "Sortie %d ajoutée : %s (touche D sur elle pour changer)" % [n, NOMS_DIRECTIONS[direction]]


func _retirer_sortie(i: int) -> void:
	var nom := String(salle.donnees["noms_sorties"][i])
	salle.donnees["sorties"].remove_at(i)
	for cle in INFOS_SORTIES:
		salle.donnees[cle].remove_at(i)
	if not nom in salle.donnees["noms_sorties"]:
		salle.donnees["arrivees"].erase(nom)


## Index de la zone de ``c`` qui contient ``m`` (la plus récente d'abord), ou −1.
func _zone_sous(c: String, m: Vector2) -> int:
	var polys: Array = salle.donnees[c]
	for i in range(polys.size() - 1, -1, -1):
		if polys[i].size() >= 3 and Geometry2D.is_point_in_polygon(m, polys[i]):
			return i
	return -1


## Point de la couche active le plus proche de ``m``.
func _point_proche(m: Vector2) -> Array:
	var meilleur: Array = []
	var d_min := PRISE / echelle()
	var polys: Array = salle.donnees[couche]
	for i in polys.size():
		var poly: PackedVector2Array = polys[i]
		for j in poly.size():
			var d := poly[j].distance_to(m)
			if d < d_min:
				d_min = d
				meilleur = [couche, i, j]
	return meilleur


func _arete_proche(m: Vector2) -> Array:
	var meilleur: Array = []
	var d_min := PRISE / echelle()
	var polys: Array = salle.donnees[couche]
	for i in polys.size():
		var poly: PackedVector2Array = polys[i]
		for j in poly.size():
			var q := Geometry2D.get_closest_point_to_segment(m, poly[j], poly[(j + 1) % poly.size()])
			var d := q.distance_to(m)
			if d < d_min:
				d_min = d
				meilleur = [i, j]
	return meilleur


func _borne(p: Vector2) -> Vector2:
	var t := Vector2(salle.fond.get_size())
	return Vector2(clampf(roundf(p.x), 0, t.x), clampf(roundf(p.y), 0, t.y))


func _vue(z: float, centre_ecran: Vector2) -> void:
	var avant := zoom
	zoom = clampf(z, 1.0, ZOOM_MAX)
	if zoom == 1.0:
		salle.monde.scale = echelle_base
		salle.monde.position = position_base
		return
	# Le point sous la souris reste sous la souris
	var image := (centre_ecran - salle.monde.position) / salle.monde.scale
	salle.monde.scale = echelle_base * zoom
	salle.monde.position = centre_ecran - image * salle.monde.scale
	if avant == zoom:
		return


# ---------------------------------------------------------------------------
# Annuler, enregistrer
# ---------------------------------------------------------------------------

func _memoriser() -> void:
	var copie := {}
	for c in COUCHES:
		var polys := []
		for poly in salle.donnees[c]:
			polys.append(PackedVector2Array(poly))
		copie[c] = polys
	for cle in INFOS_SORTIES:
		copie[cle] = salle.donnees[cle].duplicate()
	copie["arrivees"] = salle.donnees["arrivees"].duplicate()
	copie["butins"] = salle.donnees["butins"].duplicate(true)
	for cle in COULEURS_CONTENANTS:
		copie[cle] = salle.donnees[cle].duplicate(true)
	copie["ennemis_interdits"] = salle.donnees["ennemis_interdits"].duplicate()
	copie["perspective"] = salle.donnees["perspective"].duplicate(true)
	annulations.append(copie)
	if annulations.size() > 100:
		annulations.pop_front()


func _annuler() -> void:
	if annulations.is_empty():
		message = "Rien à annuler"
		return
	var copie: Dictionary = annulations.pop_back()
	for c in COUCHES:
		salle.donnees[c] = copie[c]
	for cle in INFOS_SORTIES + ["arrivees", "butins", "ennemis_interdits", "coffres", "fouilles"]:
		salle.donnees[cle] = copie[cle]
	if copie.has("perspective"):
		salle.donnees["perspective"] = copie["perspective"]
		perspective.glisse = []
		perspective.maj_panneau()
	glisse_contenant = -1
	if mode_contenant != "" and contenant_choisi >= salle.donnees[mode_contenant].size():
		contenant_choisi = -1
		contenu_choisi = -1
	_remplir_ennemis()
	glisse = []
	glisse_butin = -1
	if butin_choisi >= salle.donnees["butins"].size():
		butin_choisi = -1
	_remplir_module()
	_change()


func _change() -> void:
	modifie = true
	salle._reconstruire_avant_plans()


static func _en_liste(polys: Array) -> Array:
	var res := []
	for poly in polys:
		var pts := []
		for p in poly:
			pts.append([int(roundf(p.x)), int(roundf(p.y))])
		res.append(pts)
	return res


## Nombres entiers écrits sans « .0 » (JSON de Godot lit tout en flottants ; les outils Python s'en servent d'indices).
static func _entiers(v):
	if v is float and v == floorf(v) and absf(v) < 1e15:
		return int(v)
	if v is Array:
		var a := []
		for x in v:
			a.append(_entiers(x))
		return a
	if v is Dictionary:
		var d := {}
		for k in v:
			d[k] = _entiers(v[k])
		return d
	return v


func _enregistrer() -> void:
	var id: String = salles[numero]
	var zones := {}
	for c in COUCHES:
		zones[c] = _en_liste(salle.donnees[c])
	for cle in INFOS_SORTIES + ["arrivees", "butins", "ennemis_interdits", "coffres", "fouilles"]:
		zones[cle] = salle.donnees[cle]
	# Perspective retouchée (couche Perspective) : gardée aussi dans les zones manuelles, que les importeurs et la mesure
	# automatique respectent (outils/detourer_sols.avec_perspective) ; une perspective déjà retouchée y reste.
	var manuelles = JSON.parse_string(FileAccess.get_file_as_string("res://outils/zones_manuelles/%s.json" % id)) 		if FileAccess.file_exists("res://outils/zones_manuelles/%s.json" % id) else null
	if perspective_modifiee or (manuelles is Dictionary and manuelles.has("perspective")):
		zones["perspective"] = salle.donnees["perspective"]
	var donnees := SallePeinte.lire_salle(id)
	for c in zones:
		donnees[c] = zones[c]
	var f := FileAccess.open("res://donnees/salles_peintes/%s.json" % id, FileAccess.WRITE)
	if f == null:
		message = "ÉCHEC : impossible d'écrire donnees/salles_peintes/%s.json" % id
		return
	f.store_string(JSON.stringify(_entiers(donnees), " ", false, true))
	f.close()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://outils/zones_manuelles"))
	f = FileAccess.open("res://outils/zones_manuelles/%s.json" % id, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(_entiers(zones), "", false))
		f.close()
	modifie = false
	perspective_enregistree = salle.donnees["perspective"].duplicate(true)
	perspective_modifiee = false
	Aventure.vider_interdits()
	message = "Enregistré : %s (le jeu et les importeurs utiliseront ces zones)" % id


# ---------------------------------------------------------------------------
# Onglet « Butin »
# ---------------------------------------------------------------------------

## Couche active du menu « Couche » : une couche de zones, « butin » ou « ennemis ».
func couche_active() -> String:
	if mode_contenant != "":
		return mode_contenant
	if mode_perspective:
		return "perspective"
	return "butin" if mode_butin else ("ennemis" if mode_ennemis else couche)


## Choisit la couche ``nom`` (LISTE_COUCHES) : zones, butin ou ennemis.
func choisir_couche(nom: String) -> void:
	trace.clear()
	glisse = []
	glisse_butin = -1
	glisse_contenant = -1
	contenant_choisi = -1
	contenu_choisi = -1
	mode_butin = nom == "butin"
	mode_ennemis = nom == "ennemis"
	mode_perspective = nom == "perspective"
	if perspective != null:
		perspective.glisse = []
	mode_contenant = nom if COULEURS_CONTENANTS.has(nom) else ""
	if not mode_butin and not mode_ennemis and not mode_perspective and mode_contenant == "":
		couche = nom
	elif couche in ONGLETS_ZONES:
		couche = "marche"
	if ONGLETS_ZONES.has(nom):
		message = ONGLETS_ZONES[nom]["message"]
	else:
		message = {"prisonniers": "Prisonniers : tracez la zone où le héros peut parler à chaque prisonnier peint dans l'image",
			"cachettes": "Cachettes : tracez les zones où le héros ne peut être ni vu ni entendu (Tab pour essayer)",
			"butin": "Butin : cliquez sur le sol pour poser le butin réglé à droite",
			"coffres": "Coffres : cliquez sur le sol pour poser un coffre (« Ouvrir (E) » dans le jeu), son contenu se règle à droite",
			"fouilles": "Fouilles : cliquez au pied d'un meuble peint pour y mettre « Fouiller (E) » ou « Ouvrir (E) », contenu à droite",
			"ennemis": "Ennemis : décochez à droite ceux qui ne doivent jamais se trouver dans cette salle",
			"perspective": "Perspective : réglez la taille du héros selon la profondeur (règles à gauche) et sa vitesse (à droite) ; Tab pour essayer"}.get(nom, "")
	if mode_ennemis:
		_remplir_ennemis()
	_remplir_module()
	_maj_menus()


func choisir_feux() -> void:
	choisir_couche("feux")


func choisir_eau() -> void:
	choisir_couche("eaux")


func choisir_zone(cle: String) -> void:
	choisir_couche(cle)


## Couche Butin (``butin`` vrai) ou retour aux zones (la couche de zones en cours, le sol après Feux / Eau).
func choisir_onglet(butin: bool) -> void:
	choisir_couche("butin" if butin else ("marche" if couche in ONGLETS_ZONES else couche))


## Panneau à droite (bordure de couleur), caché au départ.
func _panneau(couleur: Color) -> PanelContainer:
	var pan := PanelContainer.new()
	pan.position = Vector2(718, 36)
	pan.custom_minimum_size = Vector2(232, 0)
	pan.z_index = 100
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.07, 0.06, 0.09, 0.92)
	style.border_color = couleur
	style.set_border_width_all(1)
	style.set_corner_radius_all(6)
	style.set_content_margin_all(8)
	pan.add_theme_stylebox_override("panel", style)
	pan.visible = false
	add_child(pan)
	return pan


## Panneau de la couche « Ennemis » : une case par sorte d'ennemi (cochée : permis dans la salle).
func _creer_module_ennemis() -> void:
	module_ennemis = _panneau(COULEUR_ENNEMIS)
	var boite := VBoxContainer.new()
	module_ennemis.add_child(boite)
	var titre := Label.new()
	titre.text = "Ennemis permis dans la salle"
	titre.add_theme_color_override("font_color", COULEUR_ENNEMIS)
	boite.add_child(titre)
	boite.add_child(_petite_etiquette("Décoché : jamais posé ici, n'y entre pas"))
	for sorte in Aventure.SORTES_SALLE:
		var case := CheckBox.new()
		case.text = Aventure.NOMS_SORTES_SALLE[sorte]
		case.focus_mode = Control.FOCUS_NONE
		case.add_theme_font_size_override("font_size", 13)
		case.toggled.connect(func(on): permettre_ennemi(sorte, on))
		boite.add_child(case)
		cases_ennemis[sorte] = case
	var bas := HBoxContainer.new()
	boite.add_child(bas)
	for t in [["Tout permettre", true], ["Tout interdire", false]]:
		var b := Button.new()
		b.text = t[0]
		b.focus_mode = Control.FOCUS_NONE
		b.add_theme_font_size_override("font_size", 12)
		var tous: bool = t[1]
		b.pressed.connect(func(): permettre_tous(tous))
		bas.add_child(b)


## Coche ou décoche la sorte ``sorte`` (permise ou interdite dans la salle).
func permettre_ennemi(sorte: String, permis: bool) -> void:
	if _maj_module:
		return
	var interdits: Array = salle.donnees["ennemis_interdits"]
	if permis == not (sorte in interdits):
		return
	_memoriser()
	if permis:
		interdits.erase(sorte)
	else:
		interdits.append(sorte)
	_change()
	_remplir_ennemis()
	message = "%s %s dans cette salle" % [Aventure.NOMS_SORTES_SALLE[sorte], "permis" if permis else "interdit"]


func permettre_tous(permis: bool) -> void:
	_memoriser()
	salle.donnees["ennemis_interdits"] = [] if permis else Aventure.SORTES_SALLE.duplicate()
	_change()
	_remplir_ennemis()
	message = "Tous les ennemis %s dans cette salle" % ("permis" if permis else "interdits")


func _remplir_ennemis() -> void:
	if module_ennemis == null or salle == null:
		return
	var interdits: Array = salle.donnees.get("ennemis_interdits", [])
	for sorte in cases_ennemis:
		cases_ennemis[sorte].set_pressed_no_signal(not (sorte in interdits))


## Panneau de réglage du butin (à droite, visible dans la couche Butin).
func _creer_module() -> void:
	module = _panneau(COULEUR_BUTIN)
	var boite := VBoxContainer.new()
	module.add_child(boite)
	titre_module = Label.new()
	titre_module.text = "Butin"
	titre_module.add_theme_color_override("font_color", COULEUR_BUTIN)
	boite.add_child(titre_module)
	etiquette_choisi = _petite_etiquette("")
	etiquette_choisi.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART  # le panneau garde sa largeur
	etiquette_choisi.custom_minimum_size = Vector2(216, 0)
	boite.add_child(etiquette_choisi)
	# Coffres et points de fouille : action, contenu (liste d'objets) ; les réglages en dessous règlent l'objet choisi
	boite_contenant = VBoxContainer.new()
	boite.add_child(boite_contenant)
	etiquette_verbe = _petite_etiquette("Action proposée au héros")
	boite_contenant.add_child(etiquette_verbe)
	choix_verbe = OptionButton.new()
	choix_verbe.focus_mode = Control.FOCUS_NONE
	for v in NOMS_VERBES:
		choix_verbe.add_item(v + " (E)")
	choix_verbe.item_selected.connect(_verbe_choisi)
	boite_contenant.add_child(choix_verbe)
	etiquette_meuble = _petite_etiquette("Sorte de meuble")
	boite_contenant.add_child(etiquette_meuble)
	choix_meuble = OptionButton.new()
	choix_meuble.focus_mode = Control.FOCUS_NONE
	for m in Fouille.MEUBLES:
		choix_meuble.add_item(Fouille.NOMS_MEUBLES[m])
	choix_meuble.item_selected.connect(_meuble_choisi)
	boite_contenant.add_child(choix_meuble)
	case_hasard = CheckBox.new()
	case_hasard.text = "Butin au hasard selon le meuble"
	case_hasard.tooltip_text = "Tables dans donnees/fouilles.json (souvent rien) ; s'ajoute au contenu de la liste"
	case_hasard.focus_mode = Control.FOCUS_NONE
	case_hasard.add_theme_font_size_override("font_size", 12)
	case_hasard.toggled.connect(_hasard_coche)
	boite_contenant.add_child(case_hasard)
	boite_contenant.add_child(_petite_etiquette("Contenu (tout est reçu en une fois)"))
	liste_contenu = ItemList.new()
	liste_contenu.focus_mode = Control.FOCUS_NONE
	liste_contenu.custom_minimum_size = Vector2(216, 84)
	liste_contenu.add_theme_font_size_override("font_size", 12)
	liste_contenu.item_selected.connect(_contenu_choisi)
	boite_contenant.add_child(liste_contenu)
	var boutons := HBoxContainer.new()
	boite_contenant.add_child(boutons)
	for t in [["Ajouter un objet", _ajouter_contenu], ["Retirer l'objet", _retirer_contenu]]:
		var b := Button.new()
		b.text = t[0]
		b.focus_mode = Control.FOCUS_NONE
		b.add_theme_font_size_override("font_size", 12)
		b.pressed.connect(t[1])
		boutons.add_child(b)
	boite.add_child(_petite_etiquette("Type d'objet"))
	choix_categorie = OptionButton.new()
	choix_categorie.focus_mode = Control.FOCUS_NONE
	for c in Fouille.CATEGORIES_BUTIN:
		choix_categorie.add_item(Fouille.NOMS_BUTIN[c])
	choix_categorie.item_selected.connect(_categorie_choisie)
	boite.add_child(choix_categorie)
	etiquette_objet = _petite_etiquette("Objet")
	boite.add_child(etiquette_objet)
	choix_objet = OptionButton.new()
	choix_objet.focus_mode = Control.FOCUS_NONE
	choix_objet.fit_to_longest_item = false
	choix_objet.custom_minimum_size = Vector2(216, 0)
	choix_objet.item_selected.connect(_objet_choisi)
	boite.add_child(choix_objet)
	etiquette_quantite = _petite_etiquette("Nombre")
	boite.add_child(etiquette_quantite)
	choix_quantite = SpinBox.new()
	choix_quantite.max_value = 9999
	choix_quantite.value_changed.connect(func(v): _regler("quantite", int(v)))
	boite.add_child(choix_quantite)
	etiquette_rang = _petite_etiquette("Rang (0 : selon l'étage)")
	boite.add_child(etiquette_rang)
	choix_rang = SpinBox.new()
	choix_rang.max_value = 6
	choix_rang.value_changed.connect(func(v): _regler("rang", int(v)))
	boite.add_child(choix_rang)
	bouton_retirer = Button.new()
	bouton_retirer.text = "Retirer ce butin"
	bouton_retirer.focus_mode = Control.FOCUS_NONE
	bouton_retirer.pressed.connect(_retirer_choisi)
	boite.add_child(bouton_retirer)


func _petite_etiquette(t: String) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", 12)
	l.add_theme_color_override("font_color", Color(0.75, 0.72, 0.8))
	return l


## Butin que le module montre et règle : le butin choisi, sinon le modèle des prochains.
func butin_regle() -> Dictionary:
	if salle != null and mode_contenant != "":
		var c := contenant_regle()
		if not c.is_empty() and contenu_choisi >= 0 and contenu_choisi < c["contenu"].size():
			return c["contenu"][contenu_choisi]
		return modele_butin
	if salle != null and butin_choisi >= 0 and butin_choisi < salle.donnees.get("butins", []).size():
		return salle.donnees["butins"][butin_choisi]
	return modele_butin


## Coffre ou point de fouille choisi ({} : aucun).
func contenant_regle() -> Dictionary:
	if salle == null or mode_contenant == "" or contenant_choisi < 0 or contenant_choisi >= salle.donnees[mode_contenant].size():
		return {}
	return salle.donnees[mode_contenant][contenant_choisi]


## Change un réglage du butin choisi (et du modèle des prochains butins).
func _regler(cle: String, valeur) -> void:
	if _maj_module:
		return
	var b := butin_regle()
	if not is_same(b, modele_butin) and b.get(cle) != valeur:
		_memoriser()
		b[cle] = valeur
		_change()
	modele_butin[cle] = valeur


func _categorie_choisie(k: int) -> void:
	if _maj_module:
		return
	var b := butin_regle()
	var nouvelle: String = Fouille.CATEGORIES_BUTIN[k]
	# De l'or à un objet (ou l'inverse), le nombre repart de 0 : 40 pièces d'or ne deviennent pas 40 potions (2026-11-11)
	var raz := (String(b.get("categorie", "or")) == "or") != (nouvelle == "or")
	if not is_same(b, modele_butin):
		_memoriser()
		b["categorie"] = nouvelle
		b["objet"] = ""
		b["potion"] = ""
		if raz:
			b["quantite"] = 0
		_change()
	if (String(modele_butin.get("categorie", "or")) == "or") != (nouvelle == "or"):
		modele_butin["quantite"] = 0
	modele_butin["categorie"] = nouvelle
	modele_butin["objet"] = ""
	modele_butin["potion"] = ""
	_remplir_module()


func _objet_choisi(k: int) -> void:
	var c := String(butin_regle().get("categorie", "or"))
	if c == "potion":
		_regler("potion", POTIONS[k])
	elif c == "equipement":
		_regler("objet", EQUIPEMENTS[k])
	elif k == 0:
		_regler("objet", "")
	else:
		_regler("objet", choix_objet.get_item_text(k))


func _retirer_choisi() -> void:
	if mode_contenant != "":
		if contenant_choisi >= 0:
			_retirer_contenant(contenant_choisi)
	elif butin_choisi >= 0:
		_retirer_butin(butin_choisi)


## Met le module à jour d'après le butin réglé (champs utiles à sa catégorie seulement).
func _remplir_module() -> void:
	if module == null:
		return
	_maj_module = true
	var b := butin_regle()
	var c := String(b.get("categorie", "or"))
	etiquette_choisi.text = ("Butin %d choisi (clic droit : le retirer)" % (butin_choisi + 1)) if butin_choisi >= 0 \
		else "Réglage du prochain butin posé"
	titre_module.text = "Butin"
	titre_module.add_theme_color_override("font_color", COULEUR_BUTIN)
	bouton_retirer.text = "Retirer ce butin"
	boite_contenant.visible = mode_contenant != ""
	if mode_contenant != "":
		_remplir_contenant()
	choix_categorie.select(maxi(0, Fouille.CATEGORIES_BUTIN.find(c)))
	choix_objet.clear()
	var a_objet := c in ["potion", "equipement", "divers", "nourriture", "ingredient", "recette"]
	if c == "potion":
		for n in NOMS_POTIONS:
			choix_objet.add_item(n)
		choix_objet.select(maxi(0, POTIONS.find(String(b.get("potion", "")))))
	elif c == "equipement":
		for n in NOMS_EQUIPEMENTS:
			choix_objet.add_item(n)
		choix_objet.select(maxi(0, EQUIPEMENTS.find(String(b.get("objet", "")))))
	elif a_objet:
		choix_objet.add_item("Au hasard")
		var noms := AmeliorationsArmes.noms_recettes() if c == "recette" else ObjetsDivers.noms(c)
		for n in noms:
			choix_objet.add_item(n)
		choix_objet.select(noms.find(String(b.get("objet", ""))) + 1)
	etiquette_objet.visible = a_objet
	choix_objet.visible = a_objet
	etiquette_objet.text = "Sorte de potion" if c == "potion" else ("Pièce d'équipement" if c == "equipement" else "Objet")
	etiquette_quantite.text = "Pièces d'or (0 : au hasard)" if c == "or" else "Nombre (0 ou 1 : un seul)"
	choix_quantite.value = int(b.get("quantite", 0))
	var a_rang := c in ["arme", "equipement"]
	etiquette_rang.visible = a_rang
	choix_rang.visible = a_rang
	choix_rang.value = int(b.get("rang", 0))
	module.reset_size()
	_maj_module = false


## Partie « coffre / point de fouille » du panneau (titre, action, liste du contenu).
func _remplir_contenant() -> void:
	var nom: String = NOMS_CONTENANTS[mode_contenant]
	var c := contenant_regle()
	titre_module.text = "Coffre" if mode_contenant == "coffres" else "Point de fouille"
	titre_module.add_theme_color_override("font_color", COULEURS_CONTENANTS[mode_contenant])
	bouton_retirer.text = "Retirer ce " + nom
	var fouille := mode_contenant == "fouilles"
	etiquette_verbe.visible = fouille
	choix_verbe.visible = fouille
	choix_verbe.select(maxi(0, Fouille.VERBES.find(String(c.get("verbe", modele_verbe)))))
	etiquette_meuble.visible = fouille
	choix_meuble.visible = fouille
	var meuble := modele_meuble if c.is_empty() else String(c.get("meuble", "divers"))
	choix_meuble.select(maxi(0, Fouille.MEUBLES.find(meuble)))
	case_hasard.visible = fouille
	case_hasard.set_pressed_no_signal(true if c.is_empty() else bool(c.get("hasard", false)))
	liste_contenu.clear()
	if c.is_empty():
		etiquette_choisi.text = ("Cliquez au pied d'un meuble peint pour poser un point de fouille (butin au hasard selon le meuble)"
			if mode_contenant == "fouilles" else "Cliquez dans la salle pour poser un %s (son premier objet : réglage ci-dessous)" % nom)
		liste_contenu.add_item("(choisissez ou posez un %s)" % nom)
		liste_contenu.set_item_disabled(0, true)
		return
	etiquette_choisi.text = "%s %d choisi (clic droit : le retirer)" % [_majuscule(nom), contenant_choisi + 1]
	for b in c["contenu"]:
		liste_contenu.add_item(resume_butin(b))
	if c["contenu"].is_empty():
		liste_contenu.add_item("(rien de réglé à la main)" if bool(c.get("hasard", false)) else "(vide : « rien d'intéressant »)")
		liste_contenu.set_item_disabled(0, true)
	elif contenu_choisi >= 0 and contenu_choisi < c["contenu"].size():
		liste_contenu.select(contenu_choisi)


func _verbe_choisi(k: int) -> void:
	if _maj_module:
		return
	modele_verbe = Fouille.VERBES[k]
	var c := contenant_regle()
	if not c.is_empty() and String(c.get("verbe", "")) != modele_verbe:
		_memoriser()
		c["verbe"] = modele_verbe
		_change()
		message = "Point de fouille %d : « %s (E) »" % [contenant_choisi + 1, NOMS_VERBES[k]]


func _hasard_coche(oui: bool) -> void:
	if _maj_module:
		return
	var c := contenant_regle()
	if c.is_empty() or bool(c.get("hasard", false)) == oui:
		return
	_memoriser()
	c["hasard"] = oui
	_change()
	_remplir_module()
	message = "Point de fouille %d : %s" % [contenant_choisi + 1, "butin au hasard selon le meuble" if oui else "seulement le contenu de la liste"]


func _meuble_choisi(k: int) -> void:
	if _maj_module:
		return
	modele_meuble = Fouille.MEUBLES[k]
	var c := contenant_regle()
	if not c.is_empty() and String(c.get("meuble", "divers")) != modele_meuble:
		_memoriser()
		c["meuble"] = modele_meuble
		_change()
		message = "Point de fouille %d : %s" % [contenant_choisi + 1, Fouille.NOMS_MEUBLES[modele_meuble]]


func _contenu_choisi(k: int) -> void:
	if _maj_module:
		return
	var c := contenant_regle()
	if c.is_empty() or k >= c["contenu"].size():
		return
	contenu_choisi = k
	for cle in modele_butin:  # les prochains objets ajoutés reprennent ses réglages
		modele_butin[cle] = c["contenu"][k].get(cle, modele_butin[cle])
	_remplir_module()


## Ajoute au coffre (ou point de fouille) choisi un objet réglé comme le modèle.
func _ajouter_contenu() -> void:
	var c := contenant_regle()
	if c.is_empty():
		message = "Choisissez d'abord un %s (clic dessus) ou posez-en un" % NOMS_CONTENANTS.get(mode_contenant, "coffre")
		return
	_memoriser()
	c["contenu"].append(_modele_contenu())
	contenu_choisi = c["contenu"].size() - 1
	_change()
	_remplir_module()
	message = "Objet ajouté : %s" % resume_butin(c["contenu"][contenu_choisi])


func _retirer_contenu() -> void:
	var c := contenant_regle()
	if c.is_empty() or contenu_choisi < 0 or contenu_choisi >= c["contenu"].size():
		message = "Choisissez d'abord l'objet à retirer dans la liste"
		return
	_memoriser()
	c["contenu"].remove_at(contenu_choisi)
	contenu_choisi = mini(contenu_choisi, c["contenu"].size() - 1)
	_change()
	_remplir_module()
	message = "Objet retiré du contenu (Ctrl+Z pour annuler)"


## Un objet de contenu réglé comme le modèle (sans position).
func _modele_contenu() -> Dictionary:
	var b := modele_butin.duplicate()
	b.erase("x")
	b.erase("y")
	return b


## Pose un coffre ou un point de fouille au point ``m`` (un objet : le modèle) ; renvoie son index.
func poser_contenant(m: Vector2) -> int:
	_memoriser()
	var c := {"x": int(m.x), "y": int(m.y), "contenu": [_modele_contenu()]}
	if mode_contenant == "fouilles":
		c["verbe"] = modele_verbe
		c["meuble"] = modele_meuble
		c["hasard"] = true  # 2026-11-11 : butin au hasard selon le meuble, rien de réglé à la main
		c["contenu"] = []
	salle.donnees[mode_contenant].append(c)
	contenant_choisi = salle.donnees[mode_contenant].size() - 1
	contenu_choisi = 0 if not c["contenu"].is_empty() else -1
	_change()
	_remplir_module()
	message = "%s posé : %s" % [_majuscule(NOMS_CONTENANTS[mode_contenant]), resume_contenant(c)]
	return contenant_choisi


func _retirer_contenant(k: int) -> void:
	_memoriser()
	salle.donnees[mode_contenant].remove_at(k)
	contenant_choisi = -1
	contenu_choisi = -1
	_change()
	_remplir_module()
	message = "%s retiré (Ctrl+Z pour annuler)" % _majuscule(NOMS_CONTENANTS[mode_contenant])


static func _majuscule(t: String) -> String:
	return t.left(1).to_upper() + t.substr(1)


## Coffre ou point de fouille de la couche active sous le point ``m`` (le plus récent d'abord), ou −1.
func _contenant_sous(m: Vector2) -> int:
	var liste: Array = salle.donnees[mode_contenant]
	for k in range(liste.size() - 1, -1, -1):
		if Vector2(liste[k]["x"], liste[k]["y"]).distance_to(m) * echelle() < PRISE + 6:
			return k
	return -1


func _bouton_contenant(ev: InputEventMouseButton, m: Vector2) -> void:
	if ev.button_index == MOUSE_BUTTON_LEFT and ev.pressed:
		var k := _contenant_sous(m)
		if k >= 0:
			contenant_choisi = k
			contenu_choisi = 0 if not salle.donnees[mode_contenant][k]["contenu"].is_empty() else -1
			_memoriser()
			glisse_contenant = k
			if mode_contenant == "fouilles":
				modele_verbe = String(salle.donnees[mode_contenant][k].get("verbe", modele_verbe))
				modele_meuble = String(salle.donnees[mode_contenant][k].get("meuble", "divers"))
			_remplir_module()
		else:
			poser_contenant(m)
	elif ev.button_index == MOUSE_BUTTON_LEFT and not ev.pressed:
		if glisse_contenant >= 0:
			glisse_contenant = -1
			_change()
	elif ev.button_index == MOUSE_BUTTON_RIGHT and ev.pressed:
		var k := _contenant_sous(m)
		if k >= 0:
			_retirer_contenant(k)


## Texte court d'un coffre ou d'un point de fouille (au-dessus de son point dans l'éditeur).
func resume_contenant(c: Dictionary) -> String:
	var contenu: Array = c.get("contenu", [])
	var t := "vide" if contenu.is_empty() else (resume_butin(contenu[0]) if contenu.size() == 1 else "%d objets" % contenu.size())
	if bool(c.get("hasard", false)):
		t = "au hasard" if contenu.is_empty() else t + " + au hasard"
	if c.has("verbe"):
		var meuble := String(c.get("meuble", "divers"))
		return "%s%s : %s" % ["" if meuble == "divers" else Fouille.NOMS_MEUBLES.get(meuble, meuble) + " — ",
			NOMS_VERBES[maxi(0, Fouille.VERBES.find(String(c["verbe"])))], t]
	return "Coffre : " + t


## Texte court d'un butin (au-dessus de son point dans l'éditeur).
func resume_butin(b: Dictionary) -> String:
	var c := String(b.get("categorie", "or"))
	var q := int(b.get("quantite", 0))
	if c == "or":
		return "Or : %s" % (str(q) if q > 0 else "au hasard")
	var t: String = Fouille.NOMS_BUTIN.get(c, c)
	if c == "potion":
		t = "Potion (%s)" % NOMS_POTIONS[maxi(0, POTIONS.find(String(b.get("potion", ""))))].to_lower()
	elif c == "equipement" and String(b.get("objet", "")) != "":
		t = NOMS_EQUIPEMENTS[maxi(0, EQUIPEMENTS.find(String(b["objet"])))]
	elif String(b.get("objet", "")) != "":
		t = String(b["objet"])
	elif c != "arme":
		t += " au hasard"
	if c in ["arme", "equipement"] and int(b.get("rang", 0)) > 0:
		t += " (rang %d)" % int(b["rang"])
	return ("%d × %s" % [q, t]) if q > 1 else t


## Pose un butin (réglages du modèle) au point ``m`` de l'image ; renvoie son index.
func poser_butin(m: Vector2) -> int:
	_memoriser()
	var b := modele_butin.duplicate()
	b["x"] = int(m.x)
	b["y"] = int(m.y)
	salle.donnees["butins"].append(b)
	butin_choisi = salle.donnees["butins"].size() - 1
	_change()
	_remplir_module()
	message = "Butin posé : %s" % resume_butin(b)
	return butin_choisi


func _retirer_butin(k: int) -> void:
	_memoriser()
	salle.donnees["butins"].remove_at(k)
	butin_choisi = -1
	_change()
	_remplir_module()
	message = "Butin retiré (Ctrl+Z pour annuler)"


## Butin sous le point ``m`` de l'image (le plus récent d'abord), ou −1.
func _butin_sous(m: Vector2) -> int:
	var butins: Array = salle.donnees["butins"]
	for k in range(butins.size() - 1, -1, -1):
		if Vector2(butins[k]["x"], butins[k]["y"]).distance_to(m) * echelle() < PRISE + 4:
			return k
	return -1


func _bouton_butin(ev: InputEventMouseButton, m: Vector2) -> void:
	if ev.button_index == MOUSE_BUTTON_LEFT and ev.pressed:
		var k := _butin_sous(m)
		if k >= 0:
			butin_choisi = k
			_memoriser()
			glisse_butin = k
			for cle in modele_butin:  # les prochains butins reprennent ses réglages
				modele_butin[cle] = salle.donnees["butins"][k].get(cle, modele_butin[cle])
			_remplir_module()
		else:
			poser_butin(m)
	elif ev.button_index == MOUSE_BUTTON_LEFT and not ev.pressed:
		if glisse_butin >= 0:
			glisse_butin = -1
			_change()
	elif ev.button_index == MOUSE_BUTTON_RIGHT and ev.pressed:
		var k := _butin_sous(m)
		if k >= 0:
			_retirer_butin(k)


# ---------------------------------------------------------------------------
# Affichage
# ---------------------------------------------------------------------------

func _process(_delta: float) -> void:
	var id: String = salles[numero] if not salles.is_empty() else "?"
	var nom_couche: String = NOMS[couche]
	if couche == "prisonniers":
		nom_couche = "Prisonniers (%d zone(s) de dialogue)" % salle.donnees["prisonniers"].size()
	var onglet_zone: String = couche if couche in ONGLETS_ZONES and not mode_butin and not mode_ennemis and not mode_perspective else ""
	if mode_butin or mode_ennemis or mode_perspective or mode_contenant != "" or onglet_zone != "":
		nom_couche = nom_couche(couche_active())
	var lignes := ["%s%s  (%d/%d)   —   %s" % [id, " *" if modifie else "", numero + 1, salles.size(),
		("ÉDITION : couche %s" % nom_couche) if edition else "MARCHE : on essaie la salle (Tab pour éditer)"]]
	if edition:
		var m := _borne(souris())
		lignes.append("souris : %d, %d   zoom ×%.1f%s" % [m.x, m.y, zoom,
			("   ennemis interdits : %d" % salle.donnees["ennemis_interdits"].size()) if mode_ennemis
			else ("   %s : %d posé(s)" % [PLURIELS_CONTENANTS[mode_contenant], salle.donnees[mode_contenant].size()]) if mode_contenant != ""
			else ("   butin : %d posé(s)" % salle.donnees["butins"].size()) if mode_butin
			else ("   zones : %d" % salle.donnees[onglet_zone].size()) if onglet_zone != "" else ""])
	if message != "":
		lignes.append(message)
	texte.text = "\n".join(lignes)
	aide.visible = true
	aide.text = ((OutilPerspective.AIDE if mode_perspective else AIDE_ENNEMIS if mode_ennemis else (AIDE_CONTENANTS % nom_couche(mode_contenant)) if mode_contenant != "" else AIDE_BUTIN if mode_butin else String(ONGLETS_ZONES[onglet_zone]["aide"]) if onglet_zone != "" else AIDE) if aide_complete else "F1 : aide des commandes") if edition 		else "MARCHE — flèches ou ZQSD : marcher   Maj : courir / marcher (%s)   R : héros au départ   Tab : revenir à l'édition" % ("il court" if salle.course else "il marche")
	aide.position.y = 540 - 8 - aide.get_line_count() * 17
	calque.visible = edition or voir_zones
	calque.queue_redraw()
	module.visible = edition and (mode_butin or mode_contenant != "")
	module_ennemis.visible = edition and mode_ennemis
	perspective.panneau.visible = edition and mode_perspective
	if perspective.panneau.visible:
		perspective.maj_infos()


class Calque extends Node2D:
	var editeur

	func _draw() -> void:
		var ed = editeur
		var e: float = 1.0 / ed.echelle()
		var police := ThemeDB.fallback_font
		for c in COUCHES:
			var col: Color = COULEURS[c]
			var actif: bool = ed.edition and c == ed.couche and not ed.mode_perspective
			var polys: Array = ed.salle.donnees[c]
			for i in polys.size():
				var poly: PackedVector2Array = polys[i]
				if poly.size() < 3:
					continue
				col = COULEURS[c]
				var potentielles: Array = ed.salle.donnees.get("sorties_potentielles", [])
				if c == "sorties" and i < potentielles.size() and bool(potentielles[i]):
					col = COULEUR_POTENTIELLE
				draw_colored_polygon(poly, Color(col, 0.30 if actif else 0.12))
				var ferme := PackedVector2Array(poly)
				ferme.append(poly[0])
				draw_polyline(ferme, col if actif else Color(col.darkened(0.3), 0.7), (2.0 if actif else 1.0) * e)
				if actif:
					for p in poly:
						draw_circle(p, 3.5 * e, Color.WHITE)
						draw_circle(p, 2.2 * e, col)
				# Étiquette des sorties (numéro et direction) et des prisonniers
				if (c in ["sorties", "prisonniers", "feux", "eaux"]) and (actif or ed.voir_zones):
					var centre := Vector2.ZERO
					for p in poly:
						centre += p
					centre /= poly.size()
					var t := ({"feux": "feu %d", "eaux": "eau %d"}.get(c, "prisonnier %d") as String) % (i + 1)
					if c == "sorties":
						var dirs: Array = ed.salle.donnees["directions_sorties"]
						t = "%d : %s" % [i + 1, NOMS_DIRECTIONS.get(dirs[i] if i < dirs.size() else "", "?")]
						if col == COULEUR_POTENTIELLE:
							t += " (potentielle)"
					draw_set_transform(centre, 0, Vector2(e, e))
					draw_string_outline(police, Vector2(-70, 5), t, HORIZONTAL_ALIGNMENT_CENTER, 140, 14, 4, Color.BLACK)
					draw_string(police, Vector2(-70, 5), t, HORIZONTAL_ALIGNMENT_CENTER, 140, 14, Color.WHITE)
					draw_set_transform(Vector2.ZERO)
		# Butin posé (onglet Butin ; montré aussi dans l'onglet Zones et en marchant avec F2)
		if ed.mode_butin or ed.voir_zones:
			var butins: Array = ed.salle.donnees.get("butins", [])
			for k in butins.size():
				var b: Dictionary = butins[k]
				var c := Vector2(b["x"], b["y"])
				var choisi: bool = ed.mode_butin and k == ed.butin_choisi
				draw_circle(c, 7.0 * e, Color(COULEUR_BUTIN, 0.9 if ed.mode_butin else 0.45))
				draw_circle(c, (11.0 if choisi else 7.0) * e, Color.WHITE if choisi else Color.BLACK, false, 2.0 * e)
				var t: String = ed.resume_butin(b)
				draw_set_transform(c + Vector2(0, -14 * e), 0, Vector2(e, e))
				draw_string_outline(police, Vector2(-100, 0), t, HORIZONTAL_ALIGNMENT_CENTER, 200, 13, 4, Color.BLACK)
				draw_string(police, Vector2(-100, 0), t, HORIZONTAL_ALIGNMENT_CENTER, 200, 13, Color.WHITE if choisi else COULEUR_BUTIN)
				draw_set_transform(Vector2.ZERO)
		# Coffres (carré) et points de fouille (losange), montrés comme le butin
		for cle in COULEURS_CONTENANTS:
			var actif_c: bool = ed.mode_contenant == cle
			if not (actif_c or ed.voir_zones):
				continue
			var col_c: Color = COULEURS_CONTENANTS[cle]
			var liste: Array = ed.salle.donnees.get(cle, [])
			for k in liste.size():
				var cont: Dictionary = liste[k]
				var c := Vector2(cont["x"], cont["y"])
				var choisi: bool = actif_c and k == ed.contenant_choisi
				var r := (11.0 if choisi else 8.0) * e
				var forme := PackedVector2Array([c + Vector2(-r, -r), c + Vector2(r, -r), c + Vector2(r, r), c + Vector2(-r, r)])
				if cle == "fouilles":
					forme = PackedVector2Array([c + Vector2(0, -r), c + Vector2(r, 0), c + Vector2(0, r), c + Vector2(-r, 0)])
				draw_colored_polygon(forme, Color(col_c, 0.9 if actif_c else 0.45))
				var bord := PackedVector2Array(forme)
				bord.append(forme[0])
				draw_polyline(bord, Color.WHITE if choisi else Color.BLACK, 2.0 * e)
				var t: String = ed.resume_contenant(cont)
				draw_set_transform(c + Vector2(0, -16 * e), 0, Vector2(e, e))
				draw_string_outline(police, Vector2(-110, 0), t, HORIZONTAL_ALIGNMENT_CENTER, 220, 13, 4, Color.BLACK)
				draw_string(police, Vector2(-110, 0), t, HORIZONTAL_ALIGNMENT_CENTER, 220, 13, Color.WHITE if choisi else col_c)
				draw_set_transform(Vector2.ZERO)
		if ed.mode_perspective and ed.edition:
			ed.perspective.dessiner(self, e)
		if not ed.trace.is_empty():
			var col: Color = COULEURS[ed.couche]
			var pts := PackedVector2Array(ed.trace)
			if ed.edition:
				pts.append(ed._borne(ed.souris()))
			draw_polyline(pts, Color.WHITE, 2.0 * e)
			for p in ed.trace:
				draw_circle(p, 3.5 * e, col)
			draw_circle(ed.trace[0], 6.0 * e, Color.WHITE, false, 1.5 * e)
		if not ed.salle.heros.visible:
			return
		var pied: Vector2 = ed.salle.heros.position
		draw_circle(pied, ed.salle.hauteur(pied.y) * 0.1, Color(1, 1, 1, 0.8), false, 1.5 * e)
