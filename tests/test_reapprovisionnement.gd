extends SceneTree
## Stocks des marchands renouvelés toutes les heures de jeu hors menus, et trajets des apprentis (2026-12-28, demande de l'utilisateur).
##   godot --headless --fixed-fps 60 --path . -s tests/test_reapprovisionnement.gd   → « BILAN stocks : 0 échec(s) »
## Avec « -- capture » dans une fenêtre hors écran : images dans tests/captures.

var echecs := 0
var joueur
var donjon


func verifier(condition: bool, cas: String) -> void:
	if not condition:
		echecs += 1
		print("ÉCHEC " + cas)


func attendre(n: int) -> void:
	for _i in n:
		await process_frame


func _initialize() -> void:
	lancer()


## [niveau, salle] de l'image ``image``.
func salle_de(image: String) -> Array:
	for e in donjon.plan_donjon:
		for i in donjon.plan_donjon[e]:
			if String(donjon.plan_donjon[e][i].get("salle_peinte", {}).get("image", "")) == image:
				return [e, int(i)]
	return []


func present(image: String, role: String) -> Dictionary:
	donjon._d["salle_actuelle"] = salle_de(image)
	for p in Aventure.presences(donjon, donjon.salle_courante()):
		if p.get("role", "") == role and p.get("sous", "") == "commis":
			return p
	return {}


func capturer(nom: String) -> void:
	if "capture" in OS.get_cmdline_user_args():
		await attendre(20)
		root.get_texture().get_image().save_png("res://tests/captures/%s.png" % nom)


