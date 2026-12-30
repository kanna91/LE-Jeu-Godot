extends SceneTree
## Foudre (2026-12-28, demande de l'utilisateur) : Éclair (4 à 20, arc), Orage, Coup de tonnerre et Surtension.
##   godot --headless --fixed-fps 60 --path . -s tests/test_foudre.gd   → « BILAN foudre : 0 échec(s) »

const V := "vulnérabilité à la foudre"
var echecs := 0
var heros
var donjon


func verifier(condition: bool, cas: String) -> void:
	if not condition:
		echecs += 1
		print("ÉCHEC " + cas)


## Dégâts moyens d'un coup, tous types compris.
func _total(classe: String) -> float:
	var total := 0.0
	var comp = Competences.creer(classe, true)
	heros.magies_apprises.append(comp)  # l'enchantement ne joue que sur les sorts appris
	for e in Formules.estimer_degats(heros, comp, DescriptionObjet.CibleNeutre.new(), false):
		total += e[1]
	heros.magies_apprises.erase(comp)
	return total


func combat() -> Array:
	var e = Aventure.ennemis_de(donjon, {"id": 1, "genre": "groupe", "nombre": 1, "elite": false, "membres": [Zones.membre("lancier")]})[0]
	for a in ["chance_esquive", "resistance_foudre", "resistance_elementaire"]:
		e.set(a, -5.0 if a == "chance_esquive" else 0)
	e.points_de_vie_max = 9999
	e.points_de_vie = 9999
	Alterations.retirer_tout(heros)
	var c := Combat.nouveau(heros, null, [e], donjon)
	c._d["une_action"] = false
	return [c, e]


## Dégâts d'un lancer complet (tous les éclairs).
func lancer(c, e, comp) -> float:
	heros.mana = 10
	heros.points_d_action = 5
	Alterations.acteur = heros
	var avant: float = e.points_de_vie
	c.lancer(comp, heros, donjon, heros, [e])
	return avant - e.points_de_vie


