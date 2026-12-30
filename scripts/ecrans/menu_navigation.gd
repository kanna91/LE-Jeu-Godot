extends Ecran
## Écran d'exploration (menu_navigation.explorer) : salle, mini-carte, boules de vie
## et de mana, menus, déplacements, actions de la salle, sorts de soin hors combat.
## Résultat : « quitter », « menu », ["charger", nom] ou ["mort", cause].
##
## La salle est une salle peinte (SallePeinte, sous l'interface) : chaque salle du plan reçoit une des salles
## peintes (PlanSalles), et franchir une de ses portes mène à la salle voisine correspondante (fondu au noir, puis
## donjon.avancer : combats, coffres, pièges...). Une porte sans salle derrière est condamnée.
##
## Depuis le 2026-12-27 (demandes de l'utilisateur), le héros ne marche plus : une fenêtre propose ce qu'il peut faire ici
## (``options_salle`` : fouiller un endroit précis de la salle, parler, affronter le boss, changer de salle...) et l'action
## est immédiate. Aucun ennemi ne se montre dans les salles : ils surgissent quand la barre de bruit de la salle est pleine
## (chaque fouille en fait un peu, un échec davantage, un échec critique beaucoup), et le combat commence.

## Tuiles des menus (l'écran du sphérier, touche T, a été retiré le 2026-10-31 avec le sphérier).
const ICONES := [["magie", "Grimoire", "Grimoire", "M"],
	["caracteristiques", "Stats", "Caractéristiques", "C"], ["inventaire", "Sac", "Inventaire", "I"]]
const TUILE := Vector2(78, 62)
const X_TUILES := 704
const Y_TUILES := 8
const COULEUR_PICTO := Color8(232, 190, 110)
const COULEUR_PICTO_SURVOL := Color8(255, 226, 150)
const BOUTON_MENU := Rect2(636, 22, 58, 32)
## Bandeau : étage, salle et ressources ; de la largeur des panneaux qu'il surmonte (2026-12-28, demande de l'utilisateur).
const BANDEAU := Rect2(8, 8, 268, 60)
## Boule violette des âmes, en haut au milieu.
const CENTRE_AMES := Vector2(480, 42)
const DIAMETRE_AMES := 70.0
const RECT_CARTE := Rect2(740, 76, 210, 165)
const DIRECTIONS := ["Gauche", "Tout droit", "Droite", "Reculer"]
const ACTIONS_DROITE := ["Se reposer", "Monter", "Descendre"]
const AIDES_ACTIONS := {
	"Se reposer": "Dormir dans ce lit : PV et mana au maximum, mais tous les ennemis à venir deviennent plus forts.",
	"Monter": "Passer à l'étage supérieur.",
	"Descendre": "Revenir à l'étage précédent (salle du boss).",
}
## Fenêtre d'options : place, hauteur de l'en-tête et d'une ligne (réduite s'il y a beaucoup d'options).
const FENETRE := Rect2(8, 104, 268, 316)
const ENTETE_FENETRE := 30.0
const HAUTEUR_OPTION := 30.0
const NOMS_SORTIES := {"devant": "Haut", "gauche": "Gauche", "droite": "Droite", "bas": "Bas"}
const NOMS_PASSAGES := {"Tout droit": "Haut", "Gauche": "Gauche", "Droite": "Droite", "Reculer": "Bas"}
const NOMS_PNJ := {"diablotin": "au diablotin", "succube": "à la succube", "prisonnier": "au prisonnier",
	"prisonnier_cellule": "au prisonnier"}
const NOMS_COMMIS := {"cuisine": "au commis de cuisine", "cellier": "au commis du cellier", "cuisiniere": "à la cuisinière",
	"armurier": "au forgeron", "alchimiste": "à l'alchimiste", "enchanteur": "à l'enchanteresse",
	"apprenti_forgeron": "à l'apprenti forgeron", "apprenti_alchimiste": "à l'apprenti alchimiste",
	"bibliothecaire": "à la bibliothécaire", "assistante": "à l'assistante"}
## Titre de chaque partie de la fenêtre, dans l'ordre.
const SECTIONS := {"fouille": "Où fouiller ?", "ici": "Dans la salle", "voisine": "Salles voisines",
	"ou": "Caché : où aller ?"}
const HAUTEUR_TITRE := 27.0
## Flèches de déplacement (2026-12-28, demande de l'utilisateur) : toujours à la même place, un rubis rouge quand on peut passer, gris
## sinon. Les touches ne changent plus d'une salle à l'autre : flèches du clavier ou ZQSD (croix de la manette).
const FLECHES := {"haut": Rect2(465, 438, 30, 30), "gauche": Rect2(438, 464, 30, 30), "droite": Rect2(492, 464, 30, 30),
	"bas": Rect2(465, 490, 30, 30)}
## Avertissements à côté des flèches (« Gauche : ennemi ! »), sans recouvrir le héros.
const PLACES_ALERTES := {"gauche": Vector2(378, 456), "haut": Vector2(580, 428), "droite": Vector2(586, 456), "bas": Vector2(580, 484)}
const TOUCHES_FLECHES := {KEY_UP: "haut", KEY_Z: "haut", KEY_DOWN: "bas", KEY_S: "bas", KEY_LEFT: "gauche", KEY_Q: "gauche",
	KEY_RIGHT: "droite", KEY_D: "droite"}
const LIBELLES_FLECHES := {"haut": "Haut", "bas": "Bas", "gauche": "Gauche", "droite": "Droite"}
## Parties de la fenêtre refermées d'un clic sur leur titre (menu déroulant), gardées d'une salle à l'autre.
static var replies := {}
const RECT_BRUIT := Rect2(8, 72, 268, 28)

var joueur
var donjon
var message_nav := ""
var message_fin := 0.0
var dernier_instant := 0.0
## Salle peinte affichée sous l'interface, et salle du plan qu'elle montre ([étage, id]).
var salle_peinte: SallePeinte
## Mort par un mal persistant déjà signalée (fin de partie demandée une seule fois).
var _mort_signalee := false
var salle_affichee := []
## Héros caché dans une salle où il y a un ennemi : ce qu'il voit, et ses chances de passer par chaque sortie.
var vue_cachette: VueCachette = null
var passage_discret: PassageDiscret = null
## Vrai pendant le passage d'une salle à l'autre (fondu, événements de la salle).
var passage_en_cours := false
## Objets à fouiller de la salle affichée (dictionnaires du plan, dans l'ordre de salle_peinte.objets).
var objets_salle: Array = []
## Longueur affichée de la barre de bruit : elle rejoint peu à peu le bruit de la salle.
var _bruit_affiche := 0.0
## Minuteur caché du geôlier (2026-12-28, demande de l'utilisateur) : secondes passées dans cette salle. À zéro quand on change de
## salle ; arrêté en combat, dialogue ou menu (cet écran est alors en pause) et quand la fenêtre du jeu n'est pas devant.
const MINUTEUR_PAS := 80.0
const MINUTEUR_CLES := 105.0
const MINUTEUR_GEOLIER := 120.0
var minuteur := 0.0
var _hors_fenetre := false
## Un contact avec un ennemi est en cours de traitement (combat, capture).
var _occupe_contact := false


func preparer(j, d) -> Ecran:
	joueur = j
	donjon = d
	dernier_instant = Animations.temps()
	particules_fond = false
	salle_peinte = SallePeinte.new()
	salle_peinte.commande_manuelle = false
	add_child(salle_peinte)
	move_child(salle_peinte, 0)
	salle_peinte.sortie_atteinte.connect(_sortie_atteinte)
	for e in donjon.plan_donjon:  # anciennes parties : un ennemi par salle, élites hors des passages obligés
		if Aventure.meta(donjon, int(e)).get("prepare", false):
			Aventure.retirer_prisonniers_sans_quete(donjon, int(e))
			Aventure.garder_diablotins(donjon, int(e))
			Aventure.ranger_squelettes(donjon, int(e))
			Aventure.separer_paisibles(donjon, int(e))
			Aventure.ecarter_des_salles_paisibles(donjon, int(e))
			Aventure.ranger_ennemis(donjon, int(e))
			Aventure.garder_un_geolier(donjon, int(e))
	_afficher_salle(-1)
	if salle_peinte.presences != null:
		salle_peinte.presences.contact.connect(_contact)
	return self


## Montre la salle peinte de la salle actuelle du plan ; le héros arrive à la sortie ``arrivee``
## (-1 : en bas de l'image).
func _afficher_salle(arrivee: int) -> void:
	_quitter_cachette()
	var etage: int = donjon.salle_actuelle[0]
	PlanSalles.attribuer(donjon, etage)
	var s: Dictionary = donjon.salle_courante()
	salle_affichee = [etage, int(donjon.salle_actuelle[1])]
	minuteur = 0.0
	var info: Dictionary = s.get("salle_peinte", {})
	# Objets à fouiller : tirés à la première visite de la salle (Fouille), enregistrés dans le plan
	var image := String(info.get("image", "salle1"))
	objets_salle = Fouille.objets_salle(s, image) if not info.is_empty() else []
	salle_peinte.charger(image, arrivee, bool(info.get("miroir", false)), Fouille.a_afficher(objets_salle, image), PlanSalles.est_soin(s) and bool(s.get("soin_utilise", false)))
	var feu_ici := Cuisine.feu(joueur, s)
	if not feu_ici.is_empty():
		salle_peinte.afficher_feu_camp(Vector2(float(feu_ici["x"]), float(feu_ici["y"])))
	# Bas de l'image (hors de l'image), passage sur le bord du sol d'une grande salle (type « bord ») ou sortie
	# potentielle (2026-11-03) sans salle derrière : mur invisible, pas de porte condamnée. Le passage vers un autre
	# niveau (fond d'un couloir de prison, entrée des cryptes) reste ouvert.
	var murees := []
	var condamnees := []
	var sorties: Array = info.get("sorties", [])
	var dirs := salle_peinte.directions_sorties()
	var passage := int(info.get("passage", -1))
	for i in mini(sorties.size(), dirs.size()):
		if i == passage:
			continue
		if sorties[i] == null and PlanSalles.fermee_sans_se_voir(image, i, dirs[i]):
			murees.append(i)
		elif sorties[i] == null:
			condamnees.append(i)
	salle_peinte.murer(murees)
	# Portes qui s'ouvrent : celles déjà ouvertes restent ouvertes, comme celle par où l'on arrive ;
	# une porte condamnée ne s'ouvre pas.
	var ouvertes: Array = info.get("portes_ouvertes", []).duplicate()
	if arrivee >= 0:
		ouvertes.append(arrivee)
	salle_peinte.definir_portes(ouvertes, condamnees)
	# Donjon d'aventure : personnages, objets, boss et ennemis de la salle (Aventure.ennemis_visibles) ; personne ne bouge.
	# Les chasseurs (geôliers, chevalier) ne se montrent pas (2026-12-27).
	if not info.is_empty():
		_placer_presences(s)
	Fouille.calmer(s, joueur)
	_bruit_affiche = float(s.get("bruit", 0))
	salle_peinte.pacte_voile = Aventure.pacte_actif(donjon, "voile")


func _placer_presences(s: Dictionary) -> void:
	_en_course = Marchand.en_course(joueur)
	salle_peinte.placer_presences(Aventure.presences(donjon, s).filter(
		func(p): return not Aventure.est_rodeur(p) or p in Aventure.ennemis_visibles(s)))
	for e in salle_peinte.presences.entites:
		e["etat"] = "immobile"


## Les apprentis partent à leur réserve ou en reviennent (Marchand.TRAJET) : la salle affichée suit, et le dit au héros s'il y est.
var _en_course := false


func _suivre_apprentis() -> void:
	if Marchand.en_course(joueur) == _en_course or passage_en_cours or salle_peinte.presences == null:
		return
	var s: Dictionary = donjon.salle_courante()
	var commis := func() -> Array:
		return s.get("presences", []).filter(func(p): return p.get("sous", "") == "commis").map(func(p): return p["role"])
	var avant: Array = commis.call()
	_en_course = not _en_course
	Aventure.presences(donjon, s)
	var apres: Array = commis.call()
	if avant == apres:
		return
	_placer_presences(s)
	for role in apres.filter(func(r): return not r in avant):
		_ajouter_message(Dialogues.texte("commis_%s/%s" % [role, "arrive" if _en_course else "retour"]))
	for role in avant.filter(func(r): return not r in apres):
		_ajouter_message(Dialogues.texte("commis_%s/part" % role))


