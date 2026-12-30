extends SceneTree
## Dernier argument « bleu » ou « rouge » : couleur des menus déroulants (fichiers s_... ou s_bleu_...).
## Captures de tous les menus dans leur style « aventure fantastique » (2026-12-28), à regarder dans tests/captures/s_*.png.
##   godot --position 3000,3000 --path . -s tests/capture_style_menus.gd

func _initialize() -> void:
	lancer()


func attendre(n: int) -> void:
	for _i in n:
		await process_frame


func photo(nom: String) -> void:
	await attendre(8)
	root.get_texture().get_image().save_png("res://tests/captures/s_%s%s.png" % ["bleu_" if Ui.couleur_deroulants() == "bleu" else "", nom])


func clic(pos: Vector2) -> void:
	Ecrans.pile[-1]._traiter([{"type": "clic", "pos": pos, "bouton": 1, "double": false}])
	await attendre(6)


func fermer() -> void:
	Ecrans.pile[-1].fermer(-1)
	await attendre(6)


func lancer() -> void:
	var racine := Control.new()
	racine.size = Vector2(960, 540)
	root.add_child(racine)
	Ecrans.racine = racine
	seed(5)
	Ui._couleur_deroulants = "bleu" if "bleu" in OS.get_cmdline_user_args() else "rouge"  # sans toucher au réglage du joueur
	Sauvegarde.reinitialiser_monde()
	var joueur := Personnage.nouveau()
	var donjon := Donjon.nouveau(joueur)
	joueur.piece_or = 900
	for i in 10:
		joueur.recevoir_objet(Arme.generer_arme() if i % 2 == 0 else Armure.generer_armure())
	for i in 7:
		joueur.recevoir_objet(Consommable.creer_potion(["pv", "mana", "mixte"][i % 3], 1 + i % 3))
	joueur.nouvelle_magie_a_apprendre = 1
	Ecrans.menu_navigation(joueur, donjon)
	var nav = Ecrans.pile[-1]
	await attendre(40)
	await photo("01_navigation")
	for id in donjon.plan_donjon[1]:
		var s: Dictionary = donjon.plan_donjon[1][id]
		if s["connections"].size() >= 3 and not Zones.refuge(s) and Fouille.lieux(String(s["salle_peinte"]["image"])).size() >= 2:
			donjon.salle_actuelle = [1, int(id)]
			break
	await attendre(20)
	await photo("02_navigation_carrefour")
	nav.replies["fouille"] = true
	await photo("03_partie_refermee")
	nav.replies["fouille"] = false
	Ecrans.menu_inventaire(joueur)
	await photo("04_sac")
	await clic(Ecrans.pile[-1].choix_categorie.rect.get_center())
	await photo("05_sac_menu_deroulant")
	await clic(Vector2(5, 5))
	await fermer()
	Ecrans.menu_caracteristique(joueur)
	await photo("06_caracteristiques")
	await fermer()
	Ecrans.menu_magie(joueur)
	await photo("07_grimoire")
	await fermer()
	var m := Marchand.nouveau()
	m.generer_inventaire()
	Ecrans.menu_marchand(null, m, joueur)
	await photo("08_marchand")
	await clic(Ecrans.pile[-1].ONGLETS["Vendre"].get_center())
	await photo("09_marchand_vendre")
	await fermer()
	var n := 10
	for role in ["apprenti_alchimiste", "apprenti_forgeron", "assistante"]:
		var p := {"role": role, "sous": "commis", "genre": "pnj"}
		Rencontres.commis(donjon, p)
		await photo("%d_%s_dialogue" % [n, role])
		await clic(Ecrans.pile[-1].boutons[0].get_center())
		await photo("%d_%s_boutique" % [n + 1, role])
		await fermer()
		await fermer()
		n += 2
	Ecrans.journal(joueur, donjon)
	await photo("20_journal")
	await fermer()
	Ecrans.menu_pause(joueur, donjon)
	await photo("21_pause")
	await fermer()
	Ecrans.ouvrir(Ecrans._ecran("menu_options").preparer(Ecrans.capture()))
	await photo("22_options")
	await fermer()
	Ecrans.carte_complete(donjon)
	await photo("23_carte")
	await fermer()
	Ecrans.ouvrir(Ecrans._ecran("menu_cuisine").preparer(joueur, nav.contexte_cuisine()))
	await photo("24_cuisine")
	await fermer()
	var combat := Combat.nouveau(joueur, null, [Gobelin.nouveau(donjon).generer_gobelin(donjon)], donjon)
	combat.mener_combat()
	await attendre(60)
	await photo("25_combat")
	await fermer()
	Ecrans.menu_demarrage()
	await photo("26_demarrage")
	print("CAPTURES FINIES")
	quit()
