class_name EffetsDessin
extends RefCounted
## Dessin des animations de dégâts : un effet par
## type de dégâts, éclair sur le sprite touché, dissolution des ennemis vaincus,
## chiffres qui s'envolent, et effets de premier plan des coups reçus par le joueur
## (bord teinté, éclair de foudre, secousse de l'écran).
##
## Les formes sont calculées une fois par image (calculer) puis rejouées dans les
## couches de l'écran de combat : formes semi-transparentes, lueurs additives,
## silhouettes, chiffres.

const DEGRADE_FLAMMES := [[0.0, Color8(255, 250, 215)], [0.25, Color8(255, 205, 90)], [0.55, Color8(255, 115, 25)], [1.0, Color8(150, 30, 10)]]
const TYPES_PHYSIQUES := ["tranchant", "perforant", "contondant", "saignement"]

## Le héros est vu de dos, coupé par le bas de l'écran : les coups le touchent au buste. Demi-hauteur visible.
const CENTRE_HEROS := Vector2(480, 432)
const DEMI_HEROS := 118.0
## Ce que chaque type fait au corps de la cible (« mode » de degats/matiere.gdshader).
const MATIERES := {"feu": 1, "froid": 2, "foudre": 3, "arcane": 4, "chaos": 5, "ombre": 6, "lumière": 7, "poison": 8, "tranchant": 9,
	"perforant": 9, "contondant": 9, "saignement": 10}
## Effet autour de la cible (scripts/interface/degats/*.gdshader) : [fichier, étendue autour d'elle (1 = sa demi-hauteur), part du ciel].
const EFFETS := {"feu": ["feu", 2.2, false], "froid": ["froid", 2.2, false], "foudre": ["foudre", 2.2, true], "arcane": ["arcane", 2.2, false],
	"chaos": ["chaos", 2.2, false], "ombre": ["ombre", 2.2, false], "lumière": ["lumiere", 2.2, true], "poison": ["poison", 2.0, false],
	"tranchant": ["tranchant", 2.0, false], "perforant": ["perforant", 2.4, false], "contondant": ["contondant", 2.3, false],
	"saignement": ["saignement", 2.0, false], "rate": ["tranchant", 2.0, false]}

static var _vignette: Texture2D = null


static func _borne(x: float, mini := 0.0, maxi := 1.0) -> float:
	return clampf(x, mini, maxi)


static func _sortie(x: float) -> float:
	x = _borne(x)
	return 1 - pow(1 - x, 3)


static func _degrade(points: Array, u: float) -> Color:
	u = _borne(u)
	for i in points.size() - 1:
		var p0: float = points[i][0]
		var p1: float = points[i + 1][0]
		if u <= p1:
			var k := (u - p0) / (p1 - p0) if p1 > p0 else 0.0
			return points[i][1].lerp(points[i + 1][1], k)
	return points[-1][1]


## Pinceau : enregistre les formes (semi-transparentes) et les lueurs (additives) d'une image.
class Pinceau:
	var formes: Array = []
	var lueurs: Array = []

	func disque(x: float, y: float, rayon: float, couleur: Color, alpha: float) -> void:
		if alpha <= 2 or rayon < 0.5:
			return
		formes.append(["disque", Vector2(x, y), maxf(1, rayon), Color(couleur, minf(255, alpha) / 255.0)])

	func cercle(x: float, y: float, rayon: float, couleur: Color, alpha: float, largeur: float) -> void:
		if alpha <= 2 or rayon < 1:
			return
		formes.append(["cercle", Vector2(x, y), rayon, Color(couleur, minf(255, alpha) / 255.0), maxf(1, minf(rayon, largeur))])

	func lignes(points: Array, couleur: Color, alpha: float, largeur: float, fermee := false) -> void:
		if alpha <= 2 or points.size() < 2:
			return
		var p := PackedVector2Array()
		for q in points:
			p.append(q)
		if fermee:
			p.append(points[0])
		formes.append(["lignes", p, Color(couleur, minf(255, alpha) / 255.0), maxf(1, largeur)])

	func polygone(points: Array, couleur: Color, alpha: float) -> void:
		if alpha <= 2 or points.size() < 3:
			return
		var p := PackedVector2Array()
		for q in points:
			p.append(q)
		formes.append(["polygone", p, Color(couleur, minf(255, alpha) / 255.0)])

	func lueur(x: float, y: float, taille: float, couleur: Color, intensite: float) -> void:
		if intensite > 0.03 and taille >= 0.5:
			lueurs.append([x, y, taille, couleur, intensite])


