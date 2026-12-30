extends SceneTree
## Le geôlier dans la navigation au menu (2026-12-28, demandes de l'utilisateur) : ronde, minuteur caché de 2 minutes, bruits,
## et les quatre choix (fuir, se cacher, l'affronter, se rendre) joués au clic. « BILAN geôlier : 0 échec(s) ».
##   godot --position 3000,3000 --fixed-fps 60 --path . -s tests/test_geolier.gd

var echecs := 0
var nav
var donjon
var joueur
var photos := {}


func _initialize() -> void:
	lancer()


func verifier(ok: bool, texte: String) -> void:
	print("ok " if ok else "ÉCHEC ", texte)
	echecs += 0 if ok else 1


func attendre(n: int) -> void:
	for _i in n:
		await process_frame


func capturer(nom: String) -> void:
	if DisplayServer.get_name() != "headless" and not photos.has(nom):
		photos[nom] = true
		await attendre(8)
		root.get_texture().get_image().save_png("res://tests/captures/" + nom + ".png")


func cliquer(ecran, cle: Array) -> bool:
	for z in ecran.zones:
		if z[0] == cle:
			ecran._traiter([{"type": "clic", "bouton": 1, "pos": z[1].get_center(), "double": false}])
			return true
	return false


func est(e, nom: String) -> bool:
	return e.get_script().resource_path.ends_with(nom)


func geolier() -> Array:
	return Aventure.geolier_proche(donjon)


## Nouvelle partie, héros dans une salle ordinaire ``mode`` ; pas d'autre ennemi sur l'étage.
func partie(graine: int) -> void:
	seed(graine)
	Sauvegarde.reinitialiser_monde()
	Statistiques.mort = false
	donjon = Donjon.nouveau(Personnage.nouveau())
	joueur = donjon.personnage
	Aventure.preparer_etage(donjon, 1)
	for i in donjon.plan_donjon[1]:
		donjon.plan_donjon[1][i]["presences"] = donjon.plan_donjon[1][i]["presences"].filter(func(p): return not p["genre"] in ["groupe", "porteur"])
		donjon.plan_donjon[1][i].erase("evenement")
	joueur.piece_or = 100


func ouvrir(id: String) -> void:
	donjon.salle_actuelle = [1, int(id)]
	if is_instance_valid(nav):
		nav.queue_free()
	Ecrans.pile.clear()
	Ecrans.menu_navigation(joueur, donjon)
	nav = Ecrans.pile[-1]
	await attendre(10)
	nav._hors_fenetre = false


## Salle ordinaire (ni refuge, ni boss) qui a une voisine ordinaire par une porte peinte : [salle, voisine].
func couple() -> Array:
	var salles: Dictionary = donjon.plan_donjon[1]
	for a in Aventure.salles_pour_ennemis(donjon, 1):
		for b in salles[a]["connections"]:
			if str(b) in Aventure.salles_pour_ennemis(donjon, 1) and not Zones.sans_chasseurs(salles[a]) and not Zones.sans_chasseurs(salles[str(b)]) \
					and PlanSalles.sortie_vers(salles[a], str(b)) >= 0 and PlanSalles.sortie_vers(salles[str(b)], a) >= 0:
				return [a, str(b)]
	return []


func placer_geolier(id: String) -> Dictionary:
	var g: Array = geolier()
	Aventure._deplacer(donjon.plan_donjon[1], g[0], id)
	return g[0]


## Attend le dialogue du geôlier et clique le choix ``k``, puis joue jusqu'à ce que la main revienne. ``combat`` : action de combat.
func choisir(k: int, combat := "") -> int:
	var choisi := false
	var tours := 0
	for _i in 4000:
		await process_frame
		var e = Ecrans.pile[-1]
		if e == nav:
			if choisi and not nav.passage_en_cours and not nav._occupe:
				return tours
			continue
		if est(e, "ecran_dialogue.gd"):
			await attendre(4)
			if not choisi:
				await capturer("89_geolier_choix")
				verifier(e.choix.size() == 4, "quatre choix : %s" % [e.choix]) if not photos.has("choix") else null
				photos["choix"] = true
			cliquer(e, ["choix", 0 if choisi else k])
			choisi = true
			await attendre(4)
		elif est(e, "menu_combat.gd"):
			await attendre(20)
			await capturer("90_geolier_combat")
			if not is_instance_valid(e) or Ecrans.pile[-1] != e:
				continue
			if e.competence_en_cours != null:
				cliquer(e, ["ennemi", e.combat.ennemis[0].get_instance_id()])
			elif cliquer(e, ["action", combat]):
				tours += 1
	return -1


