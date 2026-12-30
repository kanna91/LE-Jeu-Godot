extends SceneTree
## Flèches de déplacement et boutiques des apprentis (2026-12-28). « BILAN flèches et boutiques : 0 échec(s) ».
##   godot --headless --path . -s tests/test_fleches_boutiques.gd

var echecs := 0


func _initialize() -> void:
	lancer()


func verifier(ok: bool, texte: String) -> void:
	if not ok:
		echecs += 1
		print("ÉCHEC ", texte)


func attendre(n: int) -> void:
	for _i in n:
		await process_frame


func lancer() -> void:
	var racine := Control.new()
	racine.size = Vector2(960, 540)
	root.add_child(racine)
	Ecrans.racine = racine
	var salles := 0
	var sorties := 0
	var deplacees := 0
	for graine in 3:
		seed(40 + graine)
		Sauvegarde.reinitialiser_monde()
		var joueur := Personnage.nouveau()
		var donjon := Donjon.nouveau(joueur)
		Ecrans.pile.clear()
		Ecrans.menu_navigation(joueur, donjon)
		var nav = Ecrans.pile[-1]
		await attendre(3)
		for niveau in donjon.plan_donjon:
			Aventure.preparer_etage(donjon, int(niveau))
			for id in donjon.plan_donjon[niveau]:
				donjon.salle_actuelle = [int(niveau), int(id)]
				nav._afficher_salle(-1)
				salles += 1
				var options: Array = nav.options_salle()
				var voisines := options.filter(func(o): return o["section"] == "voisine")
				var fleches := {}
				for o in voisines:
					sorties += 1
					verifier(o.has("fleche") and not fleches.has(o["fleche"]), "niveau %s salle %s : %s sans flèche à elle" % [niveau, id, o["libelle"]])
					fleches[o.get("fleche", "")] = true
					# La flèche est celle de la carte
					var carte: String = {"t": "haut", "g": "gauche", "d": "droite", "r": "bas"}.get(nav._lettre_vers(String(o.get("dest", ""))), "")
					if carte != "":
						verifier(carte == o.get("fleche", ""), "niveau %s salle %s : flèche %s, carte %s" % [niveau, id, o.get("fleche", ""), carte])
				var dirs: Array = nav.salle_peinte.directions_sorties()
				for o in voisines:
					if o["cle"].begins_with("sortie_") and nav.NOMS_SORTIES.get(dirs[int(o["cle"].trim_prefix("sortie_"))], "") != o["libelle"]:
						deplacees += 1
				var attendues := {}
				for c in donjon.plan_donjon[niveau][id]["connections"]:
					attendues[str(c)] = true
				for o in voisines:
					attendues.erase(String(o.get("dest", "")))
				verifier(attendues.is_empty(), "niveau %s salle %s : voisines sans flèche %s" % [niveau, id, attendues.keys()])
		nav.queue_free()
		await attendre(2)
	print("%d salles, %d sorties, dont %d avec une autre flèche que le côté peint (deux sorties du même côté, porte du fond)" % [salles, sorties, deplacees])
	# Boutiques
	seed(9)
	var j := Personnage.nouveau()
	j.piece_or = 100000
	var voulu := {"apprenti_alchimiste": 5, "apprenti_forgeron": 5, "assistante": 4}
	for role in voulu:
		var p := {"role": role}
		var b := Marchand.boutique(p, j)
		var stock: Array = b.inventaire
		verifier(stock.size() == voulu[role] and Marchand.boutique(p, j) == b, "%s : %d articles" % [role, stock.size()])
		var recettes := stock.filter(func(o): return U.ga(o, "sorte", "") == "recette")
		verifier(recettes.size() == 1 and AmeliorationsArmes.lire_recette(recettes[0]._d["recette"])[0] == Marchand.APPRENTIS[role]["artisan"], role + " : une recette de son maître")
		match role:
			"apprenti_alchimiste":
				verifier(stock.filter(func(o): return o.est_consommable()).size() == 4, "4 potions")
			"apprenti_forgeron":
				verifier(stock.filter(func(o): return o.est_arme()).size() == 2 and stock.filter(func(o): return o.est_armure()).size() == 2, "2 armes, 2 armures")
			"assistante":
				verifier(stock.filter(func(o): return U.ga(o, "type_armure", "") == "anneau").size() == 2 and stock.filter(func(o): return U.ga(o, "type_armure", "") == "amulette").size() == 1, "2 anneaux, 1 amulette")
		var ecran = load("res://scripts/ecrans/menu_marchand.gd").new()
		ecran.marchand = b
		ecran.joueur = j
		var or_avant: int = j.piece_or
		var prix := Marchand.prix_achat(recettes[0], j)
		var message: Array = ecran.transaction(recettes[0])
		verifier(AmeliorationsArmes.connait(j, recettes[0]._d["recette"]) and j.piece_or == or_avant - prix and not recettes[0] in j.inventaire, "%s : recette apprise (%s)" % [role, message[0]])
		# Il n'achète que ce qu'il connaît, et la camelote (2026-12-28)
		j.inventaire.clear()
		for o in [GenerationObjets.generer_objet("arme"), GenerationObjets.generer_objet("amulette"), Consommable.creer_potion("pv", 1), ObjetsDivers.depuis_catalogue("Papier déchiré")]:
			j.inventaire.append(o)
		ecran.onglet = "Vendre"
		verifier(ecran.source_onglet().size() == 2, "%s : %d objets rachetés sur 4" % [role, ecran.source_onglet().size()])
		ecran.free()
		# Gardée dans la sauvegarde
		var table := {}
		var objets := {}
		verifier(Sauvegarde._encoder(p, table, objets)["boutique"].has("__ref"), role + " : boutique sauvegardée")
	# Commis de cuisine et marchand de la carte (2026-12-28) : ingrédients de quelques plats, marmite, de quoi faire du feu
	var pc := {"role": "cuisine"}
	var commis := Marchand.boutique(pc, j)
	var itinerant := Marchand.nouveau()
	itinerant.generer_inventaire()
	var ancien := Marchand.nouveau()
	ancien._d["inventaire"] = []
	ancien.ajouter_cuisine(j)
	ancien.ajouter_cuisine(j)
	for m in [commis, itinerant, ancien]:
		var noms: Array = m.inventaire.map(func(o): return String(o.nom))
		verifier(noms.count("Marmite") == 1 and "Silex" in noms and "Amadou" in noms and "Morceau de bois" in noms and "Seau en bois" in noms, "%s : marmite et feu (%s)" % [m.nom, noms])
		var acheteur := Personnage.nouveau()
		acheteur.inventaire = m.inventaire.duplicate()
		var faisables := Cuisine.donnees()["recettes"].filter(func(r): return not Cuisine.ingredients_pour(acheteur, r).is_empty()).size() as int
		verifier(faisables >= Marchand.PLATS_VENDUS, "%s : de quoi faire %d plats" % [m.nom, faisables])
		var or_avant: int = j.piece_or
		var o = m.inventaire[noms.find("Marmite")]
		j.inventaire.clear()
		verifier(m.acheter(o, j) and o in j.inventaire and j.piece_or < or_avant, m.nom + " : achat")
		verifier(m.vendre(o, j) and not o in j.inventaire, m.nom + " : vente")
	var menu = load("res://scripts/ecrans/menu_marchand.gd").new()
	menu.marchand = commis
	menu.joueur = j
	menu.onglet = "Vendre"
	j.inventaire.clear()
	for o in [GenerationObjets.generer_objet("arme"), ObjetsDivers.depuis_catalogue("Carotte"), ObjetsDivers.depuis_catalogue("Pomme"), ObjetsDivers.depuis_catalogue("Papier déchiré")]:
		j.inventaire.append(o)
	verifier(menu.source_onglet().size() == 3 and menu.categories_boutique().size() == 5, "le commis achète nourriture, ingrédients et camelote")
	menu.free()
	print("BILAN flèches et boutiques : %d échec(s)" % echecs)
	quit(1 if echecs else 0)
