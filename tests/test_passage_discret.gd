extends SceneTree
## Chances de quitter chaque salle sans être vu (PassageDiscret), dans toutes les salles où un ennemi peut se trouver.
##   godot --headless --path . -s tests/test_passage_discret.gd
var echecs := 0


func verifier(ok: bool, quoi: String) -> void:
	if not ok:
		echecs += 1
		print("ÉCHEC : ", quoi)


func _initialize() -> void:
	lancer()


func lancer() -> void:
	seed(5)
	var salle := SallePeinte.new()
	root.add_child(salle)
	salle.set_process(false)
	await process_frame
	var chances := []
	var tranches := {}
	var lentes := 0
	for image in SallePeinte.salles_disponibles():
		if Zones.refuge({"salle_peinte": {"image": image}}):
			continue
		var nb: int = SallePeinte.lire_salle(image)["sorties"].size()
		var entree := randi() % nb
		salle.charger(image, entree)
		var p := {"id": 1, "genre": "groupe", "etat": "actif", "nombre": 1, "elite": false, "membres": [Zones.membre("combattant")]}
		salle.placer_presences([p])
		salle.presences.set_process(false)
		var t0 := Time.get_ticks_msec()
		var passage := PassageDiscret.new().preparer(salle)
		var ligne := ""
		var liste := [{"pos": salle.presences.position_de(p), "sens": Perceptions.de_presence(p)}]
		for i in nb:
			var m := passage.mesurer(i)
			verifier(m["points"].size() >= 1 and (i == entree or m["longueur"] > 0.0), "%s : pas de chemin vers %d" % [image, i])
			verifier(m["decouvert"] <= m["longueur"] + 0.01, "%s : plus à découvert que long" % image)
			var c := PassageDiscret.chance(passage.raisons(m, liste, 0, i == entree))
			var bruyant := PassageDiscret.chance(passage.raisons(m, liste, 100, i == entree))
			verifier(c - bruyant == (5 if i == entree else 20) or bruyant == PassageDiscret.MINI, "%s : bruit %d → %d" % [image, c, bruyant])
			if i == entree:
				verifier(c == PassageDiscret.DEMI_TOUR, "%s : demi-tour %d" % [image, c])
				ligne += " [demi-tour %.1f]" % m["longueur"]
			else:
				chances.append(c)
				tranches[c / 10 * 10] = int(tranches.get(c / 10 * 10, 0)) + 1
				ligne += " %d%% (%.1f dont %.1f)" % [c, m["longueur"], m["decouvert"]]
		var duree := Time.get_ticks_msec() - t0
		if duree > 700:
			lentes += 1
			ligne += " LENT %d ms" % duree
		print("%-34s%s" % [image, ligne])
	chances.sort()
	print("Chances : de %d à %d, moitié sous %d ; par tranche %s" % [chances[0], chances[-1], chances[chances.size() / 2], tranches])
	verifier(chances[-1] - chances[0] >= 20, "les passages ne se distinguent pas")
	print("BILAN passage discret : %d échec(s), %d salles lentes" % [echecs, lentes])
	quit(1 if echecs else 0)
