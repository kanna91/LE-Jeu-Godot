class_name Gobelin
extends Ennemis
## Ennemi gobelin, décliné en classes et sous-classes.

static var compteur := 0

const PREFIXES := ["Gor", "Grom", "Gruk", "Guz", "Grog", "Zog", "Kruk", "Grib", "Skrak", "Nog", "Blik", "Snag", "Murg",
	"Vrog", "Kog", "Drub", "Skab", "Frug", "Krag", "Brak", "Slub", "Dreg", "Glub", "Thog", "Zruk", "Narg", "Fleb",
	"Kriz", "Grub", "Drak"]


## Gobelin de base (1 PA, caractéristiques à 0), à compléter par un ``generer_*``.
static func nouveau(donjon, _niveau = 0) -> Gobelin:
	compteur += 1
	var g := Gobelin.new()
	g.initialiser_ennemi({
		"nom": "Gobelin", "type_ennemi": "humanoïde", "niveau": 0, "points_de_vie_max": 0,
		"regen_de_points_de_vie": 0, "regen_de_points_de_vie_combat": 0, "mana_max": 0, "regen_de_mana": 0,
		"points_d_action_max": 1, "force": 0, "dextérité": 0, "endurance": 0, "intelligence": 0, "sagesse": 0,
		"puissance_magique": 3, "degats_base": 3, "armure": 0, "coefficient_reduction_armure": 0.02,
		"chance_esquive": 0, "chance_de_toucher": 0.85, "chance_de_parer": 0,
		"chance_de_coup_critique": 0, "degats_critique": 1.5,
		"arme": null, "competences": [], "magies_apprises": [],
	}, donjon)
	g._d["chance_de_coup_critique_magique"] = 0.0
	g._d["classe"] = null
	g._d["sous_classe"] = null
	g._d["alteration"] = {}
	g._d["alterations_actives"] = {}
	g._d["arme_equipee"] = null
	g._d["armures_equipees"] = []
	return g


## ``variante`` : sorte exacte (DonneesEnnemis.VARIANTES, 2026-12-28) ; sans elle, la première de la sous-classe.
func _completer(classe: String, sous_classe: String, variante := "") -> Gobelin:
	_attribuer(classe, sous_classe, variante)
	_d["image"] = IMAGES_GOBELINS_PAR_SOUS_CLASSE.get(sous_classe, ["gobelin_defaut.png"]).pick_random()
	return self


func _attribuer(classe: String, sous_classe: String, variante: String) -> void:
	if variante == "":
		variante = DonneesEnnemis.cle(sous_classe)
	_d["variante"] = variante
	_d["classe"] = classe
	_d["sous_classe"] = sous_classe
	_d["nom"] = definir_nom_gobelin(variante)
	_d["competences"] = definir_competence_gobelin(classe, variante)
	definir_attribut_gobelin(self, classe, sous_classe)
	generer_inventaire_gobelin(self)
	equiper_item()
	DonneesEnnemis.appliquer_degats(self, variante)


## Classe et sous-classe tirées au hasard, ou imposées par ``cs`` ([classe, sous-classe]).
func generer_gobelin(_donjon = null, _niveau = 0, cs: Array = []) -> Gobelin:
	if cs.is_empty():
		cs = definir_classe_gobelin()
	return _completer(cs[0], cs[1], cs[2] if cs.size() > 2 else "")


## Boss : PV × 6 (× 14 avant le 2026-11-04), dégâts × 1,6, 1 PA (2 avant le 2026-10-20), sprite bien plus grand.
func generer_boss_gobelin(_donjon = null, _niveau = 0, cs: Array = []) -> Gobelin:
	if cs.is_empty():
		cs = definir_classe_gobelin()
	_attribuer(cs[0], cs[1], cs[2] if cs.size() > 2 else "")
	_d["est_boss"] = true
	_d["image"] = IMAGES_GOBELINS_PAR_SOUS_CLASSE.get(cs[1], ["gobelin_defaut.png"]).pick_random()
	appliquer_rang_special(BOSS)
	return self


