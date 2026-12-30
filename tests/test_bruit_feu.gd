extends SceneTree
## Demandes du 2026-12-29 : un combat fait 30 à 45 de bruit ; barre pleine deux fois dans la même salle : le geôlier ; cuisiner au foyer de la
## cuisine ; feu de camp avec du bois dans une salle qui a un feu, sinon silex et amadou.   Avec affichage : captures bruit_feu_*.
var echecs := 0
var nav
var donjon
var joueur


func verifier(ok: bool, quoi: String) -> void:
	if not ok:
		echecs += 1
		print("ÉCHEC : ", quoi)


func attendre(n: int) -> void:
	for _i in n:
		await process_frame


func capturer(nom: String) -> void:
	if DisplayServer.get_name() != "headless":
		await attendre(10)
		root.get_texture().get_image().save_png("res://tests/captures/bruit_feu_%s.png" % nom)


func ouvrir(id: String) -> void:
	donjon.salle_actuelle = [1, int(id)]
	if is_instance_valid(nav):
		nav.queue_free()
	Ecrans.pile.clear()
	Ecrans.menu_navigation(joueur, donjon)
	nav = Ecrans.pile[-1]
	await attendre(10)
	nav._hors_fenetre = false


func option(cle: String) -> Array:
	return nav.options_salle().filter(func(o): return o["cle"] == cle)


func _initialize() -> void:
	lancer()