func _initialize() -> void:
	seed(7)
	Ecrans.auto = true
	var parler := func(oui: bool): Engine.print_to_stdout = oui
	Sauvegarde.reinitialiser_monde()
	heros = Personnage.nouveau()
	heros.chance_de_toucher = 5.0
	heros.chance_coup_critique = 0.0
	donjon = Donjon.nouveau(heros)
	var attendus := {"Eclair": [2, {V: 10}, 14.0], "Orage": [4, {V: 10}, 5.0], "Coup_de_tonnerre": [4, {V: 25}, 19.5], "Surtension": [4, {"électrisé": 100}, 12.0]}
	for classe in attendus:
		var s = Competences.creer(classe, true)
		var a: Array = attendus[classe]
		verifier(int(s.cout_mana) == a[0] and is_equal_approx(Formules.valeur_jet({"sagesse": 0}, s, "foudre", true), a[2]), "%s : %s mana, %s dégâts" % [classe, s.cout_mana, Formules.valeur_jet({"sagesse": 0}, s, "foudre", true)])
		verifier(s.type_alteration.size() == a[1].size() and a[1].keys().all(func(n): return is_equal_approx(float(s.type_alteration.get(n, 0)), a[1][n])), "%s : %s" % [classe, s.type_alteration])
	var mineur = Competences.creer("Eclair_mineur", true)
	verifier(mineur.type_alteration.size() == 1 and U.ga(mineur, "arc", null) == null and is_equal_approx(Formules.valeur_jet({"sagesse": 0}, mineur, "foudre", true), 8.0), "Éclair mineur des ennemis")
	# Aucun ennemi ne fait perdre un tour (demande de l'utilisateur)
	for classe in Competences.classes_de_competences():
		if classe in Equilibrage.COMPETENCES_DU_JOUEUR:
			continue
		var c = Competences.creer(classe)
		for nom in c.type_alteration:
			var d := Alterations.definition(Alterations.nom_canonique(nom))
			verifier(not U.vrai(c.type_alteration[nom]) or not (d.get("perte_tour") or d.get("perte_pa")), "%s fait perdre un tour (%s)" % [classe, nom])
	# Étendue des jets, et moyenne mesurée en combat
	for cas in [["Eclair", 4, 34, 14.0], ["Coup_de_tonnerre", 1, 38, 19.5], ["Surtension", 8, 16, 12.0], ["Orage", 2, 8, 5.0]]:
		var comp = Competences.creer(cas[0], true)
		var jets := range(6000).map(func(_i): return Formules.valeur_jet({"sagesse": 0}, comp, "foudre"))
		var total := 0.0
		for j in jets:
			total += j
		verifier(jets.min() >= cas[1] and jets.min() <= cas[1] + 1 and jets.max() <= cas[2] and jets.max() >= cas[2] - 5 and absf(total / 6000 - cas[3]) < 0.6, "%s : de %s à %s, moyenne %s" % [cas[0], jets.min(), jets.max(), total / 6000])
	# Orage : 3 à 6 éclairs, moyenne attendue
	var orage = Competences.creer("Orage", true)
	var attendu := Formules.coups_moyens(orage)
	var total_orage := 0.0
	parler.call(false)
	var temoin = Competences.creer("Orage", true)
	temoin.type_alteration = {}
	for _i in 800:
		var y := combat()
		var degats := lancer(y[0], y[1], temoin)
		verifier(degats >= 6 and degats <= 48, "Orage : entre 6 et 48 (%s)" % degats)
		total_orage += degats
	parler.call(true)
	verifier(absf(total_orage / 800 - attendu * 5.0) < 1.0, "Orage : %s dégâts pour %s attendus" % [total_orage / 800, attendu * 5.0])
	print("Orage : %.2f éclairs en moyenne" % attendu)
	verifier(attendu > 3.5 and attendu < 3.75 and int(orage.nombre_attaque) == 3, "éclairs attendus")
	# Chaque éclair prend le tiers de la caractéristique, des dégâts plats et des dés de l'enchanteresse
	verifier(is_equal_approx(3.0 * (Formules.degats_bruts({"sagesse": 12, "degats_foudre": 6}, orage, "foudre") - 5.0),
		Formules.degats_bruts({"sagesse": 12, "degats_foudre": 6}, Competences.creer("Surtension"), "foudre") - 12.0), "tiers des bonus par éclair")
	# Les bonus comptent une seule fois par sort : rien pour les éclairs en plus, ni pour les autres types d'un même sort
	var doue := {"sagesse": 12, "intelligence": 8, "degats_foudre": 6, "degats_chaos": 4, "degats_feu": 5}
	orage.coup_en_cours = 3
	verifier(is_equal_approx(Formules.degats_bruts(doue, orage, "foudre"), 5.0), "éclair en plus : sans bonus")
	orage.coup_en_cours = 0
	verifier(is_equal_approx(Formules.degats_utilisation(doue, orage, combat()[1]), attendu * 5.0 + 15.0), "Orage complet : %s" % Formules.degats_utilisation(doue, orage, combat()[1]))
	var souffle = Competences.creer("Souffle_du_chaos", true)
	var nu := {}
	verifier(is_equal_approx(Formules.degats_bruts(doue, souffle, "chaos") - Formules.degats_bruts(nu, souffle, "chaos"), 10.0)
		and is_equal_approx(Formules.degats_bruts(doue, souffle, "feu"), Formules.degats_bruts(nu, souffle, "feu")), "Souffle du chaos : bonus au premier type seulement")
	var frenesie = Competences.creer("Frenesie", true)
	var costaud := {"force": 8, "degats_tranchant": 4}
	verifier(is_equal_approx(Formules.degats_utilisation(costaud, frenesie, combat()[1]) - Formules.degats_utilisation({}, frenesie, combat()[1]), 10.0), "Frénésie : bonus comptés une fois pour ses 2 coups")
	var arme = GenerationObjets.generer_objet("arme", 1, "Epée")
	heros.equiper_item(arme)
	for t in ["foudre", "feu"]:
		var avant := []
		for classe in ["Orage", "Surtension"]:
			avant.append(_total(classe))
		arme._d["ameliorations_magiques"] = [{"pnj": "enchanteur", "type": t, "faces": 6}]
		verifier(absf(_total("Orage") - avant[0] - 3.5 / 3.0) < 0.001 and is_equal_approx(_total("Surtension") - avant[1], 3.5), "enchantement de %s : +%s pour Orage, +%s pour Surtension" % [t, _total("Orage") - avant[0], _total("Surtension") - avant[1]])
		arme._d["ameliorations_magiques"] = []
	heros.desequiper_item("arme")
	# Surtension : 4 tours, 40 %, jamais sur le coup qui la pose
	var surtension = Competences.creer("Surtension", true)
	var eclair = Competences.creer("Eclair", true)
	eclair.type_alteration = {}
	eclair.arc = {"chance": 0.0, "des": [0, 1]}
	var x := combat()
	lancer(x[0], x[1], surtension)
	verifier(not Alterations.decharge_de(x[1], heros).is_empty() and Alterations.decharge_de(x[1], x[1]).is_empty(), "électrisée par le héros seulement")
	var tours := 0
	for _t in 8:
		Alterations.fin_de_tour(heros)
		Alterations.acteur = x[1]
		Alterations.mise_a_jour(x[1], x[0])
		Alterations.fin_de_tour(x[1])
		Alterations.acteur = heros
		tours += int(not Alterations.decharge_de(x[1], heros).is_empty())
	verifier(tours == 4, "électrisée 4 tours après le sort : %d" % tours)
	var avec := 0.0
	parler.call(false)
	var sans := 0.0
	for _i in 1500:
		x = combat()
		sans += lancer(x[0], x[1], eclair)
		x = combat()
		Alterations.appliquer_alterations(x[1], "électrisé", heros, 100)
		avec += lancer(x[0], x[1], eclair)
	parler.call(true)
	print("Décharge : +%.2f par attaque" % ((avec - sans) / 1500))
	verifier(absf((avec - sans) / 1500 - 2.8) < 0.6, "décharge : 40 %% de 7 (%s)" % ((avec - sans) / 1500))
	# Choix de niveau 2, puis sauvegarde
	for classe in Sorts.NIVEAU_2["Eclair"]:
		var j := Personnage.nouveau()
		j.apprendre_magie(j.magies_disponibles.filter(func(m): return m.nom_classe == "Eclair")[0])
		j.nouvelle_magie_a_apprendre = 1
		j.sagesse = 2
		verifier(j.apprendre_magie(j.magies_disponibles.filter(func(m): return m.nom_classe == classe)[0]), "niveau 2 : " + classe)
		donjon.personnage = j
		Sauvegarde.sauvegarder("essai_foudre", j, donjon)
		var relu = Sauvegarde.charger("essai_foudre")[0].magies_apprises
		var fort = relu.filter(func(m): return m.nom_classe == classe)
		verifier(fort.size() == 1 and (classe != "Orage" or is_equal_approx(Formules.coups_moyens(fort[0]), attendu)), classe + " relu d'une sauvegarde")
		verifier(relu.any(func(m): return m.nom_classe == "Eclair" and U.ga(m, "arc", {}).get("des") == [2, 7]), "arc relu")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Sauvegarde.chemin("essai_foudre")))
	print("BILAN foudre : %d échec(s)" % echecs)
	quit(1 if echecs else 0)
