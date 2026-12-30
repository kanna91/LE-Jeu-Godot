class_name PassageDiscret
extends RefCounted
## Quitter une salle sans être vu (2026-12-29, demande de l'utilisateur ; remplace la traversée en temps réel). Le héros est caché, il
## choisit une direction, et un lancé de dés décide. La chance de chaque sortie part de BASE et perd ou gagne des points :
## longueur du passage à découvert, ennemi tout près du passage, bruit déjà fait, vue et ouïe de l'ennemi ; + 1d2 % tous les 2
## points de discrétion. Faire demi-tour (la sortie par où il est entré, juste à côté de sa cachette) : presque sans risque.

## Chance de départ en %, et bornes après tous les points.
const BASE := 85
const DEMI_TOUR := 95
const MINI := 10
## Points perdus par longueur de héros à découvert, et au plus.
const DECOUVERT := 5
const DECOUVERT_MAX := 40
## L'ennemi se tient à moins de PRES hauteurs de héros du passage.
const PRES := 1.3
const ENNEMI_PRES := 10
## Barre de bruit pleine (demi-tour : le quart).
const BRUIT := 20
## Points par hauteur de vue en plus ou en moins, et par 1.0 d'ouïe en plus ou en moins.
const VUE := 5.0
const OUIE := 10.0
## Pas de la grille du sol (pixels de l'image) ; un détour à l'abri vaut mieux que ce passage à découvert (poids des points).
const PAS := Vector2(10, 7)
const POIDS_ABRI := 0.4

var salle: SallePeinte
var graphe := AStar2D.new()
## Points du sol : id → position ; à l'abri (ombre, décor, cachette) ou non.
var sol := {}
var abri := {}
var cachette := -1
var _mesures := {}


func preparer(s: SallePeinte) -> PassageDiscret:
	salle = s
	_lire_sol()
	# Il se tapit à l'abri le plus proche de l'endroit où il se tient
	var d := INF
	for id in sol:
		var q: float = salle.presences._distance(sol[id], salle.heros.position) + (0.0 if abri[id] else 3.0)
		if q < d:
			d = q
			cachette = id
	return self


## Passage vers la ``sortie`` (rang dans l'image, -1 : bord du côté ``cote``) : {longueur, decouvert (hauteurs de héros), points}.
func mesurer(sortie: int, cote := "") -> Dictionary:
	var cle := "%d%s" % [sortie, cote]
	if _mesures.has(cle):
		return _mesures[cle]
	var ids := graphe.get_id_path(cachette, _proche(salle.point_entree(sortie)) if sortie >= 0 else _bord(cote))
	var m := {"longueur": 0.0, "decouvert": 0.0, "points": Array(ids).map(func(id): return sol[id])}
	for k in ids.size() - 1:
		var d: float = salle.presences._distance(sol[ids[k]], sol[ids[k + 1]])
		m["longueur"] += d
		m["decouvert"] += d * ((0.0 if abri[ids[k]] else 0.5) + (0.0 if abri[ids[k + 1]] else 0.5))
	_mesures[cle] = m
	return m


## Ce qui compte pour ce passage : [[raison, points], ...], le premier est la chance de départ. ``ennemis`` : [{pos, sens (Perceptions)}].
func raisons(mesure: Dictionary, ennemis: Array, bruit: float, demi_tour: bool) -> Array:
	var part := clampf(bruit / Fouille.BRUIT_MAX, 0.0, 1.0)
	if demi_tour:
		return _utiles([["Demi-tour", DEMI_TOUR], ["Bruit", -roundi(BRUIT * part / 4.0)]])
	var d: float = mesure["decouvert"]
	var pres := false
	var vue := -INF
	var ouie := -INF
	for e in ennemis:
		vue = maxf(vue, e["sens"]["vue"])
		ouie = maxf(ouie, e["sens"]["ouie"])
		pres = pres or mesure["points"].any(func(q): return salle.presences._distance(e["pos"], q) < PRES)
	var liste := [["Départ", BASE], [exposition(d), -mini(DECOUVERT_MAX, roundi(DECOUVERT * d))]]
	if pres:
		liste.append(["Tout près de lui", -ENNEMI_PRES])
	liste.append(["Bruit", -roundi(BRUIT * part)])
	if not ennemis.is_empty():
		var v := -roundi((vue - Perceptions.DEFAUT["vue"]) * VUE)
		var o := -roundi((ouie - Perceptions.DEFAUT["ouie"]) * OUIE)
		liste.append(["Il voit loin" if v < 0 else "Il voit mal", v])
		liste.append(["Il a l'ouïe fine" if o < 0 else "Il entend mal", o])
	return _utiles(liste)


