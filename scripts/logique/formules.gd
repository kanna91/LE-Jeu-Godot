class_name Formules
extends RefCounted
## Formules de dégâts du combat, partagées par la fiche des ennemis et l'équilibrage.

const TYPES_PHYSIQUES := ["tranchant", "perforant", "contondant"]
const TYPES_MAGIQUES := ["feu", "froid", "foudre", "arcane", "chaos", "ombre", "lumière"]
const TYPES_SPECIAUX := ["poison"]

const PLAFOND_CRITIQUE := 0.75
const PLAFOND_ESQUIVE := 0.60
const PLAFOND_PARADE := 0.75
const DEGATS_MAGIE_ESQUIVEE := 0.35

## Dés de chaque type de dégâts, les mêmes pour toutes les compétences et tous les sorts
## (les paliers des sorts n'y changent rien pour l'instant) : type -> [[nombre, faces], ...].
const DES_TYPES := {
	"tranchant": [[2, 6]], "perforant": [[1, 12]], "contondant": [[1, 10], [1, 2]],
	"feu": [[2, 6]], "froid": [[3, 4]], "foudre": [[1, 12]],
	"arcane": [[2, 6]], "chaos": [[3, 4]], "ombre": [[2, 6]],
	"lumière": [[3, 6]], "poison": [[1, 2]],
}
## Type de dégâts de chaque type d'arme (ses dés sont ceux du type).
const DES_ARMES := {"Lance": "perforant", "Epée": "tranchant", "Marteau": "contondant"}
## Caractéristique qui ajoute 1d2 de dégâts tous les 2 points (Caracteristiques.FACES_PAR_POINT, POINTS_PAR_DE), par type de dégâts
## (lumière : la plus forte de l'intelligence et de la sagesse ; poison : aucune).
const ELEMENTAIRES := ["feu", "froid", "foudre"]
const MAGIQUES_PURS := ["arcane", "ombre", "chaos"]


static func _arme(lanceur):
	return U.ga(lanceur, "arme_equipee", null) if lanceur != null else null


## Attaques liées à chaque type d'arme : seules elles profitent du dé bonus de l'arme
## (les sorts et les autres compétences gardent leurs propres dés).
const ATTAQUES_ARMES := {
	"Epée": ["Coup_d_epee", "Frenesie", "Frénésie"],  # nom de classe « Frenesie » (corrigé le 2026-11-09)
	"Lance": ["Coup_de_lance", "Balayage"],
	"Marteau": ["Coup_de_marteau", "Fracasser"],
}


## Vrai si la compétence est une attaque de l'arme que tient le lanceur (Coup d'épée, Frénésie...).
## Sans compétence (affichage des dés d'une arme), on considère que c'est une attaque de l'arme.
static func est_attaque_arme(lanceur, competence) -> bool:
	if competence == null:
		return true
	var type_arme = U.ga(_arme(lanceur), "type_arme", "")
	return U.ga(competence, "nom_classe", "") in ATTAQUES_ARMES.get(type_arme, [])


## Type de dégâts physiques de l'arme du lanceur ("" sans arme).
static func type_degats_arme(lanceur) -> String:
	return DES_ARMES.get(U.ga(_arme(lanceur), "type_arme", ""), "")


## Dé bonus d'une arme ({"faces", "type"}, ou {} si elle n'en a pas).
static func de_bonus(arme) -> Dictionary:
	var bonus = U.ga(arme, "de_bonus", null)
	return bonus if bonus is Dictionary and not bonus.is_empty() else {}


## Compétences à coups multiples (nombre_attaque > 1, comme Rafale de lance) : chaque coup lance
## DES_COUP_MULTIPLE au lieu des dés du type, avec MALUS_COUP_MULTIPLE dégâts en moins.
const DES_COUP_MULTIPLE := [[1, 6]]
const MALUS_COUP_MULTIPLE := 2

