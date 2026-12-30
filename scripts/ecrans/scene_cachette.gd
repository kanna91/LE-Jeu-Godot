extends Ecran
## Le héros se cache du geôlier (2026-12-28, demande de l'utilisateur : une mise en scène, pour l'immersion). On voit la salle
## plongée dans le noir depuis la cachette : le geôlier sort de l'ombre, sa lanterne éclaire la salle, il s'arrête et cherche ; le cœur
## s'emballe. Réussi : il repart. Raté : il vient droit sur le héros. Le sort est déjà tiré, la scène ne fait que le montrer.
## Un clic ou une touche passe la scène. Aussi pour un ennemi ordinaire (``ennemi``) : plus courte, sans lanterne, à la clarté de la lune.

const ENTREE := 0.8       # la salle s'éteint
const MARCHE := 2.8       # il sort de l'ombre
const ARRET := 1.7        # il cherche
const DEPART := 2.8       # il repart...
const ATTAQUE := 1.0      # ... ou il vient
const HAUTEUR := 330.0
const PIEDS := 452.0
const X_ENTREE := 215.0
const X_ARRET := 455.0
## Flamme de la lanterne dans chaque image du geôlier (part de la largeur et de la hauteur ; outils/reperer_lanterne.py).
static var _lanterne := {}

const SHADER_SALLE := "shader_type canvas_item;
uniform vec2 lampe = vec2(0.5);
uniform float format = 1.78;
uniform float force = 0.0;
uniform float noir = 1.0;
uniform vec3 clarte = vec3(1.45, 0.98, 0.58);
uniform int nombre = 0;  // passages éclairés (VueCachette) : x, y, rayon, force
uniform vec4 passages[6];
void fragment() {
	vec3 c = texture(TEXTURE, UV).rgb;
	float d = length((SCREEN_UV - lampe) * vec2(format, 1.0));
	vec3 nuit = c * vec3(0.10, 0.12, 0.18);
	vec3 chaud = c * clarte * exp(-d * d / 0.13) * force;
	for (int i = 0; i < nombre; i++) {
		float e = length((SCREEN_UV - passages[i].xy) * vec2(format, 1.0)) / passages[i].z;
		chaud += (c * vec3(1.60, 1.02, 0.55) + vec3(0.150, 0.080, 0.024)) * exp(-e * e) * passages[i].w;
	}
	COLOR = vec4(mix(c, nuit + chaud, noir), 1.0);
}"
## Bords de la cachette : une ouverture irrégulière dans le noir, qui respire et prend un peu de la lumière.
const SHADER_CACHETTE := "shader_type canvas_item;
uniform float format = 1.78;
uniform float ouverture = 1.0;
uniform float souffle = 0.0;
uniform float lueur = 0.0;
uniform int nombre = 0;
uniform vec4 passages[6];
uniform vec4 heros = vec4(0.0);  // x, y, rayon, force : on suit le héros qui part (VueCachette)
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float bruit(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y);
}
void fragment() {
	vec2 p = (SCREEN_UV - vec2(0.5, 0.5 + souffle * 0.006)) * vec2(format, 1.0);
	float bord = bruit(p * 5.0) * 0.10 + bruit(p * 17.0) * 0.035 + bruit(p * 60.0) * 0.010;
	float d = length(p / vec2(0.80, 0.43) / ouverture) - 1.0 + bord * 1.6;
	float a = smoothstep(-0.22, 0.12, d);
	float lisere = exp(-pow((d - 0.02) / 0.10, 2.0)) * lueur;
	for (int i = 0; i < nombre; i++) {
		float e = length((SCREEN_UV - passages[i].xy) * vec2(format, 1.0)) / passages[i].z;
		a *= 1.0 - min(1.0, passages[i].w * 1.6) * exp(-e * e * 0.8 - bord);
	}
	if (heros.w > 0.0) {
		float e = length((SCREEN_UV - heros.xy) * vec2(format, 0.75)) / heros.z;
		a *= 1.0 - heros.w * exp(-e * e - bord);
	}
	COLOR = vec4(vec3(0.010, 0.009, 0.014) + vec3(0.035, 0.019, 0.008) * lisere, a);
}"

static var _halo: GradientTexture2D

var salle: SallePeinte
var reussie := true
var temps := 0.0
var cachette: Control
var ennemi := {}
var _noeud: Node2D
var _prochain_battement := 0.5
var _sons := []


