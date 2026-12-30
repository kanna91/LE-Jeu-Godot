extends SceneTree
## Captures de la fenêtre d'options et de la barre de bruit (2026-12-27) : quelques salles avec le repère de chaque lieu à
## fouiller, un échec critique, les ennemis attirés par le bruit.
##   godot --path . -s tests/capture_options.gd   → tests/captures/78_options_*.png

const IMAGES := ["couloir_livre36", "bloc_cuisine_cuisine", "grande8", "bloc_bibliotheque_nef", "bloc_cuisine_cellier_g", "couloir_livre11", "crypte5", "grande5", "prison4",
	"bloc_jardin_verger_ouest", "bloc_laboratoire_couloir_nord"]
var racine: Control


func _initialize() -> void:
	racine = Control.new()
	racine.size = Vector2(960, 540)
	root.add_child(racine)
	Ecrans.racine = racine
	lancer()


func attendre(n: int) -> void:
	for _i in n:
		await process_frame


func capturer(nom: String) -> void:
	await attendre(3)
	root.get_viewport().get_texture().get_image().save_png("res://tests/captures/78_options_%s.png" % nom)


func lancer() -> void:
	seed(4242)
	Sauvegarde.reinitialiser_monde()
	var joueur := Personnage.nouveau()
	var donjon := Donjon.nouveau(joueur)
	Ecrans.menu_navigation(joueur, donjon)
	var nav = Ecrans.pile[-1]
	await attendre(40)
	await capturer("depart")
	var reperes := Node2D.new()
	reperes.z_index = 100
	reperes.draw.connect(func() -> void:
		for l in nav.lieux_salle():
			reperes.draw_arc(nav.salle_peinte.vers_ecran(l["point"]), 14, 0, TAU, 24, Color.YELLOW, 3)
		for z in nav.sorties_cliquables(nav.options_salle()):
			reperes.draw_rect(z["rect"], Color.CYAN, false, 2))
	nav.add_child(reperes)
	var faits := {}
	for niveau in donjon.plan_donjon:
		PlanSalles.attribuer(donjon, int(niveau))
		for id in donjon.plan_donjon[niveau]:
			var info: Dictionary = donjon.plan_donjon[niveau][id].get("salle_peinte", {})
			var image := String(info.get("image", ""))
			var cle := image + ("_miroir" if info.get("miroir", false) else "")
			if image in IMAGES and not faits.has(cle):
				faits[cle] = true
				donjon.salle_actuelle = [int(niveau), int(id)]
				await attendre(8)
				reperes.queue_redraw()
				await capturer(cle)
	print("captures : ", faits.keys())
	reperes.queue_free()
	# Trop de bruit : message, barre pleine, ennemis
	for id in donjon.plan_donjon[1]:
		var s: Dictionary = donjon.plan_donjon[1][id]
		if String(s["salle_peinte"].get("image", "")).begins_with("couloir_livre"):
			donjon.salle_actuelle = [1, int(id)]
			s["bruit"] = 60
			break
	await attendre(40)
	nav.message_nav = "Vous fouillez la bibliothèque : vous ne trouvez rien."
	nav.message_fin = Animations.temps() + 5
	await capturer("bruit")
	nav.passage_en_cours = true
	nav.faire_bruit(60)
	nav._finir_action("Vous fouillez la bibliothèque : vous ne trouvez rien, et tout s'écroule dans un vacarme terrible !")
	await attendre(90)
	await capturer("surgit")
	quit()