## Élite (ancien mini-boss) : un gobelin normal, « Élite », PV × 2,5 (× 6 avant le 2026-11-04), dégâts × 1,4.
func generer_mini_boss_gobelin(donjon = null, niveau = 0, cs: Array = []) -> Gobelin:
	generer_gobelin(donjon, niveau, cs)
	_d["est_mini_boss"] = true
	_d["nom"] = "Élite " + _d["nom"]
	appliquer_rang_special(MINI_BOSS)
	return self


func appliquer_rang_special(regles: Dictionary) -> void:
	_d["points_de_vie_max"] = int(_d["points_de_vie_max"] * regles["pv"])
	_d["points_de_vie"] = _d["points_de_vie_max"]
	_d["pourcentage_degats_physique"] *= regles["degats"]
	_d["pourcentage_degats_magique"] *= regles["degats"]
	_d["pourcentage_degats_elementaire"] *= regles["degats"]
	_d["pourcentage_degats_lumière"] /= regles["degats"]
	_d["points_d_action_max"] = max(_d["points_d_action_max"], regles["pa"])
	_d["points_d_action"] = _d["points_d_action_max"]
	_d["taille_affichage"] = regles["taille"]


func generer_archer_gobelin(_donjon = null, _niveau = 0) -> Gobelin:
	return _completer("guerrier", "archer")


func generer_lancier_gobelin(_donjon = null, _niveau = 0) -> Gobelin:
	return _completer("guerrier", "lancier")


func generer_combattant_gobelin(_donjon = null, _niveau = 0) -> Gobelin:
	return _completer("guerrier", "combattant")


func generer_defenseur_gobelin(_donjon = null, _niveau = 0) -> Gobelin:
	return _completer("guerrier", "defenseur")


func generer_sorcier_gobelin(_donjon = null, _niveau = 0) -> Gobelin:
	return _completer("mage", "sorcier")


func generer_feticheur_gobelin(_donjon = null, _niveau = 0) -> Gobelin:
	return _completer("mage", "feticheur")


## Classe « soutient » (avec un « t ») comme dans le jeu d'origine : ni compétences ni attributs de soutien.
func generer_chaman_gobelin(_donjon = null, _niveau = 0) -> Gobelin:
	return _completer("soutient", "chaman")


## [classe, sous-classe, variante] : guerrier (archer, lancier, combattant, défenseur), mage (sorcier, féticheur), soutien (chaman),
## sans les gobelins retirés (« retires » de donnees/zones.json : combattant et défenseur depuis le 2026-12-28).
static func definir_classe_gobelin() -> Array:
	var classe = ["guerrier", "mage", "soutien"].pick_random()
	var sous_classe := ""
	if classe == "guerrier":
		var guerriers := ["archer", "lancier", "combattant", "defenseur"].filter(func(s): return not Zones.retire(s))
		sous_classe = guerriers.pick_random() if not guerriers.is_empty() else "lancier"
	elif classe == "mage":
		sous_classe = ["sorcier", "feticheur"].pick_random()
	else:
		sous_classe = "chaman"
	return [classe, sous_classe, DonneesEnnemis.variante_au_hasard(sous_classe)]


## Type de dégâts principal d'une sous-classe : le plus fréquent parmi ses compétences (physique, magique ou
## élémentaire ; ni soin, ni poison), à égalité le plus fort (dés moyens). Sert à l'armure anti-boss de l'étage,
## en attendant la refonte des ennemis.
static func type_degats_principal(classe: String, sous_classe: String) -> String:
	var nombre := {}
	var force := {}
	for c in definir_competence_gobelin(classe, sous_classe):
		for t in U.ga(c, "type_degats", []):
			if not t in Degats.TYPES:
				continue
			nombre[t] = nombre.get(t, 0) + 1
			force[t] = force.get(t, 0.0) + Formules.moyenne(Formules.DES_TYPES.get(t, []))
	if nombre.is_empty():
		return "tranchant"
	var meilleur: String = nombre.keys()[0]
	for t in nombre:
		if nombre[t] > nombre[meilleur] or (nombre[t] == nombre[meilleur] and force[t] > force[meilleur]):
			meilleur = t
	return meilleur


