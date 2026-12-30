extends Ecran
## Fiche de caractéristiques, refaite le 2026-10-29 avec les nouvelles règles (Caracteristiques) : en-tête (PV, mana,
## régénérations par minute, PA) et trois onglets — « Général » (les sept caractéristiques et ce qu'elles donnent :
## ressources, précision, critiques), « Dégâts » (tous les types : dés, caractéristique, bonus, critique) et
## « Défense ». Quand il reste des points à répartir, les pierres brillent et un clic en dépense un (2026-12-30) ; depuis le 2026-10-31,
## ils viennent des âmes siphonnées sur les corps des ennemis (3 âmes = 1 point, Personnage.gagner_ames).

## [touche de Personnage.distribuer_points, clé]
const CARACTERISTIQUES := [["1", "endurance"], ["2", "force"], ["3", "dextérité"], ["4", "intelligence"],
	["5", "sagesse"], ["6", Caracteristiques.MANA], ["7", Caracteristiques.DISCRETION]]
## Pierre de chaque caractéristique et force de sa couleur (demande de l'utilisateur, 2026-12-30 : une couleur par attribut). Le nom est
## gravé dans une plaque de cette pierre, sertie dans la barre brune qui porte la description.
## Plaques transparentes, en vraie pierre précieuse : couleur de la lumière qui les traverse.
const GEMMES := {"intelligence": Color8(196, 96, 255), "force": Color8(255, 186, 50), "dextérité": Color8(50, 240, 140),
	"sagesse": Color8(48, 150, 150)}
const PLAQUE := Vector2(122, 25)
## Lueur des pierres quand il reste un point à dépenser, et durée d'un battement (s).
const LUEURS := {"endurance": Color8(255, 60, 60), "force": Color8(255, 200, 70), "dextérité": Color8(70, 255, 150), "intelligence": Color8(196, 110, 255),
	"sagesse": Color8(110, 225, 235), Caracteristiques.MANA: Color8(80, 140, 255), Caracteristiques.DISCRETION: Color8(200, 205, 220)}
const BATTEMENT := 1.8
const PIERRES := {"endurance": ["magie_feu", 0.62], "force": ["carac_citrine", 0.85], "dextérité": ["carac_emeraude", 1.0],
	"intelligence": ["carac_amethyste", 0.95], "sagesse": ["carac_labradorite", 1.0], Caracteristiques.MANA: ["magie_froid", 0.8],
	Caracteristiques.DISCRETION: ["noir", 1.0]}
## Types de dégâts de l'onglet « Dégâts », dans l'ordre : [type, libellé, caractéristique].
const TYPES := [
	["tranchant", "Tranchant", "Force"], ["perforant", "Perforant", "Force"], ["contondant", "Contondant", "Force"],
	["feu", "Feu", "Sagesse"], ["froid", "Froid", "Sagesse"], ["foudre", "Foudre", "Sagesse"],
	["arcane", "Arcane", "Intell."], ["ombre", "Ombre", "Intell."], ["chaos", "Chaos", "Intell."],
	["lumière", "Lumière (soins)", "Int./Sag."], ["poison", "Poison", "aucune"],
]
## Colonnes de l'onglet « Dégâts » : [titre, x relatif au panneau, ancre].
## Depuis le 2026-11-02, les dés sont ceux de chaque attaque (Formules.DES_COMPETENCES) : la colonne « Vos attaques »
## liste celles du héros qui font ce type (les deux de son arme, ses magies apprises) avec dés et moyenne par coup.
const COLONNES := [["Type", 14, "topleft"], ["Carac.", 150, "topleft"], ["Vos attaques : dés (moyenne par coup)", 236, "topleft"],
	["+ carac.", 700, "topright"], ["+ objets", 768, "topright"], ["× %", 830, "topright"],
	["Critique", 906, "topright"]]
