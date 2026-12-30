extends SceneTree
## Ennemis présents dans certaines salles et fuite (2026-12-27, demandes de l'utilisateur), joués au clic :
## - quelques salles ont des ennemis visibles ; entrer dans l'une d'elles lance le combat ;
## - fuite réussie : le héros revient dans la salle précédente, l'ennemi reste dans la salle fuie et l'attaque au retour ;
## - pareil depuis un combat dû au bruit et à travers un passage de niveau (cryptes) ; tout survit à la sauvegarde.
##   godot --position 3000,3000 --fixed-fps 60 --path . -s tests/test_ennemis_fuite.gd  → « BILAN ennemis et fuite : 0 échec(s) »

const SAUVEGARDE := "essai_fuite"
var echecs := 0
var nav
var donjon
var joueur
var racine: Control


func _initialize() -> void:
	lancer()


func verifier(ok: bool, texte: String) -> void:
	print("ok " if ok else "ÉCHEC ", texte)
	echecs += 0 if ok else 1


func attendre(n: int) -> void:
	for _i in n:
		await process_frame


func capturer(nom: String) -> void:
	if DisplayServer.get_name() != "headless":
		await attendre(10)
		root.get_texture().get_image().save_png("res://tests/captures/" + nom + ".png")


func cliquer(ecran, cle: Array) -> bool:
	for z in ecran.zones:
		if z[0] == cle:
			ecran._traiter([{"type": "clic", "bouton": 1, "pos": z[1].get_center(), "double": false}])
			return true
	return false


func ouvrir(niveau: int, id: String) -> void:
	donjon.salle_actuelle = [niveau, int(id)]
	if is_instance_valid(nav):
		nav.queue_free()
		Ecrans.pile.clear()
	Ecrans.menu_navigation(joueur, donjon)
	nav = Ecrans.pile[-1]
	await attendre(30)


## Clic sur la sortie vers ``dest`` (option de la fenêtre).
func aller(cle: String) -> void:
	var options: Array = nav.options_salle()
	if nav.est_cache():  # salle occupée : partir sans être vu a son test (test_discretion.gd) ; ici, il est passé
		for o in nav._options_sorties(donjon.salle_courante()):
			if o["cle"] == cle:
				o["faire"].call()
		return
	for i in options.size():
		if options[i]["cle"] == cle:
			nav._traiter([{"type": "clic", "bouton": 1, "pos": nav.rects_options(options)[i].get_center(), "double": false}])
			return
	verifier(false, "option %s absente" % cle)


## Joue dialogue et combat jusqu'à la fuite ; renvoie le nombre de combats ouverts.
func fuir(photo := "") -> int:
	var combats := 0
	var dernier = null
	for _k in 6000:
		await process_frame
		var e = Ecrans.pile[-1]
		if e == nav:
			if combats > 0 and not nav.passage_en_cours and not nav._occupe:
				return combats
			continue
		if e.get_script().resource_path.ends_with("ecran_dialogue.gd"):
			await attendre(5)
			if photo != "":
				await capturer(photo)
				photo = ""
			cliquer(e, ["choix", 0])
			await attendre(5)
		elif e.get_script().resource_path.ends_with("menu_combat.gd"):
			if dernier != e.combat:
				dernier = e.combat
				combats += 1
			joueur.points_de_vie = joueur.points_de_vie_max
			cliquer(e, ["action", "Fuir"])
			await attendre(5)
	return -1


