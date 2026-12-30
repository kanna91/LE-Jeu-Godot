extends Control
## Banc d'essai à jouer soi-même : les 21 salles des 4 prisons de la charte d'images (2026-12-15).
## Images : C:\IA\pont-blender\charte_images (LoRA + IP-Adapter 0,5) ; données calculées sur leurs plans en volumes
## par ``python outils/importer_charte.py`` (sol, obstacles, objets qui passent devant, taille du héros, portes).
## On se déplace comme en jeu ; passer une porte mène à la salle voisine de la même prison.
##   F1 : montre ou cache la maquette (vert = sol, rouge = obstacles, jaune = portes)
##   F2 : variante suivante de l'image (4 par salle)     F3 : salle suivante     F4 : prison suivante
## Pas d'ennemis. Ces salles ne sont pas dans donnees/salles_peintes : le jeu ne les utilise jamais.
## Lancer : essai_charte.bat (ou ... --path . res://tests/essai_charte.tscn).
## Vérification sans fenêtre : ... --headless --path . res://tests/essai_charte.tscn -- --verifier

const INDEX := "res://donnees/essai_charte/index.json"

var salle: SallePeinte
var nav
var calque: Node2D
var aide: Label
var info: Label
var salles := []          # [{prison, id, nom, variantes, reveil}]
var courante := 0         # indice dans ``salles``
var variante := 0
var message := ""
var message_fin := 0.0


func _ready() -> void:
	RenderingServer.set_default_clear_color(Color8(20, 18, 26))
	Ecrans.racine = self
	var index = JSON.parse_string(FileAccess.get_file_as_string(INDEX))
	for p in index["prisons"]:
		for s in p["salles"]:
			salles.append({"prison": p["nom"], "id": s["id"], "nom": s["nom"], "variantes": s["variantes"],
				"reveil": s["id"] == p["reveil"]})
	courante = _indice(index["prisons"][0]["reveil"])
	lancer()


func _indice(id: String) -> int:
	for i in salles.size():
		if salles[i]["id"] == id:
			return i
	return 0


func lancer() -> void:
	await get_tree().process_frame
	Sauvegarde.reinitialiser_monde()
	Statistiques.mort = false
	var joueur := Personnage.nouveau()
	var donjon := Donjon.nouveau(joueur)
	nav = Ecrans._ecran("menu_navigation").preparer(joueur, donjon)
	Ecrans.pile.append(nav)
	add_child(nav)
	for _i in 10:
		await get_tree().process_frame
	salle = nav.salle_peinte
	# Les portes mènent aux salles du banc, pas à l'étage du jeu
	for c in salle.sortie_atteinte.get_connections():
		salle.sortie_atteinte.disconnect(c["callable"])
	salle.sortie_atteinte.connect(_porte)
	aide = _etiquette(Vector2(16, 96))
	aide.text = "F1 maquette · F2 variante · F3 salle suivante · F4 prison suivante"
	info = _etiquette(Vector2(16, 120))
	if "--verifier" in OS.get_cmdline_user_args():
		await verifier()
		return
	charger(-1, "")


func _etiquette(pos: Vector2) -> Label:
	var l := Label.new()
	l.position = pos
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", 6)
	add_child(l)
	return l


## Affiche la salle ``courante`` (variante ``variante``) ; ``depuis`` : salle d'où l'on vient (le héros arrive par
## la porte qui y mène), sinon au départ.
func charger(_arrivee: int, depuis: String) -> void:
	var s: Dictionary = salles[courante]
	variante = variante % s["variantes"].size()
	salle.charger("essai_charte/" + String(s["variantes"][variante]), -1, false)
	if salle.presences != null:
		salle.presences.placer([])
	if depuis != "":
		var dest: Array = salle.donnees["charte"]["destinations"]
		for j in dest.size():
			if dest[j] == depuis:
				salle.heros.position = salle.point_interieur(j)
				break
	salle.sortie_actuelle = salle._sortie_sous(salle.heros.position)
	if calque == null or not is_instance_valid(calque):
		var visible_avant := calque != null and calque.visible
		calque = Calque.new()
		calque.visible = visible_avant
	calque.salle = salle
	calque.z_index = 50
	salle.monde.add_child(calque)
	var c: Dictionary = salle.donnees["charte"]
	# Vue de l'intérieur d'une cage : pas de héros, Entrée prend la porte
	salle.heros.visible = not c.get("vue_seule", false)
	salle.actif = not c.get("vue_seule", false)
	info.text = "%s\n%s%s — %s — variante %d/%d" % [c["prison"], c["nom"], " (réveil)" if s["reveil"] else "", c["plan"],
		variante + 1, s["variantes"].size()]