## Dés propres à chaque compétence (revue des dégâts de l'utilisateur, 2026-11-01) : nom de classe -> {type: dés}.
## Ils remplacent les dés du type (DES_TYPES), sans le malus des coups multiples (les dés sont ceux d'un coup ;
## Frénésie frappe 2 fois 4d2, Balayage 3d2 sur chaque cible). Le dé bonus d'une arme s'ajoute aux attaques de l'arme.
## Depuis le 2026-11-15 (demande de l'utilisateur : « une compétence est telle qu'elle est, pour tout le monde ») :
## une seule table pour le héros et les ennemis, plus de « palier plus bas » des ennemis. Les compétences que les
## ennemis avaient en version affaiblie sont des copies (Competences._copies : Coup_d_epee_mineur...), mêmes dés qu'avant.
const DES_COMPETENCES := {
	# Héros
	"Coup_d_epee": {"tranchant": [[6, 2]]}, "Frenesie": {"tranchant": [[4, 2]]},
	"Coup_de_marteau": {"contondant": [[6, 2]]}, "Fracasser": {"contondant": [[8, 2]]},
	"Coup_de_poing": {"contondant": [[4, 2]]}, "Enchainement": {"contondant": [[3, 2]]},
	"Coup_de_lance": {"perforant": [[6, 2]]}, "Balayage": {"perforant": [[3, 2]]},
	"Soin": {"lumière": [[20, 2]]},
	"Boule_de_feu": {"feu": [[8, 2]]}, "Givre": {"froid": [[8, 2]]}, "Eclair": {"foudre": [[4, 5]]},
	"Trait_arcanique": {"arcane": [[7, 2], [1, 4]]}, "Souffle_du_chaos": {"chaos": [[5, 2]], "feu": [[5, 2]]},
	"Murmure_des_ombres": {"ombre": [[8, 2]]},
	# Boule de Feu niv. 2 (Sorts.NIVEAU_2) : 8, 16,5 et 13,5 en moyenne
	"Tourment_du_feu": {"feu": [[4, 3]]}, "Brasier": {"feu": [[11, 2]]}, "Fumee": {"feu": [[9, 2]]},
	# Givre niv. 2 : 15, 12 (+ 4d2 par cran de Frisson) et 12 en moyenne
	"Etreinte_de_glace": {"froid": [[10, 2]]}, "Brise_glace": {"froid": [[8, 2]]}, "Armure_de_givre": {"froid": [[8, 2]]},
	# Éclair niv. 2 : 5 par éclair (3 à 6 éclairs), 1 à 38, 12 en moyenne
	"Orage": {"foudre": [[2, 4]]}, "Coup_de_tonnerre": {"foudre": [[1, 38]]}, "Surtension": {"foudre": [[8, 2]]},
	# Trait arcanique niv. 2 : 10, 14 (+ 2d3 par mana en plus) et 10 en moyenne
	"Rupture_arcanique": {"arcane": [[5, 3]]}, "Surcharge": {"arcane": [[7, 3]]}, "Marque_arcanique": {"arcane": [[5, 3]]},
	# Souffle du chaos niv. 2 : 24, et 14,5 en tout pour les 9 types de Cataclysme ; Lame du chaos n'a que les dés de son altération
	"Dechirure_du_chaos": {"chaos": [[16, 2]]},
	"Cataclysme": {"chaos": [[1, 4]], "arcane": [[1, 2]], "ombre": [[1, 2]], "feu": [[1, 2]], "froid": [[1, 2]], "foudre": [[1, 2]],
		"tranchant": [[1, 2]], "perforant": [[1, 2]], "contondant": [[1, 2]]},
	# Versions des ennemis (copies)
	"Coup_d_epee_mineur": {"tranchant": [[3, 2]]}, "Coup_de_lance_mineur": {"perforant": [[4, 2]]},
	"Boule_de_feu_mineure": {"feu": [[5, 2]]}, "Givre_mineur": {"froid": [[5, 2]]}, "Eclair_mineur": {"foudre": [[4, 3]]},
	# Ennemis
	"Tir": {"perforant": [[4, 2]]}, "Tir_precis": {"perforant": [[3, 2]]}, "Tir_empoisonne": {"perforant": [[3, 2]]},
	"Soin_mineur": {"lumière": [[7, 2]]}, "Recupe": {"lumière": [[3, 6]]},
	"Botte_secrete": {"tranchant": [[2, 2]]},  # 3d2 avec la Force du geôlier
	"Coup_de_gourdin": {"contondant": [[3, 2]]}, "Grand_coup_de_gourdin": {"contondant": [[5, 2]]},
	"Projectile_des_ombres": {"ombre": [[5, 2]]}, "Caresse_des_ombres": {"ombre": [[2, 2]]},
	"Enflammer": {"feu": [[5, 2]]}, "Silence": {"ombre": [[2, 2]]},
	"Rafale_de_lance": {"perforant": [[2, 2]]}, "Perforation": {"perforant": [[3, 2]]},
	"Coup_de_baton": {"contondant": [[2, 2]]}, "Trait_des_Ombres": {"ombre": [[5, 2]]},
	# Variantes d'ennemis (2026-12-28, DonneesEnnemis.VARIANTES)
	"Trait_arcanique_mineur": {"arcane": [[5, 2]]}, "Deflagration_arcanique": {"arcane": [[7, 2]]}, "Brulure_de_mana": {"arcane": [[3, 2]]},
	"Souffle_du_chaos_mineur": {"chaos": [[3, 2]], "feu": [[2, 2]]}, "Eruption_du_chaos": {"chaos": [[4, 2]], "feu": [[3, 2]]},
	"Fletrissure_du_chaos": {"chaos": [[3, 2]]}, "Voile_de_tenebres": {"ombre": [[3, 2]]},
	"Pic_de_glace": {"froid": [[5, 2]]}, "Decharge": {"foudre": [[4, 3]]},
	"Malediction_du_fetiche": {"ombre": [[3, 2]]}, "Envoutement": {"arcane": [[2, 2]]}, "Nuee_pestilentielle": {"chaos": [[2, 2]]},
	"Poupee_d_epingles": {"perforant": [[4, 2]]}, "Assaut_sauvage": {"perforant": [[3, 2]]}, "Double_tir": {"perforant": [[3, 2]]},
	"Double_coup_d_epee": {"tranchant": [[3, 2]]}, "Coup_de_bouclier": {"contondant": [[3, 2]]},
	# Attaques des créatures (2026-11-15, avant : dés fixes de Creatures, que l'éditeur ne pouvait pas changer).
	# Guerrier squelette à 6d2 : les dés que l'utilisateur pensait lui avoir donnés (demande du 2026-11-15).
	"Morsure": {"perforant": [[4, 2]]},
}
## Part des PV max de la cible ajoutée aux dégâts (ou aux soins) d'une compétence : nom -> {type: part}.
## Soin mineur : 7d2 + 15 % des PV max de la cible (2026-11-01). Un lanceur peut aussi avoir sa propre table
## ``pourcentage_pv_cible`` (Chevalier de la mort : +15 % en tranchant).
const PV_CIBLE_COMPETENCES := {"Soin_mineur": {"lumière": 0.15}}