## En arrivant chez un apprenti parti à sa réserve : où il est, et quand il revient.
func _annoncer_absents() -> void:
	for role in Aventure.apprentis_partis(donjon, donjon.salle_courante()):
		_ajouter_message(Dialogues.texte("commis_%s/absent" % role, {"attente": Marchand.attente(joueur)}))


## Retient les portes ouvertes de la salle affichée (dans le plan du donjon, donc dans la sauvegarde).
func _retenir_portes_ouvertes() -> void:
	var info = donjon.salle_courante().get("salle_peinte", null)
	if info is Dictionary and not salle_peinte.portes_ouvertes().is_empty():
		info["portes_ouvertes"] = salle_peinte.portes_ouvertes()


## Lettre de direction du plan (t, g, d, r) vers la salle voisine ``dest``.
func _lettre_vers(dest: String) -> String:
	var etage = donjon.salle_actuelle[0]
	if not donjon.plan_donjon[etage].has(dest):
		return ""  # passage vers un autre niveau
	var ici: Vector2i = donjon.salle_courante().get("position", Vector2i.ZERO)
	var la: Vector2i = donjon.plan_donjon[etage].get(dest, {}).get("position", Vector2i.ZERO)
	return {Vector2i(0, 1): "t", Vector2i(-1, 0): "g", Vector2i(1, 0): "d", Vector2i(0, -1): "r"}.get(la - ici, "")


## Le héros prend la sortie ``i`` de la salle peinte (option de la fenêtre).
func _sortie_atteinte(i: int) -> void:
	# Pas de contrôle de _occupe : le clic (ou la touche) qui choisit la sortie est justement en cours de traitement
	if passage_en_cours or _ferme:
		return
	var info_salle: Dictionary = donjon.salle_courante().get("salle_peinte", {})
	if i == int(info_salle.get("passage", -1)) and donjon.salle_courante().has("passage_niveau"):
		await _changer_de_niveau()
		return
	var sorties: Array = info_salle.get("sorties", [])
	var dest = sorties[i] if i < sorties.size() else null
	if dest == null:
		message_nav = "Cette porte est condamnée."
		message_fin = Animations.temps() + 2.5
		salle_peinte.reculer_de_la_sortie()
		return
	await _franchir(str(dest), i)


## Passe dans la salle voisine ``dest`` : fondu au noir, événements de la salle (combat, coffre,
## piège...), puis la nouvelle salle peinte, le héros devant la porte par laquelle il est entré.
## ``sortie`` : la sortie prise (-1 : flèche d'un passage sans porte) ; retenue pour revenir par elle.
func _franchir(dest: String, sortie := -1) -> void:
	var lettre := _lettre_vers(dest)
	if lettre == "" or passage_en_cours:
		return
	if Aventure.verrouillee(donjon, dest):
		var verrou := Aventure.ouvrir_verrou(donjon, dest)
		message_nav = verrou[1]
		message_fin = Animations.temps() + 3.5
		if not verrou[0]:
			if sortie >= 0:
				salle_peinte.reculer_de_la_sortie()
			return
	passage_en_cours = true
	salle_peinte.actif = false
	var origine := str(donjon.salle_actuelle[1])
	_retenir_portes_ouvertes()
	var info = donjon.salle_courante().get("salle_peinte", null)
	if info is Dictionary and sortie >= 0:
		var prises: Dictionary = info.get("sortie_prise", {})
		prises[dest] = sortie
		info["sortie_prise"] = prises
		# La porte prise reste ouverte
		var ouvertes: Array = info.get("portes_ouvertes", [])
		if not sortie in ouvertes:
			ouvertes.append(sortie)
		info["portes_ouvertes"] = ouvertes
	await salle_peinte.fondu(1.0)
	_retenir_chemin()
	await donjon.avancer(lettre)
	if _apres_action():
		passage_en_cours = false
		return
	Aventure.ronde_geoliers(donjon)
	var arrivee := PlanSalles.sortie_vers(donjon.salle_courante(), origine)
	_afficher_salle(arrivee)
	await salle_peinte.fondu(0.0)
	await _accueil()


## Passe par le passage de la salle (« passage_niveau ») vers un autre niveau : du fond d'un couloir de prison aux
## cryptes, ou d'une entrée des cryptes au couloir de sa prison (2026-11-03). Le héros arrive devant le passage de
## l'autre côté.
func _changer_de_niveau() -> void:
	var lien: Dictionary = donjon.salle_courante().get("passage_niveau", {})
	var niveau := int(lien.get("niveau", 0))
	var dest := String(lien.get("salle", ""))
	if passage_en_cours or dest == "" or not donjon.plan_donjon.get(niveau, {}).has(dest):
		message_nav = "Le passage est obstrué."
		message_fin = Animations.temps() + 2.5
		salle_peinte.reculer_de_la_sortie()
		return
	passage_en_cours = true
	salle_peinte.actif = false
	_retenir_portes_ouvertes()
	await salle_peinte.fondu(1.0)
	donjon.salle_courante()["visitee"] = true
	_retenir_chemin()
	donjon._d["salle_actuelle"] = [niveau, int(dest)]
	Aventure.preparer_etage(donjon, niveau)
	await donjon.generer_rencontre()
	if _apres_action():
		passage_en_cours = false
		return
	_afficher_salle(int(donjon.salle_courante().get("salle_peinte", {}).get("passage", -1)))
	if Donjon.est_niveau_unique(niveau):
		message_nav = "Vous descendez dans les cryptes." if niveau == Donjon.NIVEAU_CRYPTES else "Vous entrez dans %s." % Donjon.nom_niveau(niveau)
	else:
		message_nav = "Vous remontez dans la prison." if donjon.salle_courante().has("prison") else "Vous revenez dans le donjon."
	message_fin = Animations.temps() + 3.0
	await salle_peinte.fondu(0.0)
	await _accueil()


## Fin d'une entrée dans une salle (``passage_en_cours`` est vrai) : les ennemis hostiles qui s'y trouvent attaquent le héros
## (2026-12-27, demande de l'utilisateur : des ennemis présents quand on arrive), puis le joueur reprend la main.
func _accueil() -> void:
	var ici: Array = donjon.salle_actuelle.duplicate()
	var geolier := Aventure.geolier_ici(donjon)
	if not geolier.is_empty():
		message_nav = await _rencontre_geolier(geolier)
		message_fin = Animations.temps() + 6
		if _apres_action():
			passage_en_cours = false
			return
	var hostiles := ennemis_presents() if donjon.salle_actuelle == ici else []
	if not hostiles.is_empty():
		for p in hostiles:
			if salle_peinte.presences.position_de(p) == null:
				salle_peinte.presences.ajouter_immobile(p)
		await get_tree().create_timer(0.6).timeout  # le temps de voir la salle et ses occupants
		var seul: bool = hostiles.size() == 1 and Aventure.membres(hostiles[0]).size() == 1
		message_nav = await _rencontre_ennemis(hostiles, "Un ennemi !" if seul else "Des ennemis !",
			"Un ennemi rôde dans la salle. Il ne vous a pas encore vu." if seul else "Des ennemis rôdent dans la salle. Ils ne vous ont pas encore vu.")
		message_nav = await _verifier_bruit(message_nav)
		message_fin = Animations.temps() + 6
		if _apres_action():
			passage_en_cours = false
			return
	salle_peinte.actif = true
	passage_en_cours = false
	_annoncer_absents()
	_annoncer_geolier()


## Le geôlier se fait entendre quand il est à 3 salles ou moins : pas lourds derrière une porte, clés au loin.
func _annoncer_geolier() -> void:
	var c := Aventure.geolier_proche(donjon)
	if c.is_empty() or c[2] > 3 or c[2] < 1:
		return
	if c[2] > 1:
		Sons.jouer("cles", -16.0)
		_ajouter_message("Des clés tintent au loin...")
		return
	Sons.jouer("pas_lourds", -6.0)
	var ou := ""
	for o in options_salle():
		if o["section"] == "voisine" and String(o["detail"]).ends_with(PAS_DERRIERE):
			ou = " (%s)" % String(o["libelle"]).to_lower()
	_ajouter_message("Des pas lourds, juste derrière une porte%s." % ou)


const PAS_DERRIERE := "des pas !"


func _ajouter_message(texte: String) -> void:
	message_nav = (message_nav + " " + texte) if message_nav != "" and Animations.temps() < message_fin else texte
	message_fin = Animations.temps() + 5


## Le minuteur caché avance ; des pas, puis des clés, puis le geôlier entre.
func _avancer_minuteur(delta: float) -> void:
	if passage_en_cours or _ferme or _hors_fenetre or not Aventure.geolier_peut_venir(donjon):
		return
	var avant := minuteur
	minuteur += delta
	if avant < MINUTEUR_PAS and minuteur >= MINUTEUR_PAS:
		Sons.jouer("pas_lourds", -12.0)
		_ajouter_message("Des pas lourds résonnent dans les couloirs...")
	elif avant < MINUTEUR_CLES and minuteur >= MINUTEUR_CLES:
		Sons.jouer("cles", -5.0)
		_ajouter_message("Des clés tintent, tout près. Quelqu'un vient.")
	elif minuteur >= MINUTEUR_GEOLIER:
		minuteur = 0.0
		_geolier_entre()


func _geolier_entre() -> void:
	passage_en_cours = true
	salle_peinte.actif = false
	message_nav = await _rencontre_geolier(Aventure.faire_entrer_geolier(donjon))
	message_fin = Animations.temps() + 6
	if _apres_action():
		passage_en_cours = false
		return
	salle_peinte.actif = true
	passage_en_cours = false


func _notification(quoi: int) -> void:
	if quoi == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_hors_fenetre = true
	elif quoi == NOTIFICATION_APPLICATION_FOCUS_IN:
		_hors_fenetre = false


## Ennemis hostiles de la salle. S'il y en a quand le joueur a la main, c'est que le héros est caché.
func ennemis_presents() -> Array:
	return Aventure.ennemis_visibles(donjon.salle_courante(), true)


## Face à des ennemis (2026-12-28, demande de l'utilisateur : comme avec le geôlier) : combattre, ou se cacher. Caché, le héros ne
## peut plus fouiller ; il peut tenter de passer dans une autre salle (``PassageDiscret``) ou attaquer. Repéré : combat, et l'ennemi
## joue en premier. Renvoie le message.
func _rencontre_ennemis(liste: Array, titre: String, texte: String) -> String:
	var salle: Dictionary = donjon.salle_courante()
	var cachette := Aventure.chance_cachette(salle)
	var choix := await Ecrans.dialogue(titre, texte + " Caché, vous ne pourrez rien fouiller ; repéré, vous le laissez frapper le premier.",
		["Combattre", "Me cacher (%s)" % Aventure.texte_discretion(cachette, joueur)], Color8(190, 70, 60))
	if choix != 1:
		return await _combattre_tous(liste, false)
	var reussie := Aventure.discretion_reussie(cachette, joueur)
	await Ecrans.scene_cachette(salle_peinte, reussie, liste[0])
	if not reussie:
		return await _combattre_tous(liste, true)
	return "Vous êtes caché. Choisissez dans quelle direction partir."


## Combat contre chaque présence de ``liste``, jusqu'à la mort ou la fuite. ``surpris`` : les ennemis jouent en premier.
func _combattre_tous(liste: Array, surpris: bool) -> String:
	var ici: Array = donjon.salle_actuelle.duplicate()
	var message := ""
	for p in liste:
		message = await _combattre(p, surpris)
		surpris = false
		if Statistiques.mort or donjon.salle_actuelle != ici:
			break
	return message


# ---------------------------------------------------------------------------
# Caché : partir sans être vu (2026-12-29, demande de l'utilisateur)
# ---------------------------------------------------------------------------

## Vrai tant que le héros est caché dans la salle : la vue reste celle de la cachette et la fenêtre propose où aller.
func est_cache() -> bool:
	return vue_cachette != null


func _se_cacher() -> void:
	for p in ennemis_presents():
		if salle_peinte.presences.position_de(p) == null:
			salle_peinte.presences.ajouter_immobile(p)
	passage_discret = PassageDiscret.new().preparer(salle_peinte)
	vue_cachette = VueCachette.new().preparer(self, salle_peinte, ennemis_presents()[0])
	add_child(vue_cachette)


func _quitter_cachette() -> void:
	if vue_cachette != null:
		remove_child(vue_cachette)
		vue_cachette.queue_free()
	vue_cachette = null
	passage_discret = null


