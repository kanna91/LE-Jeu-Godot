extends SceneTree
## Fenêtre d'options de la salle (2026-12-27) : plus de marche, aucun ennemi en vue, actions immédiates. Chaque part joue
## une tranche des salles de l'étage 1 (et des niveaux à part) : lieux à fouiller (réussite = butin et lieu vide, échec et
## échec critique = rien, bruit de chacun), sorties qui mènent à la bonne salle, personnages, barre de bruit pleine =
## combat (jamais dans un refuge). La part 0 vérifie aussi les chances. « BILAN options : 0 échec(s) ».
##   godot --headless --fixed-fps 60 --path . -s tests/test_options_salle.gd -- <part> <parts>

var racine: Control
var echecs := 0
var controles := 0
var comptes := {"fouilles": 0, "reussite": 0, "reussite_bruyante": 0, "echec": 0, "echec_bruyant": 0, "personnages": 0, "sorties": 0, "combats": 0, "refuges": 0, "clics": 0, "cachees": 0, "morts": 0}
var nav
var donjon
var joueur


func _initialize() -> void:
	racine = Control.new()
	racine.size = Vector2(960, 540)
	root.add_child(racine)
	Ecrans.racine = racine
	lancer()


func attendre(n: int) -> void:
	for _i in n:
		await process_frame


func verifier(ok: bool, nom: String) -> void:
	controles += 1
	if not ok:
		echecs += 1
		print("ÉCHEC ", nom)


func ouvrir(niveau: int, id: String) -> void:
	if is_instance_valid(nav):
		nav.queue_free()
	Statistiques.mort = false
	joueur._d["points_de_vie_max"] = 100000
	joueur._d["points_de_vie"] = 100000
	donjon.salle_actuelle = [niveau, int(id)]
	nav = Ecrans._ecran("menu_navigation").preparer(joueur, donjon)
	racine.add_child(nav)
	await attendre(2)


func options(section: String) -> Array:
	return nav.options_salle().filter(func(o): return o["section"] == section)


## Clique sur l'option, comme le joueur (l'écran traite l'événement : ``_traiter``), et attend que le joueur reprenne la main ; faux si ce n'est pas fait en 60 s de jeu.
func choisir(o: Dictionary) -> bool:
	var liste: Array = nav.options_salle()
	var rects: Array = nav.rects_options(liste)
	for i in liste.size():
		if liste[i]["cle"] == o["cle"]:
			nav._traiter([{"type": "clic", "bouton": 1, "pos": rects[i].get_center()}])
			break
	for _k in 3600:
		if Statistiques.mort or nav._ferme:
			comptes["morts"] += 1
			return true
		if not nav.passage_en_cours and not nav._occupe:
			return true
		await process_frame
	return false


func lancer() -> void:
	var args := OS.get_cmdline_user_args()
	var part := int(args[0]) if args.size() > 0 else 0
	var parts := int(args[1]) if args.size() > 1 else 1
	seed(7)
	Sauvegarde.reinitialiser_monde()
	Statistiques.mort = false
	Ecrans.auto = true
	joueur = Personnage.nouveau()
	donjon = Donjon.nouveau(joueur)
	if part == 0:
		var n := {}
		for k in Fouille.CHANCES_LIEU:
			n[k] = 0
			var bruits := range(3000).map(func(_i): return Fouille.bruit_lieu(k))
			verifier([bruits.min(), bruits.max()] == Fouille.BRUIT_LIEU[k], "bruit de %s : %d à %d" % [k, bruits.min(), bruits.max()])
		for _k in 20000:
			n[Fouille.tirer_issue()] += 1
		for k in n:
			verifier(absf(n[k] / 200.0 - Fouille.CHANCES_LIEU[k]) < 1.5, "chance de %s : %.1f %%" % [k, n[k] / 200.0])
		for meuble in Fouille.MEUBLES:
			verifier(Fouille.tables_meubles().has(meuble), "table de butin de %s" % meuble)
		# Plus d'endroits et de butin (demande de l'utilisateur, 2026-12-28) : 3 lieux au moins, 1 ou 2 trouvailles (3 : 5 %), 5 % de potion aux livres
		Fouille.lieux("salle1")
		for image in Fouille._lieux:
			verifier(image == "_charge" or Fouille.lieux(image).size() >= 3, "%s : moins de 3 endroits à fouiller" % image)
		var essai := Personnage.nouveau()
		var potions := 0
		for _k in 4000:
			var m := Fouille.butin_certain("bibliotheque", essai, 1)
			potions += int("otion" in m.get_slice("Vous apprenez", 0))
			verifier("Vous " in m, "rien trouvé : " + m)
		verifier(absf(potions / 40.0 - 5.0) < 1.5, "potion dans une bibliothèque : %.1f %%" % (potions / 40.0))
	var toutes := []
	for niveau in donjon.plan_donjon:
		PlanSalles.attribuer(donjon, int(niveau))
		Aventure.preparer_etage(donjon, int(niveau))
		for id in donjon.plan_donjon[niveau]:
			var s: Dictionary = donjon.plan_donjon[niveau][id]
			s["verrouillee"] = false
			s.erase("evenement")
			# Les ennemis déjà présents ont leur propre test (test_ennemis_fuite.gd) : ici, seulement ceux du bruit
			s["presences"] = s.get("presences", []).filter(func(p): return not p["genre"] in Aventure.ENNEMIS_ECARTES + ["geolier"])
			toutes.append([int(niveau), id])
	for n in toutes.size():
		if n % parts == part:
			await jouer(toutes[n][0], toutes[n][1])
	print("BILAN options : %d échec(s) sur %d contrôles (part %d/%d) ; %s" % [echecs, controles, part + 1, parts, comptes])
	quit()


