extends SceneTree
## Squelettes refaits (2026-11-06) : guerrier, mage, élémentaliste et squelette invoqué. Création (PV, dés, défenses,
## compétences), groupes des cryptes (guerriers, mages et élémentalistes seulement là), invocation en combat (2 au plus
## par invocateur, poussière à la mort de l'invocateur, ni tué compté ni butin), sorts de l'élémentaliste.
## « BILAN squelettes : 0 échec(s) ».   godot --headless --path . -s tests/test_squelettes.gd

var echecs := 0


func verifier(c: bool, cas: String) -> void:
	if not c:
		echecs += 1
	print(("ok " if c else "ÉCHEC ") + cas)


func _initialize() -> void:
	seed(11)
	Sauvegarde.reinitialiser_monde()
	var heros := Personnage.nouveau()
	var donjon := Donjon.nouveau(heros)
	# Création
	for sorte in ["guerrier_squelette", "mage_squelette", "elementaliste_squelette", "squelette_invoque"]:
		var e := Creatures.creer(donjon, sorte)
		print("%s : PV %d, compétences %s" % [e.nom, e.points_de_vie_max, e.competences.map(func(c): return c.nom_classe)])
		verifier(Degats.degats_subis(e, "contondant", 20.0) > 27.0 and Degats.degats_subis(e, "perforant", 20.0) < 17.0,
			"%s : faible au contondant, résiste au perforant" % e.nom)
		verifier(ResourceLoader.exists("res://images/gobelins/" + str(e.image)), "%s : image %s" % [e.nom, e.image])
	var g := Creatures.creer(donjon, "guerrier_squelette")
	var pv_g: Array = DonneesEnnemis.sorte("guerrier_squelette")["pv"]  # réglés dans l'éditeur (80 depuis le 2026-11-06)
	verifier(g.points_de_vie_max >= float(pv_g[0]) - 2 and g.points_de_vie_max <= float(pv_g[1]) + 2
		and g.competences[0].nom_classe == "Coup_d_epee_mineur" and g.competences[0].nom == "Coup d'épée", "guerrier squelette : PV de l'éditeur %s, Coup d'épée" % [pv_g])
	# Un seul Coup d'épée à 3d2 pour tous (2026-12-29) ; la Force donne les dés d'avant : 6d2, 4d2, 3d2, et 3d2 pour la Botte secrète du geôlier
	for cas in [[g, "Coup_d_epee_mineur", 9.0], [Creatures.creer(donjon, "squelette"), "Coup_d_epee_mineur", 6.0],
			[Creatures.creer(donjon, "squelette_invoque"), "Coup_d_epee_mineur", 4.5],
			[Creatures.creer(donjon, "guerrier_squelette", "guerrier_squelette_agressif"), "Coup_d_epee_mineur", 9.0],
			[Creatures.creer(donjon, "guerrier_squelette", "guerrier_squelette_solide"), "Coup_d_epee_mineur", 9.0],
			[Aventure.creer_geolier(donjon, {}), "Coup_d_epee_mineur", 6.0], [Aventure.creer_geolier(donjon, {}), "Botte_secrete", 4.5]]:
		var coup = cas[0]._competence(cas[1])
		var type: String = "contondant" if cas[0].nom == "Geôlier" else "tranchant"
		verifier(coup.type_degats == [type], "%s, %s : %s" % [cas[0].nom, coup.nom, coup.type_degats])
		verifier(is_equal_approx(Formules.valeur_jet(cas[0], coup, type, true), cas[2]),
			"%s, %s : %s de moyenne au lieu de %s" % [cas[0].nom, coup.nom, Formules.valeur_jet(cas[0], coup, type, true), cas[2]])
	verifier(Aventure.creer_imbattable(donjon).force == 0, "le Chevalier de la mort n'a pas de Force en plus")
	for ancien in Competences.REUNIES:
		verifier(Competences.existe(ancien) and Competences.creer(ancien).nom_classe == Competences.REUNIES[ancien], "ancienne partie : " + ancien)
	# Les dés des créatures sont ceux de leur compétence dans l'éditeur (2026-11-15, plus de dés fixes)
	var sq := Creatures.creer(donjon, "squelette")
	sq.competences[0]._d["des_degats"] = {"tranchant": [7, 2]}
	verifier(Formules.des_type(sq, "tranchant", sq.competences[0]) == [[7, 2]], "squelette : les dés réglés dans l'éditeur sont joués")
	var loup := Creatures.creer(donjon, "loup")
	verifier(loup.competences[0].nom_classe == "Morsure" and loup.competences[0].type_degats == ["perforant"]
		and Formules.des_type(loup, "perforant", loup.competences[0]) == [[4, 2]], "loup : Morsure 4d2 perforant")
	var inv := Creatures.creer(donjon, "squelette_invoque")
	verifier(inv.points_de_vie_max <= 32 and Formules.des_type(inv, "tranchant", inv.competences[0]) == [[3, 2]],
		"squelette invoqué : 30 PV, 3d2 tranchant")
	var mage := Creatures.creer(donjon, "mage_squelette")
	verifier(mage.competences.any(func(c): return c.nom_classe == "Invocation_squelette")
		and mage.competences.any(func(c): return c.nom_classe == "Trait_des_Ombres"), "mage squelette : invocation et sorts d'ombre")
	var elem := Creatures.creer(donjon, "elementaliste_squelette")
	var noms_elem: Array = elem.competences.map(func(c): return c.nom_classe)
	verifier("Boule_de_feu_mineure" in noms_elem and "Enflammer" in noms_elem and not "Givre_mineur" in noms_elem,
		"élémentaliste du feu : Boule de feu mineure et Enflammer")
	elem = Creatures.creer(donjon, "elementaliste_squelette", "elementaliste_squelette_froid")
	var givre = elem.competences.filter(func(c): return c.nom_classe == "Givre_mineur")[0]
	verifier(Formules.des_type(elem, "froid", givre) == [[5, 2]] and givre.nom == "Givre mineur", "élémentaliste : Givre mineur à 5d2")
	# Groupes : cryptes (guerriers, mages, élémentalistes) et reste de l'étage (aucun)
	var m := {"prochain_id": 1}
	var vus := {}
	var hors_cryptes := {}
	var mages_par_groupe_max := 0
	for i in 2000:
		var gr := Aventure.nouveau_groupe(donjon, m, 2, "crypte")
		gr["nombre"] = 3
		gr["elite"] = false
		var mb := Aventure.membres(gr)
		var n_mages := 0
		for x in mb:
			vus[x["sous_classe"]] = vus.get(x["sous_classe"], 0) + 1
			if x["sous_classe"] in ["mage_squelette", "elementaliste_squelette"]:
				n_mages += 1
		mages_par_groupe_max = maxi(mages_par_groupe_max, n_mages)
		if i == 0:
			verifier(gr.get("vitesse_poursuite", 0.0) == Aventure.VITESSE_SQUELETTES, "groupe des cryptes lent")
		var dehors := Aventure.nouveau_groupe(donjon, m, 2)
		for x in Aventure.membres(dehors):
			hors_cryptes[x["sous_classe"]] = true
	print("cryptes (2000 groupes de 3) : %s ; hors cryptes : %s" % [vus, hors_cryptes.keys()])
	verifier(vus.get("guerrier_squelette", 0) > 800 and not vus.has("squelette"), "cryptes : plus de squelettes simples (2026-12-29)")
	verifier(vus.get("mage_squelette", 0) > 350 and vus.get("mage_squelette", 0) < 650, "cryptes : un mage dans ≈ 25 % des groupes")
	verifier(vus.get("elementaliste_squelette", 0) > 300 and vus.get("elementaliste_squelette", 0) < 650, "cryptes : un élémentaliste dans ≈ 19 % des groupes (1 contre 1 : 25 % de ceux sans mage)")
	verifier(mages_par_groupe_max <= 2 and not vus.has("squelette_invoque"), "au plus un mage et un élémentaliste, jamais d'invoqué posé")
	for s in ["guerrier_squelette", "mage_squelette", "elementaliste_squelette", "squelette_invoque"]:
		verifier(not hors_cryptes.has(s), "%s : jamais hors des cryptes" % s)
	# Invocation en combat (coupée depuis le 2026-12-28 : 1 contre 1 ; remise ici pour la vérifier)
	Combat.INVOCATIONS_MAX = 2
	heros.points_de_vie_max = 9999
	heros.points_de_vie = 9999
	var mage2 := Creatures.creer(donjon, "mage_squelette")
	mage2.mana = 999
	var combat := Combat.nouveau(heros, null, [mage2], donjon)
	var invocation = mage2.competences.filter(func(c): return c.nom_classe == "Invocation_squelette")[0]
	for k in 3:
		mage2.points_d_action = 1
		combat.lancer(invocation, mage2, donjon, heros)
	var invoques: Array = combat.ennemis.filter(func(e): return U.ga(e, "invocateur", null) == mage2)
	verifier(invoques.size() == 2 and combat.ennemis.size() == 3, "invocation : 2 squelettes au plus (%d)" % invoques.size())
	verifier(invoques.all(func(e): return e.sous_classe == "squelette_invoque" and e.est_vivant()), "invocation : squelettes invoqués en vie")
	verifier(mage2.mana < 999, "invocation : mana payé")
	var ia := mage2.choisir_par_regles(DonneesEnnemis.ia_de("mage_squelette"), heros, donjon)
	verifier(ia[0] == null or ia[0].nom_classe != "Invocation_squelette", "IA : pas d'invocation avec déjà 2 squelettes")
	mage2.points_de_vie = 0
	combat.verification_des_vivants()
	verifier(invoques.all(func(e): return not e.est_vivant()), "mort du mage : ses squelettes tombent en poussière")
	verifier(combat.ennemis.is_empty(), "combat gagné (plus personne)")
	# Un tour entier d'IA : le mage invoque (règle à 60 %) sur plusieurs essais
	var a_invoque := false
	for essai in 20:
		var m3 := Creatures.creer(donjon, "mage_squelette")
		m3.mana = 50
		var c3 := Combat.nouveau(heros, null, [m3], donjon)
		m3.points_d_action = 1
		m3.mecanique_ennemis(heros, donjon, c3)
		if c3.ennemis.size() > 1:
			a_invoque = true
			break
	verifier(a_invoque, "IA : le mage squelette invoque pendant son tour")
	print("BILAN squelettes : %d échec(s)" % echecs)
	quit()
