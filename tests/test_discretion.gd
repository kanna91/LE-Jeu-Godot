extends SceneTree
## Discrétion, cachette et passage face aux ennemis, loups des grands espaces (2026-12-28).
##   godot --headless --fixed-fps 60 --path . -s tests/test_discretion.gd      (avec affichage : captures n_*)
var echecs := 0
var nav
var joueur
var donjon


func verifier(ok: bool, quoi: String) -> void:
	if not ok:
		echecs += 1
		print("ÉCHEC : ", quoi)


func capturer(nom: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	for _i in 4:
		await process_frame
	root.get_texture().get_image().save_png("res://tests/captures/n_%s.png" % nom)


## Répond aux écrans jusqu'à ce que le joueur reprenne la main ; ``choix`` : réponse au premier dialogue à 2 choix.
## Renvoie {dialogues, combats, pv (à l'ouverture du premier combat), scene}.
func derouler(choix: int, photo := "") -> Dictionary:
	var r := {"dialogues": [], "combats": 0, "scene": false}
	for _k in 9000:
		await process_frame
		var e = Ecrans.pile[-1]
		if e == nav:
			if not nav.passage_en_cours and not nav._occupe and _k > 5:
				return r
			continue
		var f: String = e.get_script().resource_path.get_file()
		if f == "ecran_dialogue.gd":
			if photo != "":
				await capturer(photo + "_choix")
			r["dialogues"].append(e.choix.duplicate())
			e.fermer(choix if e.choix.size() == 2 else 0)
		elif f == "scene_cachette.gd":
			r["scene"] = true
			if photo != "":
				while is_instance_valid(e) and e.temps < 4.0:
					await process_frame
				await capturer(photo + "_scene")
				photo = ""
			if is_instance_valid(e):
				e.fermer()
		elif f == "menu_combat.gd":
			r["combats"] += 1
			r["premier"] = e.combat.tour_de_combat()
			r["pv"] = joueur.points_de_vie
			if photo != "":
				await capturer(photo + "_combat")
			for x in e.combat.ennemis:
				x.points_de_vie = 0
			e.combat._d["joueur_passe"] = true
			e.combat.maj_liste_ennemis()
			e.fermer()
		else:
			e.fermer()
		await process_frame
	verifier(false, "sans fin")
	return r


## Premier départ, d'un clic sur un passage éclairé.
func a_la_main(sortie: Dictionary) -> Dictionary:
	var lumieres: Array = nav.passages_eclaires().filter(func(q): return q["cle"] == sortie["cle"])
	verifier(lumieres.size() == 1 and nav.passage_sous(lumieres[0]["pos"]) == sortie["cle"], "passage éclairé et cliquable")
	nav._evenement({"type": "clic", "bouton": 1, "pos": lumieres[0]["pos"], "double": false})
	verifier(not nav.vue_cachette.jet.is_empty(), "le clic fait partir")
	var h: Dictionary = nav.vue_cachette.heros()
	verifier(h["furtif"], "il part en marche furtive")
	for d in SallePeinte.DIRECTIONS:
		verifier(SallePeinte.images_heros["furtif"][d].size() == 8 and SallePeinte.images_heros["furtif"][d].all(func(t): return t != null and t.get_size() == Vector2(448, 448)), "marche furtive : " + d)
	var photos := [[1.0, "t2_depart"], [1.8, "t3_issue"]]
	while nav.est_cache() and not nav.vue_cachette.jet.is_empty():
		verifier(nav.options_salle().is_empty(), "rien d'autre à choisir pendant le lancé")
		if not photos.is_empty() and nav.vue_cachette.jet["t"] > photos[0][0]:
			await capturer(photos.pop_front()[1])
		await process_frame
		if Ecrans.pile[-1] != nav:
			break
	return await derouler(0)


func preparer(bruit := 0) -> Dictionary:
	var s: Dictionary = donjon.plan_donjon[1]["1"] if donjon.plan_donjon[1].has("1") else donjon.plan_donjon[1].values()[0]
	for id in donjon.plan_donjon[1]:
		var q: Dictionary = donjon.plan_donjon[1][id]
		if Zones.zone_ennemis(q) == "espace_ouvert" and not q.get("boss", false) and not q.has("evenement") and not Zones.refuge(q) and q["connections"].size() >= 2:
			s = q
			donjon.salle_actuelle = [1, int(id)]
			break
	s["presences"] = [{"id": 5000 + randi() % 999, "genre": "groupe", "etat": "actif", "nombre": 1, "elite": false, "pacifique": false,
		"membres": [Zones.membre("loup")]}]
	s["bruit"] = bruit
	for c in s["connections"]:
		donjon.plan_donjon[1][str(c)]["presences"] = []
		donjon.plan_donjon[1][str(c)]["verrouillee"] = false
	joueur.points_de_vie = joueur.points_de_vie_max
	nav._afficher_salle(-1)
	return s


func _initialize() -> void:
	lancer()


func lancer() -> void:
	seed(23)  # ce tirage montre toutes les issues (rater un passage est rare)
	var racine := Control.new()
	racine.size = Vector2(960, 540)
	root.add_child(racine)
	Ecrans.racine = racine
	await process_frame
	Sauvegarde.reinitialiser_monde()
	joueur = Personnage.nouveau()
	donjon = Donjon.nouveau(joueur)
	# Caractéristique
	joueur._d["points_a_distribuer"] = 4
	for _k in 4:
		joueur.distribuer_points("7")
	verifier(int(joueur._d["discrétion"]) == 4, "4 points de discrétion")
	var tirs := range(500).map(func(_i): return Caracteristiques.tirer_discretion(joueur))
	verifier(tirs.min() == 2 and tirs.max() == 4, "4 points = 2d2 (%d à %d)" % [tirs.min(), tirs.max()])
	verifier(Aventure.texte_discretion(0.65, joueur) == "67 à 69 %", Aventure.texte_discretion(0.65, joueur))
	joueur._d["discrétion"] = 1
	verifier(Caracteristiques.tirer_discretion(joueur) == 0 and Aventure.texte_discretion(0.65, joueur) == "65 %", "1 point : rien")
	joueur._d.erase("discrétion")
	verifier(Caracteristiques.tirer_discretion(joueur) == 0, "ancienne partie sans discrétion")
	Ecrans.menu_navigation(joueur, donjon)
	nav = Ecrans.pile[-1]
	await process_frame
	var s := preparer()
	joueur._d["discrétion"] = 4
	s["presences"][0]["etat"] = "vaincu"
	for _k in 200:
		s["bruit"] = 0
		nav.faire_bruit(10)
		verifier(int(s["bruit"]) >= 6 and int(s["bruit"]) <= 8, "bruit 10 − 2d2 : %d" % s["bruit"])
	nav.faire_bruit(0)
	verifier(int(s["bruit"]) >= 0, "jamais de bruit négatif")
	# Chances : demi-tour, bruit, vue et ouïe
	s = preparer()
	nav._retenir_chemin()
	var voisine := int(s["connections"][0])
	donjon._d["chemin"] = [[1, voisine]]
	var pour := func() -> Array:
		return nav._options_sorties(s).map(func(q): return [nav._est_demi_tour(q), PassageDiscret.chance(nav.raisons_passage(q))])
	nav.options_salle()
	var calme: Array = pour.call()
	s["bruit"] = 100
	var bruyant: Array = pour.call()
	verifier(calme.filter(func(q): return q[0]).size() == 1 and calme.filter(func(q): return q[0])[0][1] == 95, "demi-tour : %s" % [calme])
	for k in calme.size():
		verifier(calme[k][1] - bruyant[k][1] == (5 if calme[k][0] else 20) or bruyant[k][1] == PassageDiscret.MINI, "bruit : %s %s" % [calme[k], bruyant[k]])
	print("Info-bulle : ", nav.options_salle().filter(func(q): return q["cle"].begins_with("vers_")).map(func(q): return [q["libelle"], q["detail"], q["aide"]]))
	print("Chances ici : ", calme, " avec du bruit : ", bruyant)
	await create_timer(1.5).timeout
	await capturer("t1_choix")
	# Se cacher : assez de points pour voir réussites et échecs
	joueur._d["discrétion"] = 0
	var vus := {"cache": 0, "repere": 0, "passe": 0, "rate": 0}
	for essai in 40:
		s = preparer()
		nav.passage_en_cours = true
		nav._accueil()
		var r := await derouler(1, "ennemi" if essai == 0 else "")
		verifier(r["dialogues"][0].size() == 2 and "65 %" in r["dialogues"][0][1], "choix : %s" % [r["dialogues"]])
		verifier(r["scene"], "mise en scène")
		if r["combats"] > 0:
			vus["repere"] += 1
			verifier(r["premier"] == "ennemis", "repéré : l'ennemi commence")
			continue
		vus["cache"] += 1
		var o: Array = nav.options_salle()
		verifier(o.all(func(q): return q["section"] in ["voisine", "ou"]) and o.any(func(q): return q["section"] == "voisine"), "caché : ni fouille ni action")
		verifier(nav.est_cache(), "la vue de la cachette reste")
		if vus["cache"] == 1:
			await capturer("cache")
			await nav.cuisiner()
			verifier("Pas maintenant" in nav.message_nav, "caché : pas de cuisine")
			nav.message_nav = ""
		var ici: Array = donjon.salle_actuelle.duplicate()
		var sortie: Dictionary = o.filter(func(q): return q["section"] == "voisine" and q.has("dest"))[0]
		if vus["cache"] == 1:
			r = await a_la_main(sortie)
		else:
			nav._choisir(sortie)
			while nav.est_cache() and Ecrans.pile[-1] == nav:
				await process_frame
				nav.vue_cachette.passer() if nav.est_cache() else null
			r = await derouler(0)
		if r["combats"] > 0:
			vus["rate"] += 1
			verifier(r["premier"] == "ennemis" and donjon.salle_actuelle == ici, "passage raté : combat, l'ennemi commence, on reste")
			verifier(not nav.est_cache(), "la vue de la cachette est finie")
			verifier(nav.options_salle().any(func(q): return q["section"] == "fouille"), "ennemi vaincu : on fouille de nouveau")
		else:
			vus["passe"] += 1
			verifier(donjon.salle_actuelle != ici and s["presences"].size() == 1, "passé : autre salle, l'ennemi reste")
	print("Vus : ", vus)
	verifier(vus.values().all(func(n): return n >= 2), "toutes les issues vues")
	# Combattre : le héros commence ; attaquer depuis sa cachette aussi
	s = preparer()
	nav.passage_en_cours = true
	nav._accueil()
	var c := await derouler(0)
	verifier(c["combats"] == 1 and c["premier"] == "joueur" and not c["scene"], "combattre : le héros commence")
	# Barre de bruit pleine : on peut encore se cacher, moins facilement
	s = preparer(100)
	nav.passage_en_cours = true
	nav._finir_action("Crac.")
	c = await derouler(1)
	verifier("25 %" in c["dialogues"][0][1], "bruit : %s" % [c["dialogues"]])
	# L'ennemi qui commence frappe vraiment, et le combat continue
	var g := Zones.membre("loup")
	var touches := 0
	for _k in 12:
		joueur.points_de_vie = joueur.points_de_vie_max
		var combat := Combat.nouveau(joueur, null, Aventure.ennemis_de(donjon, {"id": 1, "genre": "groupe", "etat": "actif", "nombre": 1, "membres": [g]}), donjon)
		combat._d["initiative_ennemis"] = true
		combat.mener_combat()
		for _i in 400:
			await process_frame
			if Ecrans.pile[-1].get_script().resource_path.ends_with("menu_combat.gd"):
				break
		if joueur.points_de_vie < joueur.points_de_vie_max:
			touches += 1
		if _k == 0:
			for _i in 12:
				await process_frame
			await capturer("initiative")
		for x in combat.ennemis:
			x.points_de_vie = 0
		combat._d["joueur_passe"] = true
		combat.maj_liste_ennemis()
		Ecrans.pile[-1].fermer()
		for _i in 10:
			await process_frame
	verifier(touches >= 5, "l'ennemi frappe avant le héros (%d fois sur 12)" % touches)
	# Loups des grands espaces
	var n := {"loup": 0, "gobelin": 0, "squelette": 0}
	for _k in 4000:
		var p := Aventure.nouveau_groupe(donjon, Aventure.meta(donjon, 1), 1, "espace_ouvert")
		var sc: String = Aventure.membres(p)[0]["sous_classe"]
		n["loup" if sc == "loup" else ("squelette" if "squelette" in sc else "gobelin")] += 1
	print("Grands espaces : ", n)
	verifier(n["loup"] > 1.5 * n["gobelin"], "plus de loups que de gobelins")
	for image in ["grande1", "bloc_jardin_verger_clos"]:
		verifier(Zones.zone_ennemis({"salle_peinte": {"image": image}}) == "espace_ouvert", image)
	for image in ["couloir_livre01", "salle1"]:
		verifier(Zones.zone_ennemis({"salle_peinte": {"image": image}}) == "", image)
	verifier(Zones.zone_ennemis({"salle_peinte": {"image": "crypte3"}}) == "crypte", "crypte")
	for image in ["prison4", "couloir_prison1"]:
		verifier(Zones.zone_ennemis({"salle_peinte": {"image": image}}) == "prison", image)
	Ecrans.ouvrir(load("res://scripts/ecrans/menu_caracteristique.gd").new().preparer(joueur))
	joueur._d["points_a_distribuer"] = 2
	await capturer("carac")
	print("BILAN discrétion : %d échec(s)" % echecs)
	quit(1 if echecs else 0)