## À chaque image : la vue de la cachette commence et s'arrête avec la présence d'ennemis.
func _suivre_cachette(delta: float) -> void:
	if ennemis_presents().is_empty():
		_quitter_cachette()
		return
	if not est_cache():
		if passage_en_cours or salle_peinte.monde == null:
			return
		_se_cacher()
	vue_cachette.passages = passages_eclaires()
	var cible := passage_sous(souris()) if not passage_en_cours else ""
	vue_cachette.vise = cible
	vue_cachette.ennemi_vise = cible == "" and not passage_en_cours and vue_cachette.zone_ennemi().has_point(souris())
	vue_cachette.avancer(delta)


## Passages que le héros caché peut prendre : [{cle, pos (écran)}]. Une porte verrouillée dont il n'a pas la clé reste noire.
func passages_eclaires() -> Array:
	var liste := []
	for o in _options_sorties(donjon.salle_courante()):
		if o.has("dest") and Aventure.verrouillee(donjon, o["dest"]) and not _a_la_cle(o["dest"]):
			continue
		var pos: Vector2 = salle_peinte.vers_ecran(o["point"]) if o["point"] != null else \
			{"haut": Vector2(480, 150), "gauche": Vector2(40, 330), "droite": Vector2(920, 330)}.get(o.get("fleche", ""), Vector2(480, 500))
		var h := salle_peinte.hauteur(o["point"].y) * salle_peinte.monde.scale.y if o["point"] != null else 150.0
		liste.append({"cle": o["cle"], "hauteur": h, "pos": pos.clamp(Vector2(40, 40), Vector2(Ui.LARGEUR - 40, Ui.HAUTEUR - 40))})
	return liste


func _a_la_cle(dest: String) -> bool:
	if donjon.plan_donjon[int(donjon.salle_actuelle[0])][dest].get("cle_boss", false):
		return Aventure.a_cle_boss(joueur, int(donjon.salle_actuelle[0]))
	return int(U.ga(joueur, "cles", 0)) > 0


## Passage éclairé sous ``pos`` (sa clé, "" : aucun).
const PRISE_PASSAGE := 70.0


func passage_sous(pos: Vector2) -> String:
	var mieux := ""
	var d := PRISE_PASSAGE
	for q in passages_eclaires():
		if q["pos"].distance_to(pos) < d:
			d = q["pos"].distance_to(pos)
			mieux = q["cle"]
	return mieux


## Caché, rien de l'interface ne se voit (2026-12-29, essai demandé par l'utilisateur) : un clic sur un passage éclairé, ou sur l'ennemi.
func _dessiner_cache(ci: Control) -> void:
	if message_nav != "" and not message_nav.begins_with("Vous êtes caché") and Animations.temps() < message_fin and not passage_en_cours:
		Ui.message(ci, message_nav, Vector2(Ui.LARGEUR / 2, 500))
	var z := []
	for q in passages_eclaires():
		z.append([["passage", q["cle"]], Rect2(q["pos"] - Vector2(28, 28), Vector2(56, 56))])
	z.append([["ennemi"], vue_cachette.zone_ennemi()])
	definir_zones([] if passage_en_cours else z, z[0][0], true)


func _clic_cache(pos: Vector2) -> void:
	var cle := passage_sous(pos)
	for o in options_salle():
		if cle != "" and o["cle"] == cle or cle == "" and o["cle"].begins_with("ennemi_") and vue_cachette.zone_ennemi().has_point(pos):
			await _choisir(o)
			return


## Vrai si la sortie ``o`` ramène dans la salle d'où vient le héros.
func _est_demi_tour(o: Dictionary) -> bool:
	var chemin: Array = U.ga(donjon, "chemin", [])
	if chemin.is_empty():
		return false
	var vers := [int(donjon.salle_actuelle[0]), int(o["dest"])] if o.has("dest") else []
	if vers.is_empty():
		var lien: Dictionary = donjon.salle_courante().get("passage_niveau", {})
		vers = [int(lien.get("niveau", -1)), int(lien.get("salle", -1)) if String(lien.get("salle", "")) != "" else -1]
	return vers == [int(chemin[-1][0]), int(chemin[-1][1])]


## Ce qui compte pour partir par la sortie ``o`` (PassageDiscret.raisons).
func raisons_passage(o: Dictionary) -> Array:
	var sortie := int(o["cle"].trim_prefix("sortie_")) if o["cle"].begins_with("sortie_") else -1
	var ennemis := ennemis_presents().map(func(p): return {"pos": salle_peinte.presences.position_de(p), "sens": Perceptions.de_presence(p)})
	return passage_discret.raisons(passage_discret.mesurer(sortie, o.get("fleche", "")), ennemis,
		float(donjon.salle_courante().get("bruit", 0)), _est_demi_tour(o))


## Le héros tente de partir par la sortie ``o`` : le tirage n'est pas montré. Repéré : combat, et l'ennemi joue en premier.
func _partir_sans_bruit(o: Dictionary) -> void:
	if passage_en_cours or not est_cache():
		return
	var salle: Dictionary = donjon.salle_courante()
	if o.has("dest") and Aventure.verrouillee(donjon, o["dest"]):
		var verrou := Aventure.ouvrir_verrou(donjon, o["dest"])
		message_nav = verrou[1]
		message_fin = Animations.temps() + 3.5
		if not verrou[0]:
			return
	passage_en_cours = true
	salle_peinte.actif = false
	var reussi := Aventure.discretion_reussie(PassageDiscret.chance(raisons_passage(o)) / 100.0, joueur)
	await vue_cachette.partir(o["cle"], reussi)
	if _ferme:
		return
	salle["bruit"] = 0
	if reussi:
		passage_en_cours = false
		await o["faire"].call()
		return
	message_nav = await _verifier_bruit(await _combattre_tous(ennemis_presents(), true))
	message_fin = Animations.temps() + 5
	_quitter_cachette()
	if _apres_action():
		passage_en_cours = false
		return
	salle_peinte.actif = true
	passage_en_cours = false


func _attaquer_par_surprise(p: Dictionary) -> void:
	donjon.salle_courante()["bruit"] = 0
	await _contact(p)


const DIRECTIONS_CACHE := {"Haut": "Vers le haut", "Bas": "Vers le bas", "Gauche": "Vers la gauche", "Droite": "Vers la droite"}


## Options d'un héros caché : partir par chaque sortie, avec ses chances, ou attaquer par surprise.
func _options_cache(salle: Dictionary) -> Array:
	if not est_cache():
		_se_cacher()
	var liste := []
	var sorties := _options_sorties(salle)
	for o in sorties:
		var raisons := raisons_passage(o)
		var chance := Aventure.texte_discretion(PassageDiscret.chance(raisons) / 100.0, joueur)
		var demi_tour := _est_demi_tour(o)
		var aide: Array = [String(o["detail"])] + raisons.map(func(q): return "%s : %s%d" % [q[0], "+" if q[1] > 0 and q != raisons[0] else "", q[1]])
		var points := Caracteristiques.paliers(U.num(joueur, Caracteristiques.DISCRETION))
		if points > 0:
			aide.append("Discrétion : +%dd2" % points)
		var plus := {"section": "ou", "detail": chance, "aide": "\n".join(aide)}
		var o_vers := _option("vers_" + o["cle"], "Demi-tour (%s)" % String(o["libelle"]).to_lower() if demi_tour else String(DIRECTIONS_CACHE.get(o["libelle"], o["libelle"])),
			o["point"], _partir_sans_bruit.bind(o), plus)
		liste.append(o_vers)
	for p in ennemis_presents():
		liste.append(_option("ennemi_%s" % p.get("id", 0), "Attaquer par surprise", null, _attaquer_par_surprise.bind(p),
			{"section": "ou", "aide": "%s : %s. Vous jouez en premier." % [Perceptions.de_presence(p)["nom"], Perceptions.texte(Perceptions.de_presence(p))]}))
	for k in sorties.size():  # les flèches et les sorties peintes
		var o: Dictionary = sorties[k].duplicate()
		o["faire"] = _partir_sans_bruit.bind(sorties[k])
		liste.append(o)
	return liste


## Face au geôlier (2026-12-28, demandes de l'utilisateur) : fuir, se cacher (raté : coups et or perdu), l'affronter (une seule
## action, puis la prison) ou se rendre (prison, mais rien n'est perdu). Renvoie le message. ``passage_en_cours`` est vrai.
func _rencontre_geolier(p: Dictionary) -> String:
	if salle_peinte.presences.position_de(p) == null:
		salle_peinte.presences.ajouter_immobile(p)
	Sons.jouer("cles", -3.0)
	await get_tree().create_timer(0.8).timeout
	if Aventure.consommer_pacte(joueur, "baiser"):
		# Baiser du geôlier (pacte de la succube) : la capture échoue, le geôlier part ailleurs
		var brulure := Aventure.repousser_geolier(donjon, p)
		await Ecrans.dialogue("Geôlier", brulure, ["..."], Rencontres.COULEUR_SUCCUBE)
		salle_peinte.presences.retirer(p)
		return brulure
	var salle: Dictionary = donjon.salle_courante()
	var fuite := minf(0.95, Aventure.chance_fuite(joueur, []) + Aventure.FUITE_GEOLIER)
	var cachette := Aventure.chance_cachette(salle)
	var choix := await Ecrans.dialogue("Le geôlier", "Une lanterne balaie la salle. Le geôlier vous cherche. " +
		"Si la fuite échoue : la prison. S'il vous trouve caché : des coups, la moitié de votre or, et la prison. " +
		"L'affronter : une seule action avant la prison. Vous rendre : la prison, mais toutes vos affaires dans un coffre.",
		["Fuir (%d %%)" % roundi(fuite * 100), "Me cacher (%s)" % Aventure.texte_discretion(cachette, joueur), "L'affronter", "Me rendre"],
		Color8(170, 170, 190))
	match choix:
		0:
			if randf() < fuite:
				Statistiques.noter(joueur, "fuites")
				return await _echapper_au_geolier(p)
			return await _emprisonner(p, "Sa main de fer se referme sur votre épaule.")
		1:
			var cache_reussie := Aventure.discretion_reussie(cachette, joueur)
			await Ecrans.scene_cachette(salle_peinte, cache_reussie)
			if cache_reussie:
				Aventure.eloigner_geolier(donjon, p)
				salle_peinte.presences.retirer(p)
				return "La lanterne est passée tout près, puis les pas se sont éloignés. Vous sortez de votre cachette."
			var coups := mini(int(joueur.points_de_vie) - 1, ceili(joueur.points_de_vie_max * Aventure.CACHE_RATE_PV))
			joueur.points_de_vie -= maxi(0, coups)
			var vole := int(joueur.piece_or * Aventure.CACHE_RATE_OR)
			joueur.piece_or -= vole
			return await _emprisonner(p, "Il vous arrache à votre cachette et vous roue de coups : %d PV et %d pièces d'or perdus." % [maxi(0, coups), vole])
		2:
			var ennemi := Aventure.creer_geolier(donjon, p)
			var combat := Combat.nouveau(joueur, U.ga(donjon, "fenetre", null), [ennemi], donjon)
			combat._d["une_action"] = true
			await combat.mener_combat()
			if Statistiques.mort:
				return ""
			p["pv"] = int(ennemi.points_de_vie)
			if combat.issue == "fuite":
				return await _echapper_au_geolier(p)
			if combat.issue == "victoire":
				p["etat"] = "vaincu"
				joueur._d["cles"] = int(U.ga(joueur, "cles", 0)) + 1
				salle_peinte.presences.retirer(p)
				return "Le geôlier s'effondre ! Vous prenez une clé à son trousseau. Plus personne ne garde cet étage."
			return await _emprisonner(p, "Il encaisse, puis vous soulève d'une seule main. Ses blessures, elles, resteront.")
	return await _emprisonner(p, "", true)


func _echapper_au_geolier(p: Dictionary) -> String:
	p["calme"] = Aventure.CALME_FUITE
	var ici := str(donjon.salle_actuelle[1])
	var message := await _fuir(p)
	return message if str(donjon.salle_actuelle[1]) == ici else "Vous lui échappez de justesse ! Le geôlier est encore salle %s." % ici


func _emprisonner(p: Dictionary, texte: String, rendu := false) -> String:
	if texte != "":
		await Ecrans.dialogue("Le geôlier", texte, ["..."], Color8(170, 170, 190))
	var message := Aventure.capturer(donjon, p, rendu)
	await salle_peinte.fondu(1.0)
	_afficher_salle(-1)
	await salle_peinte.fondu(0.0)
	return message


