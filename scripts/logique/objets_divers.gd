class_name ObjetsDivers
extends RefCounted
## Objets à ramasser hors équipement et potions (demande de l'utilisateur, 2026-10-31, catalogue fourni le 2026-11-03).
## Trois catégories, chacune avec son onglet dans l'inventaire et chez le marchand :
## - « divers » : objets neutres, sans effet (vaisselle, argenterie, gemmes, objets cassés) : quêtes, revente ;
## - « nourriture » : se mange (double-clic dans l'inventaire) et rend ``pv`` PV ;
## - « ingredient » : ne se mange pas, servira à cuisiner (à venir).
## Un objet : un ``Objet`` de ``type_objet`` égal à sa catégorie, avec ``sorte`` (clé de SORTES), ``description``
## et ``pv`` (nourriture). Les objets identiques (même nom) s'empilent dans les listes.
## Catalogue : ``donnees/objets_divers.json`` (ajouter un objet = une ligne dans ce fichier).

const CATEGORIES := ["divers", "nourriture", "ingredient"]
const NOMS_CATEGORIES := {"divers": "Divers", "nourriture": "Nourriture", "ingredient": "Ingrédient"}
## Sortes d'objets : {clé : nom lisible}.
const SORTES := {"recette": "Recette", "livre": "Livre", "argenterie": "Argenterie", "nourriture": "Nourriture", "casse": "Objet cassé", "quete": "Objet de quête",
	"vaisselle": "Vaisselle", "objet": "Objet", "ame": "Âme captive", "tresor": "Trésor", "gemme": "Pierre précieuse", "materiau": "Matériau",
	"plat": "Plat", "fruit": "Fruit", "legume": "Légume", "viande": "Viande", "ustensile": "Ustensile", "outil": "Outil",
	"page": "Page de recette", "oeuf": "Œuf", "laitage": "Laitage", "cereale": "Céréale", "sucre": "Sucré",
	"champignon": "Champignon", "aromate": "Aromate"}
## Catalogue lu dans donnees/objets_divers.json : [{nom, categorie, sorte, valeur, description, pv?}, ...].
static var _catalogue: Array = []


static func catalogue() -> Array:
	if _catalogue.is_empty():
		var f := FileAccess.open("res://donnees/objets_divers.json", FileAccess.READ)
		var d = JSON.parse_string(f.get_as_text()) if f != null else null
		if d is Dictionary:
			_catalogue = d.get("objets", [])
	return _catalogue


## Noms des objets du catalogue d'une catégorie (toutes si ``categorie`` est vide). ``communs`` : sans les livres rares ni ce qui ne se
## trouve pas par hasard (« hors_butin » : les cristaux d'âme).
static func noms(categorie := "", communs := false) -> Array:
	var liste := []
	for l in catalogue():
		if communs and (l.get("rare", false) or l.get("hors_butin", false)):
			continue
		if categorie == "" or l.get("categorie", "divers") == categorie:
			liste.append(String(l["nom"]))
	return liste


## Objets « divers » qui servent au joueur (2026-12-29, demande de l'utilisateur) : ils ont leur catégorie, « Outils », dans l'inventaire et
## chez les marchands : de quoi cuisiner et faire du feu, pages de cuisine, cristaux d'âme, objets de quête, livres de la bibliothécaire, clés.
const OUTILS := ["Marmite", "Seau en bois", "Silex", "Amadou", "Morceau de bois", "Planche en bois", "Brandon allumé"]


static func est_outil(objet) -> bool:
	return String(objet.nom) in OUTILS or String(U.ga(objet, "sorte", "")) in ["page", "ame", "quete", "recette"] or est_livre_rare(String(objet.nom))


## Clés rouillées du héros, montrées dans la catégorie « Outils » de l'inventaire (elles restent un simple
## compteur, ``joueur.cles`` : cet objet ne sert qu'à l'affichage).
const NOM_CLE := "Clé rouillée"