## Largeur de la colonne des attaques (texte tronqué au-delà).
const LARGEUR_ATTAQUES := 400
## Attaques d'arme du héros selon son arme (comme Combat.attaques_de_base).
const ATTAQUES_ARME := {"Epée": ["Coup_d_epee", "Frénésie"], "Lance": ["Coup_de_lance", "Balayage"],
	"Marteau": ["Coup_de_marteau", "Fracasser"], "": ["Coup_de_poing", "Enchainement"]}
const ONGLETS := ["Général", "Dégâts", "Défense"]
const ENTETE := Rect2(20, 14, Ui.LARGEUR - 40, 70)
const PANNEAU_GAUCHE := Rect2(20, 132, 450, 352)
const PANNEAU_DROIT := Rect2(490, 132, 450, 352)
## Onglet « Général » : à gauche, assez large pour que l'effet de chaque caractéristique tienne en entier (2026-12-28).
const PANNEAU_CARACS := Rect2(20, 132, 500, 352)
const PANNEAU_EFFETS := Rect2(532, 132, 408, 352)
const PANNEAU_LARGE := Rect2(20, 132, 920, 352)
const BOUTON_FERMER := Rect2(Ui.LARGEUR - 140, Ui.HAUTEUR - 46, 120, 34)

var joueur
var onglet := "Général"
var onglet_rects := {}
var fleches := []
var message := ""
var message_fin := 0.0


func preparer(j) -> Ecran:
	fond_ecran = "menu_caractéristique.png"
	joueur = j
	for i in ONGLETS.size():
		onglet_rects[ONGLETS[i]] = Rect2(20 + i * 128, 92, 120, 32)
	return self


static func pourcent(valeur: float) -> String:
	return "%s %%" % U.f(valeur * 100)


static func plafonne(valeur: float, plafond: float) -> String:
	return pourcent(valeur) + ((" (max %s)" % pourcent(plafond)) if valeur > plafond else "")


## « 12 % ×1,65 » : chance (plafonnée) et multiplicateur d'un critique.
static func critique(s: Array) -> String:
	if float(s[0]) <= 0 and float(s[1]) <= 1:
		return "jamais"
	return "%s ×%s" % [plafonne(s[0], Formules.PLAFOND_CRITIQUE), U.f(s[1], 2)]


## Ce que donnent les caractéristiques (panneau droit de « Général ») : [[libellé, valeur ou null (titre)], ...].
static func lignes_effets(j) -> Array:
	return [["Ressources", null],
		["PV max", "%d  (endurance +%d)" % [int(j.points_de_vie_max), int(Caracteristiques.paliers(U.num(j, "endurance"))
			* U.num(j, "bonus_pv_par_endurance") * U.num(j, "multiplicateur_pv_max"))]],
		["PV régénérés par minute", "+%s" % U.f(U.num(j, "regen_de_points_de_vie"))],
		["Mana max", "%d  (mana +%d)" % [int(j.mana_max), Caracteristiques.paliers(U.num(j, Caracteristiques.MANA)) * Caracteristiques.MANA_PAR_POINT]],
		["Mana régénéré par minute", "+%s" % U.f(U.num(j, "regen_de_mana"))],
		["Précision", null],
		["Chance de toucher", pourcent(j.chance_de_toucher)],
		["Esquive", plafonne(j.chance_esquive, Formules.PLAFOND_ESQUIVE)],
		["Parade", plafonne(j.chance_de_parer, Formules.PLAFOND_PARADE)],
		["Critiques", null],
		["Physique (dextérité)", critique(Formules.stats_critique(j, "tranchant"))],
		["Magique : arcane, ombre, chaos", critique(Formules.stats_critique(j, "arcane"))],
		["Élémentaire : feu, froid, foudre", critique(Formules.stats_critique(j, "feu"))],
		["Lumière (la plus forte des deux)", critique(Formules.stats_critique(j, "lumière"))],
		["Poison", "jamais"]]