## Salles d'où vient le héros, la dernière à la fin ([niveau, salle], dans la sauvegarde) : une fuite l'y ramène.
const CHEMIN_MAX := 30


func _retenir_chemin() -> void:
	var chemin: Array = U.ga(donjon, "chemin", [])
	chemin.append(donjon.salle_actuelle.duplicate())
	donjon._d["chemin"] = chemin.slice(-CHEMIN_MAX)


## Où mène une fuite : toujours la salle précédente si elle touche celle-ci. Sinon (héros réveillé au cachot, ancienne
## partie...) une salle voisine, de préférence sans ennemi et déjà visitée ([] : aucune, le héros reste là).
func salle_de_repli() -> Array:
	var ici: Array = donjon.salle_actuelle
	var salle: Dictionary = donjon.salle_courante()
	var voisines := []
	for c in salle.get("connections", []):
		if not Aventure.verrouillee(donjon, str(c)):
			voisines.append([int(ici[0]), int(c)])
	var lien: Dictionary = salle.get("passage_niveau", {})
	if String(lien.get("salle", "")) != "":
		voisines.append([int(lien["niveau"]), int(lien["salle"])])
	var sure := func(v: Array) -> bool:
		var s: Dictionary = donjon.plan_donjon.get(v[0], {}).get(str(v[1]), {})
		return not s.is_empty() and not s.get("boss", false) and Aventure.ennemis_visibles(s, true).is_empty()
	var chemin: Array = U.ga(donjon, "chemin", [])
	if not chemin.is_empty():
		var v: Array = chemin.pop_back()
		if [int(v[0]), int(v[1])] in voisines:
			return [int(v[0]), int(v[1])]
	var sures := voisines.filter(sure)
	for v in sures:
		if donjon.plan_donjon[v[0]][str(v[1])].get("visitee", false):
			return v
	if not sures.is_empty():
		return sures[0]
	return voisines[0] if not voisines.is_empty() else []


## Fuite réussie (2026-12-27, demande de l'utilisateur) : le héros revient dans la salle précédente ; l'ennemi ``p`` reste
## dans celle qu'il a fuie, bien visible, et l'attaquera s'il y revient. Renvoie le message.
func _fuir(p: Dictionary) -> String:
	var salle: Dictionary = donjon.salle_courante()
	var origine: Array = donjon.salle_actuelle.duplicate()
	if not salle.has("presences"):
		salle["presences"] = []
	if not p in salle["presences"]:
		salle["presences"].append(p)
	if not p["genre"] in ["boss", "geolier"]:
		p["fui"] = true
	salle["visitee"] = true
	if int(salle.get("bruit", 0)) >= Fouille.BRUIT_MAX:
		salle["bruit"] = 0
	var repli := salle_de_repli()
	if repli.is_empty():
		return "Vous parvenez à fuir le combat, mais aucune salle voisine n'est sûre."
	await salle_peinte.fondu(1.0)
	donjon._d["salle_actuelle"] = repli
	var ici: Dictionary = donjon.salle_courante()
	var arrivee: int = PlanSalles.sortie_vers(ici, str(origine[1])) if repli[0] == int(origine[0]) \
		else int(ici.get("salle_peinte", {}).get("passage", -1))
	_afficher_salle(arrivee)
	ici["visitee"] = true
	await salle_peinte.fondu(0.0)
	return "Vous fuyez dans la salle précédente. L'ennemi garde la salle %s." % origine[1]


## Passages sans porte peinte (salles à 4 passages) : {direction : id de la salle voisine}.
func passages_sans_porte() -> Dictionary:
	var sans_porte: Array = donjon.salle_courante().get("salle_peinte", {}).get("sans_porte", [])
	var resultat := {}
	for d in DIRECTIONS:
		for dest in sans_porte:
			if _lettre_vers(str(dest)) == directions_possibles().get(d, "?"):
				resultat[d] = str(dest)
	return resultat


# ---------------------------------------------------------------------------
# Données de l'écran
# ---------------------------------------------------------------------------

## « salle_debut (type froid) » → « Salle de départ · froid ».
static func nom_lisible(nom: String) -> String:
	var base := nom
	var reste := ""
	var i := nom.find(" (type ")
	if i >= 0:
		base = nom.substr(0, i)
		reste = nom.substr(i + 7)
	base = "Salle de départ" if base.strip_edges() == "salle_debut" else base.strip_edges()
	var type_salle := reste.rstrip(")").strip_edges()
	return "%s · %s" % [base, type_salle] if type_salle != "" else base


## Directions accessibles : {« Tout droit » : « t », « Gauche » : « g », ...}.
func directions_possibles() -> Dictionary:
	var etage = donjon.salle_actuelle[0]
	var salle: Dictionary = donjon.salle_courante()
	var pos: Vector2i = salle.get("position", Vector2i(0, 0))
	var directions := {}
	for conn in salle["connections"]:
		var cible: Dictionary = donjon.plan_donjon[etage][str(conn)]
		var ecart: Vector2i = cible.get("position", Vector2i(0, 0)) - pos
		if ecart == Vector2i(0, 1):
			directions["Tout droit"] = "t"
		elif ecart == Vector2i(-1, 0):
			directions["Gauche"] = "g"
		elif ecart == Vector2i(1, 0):
			directions["Droite"] = "d"
		elif ecart == Vector2i(0, -1):
			directions["Reculer"] = "r"
	return directions


## Actions de la salle possibles ici (escaliers, lit) : proposées dans la fenêtre d'options.
func actions_visibles() -> Array:
	var liste := []
	for action in ACTIONS_DROITE:
		if action_possible(action):
			liste.append(action)
	return liste


func sorts_de_soin() -> Array:
	var liste := []
	for m in joueur.magies_apprises:
		if U.ga(m, "type_competence", "") == "heal":
			liste.append(m)
	return liste


func rects_soins() -> Array:
	var liste := []
	var soins := sorts_de_soin()
	for i in soins.size():
		liste.append([soins[i], Rect2(126, Ui.HAUTEUR - 54 - i * 40, 200, 34)])
	return liste


func tuiles_menus() -> Dictionary:
	var tuiles := {}
	for i in ICONES.size():
		tuiles[ICONES[i][0]] = Rect2(X_TUILES + i * (TUILE.x + 4), Y_TUILES, TUILE.x, TUILE.y)
	return tuiles


## Points à dépenser dans un menu (pastille sur la tuile).
func points_a_depenser(cle: String) -> int:
	if cle == "magie":
		var noms := {}
		for m in joueur.magies_apprises:
			noms[m.nom] = true
		var a_apprendre := 0
		for m in U.ga(joueur, "magies_disponibles", []):
			if not noms.has(m.nom) and Sorts.peut_apprendre(joueur, m):
				a_apprendre += 1
		return mini(int(U.num(joueur, "nouvelle_magie_a_apprendre")), a_apprendre)
	if cle == "caracteristiques":
		return int(U.num(joueur, "points_a_distribuer"))
	return 0


## Monter : salle du boss. Descendre : salle de départ, hors premier étage. Se reposer : salle avec un lit.
func action_possible(action: String) -> bool:
	if action == "Monter":
		return donjon.est_salle_boss() and donjon.boss_vaincu()
	if action == "Descendre":
		return donjon.peut_descendre()
	if action == "Se reposer":
		return donjon.peut_se_reposer()
	return false


# ---------------------------------------------------------------------------
# Dessin
# ---------------------------------------------------------------------------

func _mise_a_jour(_delta: float) -> void:
	var maintenant := Animations.temps()
	Statistiques.noter(joueur, "temps_de_jeu", maintenant - dernier_instant)
	dernier_instant = maintenant
	# Régénération en minutes réelles : cet écran est en pause pendant les combats et les menus (Ecrans).
	joueur.regenerer(_delta)
	# Cuisine (brandons, feux de camp) et maux persistants (intoxication : peut tuer), au même rythme
	var message_cuisine := Cuisine.avancer(joueur, _delta)
	if message_cuisine != "":
		message_nav = message_cuisine
		message_fin = maintenant + 4
	if salle_peinte.feu_camp != null and Cuisine.feu(joueur, donjon.salle_courante()).is_empty():
		salle_peinte.afficher_feu_camp(null)
		message_nav = "Le feu de camp s'est éteint."
		message_fin = maintenant + 4
	Maux.avancer(joueur, _delta)
	Marchand.avancer(joueur, _delta)
	if not passage_en_cours:
		Fouille.calmer(donjon.salle_courante(), joueur)
	_suivre_apprentis()
	_avancer_minuteur(_delta)
	if Statistiques.mort and not _mort_signalee:
		_mort_signalee = true
		_apres_action()
		return
	if U.vrai(U.ga(donjon, "message_evenement", "")):
		message_nav = donjon.message_evenement
		message_fin = maintenant + 4
		donjon.message_evenement = ""
	fond_ecran = ""
	# La salle a changé sans passer par une porte (monter, descendre, chargement) : nouvelle salle peinte
	if not passage_en_cours and salle_affichee != [int(donjon.salle_actuelle[0]), int(donjon.salle_actuelle[1])]:
		_afficher_salle(-1)
	salle_peinte.actif = not passage_en_cours
	_suivre_cachette(_delta)
	_bruit_affiche = move_toward(_bruit_affiche, float(donjon.salle_courante().get("bruit", 0)), 160.0 * _delta)


func _dessiner_tuile(ci: Control, cle: String, court: String, touche: String, r: Rect2, survol: bool) -> void:
	Ui.rect(ci, r, Color8(70, 62, 92, 225) if survol else Color8(22, 19, 30, 225), 0, 10)
	Ui.rect(ci, r, Ui.OR if survol else Ui.BRONZE, 2 if survol else 1, 10)
	# Grimoire, cristal ou besace (outils/generer_icones_menus.py), aux couleurs de l'interface ; plus claire au survol
	if not Ui.image_nette(ci, "menu_%s_%s" % [cle, Ui.couleur_deroulants()], Vector2(r.get_center().x, r.position.y + 24), 42, 0.0,
			Color(1.35, 1.35, 1.35) if survol else Color(1.12, 1.12, 1.12)):
		Icones.dessiner(ci, cle, Vector2(r.get_center().x - 16, r.position.y + 6), 32, COULEUR_PICTO_SURVOL if survol else COULEUR_PICTO)
	Ui.texte(ci, court, Vector2(r.get_center().x, r.end.y - 5), Ui.TEXTE if survol else Ui.DETAIL, 12, survol, null, "midbottom")
	Ui.texte(ci, touche, r.position + Vector2(6, 3), Ui.GRISE, 11, true)
	var points := points_a_depenser(cle)
	if points > 0:
		var centre := Vector2(r.end.x - 9, r.position.y + 9)
		Ui.cercle(ci, centre, 9, Color8(190, 45, 40))
		Ui.cercle(ci, centre, 9, Ui.OR, 1)
		Ui.texte(ci, str(points) if points < 10 else "9+", centre, Ui.BLANC, 11, true, null, "center")
	Ui.enfoncer(ci, r)


## Contexte de la cuisine ici : torche ou point d'eau dans la salle, foyer de la cuisine, salle du plan, place du héros.
func contexte_cuisine() -> Dictionary:
	var image := String(donjon.salle_courante().get("salle_peinte", {}).get("image", ""))
	return {"torche": not salle_peinte.donnees["feux"].is_empty() or Cuisine.salle_a_feu(image), "eau": not salle_peinte.donnees["eaux"].is_empty(),
		"cuisine": image in Cuisine.donnees().get("lieux_foyer", []),
		"salle": donjon.salle_courante(), "pos": [salle_peinte.heros.position.x, salle_peinte.heros.position.y]}


## Ouvre l'écran de cuisine (touche K) ; le feu de camp allumé ou éteint est montré au retour.
func cuisiner() -> void:
	if passage_en_cours or salle_peinte == null:
		return
	if not ennemis_presents().is_empty():
		message_nav = "Pas maintenant : un ennemi est dans la salle."
		message_fin = Animations.temps() + 3
		return
	await Ecrans.ouvrir(Ecrans._ecran("menu_cuisine").preparer(joueur, contexte_cuisine()))
	dernier_instant = Animations.temps()
	var f := Cuisine.feu(joueur, donjon.salle_courante())
	salle_peinte.afficher_feu_camp(null if f.is_empty() else Vector2(float(f["x"]), float(f["y"])))


