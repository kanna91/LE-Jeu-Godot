class_name DonneesEnnemis
extends RefCounted
## Données des ennemis modifiables dans l'éditeur (2026-11-04, demande de l'utilisateur : « assigner et façonner les
## compétences et les altérations qui y sont associées, les distribuer aux ennemis ; le gestionnaire de l'IA ; leur
## butin, avec la liste de tous les objets du jeu »). Menu Données › Ennemis de l'éditeur de zones (F4,
## EditeurEnnemis).
##
## ``donnees/ennemis.json`` : pour chaque sorte d'ennemi (SORTES) :
## - « pv » : [min, max] au premier étage (par pas de 10 : Gobelin.bornes_endurance) ;
## - « taille » : 1 = normale (taille_de, 2026-11-15) ;
## - « degats » : 1 = normaux, multiplie tous ses dégâts (variantes, 2026-12-28) ;
## - « vue », « ouie » : 1 = normales (Perceptions, 2026-12-28) ;
## - butin du jeu, réglable depuis le 2026-11-15 (demande de l'utilisateur ; avant, en dur dans Fouille, Rencontres et
##   Aventure) : « fouille » (corps fouillé après le combat, un seul tirage pour le groupe, avec la table de son premier
##   membre : poids « rien » / « or » / « objet », or « or_min » à « or_max »), « fouille_par_membre » (butins, même
##   format que « butin », tirés pour chaque membre de cette sorte quand on fouille : la viande des loups),
##   « pacifique_tue » et « pacifique_epargne » (or_min, or_max, chances en % de potion et d'équipement ; table du premier
##   membre), « elite_objet » (chance en % qu'une élite lâche un équipement à sa mort) ;
## - « competences » : noms de classe des compétences qu'il connaît (Competences) ;
## - « ia » : règles jouées dans l'ordre, la première qui passe est jouée : {« competence », « chance » (%),
##   « si » : [[condition, valeur], ...] (toutes vraies), « cible » : « auto » ou « allie_blesse »}. Si aucune ne passe :
##   son attaque de secours (Ennemis.ATTAQUES_DE_SECOURS) ;
## - « butin » : objets lâchés à sa mort, chacun avec sa « chance » (%) : même format que le butin posé dans une
##   salle (Fouille.ramasser : catégorie, objet, potion, quantité, rang).
## ``donnees/competences_editees.json`` : {« competences » : {nom de classe : réglages qui remplacent ceux de la
## compétence, « base » pour une nouvelle compétence copiée d'une autre}, « alterations » : {nom : {« duree »,
## « cumul_max »}}}. Les réglages s'appliquent tels quels, après la normalisation (ValeurCompetences) : ce qui est
## réglé est ce qui est joué. Ils valent aussi pour le héros quand il a la même compétence.
##
## Les valeurs par défaut (defaut()) sont celles du jeu avant l'éditeur : PV du 2026-11-04, compétences des gobelins
## (ancien Gobelin.definir_competence_gobelin) et IA (ancien Ennemis.mecanique_ennemis, traduite en règles).

