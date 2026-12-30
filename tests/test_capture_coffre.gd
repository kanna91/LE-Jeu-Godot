extends SceneTree
## Capture par le geôlier : toujours un seul coffre, neuf et fermé, avec des affaires du héros, même après l'ouverture du précédent ;
## apprentis et artisans dans deux salles différentes, cuisine à part, aussi pour une partie d'avant (2026-12-28).
var echecs := 0


func verifier(ok: bool, quoi: String) -> void:
	if not ok:
		echecs += 1
		print("ÉCHEC : ", quoi)


func coffres(d) -> Array:
	var liste := []
	for i in d.plan_donjon[1]:
		for p in d.plan_donjon[1][i].get("presences", []):
			if p.get("sous", "") == "coffre_confisque":
				liste.append([i, p])
	return liste


func _initialize() -> void:
	Ecrans.racine = root
	Ecrans.auto = true
	Sauvegarde.reinitialiser_monde()
	var h := Personnage.nouveau()
	var d := Donjon.nouveau(h)
	Aventure.preparer_etage(d, 1)
	var g: Dictionary = Aventure.geolier_proche(d)[0]
	for essai in 30:
		h.inventaire.clear()
		for cle in h.equipements.keys():
			h.equipements[cle] = null
		h._d["arme_equipee"] = null
		var n := essai % 4  # 0 : rien sur lui
		for _k in n:
			h.inventaire.append(ObjetsDivers.depuis_catalogue("Pomme"))
		h.piece_or = 10 * n
		Aventure.capturer(d, g, essai % 5 == 4)
		var c := coffres(d)
		verifier(c.size() == 1 and c[0][1]["etat"] == "actif", "essai %d : un seul coffre, fermé (%d)" % [essai, c.size()])
		verifier(n == 0 or c[0][1]["objets"].size() >= 1, "essai %d : au moins un objet dans le coffre" % essai)
		verifier(int(c[0][1]["or"]) >= 10 * n, "essai %d : l'or" % essai)
		if essai % 3 != 2:  # une fois sur trois, il n'est pas ouvert : son contenu passe dans le suivant
			var m := Aventure.utiliser_objet(d, c[0][1])
			if m == "":
				c[0][1]["etat"] = "utilise"
		else:
			var avant: int = c[0][1]["objets"].size()
			h.inventaire.clear()
			h.piece_or = 0
			Aventure.capturer(d, g)
			verifier(coffres(d).size() == 1 and coffres(d)[0][1]["objets"].size() == avant, "essai %d : contenu non repris gardé" % essai)
	# Apprentis
	var ou := func() -> Dictionary:
		var r := {}
		for e in d.plan_donjon:
			for i in d.plan_donjon[e]:
				for p in d.plan_donjon[e][i].get("presences", []):
					if p.get("sous", "") == "commis":
						verifier(not r.has(p["role"]) or not Donjon.est_niveau_unique(e), "%s en double" % p["role"])
						r[p["role"]] = [e, i, p]
		return r
	for e in d.plan_donjon:
		if Donjon.est_niveau_unique(e):
			Aventure.poser_commis(d, e)
	var places: Dictionary = ou.call()
	for paire in [["armurier", "apprenti_forgeron"], ["alchimiste", "apprenti_alchimiste"], ["enchanteur", "assistante"]]:
		verifier(places.has(paire[0]) and places.has(paire[1]), "présents : %s" % [paire])
		if places.has(paire[0]) and places.has(paire[1]):
			verifier(places[paire[0]][0] == places[paire[1]][0] and places[paire[0]][1] != places[paire[1]][1], "deux salles : %s" % [paire])
	# Ancienne partie : l'apprenti était à la forge, avec sa boutique
	var a: Array = places["apprenti_forgeron"]
	d.plan_donjon[a[0]][a[1]]["presences"].erase(a[2])
	a[2]["boutique"] = "stock"
	d.plan_donjon[a[0]][places["armurier"][1]]["presences"].append(a[2])
	d.salle_actuelle = [a[0], int(places["armurier"][1])]
	Aventure.presences(d, d.salle_courante())
	var apres: Dictionary = ou.call()
	verifier(apres["apprenti_forgeron"][1] == a[1] and apres["apprenti_forgeron"][2].get("boutique", "") == "stock", "déménage avec sa boutique")
	print("BILAN capture et apprentis : %d échec(s)" % echecs)
	quit(1 if echecs else 0)
