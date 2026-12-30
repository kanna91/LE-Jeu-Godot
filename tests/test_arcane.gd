extends SceneTree
## Arcane (2026-12-29, demande de l'utilisateur) : vol de mana du Trait, Rupture arcanique, Surcharge et Marque arcanique.
##   godot --headless --fixed-fps 60 --path . -s tests/test_arcane.gd   → « BILAN arcane : 0 échec(s) »

const V := "vulnérabilité à l'arcane"
var echecs := 0
var heros
var donjon


func verifier(condition: bool, cas: String) -> void:
	if not condition:
		echecs += 1
		print("ÉCHEC " + cas)


func combat() -> Array:
	var e = Aventure.ennemis_de(donjon, {"id": 1, "genre": "groupe", "nombre": 1, "elite": false, "membres": [Zones.membre("lancier")]})[0]
	e.chance_esquive = -5.0
	e.chance_de_parer = 0.0
	e.points_de_vie_max = 9999
	e.points_de_vie = 9999
	e.mana_max = 20
	e.mana = 20
	Alterations.retirer_tout(heros)
	var c := Combat.nouveau(heros, null, [e], donjon)
	c._d["une_action"] = false
	return [c, e]


func lancer(x: Array, comp, mana := 10) -> float:
	heros.mana = mana
	heros.points_d_action = 5
	Alterations.acteur = heros
	var avant: float = x[1].points_de_vie
	x[0].lancer(comp, heros, donjon, heros, [x[1]])
	return avant - x[1].points_de_vie


func cumul(e, nom: String) -> int:
	return int(e.alteration[nom]["cumul"]) if e.alteration.has(nom) else 0


