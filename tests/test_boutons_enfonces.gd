extends SceneTree
## Boutons (2026-12-28) : un appui de souris enfonce le bouton sans agir ; l'action part au relâchement, et seulement si le pointeur
## est resté dessus. Vrais événements de souris, sans affichage.
var echecs := 0


func verifier(ok: bool, quoi: String) -> void:
	print(("ok    : " if ok else "ÉCHEC : ") + quoi)
	if not ok:
		echecs += 1


func _souris(p: Vector2, bouton_presse = null) -> void:
	var m := InputEventMouseMotion.new()
	m.position = p
	m.global_position = p
	root.push_input(m, true)
	if bouton_presse != null:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = bouton_presse
		e.position = p
		e.global_position = p
		root.push_input(e, true)


func _images(n: int) -> void:
	for _i in n:
		await process_frame


## Pierres des caractéristiques (2026-12-30) : elles s'enfoncent et remontent toujours ; le clic ne dépense un point que s'il en reste.
func pierres() -> void:
	Sauvegarde.reinitialiser_monde()
	var j := Personnage.nouveau()
	Ecrans.ouvrir(load("res://scripts/ecrans/menu_caracteristique.gd").new().preparer(j))
	var m = Ecrans.pile[-1]
	for points in [0, 7]:
		j._d["points_a_distribuer"] = points
		await _images(3)
		verifier(m.fleches.size() == 7, "sept pierres cliquables, %d points" % points)
		for k in 7:
			var cle: String = m.CARACTERISTIQUES[k][1]
			var r: Rect2 = m.fleches[k][1]
			var avant := int(U.ga(j, cle, 0))
			_souris(r.get_center(), true)
			await _images(3)
			verifier(m.appuis["enfonce"] == r and int(U.ga(j, cle, 0)) == avant, "%s : enfoncée, rien n'est encore dépensé" % cle)
			if k == 3 and DisplayServer.get_name() != "headless":
				root.get_texture().get_image().save_png("res://tests/captures/pierre_enfoncee_%d.png" % points)
			_souris(r.get_center(), false)
			var debut := Time.get_ticks_msec()
			while (m.appuis["enfonce"] != Rect2() or m._occupe) and Time.get_ticks_msec() - debut < 2000:
				await process_frame
			verifier(m.appuis["enfonce"] == Rect2() and int(U.ga(j, cle, 0)) == avant + (1 if points > 0 else 0), "%s : remontée, %d → %d" % [cle, avant, int(U.ga(j, cle, 0))])
	verifier(int(j._d["points_a_distribuer"]) == 0, "les 7 points sont dépensés")


func _initialize() -> void:
	var racine := Control.new()
	racine.size = Vector2(960, 540)
	root.add_child(racine)
	Ecrans.racine = racine
	await process_frame
	Ecrans.menu_demarrage()
	await _images(5)
	var menu = Ecrans.pile[-1]
	verifier(menu.appuis["places"].size() >= 4, "le menu a déclaré ses boutons (%d)" % menu.appuis["places"].size())
	# Le bouton « Options » : il ouvre un écran par-dessus
	var options: Rect2 = menu.appuis["places"][menu.appuis["places"].size() - 2]
	_souris(options.get_center(), true)
	await _images(3)
	verifier(menu.appuis["enfonce"] == options, "l'appui enfonce le bouton")
	verifier(Ecrans.pile.size() == 1, "l'appui seul n'agit pas")
	_souris(Vector2(5, 5), false)
	await _images(3)
	verifier(menu.appuis["enfonce"] == Rect2() and Ecrans.pile.size() == 1, "relâché ailleurs : rien ne se passe, le bouton remonte")
	_souris(options.get_center(), true)
	_souris(options.get_center(), false)
	var debut := Time.get_ticks_msec()
	while Ecrans.pile.size() == 1 and Time.get_ticks_msec() - debut < 3000:
		await process_frame
	verifier(Ecrans.pile.size() == 2, "relâché dessus : le menu Options s'ouvre")
	verifier(menu.appuis["enfonce"] == Rect2(), "le bouton est remonté")
	await pierres()
	print("%d échec(s)" % echecs)
	quit(1 if echecs > 0 else 0)
