extends SceneTree
## Atelier des sorts (scripts/outils/editeur_sorts.gd) : retirer une altération, alléger, annuler, remettre d'origine, enregistrer ;
## une partie sauvegardée reprend les réglages. Les vrais fichiers de données sont remis à l'identique à la fin.
##   godot --headless --path . -s tests/test_editeur_sorts.gd   (avec affichage : une capture)

var echecs := 0


func verifier(ok: bool, quoi: String) -> void:
	if not ok:
		echecs += 1
		print("ÉCHEC : ", quoi)


func _initialize() -> void:
	lancer()


func lancer() -> void:
	await process_frame
	var avant := {}
	for f in [DonneesEnnemis.FICHIER, DonneesEnnemis.FICHIER_COMPETENCES]:
		avant[f] = FileAccess.get_file_as_bytes(f)
	Sauvegarde.reinitialiser_monde()
	var h := Personnage.nouveau()
	var d := Donjon.nouveau(h)
	Sauvegarde.sauvegarder(Sauvegarde.TEMPORAIRE, h, d)
	var e: EditeurSorts = load("res://scenes/outils/editeur_sorts.tscn").instantiate()
	root.add_child(e)
	for _i in 6:
		await process_frame
	var image := root.get_viewport().get_texture().get_image() if DisplayServer.get_name() != "headless" else null
	if image != null:
		image.save_png("res://tests/captures/editeur_sorts.png")
		e.onglets.current_tab = 1
		for _i in 6:
			await process_frame
		root.get_viewport().get_texture().get_image().save_png("res://tests/captures/editeur_sorts_alterations.png")
		e.onglets.current_tab = 0
	verifier(e.toutes_les_classes().size() >= 15, "sorts du héros : %d" % e.toutes_les_classes().size())
	var depart := e.editions.duplicate(true)
	var alts := e.alterations_de("Givre")
	verifier(alts.size() >= 1, "Givre a des altérations")
	if alts.is_empty():
		alts = {"lenteur": 15}
	e._retirer_alteration("Givre", Competences.creer("Givre", true), alts.keys()[0])
	await process_frame
	verifier(e.alterations_de("Givre").size() == alts.size() - 1, "une altération retirée")
	e.annuler()
	verifier(e.editions == depart, "annuler")
	e.alleger(1)
	verifier(e.toutes_les_classes().all(func(c): return e.alterations_de(c).size() <= 1), "une seule altération par sort")
	e.alleger(0)
	verifier(e.toutes_les_classes().all(func(c): return e.alterations_de(c).is_empty()), "aucune altération")
	verifier(not "ÉCHEC" in e.enregistrer(), "enregistrement")
	verifier(Competences.creer("Eclair").type_alteration.is_empty(), "Éclair sans altération dans le jeu")
	var charge = Sauvegarde.charger(Sauvegarde.TEMPORAIRE)[0]
	for m in charge.magies_disponibles + charge.magies_apprises + charge.competence_de_base.values():
		verifier(m.type_alteration.is_empty(), "%s allégé dans une partie déjà commencée" % m.nom)
	e.choisir_competence("Eclair")
	e.remettre_competence()
	verifier(not e.alterations_de("Eclair").is_empty(), "Éclair d'origine")
	for f in avant:
		var s := FileAccess.open(f, FileAccess.WRITE)
		s.store_buffer(avant[f])
		s.close()
	DonneesEnnemis.recharger()
	print("BILAN atelier des sorts : %d échec(s)" % echecs)
	quit(1 if echecs else 0)
