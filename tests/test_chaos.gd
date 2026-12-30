extends SceneTree
## Chaos (2026-12-29, demande de l'utilisateur) : Souffle du chaos, Lame du chaos (arme enchantée), Déchirure (coûte des PV) et Cataclysme (9 types).
##   godot --headless --fixed-fps 60 --path . -s tests/test_chaos.gd   → « BILAN chaos : 0 échec(s) »

const V := "vulnérabilité au chaos"
const LAME := "lame du chaos"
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
	Alterations.retirer_tout(heros)
	heros.points_de_vie = heros.points_de_vie_max
	var c := Combat.nouveau(heros, null, [e], donjon)
	c._d["une_action"] = false
	return [c, e]


func lancer(x: Array, comp) -> float:
	heros.mana = 10
	heros.points_d_action = 5
	Alterations.acteur = heros
	var avant: float = x[1].points_de_vie
	x[0].lancer(comp, heros, donjon, heros, [heros] if comp.type_ciblage == "self" else [x[1]])
	return avant - x[1].points_de_vie


func _initialize() -> void:
	seed(5)
	Ecrans.auto = true
	Sauvegarde.reinitialiser_monde()
	heros = Personnage.nouveau()
	heros.chance_de_toucher = 5.0
	donjon = Donjon.nouveau(heros)
	var groupes := {"vulnérabilité magique": 100, "vulnérabilité élémentaire": 100}
	var attendus := {"Souffle_du_chaos": [2, {V: 10, "vulnérabilité au feu": 10}, 15.0], "Lame_du_chaos": [4, {LAME: 100}, 0.0],
		"Dechirure_du_chaos": [4, {V: 100, "usure magique": 100}, 24.0], "Cataclysme": [4, groupes, 14.5]}
	for classe in attendus:
		var s = Competences.creer(classe, true)
		var a: Array = attendus[classe]
		verifier(int(s.cout_mana) == a[0] and is_equal_approx(Formules.degats_utilisation({}, s, combat()[1]), a[2]), "%s : %s mana, %s dégâts" % [classe, s.cout_mana, Formules.degats_utilisation({}, s, combat()[1])])
		var poses: Dictionary = {}
		for n in s.type_alteration:
			if s.type_alteration[n]:
				poses[n] = int(s.type_alteration[n])
		verifier(poses == a[1], "%s : %s" % [classe, poses])
		verifier(Sorts.element_de(s) == "chaos", classe + " : élément chaos")
	var mineur = Competences.creer("Souffle_du_chaos_mineur", true)
	verifier(U.ga(mineur, "contrecoup", null) == null and mineur.type_alteration.has("corruption"), "les ennemis gardent leur Souffle mineur")
	# Souffle : ne coûte plus de PV (demande de l'utilisateur : les autres sorts de niveau 1 font aussi mal sans rien coûter)
	verifier(U.ga(Competences.creer("Souffle_du_chaos", true), "contrecoup", null) == null, "Souffle : pas de PV perdus")
	# Déchirure : 8 PV, jamais mortelle ; 16 à 32 dégâts
	var dechirure = Competences.creer("Dechirure_du_chaos", true)
	var x := combat()
	lancer(x, dechirure)
	verifier(int(heros.points_de_vie_max - heros.points_de_vie) == 8 and x[1].alteration.has(V) and x[1].alteration.has("usure magique"), "Déchirure : %s PV, %s" % [heros.points_de_vie, x[1].alteration.keys()])
	heros.points_de_vie = 5
	lancer(x, dechirure)
	verifier(int(heros.points_de_vie) == 1 and heros.est_vivant(), "Déchirure ne tue pas : %s PV" % heros.points_de_vie)
	# Cataclysme : bonus au chaos seulement, les 9 types et les deux vulnérabilités
	var cataclysme = Competences.creer("Cataclysme", true)
	var doue := {"intelligence": 8, "sagesse": 8, "force": 8, "degats_magique": 3, "degats_elementaire": 3, "degats_physique": 3}
	verifier(is_equal_approx(Formules.degats_utilisation(doue, cataclysme, x[1]), 14.5 + 6.0 + 3.0), "Cataclysme : bonus une seule fois (%s)" % Formules.degats_utilisation(doue, cataclysme, x[1]))
	x = combat()
	lancer(x, cataclysme)
	verifier(cataclysme.type_degats.size() == 9 and groupes.keys().all(func(n): return x[1].alteration.has(n)), "Cataclysme : %s" % [x[1].alteration.keys()])
	# Lame du chaos : 4 tours d'attaques après le lancer, à l'arme seulement
	var lame = Competences.creer("Lame_du_chaos", true)
	x = combat()
	verifier(lancer(x, lame) == 0.0 and heros.alteration.has(LAME) and int(heros.mana) == 6 and not x[1].alteration.has(LAME), "la lame est posée sur le héros, sans dégâts")
	var tours := 0
	for _t in 8:
		Alterations.fin_de_tour(heros)
		Alterations.mise_a_jour(x[1], x[0])
		Alterations.fin_de_tour(x[1])
		Alterations.mise_a_jour(heros, x[0])
		tours += int(heros.alteration.has(LAME))
	verifier(tours == 4, "lame : %d tours" % tours)
	heros.magie = false
	verifier(Combat.est_bloquee_par_silence(lame, heros), "le silence bloque la lame")
	heros.magie = true
	var coup = heros.competence_de_base["Coup_de_poing"]
	var bilan := {"sans": 0.0, "avec": 0.0, V: 0, "affaiblissement": 0}
	for _i in 800:
		x = combat()
		bilan["sans"] += lancer(x, coup)
		x = combat()
		Alterations.appliquer_alterations(heros, LAME, heros, 100)
		bilan["avec"] += lancer(x, coup)
		for n in [V, "affaiblissement"]:
			bilan[n] += int(x[1].alteration.has(n))
	verifier(absf((bilan["avec"] - bilan["sans"]) / 800 - 7.5) < 0.6, "lame : +%s dégâts" % ((bilan["avec"] - bilan["sans"]) / 800))
	verifier(absf(bilan[V] / 800.0 - 0.25) < 0.06 and absf(bilan["affaiblissement"] / 800.0 - 0.25) < 0.06, "lame : malus %s" % bilan)
	x = combat()
	Alterations.appliquer_alterations(heros, LAME, heros, 100)
	var sort := 0.0
	for _i in 60:
		sort = maxf(sort, lancer(x, Competences.creer("Murmure_des_ombres", true)))
	verifier(sort <= 24, "un sort ne profite pas de la lame (%s)" % sort)
	# Grimoire, puis sauvegarde
	for classe in Sorts.NIVEAU_2["Souffle_du_chaos"]:
		var j := Personnage.nouveau()
		var fort = j.magies_disponibles.filter(func(m): return m.nom_classe == classe)[0]
		j.nouvelle_magie_a_apprendre = 1
		j.intelligence = 2
		verifier(not Sorts.peut_apprendre(j, fort), classe + " : demande le Souffle du chaos")
		j.apprendre_magie(j.magies_disponibles.filter(func(m): return m.nom_classe == "Souffle_du_chaos")[0])
		j.nouvelle_magie_a_apprendre = 1
		verifier(j.apprendre_magie(fort), "niveau 2 : " + classe)
		donjon.personnage = j
		for m in j.magies_apprises:  # partie d'avant : le Souffle coûtait des PV, Déchirure n'en coûtait pas
			m._d.erase("contrecoup")
			if m.nom_classe == "Souffle_du_chaos":
				m._d["contrecoup"] = {"chance": 0.25, "pv": 4}
		Sauvegarde.sauvegarder("essai_chaos", j, donjon)
		var relu = Sauvegarde.charger("essai_chaos")[0].magies_apprises
		verifier(relu.size() == 3 and relu.all(func(m): return (U.ga(m, "contrecoup", null) is Dictionary) == (m.nom_classe == "Dechirure_du_chaos")), classe + " relu d'une sauvegarde")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Sauvegarde.chemin("essai_chaos")))
	print("BILAN chaos : %d échec(s)" % echecs)
	quit(1 if echecs else 0)
