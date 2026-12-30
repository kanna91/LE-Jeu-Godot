class_name Ui
extends RefCounted
## Éléments d'interface communs aux écrans et outils de dessin.
##
## Toutes les fonctions dessinent dans un CanvasItem ``ci`` (pendant son _draw),
## avec les coordonnées de la fenêtre pygame d'origine (960 × 540) : panneaux
## sombres bordés de bronze, boutons arrondis, onglets dorés, textes tronqués,
## info-bulles qui restent dans l'écran.
##
## Style « aventure fantastique » (2026-12-28, demande de l'utilisateur : les menus étaient trop futuristes) : panneaux de cuir
## sombre à cadre de bronze et coins de rubis, boutons de pierre taillée, police à empattements, gris bleutés réchauffés. Tout
## passe par ``rect`` et ``texte`` : les écrans n'ont pas à s'en occuper. Textures : outils/generer_textures_menus.py.

const LARGEUR := 960
const HAUTEUR := 540

const BLANC := Color8(255, 255, 255)
const NOIR := Color8(0, 0, 0)
const OR := Color8(246, 204, 98)
const TEXTE := Color8(240, 229, 204)
const DETAIL := Color8(196, 178, 146)
const GRISE := Color8(132, 118, 98)
const VERT := Color8(110, 230, 120)
const ROUGE := Color8(230, 90, 80)
const BRONZE := Color8(150, 110, 60)
const FOND_PANNEAU := Color8(12, 10, 16, 205)
const LIGNE := Color8(52, 40, 28)
const LIGNE_SURVOL := Color8(104, 74, 42)
## Option indisponible (demande de l'utilisateur, 2026-12-29 : un peu plus sombre) : sa pierre et son texte.
const LIGNE_INDISPONIBLE := Color8(31, 24, 17)
const ENCRE_INDISPONIBLE := Color8(112, 100, 83)
## Pierre polie des barres (lignes d'objets, choix, fouilles ; 2026-12-29), « brun » de outils/generer_pierres.py : 1 = la teinte choisie par
## l'utilisateur (48, 37, 26 à l'écran). Plus petit : plus sombre.
const TEINTE_BARRES := 1.0
## Brillant des barres (demande de l'utilisateur, 2026-12-29 : très léger, comme une pierre polie) ; 1 = celui des boutons.
const POLI_BARRES := 0.8
const BOUTON_ROUGE := Color8(132, 30, 24)
const BOUTON_VERT := Color8(66, 92, 40)
const BOUTON_BLEU := Color8(40, 52, 72)
const BOUTON_NEUTRE := Color8(84, 62, 40)

static var _polices := {}
static var _styles := {}
static var _textures := {}
static var _tailles_texte := {}


# ---------------------------------------------------------------------------
# Polices et textes
# ---------------------------------------------------------------------------

## Hauteur et ligne de base d'un texte, en part de sa taille : celles d'Arial, pour que rien ne bouge dans les écrans.
const HAUTEUR_POLICE := 1.15
const ASCENDANTE_POLICE := 0.905


## Police à empattements (grasse ou non) : la taille est donnée au moment du dessin.
static func police(gras := false) -> Font:
	if not _polices.has(gras):
		var f := SystemFont.new()
		f.font_names = PackedStringArray(["Palatino Linotype", "Book Antiqua", "Palatino", "Georgia", "DejaVu Serif", "serif"])
		f.font_weight = 700 if gras else 400
		f.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
		f.hinting = TextServer.HINTING_NONE
		f.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_ONE_QUARTER
		_polices[gras] = f
	return _polices[gras]


## Largeur et hauteur d'un texte (``police.size(texte)``).
static func taille_texte(contenu: String, taille := 16, gras := false) -> Vector2:
	var cle := "%d|%s|%s" % [taille, gras, contenu]
	if _tailles_texte.has(cle):
		return _tailles_texte[cle]
	var f := police(gras)
	var t := Vector2(f.get_string_size(contenu, HORIZONTAL_ALIGNMENT_LEFT, -1, taille).x, ceilf(taille * HAUTEUR_POLICE))
	if _tailles_texte.size() > 4000:
		_tailles_texte.clear()
	_tailles_texte[cle] = t
	return t


static func hauteur_ligne(taille := 16, gras := false) -> float:
	return ceilf(taille * HAUTEUR_POLICE)


## Raccourcit un texte avec « … » pour qu'il tienne dans une largeur.
static func tronquer(contenu: String, taille: int, gras: bool, largeur_max: float) -> String:
	if taille_texte(contenu, taille, gras).x <= largeur_max:
		return contenu
	while contenu != "" and taille_texte(contenu + "…", taille, gras).x > largeur_max:
		contenu = contenu.substr(0, contenu.length() - 1)
	return contenu + "…"


## Rectangle d'un texte placé par une ancre pygame (« topleft », « center », « midbottom »...).
static func rect_ancre(taille: Vector2, position: Vector2, ancre: String) -> Rect2:
	var x := position.x
	var y := position.y
	match ancre:
		"topleft":
			pass
		"center":
			x -= taille.x / 2
			y -= taille.y / 2
		"topright":
			x -= taille.x
		"midleft":
			y -= taille.y / 2
		"midright":
			x -= taille.x
			y -= taille.y / 2
		"midtop":
			x -= taille.x / 2
		"midbottom":
			x -= taille.x / 2
			y -= taille.y
		"bottomleft":
			y -= taille.y
		"bottomright":
			x -= taille.x
			y -= taille.y
	return Rect2(floorf(x), floorf(y), taille.x, taille.y)


## Écrit un texte (tronqué si besoin) et renvoie son rectangle.
static func texte(ci: CanvasItem, contenu: String, position: Vector2, couleur := TEXTE, taille := 16, gras := false,
		largeur_max = null, ancre := "topleft") -> Rect2:
	if largeur_max != null:
		contenu = tronquer(contenu, taille, gras, largeur_max)
	var t := taille_texte(contenu, taille, gras)
	var r := rect_ancre(t, position, ancre)
	var f := police(gras)
	ci.draw_string(f, Vector2(r.position.x, r.position.y + roundf(taille * ASCENDANTE_POLICE)), contenu, HORIZONTAL_ALIGNMENT_LEFT, -1, taille, rechauffer(couleur))
	return r


