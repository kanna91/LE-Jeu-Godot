class_name Combat
extends Dyn
## Combat au tour par tour entre le héros et un groupe d'ennemis.
##
## mener_combat() est une coroutine : le tour du joueur attend l'écran de combat
## (``await Ecrans.menu_combat(...)``). La mort du héros lève le drapeau
## Statistiques.mort (au lieu de l'exception MortDuHeros) : les boucles s'arrêtent.


## Le silence bloque les sorts offensifs et les soins magiques.
static func est_bloquee_par_silence(competence, lanceur) -> bool:
	return (not U.ga(lanceur, "magie", true) and competence.type_attaque == "magique"
		and (competence.type_competence in ["offensif", "heal", "invocation"] or Sorts.est_niveau_2(competence)))


## Invocations (2026-11-06, demande de l'utilisateur) : compétence -> sorte appelée (Creatures). Au plus
## INVOCATIONS_MAX en vie par invocateur ; elles tombent en poussière quand leur invocateur meurt.
const INVOCATIONS := {"Invocation_squelette": "squelette_invoque"}
## 0 depuis le 2026-12-28 (2 avant) : combats en 1 contre 1, le mage squelette n'appelle personne « pour le moment ».
static var INVOCATIONS_MAX := 0


## Sorte qu'appelle une compétence (« » : ce n'est pas une invocation). Une copie faite dans l'éditeur compte aussi.
static func invocation_de(competence) -> String:
	var classe := String(U.ga(competence, "nom_classe", ""))
	if not INVOCATIONS.has(classe):
		classe = DonneesEnnemis.base_de(classe)
	return String(INVOCATIONS.get(classe, ""))


## Nombre d'invocations encore en vie d'un invocateur.
static func invocations_de(invocateur, ennemis: Array) -> int:
	return ennemis.filter(func(e): return e.est_vivant() and U.ga(e, "invocateur", null) == invocateur).size()


static func nouveau(personnage, fenetre, ennemis: Array, donjon) -> Combat:
	var c := Combat.new()
	Alterations.acteur = null
	c._d["personnage"] = personnage
	c._d["fenetre"] = fenetre
	c._d["ennemis"] = ennemis
	c._d["donjon"] = donjon
	if donjon != null:
		donjon.ennemis = ennemis
	c._d["tour"] = 0
	## Issue du combat : « » (en cours), « victoire », « fuite » ou « defaite ».
	c._d["issue"] = ""
	c._d["initiative_ennemis"] = false  # héros repéré en se cachant (2026-12-28) : les ennemis jouent en premier
	c._d["une_action"] = false  # geôlier (2026-12-28) : après le tour du héros, issue « capture »
	c._d["joueur_passe"] = false
	c._d["ennemis_passe"] = true
	for ennemi in ennemis:
		if ennemi.has_method("preparer_competences"):
			ennemi.preparer_competences()
	return c


## Termine le combat si tous les ennemis sont morts (altérations retirées, expérience des compétences).
func verification_des_vivants() -> void:
	var personnage = _d["personnage"]
	if not personnage.est_vivant():
		condition_defaite()
	maj_liste_ennemis()
	var vivants := false
	for e in _d["ennemis"]:
		if e.est_vivant():
			vivants = true
	if not vivants:
		print("Tous les ennemis ont été vaincus.")
		personnage.restaurer_points_d_action()
		# Plus de régénération en fin de combat : elle se fait en minutes réelles pendant l'exploration
		# (Personnage.regenerer, décision de l'utilisateur, 2026-10-29).
		personnage.fin_alteration()
		personnage.magie = true
		for competence in personnage.competence_de_base.values():
			competence.recevoir_experience()
		for magie in personnage.magies_apprises:
			magie.recevoir_experience()


## La mort du héros termine la partie (drapeau Statistiques.mort).
func condition_defaite() -> void:
	if not _d["personnage"].est_vivant():
		print("Vous avez été vaincu !")
		Statistiques.lever_mort("combat")


## Appelle une invocation (Creatures) aux côtés du lanceur : coût payé, PA dépensé. Au plus INVOCATIONS_MAX en vie.
## L'écran de combat la place avec les autres (MenuCombat : positions refaites quand un ennemi n'en a pas).
func invoquer(competence, lanceur) -> void:
	var sorte := invocation_de(competence)
	if invocations_de(lanceur, _d["ennemis"]) >= INVOCATIONS_MAX:
		print("%s ne peut pas invoquer plus de %d squelettes." % [lanceur.nom, INVOCATIONS_MAX])
		return
	var e := Creatures.creer(_d["donjon"], sorte)
	e._d["invocateur"] = lanceur
	e._d["nom"] = String(e.nom)
	if e.has_method("preparer_competences"):
		e.preparer_competences()
	e.points_d_action = 0  # il agit au tour suivant
	_d["ennemis"].append(e)
	print("%s lance %s : %s rejoint le combat." % [lanceur.nom, competence.nom, e.nom])
	EffetsCombat.signaler_texte(e, "Invoqué !")
	Statistiques.noter(lanceur, "competences_utilisees")
	Talents.payer(lanceur, competence)
	lanceur.points_d_action -= competence.cout_action