## Allume un feu de camp ici, puis ouvre la cuisine.
func _allumer_feu() -> void:
	if passage_en_cours or salle_peinte == null:
		return
	message_nav = Cuisine.faire_feu(joueur, contexte_cuisine())
	message_fin = Animations.temps() + 5
	var f := Cuisine.feu(joueur, donjon.salle_courante())
	if not f.is_empty():
		salle_peinte.afficher_feu_camp(Vector2(float(f["x"]), float(f["y"])))
		await cuisiner()


## Fouille l'objet à portée du héros (bancs d'essai).
func _fouiller() -> void:
	if passage_en_cours or salle_peinte == null:
		return
	var i := salle_peinte.objet_proche()
	if i < 0 or i >= objets_salle.size():
		return
	message_nav = _fouiller_objet(i)
	message_fin = Animations.temps() + 4


func _dessiner(ci: Control) -> void:
	if est_cache():
		_dessiner_cache(ci)
		return
	var s := souris()
	var etage = donjon.salle_actuelle[0]
	var salle_id = donjon.salle_actuelle[1]
	var salle: Dictionary = donjon.salle_courante()
	Ui.panneau(ci, BANDEAU, 190)
	var bx := BANDEAU.position.x + 12
	var bl := BANDEAU.size.x - 24
	Ui.texte(ci, "%s — Salle %d" % [Donjon.titre_niveau(etage), salle_id], Vector2(bx, 11), Ui.OR, 14, true, bl)
	Ui.texte(ci, nom_lisible(salle.get("nom", "")), Vector2(bx, 29), Ui.TEXTE, 12, false, bl)
	Ui.texte(ci, "Or %d · Clés %d · PA %d/%d · %s" % [int(joueur.piece_or), int(U.ga(joueur, "cles", 0)),
		joueur.points_d_action, joueur.points_d_action_max, Karma.texte(joueur)], Vector2(bx, 46), Ui.TEXTE, 12, false, bl)
	var ames := int(U.num(joueur, "ames"))
	Dessins.sphere(ci, CENTRE_AMES, Color8(92, 20, 138), ames / float(Personnage.AMES_PAR_POINT),
		"%d/%d" % [ames, Personnage.AMES_PAR_POINT], DIAMETRE_AMES)
	Dessins.sphere(ci, Vector2(60, Ui.HAUTEUR - 60), Color8(200, 0, 0), joueur.points_de_vie / maxf(1, joueur.points_de_vie_max),
		"%d/%d" % [int(joueur.points_de_vie), int(joueur.points_de_vie_max)])
	Dessins.sphere(ci, Vector2(Ui.LARGEUR - 60, Ui.HAUTEUR - 60), Color8(0, 0, 200), joueur.mana / maxf(1, joueur.mana_max),
		"%d/%d" % [int(joueur.mana), int(joueur.mana_max)])
	var tuiles := tuiles_menus()
	var icone_survolee = null
	for icone in ICONES:
		var r: Rect2 = tuiles[icone[0]]
		var survol := r.has_point(s)
		if survol:
			icone_survolee = icone
		_dessiner_tuile(ci, icone[0], icone[1], icone[3], r, survol)
	_dessiner_bruit(ci)
	var maux := Maux.resume(joueur)
	if maux != "":
		Ui.texte(ci, maux, Vector2(290, 72), Ui.ROUGE, 15, true)
	for ombre in [true, false]:
		Ui.texte(ci, "Flèches ou ZQSD : changer de salle · 1 à 9 : agir · E : fouiller · H : soin · K : cuisiner · J : journal",
			Vector2(Ui.LARGEUR / 2, Ui.HAUTEUR - 3) + (Vector2.ONE if ombre else Vector2.ZERO), Ui.NOIR if ombre else Ui.TEXTE, 12, false, null, "midbottom")
	var options := options_salle()
	var option_survolee := _dessiner_options(ci, options, s)
	Ui.bouton(ci, BOUTON_MENU, "Menu", Ui.BOUTON_NEUTRE, BOUTON_MENU.has_point(s), true, 14)
	Carte.dessiner_mini_carte(ci, donjon, RECT_CARTE)
	var soin_survole = null
	for sr in rects_soins():
		var sort = sr[0]
		var r: Rect2 = sr[1]
		var possible: bool = Talents.peut_payer(joueur, sort) and joueur.points_de_vie < joueur.points_de_vie_max
		Ui.bouton(ci, r, "%s · %s" % [sort.nom, Talents.libelle_cout(joueur, sort)], Color8(40, 110, 70), r.has_point(s), possible, 14)
		if r.has_point(s):
			soin_survole = sr
	if s.distance_to(CENTRE_AMES) < DIAMETRE_AMES / 2.0:
		Ui.infobulle(ci, "Âmes", ["Prises sur les corps des ennemis.", "%d âmes : 1 point de caractéristique." % Personnage.AMES_PAR_POINT],
			Rect2(CENTRE_AMES - Vector2.ONE * DIAMETRE_AMES / 2.0, Vector2.ONE * DIAMETRE_AMES), 250)
	if icone_survolee != null:
		var lignes := ["Raccourci : touche %s" % icone_survolee[3]]
		var points := points_a_depenser(icone_survolee[0])
		if points:
			lignes.append({"magie": "%d magie(s) à apprendre" % points,
				"caracteristiques": "%d point(s) à répartir" % points}.get(icone_survolee[0], ""))
		Ui.infobulle(ci, icone_survolee[2], lignes, tuiles[icone_survolee[0]], 230)
	elif option_survolee >= 0 and options[option_survolee].get("aide", "") != "":
		var o: Dictionary = options[option_survolee]
		Ui.infobulle(ci, o["libelle"], Array(String(o["aide"]).split("\n")), rects_options(options)[option_survolee], 240)
	elif soin_survole != null:
		Ui.infobulle(ci, soin_survole[0].nom, ["Soin hors combat (touche H) : environ %d PV" % joueur.soin_estime(soin_survole[0]),
			"Coût : %s" % Talents.libelle_cout(joueur, soin_survole[0])], soin_survole[1], 260)
	if message_nav != "" and Animations.temps() < message_fin:
		Ui.message(ci, message_nav, Vector2(Ui.LARGEUR / 2, 330))
	var z := []
	for cle in tuiles:
		z.append([["icone", cle], tuiles[cle]])
	z.append([["menu"], BOUTON_MENU])
	var titres := rects_titres(options)
	for section in titres:
		z.append([["section", section], titres[section]])
	z.append([["carte"], RECT_CARTE])
	for sr in rects_soins():
		z.append([["soin", sr[0].nom], sr[1]])
	var rects := rects_options(options)
	var premiere = null
	for i in options.size():
		if rects[i].has_area():
			z.append([["option", options[i]["cle"]], rects[i]])
			premiere = options[i]["cle"] if premiere == null else premiere
	definir_zones(z, ["option", premiere] if premiere != null else ["menu"], true)  # la croix change de salle


# ---------------------------------------------------------------------------
# Fenêtre d'options de la salle (2026-12-27)
# ---------------------------------------------------------------------------

## Ce que le héros peut faire dans la salle, dans l'ordre de la fenêtre : {cle, libelle, detail (à droite), aide
## (info-bulle), actif, section (SECTIONS), point (endroit visé dans l'image, ou null), faire (Callable)}.
func options_salle() -> Array:
	if passage_en_cours or salle_peinte == null or salle_peinte.monde == null:
		return []
	var salle: Dictionary = donjon.salle_courante()
	var liste := []
	# Caché d'un ennemi (2026-12-28, demande de l'utilisateur) : ni fouille ni autre action, seulement l'affronter ou sortir
	if not ennemis_presents().is_empty():
		return _options_cache(salle)
	# Lecture de la salle : chaque endroit qu'on peut fouiller
	for l in lieux_salle():
		var nom: String = l["nom"]
		liste.append(_option(l["cle"], nom.left(1).to_upper() + nom.substr(1), l["point"], _fouiller_lieu.bind(l),
			{"section": "fouille", "actif": not l["vide"], "detail": "vide" if l["vide"] else ""}))
	for i in mini(objets_salle.size(), salle_peinte.objets.size()):
		var type: String = objets_salle[i].get("type", "")
		if type in ["butin", "coffre"] and not objets_salle[i].get("fouille", false):
			liste.append(_option("objet_%d" % i, "Ouvrir le coffre" if type == "coffre" else "Ramasser le butin",
				salle_peinte.pied_objet(i), _prendre_objet.bind(i)))
	if salle_peinte.presences != null:
		for e in salle_peinte.presences.entites:
			var p: Dictionary = e["p"]
			if p["genre"] == "boss":
				liste.append(_option("ennemi_%s" % p.get("id", 0), "Affronter le boss", e["pos"], _contact.bind(p)))
			elif Aventure.est_rodeur(p):
				var nom_ennemi := "Aborder les gobelins calmes" if p.get("pacifique", false) else "Affronter l'ennemi"
				liste.append(_option("ennemi_%s" % p.get("id", 0), nom_ennemi, e["pos"], _contact.bind(p)))
			elif p["genre"] == "pnj" or p["genre"] == "objet" and p.get("etat") == "actif" and not p["sous"] in ["cachette", "ratelier"]:
				liste.append(_option("presence_%s" % p.get("id", 0), _libelle_presence(p), e["pos"], _interagir.bind(p)))
	var action_salle = donjon.action_salle()
	if action_salle != null:
		liste.append(_option("action_salle", action_salle[0], null, _faire_action_salle))
	for a in actions_visibles():
		liste.append(_option("action_" + a, a, null, _faire_action.bind(a), {"aide": AIDES_ACTIONS[a]}))
	# Cuisine (2026-12-29, demande de l'utilisateur) : au foyer, à un feu de camp allumé, ou en allumer un avec du bois
	var ctx := contexte_cuisine()
	if ctx["cuisine"]:
		liste.append(_option("cuisine", "Cuisiner au foyer", null, cuisiner))
	elif not Cuisine.feu(joueur, salle).is_empty():
		liste.append(_option("cuisine", "Cuisiner au feu de camp", null, cuisiner))
	elif Cuisine.peut_faire_feu(joueur, ctx):
		liste.append(_option("feux", "Faire un feu de camp", null, _allumer_feu, {"aide": "Consomme un morceau de bois ou une planche.\n" +
			("Allumé au feu de la salle." if ctx["torche"] else "Allumé avec le silex et l'amadou.")}))
	if not salle_peinte.donnees["eaux"].is_empty() and Cuisine.eau_utile():
		liste.append(_option("eaux", "Utiliser le point d'eau (cuisine)", null, cuisiner))
	liste += _options_sorties(salle)
	# Libellés identiques (deux prisonniers, deux portes au fond) : numérotés
	var comptes := {}
	for o in liste:
		comptes[o["libelle"]] = int(comptes.get(o["libelle"], 0)) + 1
	var rangs := {}
	for o in liste:
		var nom: String = o["libelle"]
		if comptes[nom] > 1:
			rangs[nom] = int(rangs.get(nom, 0)) + 1
			o["libelle"] = "%s (%d)" % [nom, rangs[nom]]
	return liste


func _option(cle: String, libelle: String, point, faire: Callable, plus := {}) -> Dictionary:
	var o := {"cle": cle, "libelle": libelle, "detail": "", "aide": "", "actif": true, "section": "ici", "point": point, "faire": faire}
	o.merge(plus, true)
	return o


## Endroits à fouiller de la salle : ceux de son image (Fouille.lieux), puis squelettes, meubles posés dans l'éditeur et
## râtelier d'armes : {cle, nom, meuble, point, vide, objet (rang dans objets_salle), presence}.
func lieux_salle() -> Array:
	var salle: Dictionary = donjon.salle_courante()
	var image := String(salle.get("salle_peinte", {}).get("image", "salle1"))
	var vides: Array = salle.get("lieux_vides", [])
	var taille := Vector2(salle_peinte.fond.get_size())
	var liste := []
	var places := Fouille.lieux(image)
	for i in places.size():
		var x := float(places[i]["x"])
		liste.append({"cle": "lieu_%d" % i, "nom": String(places[i]["nom"]), "meuble": String(places[i]["meuble"]),
			"point": Vector2(1.0 - x if salle_peinte.miroir else x, float(places[i]["y"])) * taille, "vide": "%s_%d" % [image, i] in vides})
	for i in mini(objets_salle.size(), salle_peinte.objets.size()):
		var o: Dictionary = objets_salle[i]
		if not o.get("type", "") in ["butin", "coffre"]:
			var nom := Fouille.nom_meuble(o.get("definition", {}))
			liste.append({"cle": "lieu_objet_%d" % i, "nom": Fouille.NOMS.get(o["type"], nom if nom != "" else "le meuble"), "objet": i,
				"point": salle_peinte.pied_objet(i), "vide": o.get("fouille", false)})
	if salle_peinte.presences != null:
		for e in salle_peinte.presences.entites:
			if e["p"].get("sous") == "ratelier":
				liste.append({"cle": "lieu_ratelier_%s" % e["p"].get("id", 0), "nom": "le râtelier d'armes", "presence": e["p"],
					"point": e["pos"], "vide": e["p"].get("etat") != "actif"})
	return liste


