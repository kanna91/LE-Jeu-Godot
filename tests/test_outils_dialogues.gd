extends SceneTree
## Demandes du 2026-12-29 : catégorie « Outils », boutique qui ferme le dialogue, gobelin blessé sans potion, prisonniers à quête seulement,
## endurance à +10 PV (parties en cours comprises : -- <sauvegarde>...).   Avec affichage : capture outils_inventaire.
var echecs := 0


func verifier(ok: bool, quoi: String) -> void:
	if not ok:
		echecs += 1
		print("ÉCHEC : ", quoi)


func _initialize() -> void:
	lancer()


func lancer() -> void:
	seed(4)
	var racine := Control.new()
	racine.size = Vector2(960, 540)
	root.add_child(racine)
	Ecrans.racine = racine
	await process_frame
	Sauvegarde.reinitialiser_monde()
	var j := Personnage.nouveau()
	var donjon := Donjon.nouveau(j)
	var MI = load("res://scripts/ecrans/menu_inventaire.gd")
	# Outils
	for n in ObjetsDivers.OUTILS:
		verifier(n == "Brandon allumé" or ObjetsDivers.depuis_catalogue(n) != null, "outil inconnu : " + n)
	j.inventaire.clear()
	for n in ["Marmite", "Silex", "Amadou", "Morceau de bois", "Seau en bois", "Page de livre de cuisine", "Cristal d'âme mineure", "Codex du Premier Mage",
			"Bouton de cuivre", "Pomme", "Carotte"]:
		j.recevoir_objet(ObjetsDivers.depuis_catalogue(n))
	j._d["cles"] = 2
	verifier(MI.objets_de_categorie(j, "Outils").size() == 8 and MI.objets_de_categorie(j, "Divers").size() == 1, "outils et divers séparés")
	for role in Marchand.APPRENTIS:
		var e = load("res://scripts/ecrans/menu_marchand.gd").new().preparer(Marchand.boutique({"role": role}, j), j)
		e.onglet = "Vendre"
		verifier(j.inventaire[0] in e.source_onglet() and e.categories_boutique().count("Outils") == 1, "%s achète les outils" % role)
		e.free()
	if DisplayServer.get_name() != "headless":
		MI.categorie_active = "Outils"
		Ecrans.ouvrir(Ecrans._ecran("menu_inventaire").preparer(j))
		for _i in 30:
			await process_frame
		root.get_texture().get_image().save_png("res://tests/captures/outils_inventaire.png")
		Ecrans.pile[-1].fermer()
		await process_frame
		MI.categorie_active = "Tout"
	# Quitter la boutique quitte le dialogue
	for role in Marchand.APPRENTIS:
		var fini := [false]
		var parler := func():
			await Rencontres.commis(donjon, {"role": role})
			fini[0] = true
		parler.call()
		await process_frame
		Ecrans.pile[-1].fermer(0)
		await process_frame
		await process_frame
		verifier(Ecrans.pile[-1].get_script().resource_path.ends_with("menu_marchand.gd"), "%s : boutique ouverte" % role)
		Ecrans.pile[-1].fermer()
		for _i in 3:
			await process_frame
		verifier(fini[0] and Ecrans.pile.is_empty(), "%s : le dialogue est fermé aussi" % role)
	# Gobelin blessé
	for avec in [false, true]:
		var p := {"id": 3, "genre": "pnj", "sous": "gobelin_blesse", "etat": "actif"}
		var potion := Consommable.creer_potion("pv", 1)
		if avec:
			j.inventaire.append(potion)
		var parler := func(): await Rencontres.gobelin_blesse(donjon, p)
		parler.call()
		await process_frame
		var boutons: Array = Ecrans.pile[-1].choix
		verifier(boutons.any(func(b): return "soigner" in b) == avec and boutons.size() == (3 if avec else 2), "gobelin blessé : %s" % [boutons])
		Ecrans.pile[-1].fermer(0)
		for _i in 3:
			await process_frame
		verifier(p["etat"] == "utilise" and p["genre"] == "pnj" and not potion in j.inventaire, "soigné ou épargné, jamais achevé")
	# Prisonniers
	var quetes := 0
	for e in donjon.plan_donjon:
		PlanSalles.attribuer(donjon, int(e))
		Aventure.preparer_etage(donjon, int(e))
		for s in donjon.plan_donjon[e].values():
			for p in s.get("presences", []):
				if p.get("sous") == "prisonnier_cellule":
					verifier(p.has("quete"), "prisonnier sans quête")
					quetes += 1
	verifier(quetes == 3, "%d prisonniers à quête" % quetes)
	# Endurance
	var h := Personnage.nouveau()
	h.calculer_stats()
	var avant := int(h.points_de_vie_max)
	h.endurance += 4
	h.calculer_stats()
	verifier(int(h.points_de_vie_max) == avant + 20, "4 points d'endurance : +%d PV" % (int(h.points_de_vie_max) - avant))
	for nom in OS.get_cmdline_user_args():
		var r := Sauvegarde.charger(nom)
		print("%s : endurance %s, %s / %s PV, %s PV par tranche" % [nom, r[0].endurance, r[0].points_de_vie, r[0].points_de_vie_max, r[0].bonus_pv_par_endurance])
	print("BILAN outils et dialogues : %d échec(s)" % echecs)
	quit(1 if echecs else 0)