## Les invocations dont l'invocateur est mort tombent en poussière.
func _poussiere_des_invocations() -> void:
	for e in _d["ennemis"]:
		var invocateur = U.ga(e, "invocateur", null)
		if e.est_vivant() and invocateur != null and not invocateur.est_vivant():
			e.points_de_vie = 0
			e._d["est_deja_mort"] = true  # pas compté comme un ennemi tué, pas de butin
			print("%s tombe en poussière." % e.nom)
			EffetsCombat.signaler_texte(e, "Poussière")


## Retire les ennemis morts (la liste est modifiée sur place, partagée avec le donjon).
func maj_liste_ennemis() -> void:
	_poussiere_des_invocations()
	var ennemis: Array = _d["ennemis"]
	var vivants := []
	for e in ennemis:
		if e.est_vivant():
			vivants.append(e)
	ennemis.clear()
	ennemis.append_array(vivants)


## Le joueur passe son tour : les ennemis jouent, puis ses PA sont restaurés.
func passer_son_tour() -> void:
	tour_ennemis()
	_d["personnage"].passer_son_tour()
	_d["joueur_passe"] = true
	verification_des_vivants()


func epuise() -> void:
	if _d["une_action"]:
		_d["personnage"].points_d_action = 0  # une seule action, quels que soient ses PA
	if _d["personnage"].points_d_action <= 0:
		print("%s est épuisé et passe son tour." % _d["personnage"].nom)
		passer_son_tour()


## Attaques de base du joueur selon son arme : [nom rapide, compétence rapide, nom puissante, compétence puissante].
func attaques_de_base() -> Array:
	var p = _d["personnage"]
	var type_arme = p.get_type_arme()
	var base: Dictionary = p.competence_de_base
	if type_arme == "Epée":
		return ["Coup d'épée", base["Coup_d_epee"], "Frénésie", base["Frénésie"]]
	if type_arme == "Lance":
		return ["Coup de lance", base["Coup_de_lance"], "Balayage", base["Balayage"]]
	if type_arme == "Marteau":
		return ["Coup de marteau", base["Coup_de_marteau"], "Fracasser", base["Fracasser"]]
	return ["Coup de poing", base["Coup_de_poing"], "Enchainement", base["Enchainement"]]


## Action de combat du joueur venant de l'interface.
## Mode 1 (compétence et cibles) : lance ; mode 2 (compétence seule) : renvoie si elle est utilisable ;
## mode 3 (choix_externe : « 1 » attaque rapide, « 2 » puissante, « 5 » passer son tour).
func logique_menu_combat(choix_externe = null, competence = null, cibles = null):
	var personnage = _d["personnage"]
	if competence != null and U.vrai(cibles):
		print("🎯 Compétence %s déclenchée avec %d cible(s)" % [competence.nom, cibles.size()])
		var finales := choisir_cible(personnage, competence, competence.type_ciblage, competence.nombre_cible, cibles)
		lancer(competence, personnage, _d["donjon"], personnage, finales)
		return null
	if competence != null:
		if not personnage.verifier_points_d_action_suffisants(competence.cout_action):
			print("%s n’a pas assez de PA pour %s." % [personnage.nom, competence.nom])
			return false
		if not Talents.peut_payer(personnage, competence):
			print("%s n’a pas assez de mana pour %s." % [personnage.nom, competence.nom])
			return false
		if est_bloquee_par_silence(competence, personnage):
			print("%s est réduit au silence." % personnage.nom)
			return false
		return true
	if _d["ennemis"].is_empty():
		return null
	var attaques := attaques_de_base()
	if choix_externe != null and str(choix_externe).is_valid_int():
		var choix := int(choix_externe)
		if choix == 5:
			print("Vous passez votre tour.")
			passer_son_tour()
		elif choix == 1 or choix == 2:
			lancer(attaques[1] if choix == 1 else attaques[3], personnage, _d["donjon"], personnage)
			verification_des_vivants()
			epuise()
	return null


