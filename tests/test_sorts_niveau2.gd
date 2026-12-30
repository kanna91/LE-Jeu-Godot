extends SceneTree
## Sorts de niveau 2 et grandes vulnérabilités (2026-12-28, demandes de l'utilisateur).
## godot --headless --path . -s tests/test_sorts_niveau2.gd

var echecs := 0
var racine: Control


func verifier(ok: bool, texte: String) -> void:
	if not ok:
		echecs += 1
		print("ÉCHEC ", texte)


func attendre(n: int) -> void:
	for _i in n:
		await process_frame


func clic(pos: Vector2) -> void:
	Ecrans.pile[-1]._traiter([{"type": "clic", "pos": pos, "bouton": 1, "double": false}])
	await attendre(2)


func _initialize() -> void:
	racine = Control.new()
	racine.size = Vector2(960, 540)
	root.add_child(racine)
	Ecrans.racine = racine
	lancer()


func lancer() -> void:
	seed(8)
	Sauvegarde.reinitialiser_monde()
	await attendre(2)
	var heros := Personnage.nouveau()
	var donjon := Donjon.nouveau(heros)
	vulnerabilites(heros, donjon)
	sorts(heros, donjon)
	await choix(donjon)
	await grimoire()
	reserves(donjon)
	niveaux_butin()
	butin()
	print("BILAN sorts niv. 2 : %d échec(s)" % echecs)
	quit(1 if echecs else 0)


func gobelin(donjon):
	var e = Gobelin.nouveau(donjon)._completer("guerrier", "lancier")
	e.points_de_vie_max = 100000
	e.points_de_vie = 100000
	return e


func vulnerabilites(heros, donjon) -> void:
	var types := {"totale": ["feu", 0.25, 0.40], "physique": ["perforant", 0.20, 0.30], "élémentaire": ["froid", 0.20, 0.30], "magique": ["arcane", 0.20, 0.30]}
	for element in Alterations.VULNERABILITES_ELEMENTS:
		types[Alterations.VULNERABILITES_ELEMENTS[element][0].trim_prefix("vulnérabilité ")] = [element, 0.25, 0.40]
	verifier(types.size() == 10, "10 familles")
	for famille in types:
		var petite: String = "vulnérabilité " + famille
		var grande: String = "grande " + petite
		var t: String = types[famille][0]
		var taux := func(e): return Degats.multiplicateur(e, t) * entrant(e)
		for ordre in [[petite, grande], [grande, petite]]:
			var e = gobelin(donjon)
			var base: float = taux.call(e)
			Alterations.appliquer_alterations(e, ordre[0], heros, 100)
			var attendu: float = types[famille][1 if ordre[0] == petite else 2]
			verifier(is_equal_approx(taux.call(e) - base, attendu * (base if famille == "totale" else 1.0)), "%s seule : +%s" % [ordre[0], taux.call(e) - base])
			Alterations.appliquer_alterations(e, ordre[1], heros, 100)
			var avec: float = taux.call(e) - base
			verifier(is_equal_approx(avec, types[famille][2] * (base if famille == "totale" else 1.0)), "%s puis %s : +%s" % [ordre[0], ordre[1], avec])
			verifier(Alterations.resume(e).map(func(r): return r[0]) == [grande], "seule %s est montrée" % grande)
			# La grande finie, la petite reprend ; la petite finie, plus rien
			Alterations.retirer(e, grande)
			verifier(is_equal_approx(taux.call(e) - base, types[famille][1] * (base if famille == "totale" else 1.0)), "%s reprend : +%s" % [petite, taux.call(e) - base])
			Alterations.appliquer_alterations(e, grande, heros, 100)
			Alterations.retirer_tout(e)
			verifier(is_equal_approx(taux.call(e), base), "%s : tout est retiré" % famille)


func entrant(e) -> float:
	var m := 1.0
	for a in Alterations._actives(e):
		m *= a[2].get("entrant", 1.0)
	return m