# ---------------------------------------------------------------------------
# Préparation des coups
# ---------------------------------------------------------------------------

static func _p(x0, y0, vx, vy, gravite, t0, vie, taille, couleur, mode: String) -> Array:
	return [float(x0), float(y0), float(vx), float(vy), float(gravite), float(t0), float(vie), float(taille), couleur, mode]


static func _choix(a: RandomNumberGenerator, liste: Array):
	return liste[a.randi_range(0, liste.size() - 1)]


## Précalcule les formes et les particules d'un coup (à sa planification).
static func preparer(imp) -> void:
	if imp.prepare:
		return
	imp.prepare = true
	var a := RandomNumberGenerator.new()
	a.seed = imp.graine
	match imp.type:
		"tranchant":
			for _i in 14:
				var angle := a.randf_range(0, TAU)
				var vitesse := a.randf_range(80, 230)
				imp.particules.append(_p(0, 0, cos(angle) * vitesse, sin(angle) * vitesse - 60, 700, a.randf_range(0.10, 0.24),
					a.randf_range(0.30, 0.50), a.randf_range(1.2, 2.4), Color8(150, 8, 20), "goutte"))
			for _i in 10:
				var angle := a.randf_range(0, TAU)
				imp.particules.append(_p(0, 0, cos(angle) * 300, sin(angle) * 300, 0, 0.10, 0.18, 1.2, Color8(255, 240, 225), "eclat"))
		"perforant":
			var angle := a.randf_range(-0.45, 0.45) + (0.0 if a.randf() < 0.5 else PI)
			imp.forme["angle"] = angle
			for _i in 16:
				var direction := angle + a.randf_range(-0.55, 0.55)
				var vitesse := a.randf_range(250, 520)
				imp.particules.append(_p(0, 0, cos(direction) * vitesse, sin(direction) * vitesse, 300, 0.1,
					a.randf_range(0.18, 0.3), a.randf_range(1.5, 2.5), Color8(255, 235, 185), "eclat"))
			for _i in 6:
				var direction := angle + a.randf_range(-1.2, 1.2)
				imp.particules.append(_p(0, 0, cos(direction) * 140, sin(direction) * 140, 900, 0.1, 0.4,
					a.randf_range(2, 3), Color8(170, 10, 25), "goutte"))
		"contondant":
			for _i in 16:
				imp.particules.append(_p(a.randf_range(-55, 55), 70, a.randf_range(-190, 190), a.randf_range(-420, -140),
					950, 0.02, a.randf_range(0.45, 0.75), a.randf_range(2, 4.5),
					_choix(a, [Color8(120, 95, 70), Color8(150, 125, 95), Color8(95, 80, 65)]), "debris"))
		"feu":
			for _i in (40 if imp.critique else 28):  # flammèches
				imp.particules.append(_p(a.randf_range(-70, 70), a.randf_range(-20, 75), a.randf_range(-40, 40), a.randf_range(-190, -70), -60,
					a.randf_range(0.0, 0.7), a.randf_range(0.35, 0.65), a.randf_range(0.8, 1.9), _choix(a, [Color8(255, 170, 60), Color8(255, 110, 30), Color8(255, 225, 140)]), "lueur"))
		"froid":
			for _i in (34 if imp.critique else 24):  # éclats, quand la glace se brise
				var angle := a.randf_range(0, TAU)
				var vitesse := a.randf_range(90, 260)
				imp.particules.append(_p(cos(angle) * 45, sin(angle) * 55, cos(angle) * vitesse, sin(angle) * vitesse - 50, 520, 0.78,
					a.randf_range(0.25, 0.45), a.randf_range(0.8, 1.6), Color8(215, 240, 255), "eclat"))
			for _i in 18:  # neige
				imp.particules.append(_p(a.randf_range(-85, 85), a.randf_range(-100, 30), a.randf_range(-15, 15), a.randf_range(20, 55), 0,
					a.randf_range(0, 0.6), a.randf_range(0.45, 0.7), a.randf_range(0.8, 1.6), Color8(215, 238, 255), "lueur"))
		"foudre":
			var frappes := [0.0, 0.16] + ([0.3] if imp.critique else [])
			var formes := []
			for tf in frappes:
				formes.append([tf, a.randf_range(-70, 70), a.randi_range(0, 999999)])
			imp.forme["frappes"] = formes
			for tf in frappes:
				for _k in 12:
					var angle := a.randf_range(PI, TAU)
					var vitesse := a.randf_range(180, 420)
					imp.particules.append(_p(0, 72, cos(angle) * vitesse, sin(angle) * vitesse, 700, tf, a.randf_range(0.18, 0.35),
						1.1, Color8(255, 246, 190), "eclat"))
		"arcane":
			for _i in (26 if imp.critique else 20):
				var angle := a.randf_range(0, TAU)
				var vitesse := a.randf_range(140, 320)
				imp.particules.append(_p(0, 0, cos(angle) * vitesse, sin(angle) * vitesse, 0, 0.60, a.randf_range(0.25, 0.4),
					a.randf_range(1.0, 2.2), _choix(a, [Color8(200, 130, 255), Color8(150, 110, 255), Color8(240, 200, 255)]), "lueur"))
		"chaos":
			var couleurs := [Color8(235, 40, 80), Color8(255, 50, 200), Color8(130, 255, 70)]
			for _i in 26:
				var angle := a.randf_range(0, TAU)
				var rayon := a.randf_range(70, 100)
				var x0 := cos(angle) * rayon
				var y0 := sin(angle) * rayon
				imp.particules.append(_p(x0, y0, -x0 / 0.42, -y0 / 0.42, 0, a.randf_range(0, 0.20), 0.4, a.randf_range(1.0, 2.2),
					_choix(a, couleurs), "lueur"))
			for _i in 18:
				var angle := a.randf_range(0, TAU)
				var vitesse := a.randf_range(260, 480)
				imp.particules.append(_p(0, 0, cos(angle) * vitesse, sin(angle) * vitesse, 0, 0.62, a.randf_range(0.2, 0.32),
					1.6, _choix(a, [Color8(235, 40, 80), Color8(255, 120, 190)]), "eclat"))
		"ombre":
			# Braises violettes que l'étreinte libère
			for _i in (30 if imp.critique else 20):
				var angle := a.randf_range(0, TAU)
				var vitesse := a.randf_range(40, 150)
				imp.particules.append(_p(cos(angle) * 14, sin(angle) * 22, cos(angle) * vitesse, sin(angle) * vitesse * 0.7 - 40, -90,
					a.randf_range(0.50, 0.64), a.randf_range(0.35, 0.65), a.randf_range(0.9, 1.9),
					_choix(a, [Color8(150, 70, 235), Color8(200, 140, 255), Color8(100, 40, 190)]), "lueur"))
		"lumière":
			for _i in 26:
				var angle := a.randf_range(0, TAU)
				var rayon := a.randf_range(0, 42)
				imp.particules.append(_p(cos(angle) * rayon, sin(angle) * rayon + 20, a.randf_range(-10, 10), a.randf_range(-140, -60),
					0, a.randf_range(0.1, 0.8), a.randf_range(0.45, 0.65), a.randf_range(0.8, 1.9), Color8(255, 225, 140), "lueur"))
	if imp.mortel:
		var couleur: Color = EffetsCombat.COULEURS.get(imp.type, Color8(255, 255, 255))
		for _i in 28:
			imp.particules.append(_p(a.randf_range(-55, 55), a.randf_range(-95, 90), a.randf_range(-15, 15), a.randf_range(-130, -40), -20,
				EffetsCombat.DEBUT_MORT + a.randf_range(0, EffetsCombat.DUREE_MORT * 0.8), a.randf_range(0.4, 0.7),
				a.randf_range(1.5, 3), couleur, "lueur"))


