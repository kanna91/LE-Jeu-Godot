extends SceneTree
## Codex réveillés par la bibliothécaire et squelettes simples en prison seulement (2026-12-29, demandes de l'utilisateur).
## « BILAN codex : 0 échec(s) ». Avec affichage : captures codex_*.
var echecs := 0


func verifier(ok: bool, quoi: String) -> void:
	if not ok:
		echecs += 1
		print("ÉCHEC : ", quoi)


func capturer(nom: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	for _i in 40:
		await process_frame
	root.get_texture().get_image().save_png("res://tests/captures/%s.png" % nom)


func _initialize() -> void:
	lancer()


func lancer() -> void:
	seed(5)
	var racine := Control.new()
	racine.size = Vector2(960, 540)
	root.add_child(racine)
	Ecrans.racine = racine
	await process_frame
	Sauvegarde.reinitialiser_monde()
	var j := Personnage.nouveau()
	var donjon := Donjon.nouveau(j)
	# Prix -> mana
	for cas in [[2, 0], [9, 0], [10, 1], [19, 1], [20, 2], [38, 3], [100, 10], [119, 10], [120, 11], [140, 12]]:
		verifier(Codex.mana_du_livre(cas[0]) == cas[1], "%d po : %d mana" % cas)
	# Rendus, réveillés, une seule fois
	for nom in [Codex.RESPIRE, Codex.CHAIR]:
		j.inventaire.append(ObjetsDivers.depuis_catalogue(nom))
		verifier(not Codex.actif(j, nom), nom + " endormi")
		var gain = ObjetsDivers.rendre_livre(j, nom)
		verifier(gain.nom == nom and Codex.actif(j, nom) and ObjetsDivers.etat_livre(j, nom) == "rendu", nom + " réveillé")
		verifier(ObjetsDivers.rendre_livre(j, nom) == null, nom + " : pas deux fois")
	# Manger
	for nom in ["Traité d'alchimie incomplète", "Almanach des lunes", "Loupe de lecture", "Codex du bourreau"]:
		j.inventaire.append(ObjetsDivers.depuis_catalogue(nom))
	var livres := Codex.livres_a_manger(j)
	verifier(livres.map(func(l): return l.nom) == ["Traité d'alchimie incomplète", "Almanach des lunes"], "livres ordinaires seulement")
	j.mana = 0
	Ecrans.menu_inventaire(j)
	await process_frame
	var inv = Ecrans.pile[-1]
	inv._ouvrir_codex(j.inventaire.filter(func(o): return o.nom == Codex.RESPIRE)[0])
	await process_frame
	await capturer("codex_respire")
	verifier(Ecrans.pile[-1].lignes.map(func(l): return l["actif"]) == [true, false], "livre à 2 po refusé")
	Ecrans.pile[-1].fermer(0)
	await process_frame
	await process_frame
	verifier(int(j.mana) == 3 and not livres[0] in j.inventaire, "30 po : 3 mana (%s)" % inv.message)
	# Paliers
	var messages := range(25).map(func(_k): return Codex.noter_victoire(j, "archer"))
	verifier(range(25).filter(func(k): return messages[k] != "") == [3, 8, 14, 21], "paliers à 4, 9, 15, 22")
	for _k in 5:
		Aventure.apres_victoire(donjon, {"genre": "groupe", "membres": [{"classe": "guerrier", "sous_classe": "lancier", "variante": "lancier"}]})
	verifier(Codex.victoires(j, "lancier") == 5, "victoire comptée après un combat")
	print(messages[8])
	inv._ouvrir_codex(j.inventaire.filter(func(o): return o.nom == Codex.CHAIR)[0])
	await process_frame
	await capturer("codex_chair")
	verifier(Ecrans.pile[-1].lignes.size() == 2, "deux pages")
	Ecrans.pile[-1].fermer(-1)
	await process_frame
	await process_frame
	inv.fermer()
	await process_frame
	# Dégâts : +4d2 (6 en moyenne) et −4 par attaque, même à plusieurs coups
	var g = Aventure.ennemis_de(donjon, {"id": 1, "genre": "groupe", "membres": [{"classe": "guerrier", "sous_classe": "archer",
		"variante": "archer", "image": "gobelin_defaut.png"}]})[0]
	var combat := Combat.nouveau(j, null, [g], donjon)
	verifier(Codex.palier(j, g) == 4 and Codex.palier(g, j) == 0, "palier 4 contre un archer")
	var codex = j.inventaire.filter(func(o): return o.nom == Codex.CHAIR)[0]
	for x in [[j, g, 6.0], [g, j, -4.0]]:
		x[0].chance_de_toucher = 5.0
		x[1].chance_esquive = 0.0
		x[1].armure = 0
		var c = x[0].competences[0] if x[0] == g else x[0].competence_de_base.values()[0]
		for n in [1, 2]:
			c.set("nombre_attaque", n)
			var fait := []
			var prevu := []
			for avec in [false, true]:
				if avec:
					j.inventaire.append(codex)
				else:
					j.inventaire.erase(codex)
				var total := 0.0
				for _k in 500:
					for y in [j, g]:
						y.points_de_vie_max = 100000
						y.points_de_vie = 100000
						y.points_d_action = 50
						y.mana = 1000
						y.alteration = {}
					combat.lancer(c, x[0], donjon, j, [x[1]])
					total += 100000 - x[1].points_de_vie
				fait.append(total / 500)
				prevu.append(Formules.degats_utilisation(x[0], c, x[1]))
			print("%s, %d coup(s) : %.1f → %.1f ; prévu %.1f → %.1f" % [c.nom, n, fait[0], fait[1], prevu[0], prevu[1]])
			verifier(absf(fait[1] - fait[0] - x[2]) < 1.3, "%s à %d coup(s) : écart %.1f" % [c.nom, n, fait[1] - fait[0]])
	# Sauvegarde
	Sauvegarde.sauvegarder("zz_codex", j, donjon)
	var relu = Sauvegarde.charger("zz_codex")[0]
	verifier(Codex.actif(relu, Codex.CHAIR) and Codex.victoires(relu, "archer") == 25, "gardé dans la sauvegarde")
	Sauvegarde.supprimer("zz_codex")
	# Squelettes simples : prison seulement
	var tirages := {}
	for zone in ["", "espace_ouvert", "prison", "crypte"]:
		tirages[zone] = {}
		for _k in 600:
			for mb in Aventure.membres(Aventure.nouveau_groupe(donjon, Aventure.meta(donjon, 1), 1, zone)):
				tirages[zone][mb["sous_classe"]] = tirages[zone].get(mb["sous_classe"], 0) + 1
	print(tirages)
	verifier(tirages["prison"].has("squelette") and not tirages["prison"].has("guerrier_squelette"), "prison : squelettes simples")
	for zone in ["", "espace_ouvert"]:
		verifier(tirages[zone].keys().all(func(s): return not s in Creatures.SQUELETTES), "pas de squelette dans « %s »" % zone)
	verifier(not tirages["crypte"].has("squelette") and tirages["crypte"].has("mage_squelette") and tirages["crypte"].has("guerrier_squelette"), "cryptes : versions avancées")
	var prison := {"salle_peinte": {"image": "couloir_prison1"}}
	var ailleurs := {"salle_peinte": {"image": "salle1"}}
	var p := {"genre": "groupe", "etat": "actif", "zone_ennemis": "prison", "membres": [Creatures.membre("squelette")]}
	verifier(not Aventure.interdite_a(prison, p) and Aventure.interdite_a(ailleurs, p), "il ne sort pas de la prison")
	# Ancienne partie
	for e in donjon.plan_donjon:
		PlanSalles.attribuer(donjon, int(e))
		for i in donjon.plan_donjon[e]:
			donjon.plan_donjon[e][i]["presences"] = [{"genre": "groupe", "etat": "actif", "membres": [Creatures.membre("squelette")]}]
		Aventure.ranger_squelettes(donjon, int(e))
		for i in donjon.plan_donjon[e]:
			var s: Dictionary = donjon.plan_donjon[e][i]
			var sorte := String(s["presences"][0]["membres"][0]["sous_classe"])
			var zone := Zones.zone_ennemis(s)
			verifier(sorte == "squelette" if zone == "prison" else (sorte == "guerrier_squelette" if zone == "crypte" else Zones.est_gobelin(sorte)), "%s : %s" % [zone, sorte])
	print("BILAN codex : %d échec(s)" % echecs)
	quit(1 if echecs else 0)
