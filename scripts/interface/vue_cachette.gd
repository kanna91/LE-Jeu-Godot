class_name VueCachette
extends Node
## Ce que le héros voit depuis sa cachette pendant qu'il choisit où aller (2026-12-29, demande de l'utilisateur : garder la vue occultée
## de scene_cachette.gd) : la salle dans le noir, par une ouverture irrégulière, l'ennemi qui va et vient, et les passages possibles qui
## s'éclairent un peu. Aucune interface, aucun dé montré : ``partir`` joue seulement l'issue : le héros sort de l'ombre et marche vers la
## sortie choisie, dans le dos de l'ennemi, qui s'en va de l'autre côté ; raté, l'ennemi se retourne et l'attaque. Trois couches de l'écran ``menu_navigation``, juste au-dessus de la salle.

const Scene := preload("res://scripts/ecrans/scene_cachette.gd")
## Va-et-vient de l'ennemi (écran 960 × 540) : bornes, durée d'une traversée et d'un arrêt.
const X_GAUCHE := 370.0
const X_DROITE := 610.0
const PIEDS := 430.0
const MARCHE := 3.4
const ARRET := 1.7
## Départ : durée de la traversée (selon la longueur du chemin), puis du fondu au noir. Raté : la part du chemin où l'ennemi l'entend, le temps qu'il met à se
## retourner, à venir sur le héros et à frapper.
const TRAVERSEE_MIN := 3.0
const TRAVERSEE_MAX := 4.6
const NOIR := 0.5
const PART_VU := 0.56
const RETOURNE := 0.5
const CHARGE := 0.45
const COUP := 0.7
## L'ennemi avance de RECUL pixels pendant la traversée ; le héros passe à ECART pixels derrière lui.
const RECUL := 70.0
const ECART := 135.0
## Taille du héros à la hauteur des pieds de l'ennemi.
const TAILLE_HEROS := 285.0
## Marche furtive : chemin parcouru en une boucle de 8 images (deux pas), en hauteurs de héros. L'image suit le chemin : les pieds ne glissent pas.
const FOULEE := 0.58
## Allure de la marche furtive, en hauteurs de héros par seconde : le même pas de près comme au loin.
const ALLURE := 0.50
## Debout, l'ancienne image du héros a une robe plus claire que la marche furtive : assombrie pour qu'il ne change pas de couleur.
const DEBOUT_SOMBRE := 0.62

var salle: SallePeinte
var ennemi := {}
var temps := 0.0
## Départ en cours : {cle (sortie), reussi, t, x, sens (où va l'ennemi), chemin, longueur, h_fin} (vide : le joueur choisit).
var jet := {}
## Passages éclairés : [{cle, pos (écran)}], celui que le joueur vise, et leur éclat du moment {cle : 0 à 1}.
const RAYON := 0.115
const ECLAT := 0.60
var passages: Array = []
var vise := ""
var _eclats := {}
## L'ennemi est visé (un clic l'attaque par surprise).
var ennemi_vise := false
var _couches: Array = []
var _noeud := Node2D.new()
var _prochain_coeur := 0.0
var _apparition := 0.0
var _tete := 200.0  # hauteur de l'ennemi à sa taille de départ


func preparer(ecran: Ecran, s: SallePeinte, e: Dictionary) -> VueCachette:
	salle = s
	ennemi = e
	SallePeinte.charger_furtif()
	var fond := ecran._couche(func(ci): Scene.dessiner_salle(ci, salle))
	fond.material = Scene._materiau(Scene.SHADER_SALLE)
	fond.material.set_shader_parameter("clarte", Vector3(0.75, 0.88, 1.10))
	var scene := ecran._couche(func(_ci): pass)
	scene.add_child(_noeud)
	_noeud.draw.connect(_dessiner_ennemi)
	var bords := ecran._couche(func(ci): ci.draw_rect(Ui.plein(ci), Color.BLACK))
	bords.material = Scene._materiau(Scene.SHADER_CACHETTE)
	_couches = [fond, scene, bords]
	for k in 3:
		ecran.move_child(_couches[k], salle.get_index() + 1 + k)
	return self


func _exit_tree() -> void:
	for c in _couches:
		c.queue_free()
	_couches = []