## Découpe un texte en lignes qui tiennent dans une largeur (sauts de ligne respectés).
static func decouper(contenu: String, taille: int, gras: bool, largeur: float) -> Array:
	var lignes := []
	for paragraphe in str(contenu).split("\n"):
		var courante := ""
		for mot in paragraphe.split(" "):
			var essai := ("%s %s" % [courante, mot]).strip_edges()
			if taille_texte(essai, taille, gras).x <= largeur or courante == "":
				courante = essai
			else:
				lignes.append(courante)
				courante = mot
		lignes.append(courante)
	return lignes


# ---------------------------------------------------------------------------
# Formes
# ---------------------------------------------------------------------------

static func _style(fond: Color, bordure: Color, epaisseur: int, rayon: int) -> StyleBoxFlat:
	var cle := "%s|%s|%d|%d" % [fond.to_html(), bordure.to_html(), epaisseur, rayon]
	if not _styles.has(cle):
		var s := StyleBoxFlat.new()
		s.bg_color = fond
		s.border_color = bordure
		s.set_border_width_all(epaisseur)
		s.set_corner_radius_all(rayon)
		s.anti_aliasing = true
		s.anti_aliasing_size = 0.8
		s.corner_detail = 6
		if _styles.size() > 2000:
			_styles.clear()
		_styles[cle] = s
	return _styles[cle]


## Gris bleutés des anciens menus → tons de parchemin et de cuir ; les couleurs vives ne changent pas.
static func rechauffer(c: Color) -> Color:
	if c.b < c.r or c.s > 0.45:
		return c
	var l := c.get_luminance()
	var force := 1.0 - 0.75 * l
	return Color(minf(1.0, l * (1.0 + 0.24 * force)), l * (1.0 - 0.02 * force), l * (1.0 - 0.34 * force), c.a)


## Fond ou cadre dessiné (images/interface), étiré sans déformer ses bords.
static func _style_image(nom: String, teinte: Color, marge: int) -> StyleBoxTexture:
	var cle := "%s|%s" % [nom, teinte.to_html()]
	if not _styles.has(cle):
		var s := StyleBoxTexture.new()
		s.texture = texture("interface/%s.png" % nom)
		s.set_texture_margin_all(marge)
		s.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE if nom == "pierre" else StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
		s.axis_stretch_vertical = s.axis_stretch_horizontal
		s.modulate_color = teinte
		if _styles.size() > 2000:
			_styles.clear()
		_styles[cle] = s
	return _styles[cle]


## Fond de cuir (couleurs presque noires) ou de pierre polie teintée (pierre brute craquelée avant le 2026-12-29 : floue une fois agrandie).
static func _matiere(ci: CanvasItem, r: Rect2, couleur: Color) -> void:
	if couleur.get_luminance() < 0.075:
		var t := texture("interface/cuir.png")
		var libre := (t.get_size() - r.size).max(Vector2.ZERO)
		ci.draw_texture_rect_region(t, r, Rect2(r.position.clamp(Vector2.ZERO, libre), r.size.min(t.get_size())), Color(1, 1, 1, couleur.a))
	elif not pierre(ci, r, "brun", false, false, "ligne", true, _teinte_barre(couleur)):
		ci.draw_style_box(_style_image("pierre", Color(minf(1, couleur.r * 1.5), minf(1, couleur.g * 1.5), minf(1, couleur.b * 1.5), couleur.a), 5), r)


## Ligne taillée dans une pierre de couleur (« rouge », « magie_froid »... ; demande de l'utilisateur, 2026-12-30). ``force`` : plus petit, plus
## sombre, pour que le texte se lise. ``nom`` : choisit le morceau de pierre.
static func ligne_pierre(ci: CanvasItem, r: Rect2, matiere: String, survol := false, force := 1.0, nom := "", presse := false) -> void:
	var f := force * (1.35 if survol else 1.0)
	if not pierre(ci, r, matiere, false, presse, "ligne" + nom, true, Color(f, f, f)):
		rect(ci, r, LIGNE_SURVOL if survol else LIGNE, 0, 5)


## Lumière qui traverse une pierre précieuse posée en ``r`` (demande de l'utilisateur, 2026-12-30) : lueur de ``couleur`` qui remonte du bas et reflet
## net de la surface en haut.
static func lumiere_gemme(ci: CanvasItem, r: Rect2, couleur: Color) -> void:
	var f := r.grow(-4.0)
	var milieu := f.position.y + f.size.y * 0.42
	var rien := Color(couleur, 0.0)
	var x := [f.position.x, f.position.x + f.size.x * 0.45, f.position.x + f.size.x * 0.8, f.end.x]
	var forces := [0.10, 0.34, 0.62, 0.20]
	for i in 3:
		ci.draw_polygon(PackedVector2Array([Vector2(x[i], milieu), Vector2(x[i + 1], milieu), Vector2(x[i + 1], f.end.y), Vector2(x[i], f.end.y)]),
			PackedColorArray([rien, rien, Color(couleur, forces[i + 1]), Color(couleur, forces[i])]))
	_degrade(ci, Rect2(f.position, Vector2(f.size.x, f.size.y * 0.34)), Color(1, 0.96, 1, 0.30), Color(1, 0.96, 1, 0.07))


## Lueur autour d'une pierre qui attend un clic (demande de l'utilisateur, 2026-12-30), à dessiner avant elle ; ``force`` : 0 à 1.
static func halo(ci: CanvasItem, r: Rect2, couleur: Color, force: float) -> void:
	for k in 8:
		var a := 1.0 - k / 8.0
		ci.draw_rect(r.grow(k + 0.5), Color(couleur, 0.75 * a * a * force), false, 1.0)