static func definir_nom_gobelin(sous_classe: String) -> String:
	return PREFIXES.pick_random() + " " + String(DonneesEnnemis.NOMS.get(sous_classe, sous_classe)).get_slice(" (", 0).trim_prefix("Gobelin ")


## Compétences d'une sous-classe : celles de l'éditeur des ennemis (DonneesEnnemis, 2026-11-04) ; ``classe`` ne sert
## plus que pour une sous-classe inconnue (anciennes listes ci-dessous).
static func definir_competence_gobelin(classe: String, sous_classe: String) -> Array:
	if DonneesEnnemis.SORTES.has(DonneesEnnemis.cle(sous_classe)):
		var liste := []
		for nom in DonneesEnnemis.competences_de(sous_classe):
			var c := Competences.creer(String(nom))
			if c != null:
				liste.append(c)
		return liste
	var noms := []
	if classe == "guerrier":
		noms = ["Coup_d_epee_mineur", "Botte_secrete", "Cri_de_guerre"]
		if sous_classe == "lancier":
			noms += ["Coup_de_lance_mineur", "Rafale_de_lance", "Perforation"]
		elif sous_classe == "archer":
			noms += ["Tir", "Tir_precis", "Tir_empoisonne", "Précision"]
		elif sous_classe == "defenseur":
			noms += ["Coup_de_gourdin", "Grand_coup_de_gourdin", "Protection"]
	elif classe == "mage":
		noms = ["Coup_de_baton", "Boule_de_feu_mineure"]
		if sous_classe == "sorcier":
			noms += ["Trait_des_Ombres", "Projectile_des_ombres"]  # sans Éclair ni Enflammer (2026-11-01)
		elif sous_classe == "feticheur":
			noms += ["Projectile_des_ombres", "Caresse_des_ombres", "Enflammer", "Silence", "Soin_mineur"]
	elif classe == "soutien":
		noms = ["Coup_de_baton", "Boule_de_feu_mineure", "Projectile_des_ombres", "Silence", "Soin_mineur", "Recupe"]
	var competences := []
	for nom in noms:
		competences.append(Competences.creer(nom))
	return competences


## Endurance de départ selon la sous-classe, bornes comprises, en « points de 10 PV » : multipliée par
## Ennemis.ENDURANCE_PAR_POINT_ENNEMI à la création (2026-11-03), les PV restent ceux-ci.
## Divisée par 5 le 2026-10-29 (10-12 et 6-8 avant) quand un point est passé de 2 à 10 PV, pour garder à peu près
## les mêmes PV (choix de l'utilisateur) : 20 PV pour combattant et défenseur, 10 ou 20 pour les autres.
## 2026-11-04 (demande de l'utilisateur) : un ennemi doit encaisser au moins 4 coups du héros de départ. Un coup de
## poing fait au plus 14 (moyenne 6), un sort de départ 11 en moyenne : 3 coups au maximum = 42, donc au moins 43 PV.
## D'où 50 à 60 PV (60 à 70 pour combattant et défenseur) ; avant : 10 à 20 PV.
const ENDURANCE_PAR_SOUS_CLASSE := {
	"combattant": [6, 7], "defenseur": [6, 7],
	"lancier": [5, 6], "archer": [5, 6],
	"sorcier": [5, 6], "feticheur": [5, 6], "chaman": [5, 6],
}