func lancer() -> void:
	var racine := Control.new()
	racine.size = Vector2(960, 540)
	root.add_child(racine)
	Ecrans.racine = racine
	# 1. Ronde : 60 parties de 120 changements de salle au hasard
	var proches := 0
	var croises := 0
	var pas := 0
	var faute := 0
	for k in 60:
		partie(k)
		if k == 0:
			verifier(Aventure.chasseurs(donjon, 1).filter(func(c): return c[0]["genre"] == "geolier").size() == 1, "un seul geôlier")
		var ici := ""
		for i in donjon.plan_donjon[1]:
			if donjon.plan_donjon[1][i].get("depart", false):
				ici = i
		for _p in 120:
			var libres: Array = donjon.plan_donjon[1][ici]["connections"].filter(func(v): return not donjon.plan_donjon[1][str(v)].get("verrouillee", false))
			ici = str(libres.pick_random())
			donjon.salle_actuelle = [1, int(ici)]
			pas += 1
			var tombe: bool = not Aventure.geolier_ici(donjon).is_empty()
			if tombe:
				croises += 1
				Aventure.eloigner_geolier(donjon, Aventure.geolier_ici(donjon))
			Aventure.ronde_geoliers(donjon)
			var g := geolier()
			var s: Dictionary = donjon.plan_donjon[1][g[1]]
			if g[2] == 0 and not tombe or Zones.refuge(s) or s.get("boss", false) or Zones.sans_chasseurs(s):
				faute += 1
			if g[2] == 1:
				proches += 1
	print("Ronde : sur %d changements de salle, derrière une porte %.0f %%, croisé en marchant au hasard %.0f %%" % [pas, 100.0 * proches / pas, 100.0 * croises / pas])
	verifier(faute == 0, "il n'entre jamais chez le héros, ni dans un refuge, le jardin ou la salle du boss (%d)" % faute)
	verifier(proches > pas * 0.05 and proches < pas * 0.6, "on l'entend de temps en temps")
	# 2. Minuteur
	partie(3)
	var c := couple()
	await ouvrir(c[0])
	verifier(nav.minuteur < 1.0, "minuteur à zéro en arrivant")
	nav.minuteur = nav.MINUTEUR_PAS - 0.1
	await attendre(20)
	verifier("pas lourds résonnent" in nav.message_nav and Sons.dernier == "pas_lourds", "1 min 20 : des pas")
	nav.minuteur = nav.MINUTEUR_CLES - 0.1
	await attendre(20)
	verifier("clés tintent, tout près" in nav.message_nav and Sons.dernier == "cles", "1 min 45 : des clés")
	nav._hors_fenetre = true
	nav.minuteur = nav.MINUTEUR_GEOLIER - 0.05
	await attendre(30)
	verifier(Ecrans.pile[-1] == nav and nav.minuteur < nav.MINUTEUR_GEOLIER, "arrêté quand la fenêtre n'est pas devant")
	nav._hors_fenetre = false
	nav.minuteur = 50.0
	nav._traiter([{"type": "touche", "touche": KEY_J, "mod": 0, "texte": "j"}])
	await attendre(40)
	if Ecrans.pile[-1] != nav:
		verifier(nav.minuteur < 50.5, "arrêté dans le journal")
		Ecrans.pile[-1].fermer()
		await attendre(10)
	placer_geolier(geolier()[1])
	nav.minuteur = 60.0
	geolier()[0]["calme"] = 99
	await nav._franchir(c[1], PlanSalles.sortie_vers(donjon.plan_donjon[1][c[0]], c[1]))
	verifier(nav.minuteur < 1.0, "remis à zéro en changeant de salle")
	for id in donjon.plan_donjon[1]:
		if Zones.refuge(donjon.plan_donjon[1][id]):
			await ouvrir(id)
			nav.minuteur = nav.MINUTEUR_GEOLIER - 0.05
			await attendre(30)
			verifier(Ecrans.pile[-1] == nav, "personne ne vient dans un refuge")
			break
	# 3. Fuir et se cacher : réussis et ratés
	var vus := {}
	for k in 40:
		if vus.size() == 4:
			break
		partie(100 + k)
		c = couple()
		await ouvrir(c[0])
		donjon._d["chemin"] = [[1, int(c[1])]]
		joueur._d["points_de_vie"] = joueur.points_de_vie_max
		nav.minuteur = nav.MINUTEUR_GEOLIER - 0.05
		var cache := k % 2 == 1
		verifier(await choisir(1 if cache else 0) >= 0, "partie %d : la main revient" % k) if vus.is_empty() else await choisir(1 if cache else 0)
		var en_prison: bool = int(joueur.statistiques.get("captures", 0)) > 0 or donjon.plan_donjon[1][str(donjon.salle_actuelle[1])].has("prison")
		var cle := ("cache " if cache else "fuite ") + ("ratée" if en_prison else "réussie")
		if vus.has(cle):
			continue
		vus[cle] = true
		match cle:
			"fuite réussie":
				verifier(donjon.salle_actuelle == [1, int(c[1])] and geolier()[1] == c[0], "fuite réussie : salle précédente, il reste derrière")
				verifier(nav.options_salle().any(func(o): return String(o["detail"]).ends_with("des pas !")), "sa porte est signalée")
				await capturer("91_geolier_derriere_la_porte")
			"fuite ratée":
				verifier(joueur.piece_or == 0 and joueur.points_de_vie == joueur.points_de_vie_max, "fuite ratée : prison sans coups")
			"cache réussie":
				verifier(donjon.salle_actuelle == [1, int(c[0])] and geolier()[2] == 1 and joueur.piece_or == 100 and nav.minuteur < 5.0, "caché : il repart à côté, minuteur à zéro")
			"cache ratée":
				var coffre := 0
				for i in donjon.plan_donjon[1]:
					for p in donjon.plan_donjon[1][i]["presences"]:
						if p.get("sous") == "coffre_confisque":
							coffre += int(p["or"])
				verifier(coffre == 50, "caché, raté : moitié de l'or perdue (%d au coffre)" % coffre)
				verifier(joueur.points_de_vie < joueur.points_de_vie_max * 0.8 and joueur.points_de_vie >= 1, "caché, raté : roué de coups (%d PV)" % joueur.points_de_vie)
	verifier(vus.size() == 4, "fuite et cachette, réussies et ratées : %s" % [vus.keys()])
	# 4. L'affronter : une seule action, puis la prison ; ses blessures restent
	partie(200)
	c = couple()
	await ouvrir(c[0])
	var g := placer_geolier(c[1])
	var action: String = Combat.nouveau(joueur, null, [], donjon).attaques_de_base()[0]
	var pv := float(joueur.points_de_vie)
	joueur._d["points_d_action_max"] = 3
	joueur._d["points_d_action"] = 3
	var coups := int(joueur.statistiques.get("competences_utilisees", 0))
	nav._franchir(c[1], PlanSalles.sortie_vers(donjon.plan_donjon[1][c[0]], c[1]))
	verifier(await choisir(2, action) >= 1, "tomber sur lui, l'affronter")
	coups = int(joueur.statistiques.get("competences_utilisees", 0)) - coups
	verifier(coups == 1, "une seule action, même avec 3 PA (%d)" % coups)
	verifier(donjon.plan_donjon[1][str(donjon.salle_actuelle[1])].has("prison"), "puis la prison")
	verifier(joueur.points_de_vie >= pv, "il ne frappe pas")
	print("PV du geôlier après une action : ", g.get("pv"))
	verifier(int(g["pv"]) <= Aventure.GEOLIER_PV and g["etat"] == "actif", "ses blessures restent")
	# Vaincu
	partie(201)
	c = couple()
	await ouvrir(c[0])
	g = placer_geolier(c[1])
	verifier(Aventure.creer_geolier(donjon, {}).points_de_vie == 380 and Aventure.creer_geolier(donjon, {"pv": 50}).points_de_vie == 350, "380 PV ; blessé de 30 avant : 350")
	g["pv"] = 1
	g["pv_max"] = Aventure.GEOLIER_PV
	joueur._d["précision"] = 1000
	for _essai in 8:
		if g["etat"] != "actif":
			break
		await ouvrir(c[0])
		placer_geolier(c[1])
		nav._franchir(c[1], PlanSalles.sortie_vers(donjon.plan_donjon[1][c[0]], c[1]))
		await choisir(2, Combat.nouveau(joueur, null, [], donjon).attaques_de_base()[0])
	verifier(g["etat"] == "vaincu" and int(joueur.cles) == 1 and not Aventure.geolier_peut_venir(donjon), "vaincu : une clé, et plus de geôlier")
	# Anciennes parties : trois geôliers, un seul reste
	partie(203)
	for _k in 2:
		Aventure.ajouter_menace(donjon, 1, "geolier")
	await ouvrir(couple()[0])
	verifier(Aventure.chasseurs(donjon, 1).filter(func(x): return x[0]["genre"] == "geolier").size() == 1, "ancienne partie : un seul geôlier reste")
	# 5. Se rendre : rien de perdu
	partie(202)
	c = couple()
	await ouvrir(c[0])
	for _o in 12:
		joueur.recevoir_objet(ObjetsDivers.depuis_catalogue("Gobelet en fer"))
	var nombre: int = joueur.inventaire.size() + joueur.equipements.values().filter(func(o): return o != null).size()
	nav.minuteur = nav.MINUTEUR_GEOLIER - 0.05
	await choisir(3)
	var rendus := 0
	for i in donjon.plan_donjon[1]:
		for p in donjon.plan_donjon[1][i]["presences"]:
			verifier(p["genre"] != "porteur", "se rendre : pas de porteur") if p["genre"] == "porteur" else null
			if p.get("sous") == "coffre_confisque":
				rendus = p["objets"].size()
				verifier(int(p["or"]) == 100, "se rendre : tout l'or au coffre")
	verifier(rendus + joueur.inventaire.size() == nombre, "se rendre : tous les objets au coffre (%d sur %d)" % [rendus, nombre])
	print("BILAN geôlier : %d échec(s)" % echecs)
	quit(1 if echecs else 0)