## Cibles d'une compétence lancée par un ennemi.
func ciblage_pour_ennemis(competence, lanceur, donjon, personnage) -> Array:
	var cibles := []
	var genre = competence.type_competence
	var ciblage = competence.type_ciblage
	var ennemis: Array = donjon.ennemis
	if genre == "offensif":
		if ciblage == "aléatoire" or ciblage == "choix":
			cibles.append(personnage)
		elif ciblage == "all":
			cibles.append(personnage)
			cibles.append_array(ennemis)
	elif genre == "invocation":
		cibles.append(lanceur)
	elif genre == "heal":
		if ciblage == "self":
			cibles.append(lanceur)
		elif ciblage == "aléatoire":
			if not ennemis.is_empty():
				cibles.append(ennemis.pick_random())
		elif ciblage == "choix":
			if not ennemis.is_empty():
				cibles.append(U.min_par(ennemis, func(e): return e.points_de_vie))
	elif genre == "renforcement defensif":
		if ciblage == "aléatoire":
			if not ennemis.is_empty():
				cibles.append(ennemis.pick_random())
		elif ciblage == "choix":
			var boss := []
			var elite := []
			for e in ennemis:
				if U.ga(e, "est_boss", false):
					boss.append(e)
				if U.ga(e, "est_mini_boss", false):
					elite.append(e)
			if not boss.is_empty():
				cibles.append(boss.pick_random())
			elif not elite.is_empty():
				cibles.append(elite.pick_random())
			elif not ennemis.is_empty():
				cibles.append(ennemis.pick_random())
	elif str(genre).begins_with("renforcement") and ciblage in ["tous_les_ennemis", "toute", "all"]:
		if ennemis.is_empty():
			cibles.append(lanceur)
		else:
			cibles.append_array(ennemis)
	elif genre == "renforcement offensif physique":
		if ciblage == "aléatoire":
			var guerriers := []
			for e in ennemis:
				if U.ga(e, "classe", null) == "guerrier":
					guerriers.append(e)
			cibles.append(guerriers.pick_random() if not guerriers.is_empty() else lanceur)
	elif genre == "renforcement offensif magique":
		if ciblage == "aléatoire":
			var mages := []
			for e in ennemis:
				if U.ga(e, "classe", null) == "mage":
					mages.append(e)
			cibles.append(mages.pick_random() if not mages.is_empty() else lanceur)
	return cibles


## Cibles d'une compétence lancée par le joueur.
func choisir_cible(lanceur, competence, _type_ciblage, nb_cible, cibles_gui = null) -> Array:
	var ciblage = competence.type_ciblage
	var ennemis: Array = _d["ennemis"]
	if ciblage == "choix":
		return cibles_gui if U.vrai(cibles_gui) else []
	elif ciblage == "aléatoire":
		var cibles := []
		for _i in int(nb_cible):
			cibles.append(ennemis.pick_random())
		return cibles
	elif ciblage == "toute":
		if lanceur is Ennemis and competence.type_attaque != "bonus":
			return [_d["personnage"]]
		return ennemis
	elif ciblage == "all":
		return [_d["personnage"]] + ennemis
	elif ciblage == "self":
		return [lanceur]
	elif ciblage == "personnage":
		return [_d["personnage"]]
	push_error("Ciblage inconnu : %s" % ciblage)
	return []


## Boucle principale du combat (coroutine : attend l'écran de combat au tour du joueur).
func mener_combat() -> void:
	var personnage = _d["personnage"]
	var tour := 1
	Talents.debut_combat(personnage, self)
	var priorite := tour_de_combat()
	print("Priorité définie pour le combat : %s\n" % priorite)
	while personnage.est_vivant() and not _d["ennemis"].is_empty() and not Statistiques.mort and not _d["issue"] in ["fuite", "capture"]:
		_d["joueur_passe"] = false
		_d["ennemis_passe"] = false
		if priorite == "joueur":
			debut_tour_joueur()
			if not _d["joueur_passe"] and not Statistiques.mort:
				await Ecrans.menu_combat(_d["fenetre"], personnage, self)
				await tour_joueur()
			if _d["joueur_passe"] and not Statistiques.mort:
				tour_ennemis()
		else:
			tour_ennemis()
			if _d["ennemis_passe"] and not _d["ennemis"].is_empty() and not Statistiques.mort:
				debut_tour_joueur()
				if not _d["joueur_passe"] and not Statistiques.mort:
					await Ecrans.menu_combat(_d["fenetre"], personnage, self)
					await tour_joueur()
		maj_liste_ennemis()
		if _d["une_action"] and _d["issue"] == "" and not _d["ennemis"].is_empty() and not Statistiques.mort:
			_d["issue"] = "capture"
		if Statistiques.mort or _d["issue"] in ["fuite", "capture"]:
			break
		personnage.restaurer_points_d_action()
		for ennemi in _d["ennemis"]:
			ennemi.restaurer_points_d_action()
		if _d["joueur_passe"] or _d["ennemis_passe"]:
			tour += 1
		verification_des_vivants()
	if _d["issue"] in ["fuite", "capture"]:
		personnage.restaurer_points_d_action()
		personnage.fin_alteration()
		personnage.magie = true
	elif personnage.est_vivant() and not Statistiques.mort:
		_d["issue"] = "victoire"
		Statistiques.noter(personnage, "combats_gagnes")
	else:
		_d["issue"] = "defaite"


## Début du tour du joueur : talents puis altérations (une fois par tour).
func debut_tour_joueur() -> void:
	var personnage = _d["personnage"]
	Talents.debut_tour(personnage, self)
	personnage.set("cause_tour_perdu", null)
	Alterations.mise_a_jour(personnage, self)
	verification_des_vivants()
	if personnage.points_d_action <= 0:
		print("%s ne peut pas agir ce tour-ci." % personnage.nom)
		_signaler_tour_perdu(personnage)
		_d["joueur_passe"] = true