const FICHIER := "res://donnees/ennemis.json"
const FICHIER_COMPETENCES := "res://donnees/competences_editees.json"
## Variantes d'une classe (2026-12-28, demande de l'utilisateur) : sous-classe (image, animations, faiblesses) → sortes qui ont leurs PV,
## dégâts, compétences et IA. Une présence ou un ennemi garde les deux : « sous_classe » et « variante » (sorte_de). La première sert
## quand aucune n'est précisée. Guerriers : équilibré, enragé (frappe fort, fragile), cuirassé (solide, frappe moins fort).
const VARIANTES := {
	"lancier": ["lancier", "lancier_agressif", "lancier_solide"],
	"archer": ["archer", "archer_agressif", "archer_solide"],
	"sorcier": ["sorcier_ombre", "sorcier_arcane", "sorcier_chaos"],
	"feticheur": ["feticheur_maudisseur", "feticheur_envouteur", "feticheur_pestifere"],
	"chaman": ["chaman_feu", "chaman_foudre", "chaman_froid"],
	"guerrier_squelette": ["guerrier_squelette", "guerrier_squelette_agressif", "guerrier_squelette_solide"],
	"mage_squelette": ["mage_squelette_ombre", "mage_squelette_arcane", "mage_squelette_chaos"],
	"elementaliste_squelette": ["elementaliste_squelette_feu", "elementaliste_squelette_foudre", "elementaliste_squelette_froid"],
}
## Dégâts des variantes de guerriers (1 = normaux), réglables dans l'éditeur (« degats » de la sorte).
## Écarts légers (demande de l'utilisateur : « ce sont les mêmes monstres avec de légères variantes », combats pas plus longs).
const DEGATS_VARIANTES := {"lancier_agressif": 1.2, "lancier_solide": 1.15, "archer_agressif": 1.05}
## Force de chaque sorte (0 sinon), réglable dans l'éditeur (« force ») : +1d2 aux coups physiques tous les 2 points, comme pour le héros
## (demande de l'utilisateur, 2026-12-29 : une seule attaque aux dés les plus faibles, la Force fait la différence entre les ennemis).
const FORCES := {"combattant": 2, "squelette": 2, "guerrier_squelette": 6, "guerrier_squelette_agressif": 6, "guerrier_squelette_solide": 6}
const PV_VARIANTES := {
	"lancier": [60, 70],
	"archer": [60, 70],
	"lancier_agressif": [55, 65],
	"archer_agressif": [55, 65],
	"lancier_solide": [65, 75],
	"archer_solide": [65, 75],
	"guerrier_squelette": [80, 80],
	"guerrier_squelette_agressif": [70, 70],
	"guerrier_squelette_solide": [90, 90],
}
## Sortes réglables. Combattant : retiré du hasard (zones.json, « retires ») mais son IA sert au geôlier.
const SORTES := ["lancier", "lancier_agressif", "lancier_solide", "archer", "archer_agressif", "archer_solide", "sorcier_ombre", "sorcier_arcane", "sorcier_chaos", "feticheur_maudisseur", "feticheur_envouteur", "feticheur_pestifere", "chaman_feu", "chaman_foudre", "chaman_froid", "loup", "squelette", "guerrier_squelette", "guerrier_squelette_agressif", "guerrier_squelette_solide", "mage_squelette_ombre", "mage_squelette_arcane", "mage_squelette_chaos", "elementaliste_squelette_feu", "elementaliste_squelette_foudre", "elementaliste_squelette_froid", "squelette_invoque", "combattant", "defenseur"]
const NOMS := {
	"lancier": "Gobelin lancier",
	"lancier_agressif": "Gobelin lancier enragé",
	"lancier_solide": "Gobelin lancier cuirassé",
	"archer": "Gobelin archer",
	"archer_agressif": "Gobelin archer enragé",
	"archer_solide": "Gobelin archer cuirassé",
	"sorcier_ombre": "Gobelin sorcier de l'ombre",
	"sorcier_arcane": "Gobelin sorcier des arcanes",
	"sorcier_chaos": "Gobelin sorcier du chaos",
	"feticheur_maudisseur": "Gobelin féticheur maudisseur",
	"feticheur_envouteur": "Gobelin féticheur envoûteur",
	"feticheur_pestifere": "Gobelin féticheur pestiféré",
	"chaman_feu": "Gobelin chaman du feu",
	"chaman_foudre": "Gobelin chaman de la foudre",
	"chaman_froid": "Gobelin chaman du froid",
	"loup": "Loup",
	"squelette": "Squelette",
	"guerrier_squelette": "Guerrier squelette",
	"guerrier_squelette_agressif": "Guerrier squelette enragé",
	"guerrier_squelette_solide": "Guerrier squelette cuirassé",
	"mage_squelette_ombre": "Mage squelette de l'ombre",
	"mage_squelette_arcane": "Mage squelette des arcanes",
	"mage_squelette_chaos": "Mage squelette du chaos",
	"elementaliste_squelette_feu": "Élémentaliste squelette du feu",
	"elementaliste_squelette_foudre": "Élémentaliste squelette de la foudre",
	"elementaliste_squelette_froid": "Élémentaliste squelette du froid",
	"squelette_invoque": "Squelette invoqué",
	"combattant": "Gobelin combattant (retiré, sert au geôlier)",
	"defenseur": "Gobelin défenseur (retiré)",
}
## Conditions des règles d'IA : nom → texte (… : une valeur à choisir).
const CONDITIONS := {
	"toujours": "Toujours",
	"soi_blesse": "Il est sous la moitié de ses PV (et pas encore soigné)",
	"allie_blesse": "Un allié (ou lui) est sous la moitié de ses PV",
	"a_des_allies": "Il a au moins un allié vivant",
	"heros_sans": "Le héros n'a pas l'altération…",
	"heros_avec": "Le héros a l'altération…",
	"soi_sans": "Il n'a pas l'altération…",
	"groupe_sans": "Aucun ennemi n'a l'altération…",
	"groupe_avec": "Un ennemi a l'altération…",
	"heros_sans_ses_alterations": "Le héros n'a pas déjà toutes les altérations de la compétence",
	"mana_au_moins": "Il a au moins … mana",
	"invocations_moins_de": "Il a moins de … squelettes invoqués en vie",
}
const CONDITIONS_A_ALTERATION := ["heros_sans", "heros_avec", "soi_sans", "groupe_sans", "groupe_avec"]
const CONDITIONS_A_NOMBRE := ["mana_au_moins", "invocations_moins_de"]
const CIBLES := {"auto": "Cible automatique", "allie_blesse": "L'allié le plus blessé"}
## Réglages d'une compétence modifiables dans l'éditeur.
const CHAMPS_COMPETENCE := ["nom", "description", "cout_mana", "cout_action", "nombre_cible", "nombre_attaque",
	"type_degats", "multiplicateur_degats", "type_alteration", "duree_bonus", "facteur_degats", "des_degats", "degats_fixes",
	"pv_max_cible"]