## Attaques du héros : les deux de son arme, puis ses magies apprises.
static func attaques_du_heros(j) -> Array:
	var liste := []
	var arme = U.ga(j, "arme_equipee", null)
	var type_arme := String(U.ga(arme, "type_arme", "")) if arme != null else ""
	var base: Dictionary = U.ga(j, "competence_de_base", {})
	for nom in ATTAQUES_ARME.get(type_arme, ATTAQUES_ARME[""]):
		if base.get(nom) != null:
			liste.append(base[nom])
	for m in U.ga(j, "magies_apprises", []):
		liste.append(m)
	return liste


## « Coup d'épée 6d2 (10,5) · Frénésie 2 × 4d2 (6,5) » : attaques du héros qui font le type ``t``, leurs dés (sans
## ceux de la caractéristique, colonne à part) et leurs dégâts moyens par coup (caractéristique, objets et % compris,
## avant armure et résistances) ; « — » s'il n'en a aucune.
static func texte_attaques(j, t: String) -> String:
	var morceaux := []
	for c in attaques_du_heros(j):
		var bonus := Formules.de_bonus_autre_type(j, U.ga(c, "type_degats", []), c)
		if not bonus.is_empty() and bonus[0] == t:  # dé bonus de l'arme d'un autre type (feu d'une lance...)
			var des_bonus := [[1, int(bonus[1])]]
			morceaux.append("%s 1d%d, dé de l'arme (%s)" % [c.nom, int(bonus[1]),
				U.f(Formules.base_de_bonus(j, t, Formules.moyenne(des_bonus)) * Formules.part_par_coup(c), 1)])
			continue
		for ep in AmeliorationsArmes.types_en_plus(j, c):  # type ajouté par une amélioration de l'arme (2026-11-09)
			if ep[0] == t:
				morceaux.append("%s %s, amélioration (%s)" % [c.nom, Formules.texte(ep[1]),
					U.f(Formules.base_de_bonus(j, t, Formules.moyenne(ep[1])) * Formules.part_par_coup(c), 1)])
		if not (t in U.ga(c, "type_degats", [])):
			continue
		var des := Formules.des_type(j, t, c)
		if des.is_empty():
			continue
		var coups := int(U.num(c, "nombre_attaque"))
		morceaux.append("%s %s%s (%s)" % [c.nom, ("%d × " % coups) if coups > 1 else "", Formules.texte(des),
			U.f(Formules.degats_bruts(j, c, t), 1)])
	return " · ".join(morceaux) if not morceaux.is_empty() else "—"


## Une ligne de l'onglet « Dégâts » pour le type ``t`` : textes des colonnes (sans le type ni la caractéristique).
static func ligne_degats(j, t: String) -> Array:
	var plats := Formules.degats_plats(j, t)
	var carac := Formules.des_caracteristique(j, t)
	return [texte_attaques(j, t), ("+" + Formules.texte(carac)) if not carac.is_empty() else "+0", "+" + U.g(plats),
		pourcent(Formules.pourcentage(j, t)), critique(Formules.stats_critique(j, t))]


## Onglet « Défense » (2026-10-30) : à gauche les défenses en points (2 points = 1 dégât bloqué) et l'évitement ;
## à droite, pour chacun des 9 types, les dégâts bloqués par coup (la meilleure entre la défense du groupe et la
## résistance spécifique, qui ne se cumulent pas) et le pourcentage des vulnérabilités et résistances en %.
static func lignes_defense(j) -> Array:
	var gauche := [["Défenses (2 points = 1 dégât)", null]]
	for g in ["physique", "magique", "elementaire"]:
		var attribut: String = Degats.DEFENSES[g]
		var nom: String = {"armure": "Armure", "resistance_magique": "Résistance magique",
			"resistance_elementaire": "Résistance élémentaire"}[attribut]
		gauche.append([nom, "%s (−%d / coup)" % [U.g(U.num(j, attribut)), floori(U.num(j, attribut) / Degats.POINTS_PAR_DEGAT)]])
	gauche += [["Évitement", null],
		["Esquive", plafonne(j.chance_esquive, Formules.PLAFOND_ESQUIVE)],
		["Parade", plafonne(j.chance_de_parer, Formules.PLAFOND_PARADE)],
		["Non réduits", null], ["Poison, saignement, brut", "jamais"]]
	var droite := [["Dégâts reçus par type", null]]
	for t in Degats.TYPES:
		var texte := "−%d / coup" % Degats.reduction_fixe(j, t)
		var specifique := U.num(j, "resistance_" + t)
		if specifique > 0:
			texte += " (rés. %s)" % U.g(specifique)
		var m := Degats.multiplicateur(j, t)
		if absf(m - 1.0) > 0.001:
			texte += " · %s%s %%" % ["+" if m > 1 else "−", U.f(absf(m - 1.0) * 100)]
		droite.append([t.capitalize(), texte])
	return [gauche, droite]