## Crée un objet divers : ``nom``, ``sorte`` (clé de SORTES), prix de revente ``valeur``, ``description``.
static func creer(nom: String, sorte: String, valeur: int, description: String) -> Objet:
	var o := Objet.nouveau(nom, "divers", description, valeur)
	o._d["sorte"] = sorte
	o._d["description"] = description
	return o


## Crée l'objet du catalogue nommé ``nom`` (null s'il n'y est pas).
static func depuis_catalogue(nom: String):
	for l in catalogue():
		if String(l["nom"]) == nom:
			var o := creer(String(l["nom"]), String(l.get("sorte", "objet")), int(l.get("valeur", 0)), String(l.get("description", "")))
			o._d["type_objet"] = String(l.get("categorie", "divers"))
			if l.has("pv"):
				o._d["pv"] = int(l["pv"])
			if l.has("mana"):
				o._d["mana"] = int(l["mana"])
			if l.has("ames"):
				o._d["ames"] = int(l["ames"])
			if nom == "Seau en bois":
				o._d["eau"] = 0  # trouvé vide : il se remplit à la cuisine
			return o
	return null


## Un objet au hasard du catalogue d'une catégorie (null si elle est vide).
static func au_hasard(categorie: String):
	var liste := noms(categorie, true)
	return depuis_catalogue(liste.pick_random()) if not liste.is_empty() else null


# Livres rares (2026-12-29, demande de l'utilisateur) : 20 livres (« rare » dans le catalogue), un seul exemplaire chacun par partie. La
# bibliothécaire les échange contre leur « recompense » (nom d'un objet du catalogue ; pour deux d'entre eux, le livre lui-même, réveillé : Codex). Dès qu'un livre a été trouvé, il ne sort plus nulle
# part, même vendu ou donné : ``joueur.livres_rares`` {nom : "trouve" ou "rendu"}, dans la sauvegarde.

## Tous s'appellent « Codex… » et eux seuls (2026-12-29, demande de l'utilisateur). Ancien titre -> nouveau, pour les parties enregistrées.
const ANCIENS_TITRES := {
	"Mémoires de l'homme sans ombre": "Codex de l'homme sans ombre",
	"Le Traité des âmes captives": "Codex des âmes captives",
	"L'Évangile des noyés": "Codex des noyés",
	"Chants interdits de la reine Ysolde": "Codex des chants interdits",
	"Le Bestiaire de chair": "Codex de chair",
	"Les Heures du bourreau": "Codex du bourreau",
	"Grammaire de la langue des morts": "Codex de la langue des morts",
	"L'Architecte du donjon": "Codex de l'architecte",
	"Le Miroir aux mensonges": "Codex des mensonges",
	"Codicille du roi fou": "Codex du roi fou",
	"Le Livre qui respire": "Codex qui respire",
	"Arcanes de la lune noire": "Codex de la lune noire",
	"Journal du premier geôlier": "Codex du premier geôlier",
	"Les Cent Serrures de Maître Kalden": "Codex des cent serrures",
	"Correspondance avec un démon": "Codex du démon",
	"Le Conte de la dernière bougie": "Codex de la dernière bougie",
	"Herbier des fleurs carnivores": "Codex des fleurs carnivores",
	"Évangéliaire serti de grenats": "Codex serti de grenats",
	"Grimoire scellé à la cire noire": "Codex scellé à la cire noire",
}


static func livres_rares() -> Array:
	return catalogue().filter(func(l): return l.get("rare", false))


static func est_livre_rare(nom: String) -> bool:
	return livres_rares().any(func(l): return l["nom"] == nom)