# ---------------------------------------------------------------------------
# Dessin des effets par type
# ---------------------------------------------------------------------------

static func _particules(p: Pinceau, imp, t: float, c: Vector2, s: float) -> void:
	for q in imp.particules:
		var tau: float = t - q[5]
		var vie: float = q[6]
		if tau < 0 or tau > vie:
			continue
		var u := tau / vie
		var x: float = c.x + (q[0] + q[2] * tau) * s
		var y: float = c.y + (q[1] + q[3] * tau + 0.5 * q[4] * tau * tau) * s
		var taille: float = q[7]
		var couleur = q[8]
		match q[9]:
			"lueur":
				p.lueur(x, y, taille * s * (1 - 0.4 * u), couleur, 1 - u)
			"flamme":
				if u < 0.65:
					p.lueur(x, y, taille * s * (1 - 0.3 * u), _degrade(DEGRADE_FLAMMES, u / 0.65), 1 - u * 0.8)
				else:
					p.disque(x, y, taille * s * (0.7 + u), Color8(55, 48, 44), 120 * (1 - u) / 0.35)
			"fumee":
				p.disque(x, y, taille * s * (0.6 + u), couleur, 130 * (1 - u))
			"debris":  # caillou anguleux qui tourne
				var tour: float = q[2] * 0.05 + tau * (6.0 + q[7] * 2.0)
				var caillou := []
				for k in 5:
					var an := tour + k * TAU / 5.0
					caillou.append(Vector2(x, y) + Vector2(cos(an), sin(an)) * taille * s * (1.0 if k % 2 else 0.65))
				p.polygone(caillou, couleur, 255 * (1 - pow(u, 3)))
			"goutte":
				var vy: float = q[3] + q[4] * tau
				p.lignes([Vector2(x, y), Vector2(x - q[2] * 0.025 * s, y - vy * 0.025 * s)], couleur, 230 * (1 - u * u), taille * s * 0.8)
				p.disque(x, y, taille * s * 0.6, couleur, 240 * (1 - u * u))
			"bulle":
				p.cercle(x, y, taille * s * (0.6 + 0.6 * u), couleur, 220 * (1 - u * u), 2)
				p.lueur(x - taille * s * 0.3, y - taille * s * 0.3, 1.2 * s, Color8(230, 255, 210), 0.6 * (1 - u))
			"eclat":
				var vy: float = q[3] + q[4] * tau
				p.lignes([Vector2(x, y), Vector2(x - q[2] * 0.035 * s, y - vy * 0.035 * s)], couleur, 255 * (1 - u), maxf(1, taille * s))