## Compétences par défaut de chaque sorte (ancien Gobelin.definir_competence_gobelin ; créatures : leur attaque, une
## compétence à part depuis le 2026-11-15, avant une copie renommée de Coup_d_epee à dés fixes faite par Creatures).
const COMPETENCES_DEFAUT := {
	"combattant": ["Coup_d_epee_mineur", "Botte_secrete", "Cri_de_guerre"],
	"lancier": ["Coup_d_epee_mineur", "Botte_secrete", "Cri_de_guerre", "Coup_de_lance_mineur", "Rafale_de_lance", "Perforation"],
	"archer": ["Coup_d_epee_mineur", "Botte_secrete", "Cri_de_guerre", "Tir", "Tir_precis", "Tir_empoisonne", "Précision"],
	"defenseur": ["Coup_d_epee_mineur", "Botte_secrete", "Cri_de_guerre", "Coup_de_gourdin", "Grand_coup_de_gourdin", "Protection"],
	"loup": ["Morsure"],
	"squelette": ["Coup_d_epee_mineur"],
	"guerrier_squelette": ["Coup_d_epee_mineur"],
	"lancier_agressif": ["Assaut_sauvage", "Coup_de_lance_mineur", "Perforation", "Rafale_de_lance"],
	"lancier_solide": ["Coup_de_bouclier", "Coup_de_lance_mineur", "Perforation", "Rafale_de_lance"],
	"archer_agressif": ["Double_tir", "Précision", "Tir", "Tir_precis", "Tir_empoisonne"],
	"archer_solide": ["Tir_precis", "Précision", "Tir", "Tir_empoisonne"],
	"sorcier_ombre": ["Voile_de_tenebres", "Trait_des_Ombres", "Projectile_des_ombres", "Coup_de_baton"],
	"sorcier_arcane": ["Brulure_de_mana", "Deflagration_arcanique", "Trait_arcanique_mineur", "Coup_de_baton"],
	"sorcier_chaos": ["Fletrissure_du_chaos", "Eruption_du_chaos", "Souffle_du_chaos_mineur", "Coup_de_baton"],
	"feticheur_maudisseur": ["Malediction_du_fetiche", "Caresse_des_ombres", "Projectile_des_ombres", "Coup_de_baton"],
	"feticheur_envouteur": ["Envoutement", "Silence", "Trait_arcanique_mineur", "Coup_de_baton"],
	"feticheur_pestifere": ["Nuee_pestilentielle", "Fletrissure_du_chaos", "Poupee_d_epingles"],
	"chaman_feu": ["Soin_mineur", "Recupe", "Enflammer", "Boule_de_feu_mineure", "Coup_de_baton"],
	"chaman_foudre": ["Soin_mineur", "Recupe", "Decharge", "Eclair_mineur", "Coup_de_baton"],
	"chaman_froid": ["Soin_mineur", "Recupe", "Pic_de_glace", "Givre_mineur", "Coup_de_baton"],
	"guerrier_squelette_agressif": ["Double_coup_d_epee", "Coup_d_epee_mineur"],
	"guerrier_squelette_solide": ["Coup_de_bouclier", "Coup_d_epee_mineur"],
	"mage_squelette_ombre": ["Invocation_squelette", "Voile_de_tenebres", "Trait_des_Ombres", "Projectile_des_ombres", "Coup_de_baton"],
	"mage_squelette_arcane": ["Invocation_squelette", "Brulure_de_mana", "Deflagration_arcanique", "Trait_arcanique_mineur", "Coup_de_baton"],
	"mage_squelette_chaos": ["Invocation_squelette", "Fletrissure_du_chaos", "Eruption_du_chaos", "Souffle_du_chaos_mineur", "Coup_de_baton"],
	"elementaliste_squelette_feu": ["Enflammer", "Boule_de_feu_mineure", "Coup_de_baton"],
	"elementaliste_squelette_foudre": ["Decharge", "Eclair_mineur", "Coup_de_baton"],
	"elementaliste_squelette_froid": ["Pic_de_glace", "Givre_mineur", "Coup_de_baton"],
	"squelette_invoque": ["Coup_d_epee_mineur"],
}
## IA par défaut : l'ancienne IA codée en dur, traduite en règles (mêmes chances).
const IA_DEFAUT := {
	"combattant": [
		{"competence": "Cri_de_guerre", "chance": 100, "si": [["a_des_allies", ""], ["groupe_sans", "rage"]]},
		{"competence": "Botte_secrete", "chance": 33},
		{"competence": "Coup_d_epee_mineur", "chance": 100}],
	"lancier": [
		{"competence": "Coup_de_lance_mineur", "chance": 67},
		{"competence": "Perforation", "chance": 100, "si": [["heros_sans", "saignement"]]},
		{"competence": "Rafale_de_lance", "chance": 100}],
	"archer": [
		{"competence": "Précision", "chance": 100, "si": [["soi_sans", "bonus de chance de toucher"]]},
		{"competence": "Tir", "chance": 67},
		{"competence": "Tir_precis", "chance": 50},
		{"competence": "Tir_empoisonne", "chance": 100}],
	"defenseur": [
		{"competence": "Coup_de_gourdin", "chance": 67},
		{"competence": "Grand_coup_de_gourdin", "chance": 100, "si": [["groupe_avec", "résistance physique"]]},
		{"competence": "Protection", "chance": 100}],
	"loup": [{"competence": "Morsure", "chance": 100}],
	"squelette": [{"competence": "Coup_d_epee_mineur", "chance": 100}],
	"guerrier_squelette": [{"competence": "Coup_d_epee_mineur", "chance": 100}],
	# Variantes de guerriers (2026-12-28) : les coups de l'ennemi de base, et un seul geste en plus
	"lancier_agressif": [
		{"competence": "Assaut_sauvage", "chance": 30},
		{"competence": "Coup_de_lance_mineur", "chance": 67},
		{"competence": "Perforation", "chance": 100, "si": [["heros_sans", "saignement"]]},
		{"competence": "Rafale_de_lance", "chance": 100}],
	"lancier_solide": [
		{"competence": "Coup_de_bouclier", "chance": 15},
		{"competence": "Coup_de_lance_mineur", "chance": 67},
		{"competence": "Perforation", "chance": 100, "si": [["heros_sans", "saignement"]]},
		{"competence": "Rafale_de_lance", "chance": 100}],
	"archer_agressif": [
		{"competence": "Double_tir", "chance": 30},
		{"competence": "Précision", "chance": 100, "si": [["soi_sans", "bonus de chance de toucher"]]},
		{"competence": "Tir", "chance": 67},
		{"competence": "Tir_precis", "chance": 50},
		{"competence": "Tir_empoisonne", "chance": 100}],
	"archer_solide": [
		{"competence": "Tir_precis", "chance": 20},
		{"competence": "Précision", "chance": 100, "si": [["soi_sans", "bonus de chance de toucher"]]},
		{"competence": "Tir", "chance": 67},
		{"competence": "Tir_precis", "chance": 50},
		{"competence": "Tir_empoisonne", "chance": 100}],
	"sorcier_ombre": [
		{"competence": "Voile_de_tenebres", "chance": 35, "si": [["heros_sans_ses_alterations", ""]]},
		{"competence": "Trait_des_Ombres", "chance": 35},
		{"competence": "Projectile_des_ombres", "chance": 100},
		{"competence": "Coup_de_baton", "chance": 100}],
	"sorcier_arcane": [
		{"competence": "Brulure_de_mana", "chance": 40, "si": [["heros_sans_ses_alterations", ""]]},
		{"competence": "Deflagration_arcanique", "chance": 35},
		{"competence": "Trait_arcanique_mineur", "chance": 100},
		{"competence": "Coup_de_baton", "chance": 100}],
	"sorcier_chaos": [
		{"competence": "Fletrissure_du_chaos", "chance": 40, "si": [["heros_sans_ses_alterations", ""]]},
		{"competence": "Eruption_du_chaos", "chance": 35},
		{"competence": "Souffle_du_chaos_mineur", "chance": 100},
		{"competence": "Coup_de_baton", "chance": 100}],
	"feticheur_maudisseur": [
		{"competence": "Malediction_du_fetiche", "chance": 50, "si": [["heros_sans_ses_alterations", ""]]},
		{"competence": "Caresse_des_ombres", "chance": 35, "si": [["heros_sans_ses_alterations", ""]]},
		{"competence": "Projectile_des_ombres", "chance": 100},
		{"competence": "Coup_de_baton", "chance": 100}],
	"feticheur_envouteur": [
		{"competence": "Envoutement", "chance": 45, "si": [["heros_sans_ses_alterations", ""]]},
		{"competence": "Silence", "chance": 45, "si": [["heros_sans_ses_alterations", ""]]},
		{"competence": "Trait_arcanique_mineur", "chance": 100},
		{"competence": "Coup_de_baton", "chance": 100}],
	"feticheur_pestifere": [
		{"competence": "Nuee_pestilentielle", "chance": 55, "si": [["heros_sans_ses_alterations", ""]]},
		{"competence": "Fletrissure_du_chaos", "chance": 30, "si": [["heros_sans_ses_alterations", ""]]},
		{"competence": "Poupee_d_epingles", "chance": 100}],
	"chaman_feu": [
		{"competence": "Soin_mineur", "chance": 17, "si": [["allie_blesse", ""]], "cible": "allie_blesse"},
		{"competence": "Recupe", "chance": 20, "si": [["allie_blesse", ""]], "cible": "allie_blesse"},
		{"competence": "Enflammer", "chance": 25, "si": [["heros_sans_ses_alterations", ""]]},
		{"competence": "Boule_de_feu_mineure", "chance": 100},
		{"competence": "Coup_de_baton", "chance": 100}],
	"chaman_foudre": [
		{"competence": "Soin_mineur", "chance": 17, "si": [["allie_blesse", ""]], "cible": "allie_blesse"},
		{"competence": "Recupe", "chance": 20, "si": [["allie_blesse", ""]], "cible": "allie_blesse"},
		{"competence": "Decharge", "chance": 25, "si": [["heros_sans_ses_alterations", ""]]},
		{"competence": "Eclair_mineur", "chance": 100},
		{"competence": "Coup_de_baton", "chance": 100}],
	"chaman_froid": [
		{"competence": "Soin_mineur", "chance": 17, "si": [["allie_blesse", ""]], "cible": "allie_blesse"},
		{"competence": "Recupe", "chance": 20, "si": [["allie_blesse", ""]], "cible": "allie_blesse"},
		{"competence": "Pic_de_glace", "chance": 25, "si": [["heros_sans_ses_alterations", ""]]},
		{"competence": "Givre_mineur", "chance": 100},
		{"competence": "Coup_de_baton", "chance": 100}],
	"guerrier_squelette_agressif": [
		{"competence": "Double_coup_d_epee", "chance": 30},
		{"competence": "Coup_d_epee_mineur", "chance": 100}],
	"guerrier_squelette_solide": [
		{"competence": "Coup_de_bouclier", "chance": 20},
		{"competence": "Coup_d_epee_mineur", "chance": 100}],
	"mage_squelette_ombre": [
		{"competence": "Invocation_squelette", "chance": 60, "si": [["invocations_moins_de", "2"], ["mana_au_moins", "6"]]},
		{"competence": "Voile_de_tenebres", "chance": 30, "si": [["heros_sans_ses_alterations", ""]]},
		{"competence": "Trait_des_Ombres", "chance": 50, "si": [["mana_au_moins", "8"]]},
		{"competence": "Projectile_des_ombres", "chance": 100},
		{"competence": "Coup_de_baton", "chance": 100}],
	"mage_squelette_arcane": [
		{"competence": "Invocation_squelette", "chance": 60, "si": [["invocations_moins_de", "2"], ["mana_au_moins", "6"]]},
		{"competence": "Brulure_de_mana", "chance": 40, "si": [["heros_sans_ses_alterations", ""]]},
		{"competence": "Deflagration_arcanique", "chance": 35},
		{"competence": "Trait_arcanique_mineur", "chance": 100},
		{"competence": "Coup_de_baton", "chance": 100}],
	"mage_squelette_chaos": [
		{"competence": "Invocation_squelette", "chance": 60, "si": [["invocations_moins_de", "2"], ["mana_au_moins", "6"]]},
		{"competence": "Fletrissure_du_chaos", "chance": 40, "si": [["heros_sans_ses_alterations", ""]]},
		{"competence": "Eruption_du_chaos", "chance": 35},
		{"competence": "Souffle_du_chaos_mineur", "chance": 100},
		{"competence": "Coup_de_baton", "chance": 100}],
	"elementaliste_squelette_feu": [
		{"competence": "Enflammer", "chance": 50, "si": [["heros_sans_ses_alterations", ""]]},
		{"competence": "Boule_de_feu_mineure", "chance": 100},
		{"competence": "Coup_de_baton", "chance": 100}],
	"elementaliste_squelette_foudre": [
		{"competence": "Decharge", "chance": 50, "si": [["heros_sans_ses_alterations", ""]]},
		{"competence": "Eclair_mineur", "chance": 100},
		{"competence": "Coup_de_baton", "chance": 100}],
	"elementaliste_squelette_froid": [
		{"competence": "Pic_de_glace", "chance": 50, "si": [["heros_sans_ses_alterations", ""]]},
		{"competence": "Givre_mineur", "chance": 100},
		{"competence": "Coup_de_baton", "chance": 100}],
	"squelette_invoque": [{"competence": "Coup_d_epee_mineur", "chance": 100}],
}