## La même pierre éclairée de l'intérieur, à dessiner par-dessus elle : sa couleur s'avive, et un reflet la traverse à chaque battement (``passage`` :
## place du reflet, 0 à 1 ; au-delà, aucun).
static func eclairer_pierre(ci: CanvasItem, r: Rect2, couleur: Color, force: float, passage: float) -> void:
	var f := r.grow(-3.0)
	ci.draw_rect(f, Color(couleur, 0.30 * force))
	if passage >= 1.0:
		return
	var large := 13.0
	var pente := f.size.y * 0.5
	var g := lerpf(f.position.x - large * 2.0, f.end.x + pente, passage)
	var rien := Color(1, 1, 1, 0.0)
	var vif := Color(1, 1, 1, 0.42)
	for cote in [[g, g + large, rien, vif], [g + large, g + large * 2.0, vif, rien]]:
		var bande := PackedVector2Array([Vector2(cote[0] + pente, f.position.y), Vector2(cote[1] + pente, f.position.y), Vector2(cote[1], f.end.y), Vector2(cote[0], f.end.y)])
		for poly in Geometry2D.intersect_polygons(bande, PackedVector2Array([f.position, Vector2(f.end.x, f.position.y), f.end, Vector2(f.position.x, f.end.y)])):
			var teintes := PackedColorArray()
			for p in poly:  # éclat selon la place dans la bande, même coupée par le bord
				var x: float = (p.x - pente * (f.end.y - p.y) / f.size.y - cote[0]) / large
				teintes.append(cote[2].lerp(cote[3], clampf(x, 0.0, 1.0)))
			ci.draw_polygon(poly, teintes)


## Ce qui fait passer la pierre brune à ``couleur`` (LIGNE : telle quelle).
static func _teinte_barre(couleur: Color) -> Color:
	var base := rechauffer(LIGNE)
	return Color(couleur.r / base.r * TEINTE_BARRES, couleur.g / base.g * TEINTE_BARRES, couleur.b / base.b * TEINTE_BARRES, couleur.a)


static func _cadre(ci: CanvasItem, r: Rect2, couleur: Color, epaisseur: int) -> void:
	var grand := r.size.x >= 150 and r.size.y >= 90
	if grand and epaisseur >= 2:
		ci.draw_rect(r.grow(-7), couleur, false, 1.0)  # filet de couleur à l'intérieur du cadre de bronze
	elif grand and absi(couleur.r8 - 150) < 12 and absi(couleur.g8 - 110) < 12:
		ci.draw_style_box(_style_image("cadre", Color.WHITE, 18), r)
		for coin in [r.position + Vector2(5, 5), Vector2(r.end.x - 5, r.position.y + 5), r.end - Vector2(5, 5), Vector2(r.position.x + 5, r.end.y - 5)]:
			gemme(ci, coin, 11)  # rubis ou saphirs à la place des losanges (2026-12-28)
	else:
		ci.draw_style_box(_style_image("petit_cadre", couleur, 6), r)


## ``pygame.draw.rect`` : plein (épaisseur 0) ou contour, coins arrondis.
static func rect(ci: CanvasItem, r: Rect2, couleur: Color, epaisseur_f: float = 0, rayon_f: float = 0) -> void:
	if r.size.x <= 0 or r.size.y <= 0:
		return
	var epaisseur := int(epaisseur_f)
	if epaisseur == 0 and r.size.x >= 150 and r.size.y >= 90:
		_poser_gemmes(ci, r.grow(-12))  # une fenêtre : elle passe devant les gemmes déjà posées, sauf à ses propres coins
	couleur = rechauffer(couleur)
	if rayon_f >= 5 and r.size.x >= 36 and r.size.y >= 22 and epaisseur <= 2:
		if epaisseur == 0:
			_matiere(ci, r, couleur)
		else:
			_cadre(ci, r, couleur, epaisseur)
		return
	var rayon := mini(int(rayon_f), int(minf(r.size.x, r.size.y) / 2))
	if epaisseur == 0:
		if rayon == 0:
			ci.draw_rect(r, couleur)
		else:
			ci.draw_style_box(_style(couleur, couleur, 0, rayon), r)
	else:
		if rayon == 0:
			ci.draw_rect(r.grow(-epaisseur / 2.0), couleur, false, epaisseur)
		else:
			ci.draw_style_box(_style(Color(0, 0, 0, 0), couleur, epaisseur, rayon), r)


## ``pygame.draw.circle`` : disque (épaisseur 0) ou cercle.
static func cercle(ci: CanvasItem, centre: Vector2, rayon: float, couleur: Color, epaisseur: float = 0) -> void:
	if epaisseur == 0:
		ci.draw_circle(centre, rayon, couleur, true, -1.0, true)
	else:
		ci.draw_arc(centre, rayon - epaisseur / 2.0, 0, TAU, maxi(16, int(rayon * 2)), couleur, epaisseur, true)


static func ligne(ci: CanvasItem, a: Vector2, b: Vector2, couleur: Color, epaisseur: float = 1) -> void:
	ci.draw_line(a, b, couleur, epaisseur, true)


static func polygone(ci: CanvasItem, points: PackedVector2Array, couleur: Color, epaisseur: float = 0) -> void:
	if epaisseur == 0:
		if points.size() >= 3:
			ci.draw_colored_polygon(points, couleur)
	else:
		var ferme := points.duplicate()
		ferme.append(points[0])
		ci.draw_polyline(ferme, couleur, epaisseur, true)


## Assombrit tout l'écran.
static func voile(ci: CanvasItem, alpha := 120) -> void:
	_poser_gemmes(ci, Rect2(0, 0, LARGEUR, HAUTEUR))
	ci.draw_rect(plein(ci), Color8(0, 0, 0, alpha))


static func eclaircir(couleur: Color, ajout: int) -> Color:
	return Color8(mini(255, couleur.r8 + ajout), mini(255, couleur.g8 + ajout), mini(255, couleur.b8 + ajout), couleur.a8)


static func foncer(couleur: Color, facteur: float) -> Color:
	return Color8(int(couleur.r8 * facteur), int(couleur.g8 * facteur), int(couleur.b8 * facteur), couleur.a8)


# ---------------------------------------------------------------------------
# Images
# ---------------------------------------------------------------------------

## Texture d'une image du dossier images (chemin relatif : « salles/image_boss.png »).
static func texture(chemin: String) -> Texture2D:
	if not _textures.has(chemin):
		var t = load("res://images/" + chemin)
		_textures[chemin] = t
	return _textures[chemin]