static func _particules_mort(p: Pinceau, imp, t: float, r) -> void:
	if r == null:
		return
	var centre := Vector2(r.get_center().x, r.position.y + r.size.y * 0.55)
	var debut := maxi(0, imp.particules.size() - 28)
	for q in imp.particules.slice(debut):
		var tau: float = t - q[5]
		if 0 <= tau and tau <= q[6]:
			var u: float = tau / q[6]
			p.lueur(centre.x + q[0] + q[2] * tau, centre.y + q[1] + q[3] * tau + 0.5 * q[4] * tau * tau, q[7] * (1 - 0.4 * u), q[8], 1 - u)


# ---------------------------------------------------------------------------
# Calcul de l'image
# ---------------------------------------------------------------------------

## Calcule les formes de l'image courante. ``rect_de`` : ennemi → Rect2 (ou null).
## Renvoie {"pinceau", "mourants": [[impact, rect]], "silhouettes": [[ennemi, rect, couleur]], "chiffres": [[impact, t, position]]}.
static func calculer(rect_de: Callable) -> Dictionary:
	var maintenant := EffetsCombat.maintenant()
	EffetsCombat.planifier(maintenant)
	for imp in EffetsCombat.file:
		if imp.debut != null:
			preparer(imp)
	var restants := []
	for imp in EffetsCombat.file:
		if imp.debut == null or maintenant < imp.debut + imp.duree():
			restants.append(imp)
	EffetsCombat.file = restants
	var p := Pinceau.new()
	var mourants := []
	var silhouettes := []
	var chiffres := []
	for imp in EffetsCombat.file:
		if imp.mortel:
			var r = rect_de.call(imp.cible)
			if r != null:
				mourants.append([imp, r])
	for imp in EffetsCombat.file:
		if imp.debut == null or maintenant < imp.debut:
			continue
		var t: float = maintenant - imp.debut
		var centre: Vector2
		var echelle := 1.0
		var r = null
		if imp.est_joueur:
			centre = CENTRE_HEROS
			echelle = EffetsCombat.ECHELLE_JOUEUR
		else:
			r = rect_de.call(imp.cible)
			if r == null:
				continue
			centre = Vector2(r.get_center().x, r.position.y + r.size.y * 0.45)
			if not (imp.type in ["rate", "etat"]) and not MATIERES.has(imp.type) and t < 0.3 and (imp.cible.est_vivant() or imp.mortel):
				var couleur: Color = EffetsCombat.COULEURS.get(imp.type, Color8(255, 255, 255))
				var intensite := 0.42 * pow(1 - t / 0.3, 1.5)
				silhouettes.append([imp.cible, r, Color(couleur.r * intensite, couleur.g * intensite, couleur.b * intensite, 1)])
			chiffres.append([imp, t, Vector2(r.get_center().x, r.position.y + 55)])
		if imp.type != "etat" and t < EffetsCombat.DUREES.get(imp.type, 0.8):
			_particules(p, imp, t, centre, echelle)
		if imp.mortel and t >= EffetsCombat.DEBUT_MORT:
			_particules_mort(p, imp, t, rect_de.call(imp.cible))
	return {"pinceau": p, "mourants": mourants, "silhouettes": silhouettes, "chiffres": chiffres}