func _initialize() -> void:
	seed(9)
	Ecrans.auto = true
	Sauvegarde.reinitialiser_monde()
	heros = Personnage.nouveau()
	heros.chance_de_toucher = 5.0
	donjon = Donjon.nouveau(heros)
	var attendus := {"Trait_arcanique": [2, {V: 10}, 13.0], "Rupture_arcanique": [4, {"usure": 100, "usure magique": 100, "affaiblissement": 50}, 10.0],
		"Surcharge": [3, {V: 25}, 14.0], "Marque_arcanique": [4, {"marque arcanique": 100, V: 25}, 10.0]}
	for classe in attendus:
		var s = Competences.creer(classe, true)
		var a: Array = attendus[classe]
		var m := Formules.valeur_jet({"intelligence": 0}, s, "arcane", true)
		verifier(int(s.cout_mana) == a[0] and is_equal_approx(m, a[2]), "%s : %s mana, %s dégâts" % [classe, s.cout_mana, m])
		verifier(s.type_alteration.size() == a[1].size() and a[1].keys().all(func(n): return is_equal_approx(float(s.type_alteration.get(n, 0)), a[1][n])), "%s : %s" % [classe, s.type_alteration])
	var mineur = Competences.creer("Trait_arcanique_mineur", true)
	verifier(U.ga(mineur, "vol_de_mana", null) == null and not mineur.type_alteration.has(V), "les ennemis gardent leur Trait mineur")
	# Trait : 30 % de chance de voler 1 mana
	var vols := 0
	var trait_ = Competences.creer("Trait_arcanique", true)
	for _i in 500:
		var x := combat()
		lancer(x, trait_)
		verifier(int(heros.mana) - 8 == 20 - int(x[1].mana), "le mana volé change de main")
		vols += int(heros.mana) - 8
	verifier(absf(vols / 500.0 - 0.3) < 0.08, "vols : %d sur 500" % vols)
	# Rupture : 6 mana brûlés, 2 crans de chaque usure, 5 au plus
	var rupture = Competences.creer("Rupture_arcanique", true)
	var x := combat()
	for attendu in [2, 4, 5]:
		lancer(x, rupture)
		verifier(cumul(x[1], "usure") == attendu and cumul(x[1], "usure magique") == attendu, "Rupture : %d crans (%d, %d)" % [attendu, cumul(x[1], "usure"), cumul(x[1], "usure magique")])
	verifier(int(x[1].mana) == 2, "18 mana brûlés : reste %s" % x[1].mana)
	lancer(x, rupture)
	verifier(int(x[1].mana) == 0, "jamais sous zéro")
	# Surcharge : dépense 3 à 6 mana, +30 % par mana
	var surcharge = Competences.creer("Surcharge", true)
	verifier(Talents.libelle_cout(heros, surcharge) == "3 à 6 mana", "coût affiché : " + Talents.libelle_cout(heros, surcharge))
	for cas in [[10, 4, 1.9], [5, 0, 1.6], [3, 0, 1.0]]:
		var total := 0.0
		for _i in 300:
			x = combat()
			total += lancer(x, surcharge, cas[0])
			verifier(int(heros.mana) == cas[1] and U.num(surcharge, "mana_en_plus") == 0, "Surcharge avec %d mana : reste %s" % [cas[0], heros.mana])
		verifier(absf(total / 300 / (14.0 * cas[2]) - 1.0) < 0.12, "Surcharge avec %d mana : %s dégâts pour %s" % [cas[0], total / 300, 14.0 * cas[2]])
	verifier(not Talents.peut_payer({"mana": 2, "points_de_vie": 50}, surcharge), "2 mana ne suffisent pas")
	# Marque : 3 attaques physiques, 2 mana chacune ; un sort ne la dépense pas
	var marque = Competences.creer("Marque_arcanique", true)
	x = combat()
	lancer(x, marque)
	verifier(cumul(x[1], "marque arcanique") == 3, "3 attaques marquées")
	var coup = heros.competence_de_base["Coup_de_poing"]
	trait_.vol_de_mana = {"chance": 0.0, "mana": 0}
	lancer(x, trait_)
	verifier(cumul(x[1], "marque arcanique") == 3 and int(x[1].mana) == 20, "un sort ne dépense pas la marque")
	for k in [2, 1, 0, 0]:
		lancer(x, coup)
		verifier(cumul(x[1], "marque arcanique") == k and int(x[1].mana) == [14, 16, 18][k], "il reste %d attaque(s), %s mana" % [k, x[1].mana])
	var avec := 0.0
	var sans := 0.0
	for _i in 400:
		x = combat()
		sans += lancer(x, coup)
		x = combat()
		Alterations.appliquer_alterations(x[1], "marque arcanique", heros, 100)
		avec += lancer(x, coup)
	verifier(absf((avec - sans) / 400 - 5.0) < 0.8, "marque : +%s dégâts" % ((avec - sans) / 400))
	# Choix de niveau 2, puis sauvegarde
	for classe in Sorts.NIVEAU_2["Trait_arcanique"]:
		var j := Personnage.nouveau()
		j.apprendre_magie(j.magies_disponibles.filter(func(m): return m.nom_classe == "Trait_arcanique")[0])
		j.nouvelle_magie_a_apprendre = 1
		j.intelligence = 2
		verifier(j.apprendre_magie(j.magies_disponibles.filter(func(m): return m.nom_classe == classe)[0]), "niveau 2 : " + classe)
		donjon.personnage = j
		Sauvegarde.sauvegarder("essai_arcane", j, donjon)
		var fort = Sauvegarde.charger("essai_arcane")[0].magies_apprises.filter(func(m): return m.nom_classe == classe)
		verifier(fort.size() == 1 and int(fort[0].brule_mana) == (6 if classe == "Rupture_arcanique" else 0) and Talents.max_surcharge(fort[0]) == (3 if classe == "Surcharge" else 0), classe + " relu d'une sauvegarde")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Sauvegarde.chemin("essai_arcane")))
	print("BILAN arcane : %d échec(s)" % echecs)
	quit(1 if echecs else 0)