## Dés propres de la compétence pour ce type ([] : ceux du type).
static func des_competence(lanceur, competence, type_degats: String) -> Array:
	if competence == null:
		return []
	# Dés réglés dans l'éditeur des compétences : {type : [nombre, faces]}, les mêmes pour tout le monde
	var regles = U.ga(competence, "des_degats", null)
	if regles is Dictionary and regles.get(type_degats) is Array and regles[type_degats].size() == 2:
		return [[int(regles[type_degats][0]), maxi(1, int(regles[type_degats][1]))]]
	var classe := String(U.ga(competence, "nom_classe", ""))
	var par_type = DES_COMPETENCES.get(classe, null)
	if par_type == null and DonneesEnnemis.base_de(classe) != "":
		par_type = DES_COMPETENCES.get(DonneesEnnemis.base_de(classe), null)  # nouvelle compétence de l'éditeur : dés de sa base
	if par_type == null:
		par_type = DES_COMPETENCES.get(Competences.originale(classe), null)  # copie sans dés à elle : ceux de l'originale
	if par_type is Dictionary and par_type.has(type_degats):
		return par_type[type_degats]
	return []


## Part des PV max de la cible ajoutée à ce type de dégâts (0 : aucune).
static func part_pv_cible(lanceur, competence, type_degats: String) -> float:
	var part := 0.0
	var propre = U.ga(lanceur, "pourcentage_pv_cible", null) if lanceur != null else null
	if propre is Dictionary:
		part += float(propre.get(type_degats, 0.0))
	if competence != null:
		part += float(PV_CIBLE_COMPETENCES.get(U.ga(competence, "nom_classe", ""), {}).get(type_degats, 0.0))
	# Part des PV max de la cible réglée dans l'éditeur des compétences (2026-11-06)
	var regle = U.ga(competence, "pv_max_cible", null) if competence != null else null
	if regle is Dictionary:
		part += float(regle.get(type_degats, 0.0))
	return part


## Dégâts (ou soins) en plus, en part des PV max de la cible.
static func bonus_pv_cible(lanceur, competence, cible, type_degats: String, en_moyenne := true) -> float:
	if cible == null:
		return 0.0
	return part_pv_cible(lanceur, competence, type_degats) * U.num(cible, "points_de_vie_max") + bonus_frisson(lanceur, competence, cible, type_degats, en_moyenne) \
		+ bonus_codex(lanceur, competence, cible, type_degats, en_moyenne)


## Codex de chair : +1d2 par palier contre cette sorte d'ennemi, une fois par utilisation comme les autres bonus.
static func bonus_codex(lanceur, competence, cible, type_degats: String, en_moyenne := true) -> float:
	var n := Codex.palier(lanceur, cible) if type_degats != "lumière" else 0
	if n == 0:
		return 0.0
	return (moyenne([[n, 2]]) if en_moyenne else float(jet([[n, 2]]))) * part_bonus(competence, type_degats) * pourcentage(lanceur, type_degats)


## Brise-glace : dés de froid ajoutés par cran de Frisson de la cible (« degats_par_frisson » de la compétence, [nombre, faces]).
static func bonus_frisson(lanceur, competence, cible, type_degats: String, en_moyenne := true) -> float:
	var par_cran = U.ga(competence, "degats_par_frisson", null)
	if type_degats != "froid" or not par_cran is Array:
		return 0.0
	var des := [[int(par_cran[0]) * Alterations.crans_de_froid(cible), int(par_cran[1])]]
	return (moyenne(des) if en_moyenne else float(jet(des))) * pourcentage(lanceur, "froid")


