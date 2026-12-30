extends SceneTree
## Salles de soins : toujours une image « fontaine de vie », nulle part ailleurs ; on y entre de tous les côtés ; ancienne partie rhabillée ;
## boire à la source. Avec affichage : captures fontaine_*.
var echecs := 0
var nav


func verifier(ok: bool, quoi: String) -> void:
	if not ok:
		echecs += 1
		print("ÉCHEC : ", quoi)


func capturer(nom: String) -> void:
	for _i in 12:
		await process_frame
	if DisplayServer.get_name() != "headless":
		root.get_texture().get_image().save_png("res://tests/captures/fontaine_%s.png" % nom)


func ouvrir(joueur, donjon, id: String) -> void:
	donjon.salle_actuelle = [1, int(id)]
	if is_instance_valid(nav):
		nav.queue_free()
	Ecrans.pile.clear()
	Ecrans.menu_navigation(joueur, donjon)
	nav = Ecrans.pile[-1]
	for _i in 10:
		await process_frame
	nav._hors_fenetre = false


func _initialize() -> void:
	lancer()


func lancer() -> void:
	var racine := Control.new()
	racine.size = Vector2(960, 540)
	root.add_child(racine)
	Ecrans.racine = racine
	var joueur
	var donjon
	var soin := ""
	for graine in 4:
		seed(graine)
		Sauvegarde.reinitialiser_monde()
		joueur = Personnage.nouveau()
		donjon = Donjon.nouveau(joueur)
		Aventure.preparer_etage(donjon, 1)
		var salles: Dictionary = donjon.plan_donjon[1]
		var trouvees := 0
		for i in salles:
			var info: Dictionary = salles[i]["salle_peinte"]
			var est := PlanSalles.est_soin(salles[i])
			verifier(est == PlanSalles.est_fontaine(info["image"]), "salle %s : %s" % [i, info["image"]])
			if est:
				trouvees += 1
				soin = i
				verifier(info["sans_porte"].is_empty(), "une porte vers la voisine : %s" % info)
		verifier(trouvees >= 1, "une salle de soins")
		# Ancienne partie : une salle de soins avec une image ordinaire est rhabillée, les autres restent
		var avant := {}
		for i in salles:
			avant[i] = salles[i]["salle_peinte"].duplicate(true)
		var autre: String = PlanSalles.images().keys().filter(func(x): return not PlanSalles.reservee(x))[0]
		salles[soin]["salle_peinte"] = {"v": PlanSalles.VERSION, "image": autre, "miroir": false, "sorties": range(PlanSalles.images()[autre].size()).map(func(_x): return null)}
		PlanSalles.attribuer(donjon, 1)
		verifier(PlanSalles.est_fontaine(salles[soin]["salle_peinte"]["image"]), "ancienne partie : fontaine")
		for i in salles:
			verifier(i == soin or salles[i]["salle_peinte"] == avant[i], "ancienne partie : la salle %s ne change pas" % i)
	# Chaque image, une voisine de chaque côté : le héros entre sur le sol
	verifier(PlanSalles.images().keys().filter(func(i): return PlanSalles.est_fontaine(i)) == ["fontaine3"], "une seule image de fontaine")
	var salle := SallePeinte.new()
	racine.add_child(salle)
	for image in ["fontaine3"]:
		for miroir in [false, true]:
			for cote in [Vector2i(0, 1), Vector2i(0, -1), Vector2i(-1, 0), Vector2i(1, 0)]:
				verifier(PlanSalles.directions(image, miroir).any(func(d): return PlanSalles.absolue(d, PlanSalles.FACE) == cote), "%s : côté %s" % [image, cote])
			for k in PlanSalles.images()[image].size():
				salle.charger(image, k, miroir)
				verifier(salle.libre(salle.heros.position), "%s, entrée %d : sur le sol" % [image, k])
				if not miroir:
					await capturer("%s_%d" % [image, k])
		verifier(Cuisine.salle_a_feu(image), image + " : du feu dans l'image")
	salle.queue_free()
	# Boire
	donjon.plan_donjon[1][soin]["presences"] = []
	await ouvrir(joueur, donjon, soin)
	await capturer("salle")
	var boire: Array = nav.options_salle().filter(func(o): return o["cle"] == "action_salle")
	verifier(boire.size() == 1, "Boire à la source")
	joueur.points_de_vie = 1
	donjon.salle_courante()["soin_tirage"] = ["pv", 0.5]
	boire[0]["faire"].call()
	await capturer("menu")
	var magique: Texture2D = nav.salle_peinte.sprite_fond.texture
	var menu = Ecrans.pile[-1]
	verifier(menu != nav, "menu de la source")
	menu._evenement({"type": "clic", "bouton": 1, "pos": menu.btn_prendre.get_center()})
	for _i in 10:
		await process_frame
	verifier(joueur.points_de_vie > 1 and donjon.salle_courante()["soin_utilise"], "bu")
	# L'eau redevient ordinaire peu à peu, et le reste quand on revient
	verifier(nav.salle_peinte.donnees["bue"] and nav.salle_peinte.sprite_fond.texture != magique, "l'eau perd sa magie")
	await capturer("tarit")
	await create_timer(SallePeinte.DUREE_TARIR + 0.2).timeout
	verifier(nav.salle_peinte.sprite_fond.get_child_count() == 0, "fondu terminé")
	await capturer("bue")
	var terne: Texture2D = nav.salle_peinte.sprite_fond.texture
	await ouvrir(joueur, donjon, soin)
	verifier(nav.salle_peinte.sprite_fond.texture == terne, "retour dans la salle : eau ordinaire")
	await capturer("retour")
	for image in ["fontaine3"]:
		var d := SallePeinte.lire_salle(image)
		d["bue"] = true
		verifier(SallePeinte.texture_nette(d) != SallePeinte.texture_nette(SallePeinte.lire_salle(image)), image + " : eau ordinaire")
	# Geste accroupi sur le tapis
	Ecrans.auto = false
	nav.salle_peinte.fouiller_a(Vector2(300, 460), "accroupi")
	for t in [0.4, 1.2, 2.2]:
		while nav.salle_peinte.geste.is_empty() or nav.salle_peinte.geste["t"] < t:
			await process_frame
		if DisplayServer.get_name() != "headless":
			root.get_texture().get_image().save_png("res://tests/captures/fontaine_geste_%d.png" % int(t * 10))
	print("BILAN fontaines : %d échec(s)" % echecs)
	quit(1 if echecs else 0)