static func _utiles(liste: Array) -> Array:
	return liste.filter(func(r): return r[1] != 0)


static func exposition(decouvert: float) -> String:
	return "Presque à l'abri" if decouvert < 1.0 else ("Un peu à découvert" if decouvert < 3.0 else ("À découvert" if decouvert < 5.0 else "Très à découvert"))


## Chance en %, avant la discrétion.
static func chance(liste: Array) -> int:
	return maxi(MINI, liste.reduce(func(total, r): return total + r[1], 0))


# ---------------------------------------------------------------------------
# Sol de la salle
# ---------------------------------------------------------------------------

func _lire_sol() -> void:
	var boite := Rect2()
	var premier := true
	for poly in salle.donnees["marche"]:
		for q in poly:
			boite = Rect2(q, Vector2.ZERO) if premier else boite.expand(q)
			premier = false
	# Vrai sol vu d'en haut : la profondeur s'allonge vers le fond, pour que les chemins ne trichent pas avec la perspective
	var profondeur := 0.0
	var colonnes := int(boite.size.x / PAS.x) + 1
	var y := boite.end.y
	var rang := 0
	while y >= boite.position.y:
		var h := salle.hauteur(y)
		for k in colonnes:
			var p := Vector2(boite.position.x + k * PAS.x, y)
			if salle.libre(p) and salle._sortie_sous(p) < 0:
				var id := rang * colonnes + k
				sol[id] = p
				abri[id] = salle.dans_cachette(p) or salle.point_cache(p) or salle.dans_ombre(p)
				graphe.add_point(id, Vector2((p.x - 384.0) / h, profondeur), POIDS_ABRI if abri[id] else 1.0)
				for v in [id - 1 if k > 0 else -1, id - colonnes, id - colonnes - 1 if k > 0 else -1, id - colonnes + 1 if k < colonnes - 1 else -1]:
					if sol.has(v):
						graphe.connect_points(id, v)
		profondeur += PAS.y / (h * salle.compression(y))
		y -= PAS.y
		rang += 1
	_garder_un_seul_sol()


## Le plus grand morceau de sol d'un seul tenant : les autres ne s'atteignent pas.
func _garder_un_seul_sol() -> void:
	var vus := {}
	var mieux := []
	for depart in sol:
		if vus.has(depart):
			continue
		var lot := [depart]
		vus[depart] = true
		var i := 0
		while i < lot.size():
			for v in graphe.get_point_connections(lot[i]):
				if not vus.has(v):
					vus[v] = true
					lot.append(v)
			i += 1
		if lot.size() > mieux.size():
			mieux = lot
	var gardes := {}
	for id in mieux:
		gardes[id] = true
	for id in sol.keys():
		if not gardes.has(id):
			graphe.remove_point(id)
			sol.erase(id)


func _proche(p: Vector2) -> int:
	var mieux := -1
	var d := INF
	for id in sol:
		var q: float = ((sol[id] - p) * Vector2(1, 1.6)).length_squared()
		if q < d:
			d = q
			mieux = id
	return mieux


func _bord(cote: String) -> int:
	var vers: Vector2 = {"haut": Vector2(0, -1), "gauche": Vector2(-1, 0.2), "droite": Vector2(1, 0.2)}.get(cote, Vector2(0, 1))
	var mieux := -1
	var d := -INF
	for id in sol:
		if sol[id].dot(vers) > d:
			d = sol[id].dot(vers)
			mieux = id
	return mieux
