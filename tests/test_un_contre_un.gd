extends SceneTree
## Règles du 2026-12-28 (demandes de l'utilisateur) : combats en 1 contre 1, un seul ennemi par salle, élites (et la clé du
## boss) dans des salles qu'on peut éviter, mage squelette sans invocation, papier déchiré dans les bibliothèques.
## Aussi sur une ancienne partie simulée. « BILAN un contre un : 0 échec(s) ».
##   godot --headless --path . -s tests/test_un_contre_un.gd

var echecs := 0


func verifier(ok: bool, texte: String) -> void:
	if not ok:
		echecs += 1
		print("ÉCHEC ", texte)


func ennemis(s: Dictionary) -> Array:
	return s.get("presences", []).filter(func(p): return p["genre"] in ["groupe", "porteur"] and p.get("etat", "actif") == "actif")


## Salles atteintes depuis ``depuis`` sans entrer dans ``sans``.
func atteintes(salles: Dictionary, depuis: String, sans: Array) -> int:
	var vues := {depuis: true}
	var file := [depuis]
	while not file.is_empty():
		for v in salles[file.pop_back()]["connections"]:
			if not vues.has(str(v)) and not str(v) in sans:
				vues[str(v)] = true
				file.append(str(v))
	return vues.size()


func controler(d, titre: String, ancien := false) -> Dictionary:
	var bilan := {"elites": 0, "cles": 0, "sortes": {}}
	for niveau in d.plan_donjon:
		var salles: Dictionary = d.plan_donjon[niveau]
		var avec_elite := []
		for i in salles:
			var liste := ennemis(salles[i])
			verifier(liste.size() <= 1, "%s, niveau %s salle %s : %d ennemis" % [titre, niveau, i, liste.size()])
			for p in liste:
				var combat := Aventure.ennemis_de(d, p)
				verifier(combat.size() == 1, "%s : combat contre %d" % [titre, combat.size()])
				var sorte := String(Aventure.membres(p)[0]["sous_classe"])
				bilan["sortes"][sorte] = bilan["sortes"].get(sorte, 0) + 1
				if p.has("cle_boss"):
					bilan["cles"] += 1
					verifier(p.get("elite", false), titre + " : la clé du boss est sur une élite")
				if p.get("elite", false):
					bilan["elites"] += 1
					avec_elite.append(i)
					if not ancien:
						verifier(salles[i]["connections"].size() == 1, "%s, niveau %s : l'élite de la salle %s n'est pas en cul-de-sac" % [titre, niveau, i])
					verifier(not salles[i].has("passage_niveau"), "%s : élite devant un passage de niveau" % titre)
					var depart: String = salles.keys().filter(func(k): return k != i)[0]
					verifier(atteintes(salles, depart, [i]) == salles.size() - 1, "%s, niveau %s : l'élite de la salle %s barre un passage" % [titre, niveau, i])
		if not avec_elite.is_empty():  # toutes les éviter à la fois
			var depart: String = salles.keys().filter(func(k): return not k in avec_elite)[0]
			var n := atteintes(salles, depart, avec_elite)
			verifier(n == salles.size() - avec_elite.size(), "%s, niveau %s : %d salles hors d'atteinte en évitant toutes les élites" % [
				titre, niveau, salles.size() - avec_elite.size() - n])
	verifier(bilan["cles"] == 1, "%s : une clé du boss (%d)" % [titre, bilan["cles"]])
	return bilan


