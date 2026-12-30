class_name BlocsSalles
extends RefCounted
## Blocs de salles (demande de l'utilisateur, 2026-10-31 : « plutôt que des salles aléatoires, des blocs de salles
## connectés les uns aux autres ») : un lot d'images de l'utilisateur qui forment des salles reliées dans un ordre
## fixé, posé tel quel dans l'étage. On remplacera petit à petit les salles tirées au hasard par des blocs.
##
## Un bloc : ses salles (image, position relative sur la carte), ses **liens** porte à porte (sortie de l'image →
## salle du bloc) et ses **entrées** (sortie d'une salle du bloc qui mène au reste de l'étage, et direction de la
## carte où se trouve la salle extérieure). Les images d'un bloc (``"bloc"`` dans leur .json, outil
## ``outils/importer_blocs.py``) ne servent jamais ailleurs.
##
## Orientation : comme partout, le haut de l'image est le haut de la carte. Règle de l'utilisateur (2026-11-04) : une
## porte de gauche mène à la porte de droite de la salle voisine (à l'ouest) et inversement, le fond d'une salle au bas
## de la suivante (au nord) ; des images en miroir (« miroir ») pour que les portes tombent du bon côté.
## Exceptions marquées « par le bas » (5e élément du lien) : la porte mène bien vers la salle voisine, mais on y entre
## par sa porte du bas : les celliers (voulu par l'utilisateur, 2026-10-31).
##
## Toute retouche de portes décale les numéros des sorties : relancer ``tests/test_liens_blocs.gd`` et refaire les liens.