## Affiche à l'écran qu'un combattant perd son tour (altération qui lui retire ses PA).
func _signaler_tour_perdu(combattant) -> void:
	if combattant.est_vivant() and combattant.points_d_action <= 0:
		var cause = U.ga(combattant, "cause_tour_perdu", null)
		EffetsCombat.signaler_texte(combattant, "Tour perdu" + ((" (%s)" % cause) if cause != null else ""))


## Tour du joueur : l'écran de combat s'affiche tant qu'il n'a pas passé.
func tour_joueur() -> void:
	verification_des_vivants()
	while not _d["joueur_passe"] and not _d["ennemis"].is_empty() and not Statistiques.mort and not _d["issue"] in ["fuite", "capture"]:
		await Ecrans.menu_combat(_d["fenetre"], _d["personnage"], self)
		maj_liste_ennemis()
		verification_des_vivants()


## Chaque ennemi vivant ayant des PA joue (altérations, effets de ses objets, IA).
func tour_ennemis() -> void:
	var personnage = _d["personnage"]
	Alterations.fin_de_tour(personnage)
	if _d["une_action"]:
		_d["ennemis_passe"] = true
		return
	for ennemi in _d["ennemis"].duplicate():
		if not ennemi.est_vivant() or not personnage.est_vivant() or Statistiques.mort:
			continue
		if ennemi.points_d_action > 0:
			ennemi.set("cause_tour_perdu", null)
			Alterations.mise_a_jour(ennemi, self)
			_signaler_tour_perdu(ennemi)
			if ennemi.est_vivant():
				Alterations.acteur = null  # un bonus de début de tour profite déjà à ce tour : il compte dans sa durée
				Talents.debut_tour(ennemi, self)
				Alterations.acteur = ennemi
			verification_des_vivants()
			if ennemi.est_vivant():
				ennemi.mecanique_ennemis(personnage, _d["donjon"], self)
				verification_des_vivants()
			Alterations.fin_de_tour(ennemi)
			fin_de_tour()
	_d["ennemis_passe"] = true


## Le héros, qui entre dans la salle, joue en premier : les ennemis ne peuvent pas le tuer avant qu'il ait agi. Sauf s'il a
## voulu se cacher ou passer discrètement et qu'il a été repéré (demande de l'utilisateur, 2026-12-28). (L'ancienne règle, 25 % + talents d'initiative, est dans Talents.chance_initiative.)
func tour_de_combat() -> String:
	return "ennemis" if _d["initiative_ennemis"] else "joueur"


func fin_de_tour() -> void:
	for ennemi in _d["ennemis"].duplicate():
		if ennemi.points_d_action == 0:
			print("Fin du tour pour %s." % ennemi.nom)
			ennemi.a_utilise_mecanique = false
			verification_des_vivants()


## Chance de fuir ce combat (Aventure.chance_fuite).
func chance_fuite() -> float:
	return Aventure.chance_fuite(_d["personnage"], _d["ennemis"])


## Tentative de fuite (l'action du tour) : réussie, le combat s'arrête (issue « fuite ») ; ratée, le tour est perdu.
func tenter_fuite() -> bool:
	if randf() < chance_fuite():
		_d["issue"] = "fuite"
		Statistiques.noter(_d["personnage"], "fuites")
		print("Vous prenez la fuite !")
		return true
	print("La fuite échoue !")
	EffetsCombat.signaler_texte(_d["personnage"], "Fuite ratée !")
	return false


## Détruit jusqu'à ``montant`` points de mana de la cible ; renvoie ce qu'elle a perdu.
func bruler_mana(cible, montant: int) -> int:
	var perte := mini(int(cible.mana), montant)
	if perte > 0:
		cible.mana -= perte
		print("%s perd %d points de mana." % [cible.nom, perte])
		EffetsCombat.signaler_texte(cible, "−%d mana" % perte, Color8(120, 170, 255), cible == _d["personnage"])
	return perte