## Où en est l'ennemi : {x, pieds, sens (-1, 0 : de face, 1), hauteur, lumiere}.
func place() -> Dictionary:
	if not jet.is_empty():
		var vu := _t_vu()
		var x: float = jet["x"] + jet["sens"] * RECUL * minf(jet["t"], vu) / jet["duree"]
		if jet["t"] <= vu + RETOURNE * 0.35:  # il s'éloigne, puis s'arrête net
			return {"x": x, "pieds": PIEDS, "sens": jet["sens"], "hauteur": 1.0, "lumiere": 0.85, "arrete": jet["t"] > vu}
		var v := smoothstep(0.0, 1.0, (jet["t"] - vu - RETOURNE) / CHARGE)
		var but := heros()
		var vers: int = 1 if but["pieds"].x > x else -1
		return {"x": lerpf(x, but["pieds"].x - vers * 95.0, v), "pieds": lerpf(PIEDS, but["pieds"].y + 4.0, v), "sens": vers, "hauteur": 1.0,
			"lumiere": 1.0 + 0.4 * v, "arrete": jet["t"] < vu + RETOURNE, "coup": (jet["t"] - vu - RETOURNE - CHARGE * 0.6) / COUP}
	var t := fmod(temps, 2.0 * (MARCHE + ARRET))
	var retour := t >= MARCHE + ARRET
	t = fmod(t, MARCHE + ARRET)
	var k := clampf(t / MARCHE, 0.0, 1.0)
	return {"x": lerpf(X_DROITE, X_GAUCHE, 1.0 - k if retour else k), "pieds": PIEDS, "sens": 0 if t > MARCHE else (1 if retour else -1),
		"hauteur": 1.0, "lumiere": 0.85 + (0.25 * sin(PI * (t - MARCHE) / ARRET) if t > MARCHE else 0.0)}


## Instant où l'ennemi entend le héros (jamais, si le départ réussit).
func _t_vu() -> float:
	return INF if jet["reussi"] else jet["duree"] * PART_VU


func duree() -> float:
	return jet["duree"] + NOIR if jet["reussi"] else _t_vu() + RETOURNE + CHARGE + COUP


## Chemin du héros à l'écran : du bord de sa cachette, en bas, dans le dos de l'ennemi, jusqu'au passage ``pos``.
func _tracer(pos: Vector2, h_fin: float) -> void:
	var x: float = jet["x"]
	jet["sens"] = (1 if pos.x < x else -1) if absf(pos.x - x) > 60.0 else (-1 if x > 480.0 else 1)
	var dos: float = x + jet["sens"] * RECUL * 0.5 - jet["sens"] * ECART
	var pieds := Vector2(pos.x, pos.y + h_fin * 0.4)
	var points := [Vector2(clampf(dos - jet["sens"] * 60.0, 90.0, 870.0), 620.0), Vector2(dos, PIEDS + 40.0), pieds]
	if pos.y > PIEDS:  # sortie du bas : il longe la cachette, puis passe sous l'image
		points = [Vector2(x - jet["sens"] * 330.0, PIEDS + 70.0), Vector2(dos, PIEDS + 60.0), Vector2(pos.x, 640.0)]
	var courbe := Curve2D.new()
	courbe.add_point(points[0])
	courbe.add_point(points[1], (points[0] - points[2]) * 0.18, (points[2] - points[0]) * 0.18)
	courbe.add_point(points[2])
	jet["chemin"] = courbe
	jet["h_fin"] = h_fin
	jet["y_fin"] = pieds.y
	# Chemin compté en hauteurs de héros, tous les 4 pixels : il avance d'un pas égal, donc moins vite à l'écran quand il est loin
	var reperes := PackedFloat32Array([0.0])
	for k in int(courbe.get_baked_length() / 4.0):
		reperes.append(reperes[-1] + 4.0 / _hauteur_en(courbe.sample_baked(k * 4.0 + 2.0).y))
	jet["reperes"] = reperes
	jet["duree"] = clampf(reperes[-1] / ALLURE, TRAVERSEE_MIN, TRAVERSEE_MAX)


func _hauteur_en(y: float) -> float:
	if jet["y_fin"] >= PIEDS:
		return TAILLE_HEROS
	return lerpf(jet["h_fin"], TAILLE_HEROS, clampf((y - jet["y_fin"]) / (PIEDS - jet["y_fin"]), 0.0, 1.2))