## Bloc « cuisine » (images « cuisine et salle a manger ») : salle à manger → (porte du fond) cuisine → (porte du fond
## à gauche, qui mène vers l'avant) salle de la petite porte → (gauche) cellier gauche, (droite) cellier droit.
## Entrées : le bas de la salle à manger ; l'arche du fond de la réserve mène au **jardin** (potager puis verger, 2026-11-04),
## qui ouvre sur l'étage au fond de la terrasse du verger. Le jardin n'est pas un refuge : les ennemis ordinaires peuvent
## y être et y entrer, mais **ni le geôlier ni le Chevalier de la mort** (zone « jardin » de zones.json,
## « sans_chasseurs »). Un bloc par étage.
const BLOCS := {
	"cuisine": {
		"salles": {
			"manger": {"image": "bloc_cuisine_manger", "position": Vector2i(0, 0), "nom": "Salle à manger"},
			"cuisine": {"image": "bloc_cuisine_cuisine", "position": Vector2i(0, 1), "nom": "Cuisine"},
			"petite": {"image": "bloc_cuisine_petite", "position": Vector2i(0, 2), "nom": "Réserve de la cuisine"},
			"cellier_g": {"image": "bloc_cuisine_cellier_g", "position": Vector2i(-1, 2), "nom": "Cellier"},
			"cellier_d": {"image": "bloc_cuisine_cellier_d", "position": Vector2i(1, 2), "nom": "Cellier"},
			# Jardin (2026-11-04), derrière l'arche du fond de la réserve ; réduit de 18 à 4 salles en carré le 2026-12-27
			"potager_entree": {"image": "bloc_jardin_potager_entree", "position": Vector2i(0, 3), "nom": "Entrée du potager"},
			"potager_ouest": {"image": "bloc_jardin_potager_ouest", "position": Vector2i(-1, 3), "nom": "Potager de l'ouest", "miroir": true},
			"verger_clos": {"image": "bloc_jardin_verger_clos", "position": Vector2i(-1, 4), "nom": "Clos du verger"},
			"verger_terrasse": {"image": "bloc_jardin_verger_terrasse", "position": Vector2i(0, 4), "nom": "Terrasse du verger"},
		},
		## [salle, index de sortie de son image, salle reliée, index de sortie de l'image de celle-ci]
		"liens": [
			["manger", 0, "cuisine", 1],
			["cuisine", 0, "petite", 3],
			["petite", 1, "cellier_g", 0, "par le bas"],
			["petite", 2, "cellier_d", 0, "par le bas"],
			["petite", 0, "potager_entree", 2],
			["potager_entree", 1, "potager_ouest", 1],
			["potager_ouest", 0, "verger_clos", 2],
			["verger_clos", 1, "verger_terrasse", 0],
			["potager_entree", 0, "verger_terrasse", 1],
		],
		## [salle, index de sortie, direction de la carte de la salle extérieure]
		"entrees": [
			["manger", 1, Vector2i(0, -1)],
			["verger_terrasse", 2, Vector2i(0, 1)],
		],
		"par_etage": 1,
		"en_plus": true,
	},
	## **Bibliothèque, laboratoire et forge** (2026-12-27, demande de l'utilisateur : « 4 salles max », chacun dans une zone
	## différente ; avant, 14 et 36 salles, la forge dans le laboratoire). Trois complexes fermés, refuges (zones.json :
	## aucun ennemi), d'une seule entrée au sud ; toutes les portes se répondent (gauche ↔ droite, fond ↔ bas). Les autres
	## images de l'utilisateur restent dans images/salles_peintes et peuvent revenir ici. Choix des salles : Claude.
	"bibliotheque": {
		"salles": {
			"vestibule": {"image": "bloc_bibliotheque_vestibule", "position": Vector2i(0, 0), "nom": "Vestibule de la bibliothèque"},
			"archives": {"image": "bloc_bibliotheque_archives", "position": Vector2i(-1, 0), "nom": "Archives", "miroir": true},
			"balcons": {"image": "bloc_bibliotheque_balcons", "position": Vector2i(1, 0), "nom": "Galerie des balcons"},
			"lecture": {"image": "bloc_bibliotheque_lecture", "position": Vector2i(1, 1), "nom": "Salle de lecture"},
		},
		"liens": [
			["vestibule", 0, "archives", 0],
			["vestibule", 1, "balcons", 0],
			["balcons", 1, "lecture", 0],
		],
		"entrees": [
			["vestibule", 2, Vector2i(0, -1)],
		],
		"niveau": 102,  # niveau à part (2026-11-10), voir niveau_a_part
		"par_etage": 1,
		## Ses salles s'ajoutent à la taille de l'étage (GenerateurEtage : elles ne prennent pas la place des cercles).
		"en_plus": true,
	},
	"laboratoire": {
		"salles": {
			"grande_salle": {"image": "bloc_laboratoire_grande_salle", "position": Vector2i(0, 0), "nom": "Grande salle du laboratoire"},
			"reserve": {"image": "bloc_laboratoire_reserve", "position": Vector2i(-1, 0), "nom": "Réserve de l'apothicaire", "miroir": true},
			"distillation_cornues": {"image": "bloc_laboratoire_distillation_cornues", "position": Vector2i(1, 0), "nom": "Salle des cornues"},
			"distillation_lustre": {"image": "bloc_laboratoire_distillation_lustre", "position": Vector2i(0, 1), "nom": "Distillerie au lustre"},
		},
		"liens": [
			["grande_salle", 0, "reserve", 0],
			["grande_salle", 2, "distillation_cornues", 0],
			["grande_salle", 1, "distillation_lustre", 0],
		],
		"entrees": [
			["grande_salle", 3, Vector2i(0, -1)],
		],
		"niveau": 103,
		"par_etage": 1,
		"en_plus": true,
	},
	"forge": {
		"salles": {
			"fourneaux_creusets": {"image": "bloc_laboratoire_fourneaux_creusets", "position": Vector2i(0, 0), "nom": "Salle des creusets", "miroir": true},
			"fourneaux_forge": {"image": "bloc_laboratoire_fourneaux_forge", "position": Vector2i(1, 0), "nom": "Forge"},
			"fourneaux_chaudron": {"image": "bloc_laboratoire_fourneaux_chaudron", "position": Vector2i(0, 1), "nom": "Salle du chaudron"},
			"fourneaux_cheminees": {"image": "bloc_laboratoire_fourneaux_cheminees", "position": Vector2i(0, 2), "nom": "Salle des cheminées"},
		},
		"liens": [
			["fourneaux_creusets", 0, "fourneaux_forge", 0],
			["fourneaux_creusets", 1, "fourneaux_chaudron", 0],
			["fourneaux_chaudron", 1, "fourneaux_cheminees", 0],
		],
		"entrees": [
			["fourneaux_creusets", 2, Vector2i(0, -1)],
		],
		"niveau": 104,
		"par_etage": 1,
		"en_plus": true,
	},
}