func lancer() -> void:
	seed(12)
	var racine := Control.new()
	racine.size = Vector2(960, 540)
	root.add_child(racine)
	Ecrans.racine = racine
	Sauvegarde.reinitialiser_monde()
	joueur = Personnage.nouveau()
	joueur.points_de_vie_max = 100000
	joueur.points_de_vie = 100000
	donjon = Donjon.nouveau(joueur)
	Aventure.preparer_etage(donjon, 1)
	var salles: Dictionary = donjon.plan_donjon[1]
	for i in salles:
		salles[i]["presences"] = salles[i]["presences"].filter(func(p): return not p["genre"] in ["groupe", "porteur"])
	var libres: Array = Aventure.salles_pour_ennemis(donjon, 1).filter(func(i): return salles[i]["presences"].is_empty() and not salles[i].get("cachot", false) \
		and not Zones.sans_chasseurs(salles[i]) and not salles[i].get("boss", false))
	# Bruit
	var a: String = libres[0]
	await ouvrir(a)
	Ecrans.auto = true
	Combat.nouveau(joueur, null, [], donjon)
	var p := Aventure.nouveau_groupe(donjon, Aventure.meta(donjon, 1), 1, "")
	p["pacifique"] = false
	salles[a]["presences"].append(p)
	nav.salle_peinte.presences.ajouter_immobile(p)
	joueur._d["chance_de_toucher"] = 1.0
	await nav._contact(p)
	Ecrans.auto = false
	var b := int(salles[str(donjon.salle_actuelle[1])].get("bruit", 0))
	b = maxi(b, int(salles[a].get("bruit", 0)))
	verifier(b >= 30 and b <= 45, "bruit du combat : %d" % b)
	# Après un combat dans une salle déjà bruyante : 99 au plus (2026-12-30)
	for depart in [80, 100]:
		for i in salles:
			salles[i]["presences"] = salles[i]["presences"].filter(func(q): return not q["genre"] in ["groupe", "porteur"])
		await ouvrir(a)
		var autre := Aventure.nouveau_groupe(donjon, Aventure.meta(donjon, 1), 1, "")
		salles[a]["presences"].append(autre)
		nav.salle_peinte.presences.ajouter_immobile(autre)
		salles[a]["bruit"] = depart
		Ecrans.auto = true
		await nav._combattre(autre)
		Ecrans.auto = false
		var apres := int(salles[a]["bruit"])
		verifier(apres == 99 if depart == 80 else apres >= 30 and apres <= 45, "bruit %d, puis un combat : %d" % [depart, apres])
	for i in salles:
		salles[i]["presences"] = salles[i]["presences"].filter(func(q): return not q["genre"] in ["groupe", "porteur"])
	await ouvrir(a)
	# Silence au bout de 6 minutes de jeu hors menus, à partir du dernier bruit
	salles[a]["bruit"] = 0
	nav.faire_bruit(50)
	var debut := Marchand.temps(joueur)
	joueur._d["temps_hors_menus"] = debut + 355.0
	await attendre(3)
	verifier(int(salles[a]["bruit"]) == 50, "avant 6 minutes : le bruit reste")
	nav.faire_bruit(10)
	joueur._d["temps_hors_menus"] = debut + 365.0
	await attendre(3)
	verifier(int(salles[a]["bruit"]) == 60, "un nouveau bruit relance le compte")
	joueur._d["temps_hors_menus"] = debut + 720.0
	await attendre(3)
	verifier(int(salles[a]["bruit"]) == 0, "6 minutes après le dernier bruit : silence")
	# Les barres déjà remplies sont oubliées aussi : la suivante attire un ennemi, pas le geôlier
	salles[a].merge({"bruit": 0, "alertes": 1, "bruit_temps": Marchand.temps(joueur) - 350.0}, true)
	await attendre(3)
	verifier(int(salles[a]["alertes"]) == 1, "avant 6 minutes : l'alerte reste")
	joueur._d["temps_hors_menus"] = debut + 740.0
	await attendre(3)
	verifier(int(salles[a]["alertes"]) == 0, "silence : les alertes sont oubliées")
	var ancienne := {"bruit": 40}
	Fouille.calmer(ancienne, joueur)
	verifier(ancienne["bruit"] == 40 and ancienne.has("bruit_temps"), "ancienne partie : le compte commence")
	joueur._d["temps_hors_menus"] = debut
	for tour in 2:
		nav.passage_en_cours = true
		salles[a]["bruit"] = 100
		nav._finir_action("")
		for _k in 200:
			await process_frame
			if Ecrans.pile[-1] != nav:
				break
		var titre := String(Ecrans.pile[-1].titre) if Ecrans.pile[-1] != nav else ""
		print("barre pleine %d fois : %s" % [tour + 1, titre])
		verifier((titre == "Le geôlier") == (tour == 1), "tour %d : %s" % [tour + 1, titre])
		if tour == 0:  # on oublie cet ennemi : nouvelle ouverture de la salle
			Ecrans.pile[-1].queue_free()
			salles[a]["presences"] = []
			await ouvrir(a)
		else:
			await capturer("geolier")
	Ecrans.pile[-1].queue_free()
	verifier(int(salles[a]["alertes"]) == 2, "alertes retenues")
	# Feu
	for i in salles:
		salles[i]["presences"] = salles[i]["presences"].filter(func(q): return q["genre"] != "geolier")
	var image := func(i) -> String: return String(salles[i]["salle_peinte"]["image"])
	var claire: String = libres.filter(func(i): return Cuisine.salle_a_feu(image.call(i)))[0]
	var sombres: Array = salles.keys().filter(func(i): return not Cuisine.salle_a_feu(image.call(i)))
	joueur.inventaire = joueur.inventaire.filter(func(o): return not o.nom in ["Silex", "Amadou"])
	await ouvrir(claire)
	verifier(option("feux").is_empty() and option("cuisine").is_empty(), "sans bois : rien")
	joueur.inventaire.append(ObjetsDivers.depuis_catalogue("Morceau de bois"))
	if not sombres.is_empty():
		salles[sombres[0]]["presences"] = []
		await ouvrir(sombres[0])
		verifier(option("feux").is_empty(), "%s : pas de feu dans l'image, pas de silex" % image.call(sombres[0]))
	await ouvrir(claire)
	verifier(option("feux").size() == 1, "du bois et une torche : feu possible")
	await capturer("option")
	option("feux")[0]["faire"].call()
	await attendre(5)
	verifier(Ecrans.pile[-1] != nav and Cuisine.objet(joueur, "Morceau de bois") == null, "feu allumé, cuisine ouverte")
	for n in ["Viande crue", "Carotte", "Marmite", "Viande crue", "Silex", "Amadou"]:
		joueur.inventaire.append(ObjetsDivers.depuis_catalogue(n))
	await capturer("camp")
	await attendre(3)  # la liste des recettes suit le sac
	Ecrans.pile[-1].cuisiner_recette("Viande bouillie")
	verifier(Cuisine.objet(joueur, "Viande bouillie") != null, "bouilli sans eau")
	Ecrans.pile[-1].fermer()
	await attendre(3)
	verifier(option("cuisine").size() == 1 and nav.salle_peinte.feu_camp != null, "le feu brûle dans la salle")
	# Foyer de la cuisine
	var foyer: Array = salles.keys().filter(func(i): return image.call(i) == "bloc_cuisine_cuisine")
	verifier(foyer.size() == 1, "une cuisine")
	await ouvrir(foyer[0])
	verifier(option("cuisine").size() == 1, "cuisiner au foyer")
	await capturer("foyer")
	print("BILAN bruit et feu : %d échec(s)" % echecs)
	quit(1 if echecs else 0)