func sorts(heros, donjon) -> void:
	var attendus := {"Boule_de_feu": [2, 12.0, {"brulure": 25}], "Tourment_du_feu": [4, 8.0, {"brulure": 100, "grande vulnérabilité au feu": 100}],
		"Brasier": [4, 16.5, {"brulure": 40, "vulnérabilité au feu": 25}], "Fumee": [4, 13.5, {"aveugler": 80, "brulure": 40, "vulnérabilité au feu": 25}]}
	var e = gobelin(donjon)
	for classe in attendus:
		var c = Competences.creer(classe, classe != "Boule_de_feu")
		var a: Array = attendus[classe]
		verifier(int(c.cout_mana) == a[0], "%s : %s mana" % [classe, c.cout_mana])
		var alts: Dictionary = c.type_alteration
		verifier(alts.size() == a[2].size() and a[2].keys().all(func(n): return is_equal_approx(float(alts.get(n, 0)), a[2][n])), "%s : %s" % [classe, alts])
		var moyenne := Formules.degats_fixes(c, "feu")
		for d in Formules.des_competence(heros, c, "feu"):
			moyenne += d[0] * (d[1] + 1) / 2.0
		verifier(is_equal_approx(moyenne, a[1]), "%s : %s dégâts en moyenne" % [classe, moyenne])
	# Lancé en combat : le mana part, les altérations de Tourment sont posées
	var combat := Combat.nouveau(heros, null, [e], donjon)
	Ecrans.auto = true
	combat.debut_tour_joueur()
	heros.mana = 10
	heros.chance_de_toucher = 5.0  # ne peut pas rater
	e.chance_esquive = -5.0
	combat.lancer(Competences.creer("Tourment_du_feu"), heros, donjon, heros, [e])
	verifier(int(heros.mana) == 6, "4 mana payés (reste %s)" % heros.mana)
	verifier(e.alteration.has("grande vulnérabilité au feu") and e.alteration.has("brulure"), "Tourment : %s" % [e.alteration.keys()])
	Ecrans.auto = false


func sort_de(j, classe: String):
	return j.magies_disponibles.filter(func(m): return m.nom_classe == classe)[0]


## L'âme d'une élite donne 1 point de magie ; celle d'un ennemi ordinaire, aucun.
func choix(donjon) -> void:
	var j := Personnage.nouveau()
	j.apprendre_magie(sort_de(j, "Boule_de_feu"))
	donjon.personnage = j
	Ecrans.auto = true
	for elite in [false, true]:
		var corps := Aventure.laisser_cadavre(donjon, {"id": 1, "genre": "groupe", "nombre": 1, "elite": elite, "etat": "vaincu", "membres": [Zones.membre("lancier")]})
		while corps["etat"] == "actif":
			await Aventure.cadavre(donjon, corps)
		verifier(int(j.nouvelle_magie_a_apprendre) == int(elite), "élite %s : %s point(s)" % [elite, j.nouvelle_magie_a_apprendre])
	Ecrans.auto = false


