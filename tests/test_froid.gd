extends SceneTree
## Froid (2026-12-28, demande de l'utilisateur) : crans de Frisson, gel d'un tour, endurcissement, et les trois niveaux 2 de Givre.
##   godot --headless --fixed-fps 60 --path . -s tests/test_froid.gd   → « BILAN froid : 0 échec(s) »

var echecs := 0
var heros
var donjon


func verifier(condition: bool, cas: String) -> void:
	if not condition:
		echecs += 1
		print("ÉCHEC " + cas)


func ennemi():
	var e = Aventure.ennemis_de(donjon, {"id": 1, "genre": "groupe", "nombre": 1, "elite": false, "membres": [Zones.membre("lancier")]})[0]
	e.points_de_vie_max = 9999
	e.points_de_vie = 9999
	e.chance_esquive = -5.0
	return e


## Combat neuf où le héros peut agir plusieurs fois sans que l'ennemi joue.
func combat(e) -> Combat:
	Alterations.retirer_tout(heros)
	Alterations.acteur = null
	heros.points_de_vie = heros.points_de_vie_max
	var c := Combat.nouveau(heros, null, [e], donjon)
	c._d["une_action"] = false
	return c


func lancer(c, e, classe: String) -> float:
	heros.mana = 10
	heros.points_d_action = 5
	Alterations.acteur = heros
	var avant: float = e.points_de_vie
	c.infliger_degats(heros, Competences.creer(classe, true), e, heros)
	return avant - e.points_de_vie