## Butin du jeu par défaut (valeurs d'avant le 2026-11-15, quand il était en dur) : voir l'en-tête.
const BUTIN_DU_JEU_DEFAUT := {
	"fouille": {"rien": 50, "or": 35, "objet": 15, "or_min": 10, "or_max": 30},
	"fouille_par_membre": [],
	"pacifique_tue": {"or_min": 2, "or_max": 6, "potion": 10, "equipement": 2},
	"pacifique_epargne": {"or_min": 5, "or_max": 15, "potion": 20, "equipement": 5},
	"elite_objet": 100,
}

static var _donnees := {}
static var _editions := {}


## Valeurs par défaut (le jeu sans fichier).
static func defaut() -> Dictionary:
	var sortes := {}
	for s in SORTES:
		var bornes: Array
		var base := sous_classe_de(s)
		if Creatures.SORTES.has(base):
			bornes = Creatures.SORTES[base]["endurance"]
		else:
			bornes = Gobelin.ENDURANCE_PAR_SOUS_CLASSE.get(base, [5, 6])
		sortes[s] = {"pv": PV_VARIANTES.get(s, [int(bornes[0]) * 10, int(bornes[1]) * 10]).duplicate(),
			"degats": DEGATS_VARIANTES.get(s, 1.0), "force": FORCES.get(s, 0), "competences": COMPETENCES_DEFAUT[s].duplicate(),
			"ia": IA_DEFAUT[s].duplicate(true), "butin": []}
		for cle in BUTIN_DU_JEU_DEFAUT:
			sortes[s][cle] = BUTIN_DU_JEU_DEFAUT[cle].duplicate(true) if BUTIN_DU_JEU_DEFAUT[cle] is Dictionary 				or BUTIN_DU_JEU_DEFAUT[cle] is Array else BUTIN_DU_JEU_DEFAUT[cle]
		if s == "loup":  # 1 viande crue par loup fouillé (règle de l'utilisateur, 2026-11-04)
			sortes[s]["fouille_par_membre"] = [{"categorie": "ingredient", "objet": "Viande crue", "potion": "",
				"quantite": 1, "rang": 0, "chance": 100}]
	return {"sortes": sortes}