static func colonne(ci: Control, r: Rect2, lignes: Array) -> void:
	var y := r.position.y
	for l in lignes:
		if l[1] == null:
			y += 4 if y > r.position.y else 0
			Ui.texte(ci, l[0], Vector2(r.position.x, y), Ui.OR, 15, true)
			y += 21
		else:
			var libelle := Ui.texte(ci, l[0], Vector2(r.position.x + 8, y), Ui.DETAIL, 14)
			Ui.texte(ci, l[1], Vector2(r.end.x, y), Ui.BLANC, 14, true, r.end.x - libelle.end.x - 8, "topright")
			y += 19


func _dessiner(ci: Control) -> void:
	var s := souris()
	Ui.panneau(ci, ENTETE)
	Ui.texte(ci, String(joueur.nom), ENTETE.position + Vector2(16, 10), Ui.OR, 20, true)
	Ui.texte(ci, "Régénération (exploration seulement) : +%s PV et +%s mana par minute" % [
		U.f(U.num(joueur, "regen_de_points_de_vie")), U.f(U.num(joueur, "regen_de_mana"))],
		ENTETE.position + Vector2(16, 42), Ui.DETAIL, 13)
	Ui.texte(ci, "PV %d / %d   ·   Mana %d / %d   ·   PA %s" % [int(joueur.points_de_vie), int(joueur.points_de_vie_max),
		int(joueur.mana), int(joueur.mana_max), str(joueur.points_d_action_max)],
		Vector2(ENTETE.end.x - 16, ENTETE.position.y + 12), Ui.TEXTE, 15, false, null, "topright")
	var points := int(U.num(joueur, "points_a_distribuer"))
	var ames := "Âmes %d / %d  ·  %s" % [int(U.num(joueur, "ames")), Personnage.AMES_PAR_POINT, Karma.texte(joueur)]
	Ui.texte(ci, ("Points de caractéristique : %d  ·  " % points if points > 0 else "") + ames,
		Vector2(ENTETE.end.x - 16, ENTETE.position.y + 42), Ui.VERT if points > 0 else Ui.DETAIL, 14, points > 0, null, "topright")
	for nom in ONGLETS:
		Ui.onglet(ci, onglet_rects[nom], nom, nom == onglet, onglet_rects[nom].has_point(s))
	fleches.clear()
	var aide := ""
	if onglet == "Général":
		_dessiner_general(ci, s, points)
		if points:
			aide = "Cliquez sur une pierre qui brille pour dépenser un point."
	elif onglet == "Dégâts":
		_dessiner_degats(ci)
		aide = "Moyenne d'un coup : (dés + caractéristique + objets) × pourcentages, avant la défense de la cible."
	else:
		Ui.panneau(ci, PANNEAU_GAUCHE)
		Ui.panneau(ci, PANNEAU_DROIT)
		var colonnes := lignes_defense(joueur)
		colonne(ci, PANNEAU_GAUCHE.grow_individual(-18, -14, -18, -14), colonnes[0])
		colonne(ci, PANNEAU_DROIT.grow_individual(-18, -14, -18, -14), colonnes[1])
		aide = "2 points de défense = −1 dégât par coup (défense générale ou résistance spécifique, la meilleure). Pourcentages appliqués avant."
	Ui.texte(ci, aide, Vector2(24, Ui.HAUTEUR - 36), Ui.DETAIL, 13)
	Ui.bouton(ci, BOUTON_FERMER, "Fermer", Ui.BOUTON_ROUGE, BOUTON_FERMER.has_point(s))
	if message != "" and Animations.temps() < message_fin:
		Ui.message(ci, message, Vector2(680, 108), Ui.VERT)
	var z := []
	for nom in ONGLETS:
		z.append([["onglet", nom], onglet_rects[nom]])
	for f in fleches:
		z.append([["fleche", f[0]], f[1]])
	z.append([["fermer"], BOUTON_FERMER])
	definir_zones(z, z[ONGLETS.size()][0] if not fleches.is_empty() and points > 0 else ["onglet", onglet])