## Pose les effets en cours (demande de l'utilisateur, 2026-12-28 : ils entourent la cible au lieu de la recouvrir). Chacun a un plan
## derrière elle, un plan devant et une matière sur son corps. ``couches`` : « derriere », « matiere » et « devant » pour les ennemis, les
## mêmes avec « _heros » ; ``poses`` : coup -> ses nœuds, gardé par l'écran ; ``dessiner(ci, imp)`` : redessine la cible.
static func placer_effets(couches: Dictionary, poses: Dictionary, rect_de: Callable, dessiner: Callable) -> void:
	var maintenant := EffetsCombat.maintenant()
	var vus := {}
	for imp in EffetsCombat.file:
		if not EFFETS.has(imp.type) or imp.debut == null or maintenant < imp.debut or maintenant > imp.debut + EffetsCombat.DUREES[imp.type]:
			continue
		var centre := CENTRE_HEROS
		var demi := DEMI_HEROS
		if not imp.est_joueur:
			var r = rect_de.call(imp.cible)
			if r == null:
				continue
			demi = r.size.y * 0.47
			centre = r.get_center() + Vector2(0, r.size.y * 0.04)
		vus[imp] = true
		if not poses.has(imp):
			poses[imp] = _poser(couches, imp, dessiner)
		var t: float = maintenant - imp.debut
		var reglage: Array = EFFETS[imp.type]
		var e: float = reglage[1]
		var cadre := Vector4(-e, -centre.y / demi - 0.05 if reglage[2] else -e, e, minf(e, 1.7))
		for carre in poses[imp]["carres"]:
			carre.position = centre + Vector2(cadre.x, cadre.y) * demi
			carre.size = Vector2(cadre.z - cadre.x, cadre.w - cadre.y) * demi
			carre.material.set_shader_parameter("cadre", cadre)
			carre.material.set_shader_parameter("t", t)
		var corps: Control = poses[imp]["corps"]
		if corps != null:
			# Un ennemi vaincu qui se dissout perd sa matière avant ; s'il joue sa mort (images animées), il la garde
			var se_dissout: bool = imp.mortel and not imp.est_joueur and not (CombatAnime.type_gobelin(imp.cible) != "" and CombatAnime.a_l_anim(imp.cible, "mort"))
			corps.visible = imp.mortel or imp.est_joueur or imp.cible.est_vivant()
			corps.material.set_shader_parameter("t", t)
			corps.material.set_shader_parameter("centre", centre)
			corps.material.set_shader_parameter("demi", demi)
			corps.material.set_shader_parameter("presence", 1.0 - _borne((t - EffetsCombat.DEBUT_MORT + 0.12) / 0.12) if se_dissout else 1.0)
			corps.queue_redraw()
	for imp in poses.keys():
		if not vus.has(imp):
			for n in poses[imp]["carres"] + [poses[imp]["corps"]]:
				if n != null:
					n.queue_free()
			poses.erase(imp)


static func _materiau(fichier: String, imp) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://scripts/interface/degats/%s.gdshader" % fichier)
	m.set_shader_parameter("fumee", load("res://images/effets/fumee.png"))
	if imp != null:
		m.set_shader_parameter("graine", float(imp.graine % 997))
		m.set_shader_parameter("force", 1.3 if imp.critique else 1.0)
		m.set_shader_parameter("sens", 1.0 if imp.graine % 2 == 0 else -1.0)
	return m


