extends SceneTree
## Livres rares (2026-12-29) : 20 livres, un seul exemplaire chacun, même vendus ; la bibliothécaire les échange contre un cristal d'âme,
## qui se brise pour absorber l'âme. Compte aussi combien une partie en donne.   Avec affichage : captures livres_*.
var echecs := 0


func verifier(ok: bool, quoi: String) -> void:
	if not ok:
		echecs += 1
		print("ÉCHEC : ", quoi)


func rares(j) -> int:
	return j.inventaire.filter(func(o): return ObjetsDivers.est_livre_rare(o.nom)).size()


func capturer(nom: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	for _i in 40:
		await process_frame
	root.get_texture().get_image().save_png("res://tests/captures/%s.png" % nom)


func _initialize() -> void:
	lancer()


func lancer() -> void:
	seed(11)
	var racine := Control.new()
	racine.size = Vector2(960, 540)
	root.add_child(racine)
	Ecrans.racine = racine
	await process_frame
	Sauvegarde.reinitialiser_monde()
	var j := Personnage.nouveau()
	var donjon := Donjon.nouveau(j)
	var livres := ObjetsDivers.livres_rares()
	verifier(livres.size() == 20, "%d livres rares" % livres.size())
	for l in ObjetsDivers.catalogue():
		verifier(String(l["nom"]).begins_with("Codex") == l.get("rare", false), "« Codex » : les livres rares, et eux seuls (%s)" % l["nom"])
	for a in ObjetsDivers.ANCIENS_TITRES:
		verifier(ObjetsDivers.est_livre_rare(ObjetsDivers.ANCIENS_TITRES[a]) and ObjetsDivers.depuis_catalogue(a) == null, "ancien titre : " + a)
	var relu_ancien = Sauvegarde._decoder({"livres_rares": {"Les Heures du bourreau": "rendu"}, "nom": "Le Bestiaire de chair"}, {})
	verifier(relu_ancien == {"livres_rares": {"Codex du bourreau": "rendu"}, "nom": "Codex de chair"}, "titres d'une ancienne partie")
	for l in livres:
		verifier(ObjetsDivers.depuis_catalogue(l["recompense"]) != null, "récompense de %s" % l["nom"])
	var communs := ObjetsDivers.noms("divers", true)
	verifier(not livres.any(func(l): return l["nom"] in communs) and not "Cristal d'âme mineure" in communs, "jamais par hasard ailleurs")
	# Combien en trouve-t-on en fouillant toutes les bibliothèques d'une partie ?
	var lieux := 0
	for e in donjon.plan_donjon:
		PlanSalles.attribuer(donjon, int(e))
		for i in donjon.plan_donjon[e]:
			lieux += Fouille.lieux(donjon.plan_donjon[e][i]["salle_peinte"]["image"]).filter(func(q): return q["meuble"] == "bibliotheque").size()
	var total := 0
	for _k in 30:
		var h := Personnage.nouveau()
		for _n in lieux:
			Fouille.butin_certain("bibliotheque", h, 1)
		total += rares(h)
	print("%d bibliothèques à fouiller dans une partie : %.1f livres rares si on les fouille toutes" % [lieux, total / 30.0])
	# Un seul exemplaire, même vendu ; épuisés, ils ne sortent plus
	var m := Marchand.nouveau()
	m._d["inventaire"] = []
	var vus := {}
	for _k in 3000:
		var avant: int = j.inventaire.size()
		var texte := Fouille.butin_certain("bibliotheque", j, 1)
		verifier("Vous" in texte, "rien trouvé : " + texte)
		for o in j.inventaire.slice(avant).duplicate():
			if ObjetsDivers.est_livre_rare(o.nom):
				verifier(not vus.has(o.nom), "%s trouvé deux fois" % o.nom)
				vus[o.nom] = true
				if vus.size() % 2 == 0:
					verifier(m.vendre(o, j), "vendu")
	verifier(vus.size() == 20 and rares(j) == 10, "%d livres trouvés, %d gardés" % [vus.size(), rares(j)])
	verifier(not "Codex" in Fouille.ramasser({"categorie": "divers", "objet": "Codex du Premier Mage"}, j, 1), "posé à la main : pas de deuxième")
	# Ancienne partie : un livre déjà dans le sac compte
	var ancien := Personnage.nouveau()
	ancien.inventaire.append(ObjetsDivers.depuis_catalogue("Codex du Premier Mage"))
	verifier(ObjetsDivers.etat_livre(ancien, "Codex du Premier Mage") == "trouve", "ancienne partie")
	# Sauvegarde
	Sauvegarde.sauvegarder("zz_livres", j, donjon)
	var relu: Array = Sauvegarde.charger("zz_livres")
	verifier(ObjetsDivers.livres_rares().all(func(l): return ObjetsDivers.etat_livre(relu[0], l["nom"]) == "trouve"), "gardé dans la sauvegarde")
	# Bibliothécaire
	var fini := [false]
	var parler := func():
		await Rencontres.commis(donjon, {"role": "bibliothecaire"})
		fini[0] = true
	var ames := int(U.num(j, "ames"))
	parler.call()
	await process_frame
	await capturer("livres_dialogue")
	Ecrans.pile[-1].fermer(0)
	await process_frame
	await process_frame
	await capturer("livres_liste")
	var liste = Ecrans.pile[-1]
	verifier(liste.lignes.size() == 21 and liste.lignes.filter(func(l): return l["actif"]).size() == 11, "liste : « Tout rendre » et 10 à donner")
	var chair: bool = liste.lignes[1]["texte"] in Codex.REVEILLES
	liste.fermer(1)
	for _i in 3:
		await process_frame
	if chair:
		Ecrans.pile[-1].fermer(0)
		for _i in 3:
			await process_frame
	var suite = Ecrans.pile[-1]
	verifier(suite.get("lignes") is Array and suite.get("sous_titre") != null and rares(j) == 9 + int(chair),
		"un livre donné : la liste reste ouverte (%s, %d livres)" % [suite.get_script().resource_path, rares(j)])
	await capturer("livres_suite")
	Ecrans.pile[-1].fermer(0)
	var dialogues := 0
	for _i in 12:
		await process_frame
		if not Ecrans.pile.is_empty():
			if dialogues == 0:
				await capturer("livres_merci")
			dialogues += 1
			Ecrans.pile[-1].fermer(0)
	verifier(fini[0], "tout rendu : le dialogue se termine (%d dialogues)" % dialogues)
	verifier(Rencontres._livres_rendus(j) == 10 and Rencontres._livres_a_rendre(j).is_empty(), "les 10 sont rendus")
	var cristaux: Array = j.inventaire.filter(func(o): return U.ga(o, "sorte", "") == "ame")
	var reveilles: int = j.inventaire.filter(func(o): return Codex.est_reveille(o)).size()
	verifier(cristaux.size() + reveilles == 10, "%d cristaux et %d codex réveillés" % [cristaux.size(), reveilles])
	var texte: String = load("res://scripts/ecrans/menu_inventaire.gd").utiliser_ou_equiper(j, cristaux[0])
	print(texte)
	verifier(int(U.num(j, "ames")) == (ames + 1) % 3 and not cristaux[0] in j.inventaire, "cristal brisé, âme absorbée")
	print("BILAN livres rares : %d échec(s)" % echecs)
	quit(1 if echecs else 0)