func _initialize() -> void:
	seed(12)
	Ecrans.auto = true
	Sauvegarde.reinitialiser_monde()
	heros = Personnage.nouveau()
	heros.chance_de_toucher = 5.0
	donjon = Donjon.nouveau(heros)
	# Réglages
	var attendus := {"Givre": [2, {"frisson": 100, "vulnérabilité au froid": 10}, 12.0], "Etreinte_de_glace": [4, {"frisson": 100, "vulnérabilité au froid": 80}, 15.0],
		"Brise_glace": [4, {}, 12.0], "Armure_de_givre": [4, {"frisson": 100}, 12.0]}
	for classe in attendus:
		var s = Competences.creer(classe, true)
		var moyenne := 0.0
		for d in Formules.des_competence(heros, s, "froid"):
			moyenne += d[0] * (d[1] + 1) / 2.0
		verifier(int(s.cout_mana) == attendus[classe][0] and is_equal_approx(moyenne, attendus[classe][2]), "%s : %s mana, %s dégâts" % [classe, s.cout_mana, moyenne])
		verifier(s.type_alteration.size() == attendus[classe][1].size() and attendus[classe][1].keys().all(func(n): return is_equal_approx(float(s.type_alteration.get(n, 0)), attendus[classe][1][n])), "%s : %s" % [classe, s.type_alteration])
	verifier(not Competences.creer("Givre_mineur", true).type_alteration.has("frisson"), "les ennemis gardent leur Givre mineur")
	# Trois Givre : 1, 2 crans, puis gel ; dégâts de l'ennemi -8 % par cran
	var e = ennemi()
	var c := combat(e)
	for k in [1, 2]:
		lancer(c, e, "Givre")
		Alterations.retirer(e, "vulnérabilité au froid")
		verifier(Alterations.crans_de_froid(e) == k and is_equal_approx(Alterations.modificateur_degats(e, heros), 1.0 - 0.08 * k), "%d cran(s) : x%s" % [k, Alterations.modificateur_degats(e, heros)])
	lancer(c, e, "Givre")
	verifier(e.alteration.has("gel") and Alterations.crans_de_froid(e) == 0 and e.alteration.has("endurci au froid"), "3e cran : gel (%s)" % [e.alteration.keys()])
	# Un seul tour perdu, puis 3 tours sans Frisson
	var perdus := 0
	var insensible := 0
	for tour in 6:
		if tour > 0:
			lancer(c, e, "Givre")
			insensible += int(Alterations.crans_de_froid(e) == 0)
			if Alterations.crans_de_froid(e) > 0:
				break
		Alterations.fin_de_tour(heros)
		e.restaurer_points_d_action()
		Alterations.mise_a_jour(e, c)
		perdus += int(e.points_d_action <= 0)
		Alterations.fin_de_tour(e)
	verifier(perdus == 1 and insensible == 3, "un tour perdu (%d), 3 tours endurci (%d)" % [perdus, insensible])
	# Étreinte : 2 crans ; avec un Givre, gel
	e = ennemi()
	c = combat(e)
	lancer(c, e, "Etreinte_de_glace")
	verifier(Alterations.crans_de_froid(e) == 2, "Étreinte : 2 crans")
	lancer(c, e, "Givre")
	verifier(e.alteration.has("gel"), "Étreinte puis Givre : gel")
	# Brise-glace : 12, puis +6 par cran, qu'il consomme
	var moyennes := []
	for crans in 3:
		var total := 0.0
		for _k in 600:
			e = ennemi()
			c = combat(e)
			if crans > 0:
				Alterations.appliquer_alterations(e, "frisson", heros, 100, crans)
			if _k == 0:
				var vue := 0.0
				for x in Formules.estimer_degats(heros, Competences.creer("Brise_glace"), e, false):
					vue += x[2]
				moyennes.append(vue)
			total += lancer(c, e, "Brise_glace")
			verifier(Alterations.crans_de_froid(e) == 0, "Brise-glace consomme les crans")
		moyennes.append(total / 600)
	print("Brise-glace, prévu et mesuré pour 0, 1, 2 crans : ", moyennes)
	verifier(moyennes[4] > moyennes[2] and moyennes[2] > moyennes[0] and is_equal_approx(moyennes[4] - moyennes[2], moyennes[2] - moyennes[0]), "prévision : autant par cran")
	verifier(absf((moyennes[5] - moyennes[1]) / moyennes[1] - 1.0) < 0.2, "2 crans : le double de dégâts (%s)" % [moyennes])
	# Armure de givre : 12 dégâts absorbés, 1 cran par tour où l'on est frappé, même brisée ; vulnérabilité une fois sur quatre
	var vulnerables := 0
	for k in 400:
		e = ennemi()
		c = combat(e)
		lancer(c, e, "Armure_de_givre")
		verifier(Alterations.crans_de_froid(e) == 1 and heros.alteration.has("armure de givre"), "Armure : 1 cran et l'armure")
		Alterations.fin_de_tour(heros)
		Alterations.acteur = e
		if k == 0:
			verifier(is_equal_approx(Alterations.absorber(heros, 25.0), 13.0) and heros.alteration.has("armure de givre"), "12 absorbés, l'armure mord encore")
		Alterations.riposter(heros, e)
		Alterations.riposter(heros, e)
		verifier(Alterations.crans_de_froid(e) == 2, "un seul cran par tour (%d)" % Alterations.crans_de_froid(e))
		vulnerables += int(e.alteration.has("vulnérabilité au froid"))
	verifier(absf(vulnerables / 400.0 - 0.25) < 0.08, "vulnérabilité : %d sur 400" % vulnerables)
	# Frappé pour de bon par l'ennemi, en combat
	e = ennemi()
	e.chance_de_toucher = 5.0
	c = combat(e)
	Alterations.appliquer_alterations(heros, "armure de givre", heros, 100)
	c.tour_ennemis()
	verifier(Alterations.crans_de_froid(e) >= 1, "l'ennemi qui frappe prend un cran")
	# Choix de niveau 2
	var j := Personnage.nouveau()
	j.apprendre_magie(j.magies_disponibles.filter(func(m): return m.nom_classe == "Givre")[0])
	j.nouvelle_magie_a_apprendre = 1
	j.sagesse = 2
	verifier(j.apprendre_magie(j.magies_disponibles.filter(func(m): return m.nom_classe == "Brise_glace")[0]) and int(j.nouvelle_magie_a_apprendre) == 0, "niveau 2 de Givre pour 1 point")
	donjon.personnage = j
	Sauvegarde.sauvegarder("essai_froid", j, donjon)
	var relu = Sauvegarde.charger("essai_froid")[0].magies_apprises.filter(func(m): return m.nom_classe == "Brise_glace")
	verifier(relu.size() == 1 and relu[0].degats_par_frisson == [4, 2], "Brise-glace relu d'une sauvegarde")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Sauvegarde.chemin("essai_froid")))
	print("BILAN froid : %d échec(s)" % echecs)
	quit(1 if echecs else 0)