func _initialize() -> void:
	# Au moins 2 élites facultatives à l'étage, en plus de celle de la clé du boss, et 1 dans les cryptes (demande de l'utilisateur, 2026-12-28)
	for k in 6:
		seed(700 + k)
		Sauvegarde.reinitialiser_monde()
		var dj := Donjon.nouveau(Personnage.nouveau())
		for e in [1, Donjon.NIVEAU_CRYPTES]:
			var salles_e: Dictionary = dj.plan_donjon[e]
			var libres := 0
			for i in salles_e:
				for p in salles_e[i].get("presences", []):
					if p.get("genre") == "groupe" and p.get("elite", false):
						libres += int(not p.has("cle_boss"))
						verifier(Aventure._contournable(salles_e, i, []), "%d/%d : élite sur un passage obligé" % [k, e])
			verifier(libres >= (Aventure.ELITES_PAR_ETAGE if e == 1 else 1), "%d/%d : %d élite(s) facultative(s)" % [k, e, libres])
	var total := {}
	var elites := []
	for k in 40:
		seed(k)
		Sauvegarde.reinitialiser_monde()
		var d := Donjon.nouveau(Personnage.nouveau())
		for niveau in d.plan_donjon:
			Aventure.preparer_etage(d, int(niveau))
		var b := controler(d, "donjon %d" % k)
		elites.append(b["elites"])
		for s in b["sortes"]:
			total[s] = total.get(s, 0) + b["sortes"][s]
		# Stable : ranger de nouveau ne change rien
		var avant := var_to_str(d.plan_donjon[1])
		Aventure.ranger_ennemis(d, 1)
		verifier(var_to_str(d.plan_donjon[1]) == avant, "donjon %d : rangement stable" % k)
		if k < 15:  # ancienne partie : groupes de 2, deux groupes par salle, élites partout
			for i in Aventure.salles_pour_ennemis(d, 1):
				if randf() < 0.4 and not Aventure.salle_paisible(d.plan_donjon[1][i]):
					d.plan_donjon[1][i]["presences"].append({"id": 5000 + int(i), "genre": "groupe", "etat": "actif", "nombre": 2, "elite": randf() < 0.3,
						"pacifique": false, "membres": [Zones.membre("archer"), Creatures.membre("loup")]})
			Aventure.ranger_ennemis(d, 1)
			controler(d, "ancienne partie %d" % k)
			# Étage d'avant les repaires : plus aucun cul-de-sac, l'élite à la clé garde une salle qu'on peut contourner
			var s1: Dictionary = d.plan_donjon[1]
			for i in s1.keys():
				if s1[i].get("repaire", false):
					var hote: String = s1[i]["connections"][0]
					s1[hote]["connections"].erase(i)
					s1[hote]["presences"] += s1[i]["presences"]
					s1.erase(i)
			Aventure.ranger_ennemis(d, 1)
			controler(d, "ancien étage %d" % k, true)
		# Le bruit : jamais une élite, ni celle de la salle, ni une nouvelle
		var s2: Dictionary = d.plan_donjon[1]
		for i in s2:
			if ennemis(s2[i]).any(func(p): return p.get("elite", false)) or (int(i) % 5 == 0 and ennemis(s2[i]).is_empty() and not s2[i].get("boss", false)):
				d.salle_actuelle = [1, int(i)]
				var avant_bruit := s2[i]["presences"].size() as int
				var venu := Aventure.ennemis_du_bruit(d)
				verifier(not venu.get("elite", false), "donjon %d salle %s : le bruit n'attire pas d'élite" % [k, i])
				if venu.is_empty():
					verifier(s2[i]["presences"].size() == avant_bruit, "personne de plus")
	print("Élites par donjon : %s ; sortes : %s" % [elites, total])
	verifier(total.has("loup") and total.has("mage_squelette") and total.has("elementaliste_squelette"), "loups et mages squelettes existent encore")
	# Mage squelette : jamais d'invocation, mais il attaque
	Ecrans.auto = true
	var heros := Personnage.nouveau()
	var donjon := Donjon.nouveau(heros)
	heros._d["points_de_vie_max"] = 100000
	heros._d["points_de_vie"] = 100000
	var mage := Creatures.creer(donjon, "mage_squelette")
	mage.preparer_competences()
	donjon.ennemis = [mage]
	var combat := Combat.nouveau(heros, null, donjon.ennemis, donjon)
	for _t in 60:
		mage.points_d_action = 1
		mage._d["mana"] = 100
		mage.mecanique_ennemis(heros, donjon, combat)
	verifier(donjon.ennemis.size() == 1, "le mage squelette n'appelle personne (%d ennemis)" % donjon.ennemis.size())
	verifier(heros.points_de_vie < 100000, "le mage squelette attaque")
	# Papier déchiré
	var papier := 0
	for _k in 1000:
		if "Papier déchiré" in Fouille.butin_certain("bibliotheque", heros, 1):
			papier += 1
	print("Papier déchiré : %.0f %% des fouilles de bibliothèque" % (papier / 10.0))
	verifier(papier > 20 and papier < 200, "du papier déchiré moins d'une fois sur cinq (plus lassant, 2026-12-28)")
	print("BILAN un contre un : %d échec(s)" % echecs)
	quit(1 if echecs else 0)