## Données des sortes (fichier, complété par les valeurs par défaut).
static func donnees() -> Dictionary:
	if _donnees.is_empty():
		_donnees = defaut()
		var lu = U.charger_json("ennemis.json")
		if lu is Dictionary and lu.get("sortes") is Dictionary:
			for s in lu["sortes"]:
				if _donnees["sortes"].has(s) and lu["sortes"][s] is Dictionary:
					_donnees["sortes"][s].merge(lu["sortes"][s], true)
	return _donnees


## Éditions des compétences et des altérations.
static func editions() -> Dictionary:
	if _editions.is_empty():
		var lu = U.charger_json("competences_editees.json")
		_editions = lu if lu is Dictionary else {}
		for cle in ["competences", "alterations", "alterations_personnalisees"]:
			if not (_editions.get(cle) is Dictionary):
				_editions[cle] = {}
	return _editions


## Relit les deux fichiers (après un enregistrement de l'éditeur).
static func recharger() -> void:
	_donnees = {}
	_editions = {}
	Alterations._definitions = {}


static func sorte(s: String) -> Dictionary:
	return donnees()["sortes"].get(cle(s), {})


## Sorte exacte d'un ennemi ou d'un membre de présence : sa variante, sinon sa sous-classe.
static func sorte_de(x) -> String:
	var v := str(U.ga(x, "variante", ""))
	return v if v != "" else str(U.ga(x, "sous_classe", ""))