## Salles voisines : une option par salle, par la sortie qui y mène (celle déjà prise de préférence).
func _options_sorties(salle: Dictionary) -> Array:
	var liste := []
	var info: Dictionary = salle.get("salle_peinte", {})
	var dirs := salle_peinte.directions_sorties()
	var sorties: Array = info.get("sorties", [])
	var vues := {}
	for i in mini(sorties.size(), dirs.size()):
		if i == int(info.get("passage", -1)) and salle.has("passage_niveau"):
			var niveau := int(salle["passage_niveau"].get("niveau", 0))
			liste.append(_option("sortie_%d" % i, NOMS_SORTIES.get(dirs[i], "Passage"), salle_peinte.centre_sortie(i),
				_sortie_atteinte.bind(i), {"detail": Donjon.nom_niveau(niveau) if Donjon.est_niveau_unique(niveau) else "autre niveau",
				"section": "voisine"}))
			continue
		if sorties[i] == null or vues.has(str(sorties[i])) or i in salle_peinte.sorties_murees:
			continue
		var dest := str(sorties[i])
		vues[dest] = true
		var k := PlanSalles.sortie_vers(salle, dest)
		var plus := _infos_voisine(dest)
		liste.append(_option("sortie_%d" % k, NOMS_SORTIES.get(dirs[k], "Passage"), salle_peinte.centre_sortie(k),
			_sortie_atteinte.bind(k), plus))
	var sans_porte := passages_sans_porte()
	for d in sans_porte:
		liste.append(_option("passage_" + d, NOMS_PASSAGES[d], null, _franchir.bind(sans_porte[d]), _infos_voisine(sans_porte[d])))
	_attribuer_fleches(liste)
	return liste


## Donne à chaque sortie sa flèche : celle de sa direction sur la carte (2026-12-28 : aller à droite puis à gauche ramène
## toujours au même endroit). Les passages vers un autre niveau, qui ne sont pas sur la carte, prennent la flèche du côté où ils
## sont peints, sinon une flèche libre.
func _attribuer_fleches(liste: Array) -> void:
	var prises := {}
	var reste := []
	for o in liste:
		var cote: String = {"t": "haut", "g": "gauche", "d": "droite", "r": "bas"}.get(_lettre_vers(String(o.get("dest", ""))), "")
		if cote != "" and not prises.has(cote):
			prises[cote] = o
		else:
			reste.append(o)
	for o in reste:
		var peint = LIBELLES_FLECHES.find_key(o["libelle"])
		for cote in ([peint] if peint != null else []) + ["haut", "droite", "gauche", "bas"]:
			if not prises.has(cote):
				prises[cote] = o
				break
	for cote in prises:
		prises[cote]["fleche"] = cote
		prises[cote]["libelle"] = LIBELLES_FLECHES[cote]


## Plus grande partie de ``r`` que ``devant`` ne cache pas (à gauche, à droite, au-dessus ou au-dessous).
const SORTIE_MINI := 20.0


static func _reste_visible(r: Rect2, devant: Rect2) -> Rect2:
	if not devant.has_area() or not r.intersects(devant):
		return r
	var parts := [Rect2(r.position, Vector2(devant.position.x - r.position.x, r.size.y)),
		Rect2(devant.end.x, r.position.y, r.end.x - devant.end.x, r.size.y),
		Rect2(r.position, Vector2(r.size.x, devant.position.y - r.position.y)),
		Rect2(r.position.x, devant.end.y, r.size.x, r.end.y - devant.end.y)]
	var mieux := Rect2()
	for p in parts:
		if p.size.x > 0 and p.size.y > 0 and minf(p.size.x, 60) * minf(p.size.y, 60) > minf(mieux.size.x, 60) * minf(mieux.size.y, 60):
			mieux = p
	return mieux


## Sorties cliquables dans l'image : {sortie, rect (à l'écran), option (rang dans ``options``, salle où elle mène)}. Une
## salle voisine peut avoir plusieurs sorties : toutes se cliquent. Une sortie cachée par la fenêtre ou la mini-carte est
## remplacée par un petit bouton contre leur bord, à sa hauteur (« bouton »).
func sorties_cliquables(options: Array) -> Array:
	var liste := []
	if options.is_empty():
		return liste
	var salle: Dictionary = donjon.salle_courante()
	var sorties: Array = salle.get("salle_peinte", {}).get("sorties", [])
	for i in mini(sorties.size(), salle_peinte.donnees["sorties"].size()):
		var k := i
		if sorties[i] != null and not (i == int(salle["salle_peinte"].get("passage", -1)) and salle.has("passage_niveau")):
			k = PlanSalles.sortie_vers(salle, str(sorties[i]))
		var rang := options.find_custom(func(o): return o["cle"] == "sortie_%d" % k)
		if rang < 0 or i in salle_peinte.sorties_murees:
			continue
		var z := salle_peinte.zone_sortie(i)
		var a := salle_peinte.vers_ecran(z.position)
		var r := Rect2(a, salle_peinte.vers_ecran(z.end) - a).intersection(Rect2(0, 0, Ui.LARGEUR, Ui.HAUTEUR))  # l'image déborde de l'écran
		if r.size.x < SORTIE_MINI or r.size.y < SORTIE_MINI:  # presque hors de l'écran : un bout cliquable au bord
			var milieu := (a + salle_peinte.vers_ecran(z.end)) / 2.0
			var cote := Vector2(maxf(r.size.x, SORTIE_MINI + 4), maxf(r.size.y, SORTIE_MINI + 4))
			r = Rect2((milieu - cote / 2.0).clamp(Vector2.ZERO, Vector2(Ui.LARGEUR, Ui.HAUTEUR) - cote), cote)
		var cachee := false
		for devant in [_rect_fenetre(options), RECT_CARTE, BANDEAU, RECT_BRUIT]:
			if not r.intersects(devant):
				continue
			var libre := _reste_visible(r, devant)
			if libre.size.x >= SORTIE_MINI and libre.size.y >= SORTIE_MINI:
				r = libre
			else:
				if options[rang].has("fleche"):
					rang = -1  # cachée par l'interface : sa flèche suffit
					break
				cachee = true
				var y := clampf(r.get_center().y - 15, devant.position.y, 470.0)
				r = Rect2(devant.end.x + 5 if devant.position.x < Ui.LARGEUR / 2.0 else devant.position.x - 81, y, 76, 30)
				while liste.any(func(q): return q["bouton"] and q["rect"].intersects(r)):
					r.position.y += 34
				break
		if rang >= 0:
			liste.append({"sortie": i, "rect": r, "option": rang, "bouton": cachee})
	return liste


## Sortie cliquable sous le point ``pos`` (la plus proche si deux se touchent ; vide : aucune, ou l'interface est devant).
func sortie_sous(pos: Vector2, options: Array) -> Dictionary:
	if _sur_interface(pos, options):
		return {}
	var trouvee := {}
	for z in sorties_cliquables(options):
		if z["rect"].has_point(pos) and (trouvee.is_empty()
				or pos.distance_to(z["rect"].get_center()) < pos.distance_to(trouvee["rect"].get_center())):
			trouvee = z
	return trouvee


func _sur_interface(pos: Vector2, options: Array) -> bool:
	var rects := [BANDEAU, Rect2(CENTRE_AMES - Vector2.ONE * DIAMETRE_AMES / 2.0, Vector2.ONE * DIAMETRE_AMES), BOUTON_MENU, RECT_CARTE, RECT_BRUIT, _rect_fenetre(options)]
	rects += tuiles_menus().values()
	rects += rects_soins().map(func(sr): return sr[1])
	rects += options.filter(func(o): return o.has("fleche")).map(func(o): return FLECHES[o["fleche"]])
	return rects.any(func(r): return r.has_point(pos))


func _rect_fenetre(options: Array) -> Rect2:
	if options.is_empty():
		return Rect2()
	var bas := 0.0
	for r in rects_titres(options).values():
		bas = maxf(bas, r.end.y)
	var rects := rects_options(options)
	for i in options.size():
		if not options[i].has("fleche"):
			bas = maxf(bas, rects[i].end.y)
	return Rect2(FENETRE.position, Vector2(FENETRE.size.x, bas + 8 - FENETRE.position.y)) if bas > 0 else Rect2()


## Encadre les sorties ``zones`` dans l'image (survolées, ou choisies dans la fenêtre).
func _montrer_sorties(ci: Control, zones: Array) -> void:
	for z in zones:
		var force := 0.5 + 0.5 * sin(Animations.temps() * 5.0)
		Ui.rect(ci, z["rect"], Color(1.0, 0.82, 0.48, 0.14 + 0.1 * force), 0, 8)
		Ui.rect(ci, z["rect"], Ui.OR, 2, 8)


func _infos_voisine(dest: String) -> Dictionary:
	var cible: Dictionary = donjon.plan_donjon[donjon.salle_actuelle[0]].get(dest, {})
	var visitee: bool = cible.get("visitee", false)
	var etat := "inconnue"
	if visitee:
		etat = "visitée" if Aventure.ennemis_visibles(cible, true).is_empty() else "ennemi !"
	if cible.get("presences", []).any(func(p): return p.get("genre") == "geolier" and p.get("etat", "actif") == "actif"):
		etat = PAS_DERRIERE  # le geôlier est derrière cette porte
	return {"section": "voisine", "dest": dest, "detail": "salle %s · %s" % [dest, etat]}


func _libelle_presence(p: Dictionary) -> String:
	var texte := Aventure.action(p)
	if texte == "Parler":
		var qui: String = NOMS_COMMIS.get(String(p.get("role", "")), "au commis") if p["sous"] == "commis" \
			else NOMS_PNJ.get(p["sous"], "")
		return ("Parler " + qui).strip_edges()
	return {"gobelin_blesse": "S'approcher du gobelin blessé", "pupitre": "Lire le livre du pupitre"}.get(p.get("sous"), texte)


## Place de chaque option : sa flèche pour une sortie, sa ligne dans la fenêtre sinon (vide si sa partie est refermée).
func rects_options(options: Array) -> Array:
	return _placer(options)[0]


## Titres des parties de la fenêtre (barres de menu déroulant) : {section: rect}.
func rects_titres(options: Array) -> Dictionary:
	return _placer(options)[1]


func _placer(options: Array) -> Array:
	var sections := {}
	var lignes := 0
	for o in options:
		if not o.has("fleche"):
			sections[o["section"]] = true
			lignes += 0 if replies.get(o["section"], false) else 1
	var h := minf(HAUTEUR_OPTION, (FENETRE.size.y - 14 - (HAUTEUR_TITRE + 3) * sections.size()) / maxi(1, lignes))
	var y := FENETRE.position.y + 7
	var titres := {}
	var liste := []
	for o in options:
		if o.has("fleche"):
			liste.append(FLECHES[o["fleche"]])
			continue
		if not titres.has(o["section"]):
			titres[o["section"]] = Rect2(FENETRE.position.x + 7, y, FENETRE.size.x - 14, HAUTEUR_TITRE)
			y += HAUTEUR_TITRE + 3
		if replies.get(o["section"], false):
			liste.append(Rect2())
			continue
		liste.append(Rect2(FENETRE.position.x + 11, y, FENETRE.size.x - 22, h - 3))
		y += h
	return [liste, titres]


## Pierre au centre des flèches (2026-12-28, demande de l'utilisateur), de la couleur que le joueur n'a pas choisie : saphir s'il joue
## en rouge, rubis s'il joue en bleu (outils/generer_pierre_centrale.py).
const CENTRE_FLECHES := Vector2(480, 479)
const COTE_PIERRE := 27.0


