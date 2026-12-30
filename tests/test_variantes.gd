extends SceneTree
## Variantes des ennemis (2026-12-28) : soins réservés aux chamans, plus de potions, combattants et défenseurs retirés, anciennes parties
## converties, chaque compétence jouée ; mesure des dégâts et de la résistance de chaque variante contre le héros de départ.
## godot --headless --path . -s tests/test_variantes.gd

const COMBATS := 40
const TOURS := 8
## Combats menés jusqu'à la mort de l'ennemi (plus longs).
const ABATTUS := 8
var echecs := 0


func verifier(ok: bool, texte: String) -> void:
	if not ok:
		echecs += 1
		print("ÉCHEC ", texte)


func creer(donjon, sorte: String) -> Gobelin:
	var m := Zones.membre(sorte)
	if m["classe"] == "creature":
		return Creatures.creer(donjon, m["sous_classe"], sorte)
	return Gobelin.nouveau(donjon)._completer(m["classe"], m["sous_classe"], sorte)


func _initialize() -> void:
	seed(7)
	Ecrans.auto = true
	Sauvegarde.reinitialiser_monde()
	var heros := Personnage.nouveau()
	var donjon := Donjon.nouveau(heros)
	# Données
	for base in DonneesEnnemis.VARIANTES:
		verifier(DonneesEnnemis.VARIANTES[base].size() == 3, base + " : 3 variantes")
		for v in DonneesEnnemis.VARIANTES[base]:
			verifier(v in DonneesEnnemis.SORTES and DonneesEnnemis.NOMS.has(v), v + " : réglable")
	for s in DonneesEnnemis.SORTES:
		var chaman: bool = DonneesEnnemis.sous_classe_de(s) == "chaman"
		var soigne := false
		for nom in DonneesEnnemis.competences_de(s) + DonneesEnnemis.ia_de(s).map(func(r): return r["competence"]):
			var c := Competences.creer(String(nom))
			verifier(c != null and not (c.type_competence == "offensif" and c.type_degats.is_empty()), "%s : compétence %s" % [s, nom])
			for alt in c.type_alteration:
				verifier(not Alterations.definition(Alterations.nom_canonique(alt)).is_empty(), "%s : altération %s" % [nom, alt])
			if c.type_competence == "heal" or c.type_alteration.keys().any(func(a): return a in ["siphon de vie", "régénération", "soif de sang"]):
				soigne = true
		verifier(soigne == chaman, "%s : soins = %s" % [s, soigne])
		verifier(DonneesEnnemis.sous_classe_de(s) == s or not DonneesEnnemis.ia_de(s).any(func(r): return not r["competence"] in DonneesEnnemis.competences_de(s)),
			s + " : son IA ne joue que ce qu'il connaît")
	verifier(not heros.has_method("trouver_consommable") and not creer(donjon, "archer").has_method("utiliser_consommable"), "plus de potions")
	# Tirages
	var vus := {}
	for k in 4000:
		var p := {"id": k, "genre": "groupe", "nombre": 1, "zone_ennemis": ["", "crypte", "espace_ouvert"][k % 3], "elite": k % 7 == 0}
		var m: Dictionary = Aventure.membres(p)[0]
		vus[DonneesEnnemis.sorte_de(m)] = vus.get(DonneesEnnemis.sorte_de(m), 0) + 1
		if k < 400:
			var e = Aventure.ennemis_de(donjon, p)[0]
			verifier(e.variante == DonneesEnnemis.sorte_de(m), "l'ennemi du combat est celui de la salle")
	print("Tirages : ", vus)
	verifier(not vus.has("combattant") and not vus.has("defenseur"), "combattants et défenseurs retirés")
	for s in DonneesEnnemis.SORTES:
		if DonneesEnnemis.sous_classe_de(s) in ["archer", "lancier", "sorcier", "feticheur", "chaman", "guerrier_squelette"]:
			verifier(vus.has(s), s + " : rencontré")
	# Ancienne partie : membres sans variante, gobelin retiré
	var vieux := {"id": 1, "genre": "groupe", "nombre": 1, "membres": [{"classe": "guerrier", "sous_classe": "defenseur", "image": "defenseur01.png"}]}
	verifier(not Aventure.membres(vieux)[0]["sous_classe"] in ["combattant", "defenseur"], "ancienne partie : défenseur remplacé")
	vieux["membres"] = [{"classe": "mage", "sous_classe": "sorcier", "image": "sorcier01.png"}]
	verifier(Aventure.membres(vieux)[0]["variante"].begins_with("sorcier_"), "ancienne partie : sorcier reçoit une variante")
	# Le geôlier garde son IA
	verifier(DonneesEnnemis.sorte_de(Aventure.creer_geolier(donjon, {})) == "combattant", "geôlier")
	# Mesure
	heros.points_de_vie_max = 100000
	for s in DonneesEnnemis.SORTES:
		if s in ["combattant", "defenseur", "squelette_invoque"]:
			continue
		var degats := 0.0
		var perdus := 0
		var coups := 0
		var pv := 0.0
		var joues := {}
		var abattus := 0
		for c in COMBATS:
			var e := creer(donjon, s)
			var combat := Combat.nouveau(heros, null, [e], donjon)
			heros.fin_alteration()
			heros.points_de_vie = 100.0
			heros.points_de_vie_max = 100.0
			var bilan := 0.0
			for _t in TOURS:
				heros.points_de_vie = 100.0
				heros.points_d_action = 1
				combat._d["joueur_passe"] = false
				combat.debut_tour_joueur()
				if heros.points_d_action <= 0:
					perdus += 1
				bilan += 100.0 - heros.points_de_vie
				heros.points_de_vie = 100.0
				e.points_d_action = 1
				var mana: float = e.mana
				e.mecanique_ennemis(heros, donjon, combat)
				verifier(e.mana <= mana and e.mana >= 0, s + " : mana")
				bilan += 100.0 - heros.points_de_vie
			degats += bilan
			# Résistance : coups de poing pour l'abattre
			pv += e.points_de_vie_max
			if c >= ABATTUS:
				continue
			abattus += 1
			e = creer(donjon, s)
			combat = Combat.nouveau(heros, null, [e], donjon)
			while e.points_de_vie > 0 and coups < 100000:
				heros.fin_alteration()
				heros.points_de_vie = 100.0
				combat.infliger_degats(heros, heros.competence_de_base["Coup_de_poing"], e, heros)
				coups += 1
				e.restaurer_points_d_action()
				combat.tour_ennemis()
		for _k in 60:
			var x = creer(donjon, s).choisir_par_regles(DonneesEnnemis.ia_de(s), heros, donjon)[0]
			if x != null:
				joues[x.nom_classe] = true
		print("%-46s PV %3d · %4.1f dégâts/tour · %4.1f coups de poing · tours perdus %2d %% · %s" % [DonneesEnnemis.NOMS[s], pv / COMBATS,
			degats / COMBATS / TOURS, coups / float(abattus), roundi(100.0 * perdus / COMBATS / TOURS), joues.keys()])
	print("BILAN variantes : %d échec(s)" % echecs)
	quit(1 if echecs else 0)