static func est_coup_multiple(competence) -> bool:
	return competence != null and U.num(competence, "nombre_attaque") > 1


## Dés lancés pour un type de dégâts d'une compétence : ceux du type (1d6 pour un coup multiple), plus
## le dé bonus de l'arme quand il est du même type que l'arme, que le coup fait ce type et que c'est
## une attaque de l'arme (est_attaque_arme). Les mêmes pour le héros et les ennemis (2026-11-15 : plus de palier
## plus bas pour les ennemis).
static func des_type(lanceur, type_degats: String, competence = null) -> Array:
	var fixes = U.ga(lanceur, "des_fixes", null) if lanceur != null else null
	if fixes is Dictionary and fixes.has(type_degats):
		return fixes[type_degats]  # dés imposés (Chevalier de la mort, hors de l'éditeur), sans dé d'arme
	var propres := des_competence(lanceur, competence, type_degats)
	var des: Array = propres
	if propres.is_empty():
		des = DES_COUP_MULTIPLE if est_coup_multiple(competence) else DES_TYPES.get(type_degats, [])
	return des + des_ajoutes(lanceur, type_degats, competence)


## Dés que l'arme du lanceur ajoute à ce type de dégâts : son dé bonus, puis ses améliorations (armurier, alchimiste, enchanteur,
## 2026-11-09), seulement pour la bonne compétence.
static func des_ajoutes(lanceur, type_degats: String, competence = null) -> Array:
	var fixes = U.ga(lanceur, "des_fixes", null) if lanceur != null else null
	if fixes is Dictionary and fixes.has(type_degats):
		return []
	var des := []
	var bonus := de_bonus(_arme(lanceur))
	if (not bonus.is_empty() and bonus["type"] == type_degats and type_degats_arme(lanceur) == type_degats
			and est_attaque_arme(lanceur, competence)):
		des.append([1, bonus["faces"]])
	return des + AmeliorationsArmes.des(lanceur, competence, type_degats)


## Dé bonus d'un autre type que l'arme, déclenché par une attaque de l'arme :
## [type, faces], ou [] (pas de dé bonus, ou dé du même type, déjà compté dans des_type).
static func de_bonus_autre_type(lanceur, types_competence: Array, competence = null) -> Array:
	if lanceur != null and U.ga(lanceur, "des_fixes", null) is Dictionary:
		return []
	var type_arme := type_degats_arme(lanceur)
	if type_arme == "" or not (type_arme in types_competence) or not est_attaque_arme(lanceur, competence):
		return []
	var bonus := de_bonus(_arme(lanceur))
	if bonus.is_empty() or bonus["type"] == type_arme:
		return []
	return [bonus["type"], bonus["faces"]]


static func jet(des: Array) -> int:
	var total := 0
	for d in des:
		for i in d[0]:
			total += randi_range(1, d[1])
	return total


static func moyenne(des: Array) -> float:
	var total := 0.0
	for d in des:
		total += d[0] * (d[1] + 1) / 2.0
	return total


## « 1d10 + 1d2 » pour une liste de dés.
static func texte(des: Array) -> String:
	var morceaux := []
	for d in des:
		morceaux.append("%dd%d" % [d[0], d[1]])
	return " + ".join(morceaux)


## Dés d'un type d'arme en texte (chaîne vide pour un type inconnu).
static func texte_des(type_arme) -> String:
	return texte(DES_TYPES.get(DES_ARMES.get(type_arme, ""), []))


## Points de la caractéristique du type (arrondis en dessous : une altération peut en donner une part) : force
## (physique), sagesse (feu, froid, foudre), intelligence (arcane, ombre, chaos), la plus forte des deux (lumière).
## Chacun ajoute 1d2 de dégâts par coup (2026-11-02 ; +2 fixes avant, +1 tous les 2 points avant le 2026-10-29) :
## voir des_caracteristique, lancés avec les dés de la compétence (valeur_jet).
static func bonus_caracteristique(lanceur, type_degats: String) -> int:
	var valeur := 0.0
	if type_degats in TYPES_PHYSIQUES:
		valeur = U.num(lanceur, "force")
	elif type_degats in ELEMENTAIRES:
		valeur = U.num(lanceur, "sagesse")
	elif type_degats in MAGIQUES_PURS:
		valeur = U.num(lanceur, "intelligence")
	elif type_degats == "lumière":
		valeur = maxf(U.num(lanceur, "intelligence"), U.num(lanceur, "sagesse"))
	return floori(valeur)