static func _poser(couches: Dictionary, imp, dessiner: Callable) -> Dictionary:
	var suite := "_heros" if imp.est_joueur else ""
	var carres := []
	for plan in 2:
		var carre := ColorRect.new()
		carre.mouse_filter = Control.MOUSE_FILTER_IGNORE
		carre.material = _materiau(EFFETS[imp.type][0], imp)
		carre.material.set_shader_parameter("plan", plan)
		match imp.type:
			"perforant":  # d'un côté ou de l'autre, un peu vers le haut
				var a: float = -0.35 + 0.30 * float((imp.graine >> 3) % 100) / 100.0
				carre.material.set_shader_parameter("angle", a if imp.graine % 2 == 0 else PI - a)
			"tranchant":
				carre.material.set_shader_parameter("teinte", Color(0.72, 0.82, 1.0, 1.0))
			"rate":
				carre.material.set_shader_parameter("teinte", Color(0.62, 0.64, 0.70, 0.55))
				carre.material.set_shader_parameter("coupe", false)
		couches[("derriere" if plan == 0 else "devant") + suite].add_child(carre)
		carres.append(carre)
	var corps: Control = null
	if MATIERES.has(imp.type):
		corps = Control.new()
		corps.mouse_filter = Control.MOUSE_FILTER_IGNORE
		corps.material = _materiau("matiere", imp)
		corps.material.set_shader_parameter("mode", MATIERES[imp.type])
		corps.draw.connect(func(): dessiner.call(corps, imp))
		couches["matiere" + suite].add_child(corps)
	return {"carres": carres, "corps": corps}


## Prépare la carte graphique à l'ouverture du combat (un pixel par effet, une fraction de seconde) : sinon, le premier coup de chaque
## type ferait saccader l'image.
static func prechauffer(couche: Control) -> void:
	var faits := {}
	for type in EFFETS:
		if faits.has(EFFETS[type][0]):
			continue
		faits[EFFETS[type][0]] = true
		var carre := ColorRect.new()
		carre.mouse_filter = Control.MOUSE_FILTER_IGNORE
		carre.size = Vector2.ONE
		carre.material = _materiau(EFFETS[type][0], null)
		couche.add_child(carre)
	var image := TextureRect.new()
	image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	image.texture = load("res://images/effets/fumee.png")
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.size = Vector2.ONE
	image.material = _materiau("matiere", null)
	couche.add_child(image)
	couche.get_tree().create_timer(0.25).timeout.connect(func():
		if is_instance_valid(couche):
			for n in couche.get_children():
				if n is Control and n.size == Vector2.ONE:
					n.queue_free())


## Formes semi-transparentes (couche du contenu).
static func dessiner_formes(ci: CanvasItem, p: Pinceau) -> void:
	for f in p.formes:
		match f[0]:
			"disque":
				ci.draw_circle(f[1], f[2], f[3], true, -1.0, true)
			"cercle":
				ci.draw_arc(f[1], f[2] - f[4] / 2.0, 0, TAU, maxi(16, int(f[2])), f[3], f[4], true)
			"lignes":
				ci.draw_polyline(f[1], f[2], f[3], true)
			"polygone":
				var pts: PackedVector2Array = f[1]
				if Geometry2D.triangulate_polygon(pts).size() > 0:
					ci.draw_colored_polygon(pts, f[2])


## Lueurs (couche additive).
static func dessiner_lueurs(ci: CanvasItem, p: Pinceau) -> void:
	for l in p.lueurs:
		var taille: float = l[2]
		var t := maxf(0.5, roundf(taille * 2) / 2) if taille < 12 else roundf(taille / 3) * 3
		var niveau := clampi(roundi(l[4] * 8), 1, 8)
		var c: Color = l[3]
		var teinte := Color(minf(1, c.r * niveau / 8.0), minf(1, c.g * niveau / 8.0), minf(1, c.b * niveau / 8.0), 1)
		var point := Animations.point_lumineux(t)
		ci.draw_texture(point, Vector2(l[0], l[1]) - point.get_size() / 2, teinte)


## Texte gras cerné de noir (chiffres de dégâts).
static func texte_contour(ci: CanvasItem, contenu: String, centre: Vector2, taille: int, couleur: Color, alpha: float) -> float:
	var f := Ui.police(true)
	var dim := Ui.taille_texte(contenu, taille, true)
	var pos := Vector2(int(centre.x - dim.x / 2), int(centre.y - dim.y / 2) + f.get_ascent(taille))
	ci.draw_string_outline(f, pos, contenu, HORIZONTAL_ALIGNMENT_LEFT, -1, taille, 4, Color(0, 0, 0, alpha))
	ci.draw_string(f, pos, contenu, HORIZONTAL_ALIGNMENT_LEFT, -1, taille, Color(couleur, alpha))
	return dim.y


