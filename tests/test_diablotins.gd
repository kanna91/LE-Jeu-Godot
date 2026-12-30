extends SceneTree
## Diablotins (2026-12-29) : jamais deux dans une salle ; ce qu'ils disent se marque sur la carte, mensonges compris. Aucune salle peinte
## n'est la copie d'une autre, sauf PlanSalles.DOUBLONS (jamais tirées).   Avec affichage : captures diab_*.
var echecs := 0


func verifier(ok: bool, quoi: String) -> void:
	if not ok:
		echecs += 1
		print("ÉCHEC : ", quoi)


func paisibles(salle: Dictionary) -> int:
	return salle.get("presences", []).filter(func(p): return p.get("sous", "") in Aventure.PAISIBLES and p.get("etat", "actif") == "actif").size()


func capturer(nom: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	for _i in 5:
		await process_frame
	root.get_texture().get_image().save_png("res://tests/captures/%s.png" % nom)


func _initialize() -> void:
	lancer()


func lancer() -> void:
	# Images en double
	var vues := {}
	var doubles := {}
	for image in SallePeinte.salles_disponibles():
		var fichier: String = "res://" + String(SallePeinte.lire_salle(image)["fond"]).trim_prefix("res://") if SallePeinte.lire_salle(image).get("fond") is String else ""
		if fichier == "" or not FileAccess.file_exists(fichier):
			fichier = "res://images/salles_peintes/%s/fond.jpeg" % image
		var m := FileAccess.get_md5(fichier)
		if m != "" and vues.has(m):
			doubles[[vues[m], image]] = true
		vues[m] = image
	print("Copies : ", doubles.keys(), " sur ", vues.size())
	verifier(doubles.keys().all(func(d): return PlanSalles.DOUBLONS.has(d[0]) or PlanSalles.DOUBLONS.has(d[1])), "image en double : %s" % [doubles.keys()])
	verifier(vues.size() > 100, "images lues")
	var racine := Control.new()
	racine.size = Vector2(960, 540)
	root.add_child(racine)
	Ecrans.racine = racine
	var donjon
	var genres := {}
	for k in 8:
		seed(100 + k)
		Sauvegarde.reinitialiser_monde()
		donjon = Donjon.nouveau(Personnage.nouveau())
		PlanSalles.attribuer(donjon, 1)
		Aventure.preparer_etage(donjon, 1)
		var salles: Dictionary = donjon.plan_donjon[1]
		var total := 0
		for i in salles:
			total += paisibles(salles[i])
			verifier(paisibles(salles[i]) <= 1, "%d : %d personnages paisibles salle %s" % [k, paisibles(salles[i]), i])
			verifier(paisibles(salles[i]) == 0 or salles[i]["presences"].all(func(p): return not p["genre"] in Aventure.ENNEMIS_ECARTES or p.get("etat") != "actif"), "%d : ennemi chez un diablotin" % k)
			verifier(not PlanSalles.DOUBLONS.has(salles[i]["salle_peinte"]["image"]), "copie tirée")
		verifier(total == 4, "%d : 3 diablotins et 1 succube (%d)" % [k, total])
		if k == 1:  # ancienne partie : 7 diablotins, dont 2 qui ont parlé
			var ajoutes := []
			for i in Aventure.salles_pour_ennemis(donjon, 1).slice(0, 4):
				ajoutes.append({"id": 9000 + ajoutes.size(), "genre": "pnj", "sous": "diablotin", "etat": "utilise" if ajoutes.size() < 2 else "actif"})
				salles[i]["presences"].append(ajoutes[-1])
			Aventure.garder_diablotins(donjon, 1)
			verifier(salles.keys().reduce(func(a, i): return a + paisibles(salles[i]), 0) == 2, "ancienne partie : 1 diablotin restant et la succube")
		# Tout ce qu'ils peuvent dire de l'étage
		for _k in 30:
			if Rencontres.infos_diablotin(donjon, "etage").is_empty() and Rencontres.mensonges_diablotin(donjon).is_empty():
				break
			var info := Rencontres.repondre(donjon, "etage")
			if info.size() > 3 and info[3][1] != "":
				genres[info[3][0]] = true
				verifier(info[3] in Rencontres.marques(donjon, 1), "%s marqué" % [info[3]])
				verifier(Rencontres.direction(donjon, info[3][1]) in info[1], "la marque et le texte disent la même chose : %s %s" % [info[3], info[1]])
				verifier(Carte.etats_salles(donjon).has(info[3][1]), "la salle marquée se voit sur la carte")
				verifier(str(info[0]).begins_with("mensonge/") != Rencontres._marque_vraie(salles[info[3][1]], info[3][0]), "vrai ou faux : %s" % [info])
				verifier(not str(info[0]).begins_with("mensonge/") or not salles[info[3][1]].get("visitee", false), "mensonge vers une salle inconnue")
		if k == 0:
			Ecrans.menu_navigation(donjon.personnage, donjon)
			await capturer("diab_mini")
			Ecrans.carte_complete(donjon)
			await capturer("diab_carte")
			while Ecrans.pile.size() > 0 and Ecrans.pile[-1].get_script().resource_path.ends_with("carte_complete.gd"):
				Ecrans.pile[-1].fermer()
				await process_frame
		# En arrivant sur place : la marque fausse s'efface, la vraie reste
		for q in Rencontres.marques(donjon, 1).duplicate():
			var vraie := Rencontres._marque_vraie(salles[q[1]], q[0])
			donjon.salle_actuelle = [1, int(q[1])]
			verifier((q in Rencontres.marques(donjon, 1)) == vraie, "sur place : %s" % [q])
	print("Marques vues : ", genres.keys())
	verifier(genres.size() >= 7, "genres de marques")
	# Ancienne partie : deux diablotins ensemble se séparent
	var s: Dictionary = donjon.plan_donjon[1]
	var a: String = s.keys().filter(func(i): return paisibles(s[i]) == 1 and i != str(donjon.salle_actuelle[1]))[0]
	s[a]["presences"].append({"id": 9999, "genre": "pnj", "sous": "diablotin", "etat": "actif"})
	Aventure.separer_paisibles(donjon, 1)
	verifier(s.values().all(func(q): return paisibles(q) <= 1) and s.values().any(func(q): return q["presences"].any(func(p): return p.get("id") == 9999)), "ancienne partie séparée")
	print("BILAN diablotins : %d échec(s)" % echecs)
	quit(1 if echecs else 0)