## Sorts de niveau 2 (2026-12-29, demande de l'utilisateur) : dans les magies disponibles, 2 dans l'attribut et le niveau 1 connu ; en
## apprendre un laisse les autres dans la liste.
func grimoire() -> void:
	for base in Sorts.NIVEAU_2:
		for classe in Sorts.NIVEAU_2[base]:
			var attribut: String = "intelligence" if base in ["Trait_arcanique", "Souffle_du_chaos"] else "sagesse"
			var p := Personnage.nouveau()
			var s = sort_de(p, classe)
			p.nouvelle_magie_a_apprendre = 5
			p.set(attribut, 2)
			verifier(not p.apprendre_magie(s), classe + " : refusé sans le niveau 1")
			p.apprendre_magie(sort_de(p, base))
			p.set(attribut, 1)
			verifier(not p.apprendre_magie(s), classe + " : refusé avec 1 seul point")
			p.set(attribut, 2)
			verifier(p.apprendre_magie(s) and int(p.nouvelle_magie_a_apprendre) == 3, classe + " : permis avec 2 et le niveau 1")
			for autre in Sorts.NIVEAU_2[base]:
				verifier(autre == classe or p.apprendre_magie(sort_de(p, autre)), "%s reste apprenable après %s" % [autre, classe])
			verifier(p.magies_apprises.map(func(m): return m.nom).size() == 5 and Sorts.sorts_connus(p, Sorts.element_de(s)) == 1, "les trois connus, un seul de niveau 1")
	var j := Personnage.nouveau()
	j.apprendre_magie(sort_de(j, "Trait_arcanique"))
	j.nouvelle_magie_a_apprendre = 1
	Ecrans.menu_magie(j)
	await attendre(3)
	var menu = Ecrans.pile[-1]
	menu.filtre_element = "arcane"
	await attendre(3)
	var lignes = func(): return menu.elements.filter(func(e): return e[0][0] == "disponible")
	verifier(lignes.call().map(func(e): return e[2].nom_classe) == Sorts.NIVEAU_2["Trait_arcanique"], "les trois sont listés")
	var r: Rect2 = lignes.call()[1][1]
	await clic(r.get_center())
	await clic(r.get_center())
	verifier(not Sorts.connait(j, "Surcharge") and "au moins 2 en intelligence" in menu.message, "attribut manquant annoncé : " + menu.message)
	j.intelligence = 2
	await clic(r.get_center())
	await clic(r.get_center())
	verifier(Sorts.connait(j, "Surcharge") and int(j.nouvelle_magie_a_apprendre) == 0 and lignes.call().map(func(e): return e[2].nom_classe) == ["Rupture_arcanique", "Marque_arcanique"], "appris, les deux autres restent")
	menu.derniere_magie_cliquee = null
	await clic(r.get_center())
	await clic(r.get_center())
	verifier("1 point de magie" in menu.message and j.magies_apprises.size() == 3, "sans point, rien n'est appris : " + menu.message)
	menu.fermer()
	await attendre(2)
	# Sauvegarde, ancienne partie sans les niveaux 2 dans sa liste, et livres trouvés
	j.magies_disponibles = j.magies_disponibles.filter(func(m): return not Sorts.est_niveau_2(m))
	j.magies_apprises[-1].nom = "Trait arcanique niv. 2"
	var d := Donjon.nouveau(j)
	Sauvegarde.sauvegarder("essai_niv2", j, d)
	var relu = Sauvegarde.charger("essai_niv2")[0]
	verifier(relu.magies_apprises[-1].nom == "Surcharge", "ancienne partie : le sort prend son nom")
	Sorts.completer_catalogue(relu)
	verifier(relu.magies_disponibles.filter(func(m): return Sorts.est_niveau_2(m)).size() == 14, "ancienne partie : les 14 autres reviennent")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Sauvegarde.chemin("essai_niv2")))
	for _k in 20:
		Aventure.lire_livre(relu, 1)
	verifier(relu.magies_apprises.filter(func(m): return Sorts.est_niveau_2(m)).size() == 1, "les livres trouvés n'en donnent pas")


## Butin des niveaux à part (2026-12-29) : catacombes comme l'étage 2, les autres comme l'étage 1.
func niveaux_butin() -> void:
	for cas in [[1, 1], [Donjon.NIVEAU_CRYPTES, 2], [Donjon.NIVEAU_BIBLIOTHEQUE, 1], [Donjon.NIVEAU_LABORATOIRE, 1], [Donjon.NIVEAU_FORGE, 1]]:
		var j := Personnage.nouveau()
		var d := Donjon.nouveau(j)
		d.salle_actuelle = [cas[0], "1"]
		var avant: Array = j.inventaire.duplicate()
		for _k in 400:
			Fouille.fouiller_corps(j, d, false, [Zones.membre("squelette")])
			Fouille.butin_certain("divers", j, Donjon.niveau_butin(cas[0]))
		var neufs: Array = (j.inventaire + j.equipements.values()).filter(func(o): return (o is Arme or o is Armure) and not o in avant and o.nom != "Épée physique médiocre")
		neufs = neufs.filter(func(o): return o != j.arme_equipee)
		verifier(neufs.size() > 20 and neufs.all(func(o): return int(o.rang) == cas[1]), "niveau %d : rangs %s" % [cas[0], neufs.map(func(o): return o.rang)])
		verifier(Consommable.niveau_potion_etage(cas[0]) == 1, "niveau %d : potions de niveau 1" % cas[0])