## Dés ajoutés par la caractéristique du type : 1d2 tous les 2 points ([] sous 2 points).
static func des_caracteristique(lanceur, type_degats: String) -> Array:
	var points := bonus_caracteristique(lanceur, type_degats) if lanceur != null else 0
	var n := floori(points / float(Caracteristiques.POINTS_PAR_DE))
	return [[n, Caracteristiques.FACES_PAR_POINT]] if n > 0 else []


## Pourcentages de dégâts (les « modificateurs ») : celui du groupe (physique ; magique pour l'arcane, l'ombre, le chaos
## et la lumière ; élémentaire pour le feu, le froid et la foudre, séparé du magique depuis le 2026-10-30), puis celui du type.
static func pourcentage(lanceur, type_degats: String) -> float:
	var p: float = U.ga(lanceur, "pourcentage_degats_" + type_degats, 1)
	if type_degats in TYPES_PHYSIQUES:
		p *= U.ga(lanceur, "pourcentage_degats_physique", 1)
	elif type_degats in ELEMENTAIRES:
		p *= U.ga(lanceur, "pourcentage_degats_elementaire", 1)
	elif type_degats != "poison":
		p *= U.ga(lanceur, "pourcentage_degats_magique", 1)
	return p


## Dégâts plats d'un type : ceux du type plus ceux de son groupe (physiques, magiques ou élémentaires).
static func degats_plats(lanceur, type_degats: String) -> float:
	var plats := U.num(lanceur, "degats_" + type_degats)
	if type_degats in TYPES_PHYSIQUES:
		plats += U.num(lanceur, "degats_physique")
	elif type_degats in ELEMENTAIRES:
		plats += U.num(lanceur, "degats_elementaire")
	elif type_degats in MAGIQUES_PURS:
		plats += U.num(lanceur, "degats_magique")
	return plats


## Dégâts d'un type pour un jet donné (dés de la caractéristique compris) : (jet + dégâts plats) × pourcentages.
## Dégâts plats : ceux du type, plus ceux de son groupe (dégâts physiques, magiques ou élémentaires des objets).
static func base_degats(lanceur, type_degats: String, valeur_jet: float, part_plats := 1.0) -> float:
	var plats := degats_plats(lanceur, type_degats) * part_plats
	return maxf(0, (valeur_jet + plats) * pourcentage(lanceur, type_degats))


## Jet (ou sa moyenne) d'un type de dégâts pour une compétence : ses dés plus 1d2 tous les 2 points de la caractéristique
## du type, malus des coups multiples compris.
static func valeur_jet(lanceur, competence, type_degats: String, en_moyenne := false) -> float:
	var des := des_type(lanceur, type_degats, competence)
	var carac := des_caracteristique(lanceur, type_degats)
	# Les dés de l'arme et de ses améliorations, ajoutés à la fin par des_type, sont un bonus : une seule fois par utilisation
	var ajoutes := des_ajoutes(lanceur, type_degats, competence)
	des = des.slice(0, des.size() - ajoutes.size())
	var valeur: float = (moyenne(ajoutes) if en_moyenne else float(jet(ajoutes))) * part_par_coup(competence)
	var surcharge = U.ga(competence, "surcharge", null) if competence != null else null
	if surcharge is Dictionary and U.num(competence, "mana_en_plus") > 0:  # mana dépensé en plus pendant ce lancer (Combat.lancer)
		des = des + [[int(surcharge["des"][0]) * int(competence.mana_en_plus), int(surcharge["des"][1])]]
	valeur += moyenne(des) if en_moyenne else float(jet(des))
	valeur += (moyenne(carac) if en_moyenne else float(jet(carac))) * part_bonus(competence, type_degats)
	var arc = U.ga(competence, "arc", null) if competence != null else null
	if arc is Dictionary and (en_moyenne or randf() < arc["chance"]):  # arc d'Éclair
		valeur += moyenne([arc["des"]]) * arc["chance"] if en_moyenne else float(jet([arc["des"]]))
	var malus := est_coup_multiple(competence) and des_competence(lanceur, competence, type_degats).is_empty()
	return valeur - (MALUS_COUP_MULTIPLE if malus else 0) + degats_fixes(competence, type_degats)


## Règle de l'utilisateur (2026-12-29) : les bonus de dégâts (caractéristique, dégâts plats de l'équipement, dés d'enchantement) comptent
## une seule fois par utilisation, sorts comme attaques de l'arme. Ici, la part que prend le coup en cours : à 3 coups (Orage, Rafale de
## lance) un tiers à chacun, à 2 coups (Frénésie, Enchaînement) la moitié ; rien aux coups en plus. Les pourcentages multiplient tous les dégâts.
static func part_par_coup(competence) -> float:
	if competence == null:
		return 1.0
	var n := maxi(1, int(U.num(competence, "nombre_attaque")))
	return 1.0 / n if U.num(competence, "coup_en_cours") < n else 0.0