## Dessine une image étirée dans un rectangle (``smoothscale`` puis ``blit``).
static func image(ci: CanvasItem, chemin: String, r: Rect2, teinte := Color(1, 1, 1, 1)) -> void:
	var t := texture(chemin)
	if t != null:
		ci.draw_texture_rect(t, r, false, teinte)


## Fond d'écran (image étirée sur toute la fenêtre).
static func fond(ci: CanvasItem, chemin: String) -> void:
	image(ci, chemin, couvrir(ci))


## Toute la fenêtre, dans le repère de ``ci`` : plus grande que 960 × 540 si elle n'est pas en 16:9 (agrandie, par exemple). Les
## images de fond et les captures la remplissent (2026-12-28, demande de l'utilisateur : plus de bandes ni de reflet).
static func plein(ci: CanvasItem) -> Rect2:
	if not ci.is_inside_tree():
		return Rect2(0, 0, LARGEUR, HAUTEUR)
	return ci.get_global_transform_with_canvas().affine_inverse() * ci.get_viewport().get_visible_rect()


## Le plus petit rectangle 16:9 centré qui couvre la fenêtre.
static func couvrir(ci: CanvasItem) -> Rect2:
	var p := plein(ci)
	var taille := Vector2(LARGEUR, HAUTEUR) * maxf(1.0, maxf(p.size.x / LARGEUR, p.size.y / HAUTEUR))
	return Rect2(Vector2(LARGEUR, HAUTEUR) / 2.0 - taille / 2.0, taille)


# ---------------------------------------------------------------------------
# Composants
# ---------------------------------------------------------------------------

## Panneau sombre semi-transparent aux coins arrondis.
static func panneau(ci: CanvasItem, r: Rect2, alpha := 205, bordure := true) -> void:
	rect(ci, r, Color8(FOND_PANNEAU.r8, FOND_PANNEAU.g8, FOND_PANNEAU.b8, alpha), 0, 8)
	if bordure:
		rect(ci, r, BRONZE, 1, 8)


## Bouton cliquable dessiné sur ``ci`` : l'écran retient sa place (Ecran.appuis), pour que le clic l'enfonce avant d'agir. Vrai s'il est
## enfoncé en ce moment.
static func _presse(ci: CanvasItem, r: Rect2, actif := true) -> bool:
	if not actif or not ci.has_meta("boutons"):
		return false
	var b: Dictionary = ci.get_meta("boutons")
	b["places"].append(r)
	return b["enfonce"].is_equal_approx(r)


## Creux d'un bouton enfoncé : tout s'assombrit, avec une ombre en haut et à gauche et un filet clair en bas.
static func _creux(ci: CanvasItem, r: Rect2) -> void:
	ci.draw_rect(r, Color(0, 0, 0, 0.26))
	for i in 3:
		var ombre := Color(0, 0, 0, 0.42 - 0.12 * i)
		ci.draw_rect(Rect2(r.position + Vector2(1, 1 + i), Vector2(r.size.x - 2, 1)), ombre)
		ci.draw_rect(Rect2(r.position + Vector2(1 + i, 1), Vector2(1, r.size.y - 2)), ombre)
	ci.draw_rect(Rect2(r.position.x + 2, r.end.y - 2, r.size.x - 4, 1), Color(1, 0.85, 0.6, 0.22))


## Fond d'un bouton : une pierre polie, rouge ou bleue (demande de l'utilisateur, 2026-12-28). Faux si l'image manque (l'ancien
## bouton dessiné prend le relais).
##
## ``style`` : « noir » (les « Quitter », pour ressortir) ou « oppose » (« Nouvelle partie », « Reprendre » : bleu dans l'interface rouge, rouge
## dans la bleue) ; demandes de l'utilisateur, 2026-12-28.
static func _fond_bouton(ci: CanvasItem, r: Rect2, survol: bool, actif: bool, style := "", presse := false, graine := "") -> bool:
	var matiere := "gris" if not actif else ("noir" if style == "noir" else (couleur_opposee() if style == "oppose" else couleur_deroulants()))
	return pierre(ci, r, matiere, survol, presse, graine, true, Color.WHITE if actif else Color(0.62, 0.62, 0.62))


## Place d'un rectangle dans la fenêtre : [passage du dessin aux pixels de l'écran, échelle, rectangle en pixels entiers].
static func _en_pixels(ci: CanvasItem, r: Rect2) -> Array:
	var vers := ci.get_viewport().get_final_transform() * ci.get_global_transform_with_canvas()
	var a := (vers * r.position).round()
	var b := (vers * r.end).round()
	return [vers, vers.get_scale().x, Rect2(a, (b - a).max(Vector2.ONE))]