func lancer() -> void:
	racine = Control.new()
	racine.size = Vector2(960, 540)
	root.add_child(racine)
	Ecrans.racine = racine
	var parts := []
	for k in 10:
		seed(k)
		Sauvegarde.reinitialiser_monde()
		donjon = Donjon.nouveau(Personnage.nouveau())
		var avec := 0
		for id in donjon.plan_donjon[1]:
			var s: Dictionary = donjon.plan_donjon[1][id]
			if not Aventure.ennemis_visibles(s, true).is_empty():
				avec += 1
				verifier(not s.get("depart", false) and not Zones.refuge(s) and s.get("type") != "bonus", "salle %s : pas d'ennemi au départ ni en refuge" % id)
		parts.append("%d/%d" % [avec, donjon.plan_donjon[1].size()])
		verifier(avec >= 3 and avec < donjon.plan_donjon[1].size() / 2, "quelques salles avec ennemis (%s)" % parts[-1])
	print("Salles avec ennemis : ", parts)
	joueur = donjon.personnage
	for c in Aventure.chasseurs(donjon, 1):  # le geôlier a son test : test_geolier.gd
		c[0]["etat"] = "vaincu"
	joueur._d["dextérité"] = 200
	joueur._d["points_de_vie_max"] = 100000
	joueur._d["points_de_vie"] = 100000
	# 1. Une salle avec un seul groupe hostile, à côté d'une salle sûre
	var salles: Dictionary = donjon.plan_donjon[1]
	var a := ""
	var b := ""
	for id in salles:
		if Aventure.ennemis_visibles(salles[id], true).size() != 1 or salles[id].get("verrouillee", false):
			continue
		for c in salles[id]["connections"]:
			if Aventure.ennemis_visibles(salles[str(c)], true).is_empty() and not salles[str(c)].get("boss", false) and b == "" \
					and PlanSalles.sortie_vers(salles[str(c)], id) >= 0 and salles[str(c)].get("type") != "bonus" and not salles[str(c)].has("evenement"):
				a = str(c)
				b = id
	var p: Dictionary = Aventure.ennemis_visibles(salles[b], true)[0]
	await ouvrir(1, a)
	var sortie := "sortie_%d" % PlanSalles.sortie_vers(salles[a], b)
	aller(sortie)
	verifier(await fuir("86_ennemi_a_l_arrivee") == 1, "entrer dans la salle %s lance un combat" % b)
	verifier(donjon.salle_actuelle == [1, int(a)] and nav.salle_affichee == [1, int(a)], "fuite : retour salle %s (%s)" % [a, donjon.salle_actuelle])
	verifier(p in Aventure.ennemis_visibles(salles[b], true), "l'ennemi reste salle " + b)
	verifier(nav.salle_peinte.presences.position_de(p) == null, "l'ennemi n'a pas suivi")
	verifier("ennemi !" in nav.options_salle().filter(func(o): return o["cle"] == sortie)[0]["detail"], "la sortie signale l'ennemi")
	await capturer("87_apres_la_fuite")
	# 2. Sauvegarde, puis retour : le combat recommence ; victoire cette fois
	Sauvegarde.sauvegarder(SAUVEGARDE, joueur, donjon)
	var r: Array = Sauvegarde.charger(SAUVEGARDE)
	Sauvegarde.supprimer(SAUVEGARDE)
	joueur = r[0]
	donjon = r[1]
	salles = donjon.plan_donjon[1]
	await ouvrir(1, a)
	aller(sortie)
	verifier(await fuir() == 1, "après rechargement, l'ennemi attend toujours salle " + b)
	verifier(donjon.salle_actuelle == [1, int(a)], "deuxième fuite : retour salle " + a)
	Ecrans.auto = true
	for e in Aventure.ennemis_visibles(salles[b], true):
		e["nombre"] = 1
		e["elite"] = false
		e["membres"] = [Zones.membre("combattant")]  # pas de malédiction en % des PV : le héros de test en a 100 000
	var combats: int = Auto.journal_combats.size()
	aller(sortie)
	for _k in 6000:
		await process_frame
		if nav.passage_en_cours or nav._occupe:
			continue
		if Auto.journal_combats.size() > combats:
			break
		# Réponse au hasard : s'il s'est caché (2026-12-28), il attaque depuis sa cachette
		if "Vous êtes caché" in nav.message_nav and donjon.salle_actuelle == [1, int(b)]:
			nav._choisir(nav.options_salle().filter(func(o): return o["cle"].begins_with("ennemi_"))[0])
	verifier("Victoire" in nav.message_nav and donjon.salle_actuelle == [1, int(b)], "victoire : le héros reste salle %s (%s)" % [b, nav.message_nav])
	verifier(Aventure.ennemis_visibles(salles[b], true).is_empty(), "plus d'ennemi salle " + b)
	Ecrans.auto = false
	# 3. Bruit plein dans la salle conquise : fuite vers la salle précédente
	nav.passage_en_cours = true
	nav.faire_bruit(Fouille.BRUIT_MAX)
	nav._finir_action("plein")
	verifier(await fuir() == 1, "le bruit attire un ennemi")
	verifier(donjon.salle_actuelle == [1, int(a)] and Aventure.ennemis_visibles(salles[b], true).size() == 1, "fuite du bruit : retour salle %s, ennemi resté" % a)
	var reste := int(salles[b].get("bruit", 0))  # il ne reste que le bruit du combat (2026-12-29)
	verifier(reste >= Fouille.BRUIT_COMBAT[0] and reste <= Fouille.BRUIT_COMBAT[1], "barre de bruit vidée, puis le combat : %d" % reste)
	# 4. À travers un passage : du couloir de prison aux cryptes, et retour
	var couloir := ""
	for id in salles:
		if salles[id].get("prison_salle", "") == "couloir":
			couloir = id
	var lien: Dictionary = salles[couloir]["passage_niveau"]
	var crypte: Dictionary = donjon.plan_donjon[Donjon.NIVEAU_CRYPTES][lien["salle"]]
	if Aventure.ennemis_visibles(crypte, true).is_empty():
		crypte["presences"].append(Aventure.nouveau_groupe(donjon, Aventure.meta(donjon, 101), 101, "crypte"))
	for e in crypte["presences"]:
		e["pacifique"] = false
	# Même si un ennemi se trouve dans la salle précédente, c'est là que la fuite ramène
	if Aventure.ennemis_visibles(salles[couloir], true).is_empty():
		salles[couloir]["presences"].append(Aventure.nouveau_groupe(donjon, Aventure.meta(donjon, 1), 1, "gobelins"))
	await ouvrir(1, couloir)
	aller("sortie_%d" % int(salles[couloir]["salle_peinte"]["passage"]))
	verifier(await fuir() >= 1, "ennemi à l'entrée des cryptes")
	verifier(donjon.salle_actuelle == [1, int(couloir)] and nav.salle_affichee == [1, int(couloir)], "fuite des cryptes : retour au couloir (%s)" % [donjon.salle_actuelle])
	print("BILAN ennemis et fuite : %d échec(s)" % echecs)
	quit(1 if echecs else 0)