## Sorte réglable d'un nom : lui-même, ou la première variante d'une sous-classe.
static func cle(s: String) -> String:
	return s if s in SORTES else String(VARIANTES.get(s, [s])[0])


static func variante_au_hasard(sous_classe: String) -> String:
	return String(VARIANTES.get(sous_classe, [sous_classe]).pick_random())


## Sous-classe (image, animations, faiblesses) d'une sorte : « sorcier » pour « sorcier_arcane ».
static func sous_classe_de(s: String) -> String:
	for base in VARIANTES:
		if s in VARIANTES[base]:
			return base
	return s


## Donne à un ennemi qui vient d'être créé la Force de sa sorte, et multiplie ses dégâts par le réglage « degats ».
static func appliquer_degats(ennemi, s: String) -> void:
	var k := clampf(float(sorte(s).get("degats", 1.0)), 0.1, 5.0)
	for groupe in ["physique", "magique", "elementaire"]:
		ennemi._d["pourcentage_degats_" + groupe] *= k
	ennemi._d["force"] = U.num(ennemi, "force") + force_de(s)


static func force_de(s: String) -> int:
	return clampi(int(sorte(s).get("force", 0)), 0, 100)


static func competences_de(s: String) -> Array:
	return sorte(s).get("competences", COMPETENCES_DEFAUT.get(cle(s), []))