func preparer(s: SallePeinte, r: bool, e := {}) -> Ecran:
	salle = s
	reussie = r
	ennemi = e
	particules_fond = false
	couche_fond.material = _materiau(SHADER_SALLE)
	if not ennemi.is_empty():
		couche_fond.material.set_shader_parameter("clarte", Vector3(0.75, 0.88, 1.10))
		_noeud = Node2D.new()
		_noeud.draw.connect(_dessiner_ennemi)
		couche_contenu.add_child(_noeud)
	cachette = _couche(func(ci): ci.draw_rect(Ui.plein(ci), Color.BLACK))
	cachette.material = _materiau(SHADER_CACHETTE)
	move_child(cachette, couche_gemmes.get_index())
	if _halo == null:
		var g := Gradient.new()
		g.offsets = PackedFloat32Array([0.0, 0.12, 0.45, 1.0])
		g.colors = PackedColorArray([Color(1, 0.85, 0.5, 0.95), Color(1, 0.62, 0.25, 0.5), Color(0.8, 0.35, 0.1, 0.13), Color(0, 0, 0, 0)])
		_halo = GradientTexture2D.new()
		_halo.gradient = g
		_halo.fill = GradientTexture2D.FILL_RADIAL
		_halo.fill_from = Vector2(0.5, 0.5)
		_halo.fill_to = Vector2(1.0, 0.5)
		_halo.width = 256
		_halo.height = 256
	return self


static func _materiau(code: String) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = code
	return m


func duree() -> float:
	return ENTREE + MARCHE + ARRET + (DEPART if reussie else ATTAQUE)


## Où en est le geôlier : {vue, image, pieds, hauteur, lumiere (0 à 1)}.
func geolier() -> Dictionary:
	var t := temps - ENTREE
	var pas := 0.01366 * HAUTEUR  # une image de marche par foulée, comme dans les salles
	if t < MARCHE:
		var k := clampf(t / MARCHE, 0.0, 1.0)
		var x := lerpf(X_ENTREE, X_ARRET, k)
		return {"vue": "profil", "image": int((x - X_ENTREE) / pas), "pieds": Vector2(x, PIEDS), "hauteur": HAUTEUR,
			"lumiere": smoothstep(0.0, 0.55, k) * 0.85}
	t -= MARCHE
	var arret := int((X_ARRET - X_ENTREE) / pas)
	if t < ARRET:
		return {"vue": "profil" if t < 0.35 else "face", "image": arret if t < 0.35 else 0, "pieds": Vector2(X_ARRET, PIEDS), "hauteur": HAUTEUR,
			"lumiere": 0.85 + 0.35 * smoothstep(0.35, 1.1, t)}
	t -= ARRET
	if reussie:
		var k := clampf(t / DEPART, 0.0, 1.0)
		var x := X_ARRET + (X_ARRET - X_ENTREE) * k
		return {"vue": "profil", "image": arret + int((x - X_ARRET) / pas), "pieds": Vector2(x, PIEDS), "hauteur": HAUTEUR,
			"lumiere": 1.2 * (1.0 - smoothstep(0.25, 1.0, k))}
	var v := pow(clampf(t / ATTAQUE, 0.0, 1.0), 2.0)
	return {"vue": "face", "image": int(t * 26.0), "pieds": Vector2(lerpf(X_ARRET, 480.0, v), lerpf(PIEDS, 1180.0, v)),
		"hauteur": HAUTEUR * lerpf(1.0, 3.6, v), "lumiere": 1.2 + v}


func _rect_geolier(g: Dictionary) -> Rect2:
	var tex: Texture2D = _image(g)
	var taille := Vector2(g["hauteur"] * tex.get_width() / float(tex.get_height()), g["hauteur"])
	return Rect2(g["pieds"] - Vector2(taille.x / 2.0, taille.y), taille)


func _image(g: Dictionary) -> Texture2D:
	var images := PresencesSalle.images_marche("geolier", g["vue"])
	return images[int(g["image"]) % images.size()]


func _lampe(g: Dictionary) -> Vector2:
	var r := _rect_geolier(g)
	if _lanterne.is_empty():
		_lanterne = JSON.parse_string(FileAccess.get_file_as_string("res://images/pnj/geolier_anim/lanterne.json"))
	var points: Array = _lanterne[g["vue"]]
	var p: Array = points[int(g["image"]) % points.size()]
	return r.position + Vector2(p[0], p[1]) * r.size