func lancer() -> void:
	var racine := Control.new()
	racine.size = Vector2(960, 540)
	root.add_child(racine)
	Ecrans.racine = racine
	seed(5)
	Sauvegarde.reinitialiser_monde()
	joueur = Personnage.nouveau()
	joueur.piece_or = 100000
	donjon = Donjon.nouveau(joueur)
	for e in donjon.plan_donjon:
		PlanSalles.attribuer(donjon, int(e))
		Aventure.preparer_etage(donjon, int(e))
	var maisons := {}
	for image in Aventure.COMMIS:
		for c in Aventure.COMMIS[image]:
			maisons[c["role"]] = image
	for role in Marchand.RESERVES:
		var maison: String = maisons[role]
		var reserve: String = Marchand.RESERVES[role]["image"]
		verifier(not salle_de(reserve).is_empty() and salle_de(reserve)[0] == salle_de(maison)[0], role + " : réserve au même niveau que la boutique")
		joueur._d["temps_hors_menus"] = 0.0
		var p := present(maison, role)
		var b := Marchand.boutique(p, joueur)
		var stock: Array = b.inventaire.duplicate()
		var vendu: Objet = ObjetsDivers.depuis_catalogue("Dent en or")
		joueur.inventaire.append(vendu)
		b.vendre(vendu, joueur)
		b.acheter(stock[0], joueur)
		Marchand.avancer(joueur, Marchand.PERIODE_STOCK - Marchand.TRAJET - 1.0)
		verifier(not present(maison, role).is_empty() and Marchand.boutique(p, joueur).inventaire.size() == stock.size() - 1, role + " : même stock avant l'heure")
		Marchand.avancer(joueur, 2.0)
		# Le premier lu est la boutique ou la réserve, selon le rôle : même résultat
		if role in ["cuisine", "assistante"]:
			verifier(present(maison, role).is_empty(), role + " : parti de sa boutique")
		var la := present(reserve, role)
		verifier(not la.is_empty() and Aventure.a_la_reserve(la) and la.get("boutique") == b, role + " : à sa réserve, avec sa boutique")
		verifier(present(maison, role).is_empty(), role + " : une seule fois")
		verifier(Aventure.apprentis_partis(donjon, donjon.salle_courante()) == [role], role + " : absence annoncée")
		Marchand.avancer(joueur, Marchand.TRAJET)
		p = present(maison, role)
		verifier(not p.is_empty() and not Aventure.a_la_reserve(p) and present(reserve, role).is_empty(), role + " : revenu")
		verifier(Marchand.boutique(p, joueur) == b and stock.all(func(o): return not o in b.inventaire) and b.inventaire.size() >= 3, role + " : nouveau stock")
		verifier(vendu in b.objets_a_racheter, role + " : ce qu'on lui a vendu reste à racheter")
		for cle in ["reserve", "absent", "part", "retour", "arrive"]:
			verifier(Dialogues.valeur("commis_%s/%s" % [role, cle]) != null, "texte %s/%s" % [role, cle])
	# Marchand itinérant
	joueur._d["temps_hors_menus"] = 0.0
	Ecrans.auto = true
	var m := Marchand.nouveau()
	await m.menu_marchand(donjon, joueur)
	var premier: Array = m.inventaire.duplicate()
	await m.menu_marchand(donjon, joueur)
	verifier(m.inventaire == premier, "itinérant : même stock dans l'heure")
	Marchand.avancer(joueur, Marchand.PERIODE_STOCK)
	await m.menu_marchand(donjon, joueur)
	verifier(premier.all(func(o): return not o in m.inventaire) and m.inventaire.size() > 10, "itinérant : nouveau stock après une heure")
	m._d.erase("numero_stock")
	premier = m.inventaire.duplicate()
	await m.menu_marchand(donjon, joueur)
	verifier(m.inventaire == premier, "ancienne partie : le stock reste jusqu'au prochain")
	Ecrans.auto = false
	# À l'écran : le temps passe en exploration, pas dans un menu ; l'apprenti part et revient sous les yeux du héros
	joueur._d["temps_hors_menus"] = Marchand.PERIODE_STOCK - Marchand.TRAJET - 1.5
	donjon._d["salle_actuelle"] = salle_de(maisons["apprenti_forgeron"])
	Ecrans.menu_navigation(joueur, donjon)
	var nav = Ecrans.pile[-1]
	var visible := func() -> bool: return nav.salle_peinte.presences.entites.any(func(e): return e["p"].get("role", "") == "apprenti_forgeron")
	await attendre(20)
	verifier(visible.call() and Marchand.temps(joueur) > Marchand.PERIODE_STOCK - Marchand.TRAJET - 1.5, "à l'écran : au travail, le temps passe")
	Ecrans.menu_inventaire(joueur)
	await attendre(3)
	var t := Marchand.temps(joueur)
	await attendre(60)
	verifier(Ecrans.pile[-1] != nav and is_equal_approx(t, Marchand.temps(joueur)), "le temps s'arrête dans un menu")
	Ecrans.pile[-1].fermer()
	await attendre(180)
	verifier(not visible.call() and "part chercher" in nav.message_nav, "à l'écran : il part (%s)" % nav.message_nav)
	await capturer("240_apprenti_parti")
	joueur._d["temps_hors_menus"] = Marchand.PERIODE_STOCK - 0.5
	await attendre(90)
	verifier(visible.call() and "revient" in nav.message_nav, "à l'écran : il revient (%s)" % nav.message_nav)
	nav.queue_free()
	Ecrans.pile.clear()
	if "capture" in OS.get_cmdline_user_args():
		for role in Marchand.RESERVES:
			joueur._d["temps_hors_menus"] = Marchand.PERIODE_STOCK - 200.0
			donjon._d["salle_actuelle"] = salle_de(Marchand.RESERVES[role]["image"])
			Ecrans.menu_navigation(joueur, donjon)
			await capturer("241_" + role)
			Ecrans.pile[-1].queue_free()
			Ecrans.pile.clear()
		Ecrans.menu_marchand(null, m, joueur)
		await capturer("242_boutique")
	print("BILAN stocks : %d échec(s)" % echecs)
	quit(1 if echecs else 0)
