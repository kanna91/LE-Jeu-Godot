extends SceneTree
## Changer de salle comme le joueur, au clic et au clavier (2026-12-27 : la sortie choisie était refusée parce que
## l'écran traitait encore le clic). Dans une fenêtre hors écran :
##   godot --position 3000,3000 --path . -s tests/test_clic_sortie.gd   → « BILAN clic sortie : 0 échec(s) »

func _initialize() -> void:
	lancer()


func attendre(n: int) -> void:
	for _i in n:
		await process_frame


func envoyer(ev: InputEvent) -> void:
	for appui in [true, false]:
		ev = ev.duplicate()
		ev.pressed = appui
		root.push_input(ev)
		await attendre(2)


func lancer() -> void:
	var racine := Control.new()
	racine.size = Vector2(960, 540)
	root.add_child(racine)
	Ecrans.racine = racine
	seed(3)
	Sauvegarde.reinitialiser_monde()
	var joueur := Personnage.nouveau()
	var donjon := Donjon.nouveau(joueur)
	for niveau in donjon.plan_donjon:  # sans ennemis : seuls les déplacements sont essayés, quel que soit le tirage de l'étage
		for id in donjon.plan_donjon[niveau]:
			var s: Dictionary = donjon.plan_donjon[niveau][id]
			s["presences"] = s.get("presences", []).filter(func(p): return p.get("genre") != "groupe" or p.get("pacifique", false))
	Ecrans.menu_navigation(joueur, donjon)
	var nav = Ecrans.pile[-1]
	await attendre(40)
	var echecs := 0
	for essai in 6:
		var avant: Array = donjon.salle_actuelle.duplicate()
		var options: Array = nav.options_salle()
		var i: int = options.size() - 1  # la dernière option est une salle voisine : sa flèche (2026-12-28)
		if essai % 2 == 0:
			# Le jeu lit la position réelle de la souris (Manette.traduire) : le clic est donné déjà traduit
			nav._traiter([{"type": "clic", "bouton": 1, "pos": nav.rects_options(options)[i].get_center(), "double": false}])
		else:
			var touche := InputEventKey.new()
			var table: Dictionary = nav.TOUCHES_FLECHES
			var touches: Array = table.keys().filter(func(t): return table[t] == options[i]["fleche"])
			touche.keycode = touches[(essai / 2) % 2] as Key  # flèche du clavier, puis ZQSD
			touche.physical_keycode = touche.keycode
			await envoyer(touche)
		await attendre(150)
		var ok: bool = donjon.salle_actuelle != avant and not nav.passage_en_cours
		print("%s %s : salle %s -> %s %s" % ["ok" if ok else "ÉCHEC", "touche" if essai % 2 else "clic", avant, donjon.salle_actuelle, nav.message_nav])
		echecs += 0 if ok else 1
	print("BILAN clic sortie : %d échec(s)" % echecs)
	quit(1 if echecs else 0)