## Lance une compétence : coûts, cibles, attaques, frappe supplémentaire, paiement.
func lancer(competence, lanceur, donjon, personnage, cibles_gui = null) -> void:
	if competence == null:
		print("Compétence non trouvée pour %s" % lanceur.nom)
		return
	var nb_cible = competence.nombre_cible
	var nb_attaque = competence.nombre_attaque
	if not lanceur.verifier_points_d_action_suffisants(competence.cout_action):
		print("%s n'a pas assez de points d'action" % lanceur.nom)
		return
	if not Talents.peut_payer(lanceur, competence):
		print("%s n'a pas assez de mana" % lanceur.nom)
		return
	if est_bloquee_par_silence(competence, lanceur):
		print("%s est réduit au silence et ne peut pas lancer %s." % [lanceur.nom, competence.nom])
		return
	if invocation_de(competence) != "":
		invoquer(competence, lanceur)
		return
	var cibles: Array
	if lanceur is Ennemis:
		if U.vrai(cibles_gui):
			cibles = cibles_gui.duplicate()
		else:
			cibles = ciblage_pour_ennemis(competence, lanceur, donjon, personnage)
	else:
		cibles = choisir_cible(lanceur, competence, competence.type_ciblage, nb_cible, cibles_gui)
		maj_liste_ennemis()
	if lanceur is Ennemis and competence.type_competence == "heal":
		# Un ennemi ne peut être soigné qu'une fois par combat.
		var soignables := []
		for c in cibles:
			if not (c is Ennemis) or c.peut_etre_soigne():
				soignables.append(c)
		if soignables.is_empty():
			print("%s a déjà été soigné pendant ce combat." % cibles[0].nom)
			return
		cibles = soignables
		for c in cibles.slice(0, int(nb_cible)):
			if c is Ennemis:
				c.set("deja_soigne", true)
	if cibles.is_empty():
		print("⚠️ Pas de cibles valides trouvées. Annulation de l’action.")
		return
	_d["_cout_rembourse"] = false
	var cibles_attaque := cibles.slice(0, int(nb_cible))
	if lanceur == personnage and competence.type_competence == "offensif" and randf() < U.num(lanceur, "talent_cible_supplementaire"):
		var autres := []
		for e in _d["ennemis"]:
			if e.est_vivant() and not (e in cibles_attaque):
				autres.append(e)
		if not autres.is_empty():
			cibles_attaque.append(autres.pick_random())
			print("%s touche aussi %s !" % [lanceur.nom, cibles_attaque[-1].nom])
	var decharges := []  # Surtension : cibles déjà électrisées par le lanceur, avec leurs PV avant l'attaque
	if competence.type_competence == "offensif":
		for cible in cibles_attaque:
			var decharge := Alterations.decharge_de(cible, lanceur)
			if not decharge.is_empty():
				decharges.append([cible, decharge, cible.points_de_vie])
	var marquees := []  # Marque arcanique, Lame du chaos : PV des cibles avant une attaque physique
	if competence.type_competence == "offensif" and competence.type_attaque == "physique":
		for cible in cibles_attaque:
			marquees.append([cible, cible.points_de_vie])
	var mana_en_plus := Talents.mana_en_plus(lanceur, competence)
	if mana_en_plus > 0:
		competence.set("mana_en_plus", mana_en_plus)
		print("%s surcharge le sort de %d mana." % [lanceur.nom, mana_en_plus])
	var plus = U.ga(competence, "coups_en_plus", null)
	_d["_codex_reste"] = Codex.palier(personnage, lanceur)  # Codex de chair : dégâts retirés, une fois par utilisation
	var i := 0
	while i < int(nb_attaque):
		for cible in cibles_attaque:
			if Statistiques.mort:
				break
			competence.set("coup_en_cours", i)  # les bonus ne comptent qu'une fois par utilisation (Formules.part_par_coup)
			print("%s lance %s (%d/%d) sur %s" % [lanceur.nom, competence.nom, i + 1, nb_attaque, cible.nom])
			infliger_degats(lanceur, competence, cible, personnage)
		i += 1
		if plus is Dictionary:
			if not cibles_attaque.any(func(c): return c.est_vivant()):
				break
			if nb_attaque < plus["max"] and randf() < plus["chance"]:
				nb_attaque += 1
				print("L'orage gronde : un éclair de plus !")
	for x in marquees:
		if not x[0].est_vivant() or x[0].points_de_vie >= x[1]:
			continue
		var marque := Alterations.depenser_marque(x[0], lanceur)
		if not marque.is_empty():
			print("La marque arcanique de %s éclate !" % x[0].nom)
			bruler_mana(x[0], marque[1])
			Degats.recevoir("arcane", x[0], Formules.base_de_bonus(lanceur, "arcane", Formules.jet([marque[0]])), 0, 0, self, lanceur)
	var lame := Alterations.arme_enchantee_de(lanceur) if not marquees.is_empty() else []
	for x in marquees:
		if lame.is_empty() or not x[0].est_vivant() or x[0].points_de_vie >= x[1]:
			continue
		print("Le chaos mord %s !" % x[0].nom)
		Degats.recevoir(lame[0], x[0], Formules.base_de_bonus(lanceur, lame[0], Formules.jet([lame[1]])), 0, 0, self, lanceur)
		if x[0].est_vivant():
			Alterations.appliquer_alterations(x[0], Alterations.VULNERABILITES_ELEMENTS[lame[0]][0], lanceur, lame[2])
			Alterations.appliquer_alterations(x[0], "affaiblissement", lanceur, lame[3])
	for x in decharges:
		if x[0].est_vivant() and x[0].points_de_vie < x[2] and randf() < x[1][0]:
			print("Une décharge frappe %s !" % x[0].nom)
			EffetsCombat.signaler_texte(x[0], "Décharge !", Color8(150, 200, 255))
			Degats.recevoir("foudre", x[0], Formules.base_de_bonus(lanceur, "foudre", Formules.jet([x[1][1]])), 0, 0, self, lanceur)
	var chance_frappe := U.num(competence, "chance_frappe_bonus") + U.num(lanceur, "talent_frappe_supplementaire")
	if randf() < chance_frappe:
		var vivantes := []
		for c in cibles_attaque:
			if c.est_vivant():
				vivantes.append(c)
		if not vivantes.is_empty():
			print("%s frappe une fois de plus !" % lanceur.nom)
			competence.set("coup_en_cours", i)
			infliger_degats(lanceur, competence, vivantes[0], personnage)
	competence.set("coup_en_cours", 0)
	Statistiques.noter(lanceur, "competences_utilisees")
	if _d["_cout_rembourse"]:
		print("Coût de %s remboursé par un critique magique !" % competence.nom)
	elif not Talents.payer(lanceur, competence) and mana_en_plus > 0:
		lanceur.mana = maxf(0, lanceur.mana - mana_en_plus)
	if mana_en_plus > 0:
		competence.set("mana_en_plus", 0)
	if _d.get("_mana_vole", 0) > 0:
		lanceur.mana = minf(lanceur.mana_max, lanceur.mana + _d["_mana_vole"])
	_d["_mana_vole"] = 0
	_d["_cout_rembourse"] = false
	var contrecoup = U.ga(competence, "contrecoup", null)
	if contrecoup is Dictionary and lanceur.est_vivant() and randf() < contrecoup["chance"]:  # chaos : jamais mortel
		var perdus := mini(int(contrecoup["pv"]), int(lanceur.points_de_vie) - 1)
		if perdus > 0:
			lanceur.points_de_vie -= perdus
			print("Le chaos coûte %d PV à %s." % [perdus, lanceur.nom])
			EffetsCombat.signaler_texte(lanceur, "−%d PV" % perdus, Color8(235, 45, 95), lanceur == personnage)
	lanceur.points_d_action -= competence.cout_action
	competence.gagner_experience(Talents.experience_competence(lanceur))
	if lanceur == personnage:
		epuise()