## Pierre polie (« rouge », « bleu », « noir » ou « gris » : outils/generer_pierres.py), nette à toutes les tailles : jamais étirée,
## réduite d'avance à l'échelle exacte de l'écran, posée sur ses pixels. Par-dessus : les bords taillés, le poli et un filet de
## métal. ``graine`` : choisit le morceau de pierre, pour que deux boutons ne se ressemblent pas. ``relief`` : avec ses bords
## taillés.
static func pierre(ci: CanvasItem, r: Rect2, matiere: String, survol := false, presse := false, graine := "", relief := true, couleur := Color.WHITE) -> bool:
	var place := _en_pixels(ci, r)
	var echelle: float = place[1]
	if echelle <= 0.0:
		return false
	var t := _pierre_reduite(matiere, echelle)
	if t == null:
		return false
	var q: Rect2 = place[2]
	var retour: Transform2D = (place[0] as Transform2D).affine_inverse()
	var teinte := Color(0.62, 0.62, 0.62) if presse else (Color(1.32, 1.28, 1.24) if survol else Color.WHITE)
	teinte = Color(teinte.r * couleur.r, teinte.g * couleur.g, teinte.b * couleur.b, couleur.a)
	# La matière, répétée si le bouton dépasse l'image
	var grand := Vector2i(t.get_size())
	var cle := hash(graine if graine != "" else str(r.size.round()))
	var debut := Vector2i(posmod(cle, grand.x), posmod(cle >> 9, grand.y))
	var y := 0
	while y < int(q.size.y):
		var sy := (debut.y + y) % grand.y
		var h := mini(int(q.size.y) - y, grand.y - sy)
		var x := 0
		while x < int(q.size.x):
			var sx := (debut.x + x) % grand.x
			var l := mini(int(q.size.x) - x, grand.x - sx)
			ci.draw_texture_rect_region(t, retour * Rect2(q.position + Vector2(x, y), Vector2(l, h)), Rect2(sx, sy, l, h), teinte)
			x += l
		y += h
	# Poli : la lumière glisse sur la moitié haute, et une lueur plus vive passe en biais
	var barre := graine.begins_with("ligne")
	var clair := 0.5 if presse else (POLI_BARRES if barre else 1.0)
	var bas := Color(0, 0, 0, 0.16 if barre else 0.30)
	_degrade(ci, retour * Rect2(q.position, Vector2(q.size.x, roundf(q.size.y * 0.46))), Color(1, 0.96, 0.92, 0.15 * clair), Color(1, 0.96, 0.92, 0.0 if barre else 0.04 * clair))  # fondu complet sur les barres : aucun raccord au milieu
	_degrade(ci, retour * Rect2(q.position + Vector2(0, roundf(q.size.y * 0.46)), Vector2(q.size.x, q.size.y - roundf(q.size.y * 0.46))), Color(0, 0, 0, 0.0), bas)
	if q.size.x > q.size.y * 1.8:
		var hr := r.size.y
		var x0 := r.position.x + r.size.x * (0.14 + 0.12 * (posmod(cle >> 4, 100) / 100.0))
		var pente := hr * 0.55
		var vif := Color(1, 0.97, 0.94, (0.17 if barre else 0.13) * clair)
		var rien := Color(1, 0.97, 0.94, 0.0)
		for bande in [[0.0, hr * 0.55], [hr * 0.72, hr * 0.16]]:
			var g: float = x0 + bande[0]
			var m: float = bande[1]
			for cote in [[g, g + m * 0.5, rien, vif], [g + m * 0.5, g + m, vif, rien]]:
				ci.draw_polygon(PackedVector2Array([Vector2(cote[0] + pente, r.position.y), Vector2(cote[1] + pente, r.position.y), Vector2(cote[1], r.end.y), Vector2(cote[0], r.end.y)]),
					PackedColorArray([cote[2], cote[3], cote[3], cote[2]]))
	if relief:
		_bords_tailles(ci, q, retour, echelle, matiere, presse, 0.6 if barre else 1.0)
	return true


static func _degrade(ci: CanvasItem, r: Rect2, haut: Color, bas: Color) -> void:
	ci.draw_polygon(PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]), PackedColorArray([haut, haut, bas, bas]))


## Bords d'une pierre taillée, au pixel près : filet de métal (bronze autour du rouge, argent autour du bleu, comme les images de
## l'utilisateur), rainure noire, puis biseau clair en haut et à gauche, sombre en bas et à droite (l'inverse si elle est enfoncée).
static func _bords_tailles(ci: CanvasItem, q: Rect2, retour: Transform2D, echelle: float, matiere: String, presse: bool, eclat := 1.0) -> void:
	var px := maxf(1.0, roundf(echelle))
	var biseau := maxf(2.0, roundf(clampf(q.size.y / echelle * 0.085, 1.5, 3.2) * echelle))
	var metal: Array = {"rouge": [Color8(176, 122, 54), Color8(70, 42, 14)], "rouge_veine": [Color8(176, 122, 54), Color8(70, 42, 14)], "bleu": [Color8(176, 182, 196), Color8(62, 68, 84)],
		"noir": [Color8(168, 168, 172), Color8(58, 58, 62)]}.get(couleur_deroulants() if matiere.begins_with("magie_") or matiere.begins_with("carac_") else matiere, [Color8(104, 98, 90), Color8(44, 41, 38)])
	var i := q.grow(-2.0 * px)
	var c := i.grow(-biseau)
	if c.size.x < 2 or c.size.y < 2:
		return
	var lum := Color(1, 0.93, 0.86, 0.34 * eclat)
	var lum2 := Color(1, 0.93, 0.86, 0.17 * eclat)
	var omb := Color(0, 0, 0, 0.42)
	var omb2 := Color(0, 0, 0, 0.60)
	for cote in [[i.position, Vector2(i.end.x, i.position.y), Vector2(c.end.x, c.position.y), c.position, omb2 if presse else lum],
			[i.position, c.position, Vector2(c.position.x, c.end.y), Vector2(i.position.x, i.end.y), omb if presse else lum2],
			[Vector2(i.end.x, i.position.y), i.end, c.end, Vector2(c.end.x, c.position.y), lum2 if presse else omb],
			[Vector2(i.position.x, i.end.y), Vector2(c.position.x, c.end.y), c.end, i.end, lum2 if presse else omb2]]:
		ci.draw_colored_polygon(retour * PackedVector2Array([cote[0], cote[1], cote[2], cote[3]]), cote[4])
	# Arête vive entre le biseau et la face
	if not presse:
		ci.draw_rect(retour * Rect2(c.position, Vector2(c.size.x, 1)), Color(1, 0.95, 0.9, 0.38 * eclat))
		ci.draw_rect(retour * Rect2(c.position, Vector2(1, c.size.y)), Color(1, 0.95, 0.9, 0.20 * eclat))
	for etape in [[q, metal[0], metal[1]], [q.grow(-px), Color8(8, 5, 4), Color8(8, 5, 4)]]:
		var e: Rect2 = etape[0]
		ci.draw_rect(retour * Rect2(e.position, Vector2(e.size.x, px)), etape[1])
		ci.draw_rect(retour * Rect2(e.position + Vector2(0, px), Vector2(px, e.size.y - px)), etape[1])
		ci.draw_rect(retour * Rect2(e.position.x + px, e.end.y - px, e.size.x - px, px), etape[2])
		ci.draw_rect(retour * Rect2(e.end.x - px, e.position.y + px, px, e.size.y - 2 * px), etape[2])