func _mise_a_jour(delta: float) -> void:
	temps += delta * (1.0 if ennemi.is_empty() else 1.5)
	if _noeud != null:
		salle.presences.temps += delta  # la salle est en pause : son animation continue ici
		_noeud.queue_redraw()
	var g := geolier()
	var zone := Ui.plein(self)
	var lampe: Vector2 = ((_lampe(g) if ennemi.is_empty() else g["pieds"] - Vector2(0, g["hauteur"] * 0.4)) - zone.position) / zone.size
	var vacille := 1.0 + 0.05 * sin(temps * 13.0) + 0.04 * sin(temps * 29.0)
	var salle_m: ShaderMaterial = couche_fond.material
	salle_m.set_shader_parameter("lampe", lampe)
	salle_m.set_shader_parameter("format", zone.size.x / zone.size.y)
	salle_m.set_shader_parameter("force", g["lumiere"] * vacille)
	salle_m.set_shader_parameter("noir", smoothstep(0.0, ENTREE, temps))
	var m: ShaderMaterial = cachette.material
	m.set_shader_parameter("format", zone.size.x / zone.size.y)
	m.set_shader_parameter("ouverture", lerpf(2.6, 1.0, smoothstep(0.0, ENTREE, temps)))
	m.set_shader_parameter("lueur", g["lumiere"] * vacille)
	var cherche := temps > ENTREE + MARCHE and temps < ENTREE + MARCHE + ARRET
	m.set_shader_parameter("souffle", 0.0 if cherche else sin(temps * 2.4))  # il retient son souffle
	if temps >= _prochain_battement:
		Sons.jouer("coeur", -4.0 if cherche else -10.0)
		_prochain_battement = temps + (0.5 if cherche else 0.95)
	_son_a(0.2, "pas_lourds", -7.0 if ennemi.is_empty() else -16.0)
	if ennemi.is_empty():
		_son_a(ENTREE + MARCHE + 0.35, "cles", -9.0)
		_son_a(ENTREE + MARCHE + ARRET, "pas_lourds" if reussie else "cles", -10.0 if reussie else 0.0)
	if temps >= duree() + 0.15:
		fermer()


func _son_a(instant: float, nom: String, db: float) -> void:
	if temps >= instant and not instant in _sons:
		_sons.append(instant)
		Sons.jouer(nom, db)


func _dessiner_fond(ci: Control) -> void:
	dessiner_salle(ci, salle)


## La salle peinte, sans rien d'autre (aussi pour VueCachette).
static func dessiner_salle(ci: Control, salle: SallePeinte) -> void:
	if salle == null or salle.fond == null:
		return
	var r := Rect2(salle.monde.position, Vector2(salle.fond.get_size()) * salle.monde.scale)
	if salle.miroir:
		ci.draw_set_transform(Vector2(r.position.x * 2.0 + r.size.x, 0), 0, Vector2(-1, 1))
	ci.draw_texture_rect(salle.sprite_fond.texture, r, false)
	ci.draw_set_transform(Vector2.ZERO)


## L'ennemi ordinaire, dessiné comme dans la salle, à la place du geôlier.
func _dessiner_ennemi() -> void:
	var g := geolier()
	var immobile := temps > ENTREE + MARCHE and temps < ENTREE + MARCHE + ARRET
	var clair := clampf(0.30 + 0.45 * float(g["lumiere"]), 0.0, 1.0)
	_noeud.modulate = Color(clair * 0.88, clair * 0.95, clair * 1.08, clampf(float(g["lumiere"]) * 1.6, 0.0, 1.0))
	_noeud.position = g["pieds"]
	dessiner_ordinaire(_noeud, salle, ennemi, g["hauteur"], Vector2(1, 0) if g["vue"] == "profil" else Vector2(0, 1), immobile, temps * 0.45)


