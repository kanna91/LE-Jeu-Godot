class_name Deroulant
extends RefCounted
## Menu déroulant (2026-12-28, demande de l'utilisateur : ceux de son Warcraft II) : une barre de pierre rouge qui montre le
## choix ; un clic ouvre la liste dessous, un second la referme. L'écran dessine la barre dans ``_dessiner``, la liste ouverte
## dans ``_dessiner_dessus``, et donne chaque clic à ``clic`` avant ses autres boutons.

const LIGNE := 27.0

var nom := ""
var rect := Rect2()
## [[valeur, libellé], ...]
var choix: Array = []
var valeur = null
var ouvert := false


static func nouveau(n: String, r: Rect2) -> Deroulant:
	var d := Deroulant.new()
	d.nom = n
	d.rect = r
	return d


func _rect_choix(i: int) -> Rect2:
	return Rect2(rect.position.x + 4, rect.end.y + 4 + i * LIGNE, rect.size.x - 8, LIGNE - 2)


func dessiner_barre(ci: CanvasItem, souris: Vector2, debut := "") -> void:
	var libelle := ""
	for c in choix:
		if c[0] == valeur:
			libelle = c[1]
	Ui.barre_deroulante(ci, rect, debut + libelle, ouvert, rect.has_point(souris))


func dessiner_liste(ci: CanvasItem, souris: Vector2) -> void:
	if not ouvert:
		return
	var cadre := Rect2(rect.position.x, rect.end.y, rect.size.x, choix.size() * LIGNE + 6)
	Ui.rect(ci, cadre, Color8(12, 10, 16), 0, 8)
	Ui.rect(ci, cadre, Ui.OR, 1, 6)
	for i in choix.size():
		var r := _rect_choix(i)
		if r.has_point(souris) or choix[i][0] == valeur:
			if not Ui.pierre(ci, r, Ui.couleur_deroulants(), r.has_point(souris), false, "choix%d" % i):
				Ui.rect(ci, r, Color8(118, 18, 14) if r.has_point(souris) else Color8(66, 14, 12), 0, 6)
		Ui.texte(ci, choix[i][1], Vector2(r.position.x + 8, r.get_center().y), Ui.OR if choix[i][0] == valeur else Ui.TEXTE, 14, true,
			r.size.x - 14, "midleft")


## Zones de la manette : la barre, ou les choix de la liste ouverte.
func zones() -> Array:
	if not ouvert:
		return [[[nom], rect]]
	var z := []
	for i in choix.size():
		z.append([[nom, choix[i][0]], _rect_choix(i)])
	return z


## Vrai si le clic était pour ce menu (``valeur`` a pu changer).
func clic(pos: Vector2) -> bool:
	if ouvert:
		ouvert = false
		for i in choix.size():
			if _rect_choix(i).has_point(pos):
				valeur = choix[i][0]
		return true
	if rect.has_point(pos):
		ouvert = true
		return true
	return false