## Part de la caractéristique et des dégâts plats que prend ce type de dégâts : un sort à plusieurs types ne la donne qu'à son premier.
static func part_bonus(competence, type_degats: String) -> float:
	var types = U.ga(competence, "type_degats", null) if competence != null else null
	if types is Array and types.size() > 1 and type_degats in types and type_degats != types[0]:
		return 0.0
	return part_par_coup(competence)


## Dégâts moyens d'une utilisation, coup par coup, avant réduction (sans les soins) : les éclairs en plus d'Orage n'ont pas de bonus.
static func degats_utilisation(lanceur, competence, cible) -> float:
	var n := maxi(1, int(U.num(competence, "nombre_attaque")))
	var total := 0.0
	for cas in [[0, n], [n, coups_moyens(competence) - n]]:
		if cas[1] <= 0:
			continue
		competence.set("coup_en_cours", cas[0])
		for e in estimer_degats(lanceur, competence, cible):
			if e[2] >= 0:
				total += e[1] * cas[1]
	competence.set("coup_en_cours", 0)
	return total


## Nombre de coups moyen d'une utilisation : chaque coup d'Orage peut en déclencher un autre (« coups_en_plus » : chance, max).
static func coups_moyens(competence) -> float:
	var n := int(U.num(competence, "nombre_attaque"))
	var plus = U.ga(competence, "coups_en_plus", null)
	if not plus is Dictionary:
		return float(n)
	return _coups_attendus(n, 0, plus)


static func _coups_attendus(reste: int, faits: int, plus: Dictionary) -> float:
	if reste <= 0 or faits >= int(plus["max"]):
		return 0.0
	return 1.0 + plus["chance"] * _coups_attendus(reste, faits + 1, plus) + (1.0 - plus["chance"]) * _coups_attendus(reste - 1, faits + 1, plus)


## Dégâts fixes d'un type ajoutés au jet (éditeur des compétences, 2026-11-06).
static func degats_fixes(competence, type_degats: String) -> float:
	var regle = U.ga(competence, "degats_fixes", null) if competence != null else null
	return float(regle.get(type_degats, 0.0)) if regle is Dictionary else 0.0


## Multiplicateur final des dégâts d'une compétence (éditeur des compétences, 2026-11-06 ; 1 par défaut). L'ancien
## « multiplicateur_degats » n'est plus lu par le combat depuis les dés (2026-11-01) : il ne sert qu'à la valeur.
static func facteur_degats(competence) -> float:
	if competence == null:
		return 1.0
	return float(U.ga(competence, "facteur_degats", 1.0))


## Dégâts d'un dé bonus d'un autre type : le jet × pourcentages du type.
static func base_de_bonus(lanceur, type_degats: String, valeur_jet: float) -> float:
	return valeur_jet * pourcentage(lanceur, type_degats)


static func esquive(cible) -> float:
	return minf(U.num(cible, "chance_esquive"), PLAFOND_ESQUIVE)


static func parade(cible) -> float:
	return minf(U.num(cible, "chance_de_parer"), PLAFOND_PARADE)


## Chance de toucher, bornée entre 0,10 et 1.
static func chance_toucher(lanceur, competence, cible) -> float:
	var bonus = U.ga(competence, "bonus_toucher", 0) if competence != null else 0
	return minf(1.0, maxf(0.10, lanceur.chance_de_toucher + bonus - esquive(cible) / 2.0))


## Part moyenne des dégâts infligés, compte tenu des coups ratés (la magie ne s'esquive pas).
static func facteur_toucher(lanceur, competence, cible) -> float:
	var p := chance_toucher(lanceur, competence, cible)
	if U.ga(competence, "type_attaque", null) == "magique":
		return p + (1 - p) * DEGATS_MAGIE_ESQUIVEE
	return p


## [chance, multiplicateur] de coup critique d'un lanceur pour un type de dégâts (2026-10-29) :
## physique (et brut) : critique physique (dextérité) ; arcane, ombre, chaos : critique magique (intelligence) ;
## feu, froid, foudre : critique élémentaire (sagesse) ; lumière : celui de la plus forte des deux ; poison : jamais.
## Magique et élémentaire ont le même multiplicateur (``degats_critique_magiques``).
static func stats_critique(lanceur, type_degats) -> Array:
	if type_degats == "poison":
		return [0.0, 1.0]
	if type_degats in TYPES_PHYSIQUES + ["brut"] or not U.ha(lanceur, "degats_critique_magiques"):
		return [lanceur.chance_de_coup_critique, lanceur.degats_critique]
	var elementaire: bool = type_degats in ELEMENTAIRES
	if type_degats == "lumière":
		elementaire = U.num(lanceur, "sagesse") > U.num(lanceur, "intelligence")
	var chance := U.num(lanceur, "chance_de_coup_critique_elementaire" if elementaire else "chance_de_coup_critique_magique")
	return [chance, lanceur.degats_critique_magiques]