static func ia_de(s: String) -> Array:
	return sorte(s).get("ia", [])


static func butin_de(s: String) -> Array:
	return sorte(s).get("butin", [])


## Réglage ``cle`` du butin du jeu de la sorte ``s`` (BUTIN_DU_JEU_DEFAUT pour une sorte inconnue ou sans réglage).
static func butin_du_jeu(s: String, cle: String):
	var v = sorte(s).get(cle, null)
	if v == null:
		v = BUTIN_DU_JEU_DEFAUT[cle]
	return v


## Sorte du premier membre d'une liste de membres (Aventure.membres) : c'est sa table qui sert au groupe.
static func sorte_du_groupe(membres: Array) -> String:
	for m in membres:
		if m is Dictionary:
			return sorte_de(m)
	return ""


## Taille de la sorte (1 = taille normale), réglée dans l'éditeur (2026-11-15, demande de l'utilisateur) : multiplie sa
## hauteur dans les salles (PresencesSalle) et son image en combat (MenuCombat). 1 pour une sorte inconnue.
static func taille_de(s: String) -> float:
	return clampf(float(sorte(s).get("taille", 1.0)), 0.2, 4.0)


## PV [min, max] de la sorte au premier étage.
static func pv_de(s: String) -> Array:
	var pv = sorte(s).get("pv", [50, 60])
	return pv if pv is Array and pv.size() == 2 else [50, 60]


