class_name Sons
extends RefCounted
## Bruitages courts (2026-12-28) : ``audio/sons/<nom>.wav``. Ceux du geôlier sont fabriqués par
## ``outils/generer_sons_geolier.py`` ; pour les remplacer, mettre un autre .wav du même nom.

## Dernier son demandé (tests).
static var dernier := ""


## Joue le son ``nom`` une fois, au volume ``db`` (0 : tel quel).
static func jouer(nom: String, db := 0.0) -> void:
	dernier = nom
	var chemin := "res://audio/sons/%s.wav" % nom
	if Ecrans.racine == null or not Ecrans.racine.is_inside_tree() or not ResourceLoader.exists(chemin):
		return
	var lecteur := AudioStreamPlayer.new()
	lecteur.stream = load(chemin)
	lecteur.volume_db = db
	lecteur.finished.connect(lecteur.queue_free)
	Ecrans.racine.get_tree().root.add_child(lecteur)
	lecteur.play()