## Niveau à part d'un bloc (2026-11-10, demande de l'utilisateur : « on va tricher un peu ») : la bibliothèque (102),
## le laboratoire d'alchimie (103) et la forge (104, 2026-12-27) ne sont plus posés sur l'étage ; chacun est un **niveau unique** séparé, comme
## les cryptes (Donjon.generer_niveaux_blocs). Chacune de ses entrées est un passage (escalier) vers une salle
## ordinaire de l'étage, dont une porte est marquée comme celle qui mène aux cryptes. 0 : bloc posé sur l'étage.
static func niveau_a_part(nom: String) -> int:
	return int(BLOCS[nom].get("niveau", 0))


## Blocs posés sur l'étage (ceux qui ne sont pas un niveau à part).
static func blocs_de_l_etage() -> Array:
	return BLOCS.keys().filter(func(n): return niveau_a_part(n) == 0)


## Vrai si l'image ``image`` appartient à un bloc (elle n'est pas tirée au hasard pour les autres salles).
static func image_de_bloc(image: String) -> bool:
	return image.begins_with("bloc_")


## Cases occupées par le bloc posé en ``origine`` : {clé de salle : case}.
static func cases(nom: String, origine: Vector2i) -> Dictionary:
	var resultat := {}
	var salles: Dictionary = BLOCS[nom]["salles"]
	for cle in salles:
		resultat[cle] = origine + salles[cle]["position"]
	return resultat


## Cases extérieures auxquelles le bloc posé en ``origine`` se raccorde : [[clé de salle, case extérieure], ...].
static func raccords(nom: String, origine: Vector2i) -> Array:
	var liste := []
	var c := cases(nom, origine)
	for e in BLOCS[nom]["entrees"]:
		liste.append([e[0], c[e[0]] + e[2]])
	return liste


## Informations « salle_peinte » des salles d'un bloc posé : ``ids`` {clé de salle : id du plan}, ``exterieurs``
## {clé de salle : id de la salle extérieure reliée par son entrée}. Les sorties suivent les liens du bloc.
static func salles_peintes(nom: String, ids: Dictionary, exterieurs: Dictionary) -> Dictionary:
	var b: Dictionary = BLOCS[nom]
	var resultat := {}
	for cle in b["salles"]:
		var image: String = b["salles"][cle]["image"]
		var n: int = PlanSalles.directions(image, bool(b["salles"][cle].get("miroir", false))).size()
		var sorties := []
		sorties.resize(n)
		resultat[cle] = {"v": PlanSalles.VERSION, "image": image, "miroir": bool(b["salles"][cle].get("miroir", false)),
			"face": [PlanSalles.FACE.x, PlanSalles.FACE.y], "sorties": sorties, "sans_porte": [], "bloc": nom}
	for l in b["liens"]:
		resultat[l[0]]["sorties"][l[1]] = str(ids[l[2]])
		resultat[l[2]]["sorties"][l[3]] = str(ids[l[0]])
	for e in b["entrees"]:
		if exterieurs.has(e[0]):
			resultat[e[0]]["sorties"][e[1]] = str(exterieurs[e[0]])
	return resultat