func _declencher_talents(lanceur, cible, evenement: String, attaque_reussie = null, est_critique = null) -> void:
	if evenement == "coup_critique":
		EffetsCombat.critique = true
	elif evenement == "coup_non_critique":
		EffetsCombat.critique = false
	elif evenement == "attaque_ratee":
		EffetsCombat.signaler(cible, "rate", 0, cible == _d["personnage"])
	if attaque_reussie != null:
		lanceur.attaque_reussie = bool(attaque_reussie)
	if est_critique != null:
		lanceur.a_fait_critique = bool(est_critique)
	if U.ha(lanceur, "arbre_de_talents"):
		lanceur.arbre_de_talents.appliquer_talents(lanceur, cible, evenement, self)
	else:
		Talents.reagir(lanceur, cible, evenement, self)


## Applique des dégâts d'un type en déclenchant les talents à chaque étape (critique, modificateurs, exécution).
func _appliquer_pipeline_degats(lanceur, cible, type_degats: String, degats_base: float, recevoir_fn: Callable,
		attaque_reussie := true, penetration_armure = null, penetration_resistance = null) -> void:
	var competence = U.ga(self, "_competence_en_cours", null)
	var bases = U.ga(self, "_bases_coup", null)
	if bases != null:
		bases[type_degats] = bases.get(type_degats, 0) + degats_base
	lanceur.degats_en_cours = degats_base
	lanceur.type_degats_en_cours = type_degats
	_declencher_talents(lanceur, cible, "avant_critique", attaque_reussie, false)
	var degats: float = U.ga(lanceur, "degats_en_cours", degats_base)
	var est_crit := false
	var s := Formules.stats_critique(lanceur, type_degats)
	var chance := minf(Formules.PLAFOND_CRITIQUE, Talents.chance_critique(
		lanceur, s[0] + U.ga(competence, "bonus_critique", 0) + Alterations.chance_critique_contre(cible), type_degats))
	if randf() < chance:
		est_crit = true
		degats *= s[1] + U.ga(competence, "bonus_degats_critique", 0)
		_declencher_talents(lanceur, cible, "coup_critique", null, true)
	else:
		_declencher_talents(lanceur, cible, "coup_non_critique", null, false)
	lanceur.degats_en_cours = degats
	lanceur.type_degats_en_cours = type_degats
	_declencher_talents(lanceur, cible, "apres_critique", attaque_reussie, est_crit)
	degats = U.ga(lanceur, "degats_en_cours", degats)
	if U.vrai(U.ga(competence, "bonus_execution", 0)) and cible.points_de_vie < cible.points_de_vie_max * 0.5:
		degats *= 1 + competence.bonus_execution
	if type_degats == "lumière":
		degats *= Alterations.multiplicateur_soins(cible)
	else:
		degats *= Alterations.modificateur_degats(lanceur, cible)
		degats *= Talents.multiplicateur_degats(lanceur, cible) * Talents.facteur_reduction(cible)
		if type_degats in Talents.PHYSIQUES and U.ga(self, "_parade_en_cours", false):
			degats *= 0.5
		if U.ga(self, "_coup_partiel", false):
			degats *= Formules.DEGATS_MAGIE_ESQUIVEE
		if cible == _d["personnage"] and _d.get("_codex_reste", 0) > 0:
			var retires := minf(degats, _d["_codex_reste"])
			degats -= retires
			_d["_codex_reste"] -= retires
		degats = Alterations.absorber(cible, degats)
	if type_degats in Talents.PHYSIQUES and penetration_armure != null:
		penetration_armure += Talents.ignore_armure(lanceur, cible)
	var pv_avant = cible.points_de_vie
	recevoir_fn.call(degats, penetration_armure, penetration_resistance)
	if type_degats != "lumière":
		var inflige = pv_avant - maxf(0, cible.points_de_vie)
		if cible != lanceur:
			Statistiques.noter(lanceur, "degats_infliges", inflige)
			Statistiques.noter_maximum(lanceur, "plus_gros_coup", inflige)
			if est_crit:
				Statistiques.noter(lanceur, "coups_critiques")
		Alterations.apres_coup(lanceur, cible, type_degats, pv_avant - cible.points_de_vie, self,
			U.ga(competence, "vol_de_vie", 0.0))
		var vol_critique := U.num(lanceur, "talent_vol_de_vie_critique")
		if est_crit and vol_critique and lanceur.est_vivant() and pv_avant > cible.points_de_vie:
			lanceur.points_de_vie = min(lanceur.points_de_vie_max,
				lanceur.points_de_vie + ceili((pv_avant - maxf(0, cible.points_de_vie)) * vol_critique))
		var seuil := U.num(lanceur, "seuil_execution")
		if seuil > 0 and cible.est_vivant() and cible.points_de_vie <= seuil * cible.points_de_vie_max:
			print("%s est exécuté par %s !" % [cible.nom, lanceur.nom])
			Degats.recevoir_degats_brut(cible, cible.points_de_vie, self)
	_declencher_talents(lanceur, cible, "degats_infliges", attaque_reussie, est_crit)
	lanceur.effacer("degats_en_cours")
	lanceur.effacer("type_degats_en_cours")