## Texte coupé en deux lignes au plus, de préférence avant une parenthèse ou après une virgule.
static func couper(texte: String, largeur: float) -> Array:
	if Ui.taille_texte(texte, 12, false).x <= largeur:
		return [texte]
	for separateur in [" (", ", ", " "]:
		var coupe := texte.rfind(separateur)
		while coupe > 0:
			var fin := coupe + (1 if separateur == ", " else 0)
			var debut := texte.left(fin)
			var suite := texte.substr(fin).strip_edges()
			if Ui.taille_texte(debut, 12, false).x <= largeur and Ui.taille_texte(suite, 12, false).x <= largeur:
				return [debut, suite]
			coupe = texte.rfind(separateur, coupe - 1)
	return [texte]


func _dessiner_general(ci: Control, s: Vector2, points: int) -> void:
	Ui.panneau(ci, PANNEAU_CARACS)
	Ui.panneau(ci, PANNEAU_EFFETS)
	Ui.texte(ci, "Caractéristiques", PANNEAU_CARACS.position + Vector2(14, 8), Ui.OR, 17, true)
	var t := fmod(Animations.temps(), BATTEMENT) / BATTEMENT
	var lueur := 0.5 - 0.5 * cos(TAU * t)
	for i in CARACTERISTIQUES.size():
		var cle: String = CARACTERISTIQUES[i][1]
		var l := Rect2(PANNEAU_CARACS.position.x + 10, PANNEAU_CARACS.position.y + 34 + i * 45, PANNEAU_CARACS.size.x - 20, 42)
		Ui.rect(ci, l, Ui.LIGNE_SURVOL if l.has_point(s) else Ui.LIGNE, 0, 5)
		var plaque := Rect2(Vector2(l.position.x + 8, l.get_center().y - PLAQUE.y / 2.0), PLAQUE)
		ci.draw_rect(plaque.grow(1.5), Color(0, 0, 0, 0.55))  # creux où la plaque est sertie
		var presse := Ui.enfoncee(ci, plaque)  # un vrai bouton, même sans point à dépenser
		fleches.append([CARACTERISTIQUES[i][0], plaque])
		var vise := plaque.has_point(s)
		if points > 0 and not presse:
			Ui.halo(ci, plaque, LUEURS[cle], 1.0 if vise else 0.35 + 0.45 * lueur)
		Ui.ligne_pierre(ci, plaque, PIERRES[cle][0], vise and points == 0, PIERRES[cle][1], cle, presse)
		if cle in GEMMES and not presse:
			Ui.lumiere_gemme(ci, plaque, GEMMES[cle])
		if points > 0 and not presse:
			Ui.eclairer_pierre(ci, plaque, LUEURS[cle], 1.0 if vise else 0.8 * lueur, t * 2.2 - i * 0.05)
		Ui.texte(ci, Caracteristiques.NOMS[cle], Vector2(plaque.position.x + 10, plaque.get_center().y) + (Vector2(1, 2) if presse else Vector2.ZERO), Ui.BLANC.darkened(0.15) if presse else Ui.BLANC, 15, true, null, "midleft")
		Ui.texte(ci, U.g(U.ga(joueur, cle, 0)), Vector2(l.end.x - 14, l.get_center().y), Ui.OR, 19, true, null, "midright")
		var phrases := couper(Caracteristiques.TEXTES[cle], l.end.x - plaque.end.x - 56)
		for k in phrases.size():
			Ui.texte(ci, phrases[k], Vector2(plaque.end.x + 12, l.get_center().y + (k - (phrases.size() - 1) / 2.0) * 15), Ui.TEXTE, 12, false, null, "midleft")
	colonne(ci, PANNEAU_EFFETS.grow_individual(-18, -12, -18, -12), lignes_effets(joueur))