## Équiper ou retirer ne change que les maximums de PV et de mana ; seul ce qui dépasse est retiré. Les coups gratuits restent possibles.
func reserves(donjon) -> void:
	var j := Personnage.nouveau()
	var anneau := Armure.nouvelle("Anneau d'essai", "armure", "anneau")
	anneau.set(Caracteristiques.MANA, 4)
	anneau.set("endurance", 4)
	j.equiper_item(anneau)
	verifier(int(j.mana) == 10 and int(j.mana_max) == 20 and int(j.points_de_vie) == 70 and int(j.points_de_vie_max) == 80, "équipé : %s mana, %s PV" % [j.mana, j.points_de_vie])
	j.mana = 3
	j.points_de_vie = 4
	var cle: String = j.equipements.keys().filter(func(k): return j.equipements[k] == anneau)[0]
	j.desequiper_item(cle)
	verifier(int(j.mana) == 3 and int(j.mana_max) == 10 and int(j.points_de_vie) == 4 and int(j.points_de_vie_max) == 70 and j.est_vivant(), "retiré : %s mana, %s PV" % [j.mana, j.points_de_vie])
	verifier(Talents.peut_payer(j, j.competence_de_base["Coup_de_poing"]), "les coups gratuits restent possibles")
	j.equiper_item(anneau)
	verifier(int(j.mana) == 3 and int(j.points_de_vie) == 4, "remis : %s mana, %s PV" % [j.mana, j.points_de_vie])
	j.mana = 18
	j.points_de_vie = 78
	j.desequiper_item(cle)
	verifier(int(j.mana) == 10 and int(j.points_de_vie) == 70, "ramené aux nouveaux maximums : %s mana, %s PV" % [j.mana, j.points_de_vie])
	j.mana = -5
	verifier(Talents.peut_payer(j, j.competence_de_base["Coup_de_poing"]), "même avec un ancien mana négatif")
	donjon.personnage = j
	Sauvegarde.sauvegarder("essai_mana", j, donjon)
	verifier(int(Sauvegarde.charger("essai_mana")[0].mana) == 0, "une ancienne partie est réparée au chargement")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Sauvegarde.chemin("essai_mana")))


## 1 ou 2 trouvailles par fouille, 3 dans 5 % des cas ; des livres variés, aucun nom de table absent du catalogue.
func butin() -> void:
	var j := Personnage.nouveau()
	var compte := {1: 0, 2: 0, 3: 0}
	for _k in 6000:
		compte[Fouille._tirer_pondere(Fouille.TIRAGES.keys().map(func(k): return [k, Fouille.TIRAGES[k]]))] += 1
	verifier(absf(compte[3] / 60.0 - 5.0) < 1.5 and compte[1] > 2500 and compte[2] > 2200, "trouvailles : %s" % compte)
	for meuble in Fouille.tables_meubles():
		if Fouille.tables_meubles()[meuble] is Array:
			for l in Fouille.tables_meubles()[meuble]:
				for nom in l.get("objets", []) + ([l["objet"]] if l.has("objet") else []):
					verifier(ObjetsDivers.depuis_catalogue(nom) != null, "%s : « %s » n'est pas au catalogue" % [meuble, nom])
	var vus := {}
	for _k in 1500:
		Fouille.butin_certain("bibliotheque", j, 1)
	for o in j.inventaire:
		if U.ga(o, "sorte", "") == "livre":
			vus[o.nom] = true
	# Tapis (2026-12-28) : objets variés, la lettre d'amour presque jamais, quelques clés
	var k_tapis := Personnage.nouveau()
	var cles_avant := int(U.ga(k_tapis, "cles", 0))
	for _k in 6000:
		Fouille.butin_certain("tapis", k_tapis, 1)
	var noms := {}
	for o in k_tapis.inventaire:
		noms[o.nom] = noms.get(o.nom, 0) + 1
	verifier(noms.size() >= 55, "tapis : %d objets différents" % noms.size())
	var lettres: float = noms.get("Lettre d'amour jamais lue", 0) / 60.0
	verifier(lettres > 0.1 and lettres < 1.2, "lettre d'amour : %.2f %% des tapis" % lettres)
	verifier(int(k_tapis.cles) - cles_avant > 20 and int(k_tapis.cles) - cles_avant < 120, "clés : %d" % (int(k_tapis.cles) - cles_avant))
	verifier(vus.size() >= 40, "livres variés (%d titres vus)" % vus.size())