## Où en est le héros pendant la traversée : {pieds (écran), hauteur, direction (SallePeinte.DIRECTIONS), image, marche}.
func heros() -> Dictionary:
	var courbe: Curve2D = jet["chemin"]
	var reperes: PackedFloat32Array = jet["reperes"]
	var pas: float = reperes[-1] * clampf(minf(jet["t"], _t_vu()) / jet["duree"], 0.0, 1.0)
	var k := clampi(reperes.bsearch(pas), 1, reperes.size() - 1)
	var d := 4.0 * (k - 1 + inverse_lerp(reperes[k - 1], reperes[k], pas))
	var p := courbe.sample_baked(d)
	var sens := courbe.sample_baked(d + 6.0) - courbe.sample_baked(d - 6.0)
	var face: bool = jet["t"] > _t_vu() + RETOURNE * 0.7
	if face:  # repéré : il se fige en plein pas, puis se redresse face à l'ennemi
		sens = Vector2(jet["x"] + jet["sens"] * RECUL * PART_VU - p.x, 0)
	return {"pieds": p, "hauteur": _hauteur_en(p.y), "direction": SallePeinte.DIRECTIONS[posmod(roundi(sens.angle() / (PI / 4)), 8)],
		"image": int(pas / FOULEE * SallePeinte.NOMBRE_IMAGES) % SallePeinte.NOMBRE_IMAGES, "furtif": not face}


func avancer(delta: float) -> void:
	_apparition = minf(1.0, _apparition + delta / 0.6)
	if jet.is_empty():
		temps += delta
	else:
		var avant: float = jet["t"]
		jet["t"] += delta
		if avant < _t_vu() and jet["t"] >= _t_vu():
			Sons.jouer("coeur", 0.0)
	salle.presences.temps += delta if not salle.actif else 0.0  # la salle en pause : l'ennemi bouge quand même ici
	var p := place()
	var zone := Ui.plein(_couches[0])
	var format := zone.size.x / zone.size.y
	var fond: ShaderMaterial = _couches[0].material
	fond.set_shader_parameter("lampe", (Vector2(p["x"], minf(p["pieds"] - Scene.HAUTEUR * 0.4, 330.0)) - zone.position) / zone.size)
	fond.set_shader_parameter("format", format)
	fond.set_shader_parameter("force", p["lumiere"] * _apparition)
	var bords: ShaderMaterial = _couches[2].material
	var ouverture := 1.0
	if not jet.is_empty():
		ouverture = lerpf(1.0, 0.86, smoothstep(0.0, 0.5, jet["t"]))
		if jet["reussi"]:  # il s'est glissé dehors : tout devient noir
			ouverture = lerpf(ouverture, 0.02, smoothstep(jet["duree"] - 0.15, jet["duree"] + NOIR, jet["t"]))
	bords.set_shader_parameter("format", format)
	if not jet.is_empty():
		var h := heros()
		var c: Vector2 = (h["pieds"] - Vector2(0, h["hauteur"] * 0.5) - zone.position) / zone.size
		bords.set_shader_parameter("heros", Vector4(c.x, c.y, 0.10 + 0.55 * h["hauteur"] / zone.size.y, 0.85 * smoothstep(0.0, 0.5, jet["t"])
			* (1.0 - smoothstep(jet["duree"] - 0.3, jet["duree"] + 0.1, jet["t"]) if jet["reussi"] else 1.0)))
	else:
		bords.set_shader_parameter("heros", Vector4.ZERO)
	bords.set_shader_parameter("ouverture", ouverture)
	bords.set_shader_parameter("lueur", p["lumiere"])
	bords.set_shader_parameter("souffle", sin(Animations.temps() * 2.4) if jet.is_empty() and p["sens"] != 0 else 0.0)  # il retient son souffle
	var points := PackedVector4Array()
	for q in passages.slice(0, 6):
		var but := 1.0 if vise == q["cle"] else ECLAT
		if not jet.is_empty():  # celui qu'il a pris reste, puis s'éteint
			but = 1.0 if jet["cle"] == q["cle"] and jet["t"] < minf(jet["duree"], _t_vu()) else 0.0
		_eclats[q["cle"]] = lerpf(_eclats.get(q["cle"], 0.0), but, minf(1.0, delta * 5.0))
		var pulse := 1.0 + 0.10 * sin(Animations.temps() * 1.8 + q["pos"].x)
		points.append(Vector4((q["pos"].x - zone.position.x) / zone.size.x, (q["pos"].y - zone.position.y) / zone.size.y, RAYON, _eclats[q["cle"]] * pulse))
	var nombre := points.size()
	points.resize(6)
	for m in [fond, bords]:
		m.set_shader_parameter("nombre", nombre)
		m.set_shader_parameter("passages", points)
	_couches[0].queue_redraw()
	_noeud.queue_redraw()
	if Animations.temps() >= _prochain_coeur:
		var tendu: bool = not jet.is_empty() or p["sens"] == 0
		Sons.jouer("coeur", -8.0 if tendu else -15.0)
		_prochain_coeur = Animations.temps() + (0.5 if tendu else 1.0)