func _dessiner_degats(ci: Control) -> void:
	var r := PANNEAU_LARGE
	Ui.panneau(ci, r)
	var y := r.position.y + 12
	for c in COLONNES:
		Ui.texte(ci, c[0], Vector2(r.position.x + c[1], y), Ui.OR, 14, true, null, c[2])
	y += 24
	for i in TYPES.size():
		var t: Array = TYPES[i]
		if i in [3, 6, 9]:
			Ui.rect(ci, Rect2(r.position.x + 12, y - 3, r.size.x - 24, 1), Ui.BRONZE)
		var valeurs := ligne_degats(joueur, t[0])
		Ui.texte(ci, t[1], Vector2(r.position.x + COLONNES[0][1], y), Ui.BLANC, 14, true)
		Ui.texte(ci, t[2], Vector2(r.position.x + COLONNES[1][1], y), Ui.DETAIL, 14)
		for k in valeurs.size():
			var c: Array = COLONNES[k + 2]
			if k == 0:
				Ui.texte(ci, valeurs[k], Vector2(r.position.x + c[1], y + 1), Ui.BLANC, 13, false, LARGEUR_ATTAQUES, c[2])
			else:
				Ui.texte(ci, valeurs[k], Vector2(r.position.x + c[1], y), Ui.TEXTE, 14, false, null, c[2])
		y += 22
	y += 8
	var arme = U.ga(joueur, "arme_equipee", null)
	Ui.texte(ci, "Arme : %s   ·   Pénétration d'armure %s   ·   Pénétration de résistance %s" % [
		("%s, %s" % [arme.nom, DescriptionObjet.ligne_des(arme).trim_prefix("Dégâts ")]) if arme != null else "aucune",
		U.g(U.num(joueur, "penetration_armure")), U.g(U.num(joueur, "penetration_resistance"))],
		Vector2(r.position.x + 14, y), Ui.DETAIL, 13, false, r.size.x - 28)
	Ui.texte(ci, "Chaque attaque a ses dés ; + 1d2 tous les 2 points de caractéristique à chaque coup. Le dé bonus d'une arme ne sert qu'à ses attaques.",
		Vector2(r.position.x + 14, y + 20), Ui.DETAIL, 13, false, r.size.x - 28)


func _evenement(ev: Dictionary) -> void:
	if ev["type"] == "touche" and ev["touche"] == KEY_ESCAPE:
		fermer()
	elif ev["type"] == "clic":
		var pos: Vector2 = ev["pos"]
		if BOUTON_FERMER.has_point(pos):
			fermer()
			return
		for nom in ONGLETS:
			if onglet_rects[nom].has_point(pos):
				onglet = nom
		for f in fleches:
			if f[1].has_point(pos) and int(U.num(joueur, "points_a_distribuer")) > 0:
				joueur.distribuer_points(f[0])
				for c in CARACTERISTIQUES:
					if c[0] == f[0]:
						message = "+1 " + Caracteristiques.NOMS[c[1]]
				message_fin = Animations.temps() + 2
				break