## Les quatre flèches, triangles sertis de rubis ou de saphir (outils/generer_touches.py ; grises : pas de passage). À côté, un
## avertissement pour celles qui mènent à un danger connu.
func _dessiner_fleches(ci: Control, options: Array, s: Vector2) -> void:
	Ui.image_nette(ci, "pierre_centrale_" + ("rouge" if Ui.couleur_deroulants() == "bleu" else "bleu"), CENTRE_FLECHES, COTE_PIERRE)
	for cote in FLECHES:
		var r: Rect2 = FLECHES[cote]
		var o = null
		for q in options:
			if q.get("fleche", "") == cote:
				o = q
		if o == null:
			Ui.image_nette(ci, "touche_grise_" + cote, r.get_center(), r.size.x, 0.0, Color(1, 1, 1, 0.75))
			continue
		var presse := Ui.enfoncee(ci, r)
		var taille := r.size.x * (0.86 if presse else (1.14 if r.has_point(s) else 1.0))
		Ui.image_nette(ci, "touche_%s_%s" % [Ui.couleur_deroulants(), cote], r.get_center() + (Vector2(0, 1) if presse else Vector2.ZERO), taille, 0.0,
			Color(0.7, 0.7, 0.7) if presse else (Color(1.3, 1.25, 1.2) if r.has_point(s) else Color.WHITE))
		var alerte: String = String(o["detail"]).get_slice(" · ", 1)
		if alerte in [PAS_DERRIERE, "ennemi !"]:
			Ui.message(ci, "%s : %s" % [o["libelle"], alerte], PLACES_ALERTES[cote], Color8(255, 150, 120), 12)


## Dessine la fenêtre et les flèches ; renvoie l'indice de l'option survolée (-1 : aucune), montrée dans la salle par un repère.
func _dessiner_options(ci: Control, options: Array, s: Vector2) -> int:
	if options.is_empty():
		return -1
	var rects := rects_options(options)
	var sortie := sortie_sous(s, options)
	for z in sorties_cliquables(options):
		if z["bouton"]:
			Ui.bouton(ci, z["rect"], options[z["option"]]["libelle"], Ui.BOUTON_NEUTRE, z["rect"].has_point(s), true, 13)
	_montrer_sorties(ci, [sortie] if not sortie.is_empty() else [])
	_dessiner_fleches(ci, options, s)
	var fenetre := _rect_fenetre(options)
	if fenetre.has_area():
		Ui.panneau(ci, fenetre, 225)
	var titres := rects_titres(options)
	for section in titres:
		Ui.barre_deroulante(ci, titres[section], SECTIONS[section], not replies.get(section, false), titres[section].has_point(s), 13)
	var survolee := -1
	var rang := 0
	for i in options.size():
		var o: Dictionary = options[i]
		var r: Rect2 = rects[i]
		if o.has("fleche"):
			if r.has_point(s):
				survolee = i
			continue
		if not r.has_area():
			continue
		rang += 1
		var actif: bool = o["actif"]
		var survol := actif and r.has_point(s)
		if survol:
			survolee = i
		survol = survol or sortie.get("option", -1) == i  # sortie survolée dans l'image
		Ui.rect(ci, r, Ui.LIGNE_SURVOL if survol else (Ui.LIGNE if actif else Ui.LIGNE_INDISPONIBLE), 0, 6)
		if survol:
			Ui.rect(ci, r, Ui.BRONZE, 1, 6)
		var y := r.get_center().y
		var detail_l := 0.0
		if o["detail"] != "":
			detail_l = Ui.texte(ci, o["detail"], Vector2(r.end.x - 8, y), Ui.DETAIL if actif else Ui.ENCRE_INDISPONIBLE, 12, false, null, "midright").size.x + 8
		if rang <= 9:
			Ui.texte(ci, str(rang), Vector2(r.position.x + 8, y), Ui.DETAIL if actif else Ui.ENCRE_INDISPONIBLE, 12, true, null, "midleft")
		Ui.texte(ci, o["libelle"], Vector2(r.position.x + 24, y), Ui.TEXTE if actif else Ui.ENCRE_INDISPONIBLE, 14, true,
			r.size.x - 34 - detail_l, "midleft")
		Ui.enfoncer(ci, r, actif)
	if survolee >= 0 and options[survolee].has("fleche"):
		var o: Dictionary = options[survolee]
		Ui.infobulle(ci, o["libelle"], [o["detail"]], rects[survolee], 190)
	if not sortie.is_empty():
		var o: Dictionary = options[sortie["option"]]
		Ui.infobulle(ci, o["libelle"], [o["detail"]], sortie["rect"], 170)
	elif survolee >= 0 and options[survolee]["cle"].begins_with("sortie_"):
		_montrer_sorties(ci, sorties_cliquables(options).filter(func(z): return z["option"] == survolee))
	elif survolee >= 0 and options[survolee]["point"] != null:
		Ui.cercle(ci, salle_peinte.vers_ecran(options[survolee]["point"]), 13 + 2 * sin(Animations.temps() * 5.0), Ui.OR, 3)
	return survolee


## Choisit une option : l'action est immédiate.
func _choisir(o: Dictionary) -> void:
	if o["actif"] and not passage_en_cours:
		await o["faire"].call()


func _faire_action_salle() -> void:
	var action_salle = donjon.action_salle()
	if action_salle != null:
		await action_salle[1].call()
		if donjon.salle_courante().get("soin_utilise", false):
			salle_peinte.tarir()
		_apres_action()


func _faire_action(action: String) -> void:
	message_nav = await faire_action(action)
	message_fin = Animations.temps() + 3
	_apres_action()


## Fouille un endroit de la salle (``lieux_salle``) : réussie, elle donne son butin et vide le lieu ; ratée, elle est à recommencer.
## Dans les deux cas, du bruit (Fouille.BRUIT_LIEU).
func _fouiller_lieu(l: Dictionary) -> void:
	passage_en_cours = true
	salle_peinte.actif = false
	message_nav = ""  # l'ancien message cachait le geste
	await salle_peinte.fouiller_a(l["point"], Fouille.geste(l))
	if _ferme:
		return
	var issue := Fouille.tirer_issue(Zones.refuge(donjon.salle_courante()))
	faire_bruit(Fouille.bruit_lieu(issue))
	var message := "Vous fouillez %s" % l["nom"]
	if not Fouille.reussie(issue):
		message += " sans rien trouver : il faut chercher encore."
		if issue == "echec_bruyant":
			message = "Vous fouillez %s : tout s'écroule dans un vacarme terrible ! Il faut chercher encore." % l["nom"]
		await _finir_action(message)
		return
	if l.has("objet"):
		message = Fouille.fouiller(objets_salle[l["objet"]], joueur, donjon, true)
		salle_peinte.marquer_fouille(l["objet"])
	elif l.has("presence"):
		message = Aventure.utiliser_objet(donjon, l["presence"])
	else:
		Statistiques.noter(joueur, "objets_fouilles")
		message += ". " + Fouille.butin_certain(l["meuble"], joueur, Donjon.niveau_butin(donjon.salle_actuelle[0]))
		var salle: Dictionary = donjon.salle_courante()
		var vides: Array = salle.get("lieux_vides", [])
		vides.append("%s_%s" % [salle.get("salle_peinte", {}).get("image", "salle1"), String(l["cle"]).trim_prefix("lieu_")])
		salle["lieux_vides"] = vides
	# Une cachette secrète de la salle se découvre à la première fouille
	for e in salle_peinte.presences.entites.duplicate() if salle_peinte.presences != null else []:
		if e["p"].get("sous") == "cachette" and e["p"].get("etat") == "actif":
			message += " " + Aventure.utiliser_objet(donjon, e["p"])
			salle_peinte.presences.retirer(e["p"])
	if issue == "reussite_bruyante":
		message += " Mais vous avez fait du bruit."
	await _finir_action(message)


## Ramasse un butin posé au sol (sans bruit) ou ouvre un coffre : toujours réussi.
func _prendre_objet(i: int) -> void:
	passage_en_cours = true
	salle_peinte.actif = false
	if objets_salle[i].get("type", "") == "coffre":
		faire_bruit(Fouille.BRUIT_COFFRE)
	await _finir_action(_fouiller_objet(i))


func _fouiller_objet(i: int) -> String:
	var message := Fouille.fouiller(objets_salle[i], joueur, donjon)
	salle_peinte.marquer_fouille(i)
	return message


# ---------------------------------------------------------------------------
# Bruit de la salle (2026-12-27), personnages, combats
# ---------------------------------------------------------------------------

## Ajoute du bruit dans la salle du héros (gardé dans le plan, donc dans la sauvegarde), moins sa discrétion. Un refuge reste silencieux.
func faire_bruit(quantite: int) -> void:
	var salle: Dictionary = donjon.salle_courante()
	if not Zones.refuge(salle):
		salle["bruit"] = mini(Fouille.BRUIT_MAX, int(salle.get("bruit", 0)) + maxi(0, quantite - Caracteristiques.tirer_discretion(joueur)))
		salle["bruit_temps"] = Marchand.temps(joueur)


## Barre de bruit de la salle ; pleine, des ennemis surgissent.
func _dessiner_bruit(ci: Control) -> void:
	Ui.panneau(ci, RECT_BRUIT, 215)
	var milieu := RECT_BRUIT.get_center().y
	if Zones.refuge(donjon.salle_courante()):
		Ui.texte(ci, "Refuge : aucun ennemi ne viendra", Vector2(RECT_BRUIT.position.x + 12, milieu), Ui.VERT, 13, true, null, "midleft")
		return
	Ui.texte(ci, "Bruit", Vector2(RECT_BRUIT.position.x + 12, milieu), Ui.TEXTE, 14, true, null, "midleft")
	var barre := Rect2(RECT_BRUIT.position.x + 58, milieu - 6, RECT_BRUIT.size.x - 70, 12)
	var part := clampf(_bruit_affiche / Fouille.BRUIT_MAX, 0.0, 1.0)
	Ui.rect(ci, barre, Color8(30, 26, 38), 0, 5)
	if part > 0.0:
		var couleur := Color8(110, 170, 90).lerp(Color8(230, 170, 50), minf(1.0, part * 2.0)).lerp(Color8(215, 50, 40), maxf(0.0, part * 2.0 - 1.0))
		Ui.rect(ci, Rect2(barre.position, Vector2(maxf(8.0, barre.size.x * part), barre.size.y)), couleur, 0, 5)
	Ui.rect(ci, barre, Ui.BRONZE, 1, 5)


## La barre de bruit est-elle pleine ? La première fois dans une salle, des ennemis surgissent ; à partir de la deuxième, le geôlier entre
## (2026-12-29, demande de l'utilisateur), sauf là où il ne va pas (Aventure.geolier_peut_venir) : encore des ennemis. Le nombre de fois est
## gardé dans la salle (« alertes »). Renvoie le message.
func _verifier_bruit(message: String) -> String:
	var salle: Dictionary = donjon.salle_courante()
	if not Statistiques.mort and int(salle.get("bruit", 0)) >= Fouille.BRUIT_MAX:
		salle["alertes"] = int(salle.get("alertes", 0)) + 1
		if salle["alertes"] >= Fouille.ALERTE_GEOLIER and Aventure.geolier_peut_venir(donjon):
			minuteur = 0.0
			_ajouter_message("Tout ce vacarme a attiré le geôlier !")
			message = await _rencontre_geolier(Aventure.faire_entrer_geolier(donjon))
			salle["bruit"] = 0
			return message
		var p := Aventure.ennemis_du_bruit(donjon)
		if not p.is_empty():
			var qui := "Le maître des lieux vous a entendu !" if p["genre"] == "boss" else (
				"Le bruit a attiré un ennemi !" if Aventure.membres(p).size() == 1 else "Le bruit a attiré des ennemis !")
			message = await _surgir(p, (message + " " + qui).strip_edges(), null, p["genre"] != "boss")
		if int(salle.get("bruit", 0)) >= Fouille.BRUIT_MAX:
			salle["bruit"] = 0
	return message


## Fin d'une action (``passage_en_cours`` est vrai) : le bruit fait peut attirer quelqu'un ; puis le joueur reprend la main avec le message.
func _finir_action(message: String) -> void:
	message = await _verifier_bruit(message)
	if _apres_action():
		return
	message_nav = message
	message_fin = Animations.temps() + 5
	salle_peinte.actif = true
	passage_en_cours = false


## L'ennemi ``p`` apparaît devant une porte (ou au point ``depuis``) ; le joueur lit ``texte``, puis combat, ou se cache si
## ``cachette`` est vrai (difficile : la barre de bruit est pleine). Renvoie le message.
func _surgir(p: Dictionary, texte: String, depuis = null, cachette := false) -> String:
	if salle_peinte.presences.position_de(p) == null:
		var ou: Vector2 = depuis if depuis is Vector2 else _entree_au_hasard()
		p["pos"] = [ou.x, ou.y]
		p["pos_image"] = "%s%s" % [salle_peinte.ident, "_m" if salle_peinte.miroir else ""]
		salle_peinte.presences.ajouter_immobile(p)
	await get_tree().create_timer(0.6).timeout  # la barre finit de se remplir, l'ennemi se voit
	if cachette:
		return await _rencontre_ennemis([p], "Un ennemi surgit", texte)
	await Ecrans.dialogue("Un ennemi surgit", texte, ["Combattre"], Color8(190, 70, 60))
	return await _combattre(p)


