extends SceneTree
## Enchanter une arme comme le joueur, au clic (2026-12-27) : étage 1 → bibliothèque → salle de lecture → enchanteresse,
## puis la recette, payée, posée sur l'arme et lancée par un sort. Vérifie aussi l'onglet « Recettes » du journal.
##   godot --position 3000,3000 --path . -s tests/test_enchantement.gd [-- <sauvegarde>]   → « BILAN enchantement : 0 échec(s) »
## Avec un nom de sauvegarde : cette partie-là (APPDATA doit alors viser une copie, jamais les vraies sauvegardes).

var echecs := 0
var nav
var donjon


func _initialize() -> void:
	lancer()


func verifier(ok: bool, texte: String) -> void:
	print("ok " if ok else "ÉCHEC ", texte)
	echecs += 0 if ok else 1


func attendre(n: int) -> void:
	for _i in n:
		await process_frame


## Clic au milieu de la zone ``cle`` de l'écran ouvert.
func cliquer(cle: Array) -> bool:
	var ecran = Ecrans.pile[-1]
	for z in ecran.zones:
		if z[0] == cle:
			ecran._traiter([{"type": "clic", "bouton": 1, "pos": z[1].get_center(), "double": false}])
			await attendre(30)
			return true
	print("zone absente ", cle, " parmi ", ecran.zones)
	return false


func option(debut: String) -> bool:
	var options: Array = nav.options_salle()
	for i in options.size():
		if options[i]["cle"].begins_with(debut) or options[i]["libelle"].begins_with(debut):
			nav._traiter([{"type": "clic", "bouton": 1, "pos": nav.rects_options(options)[i].get_center(), "double": false}])
			await attendre(150)
			return true
	return false


func capturer(nom: String) -> void:
	await attendre(20)
	root.get_texture().get_image().save_png("res://tests/captures/" + nom + ".png")


func lancer() -> void:
	var racine := Control.new()
	racine.size = Vector2(960, 540)
	root.add_child(racine)
	Ecrans.racine = racine
	seed(5)
	var arg := OS.get_cmdline_user_args()
	var joueur
	if arg.size() > 0:
		var r: Array = Sauvegarde.charger(arg[0])
		joueur = r[0]
		donjon = r[1]
	else:
		Sauvegarde.reinitialiser_monde()
		joueur = Personnage.nouveau()
		donjon = Donjon.nouveau(joueur)
		joueur.equiper_item(GenerationObjets.generer_objet("arme", 1, "Epée"))
		joueur.piece_or = 500
		print(AmeliorationsArmes.apprendre(joueur, "enchanteur:feu:3"))
	var salles: Dictionary = donjon.plan_donjon[Donjon.NIVEAU_BIBLIOTHEQUE]
	var but := ""
	for id in salles:
		if salles[id].get("presences", []).any(func(p): return p.get("role", "") == "enchanteur"):
			but = str(id)
	var depart := ""
	for id in donjon.plan_donjon[1]:
		if int(donjon.plan_donjon[1][id].get("passage_niveau", {}).get("niveau", 0)) == Donjon.NIVEAU_BIBLIOTHEQUE and depart == "":
			depart = str(id)
	for niveau in donjon.plan_donjon:  # sans ennemis : seuls les déplacements sont essayés, quel que soit le tirage de l'étage
		for id in donjon.plan_donjon[niveau]:
			var s: Dictionary = donjon.plan_donjon[niveau][id]
			s["presences"] = s.get("presences", []).filter(func(p): return p.get("genre") != "groupe" or p.get("pacifique", false))
	donjon.salle_actuelle = [1, int(depart)]
	Ecrans.menu_navigation(joueur, donjon)
	nav = Ecrans.pile[-1]
	await attendre(60)
	verifier(await option("sortie_%d" % int(donjon.salle_courante()["salle_peinte"]["passage"])), "clic sur le passage de la salle " + depart)
	verifier(int(donjon.salle_actuelle[0]) == Donjon.NIVEAU_BIBLIOTHEQUE, "arrivée dans la bibliothèque %s" % [donjon.salle_actuelle])
	# Chemin le plus court jusqu'à l'enchanteresse, une sortie cliquée à la fois
	var avant := {but: ""}
	var file := [but]
	while not file.is_empty():
		var id: String = file.pop_front()
		for v in salles[id]["salle_peinte"]["sorties"]:
			if v != null and not avant.has(str(v)):
				avant[str(v)] = id
				file.append(str(v))
	for _k in 15:
		var ici := str(donjon.salle_actuelle[1])
		if ici == but or not avant.has(ici):
			break
		if not await option("sortie_%d" % PlanSalles.sortie_vers(donjon.salle_courante(), avant[ici])):
			break
	verifier(str(donjon.salle_actuelle[1]) == but, "salle de lecture atteinte (%s)" % [donjon.salle_actuelle])
	await capturer("80_enchanteresse_salle")
	verifier(await option("Parler à l'enchanteresse"), "option « Parler à l'enchanteresse »")
	await capturer("81_enchanteresse_dialogue")
	var arme = Rencontres.armes_du_heros(joueur)[0]
	var recettes := Rencontres.recettes_artisan(joueur, "enchanteur")
	var or_avant := int(joueur.piece_or)
	verifier(await cliquer(["choix", 0]), "clic « Améliorer une arme »")
	await capturer("82_enchanteresse_armes")
	verifier(await cliquer(["ligne", 0]), "clic sur l'arme")
	await capturer("83_enchanteresse_recettes")
	verifier(await cliquer(["ligne", 0]), "clic sur la recette")
	await capturer("84_enchanteresse_fait")
	var r: Array = recettes[0]
	verifier(AmeliorationsArmes.magiques_de(arme).size() == 1, "arme enchantée : " + AmeliorationsArmes.resume(arme))
	verifier(int(joueur.piece_or) == or_avant - AmeliorationsArmes.prix("enchanteur", r[2]), "or payé : %d -> %d" % [or_avant, joueur.piece_or])
	joueur.arme_equipee = arme
	verifier(AmeliorationsArmes.des(joueur, Competences.creer("Boule_de_feu"), r[1]) == [[1, r[2]]], "le dé part avec la Boule de feu")
	await cliquer(["choix", 2])
	Ecrans.journal(joueur, donjon)
	await attendre(30)
	await cliquer(["onglet", "Recettes"])
	await capturer("85_journal_recettes")
	var texte := "\n".join(Ecrans.pile[-1].lignes.map(func(l): return l[0]))
	verifier(AmeliorationsArmes.nom_recette(r[0]) in texte and "salle " + but in texte, "journal : recette et lieu")
	print("BILAN enchantement : %d échec(s)" % echecs)
	quit(1 if echecs else 0)
