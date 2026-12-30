extends SceneTree
## Retour dans la salle précédente : le héros réapparaît devant la sortie qu'il avait prise (le 2026-12-27, la marche a
## disparu : ce n'est plus l'endroit exact où il l'avait franchie). Pour des sorties de chaque côté (bas, gauche, droite,
## fond), il passe dans la salle voisine et revient aussitôt : bonne salle, à la place d'arrivée de cette sortie, sur le sol.
## « BILAN retour : 0 échec(s) ».  godot --headless --path . -s tests/test_retour_salle.gd

var racine: Control
var echecs := 0
var essais := 0


func _initialize() -> void:
	racine = Control.new()
	racine.size = Vector2(960, 540)
	root.add_child(racine)
	Ecrans.racine = racine
	lancer()


func attendre(images: int) -> void:
	for _i in images:
		await process_frame


func calmer(salle: Dictionary) -> void:
	salle["visitee"] = true
	salle["verrouillee"] = false
	salle.erase("evenement")
	salle["ennemis"] = []
	salle["presences"] = []


func lancer() -> void:
	seed(7)
	Sauvegarde.reinitialiser_monde()
	Statistiques.mort = false
	Ecrans.auto = true
	var joueur = Personnage.nouveau()
	var donjon = Donjon.nouveau(joueur)
	var etage := 1
	PlanSalles.attribuer(donjon, etage)
	var salles: Dictionary = donjon.plan_donjon[etage]
	for id in salles:
		calmer(salles[id])
	var vus := {}
	for id in salles:
		if essais >= 12:
			break
		donjon.salle_actuelle = [etage, int(id)]
		var nav = Ecrans._ecran("menu_navigation").preparer(joueur, donjon)
		racine.add_child(nav)
		await attendre(3)
		var sp = nav.salle_peinte
		var sorties: Array = salles[id]["salle_peinte"]["sorties"]
		var dirs: Array = sp.directions_sorties()
		for i in sorties.size():
			var cote: String = dirs[i] if i < dirs.size() else "?"
			if sorties[i] == null or vus.get(cote, 0) >= 3 or i in sp.sorties_murees:
				continue
			sp._placer(i)
			var point: Vector2 = sp.heros.position
			vus[cote] = vus.get(cote, 0) + 1
			essais += 1
			var dest := str(sorties[i])
			await nav._franchir(dest, i)
			await attendre(2)
			var j := PlanSalles.sortie_vers(donjon.salle_courante(), id)
			await nav._franchir(id, j)
			await attendre(2)
			sp = nav.salle_peinte
			var d: float = sp.heros.position.distance_to(point)
			var dans: bool = not sp.libre(sp.heros.position)
			var ok: bool = str(donjon.salle_actuelle[1]) == id and d < 80.0 and not dans
			print("%s salle %s (%s) sortie %d « %s » : franchie en %s, revenu en %s (écart %d px)%s" % [
				"ok" if ok else "ÉCHEC", id, salles[id]["salle_peinte"]["image"], i, cote, point.round(),
				sp.heros.position.round(), d, " HORS du sol" if dans else ""])
			if not ok:
				echecs += 1
		nav.queue_free()
		await attendre(2)
	print("BILAN retour : %d échec(s) sur %d essais" % [echecs, essais])
	quit()