## "" (jamais trouvé), "trouve" ou "rendu". Un livre ramassé dans une ancienne partie compte aussi (sac ou vendu).
static func etat_livre(joueur, nom: String) -> String:
	var connus: Dictionary = U.ga(joueur, "livres_rares", {})
	if connus.has(nom):
		return connus[nom]
	for liste in [U.ga(joueur, "inventaire", []), U.ga(joueur, "vente_historique", [])]:
		if liste is Array and liste.any(func(o): return o.nom == nom):
			return "trouve"
	return ""


static func noter_livre(joueur, nom: String, etat: String) -> void:
	if not joueur.possede("livres_rares"):
		joueur._d["livres_rares"] = {}
	joueur._d["livres_rares"][nom] = etat


## Donne le livre à la bibliothécaire : renvoie l'objet reçu en échange (null si le héros n'a pas le livre).
static func rendre_livre(joueur, nom: String):
	for o in joueur.inventaire:
		if o.nom == nom and not Codex.est_reveille(o):
			joueur.inventaire.erase(o)
			noter_livre(joueur, nom, "rendu")
			var fiche: Dictionary = livres_rares().filter(func(l): return l["nom"] == nom)[0]
			var gain = depuis_catalogue(String(fiche.get("recompense", "")))
			if gain == null:
				gain = depuis_catalogue("Cristal d'âme mineure")
			if gain.nom in Codex.REVEILLES:
				Codex.reveiller(gain)
			joueur.recevoir_objet(gain)
			return gain
	return null


## Brise un cristal d'âme : le héros absorbe ses âmes. Renvoie le message.
static func briser(joueur, objet) -> String:
	joueur.inventaire.erase(objet)
	var n := maxi(1, int(U.num(objet, "ames")))
	var points: int = joueur.gagner_ames(n)
	return "Le cristal éclate. Vous absorbez %s (âmes : %d / %d).%s" % ["une âme" if n == 1 else "%d âmes" % n, int(U.num(joueur, "ames")),
		Personnage.AMES_PAR_POINT, " +%d point de caractéristique à répartir (touche C)." % points if points > 0 else ""]


## Mange un objet de nourriture (jamais en combat) : rend ses PV et son mana (sans dépasser les maximums) ; un plat
## à risque (``intoxication`` : chance) peut donner une intoxication alimentaire (Maux). Renvoie le message.
static func manger(joueur, objet) -> String:
	var pv_avant := int(joueur.points_de_vie)
	var mana_avant := int(joueur.mana)
	joueur.points_de_vie = mini(int(joueur.points_de_vie) + int(U.num(objet, "pv")), int(joueur.points_de_vie_max))
	joueur.mana = mini(int(joueur.mana) + int(U.num(objet, "mana")), int(joueur.mana_max))
	if objet in joueur.inventaire:
		joueur.inventaire.erase(objet)
	var gains := []
	if int(joueur.points_de_vie) > pv_avant:
		gains.append("+%d PV" % (int(joueur.points_de_vie) - pv_avant))
	if int(joueur.mana) > mana_avant:
		gains.append("+%d mana" % (int(joueur.mana) - mana_avant))
	var message := "Vous mangez %s : %s." % [String(objet.nom).to_lower(), ", ".join(gains) if not gains.is_empty() else "aucun effet (déjà au maximum)"]
	if randf() < float(U.num(objet, "intoxication")):
		message += " " + Maux.infliger(joueur, "intoxication")
	return message


## Objet d'affichage de la clé du boss de l'étage ``etage`` (jamais rangé dans l'inventaire).
static func objet_cle_boss(etage: int) -> Objet:
	var o := Objet.nouveau("Clé du boss (étage %d)" % etage, "cle", "", 0)
	o._d["description"] = "Ouvre la salle du boss de l'étage %d, et elle seule." % etage
	return o


## Objet d'affichage des clés du héros (jamais rangé dans l'inventaire).
static func objet_cles() -> Objet:
	var o := Objet.nouveau(NOM_CLE, "cle", "", 0)
	o._d["description"] = "Ouvre une salle fermée à clé (une clé par porte)."
	return o