## Pierre réduite à l'échelle de l'écran (l'image compte 3 pixels par unité du jeu) ; null si elle manque.
static func _pierre_reduite(matiere: String, echelle: float) -> Texture2D:
	var cle := "pierre/%s/%.3f" % [matiere, echelle]
	if not _pieces.has(cle):
		_pieces[cle] = null
		var chemin := "res://images/interface/pierres/%s.png" % matiere
		if ResourceLoader.exists(chemin):
			var img: Image = load(chemin).get_image()
			if img != null:
				if img.is_compressed():
					img.decompress()
				img.clear_mipmaps()
				img.convert(Image.FORMAT_RGB8)
				img.resize(maxi(8, roundi(img.get_width() * echelle / 3.0)), maxi(8, roundi(img.get_height() * echelle / 3.0)), Image.INTERPOLATE_LANCZOS)
				_pieces[cle] = ImageTexture.create_from_image(img)
	return _pieces[cle]


## Flèche d'or à facettes (menus déroulants, ascenseurs) ; ``sens`` : 1 vers le bas, -1 vers le haut.
static func _fleche_or(ci: CanvasItem, r: Rect2, sens: int, presse := false) -> void:
	var c := r.get_center() + (Vector2(0, 1) if presse else Vector2.ZERO)
	var t := minf(r.size.x, r.size.y) * 0.27
	var g := c + Vector2(-t, -t * 0.62 * sens)
	var d := c + Vector2(t, -t * 0.62 * sens)
	var p := c + Vector2(0, t * 0.82 * sens)
	var m := c + Vector2(0, -t * 0.12 * sens)
	ci.draw_polyline(PackedVector2Array([g, d, p, g, d]), Color8(20, 10, 2), 2.6, true)
	ci.draw_colored_polygon(PackedVector2Array([g, d, m]), Color8(255, 232, 132) if sens > 0 else Color8(150, 100, 22))
	ci.draw_colored_polygon(PackedVector2Array([g, m, p]), Color8(226, 178, 58))
	ci.draw_colored_polygon(PackedVector2Array([m, d, p]), Color8(166, 114, 26))


## Case à cocher et son libellé (faux : images absentes).
static func case_a_cocher(ci: CanvasItem, r: Rect2, libelle: String, cochee: bool, survol := false, taille := 13) -> bool:
	var presse := _presse(ci, r)
	var cote := 22.0
	var c := Rect2(r.position.x, r.get_center().y - cote / 2.0, cote, cote)
	# Écrin de pierre noire cerclé d'or ; cochée, une croix taillée dans le rubis ou le saphir (outils/generer_icones_menus.py)
	if not pierre(ci, c, "noir", survol, presse, "case"):
		return false
	ci.draw_rect(c.grow(-3), Color8(10, 7, 8))
	ci.draw_rect(c.grow(-0.5), OR if survol else Color8(196, 148, 70), false, 1.0)
	if cochee:
		image_nette(ci, "croix_" + couleur_deroulants(), c.get_center(), cote + 1.0, 0.0, Color(0.75, 0.75, 0.75) if presse else Color(1.12, 1.12, 1.12))
	texte(ci, libelle, Vector2(r.position.x + cote + 7, r.get_center().y), OR if cochee else TEXTE, taille, true, r.size.x - cote - 8, "midleft")
	return true


## Bouton arrondi avec son libellé centré.
static func bouton(ci: CanvasItem, r: Rect2, libelle: String, couleur := BOUTON_NEUTRE, survol := false, actif := true,
		taille := 16) -> void:
	var fond_bouton: Color
	var encre: Color
	var presse := _presse(ci, r, actif)
	if not actif:
		fond_bouton = Color8(45, 42, 52)
		encre = GRISE
	else:
		fond_bouton = eclaircir(couleur, 30) if survol else couleur
		encre = Color8(255, 236, 190)
	if _fond_bouton(ci, r, survol, actif, "noir" if libelle.begins_with("Quitter") else ("oppose" if libelle in ["Nouvelle partie", "Reprendre"] else ""), presse, libelle):
		encre = Color8(255, 226, 150) if actif else Color8(140, 134, 125)
	else:
		rect(ci, r, fond_bouton, 0, 6)
		rect(ci, r, BRONZE if actif else Color8(70, 66, 78), 1, 6)
		if presse:
			_creux(ci, r)
	while taille > 12 and taille_texte(libelle, taille, true).x > r.size.x - 10:
		taille -= 1
	texte(ci, libelle, r.get_center() + (Vector2(1, 2) if presse else Vector2.ZERO), encre.darkened(0.15) if presse else encre, taille, true,
		r.size.x - 10, "center")


## Onglet (doré lorsqu'il est choisi).
static func onglet(ci: CanvasItem, r: Rect2, libelle: String, choisi: bool, survol := false, taille := 15) -> void:
	var presse := _presse(ci, r)
	if not _fond_bouton(ci, r, survol and not choisi, true, "" if choisi else "noir", presse, libelle):
		rect(ci, r, BOUTON_ROUGE if choisi else (LIGNE_SURVOL if survol else LIGNE), 0, 6)
		rect(ci, r, BRONZE, 1, 6)
	texte(ci, libelle, r.get_center() + (Vector2(1, 2) if presse else Vector2.ZERO), OR if choisi else TEXTE, taille, choisi, r.size.x - 8, "center")


## Bouton d'un type de magie (2026-12-28, demande de l'utilisateur) : un onglet comme les autres, taillé dans la pierre précieuse du type
## (outils/generer_pierres.py, MAGIE). ``eteint`` : un autre type est choisi.
const ENCRES_MAGIE := {"lumière": Color8(44, 36, 62), "foudre": Color8(30, 14, 0)}


static func onglet_magie(ci: CanvasItem, r: Rect2, libelle: String, element: String, choisi: bool, survol := false, eteint := false, taille := 13) -> void:
	var presse := _presse(ci, r)
	if not pierre(ci, r, "magie_" + element.replace("è", "e"), survol and not choisi, presse, libelle):
		rect(ci, r, BOUTON_ROUGE if choisi else LIGNE, 0, 6)
	if eteint and not survol:
		ci.draw_rect(r.grow(-1), Color(0, 0, 0, 0.38))
	if choisi:
		ci.draw_rect(r.grow(1), OR, false, 2.0)
	texte(ci, libelle, r.get_center() + (Vector2(1, 2) if presse else Vector2.ZERO), BLANC if eteint and not survol else ENCRES_MAGIE.get(element, BLANC), taille, true, r.size.x - 8, "center")