## Dégâts ajoutés par les talents (« Vos attaques infligent en plus x % en feu »...).
func _ajouter_degats_talents(lanceur, competence, cible, bases) -> void:
	if not U.vrai(bases) or not cible.est_vivant():
		return
	for ajout in Talents.ajouts_de_degats(lanceur, competence):
		var type_ajoute: String = ajout[0]
		var base := 0.0
		for t in ajout[2]:
			base += bases.get(t, 0)
		base *= ajout[1]
		if type_ajoute == "brut":
			base *= 1 + U.num(lanceur, "talent_degats_brut")
		else:
			base *= U.ga(lanceur, "pourcentage_degats_" + type_ajoute, 1)
		if base <= 0 or not cible.est_vivant():
			continue
		var pen_res = lanceur.penetration_resistance + competence.penetration_resistance
		var pen_arm = lanceur.penetration_armure + competence.penetration_armure
		var recevoir := func(d, pa, pr): Degats.recevoir(type_ajoute, cible, d, pa, pr, self, lanceur)
		_appliquer_pipeline_degats(lanceur, cible, type_ajoute, base, recevoir, true, pen_arm, pen_res)


## Résout une attaque d'une compétence sur une cible (toucher, parade, dégâts par type, altérations).
func infliger_degats(lanceur, competence, cible, personnage) -> void:
	EffetsCombat.debut_coup(lanceur)
	_infliger_degats(lanceur, competence, cible, personnage)
	EffetsCombat.fin_coup()