## Présence immobile à portée (personnage, pupitre...) ; vide sinon.
func _presence_proche() -> Dictionary:
	if salle_peinte == null or salle_peinte.presences == null:
		return {}
	return salle_peinte.presences.proche()


## Parle au personnage ``p`` ou utilise la chose ``p`` (vide : ce qui est à portée, sinon fouille l'objet à portée).
func _interagir(p := {}) -> void:
	if passage_en_cours or salle_peinte == null:
		return
	if p.is_empty():
		p = _presence_proche()
	if p.is_empty():
		_fouiller()
		return
	passage_en_cours = true
	salle_peinte.actif = false
	var message := ""
	var suites := []
	if p["genre"] == "pnj":
		var r: Array = await Rencontres.parler(donjon, p)
		message = r[0]
		if r[1]:
			faire_bruit(Fouille.BRUIT_CHAINES)
		if r.size() > 2:
			suites = r[2]
	elif p.get("sous") == "cadavre":
		message = await Aventure.cadavre(donjon, p)
	else:
		message = Aventure.utiliser_objet(donjon, p)
		if String(p.get("sous", "")).begins_with("coffre"):
			faire_bruit(Fouille.BRUIT_COFFRE)
	if p.get("etat") != "actif" and (p["genre"] == "pnj" or p.get("sous") in ["cachette", "cadavre", "objet_quete"]):
		salle_peinte.presences.retirer(p)
	salle_peinte.presences.retirer_parties()  # Sans-Visage apaisé par la succube
	if not suites.is_empty():
		var issue := await _suites_quete(suites)
		message = (message + " " + issue).strip_edges()
	salle_peinte.pacte_voile = Aventure.pacte_actif(donjon, "voile")
	await _finir_action(message)


## Suites d'une discussion avec un prisonnier à quête (QuetesPrisonniers) : un ennemi surgit et le combat commence.
## Renvoie le message.
func _suites_quete(suites: Array) -> String:
	var messages := []
	var ici: Array = donjon.salle_actuelle.duplicate()
	for s in suites:
		var p: Dictionary = s.get("faire_entrer", s.get("combat", {}))
		if p.is_empty():
			continue
		var depuis = null
		if s.get("depuis") is Array:  # il surgit à la place du prisonnier
			depuis = salle_peinte.sur_le_sol(Vector2(float(s["depuis"][0]), float(s["depuis"][1])))
		messages.append(await _surgir(p, "Le Chevalier de la mort est là." if p["genre"] == "imbattable" else "Il se jette sur vous !", depuis))
		if Statistiques.mort or donjon.salle_actuelle != ici:
			break
	return " ".join(messages)


## Point d'entrée devant une porte au hasard de la salle (une sortie qui mène quelque part).
func _entree_au_hasard() -> Vector2:
	var sorties: Array = donjon.salle_courante().get("salle_peinte", {}).get("sorties", [])
	var portes := []
	for i in sorties.size():
		if sorties[i] != null and not i in salle_peinte.sorties_murees:
			portes.append(i)
	return salle_peinte.point_interieur(portes.pick_random() if not portes.is_empty() else -1)


## Le héros affronte la présence ``p`` : combat (ou capture par un geôlier ; les pacifiques demandent grâce).
func _contact(p: Dictionary) -> void:
	if passage_en_cours or _ferme or _occupe_contact:
		# Contact ignoré : il pourra se redéclencher (sinon plus aucun ennemi de la salle ne lançait de combat)
		if salle_peinte != null and salle_peinte.presences != null:
			salle_peinte.presences._contact_emis = false
		return
	_occupe_contact = true
	passage_en_cours = true
	salle_peinte.actif = false
	var message := ""
	if p["genre"] == "geolier":
		message = await _rencontre_geolier(p)
		if _apres_action():
			_occupe_contact = false
			return
	elif p.get("pacifique", false) and not await Rencontres.pacifiques(donjon, p):
		message = Rencontres.epargner_pacifiques(donjon, p)
		salle_peinte.presences.retirer(p)
		salle_peinte.presences.retirer_parties()  # chevalier du karma reparti
		salle_peinte.presences.geler(2.0)
	else:
		message = await _verifier_bruit(await _combattre(p))
		if _apres_action():
			_occupe_contact = false
			return
	message_nav = message
	message_fin = Animations.temps() + 5
	salle_peinte.actif = true
	passage_en_cours = false
	_occupe_contact = false


## Combat contre la présence ``p`` ; renvoie le message à afficher. ``surpris`` : l'ennemi joue en premier.
func _combattre(p: Dictionary, surpris := false) -> String:
	var combat := Combat.nouveau(joueur, U.ga(donjon, "fenetre", null), Aventure.ennemis_de(donjon, p), donjon)
	combat._d["initiative_ennemis"] = surpris
	await combat.mener_combat()
	if Statistiques.mort:
		return ""
	if int(donjon.salle_courante().get("bruit", 0)) >= Fouille.BRUIT_MAX:  # l'ennemi attiré par le bruit est venu
		donjon.salle_courante()["bruit"] = 0
	faire_bruit(randi_range(Fouille.BRUIT_COMBAT[0], Fouille.BRUIT_COMBAT[1]))
	donjon.salle_courante()["bruit"] = mini(Fouille.BRUIT_MAX_COMBAT, int(donjon.salle_courante().get("bruit", 0)))
	if combat.issue == "fuite":
		return await _fuir(p)
	var pos = salle_peinte.presences.position_de(p)
	var suite := Aventure.apres_victoire(donjon, p)
	salle_peinte.presences.retirer(p)
	salle_peinte.presences.retirer_parties()
	# Le corps reste là : à fouiller, et son âme à siphonner (2026-10-31)
	var corps := Aventure.laisser_cadavre(donjon, p, pos, "%s%s" % [salle_peinte.ident, "_m" if salle_peinte.miroir else ""])
	if not corps.is_empty():
		salle_peinte.presences.ajouter_immobile(corps)
	salle_peinte.presences.geler(1.0)
	return ("Victoire ! " + suite).strip_edges()


# ---------------------------------------------------------------------------
# Actions
# ---------------------------------------------------------------------------

## Après une action : vrai s'il faut s'arrêter là. Mort du héros : fin de partie, sauf s'il a le Pacte de mort de la
## succube (il se réveille au cachot avec 1 PV : la salle est réaffichée et l'exploration reprend).
func _apres_action() -> bool:
	if Statistiques.mort:
		if Aventure.relever_par_pacte(donjon):
			_relever.call_deferred()
			return true
		fermer(["mort", Statistiques.cause_mort])
		return true
	return false


## Pacte de mort : la salle du cachot s'affiche, l'exploration reprend.
func _relever() -> void:
	passage_en_cours = true
	salle_peinte.actif = false
	await salle_peinte.fondu(1.0)
	_afficher_salle(-1)
	await salle_peinte.fondu(0.0)
	await Ecrans.dialogue("Succube", "Le noir... puis une voix douce : « Pas encore. Tu es à moi, souviens-toi. » " +
		"Vous vous réveillez au cachot, vivant, avec toutes vos affaires.", ["..."], Rencontres.COULEUR_SUCCUBE)
	message_nav = "Le pacte de mort est rompu : vous ne l'avez plus."
	message_fin = Animations.temps() + 5
	salle_peinte.actif = true
	passage_en_cours = false
	_occupe_contact = false


func ouvrir_icone(cle: String) -> void:
	if cle == "inventaire":
		await Ecrans.menu_inventaire(joueur)
	elif cle == "caracteristiques":
		await Ecrans.menu_caracteristique(joueur)
	elif cle == "magie":
		await Ecrans.menu_magie(donjon.personnage)


func faire_action(action: String) -> String:
	if not action_possible(action):
		return {"Monter": "On ne monte que depuis la salle du boss, une fois le boss vaincu (voir la carte : Tab).",
			"Descendre": "On ne descend que depuis la salle de départ, hors premier étage.",
			"Se reposer": "Il faut un lit pour se reposer."}.get(action, "Impossible ici.")
	if action == "Se reposer":
		donjon.se_reposer()
		return "Vous vous reposez : PV et mana au maximum. Les ennemis se renforcent…"
	if action == "Monter" and donjon.est_dernier_etage():
		fermer(["victoire"])
		return "Vous quittez le donjon."
	if action == "Monter":
		await donjon.monter_etage()
		return "Vous montez à l'étage %d." % donjon.salle_actuelle[0]
	await donjon.descendre_etage()
	return "Vous descendez à l'étage %d." % donjon.salle_actuelle[0]


func _pause() -> void:
	var choix = await Ecrans.menu_pause(joueur, donjon)
	dernier_instant = Animations.temps()
	if choix != "reprendre":
		fermer(choix)


func _abreger() -> void:
	if not passage_en_cours:
		return
	salle_peinte.passer_geste()
	if est_cache():
		vue_cachette.passer()


func _evenement(ev: Dictionary) -> void:
	if ev["type"] == "touche":
		var touche: int = ev["touche"]
		if passage_en_cours:
			if est_cache():
				vue_cachette.passer()
			return
		if touche == KEY_I:
			await ouvrir_icone("inventaire")
		elif touche == KEY_C:
			await ouvrir_icone("caracteristiques")
		elif touche == KEY_M:
			await ouvrir_icone("magie")
		elif touche == KEY_TAB:
			await Ecrans.carte_complete(donjon)
		elif touche == KEY_J:
			await Ecrans.journal(joueur, donjon)
		elif touche == KEY_E:
			for o in options_salle():
				if o["section"] == "fouille" and o["actif"]:
					await _choisir(o)  # le premier endroit qui n'est pas encore vidé
					break
		elif TOUCHES_FLECHES.has(touche):
			if not ev.get("repete", false):
				var sortie := options_salle().filter(func(o): return o.get("fleche", "") == TOUCHES_FLECHES[touche])
				if not sortie.is_empty():
					await _choisir(sortie[0])
				else:
					message_nav = "Pas de passage de ce côté."
					message_fin = Animations.temps() + 1.2
		elif not est_cache() and (touche >= KEY_1 and touche <= KEY_9 or touche >= KEY_KP_1 and touche <= KEY_KP_9):
			var rang := touche - (KEY_1 if touche <= KEY_9 else KEY_KP_1)
			var options := options_salle()
			var places := rects_options(options)
			options = range(options.size()).filter(func(i): return places[i].has_area() and not options[i].has("fleche")).map(func(i): return options[i])
			if rang < options.size() and not ev.get("repete", false):
				await _choisir(options[rang])
		elif touche == KEY_K:
			await cuisiner()
		elif touche == KEY_H and not sorts_de_soin().is_empty():
			message_nav = joueur.lancer_soin_hors_combat(sorts_de_soin()[0])
			message_fin = Animations.temps() + 3
		elif touche == KEY_ESCAPE:
			await _pause()
		return
	if ev["type"] == "clic" and passage_en_cours and est_cache():
		vue_cachette.passer()
	if ev["type"] != "clic" or ev["bouton"] != 1 or passage_en_cours:
		return
	var pos: Vector2 = ev["pos"]
	if est_cache():
		await _clic_cache(pos)
		return
	if RECT_CARTE.has_point(pos):
		await Ecrans.carte_complete(donjon)
		return
	for sr in rects_soins():
		if sr[1].has_point(pos):
			message_nav = joueur.lancer_soin_hors_combat(sr[0])
			message_fin = Animations.temps() + 3
			return
	if BOUTON_MENU.has_point(pos):
		await _pause()
		return
	var tuiles := tuiles_menus()
	for cle in tuiles:
		if tuiles[cle].has_point(pos):
			await ouvrir_icone(cle)
			break
	var options := options_salle()
	var titres := rects_titres(options)
	for section in titres:
		if titres[section].has_point(pos):
			replies[section] = not replies.get(section, false)
			return
	var rects := rects_options(options)
	for i in options.size():
		if rects[i].has_point(pos):
			await _choisir(options[i])
			return
	var sortie := sortie_sous(pos, options)
	if not sortie.is_empty():
		await _sortie_atteinte(sortie["sortie"])
