class_name Dessins
extends RefCounted
## Dessins propres au jeu, partagés par plusieurs écrans :
## boules de vie et de mana, pastilles d'altérations.


## Vie (rubis) ou mana (saphir) : globe de verre serti d'or, rempli de liquide jusqu'à ``pourcentage`` (outils/generer_boules.py).
## ``couleur`` : rouge (vie), bleue (mana) ou violette (âmes).
static func sphere(ci: CanvasItem, centre: Vector2, couleur: Color, pourcentage: float, texte = null, diametre := 92.0) -> void:
	var sorte := "violet" if couleur.r > 0.35 and couleur.b > 0.35 else ("bleu" if couleur.b > couleur.r else "rouge")
	const GLOBE := 15.68 / 17.0  # part du globe dans l'image, le reste est l'anneau d'or
	var niveau := clampf(pourcentage, 0.0, 1.0)
	if niveau < 1.0:
		Ui.image_nette(ci, "boule_vide", centre, diametre)
	if niveau > 0.0:
		# Il reste une trace de liquide tant que la jauge n'est pas vide, et un vide visible dès qu'elle n'est plus pleine
		var n := 1.0 if niveau >= 1.0 else clampf(niveau, 0.07, 0.95)
		Ui.image_nette(ci, "boule_" + sorte, centre, diametre,
			0.0 if n >= 1.0 else 0.5 + GLOBE * (0.5 - n))
		if n < 1.0:
			# Surface du liquide : l'ellipse vue légèrement d'en haut
			var rayon := diametre * GLOBE / 2.0
			var h := rayon * (2.0 * n - 1.0)
			var demi := sqrt(maxf(0.0, rayon * rayon - h * h)) - 0.5
			var ellipse := PackedVector2Array()
			for i in 40:
				ellipse.append(centre + Vector2(cos(TAU * i / 40.0) * demi, -h + sin(TAU * i / 40.0) * demi * 0.11))
			var clair: Color = {"rouge": Color8(206, 40, 30), "bleu": Color8(58, 132, 226), "violet": Color8(52, 16, 88)}[sorte]
			ci.draw_colored_polygon(ellipse, clair.darkened(0.25))
			ellipse.append(ellipse[0])
			ci.draw_polyline(ellipse, Color(clair.lightened(0.35), 0.8), 0.9, true)
	Ui.image_nette(ci, "boule_verre", centre, diametre)
	if texte != null:
		Ui.texte(ci, texte, centre + Vector2(1, 1), Ui.NOIR, 14, true, null, "center")
		Ui.texte(ci, texte, centre, Ui.BLANC, 14, true, null, "center")


## Pastilles des altérations actives (vert : bonus, rouge : malus) : [[rect, nom, données], ...].
static func alterations(ci: CanvasItem, combattant, x: float, y: float, largeur_max: float, abrege := false) -> Array:
	var pastilles := []
	var depart := x
	for a in Alterations.resume(combattant):
		var nom: String = a[0]
		var libelle: String = a[1]
		var t := libelle
		if abrege:
			t = "G. vuln." if Alterations.petite_de(nom) != "" else libelle.substr(0, 4) + "."
		if a[3] > 1:
			t += " ×%d" % a[3]
		t += " %s" % str(int(a[2]))
		var taille := 11 if abrege else 12
		var r := Rect2(x, y, Ui.taille_texte(t, taille, true).x + 10, 18)
		if r.end.x > depart + largeur_max:
			break
		var bonus: bool = a[4]
		Ui.rect(ci, r, Color8(30, 95, 45) if bonus else Color8(115, 32, 32), 0, 9)
		Ui.rect(ci, r, Color8(120, 230, 130) if bonus else Color8(255, 120, 100), 1, 9)
		Ui.texte(ci, t, Vector2(r.position.x + 5, r.position.y + 2), Ui.BLANC, taille, true)
		pastilles.append([r, nom, combattant.alteration.get(nom, {})])
		x = r.end.x + 4
	return pastilles


## Info-bulle d'une pastille d'altération survolée (renvoie true si une bulle est affichée).
static func infobulle_alterations(ci: CanvasItem, pastilles: Array, souris: Vector2) -> bool:
	for p in pastilles:
		if p[0].has_point(souris):
			var nom: String = p[1]
			var donnees: Dictionary = p[2]
			var lanceur = donnees.get("lanceur")
			var lignes := [Alterations.description(nom, donnees.get("puissance")),
				["Encore %s tour(s)%s" % [str(donnees.get("duree", "?")), (" · infligé par %s" % lanceur.nom) if lanceur != null else ""], Ui.DETAIL]]
			Ui.infobulle(ci, Alterations.libelle(nom), lignes, p[0], 260, Ui.VERT if Alterations.est_bonus(nom) else Ui.ROUGE)
			return true
	return false