## Toutes les compétences connues : celles du jeu, les sorts et les nouvelles de l'éditeur (noms de classe, triés).
static func toutes_les_competences() -> Array:
	var noms: Array = Competences.classes_de_competences().duplicate() + Competences.classes_de_sorts()
	for n in editions()["competences"]:
		if not n in noms:
			noms.append(n)
	noms.sort()
	return noms


## Applique les réglages de l'éditeur à une compétence qui vient d'être créée (Competences.creer).
static func appliquer_competence(comp, nom_classe: String, editions_d = null) -> void:
	var e = (editions() if editions_d == null else editions_d)["competences"].get(nom_classe)
	if not (e is Dictionary):
		return
	comp.nom_classe = nom_classe
	for champ in CHAMPS_COMPETENCE:
		if not e.has(champ):
			continue
		var v = e[champ]
		if champ in ["cout_mana", "cout_action", "nombre_cible", "nombre_attaque", "duree_bonus"]:
			v = int(v)
		elif champ in ["multiplicateur_degats", "facteur_degats"]:
			v = float(v)
		elif v is Array or v is Dictionary:
			v = v.duplicate(true)
		comp.set(champ, v)
	if e.has("type_alteration"):
		var alt := {}
		for nom in e["type_alteration"]:
			if float(e["type_alteration"][nom]) > 0:
				alt[nom] = float(e["type_alteration"][nom])
		comp.type_alteration = alt


## Nom de classe de base d'une nouvelle compétence (copie d'une autre), ou "".
static func base_de(nom_classe: String) -> String:
	var e = editions()["competences"].get(nom_classe)
	return String(e.get("base", "")) if e is Dictionary else ""


## Applique les réglages de l'éditeur aux altérations brutes (Alterations.brutes) : durée, cumul et briques des
## composées (« alterations »), puis ajoute les altérations personnalisées (« alterations_personnalisees », 2026-11-06).
## Les noms d'avant les renommages sont convertis (Alterations.ALIAS).
static func appliquer_alterations(brutes: Dictionary, editions_d = null) -> void:
	var ed: Dictionary = editions() if editions_d == null else editions_d
	var e: Dictionary = ed.get("alterations", {})
	for nom_lu in e:
		var nom := Alterations.nom_canonique(String(nom_lu))
		if not brutes.has(nom) or not (e[nom_lu] is Dictionary):
			continue
		for cle in ["duree", "cumul_max"]:
			if e[nom_lu].has(cle):
				brutes[nom][cle] = int(e[nom_lu][cle])
		if e[nom_lu].get("briques") is Array:
			brutes[nom]["briques"] = e[nom_lu]["briques"].duplicate(true)
	var p: Dictionary = ed.get("alterations_personnalisees", {})
	for nom in p:
		if p[nom] is Dictionary and not brutes.has(nom):
			brutes[nom] = p[nom].duplicate(true)


## Écrit les deux fichiers ; renvoie "" ou un message d'erreur.
static func enregistrer(sortes_d: Dictionary, editions_d: Dictionary) -> String:
	for paire in [[FICHIER, sortes_d], [FICHIER_COMPETENCES, editions_d]]:
		var f := FileAccess.open(paire[0], FileAccess.WRITE)
		if f == null:
			return "impossible d'écrire " + String(paire[0]).trim_prefix("res://")
		f.store_string(JSON.stringify(paire[1], " ", false))
		f.close()
	recharger()
	return ""