func _porte(i: int) -> void:
	var dest: Array = salle.donnees["charte"]["destinations"]
	var d = dest[i] if i < dest.size() else null
	if d == null or d == "cryptes":
		message = ("Vers les cryptes (hors de l'essai)" if d == "cryptes" else "%s : hors de l'essai" % salle.nom_sortie(i))
		message_fin = Time.get_ticks_msec() / 1000.0 + 2.5
		salle.heros.position = salle.point_interieur(i)
		salle.sortie_actuelle = salle._sortie_sous(salle.heros.position)
		return
	var ici: String = salles[courante]["id"]
	courante = _indice(String(d))
	_changer.call_deferred(ici)


func _changer(depuis: String) -> void:
	var visible_avant := calque.visible
	calque = null
	charger(-1, depuis)
	calque.visible = visible_avant


## Vérification sans fenêtre : chaque salle se charge, le départ est libre, chaque porte a un point d'arrivée libre.
func verifier() -> void:
	var erreurs := 0
	for i in salles.size():
		courante = i
		for v in salles[i]["variantes"].size():
			variante = v
			calque = null
			charger(-1, "")
			await get_tree().process_frame
		var d: Array = salle.donnees["depart"]
		if salle.donnees["charte"].get("vue_seule", false):
			print("ok ", salles[i]["id"], " (vue seule)")
			continue
		if not salle.libre(Vector2(d[0], d[1])):
			print("ERREUR départ bloqué : ", salles[i]["id"])
			erreurs += 1
		var dest: Array = salle.donnees["charte"]["destinations"]
		for j in dest.size():
			var p := salle.point_interieur(j)
			if not salle.libre(p):
				print("ERREUR arrivée bloquée : ", salles[i]["id"], " porte ", salle.nom_sortie(j))
				erreurs += 1
			if dest[j] != null and dest[j] != "cryptes":
				var retour := false
				for s2 in salles:
					if s2["id"] == dest[j]:
						var autre := SallePeinte.lire_salle("essai_charte/" + String(s2["variantes"][0]))
						retour = salles[i]["id"] in autre["charte"]["destinations"]
				if not retour:
					print("ERREUR pas de porte de retour : ", dest[j], " -> ", salles[i]["id"])
					erreurs += 1
		print("ok ", salles[i]["id"], " (", salles[i]["variantes"].size(), " variantes, ", dest.size(), " portes)")
	print("VERIFICATION : %d salles, %d erreurs" % [salles.size(), erreurs])
	get_tree().quit(1 if erreurs > 0 else 0)


## Touches lues à chaque image : l'écran d'exploration garde pour lui toutes les touches (Ecran._input).
var _avant := {}


func _appui(touche: Key) -> bool:
	var bas := Input.is_physical_key_pressed(touche)
	var nouveau: bool = bas and not _avant.get(touche, false)
	_avant[touche] = bas
	return nouveau


func _process(_delta: float) -> void:
	if salle == null or info == null:
		return
	if _appui(KEY_F1) and calque != null:
		calque.visible = not calque.visible
	if _appui(KEY_ENTER) and salle.donnees["charte"].get("vue_seule", false):
		_porte(0)
	if _appui(KEY_F2):
		variante += 1
		_recharger_sur_place()
	if _appui(KEY_F3):
		courante = (courante + 1) % salles.size()
		variante = 0
		_changer("")
	if _appui(KEY_F4):
		var p: String = salles[courante]["prison"]
		var i := courante
		while salles[i]["prison"] == p:
			i = (i + 1) % salles.size()
		courante = i
		for k in salles.size():  # on commence la prison par sa cellule du réveil
			if salles[k]["prison"] == salles[i]["prison"] and salles[k]["reveil"]:
				courante = k
		variante = 0
		_changer("")
	aide.text = "F1 maquette · F2 variante · F3 salle suivante · F4 prison suivante"
	if salle.donnees["charte"].get("vue_seule", false):
		aide.text += "\n\nVue depuis l'intérieur de la cage — Entrée : sortir"
	if message != "" and Time.get_ticks_msec() / 1000.0 < message_fin:
		aide.text += "\n\n" + message


## Autre variante de la même salle : le héros reste où il est.
func _recharger_sur_place() -> void:
	var pos := salle.heros.position
	var dir := salle.direction
	_changer("")
	salle.heros.position = pos
	salle.direction = dir
	salle.sortie_actuelle = salle._sortie_sous(pos)


class Calque extends Node2D:
	var salle: SallePeinte

	func _process(_delta: float) -> void:
		if visible:
			queue_redraw()

	func _draw() -> void:
		var couleurs := {"marche": Color(0.2, 1, 0.3, 0.28), "obstacles": Color(1, 0.15, 0.1, 0.45),
			"sorties": Color(1, 0.9, 0.1, 0.35)}
		for couche in couleurs:
			for poly in salle.donnees[couche]:
				if poly.size() < 3:
					continue
				var c: Color = couleurs[couche]
				draw_colored_polygon(poly, c)
				var bord := PackedVector2Array(poly)
				bord.append(poly[0])
				draw_polyline(bord, Color(c, 0.9), 1.5)
		var pied: Vector2 = salle.heros.position
		draw_circle(pied, salle.hauteur(pied.y) * 0.1, Color(1, 1, 1, 0.8), false, 1.5)