## Info-bulle à côté d'un rectangle, sans sortir de l'écran. ``lignes`` : textes ou [texte, couleur].
static func infobulle(ci: CanvasItem, titre: String, lignes: Array, ancre: Rect2, largeur := 300, couleur_titre := OR) -> void:
	var marge := 10
	var rendu := []
	if titre != "":
		for morceau in decouper(titre, 16, true, largeur - 2 * marge):
			rendu.append([morceau, couleur_titre, 16, true])
	for l in lignes:
		var contenu: String
		var couleur := TEXTE
		if l is Array:
			contenu = str(l[0])
			couleur = l[1]
		else:
			contenu = str(l)
		for morceau in decouper(contenu, 14, false, largeur - 2 * marge):
			rendu.append([morceau, couleur, 14, false])
	var hauteur := 2.0 * marge
	for r in rendu:
		hauteur += hauteur_ligne(r[2], r[3]) + 2
	var x := ancre.end.x + 10 if ancre.end.x + 10 + largeur <= LARGEUR - 4 else ancre.position.x - 10 - largeur
	x = maxf(4, minf(x, LARGEUR - largeur - 4))
	var y := maxf(4, minf(ancre.position.y, HAUTEUR - hauteur - 4))
	var carte := Rect2(x, y, largeur, hauteur)
	_poser_gemmes(ci, carte.grow(5))
	rect(ci, carte, Color8(15, 13, 22, 238), 0, 8)
	rect(ci, carte, BRONZE, 1, 8)
	var cy := y + marge
	for r in rendu:
		texte(ci, r[0], Vector2(x + marge, cy), r[1], r[2], r[3])
		cy += hauteur_ligne(r[2], r[3]) + 2


## Message de confirmation (texte gras ombré sur fond sombre).
## Message centré sur ``position`` ; au-delà de MESSAGE_LARGEUR_MAX pixels, il passe à la ligne.
const MESSAGE_LARGEUR_MAX := 820.0


static func message(ci: CanvasItem, contenu: String, position: Vector2, couleur := OR, taille := 15) -> void:
	var lignes := decouper(contenu, taille, true, MESSAGE_LARGEUR_MAX)
	var hl := hauteur_ligne(taille, true)
	var largeur := 0.0
	for l in lignes:
		largeur = maxf(largeur, taille_texte(l, taille, true).x)
	var r := rect_ancre(Vector2(largeur, hl * lignes.size()), position, "center")
	rect(ci, Rect2(r.position.x - 12, r.position.y - 5, r.size.x + 24, r.size.y + 10), Color8(0, 0, 0, 170), 0, 6)
	for i in lignes.size():
		var pl := Vector2(position.x - taille_texte(lignes[i], taille, true).x / 2.0, r.position.y + i * hl)
		texte(ci, lignes[i], pl + Vector2(1, 1), NOIR, taille, true)
		texte(ci, lignes[i], pl, couleur, taille, true)


## Pointe dorée des menus déroulants et des ascenseurs (``sens`` : 1 vers le bas, -1 vers le haut).
static func _pointe(ci: CanvasItem, r: Rect2, sens: int, couleur := OR) -> void:
	var c := r.get_center()
	var t := minf(r.size.x, r.size.y) * 0.28
	polygone(ci, PackedVector2Array([c + Vector2(-t, -t * 0.7 * sens), c + Vector2(t, -t * 0.7 * sens), c + Vector2(0, t * 0.9 * sens)]), couleur)


## Couleur des pierres (boutons, barres, ascenseurs), choisie dans le menu Options. Les images données par l'utilisateur
## (2026-12-28) en ont fixé les teintes et la forme ; elles ne sont plus dans le projet.
const COULEURS_DEROULANTS := ["rouge", "bleu"]
const OPTIONS := "user://options.cfg"
static var _couleur_deroulants := ""
static var _pieces := {}


static func couleur_deroulants() -> String:
	if _couleur_deroulants == "":
		var cfg := ConfigFile.new()
		cfg.load(OPTIONS)
		_couleur_deroulants = String(cfg.get_value("affichage", "deroulants", "rouge"))
		if not _couleur_deroulants in COULEURS_DEROULANTS:
			_couleur_deroulants = "rouge"
	return _couleur_deroulants


static func couleur_opposee() -> String:
	return "bleu" if couleur_deroulants() == "rouge" else "rouge"


static func choisir_couleur_deroulants(couleur: String) -> void:
	_couleur_deroulants = couleur
	var cfg := ConfigFile.new()
	cfg.load(OPTIONS)
	cfg.set_value("affichage", "deroulants", couleur)
	cfg.save(OPTIONS)


## Zone cliquable dessinée à la main (tuile, ligne d'une liste) : elle s'enfonce comme un bouton. À appeler après l'avoir dessinée.
static func enfoncer(ci: CanvasItem, r: Rect2, actif := true) -> bool:
	var presse := _presse(ci, r, actif)
	if presse:
		_creux(ci, r)
	return presse


## Comme ``enfoncer``, sans rien dessiner : à l'appelant de montrer l'enfoncement.
static func enfoncee(ci: CanvasItem, r: Rect2, actif := true) -> bool:
	return _presse(ci, r, actif)


## Rubis (ou saphir) serti d'or, centré : la gemme de l'utilisateur (slider-knob, 17 x 17) en version lisse, calculée depuis ses pixels
## exacts par outils/lisser_gemmes.py.
##
## Les gemmes passent au-dessus des textes et des barres (demande de l'utilisateur, 2026-12-28) : sur une couche d'Ecran qui les attend
## (métadonnée « gemmes »), elles sont notées puis dessinées après tout le reste. Une fenêtre ou une info-bulle ouverte par-dessus les
## recouvre quand même : voir _poser_gemmes.
static func gemme(ci: CanvasItem, centre: Vector2, diametre: float) -> void:
	if ci.has_meta("gemmes"):
		ci.get_meta("gemmes").append([centre, diametre])
	else:
		_dessiner_gemme(ci, centre, diametre)


## Prépare une couche à retenir ses gemmes ; à appeler avant de la dessiner.
static func attendre_gemmes(ci: CanvasItem) -> void:
	ci.set_meta("gemmes", [])