## Bonus en pourcentage de la compétence pour un type de dégâts (« +x % de dégâts de foudre », table
## ``pourcentage_types``, vide depuis la suppression des améliorations le 2026-11-03) : ne joue que sur les dégâts de ce type que la compétence inflige déjà.
static func pourcentage_competence(competence, type_degats: String) -> float:
	var table = U.ga(competence, "pourcentage_types", null) if competence != null else null
	return 1.0 + (float(table.get(type_degats, 0.0)) if table is Dictionary else 0.0)


## Dégâts d'un type de la compétence pour un jet donné (bonus en pourcentage de la compétence compris).
static func degats_competence(lanceur, competence, type_degats: String, valeur_jet: float) -> float:
	return base_degats(lanceur, type_degats, valeur_jet, part_bonus(competence, type_degats)) * pourcentage_competence(competence, type_degats) * facteur_degats(competence)


## Dégâts moyens d'un type de la compétence, avant réduction.
static func degats_bruts(lanceur, competence, type_degats: String) -> float:
	return degats_competence(lanceur, competence, type_degats, valeur_jet(lanceur, competence, type_degats, true))


## Estimation des dégâts d'une compétence sur une cible, type par type :
## [[type, dégâts avant réduction, dégâts subis], ...] (soins : subis négatifs).
## Conversion de dégâts (effet unique des objets, décision de l'utilisateur, 2026-11-15) : attribut
## « talent_conversion__<de>__<vers> » = part des dés du type <de> qui deviennent du type <vers> (0,25 à 1).
## Le coup se calcule comme avant (dés de la compétence, de la caractéristique d'origine, dégâts plats, %), puis la
## part convertie est envoyée dans le nouveau type (ses défenses, ses faiblesses). Le brut (aucune défense) n'est
## qu'un type d'arrivée, à 25 % au plus (utilisateur : « beaucoup trop puissant » au-delà).
const PREFIXE_CONVERSION := "talent_conversion__"
const TYPES_CONVERSION := ["tranchant", "perforant", "contondant", "feu", "froid", "foudre", "ombre", "chaos", "arcane"]
const CIBLES_CONVERSION := TYPES_CONVERSION + ["brut"]
const PART_MAX_CONVERSION := {"brut": 0.25}
const NOMS_DEGATS := {"tranchant": "tranchants", "perforant": "perforants", "contondant": "contondants",
	"feu": "de feu", "froid": "de froid", "foudre": "de foudre", "ombre": "d'ombre", "chaos": "de chaos", "arcane": "d'arcane",
	"brut": "bruts"}


## Conversions du type ``type_degats`` d'une compétence : [[type d'arrivée, part du coup], ...]. La part suit les dés :
## nombre de dés × pourcentage, arrondi au plus proche, au moins 1 dé (6d2 à 25 % : 2 dés sur 6 ; 3d2 à 25 % : 1 sur 3).
static func conversions(lanceur, competence, type_degats: String) -> Array:
	if lanceur == null or not (type_degats in TYPES_CONVERSION):
		return []
	var cles: Array = []
	if lanceur is Dictionary:
		cles = lanceur.keys()
	elif lanceur is Object and lanceur.has_method("attributs"):
		cles = lanceur.attributs()
	var parts := {}
	for attribut in cles:
		var a := String(attribut)
		if not a.begins_with(PREFIXE_CONVERSION):
			continue
		var morceaux := a.substr(PREFIXE_CONVERSION.length()).split("__")
		if morceaux.size() != 2 or morceaux[0] != type_degats or not (morceaux[1] in CIBLES_CONVERSION):
			continue
		var part := clampf(U.num(lanceur, a), 0.0, 1.0)
		if part > 0 and morceaux[1] != type_degats:
			parts[morceaux[1]] = minf(PART_MAX_CONVERSION.get(morceaux[1], 1.0), parts.get(morceaux[1], 0.0) + part)
	if parts.is_empty():
		return []
	var n := 0
	for d in des_type(lanceur, type_degats, competence) + des_caracteristique(lanceur, type_degats):
		if d[1] > 12:  # gros dé unique de la foudre (1d17, 1d38) : part exacte, sinon un seul dé partirait tout entier
			n = 0
			break
		n += int(d[0])
	var resultat := []
	var reste := 1.0
	for vers in parts:
		var fraction: float = parts[vers]
		if n > 0:
			fraction = maxi(1, roundi(n * fraction)) / float(n)
		# le plafond du brut passe avant l'arrondi aux dés (3d2 : 25 %, pas 1 dé sur 3)
		fraction = minf(minf(fraction, PART_MAX_CONVERSION.get(vers, 1.0)), reste)
		if fraction <= 0:
			break
		reste -= fraction
		resultat.append([vers, fraction])
	return resultat