func jouer(niveau: int, id: String) -> void:
	var salles: Dictionary = donjon.plan_donjon[niveau]
	var salle: Dictionary = salles[id]
	await ouvrir(niveau, id)
	var image := String(salle["salle_peinte"].get("image", ""))
	var refuge := Zones.refuge(salle)
	verifier(nav.salle_peinte.presences.entites.all(func(e): return not Aventure.est_rodeur(e["p"])), "%s : ennemi en vue" % image)
	verifier(int(salle.get("bruit", 0)) == 0, "%s : bruit au départ" % image)
	var rects: Array = nav.rects_options(nav.options_salle())
	verifier(nav._rect_fenetre(nav.options_salle()).end.y <= nav.FENETRE.end.y + 1.0 and rects[0].size.y >= 15.0, "%s : fenêtre trop pleine (%d options)" % [image, rects.size()])
	var avant: Vector2 = nav.salle_peinte.heros.position
	# Fouiller chaque lieu jusqu'à le vider ; le bruit est remis à zéro avant chaque essai
	verifier(not options("fouille").is_empty(), "%s : aucun lieu à fouiller" % image)
	for o in options("fouille"):
		var cadre := Rect2(Vector2.ZERO, nav.salle_peinte.fond.get_size())
		verifier(cadre.has_point(o["point"]), "%s : %s hors de l'image" % [image, o["libelle"]])
		for _essai in 60:
			salle["bruit"] = 0
			var fin := await choisir(o)
			verifier(fin, "%s : %s sans fin" % [image, o["libelle"]])
			var message: String = nav.message_nav
			var issue := "echec_bruyant" if "vacarme" in message else ("echec" if "sans rien trouver" in message else \
				("reussite_bruyante" if "fait du bruit" in message else "reussite"))
			comptes["fouilles"] += 1
			comptes[issue] += 1
			verifier(message != "" and (Fouille.reussie(issue) != ("chercher encore" in message)), "%s : message « %s »" % [image, message])
			verifier((int(salle["bruit"]) == 0 if refuge else int(salle["bruit"]) >= Fouille.BRUIT_LIEU[issue][0] and int(salle["bruit"]) <= Fouille.BRUIT_LIEU[issue][1]), "%s : bruit %d (%s)" % [image, salle["bruit"], issue])
			verifier(issue == "reussite" or not refuge, "%s : échec dans un refuge" % image)
			var apres: Dictionary = options("fouille").filter(func(q): return q["cle"] == o["cle"])[0]
			verifier(apres["actif"] != Fouille.reussie(issue), "%s : %s %s après %s" % [image, o["libelle"], "actif" if apres["actif"] else "vide", issue])
			if not apres["actif"]:
				break
	verifier(nav.salle_peinte.presences.entites.all(func(e): return e["p"].get("sous") != "cachette"), "%s : cachette non trouvée" % image)
	verifier(nav.salle_peinte.heros.position == avant, "%s : le héros a bougé" % image)
	await ouvrir(niveau, id)
	verifier(options("fouille").all(func(o): return not o["actif"]), "%s : lieux de nouveau pleins au retour" % image)
	# Barre pleine : combat (pas dans un refuge), barre vidée
	salle["bruit"] = 0
	var combats: int = Auto.journal_combats.size()
	nav.passage_en_cours = true
	nav.faire_bruit(Fouille.BRUIT_MAX - 1)
	await nav._finir_action("presque")
	verifier(Auto.journal_combats.size() == combats and nav.message_nav == "presque", "%s : combat avant que la barre soit pleine" % image)
	nav.passage_en_cours = true
	nav.faire_bruit(1)
	await nav._finir_action("plein")
	if refuge:
		comptes["refuges"] += 1
		verifier(Auto.journal_combats.size() == combats and int(salle.get("bruit", 0)) == 0, "%s : combat dans un refuge" % image)
	else:
		comptes["combats"] += 1
		var cache: bool = "Vous êtes caché" in nav.message_nav  # depuis le 2026-12-28 : on peut se cacher
		verifier(Auto.journal_combats.size() == combats + (0 if cache else 1), "%s : barre pleine sans combat" % image)
		if cache:
			verifier(options("fouille").is_empty() and nav.est_cache() and not options("voisine").is_empty(), "%s : caché, seulement sortir" % image)
		verifier(cache or Statistiques.mort or int(salle["bruit"]) >= Fouille.BRUIT_COMBAT[0] and int(salle["bruit"]) <= Fouille.BRUIT_COMBAT[1], "%s : bruit %d après le combat" % [image, salle["bruit"]])
		verifier(cache or Statistiques.mort or "Victoire" in nav.message_nav or "fuir" in nav.message_nav or "fuyez" in nav.message_nav, "%s : « %s »" % [image, nav.message_nav])
	# Mort ou fuite : l'ennemi garde la salle (2026-12-27) ; on l'écarte pour la suite du test
	var garde: bool = Statistiques.mort or "Vous êtes caché" in nav.message_nav or "fuyez" in nav.message_nav or "fuir" in nav.message_nav
	if garde:
		salle["presences"] = salle.get("presences", []).filter(func(q): return not Aventure.est_rodeur(q))
	await ouvrir(niveau, id)
	verifier(nav.salle_peinte.presences.entites.all(func(e): return not Aventure.est_rodeur(e["p"])), "%s : ennemi en vue après le combat" % image)
	# Personnages et choses de la salle (réponses au hasard)
	for o in options("ici"):
		if o["cle"].begins_with("presence_"):
			await ouvrir(niveau, id)
			var ici := options("ici").filter(func(q): return q["cle"] == o["cle"])
			if ici.is_empty():
				continue
			comptes["personnages"] += 1
			verifier(await choisir(ici[0]), "%s : %s sans fin" % [image, o["libelle"]])
	# Chaque salle voisine
	var voisines := {}
	for c in salle["connections"]:
		voisines[str(c)] = true
	await ouvrir(niveau, id)
	for cle in options("voisine").map(func(q): return q["cle"]):
		await ouvrir(niveau, id)
		var q: Dictionary = options("voisine").filter(func(x): return x["cle"] == cle)[0]
		comptes["sorties"] += 1
		verifier(await choisir(q), "%s : %s sans fin" % [image, q["libelle"]])
		var ici := str(donjon.salle_actuelle[1])
		if int(donjon.salle_actuelle[0]) == niveau:
			verifier(q["detail"].begins_with("salle %s ·" % ici) and voisines.has(ici), "%s : %s mène à la salle %s (%s)" % [image, q["libelle"], ici, q["detail"]])
			voisines.erase(ici)
		else:
			verifier(salle.has("passage_niveau"), "%s : autre niveau sans passage" % image)
	verifier(voisines.is_empty(), "%s : voisines jamais proposées %s" % [image, voisines.keys()])
	# Chaque sortie cliquée dans l'image, en un point que l'interface ne cache pas
	await ouvrir(niveau, id)
	for z in nav.sorties_cliquables(nav.options_salle()):
		await ouvrir(niveau, id)
		var liste: Array = nav.options_salle()
		var visibles := []
		for x in range(int(z["rect"].position.x) + 2, int(z["rect"].end.x), 6):
			for y in range(int(z["rect"].position.y) + 2, int(z["rect"].end.y), 6):
				if nav.sortie_sous(Vector2(x, y), liste).get("sortie", -1) == z["sortie"]:
					visibles.append(Vector2(x, y))
		verifier(visibles.size() >= 6, "%s : sortie %d impossible à cliquer" % [image, z["sortie"]])
		if z["bouton"]:
			comptes["cachees"] += 1
		if visibles.is_empty():
			continue
		comptes["clics"] += 1
		nav._traiter([{"type": "clic", "bouton": 1, "pos": visibles[visibles.size() / 2]}])
		for _k in 600:
			await process_frame
			if not nav.passage_en_cours and not nav._occupe:
				break
		var attendu: String = liste[z["option"]]["detail"]
		verifier(attendu.begins_with("salle %s ·" % donjon.salle_actuelle[1]) or int(donjon.salle_actuelle[0]) != niveau,
			"%s : clic sur la sortie %d (%s) mène à %s" % [image, z["sortie"], attendu, donjon.salle_actuelle])