## Dessine sur ``ci`` les gemmes retenues par ``source``.
static func montrer_gemmes(ci: CanvasItem, source: CanvasItem) -> void:
	for g in source.get_meta("gemmes", []):
		_dessiner_gemme(ci, g[0], g[1])


## Une fenêtre va couvrir ``zone`` : les gemmes déjà notées dont le centre s'y trouve sont dessinées tout de suite, donc dessous.
static func _poser_gemmes(ci: CanvasItem, zone: Rect2) -> void:
	if not ci.has_meta("gemmes"):
		return
	var reste := []
	for g in ci.get_meta("gemmes"):
		if zone.has_point(g[0]):
			_dessiner_gemme(ci, g[0], g[1])
		else:
			reste.append(g)
	ci.set_meta("gemmes", reste)


static func _dessiner_gemme(ci: CanvasItem, centre: Vector2, diametre: float) -> void:
	if image_nette(ci, couleur_deroulants(), centre, diametre):
		return
	var r := diametre / 2.0
	cercle(ci, centre, r, Color8(30, 16, 6))
	cercle(ci, centre, r * 0.9, Color8(214, 164, 66))
	cercle(ci, centre, r * 0.65, Color8(140, 10, 14))
	cercle(ci, centre - Vector2(r, r) * 0.2, r * 0.2, Color8(255, 150, 140))


## Image carrée de images/interface/gemmes, réduite d'avance à sa taille exacte à l'écran et calée sur ses pixels, donc nette. ``haut`` :
## part masquée depuis le haut (0 à 1). Faux si l'image manque.
static func image_nette(ci: CanvasItem, nom: String, centre: Vector2, diametre: float, haut := 0.0, teinte := Color.WHITE) -> bool:
	var vers_ecran := ci.get_viewport().get_final_transform() * ci.get_global_transform_with_canvas()
	var echelle := vers_ecran.get_scale().x
	if echelle <= 0.0:
		return false
	var cote := maxi(8, roundi(diametre * echelle))
	var t := _gemme_reduite(nom, cote)
	if t == null:
		return false
	var coin := (vers_ecran * (centre - Vector2.ONE * cote / echelle / 2.0)).round()
	var masque := roundi(cote * haut)
	if masque < cote:
		ci.draw_texture_rect_region(t, Rect2(vers_ecran.affine_inverse() * (coin + Vector2(0, masque)), Vector2(cote, cote - masque) / echelle),
			Rect2(0, masque, cote, cote - masque), teinte)
	return true


## Gemme lisse réduite à ``cote`` pixels d'écran ; null si l'image manque.
static func _gemme_reduite(nom: String, cote: int) -> Texture2D:
	var cle := "gemme/%s/%d" % [nom, cote]
	if not _pieces.has(cle):
		_pieces[cle] = null
		var chemin := "res://images/interface/gemmes/%s.png" % nom
		if ResourceLoader.exists(chemin):
			var img: Image = load(chemin).get_image()
			if img.is_compressed():
				img.decompress()
			img.clear_mipmaps()
			img.resize(cote, cote, Image.INTERPOLATE_LANCZOS)
			_pieces[cle] = ImageTexture.create_from_image(img)
	return _pieces[cle]


## Barre d'un menu déroulant, dans le style de Warcraft II (demande de l'utilisateur, 2026-12-28) : pierre rouge ou bleue, texte
## doré, bouton à flèche à droite.
static func barre_deroulante(ci: CanvasItem, r: Rect2, libelle: String, ouvert: bool, survol := false, taille := 14) -> void:
	var presse := _presse(ci, r)
	var f := Rect2(r.end.x - r.size.y, r.position.y, r.size.y, r.size.y)
	if pierre(ci, Rect2(r.position, Vector2(r.size.x - r.size.y, r.size.y)), couleur_deroulants(), survol, presse, "barre" + str(r.size.x)):
		pierre(ci, f, couleur_deroulants(), survol, presse, "fleche")
		_fleche_or(ci, f, -1 if ouvert else 1, presse)
		texte(ci, libelle, Vector2(r.position.x + 10, r.get_center().y) + (Vector2(1, 2) if presse else Vector2.ZERO), OR, taille, true, r.size.x - r.size.y - 14, "midleft")
		return
	rect(ci, r, Color8(128, 20, 16) if survol else Color8(98, 12, 10), 0, 6)
	rect(ci, r, BRONZE, 1, 6)
	var b := Rect2(r.end.x - r.size.y, r.position.y, r.size.y, r.size.y)
	ci.draw_rect(b.grow(-3), Color8(150, 24, 18) if survol else Color8(112, 16, 12))
	ci.draw_rect(b.grow(-3), Color8(40, 6, 4), false, 1.0)
	_pointe(ci, b, -1 if ouvert else 1)
	texte(ci, libelle, Vector2(r.position.x + 10, r.get_center().y), OR, taille, true, r.size.x - r.size.y - 14, "midleft")


## Barre de défilement verticale (ascenseur) : glissière de pierre rouge, flèches et rubis.
static func ascenseur(ci: CanvasItem, zone: Rect2, defilement: float, defilement_max: float, x: float) -> void:
	if defilement_max <= 0:
		return
	var g := Rect2(x - 6, zone.position.y, 14, zone.size.y)
	if pierre(ci, g, couleur_deroulants(), false, true, "glissiere"):
		for bout in [[g.position.y, -1], [g.end.y - 15, 1]]:
			var f := Rect2(g.position.x, bout[0], 14, 15)
			pierre(ci, f, couleur_deroulants(), false, false, "bout")
			_fleche_or(ci, f, bout[1])
	else:
		ci.draw_rect(g, Color8(82, 12, 10))
		ci.draw_rect(g, BRONZE, false, 1.0)
		_pointe(ci, Rect2(g.position, Vector2(14, 14)), -1)
		_pointe(ci, Rect2(g.position.x, g.end.y - 14, 14, 14), 1)
	gemme(ci, Vector2(g.get_center().x, lerpf(g.position.y + 23, g.end.y - 23, clampf(defilement / defilement_max, 0.0, 1.0))), 12)