## Bornes d'endurance (en « points de 10 PV ») d'une sorte : PV réglés dans l'éditeur des ennemis (DonneesEnnemis,
## par pas de 10), sinon ENDURANCE_PAR_SOUS_CLASSE.
static func bornes_endurance(sorte: String) -> Array:
	if DonneesEnnemis.SORTES.has(sorte):
		var pv := DonneesEnnemis.pv_de(sorte)
		var bas := maxi(1, ceili(float(pv[0]) / 10.0))
		return [bas, maxi(bas, floori(float(pv[1]) / 10.0))]
	return ENDURANCE_PAR_SOUS_CLASSE.get(sorte, [6, 8])


## Caractéristiques tirées selon la sous-classe : [principale, secondaire] ; bornes comprises.
## Principale 1 à 4, secondaire et toutes les autres 1 à 2 (endurance : ENDURANCE_PAR_SOUS_CLASSE).
const STATS_PAR_SOUS_CLASSE := {
	"combattant": ["force", "dextérité"], "lancier": ["force", "dextérité"],
	"archer": ["dextérité", "force"], "defenseur": ["force", "sagesse"],
	"sorcier": ["intelligence", "sagesse"], "feticheur": ["intelligence", "sagesse"],
	"chaman": ["sagesse", "intelligence"],
}
## Toutes à 0 depuis le 2026-10-29 (décision de l'utilisateur, en attendant la refonte des ennemis) ; avant :
## principale 1 à 4, secondaire 1 à 2, autres 1 à 2.
const POINTS_STAT_PRINCIPALE := [0, 0]
const POINTS_STAT_SECONDAIRE := [0, 0]
const POINTS_AUTRES_STATS := [0, 0]
## Résistances et vulnérabilités en pourcentage par sous-classe (Degats.multiplicateur). Chaman : fiche de l'utilisateur
## (« particularité des chamans.odt », appliquée le 2026-10-27) : 15 % au feu, au froid et à la foudre, faible à l'ombre (40 %).
const RESISTANCES_PAR_SOUS_CLASSE := {"chaman": {"feu": 0.15, "froid": 0.15, "foudre": 0.15}}
const VULNERABILITES_PAR_SOUS_CLASSE := {"chaman": {"ombre": 0.40}}
## Parade (bornes en %) des sous-classes qui parent ; les autres ont 0.
const PARADE_PAR_SOUS_CLASSE := {"combattant": [2, 4], "lancier": [2, 4], "defenseur": [2, 4]}


## Le critique ne vient que des caractéristiques (Ennemis.calculer_stats : dextérité, intelligence).
static func definir_attribut_gobelin(g, classe: String, sous_classe: String) -> void:
	var bornes: Array = bornes_endurance(DonneesEnnemis.sorte_de(g))
	g.endurance = randi_range(bornes[0], bornes[1]) * Ennemis.ENDURANCE_PAR_POINT_ENNEMI
	var stats: Array = STATS_PAR_SOUS_CLASSE.get(sous_classe, ["force", "dextérité"])
	for c in ["force", "dextérité", "intelligence", "sagesse"]:
		var b: Array = POINTS_AUTRES_STATS
		if c == stats[0]:
			b = POINTS_STAT_PRINCIPALE
		elif c == stats[1]:
			b = POINTS_STAT_SECONDAIRE
		g.set(c, U.ga(g, c, 0) + randi_range(b[0], b[1]))
	Degats.ajouter_pourcentages(g, VULNERABILITES_PAR_SOUS_CLASSE.get(sous_classe, {}), RESISTANCES_PAR_SOUS_CLASSE.get(sous_classe, {}))
	var parade: Array = PARADE_PAR_SOUS_CLASSE.get(sous_classe, [0, 0])
	g.chance_de_parer = randi_range(parade[0], parade[1]) / 100.0
	g.points_de_vie = g.points_de_vie_max
	g.mana = g.mana_max
	g.calculer_stats()


## Les gobelins ne portent aucun équipement : rien n'est lâché à leur mort.
static func generer_inventaire_gobelin(g) -> void:
	g.inventaire = []