## L'ennemi ``qui`` sur ``noeud``, à la taille de cette scène (``hauteur`` : celle du geôlier) ; ``parcouru`` : sa marche, en hauteurs.
## ``coup`` (0 à 1) : il frappe, s'il a une attaque animée. Renvoie la hauteur du haut de sa tête.
static func dessiner_ordinaire(noeud: Node2D, salle: SallePeinte, qui: Dictionary, hauteur: float, regard: Vector2, immobile: bool, parcouru: float,
		pieds := Vector2.ZERO, teinte := Color.WHITE, coup := 0.0) -> float:
	var presences: PresencesSalle = salle.presences
	var h := hauteur * (0.95 if qui.get("elite", false) or qui["genre"] in ["porteur", "imbattable"] else 0.76)
	var e := {"p": qui, "pos": Vector2(0, salle.heros.position.y), "regard": regard,
		"t_bouge": -INF if immobile else presences.temps, "parcouru": parcouru}
	if qui["genre"] == "imbattable":
		presences._marche_animee(noeud, e, h, "chevalier", pieds, teinte)
		return h
	var membre: Dictionary = Aventure.membres(qui)[0]
	var sorte: String = CombatAnime.TYPES.get(str(membre.get("sous_classe", "")), "")
	var jeu: Dictionary = CombatAnime.donnees()["gobelins"].get(sorte, {})
	if coup > 0.0 and jeu.get("anims", {}).has("attaque1"):
		var defn: Dictionary = jeu["anims"]["attaque1"]
		var tex := Ui.texture("combat_anime/gobelins/%s/attaque1_%02d.png" % [sorte, clampi(int(coup * int(defn["images"])), 0, int(defn["images"]) - 1)])
		var s := h * DonneesEnnemis.taille_de(DonneesEnnemis.sorte_de(membre)) / float(jeu["corps"])
		noeud.draw_set_transform(pieds, 0, Vector2(-s if regard.x < 0 else s, s))
		noeud.draw_texture_rect(tex, Rect2(-Vector2(defn["pieds"][0], defn["pieds"][1]), tex.get_size()), false, teinte)
		noeud.draw_set_transform(Vector2.ZERO)
		return h
	return presences._gobelin(noeud, e, membre, 0, pieds, h, teinte)


func _dessiner(ci: Control) -> void:
	if not ennemi.is_empty():
		return
	var g := geolier()
	var visible_a := clampf(float(g["lumiere"]) * 1.6, 0.0, 1.0)
	var clair := clampf(0.35 + 0.5 * float(g["lumiere"]), 0.0, 1.0)
	ci.draw_texture_rect(_image(g), _rect_geolier(g), false, Color(clair, clair * 0.9, clair * 0.8, visible_a))


func _dessiner_lumiere(ci: Control) -> void:
	if not ennemi.is_empty():
		return
	var g := geolier()
	var rayon := float(g["hauteur"]) * 0.62 * (1.0 + 0.04 * sin(temps * 13.0))
	ci.draw_texture_rect(_halo, Rect2(_lampe(g) - Vector2.ONE * rayon, Vector2.ONE * rayon * 2.0), false,
		Color(1, 1, 1, clampf(float(g["lumiere"]) * 0.75, 0.0, 1.0)))


func _dessiner_dessus(ci: Control) -> void:
	var fin := temps - (ENTREE + MARCHE + ARRET)
	var texte := "Vous vous tapissez dans l'ombre..."
	if fin > 0.0:
		texte = ("La lumière s'éloigne..." if ennemi.is_empty() else "Il ne vous a pas vu.") if reussie else ""
	elif temps > ENTREE + MARCHE + 0.3:
		texte = "Il s'arrête. Vous retenez votre souffle."
	if texte != "":
		Ui.texte(ci, texte, Vector2(Ui.LARGEUR / 2, Ui.HAUTEUR - 40), Ui.TEXTE, 18, true, null, "center")
	if not reussie and fin > ATTAQUE * 0.86:  # la main s'abat
		var k := clampf((fin / ATTAQUE - 0.86) / 0.14, 0.0, 1.0)
		ci.draw_rect(Ui.plein(ci), Color(0.45 * (1.0 - k), 0.02 * (1.0 - k), 0.0, minf(1.0, 0.35 + k)))
	elif reussie and temps > duree() - 0.4:
		ci.draw_rect(Ui.plein(ci), Color(0, 0, 0, clampf((temps - duree() + 0.4) / 0.4, 0.0, 1.0)))


func _evenement(ev: Dictionary) -> void:
	if temps > 0.4 and ev["type"] in ["touche", "clic"]:
		fermer()