static func _libelle(imp) -> Array:
	if imp.type == "etat" and imp.texte != null:
		return imp.texte
	if imp.type == "rate":
		return ["Esquivé !", Color8(150, 210, 255)] if imp.est_joueur else ["Raté", Color8(200, 200, 200)]
	var montant := int(round(absf(imp.montant)))
	if imp.montant < 0:
		return ["+%d" % montant, Color8(110, 235, 120)]
	if montant == 0:
		return ["0", Color8(170, 170, 170)]
	return [("-%d" % montant) if imp.est_joueur else str(montant), EffetsCombat.COULEURS.get(imp.type, Color8(255, 255, 255))]


## Chiffre d'un coup qui s'envole et s'efface (avec « CRITIQUE ! »).
static func dessiner_chiffre(ci: CanvasItem, imp, t: float, position: Vector2) -> void:
	if t >= EffetsCombat.DUREE_CHIFFRE:
		return
	var u := t / EffetsCombat.DUREE_CHIFFRE
	var l := _libelle(imp)
	var taille := 34 if imp.critique else (20 if imp.type == "etat" else 26)
	if t < 0.1:
		taille = int(taille * (1.45 - 0.45 * t / 0.1))
	var x: float = position.x + (imp.rang % 2 * 2 - 1) * 14 * (1 if imp.rang > 0 else 0)
	var y: float = position.y - imp.rang * 26 - 48 * _sortie(u)
	var alpha := 1 - _borne((u - 0.65) / 0.35)
	var hauteur := texte_contour(ci, l[0], Vector2(x, y), taille, l[1], alpha)
	if imp.critique:
		texte_contour(ci, "CRITIQUE !", Vector2(x, y - hauteur / 2 - 8), 15, Color8(255, 210, 60), alpha)


## Bord d'écran transparent au centre (blanc : à teinter).
static func vignette() -> Texture2D:
	if _vignette == null:
		var l := 240
		var h := 135
		var img := Image.create(l, h, false, Image.FORMAT_RGBA8)
		for i in l:
			for j in h:
				var x := (i - l / 2.0 + 0.5) / (l / 2.0)
				var y := (j - h / 2.0 + 0.5) / (h / 2.0)
				var d := sqrt(x * x + y * y)
				img.set_pixel(i, j, Color(1, 1, 1, pow(clampf((d - 0.55) / 0.75, 0, 1), 1.4)))
		_vignette = ImageTexture.create_from_image(img)
	return _vignette


## Effets de premier plan des coups reçus par le joueur ; renvoie la secousse de l'écran.
static func post_traitement(ci: CanvasItem, centre_sphere: Vector2) -> Vector2:
	var maintenant := EffetsCombat.maintenant()
	var secousse := Vector2.ZERO
	for imp in EffetsCombat.file:
		if imp.debut == null or maintenant < imp.debut:
			continue
		var t: float = maintenant - imp.debut
		if imp.type == "foudre":
			for f in imp.forme.get("frappes", []):
				if 0 <= t - f[0] and t - f[0] < 0.06:
					ci.draw_rect(Ui.plein(ci), Color8(255, 255, 235, 70 if imp.est_joueur else 22))
					break
		if not imp.est_joueur:
			continue
		if not (imp.type in ["rate", "etat"]) and t < 0.6:
			var couleur: Color = Color8(200, 0, 0) if imp.type in TYPES_PHYSIQUES else EffetsCombat.COULEURS.get(imp.type, Color8(200, 0, 0))
			var force := (0.4 if imp.montant < 0 else 0.85) * (1 - t / 0.6)
			ci.draw_texture_rect(vignette(), Ui.plein(ci), false, Color(couleur, force))
		if t < 0.35:
			var amplitude: float = EffetsCombat.SECOUSSES.get(imp.type, 4) * (1.6 if imp.critique else 1.0) * (1 - t / 0.35)
			secousse.x += sin(t * 80 + imp.groupe) * amplitude
			secousse.y += cos(t * 65 + imp.groupe) * amplitude * 0.6
		var x_chiffre := Ui.LARGEUR - centre_sphere.x - 20 if imp.forme.get("pres_mana", false) else centre_sphere.x + 10
		dessiner_chiffre(ci, imp, t, Vector2(x_chiffre, centre_sphere.y - 62))
	if absf(secousse.x) >= 1 or absf(secousse.y) >= 1:
		return Vector2(int(secousse.x), int(secousse.y))
	return Vector2.ZERO