func _infliger_degats(lanceur, competence, cible, personnage) -> void:
	var attaque_reussie := true
	_d["_competence_en_cours"] = competence
	var offensive: bool = competence.type_competence == "offensif"
	var reel_chance := Formules.chance_toucher(lanceur, competence, cible)
	var rate: bool = (offensive and not Talents.toucher_garanti(lanceur, competence)
		and randi_range(1, 100) / 100.0 > reel_chance)
	var coup_partiel: bool = rate and competence.type_attaque == "magique"
	_d["_coup_partiel"] = coup_partiel
	if coup_partiel:
		print("%s esquive en partie %s (%d%% des dégâts)." % [cible.nom, competence.nom, int(Formules.DEGATS_MAGIE_ESQUIVEE * 100)])
		rate = false
	if rate:
		print("%s donne un grand coup dans le vide." % lanceur.nom)
		_declencher_talents(lanceur, cible, "attaque_ratee", false, false)
		return
	var physique := false
	for t in competence.type_degats:
		if t in Talents.PHYSIQUES:
			physique = true
	_d["_parade_en_cours"] = offensive and physique and randf() < Formules.parade(cible)
	if _d["_parade_en_cours"]:
		print("%s pare le coup !" % cible.nom)
	_declencher_talents(lanceur, cible, "attaque_touchee", true)
	_d["_bases_coup"] = {}
	var types: Array = competence.type_degats
	var pen_res = lanceur.penetration_resistance + competence.penetration_resistance
	var pen_arm = lanceur.penetration_armure + competence.penetration_armure
	# Chaque type de dégâts de la compétence lance ses dés (Formules.DES_TYPES) : dés + caractéristique ÷ 2
	# + dégâts plats du lanceur, × pourcentages. Le dé bonus d'arme d'un autre type ajoute un coup de ce type.
	var coups := []
	for t in Formules.TYPES_PHYSIQUES + Formules.TYPES_MAGIQUES + Formules.TYPES_SPECIAUX:
		if t in types:
			coups.append([t, Formules.degats_competence(lanceur, competence, t, Formules.valeur_jet(lanceur, competence, t))
				+ Formules.bonus_pv_cible(lanceur, competence, cible, t, false)])
	var bonus := Formules.de_bonus_autre_type(lanceur, types, competence)
	if not bonus.is_empty():
		coups.append([bonus[0], Formules.base_de_bonus(lanceur, bonus[0], randi_range(1, bonus[1])) * Formules.part_par_coup(competence)])
	# Types ajoutés par les améliorations de l'arme que la compétence ne fait pas (feu de l'alchimiste sur Coup d'épée,
	# ombre de l'enchanteur sur Boule de feu) : un coup de ce type, jet × % du type (2026-11-09)
	for ep in AmeliorationsArmes.types_en_plus(lanceur, competence):
		coups.append([ep[0], Formules.base_de_bonus(lanceur, ep[0], Formules.jet(ep[1])) * Formules.part_par_coup(competence)])
	# Conversion des objets (2026-11-15) : calculée comme avant, une part du coup change de type avant d'être envoyée
	coups = Formules.convertir_coups(lanceur, competence, coups, types)
	for coup in coups:
		var t: String = coup[0]
		var base: float = coup[1]
		var recevoir := func(d, pa, pr): Degats.recevoir(t, cible, d, pa, pr, self, lanceur)
		_appliquer_pipeline_degats(lanceur, cible, t, base, recevoir, true,
			pen_arm if t in Formules.TYPES_PHYSIQUES else null, pen_res)
		if t == "lumière":
			print(" %s reçoit %s de dégats de lumière" % [cible.nom, U.g(base)])
	if U.ga(competence, "degats_par_frisson", null) is Array and Alterations.crans_de_froid(cible) > 0:
		Alterations.retirer(cible, "frisson")
	var bases = _d["_bases_coup"]
	_d["_bases_coup"] = null
	if offensive:
		_ajouter_degats_talents(lanceur, competence, cible, bases)
	# Mana retiré à la cible par un coup qui touche (Chevalier de la mort : « vol_mana_des », dés à lancer, plus
	# « vol_mana_part » du mana max de la cible) ; « ombre_par_mana » de ce mana retiré devient des dégâts d'ombre
	# (arrondis en dessous, 2026-11-01).
	var vol_mana = U.ga(lanceur, "vol_mana_des", null)
	if vol_mana is Array and offensive and attaque_reussie and not coup_partiel and cible.est_vivant():
		var voulu := Formules.jet(vol_mana) + floori(U.num(lanceur, "vol_mana_part") * U.num(cible, "mana_max"))
		var perte := mini(int(cible.mana), voulu)
		if perte > 0:
			cible.mana -= perte
			print("%s perd %d points de mana." % [cible.nom, perte])
			EffetsCombat.signaler_texte(cible, "−%d mana" % perte, Color8(120, 170, 255), true)
			var ombre := floori(perte * U.num(lanceur, "ombre_par_mana"))
			if ombre > 0 and cible.est_vivant():
				Degats.recevoir("ombre", cible, ombre, 0, pen_res, self, lanceur)
	if attaque_reussie and not coup_partiel:
		if U.num(competence, "brule_mana") > 0 and cible.est_vivant():
			bruler_mana(cible, int(competence.brule_mana))
		var vol = U.ga(competence, "vol_de_mana", null)
		if vol is Dictionary and randf() < vol["chance"]:
			_d["_mana_vole"] = _d.get("_mana_vole", 0) + bruler_mana(cible, int(vol["mana"]))  # rendu une fois le sort payé (lancer)
		var crans = U.ga(competence, "crans_alterations", null)
		if crans is Dictionary:  # premiers crans posés sans annonce ; le dernier s'annonce avec les autres altérations
			for nom in crans:
				for _k in int(crans[nom]) - 1:
					Alterations._appliquer_alterations(cible, nom, lanceur, competence.type_alteration.get(nom, 0), null, competence.duree_bonus)
		for nom in competence.type_alteration:
			Alterations.appliquer_alterations(cible, nom, lanceur, competence.type_alteration[nom],
				competence.puissance_alterations.get(nom), competence.duree_bonus + Talents.duree_bonus(lanceur, nom))
		var lanceur_alt = U.ga(competence, "alterations_lanceur", {})
		for nom in lanceur_alt:
			Alterations.appliquer_alterations(lanceur, nom, lanceur, lanceur_alt[nom],
				competence.puissance_alterations.get(nom), competence.duree_bonus + Talents.duree_bonus(lanceur, nom))
		if U.vrai(U.ga(competence, "purification", 0)) and not offensive:
			Alterations.purifier(cible, competence.purification)
	if offensive and lanceur != cible and cible.est_vivant():
		Alterations.riposter(cible, lanceur)
	_d["_coup_partiel"] = false