## Texte d'une conversion (« 50 % des dégâts tranchants deviennent des dégâts de feu »), ou "" si ce n'en est pas une.
static func texte_conversion(attribut: String, valeur) -> String:
	if not attribut.begins_with(PREFIXE_CONVERSION):
		return ""
	var morceaux := attribut.substr(PREFIXE_CONVERSION.length()).split("__")
	if morceaux.size() != 2:
		return ""
	return "%s %% des dégâts %s deviennent des dégâts %s" % [U.g(U.arrondi(float(valeur) * 100, 1)),
		NOMS_DEGATS.get(morceaux[0], morceaux[0]), NOMS_DEGATS.get(morceaux[1], morceaux[1])]


## Applique les conversions à des coups [[type, dégâts], ...] (types de la compétence seulement) : la part convertie
## rejoint le coup du type d'arrivée s'il existe déjà, sinon devient un coup à part.
static func convertir_coups(lanceur, competence, coups: Array, types_competence: Array) -> Array:
	var resultat := []
	var vides := []  # types entièrement convertis : retirés
	for c in coups:
		resultat.append([c[0], c[1]])
	for c in coups:
		var t: String = c[0]
		if not (t in types_competence):
			continue
		var liste := conversions(lanceur, competence, t)
		var total := 0.0
		for conv in liste:
			total += conv[1]
		if total >= 1.0 - 1e-9:
			vides.append(t)
		for conv in liste:
			var montant: float = float(c[1]) * conv[1]
			for r in resultat:
				if r[0] == t:
					r[1] -= montant
					break
			var trouve := false
			for r in resultat:
				if r[0] == conv[0]:
					r[1] += montant
					trouve = true
					break
			if not trouve:
				resultat.append([conv[0], montant])
	return resultat.filter(func(r): return not (r[0] in vides and r[1] <= 1e-6))


static func estimer_degats(lanceur, competence, cible, arrondi := true) -> Array:
	var resultats := []
	var mult_alterations := (Alterations.modificateur_degats(lanceur, cible)
		* Talents.multiplicateur_degats(lanceur, cible) * Talents.facteur_reduction(cible))
	var pen_res = U.ga(lanceur, "penetration_resistance", 0) + U.ga(competence, "penetration_resistance", 0)
	var pen_arm = U.ga(lanceur, "penetration_armure", 0) + U.ga(competence, "penetration_armure", 0)
	var types = U.ga(competence, "type_degats", null)
	if types == null:
		types = []
	var bonus := de_bonus_autre_type(lanceur, types, competence)
	var a_estimer := []
	var en_plus := {}  # types ajoutés par les améliorations de l'arme (AmeliorationsArmes.types_en_plus)
	for ep in AmeliorationsArmes.types_en_plus(lanceur, competence):
		en_plus[ep[0]] = ep[1]
	for t in types + ([bonus[0]] if not bonus.is_empty() else []) + en_plus.keys():
		if not (t in a_estimer):
			a_estimer.append(t)  # chaque type une seule fois (le dé bonus s'ajoute au même type)
	var avant := []
	for type_degats in a_estimer:
		if not (type_degats in TYPES_PHYSIQUES + TYPES_MAGIQUES + TYPES_SPECIAUX):
			continue
		var brut := degats_bruts(lanceur, competence, type_degats) if type_degats in types else 0.0
		if type_degats in types:
			brut += bonus_pv_cible(lanceur, competence, cible, type_degats)
		if not bonus.is_empty() and type_degats == bonus[0]:
			brut += base_de_bonus(lanceur, type_degats, (bonus[1] + 1) / 2.0) * part_par_coup(competence)
		if en_plus.has(type_degats):
			brut += base_de_bonus(lanceur, type_degats, moyenne(en_plus[type_degats])) * part_par_coup(competence)
		avant.append([type_degats, brut])
	for coup in convertir_coups(lanceur, competence, avant, types):
		var type_degats: String = coup[0]
		var brut: float = coup[1]
		if type_degats == "lumière":
			brut *= Alterations.multiplicateur_soins(cible)
			var soin = brut + brut * pen_res * 0.02
			resultats.append([type_degats, brut, -(ceilf(soin) if arrondi else soin)])
			continue
		brut *= mult_alterations
		brut = maxf(0.0, brut - Codex.palier(cible, lanceur) * part_bonus(competence, type_degats))  # Codex de chair
		var pen_arm_type = pen_arm + Talents.ignore_armure(lanceur, cible) if type_degats in TYPES_PHYSIQUES else 0
		var subis := Degats.degats_subis(cible, type_degats, brut, pen_arm_type, pen_res)
		resultats.append([type_degats, brut, ceilf(subis) if arrondi else subis])
	return resultats
