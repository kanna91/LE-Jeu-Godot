extends SceneTree
## Règles de la fouille (Fouille) : tirage des objets d'une salle, résultats et leurs effets.
## godot --headless --path godot -s tests/test_fouille.gd

var echecs := 0


func verifier(condition: bool, cas: String) -> void:
	if not condition:
		echecs += 1
		print("ÉCHEC ", cas)


func _initialize() -> void:
	seed(7)
	Sauvegarde.reinitialiser_monde()
	_tirage()
	_resultats()
	await _geste()
	print("BILAN fouille : %d échec(s)" % echecs)
	quit(1 if echecs else 0)


## Geste de fouille (2026-12-30) : images, héros placé sur le sol devant chaque lieu de chaque salle, geste joué puis abrégé.
func _geste() -> void:
	for genre in ["debout", "accroupi"]:
		verifier(SallePeinte.charger_fouille(genre), "images de la fouille " + genre)
		for d in SallePeinte.DIRECTIONS:
			var liste: Array = SallePeinte.images_heros["fouille_" + genre][d]
			verifier(liste.size() == SallePeinte.IMAGES_FOUILLE[genre] and liste.all(func(t): return t != null and t.get_size() == Vector2(448, 448)), "fouille %s : %s" % [genre, d])
	verifier(SallePeinte.image_geste("accroupi", 0.0) == 0 and SallePeinte.image_geste("accroupi", 99.0) == 22, "accroupi : il finit debout")
	verifier(Fouille.geste({"meuble": "tapis", "nom": "sous le tapis"}) == "accroupi" and Fouille.geste({"meuble": "bibliotheque", "nom": "la bibliothèque"}) == "debout", "debout ou accroupi")
	var salle := SallePeinte.new()
	root.add_child(salle)
	salle.set_process(false)
	await process_frame
	var loin := 0
	for image in SallePeinte.salles_disponibles():
		salle.charger(image)
		for l in Fouille.lieux(image):
			var point := Vector2(l["x"], l["y"]) * Vector2(salle.fond.get_size())
			var place := salle.place_devant(point)
			verifier(salle.libre(place) and salle._sortie_sous(place) < 0, "%s : place devant %s" % [image, l["nom"]])
			if Fouille.geste(l) == "debout" and place.distance_to(point) > 260.0:
				loin += 1
				print("loin : %s, %s, %d pixels" % [image, l["nom"], place.distance_to(point)])
	print("lieux debout loin du sol : ", loin)
	salle.charger("salle1")
	Ecrans.auto = false
	for cas in [["debout", false], ["accroupi", false], ["accroupi", true]]:
		var abrege: bool = cas[1]
		var debut := Time.get_ticks_msec()
		salle.fouiller_a(Vector2(200, 210), cas[0])
		while salle.geste.is_empty():
			await process_frame
		if abrege:
			while salle.geste["t"] < 0.4:
				await process_frame
			salle.passer_geste()
		while not salle.geste.is_empty():
			await process_frame
		var duree := (Time.get_ticks_msec() - debut) / 1000.0
		verifier(duree < 1.0 if abrege else duree > SallePeinte.duree_geste(cas[0]) - 0.1, "geste %s %s : %.2f s" % [cas[0], "abrégé" if abrege else "entier", duree])
	salle.queue_free()


## 0 à 2 objets par salle (30 / 45 / 25 %), types permis par l'emplacement, tirage gardé.
func _tirage() -> void:
	var compte := {0: 0, 1: 0, 2: 0}
	for i in 4000:
		var salle := {}
		var objets := Fouille.objets_salle(salle, "porte5")
		compte[objets.size()] += 1
		var places := Fouille.emplacements("porte5")
		var vus := []
		for o in objets:
			verifier(o["type"] in places[o["emplacement"]]["types"], "type permis par l'emplacement")
			verifier(o["variante"] >= 1 and o["variante"] <= 4, "variante 1 à 4")
			verifier(not (o["emplacement"] in vus), "un objet par emplacement")
			vus.append(o["emplacement"])
		if i == 0:
			salle["objets"] = [{"emplacement": 0, "type": "squelette", "variante": 2, "retourne": false, "fouille": true}]
			verifier(Fouille.objets_salle(salle, "porte5")[0]["fouille"], "tirage gardé pour la même image")
	print("Objets par salle sur 4000 : %s" % compte)
	for n in Fouille.NOMBRE_OBJETS:
		verifier(absf(compte[n] / 4000.0 - Fouille.NOMBRE_OBJETS[n] / 100.0) < 0.03, "fréquence de %d objet(s)" % n)


func _resultats() -> void:
	var donjon = Donjon.nouveau(Personnage.nouveau())
	donjon.salle_actuelle = [3, donjon.salle_actuelle[1]]
	if not donjon.plan_donjon.has(3):
		donjon.generer_etage(3)
	var joueur = Personnage.nouveau()
	var inventaire_depart: Array = joueur.inventaire.duplicate()
	var equipements_depart: Dictionary = joueur.equipements.duplicate()
	for genre in Fouille.RESULTATS:
		var compte := {}
		for i in 3000:
			joueur.piece_or = 0
			joueur.points_de_vie = joueur.points_de_vie_max
			joueur.inventaire = inventaire_depart.duplicate()
			joueur.equipements = equipements_depart.duplicate()
			var avant_pv = joueur.points_de_vie
			var avant_inventaire: int = joueur.inventaire.size()
			for id in donjon.plan_donjon[3]:
				donjon.plan_donjon[3][id].erase("revelee")
			var objet := {"type": genre, "fouille": false}
			var message := Fouille.fouiller(objet, joueur, donjon)
			var resultat := "rien"
			if message.begins_with("Le squelette portait"):
				resultat = "objet"  # équipé d'office s'il n'y a rien à sa place : il quitte alors l'inventaire
			elif joueur.piece_or > 0:
				resultat = "or"
				var bornes: Array = Fouille.OR[genre]
				# Plus multiplié par l'étage (ici le 3) depuis le 2026-11-15 : l'or de l'étage 1 partout
				verifier(joueur.piece_or >= bornes[0] and joueur.piece_or <= bornes[1], "or sans × étage (%d)" % joueur.piece_or)
			elif joueur.points_de_vie < avant_pv:
				resultat = "piege"
				verifier(joueur.points_de_vie >= 1, "le piège ne tue pas")
			elif joueur.inventaire.size() > avant_inventaire:
				resultat = "potion"
			elif message.begins_with("Un vieux plan"):
				resultat = "indice"
			compte[resultat] = compte.get(resultat, 0) + 1
			verifier(objet["fouille"], "objet marqué fouillé")
			if i == 0:
				verifier(Fouille.fouiller(objet, joueur, donjon).begins_with("Vous avez déjà fouillé"), "un objet ne se fouille qu'une fois")
		print("%s : %s" % [genre, compte])
		for ligne in Fouille.RESULTATS[genre]:
			verifier(absf(compte.get(ligne[0], 0) / 3000.0 - ligne[1] / 100.0) < 0.035, "%s : fréquence de « %s »" % [genre, ligne[0]])
	# Plus de coffres ni d'étagères : seuls les squelettes se tirent, chaque emplacement les accepte
	verifier(Fouille.RESULTATS.keys() == ["squelette"], "seul le squelette se fouille")
	for image in SallePeinte.salles_disponibles():
		for place in Fouille.emplacements(image):
			verifier(place["types"] == ["squelette"] and not place.get("mur", false), "%s : emplacement de squelette" % image)