## Joue le départ par la sortie ``cle`` (l'issue est déjà tirée). Un clic ou une touche passe à la suite.
func partir(cle: String, reussi: bool) -> void:
	var ou := passages.filter(func(q): return q["cle"] == cle)
	var pos: Vector2 = ou[0]["pos"] if not ou.is_empty() else Vector2(480, 500)
	jet = {"cle": cle, "reussi": reussi, "t": 0.0, "x": place()["x"], "duree": TRAVERSEE_MIN}
	_tracer(pos, float(ou[0].get("hauteur", 120.0)) if not ou.is_empty() else 120.0)
	if Ecrans.auto:
		return
	while is_inside_tree() and jet["t"] < duree():
		await get_tree().process_frame


func passer() -> void:
	if not jet.is_empty() and jet["t"] >= 0.3:
		jet["t"] = maxf(jet["t"], jet["duree"] if jet["reussi"] else _t_vu())


## Place de l'ennemi à l'écran, pour le viser.
func zone_ennemi() -> Rect2:
	var p := place()
	return Rect2(p["x"] - _tete * 0.35, p["pieds"] - _tete, _tete * 0.7, _tete)


func _dessiner_ennemi() -> void:
	if _couches.is_empty():  # la vue se ferme
		return
	var p := place()
	if jet.is_empty():
		_dessiner_un_ennemi(p)
		return
	var h := heros()  # le plus proche se dessine devant
	if h["pieds"].y > p["pieds"]:
		_dessiner_un_ennemi(p)
		_dessiner_heros(h, p)
	else:
		_dessiner_heros(h, p)
		_dessiner_un_ennemi(p)
	var coup: float = p.get("coup", 0.0)
	if coup > 0.75:
		_noeud.draw_rect(Ui.plein(_couches[0]).grow(20), Color(0.42, 0.02, 0.0, minf(1.0, (coup - 0.75) * 4.0)))


## Silhouette du héros, sombre, un peu plus claire près du passage éclairé.
func _dessiner_heros(h: Dictionary, p: Dictionary) -> void:
	SallePeinte.charger_furtif()  # relues si la salle les a libérées
	var tex: Texture2D = SallePeinte.images_heros["furtif" if h["furtif"] else "respiration"][h["direction"]][h["image"] if h["furtif"] else 0]
	var s: float = h["hauteur"] / SallePeinte.HAUTEUR_PERSO
	var clair := 0.62 + 0.30 * smoothstep(0.3, 1.0, jet["t"] / jet["duree"]) + (0.2 if jet["t"] > _t_vu() else 0.0)
	var vu: float = smoothstep(0.0, 0.25, jet["t"])
	if not h["furtif"]:
		clair *= DEBOUT_SOMBRE
	if p.get("coup", 0.0) > 0.55:  # touché : il recule
		h["pieds"].x += p["sens"] * 14.0
	_noeud.draw_set_transform(h["pieds"], 0, Vector2(s, s))
	_noeud.draw_texture_rect(tex, Rect2(Vector2(-tex.get_width() / 2.0, -SallePeinte.PIEDS_PERSO), tex.get_size()), false,
		Color(clair * 0.92, clair * 0.95, clair * 1.08, vu))
	_noeud.draw_set_transform(Vector2.ZERO)


func _dessiner_un_ennemi(p: Dictionary) -> void:
	var presences: PresencesSalle = salle.presences
	var clair := clampf(0.30 + 0.45 * float(p["lumiere"]) + (0.2 if ennemi_vise else 0.0), 0.0, 1.0)
	_noeud.modulate = Color(1, 1, 1, _apparition)
	var teinte := Color(clair * 0.88, clair * 0.95, clair * 1.08)
	var coup: float = p.get("coup", 0.0)
	_tete = Scene.dessiner_ordinaire(_noeud, salle, ennemi, Scene.HAUTEUR, Vector2(p["sens"], 0) if p["sens"] != 0 else Vector2(0, 1),
		p["sens"] == 0 or p.get("arrete", false), presences.temps * (0.45 if coup == 0.0 else 1.1), Vector2(p["x"], p["pieds"]), teinte, coup)
