class_name Codex
extends RefCounted
## Pouvoirs des livres rares que la bibliothécaire rend « réveillés » au lieu de les garder (2026-12-29, idées retenues par l'utilisateur,
## chiffres fixés par lui). Un codex n'agit que réveillé (clé « reveille » de l'objet) et dans le sac.
##
## - **Codex qui respire** : hors combat, il mange un livre ordinaire du sac et rend du mana (``mana_du_livre``).
## - **Codex de chair** : il compte les victoires contre chaque sorte d'ennemi, à partir de son réveil. À chaque palier (PALIERS) :
##   +1d2 dégâts infligés à cette sorte et −1 dégât reçu d'elle, une seule fois par attaque ou par sort.

const RESPIRE := "Codex qui respire"
const CHAIR := "Codex de chair"
const REVEILLES := [RESPIRE, CHAIR]
## Victoires contre une même sorte d'ennemi (utilisateur, 2026-12-29).
const PALIERS := [4, 9, 15, 22]
## Rangés avec les livres dans le catalogue, mais ce n'en sont pas.
const PAS_DES_LIVRES := ["Plume et encrier", "Sceau de cire", "Loupe de lecture"]


## Réveille le codex rendu par la bibliothécaire (sa description change : « description_reveille » du catalogue).
static func reveiller(objet) -> void:
	objet._d["reveille"] = true
	for l in ObjetsDivers.livres_rares():
		if l["nom"] == objet.nom:
			objet._d["description"] = String(l.get("description_reveille", U.ga(objet, "description", "")))


static func est_reveille(objet) -> bool:
	return bool(U.ga(objet, "reveille", false))


## Le héros porte-t-il ce codex réveillé ?
static func actif(joueur, nom: String) -> bool:
	var sac = U.ga(joueur, "inventaire", null)
	return sac is Array and sac.any(func(o): return o.nom == nom and est_reveille(o))


# ---------------------------------------------------------------------------
# Codex qui respire
# ---------------------------------------------------------------------------

## Mana d'un livre selon son prix (utilisateur) : 1 par tranche de 10 po jusqu'à 100, puis 1 par tranche de 20 (120 po : 11).
static func mana_du_livre(prix: int) -> int:
	return prix / 10 if prix <= 100 else 10 + (prix - 100) / 20


## Livres du sac qu'il peut manger (jamais un codex), du plus nourrissant au moins nourrissant.
static func livres_a_manger(joueur) -> Array:
	var liste: Array = joueur.inventaire.filter(func(o): return String(U.ga(o, "sorte", "")) == "livre" \
		and not ObjetsDivers.est_livre_rare(o.nom) and not o.nom in PAS_DES_LIVRES)
	liste.sort_custom(func(a, b): return int(U.num(a, "valeur")) > int(U.num(b, "valeur")))
	return liste


static func manger_livre(joueur, livre) -> String:
	joueur.inventaire.erase(livre)
	var avant := int(joueur.mana)
	joueur.mana = mini(avant + mana_du_livre(int(U.num(livre, "valeur"))), int(joueur.mana_max))
	return "Le codex avale « %s » et soupire d'aise. Mana +%d." % [livre.nom, int(joueur.mana) - avant]


# ---------------------------------------------------------------------------
# Codex de chair
# ---------------------------------------------------------------------------

static func victoires(joueur, sorte: String) -> int:
	return int(U.ga(joueur, "codex_chair", {}).get(sorte, 0))


static func paliers_atteints(nombre: int) -> int:
	return PALIERS.filter(func(p): return nombre >= p).size()


static func nom_sorte(sorte: String) -> String:
	return String(Aventure.NOMS_SORTES_SALLE.get(sorte, U.majuscule(sorte)))


## Compte une victoire ; renvoie le message d'un nouveau palier, ou "".
static func noter_victoire(joueur, sorte: String) -> String:
	if sorte == "" or not actif(joueur, CHAIR):
		return ""
	if not joueur.possede("codex_chair"):
		joueur._d["codex_chair"] = {}
	var n := victoires(joueur, sorte) + 1
	joueur._d["codex_chair"][sorte] = n
	return "Codex de chair : une page se remplit (%s, %s)." % [nom_sorte(sorte), effet(paliers_atteints(n))] if n in PALIERS else ""


static func effet(palier: int) -> String:
	return "+%dd2 dégâts, −%d reçu%s" % [palier, palier, "s" if palier > 1 else ""] if palier > 0 else "aucun effet"


## Palier du héros contre cet ennemi (0 sans le codex).
static func palier(joueur, ennemi) -> int:
	if joueur == null or ennemi == null or not U.ga(joueur, "codex_chair", null) is Dictionary:
		return 0
	var n := paliers_atteints(victoires(joueur, str(U.ga(ennemi, "sous_classe", ""))))
	return n if n > 0 and actif(joueur, CHAIR) else 0


## Lignes de l'écran du codex : [{texte, detail, actif}], les sortes les plus combattues d'abord.
static func pages(joueur) -> Array:
	var compte: Dictionary = U.ga(joueur, "codex_chair", {})
	var sortes := compte.keys()
	sortes.sort_custom(func(a, b): return compte[a] > compte[b])
	return sortes.map(func(s):
		var n := int(compte[s])
		var suivants := PALIERS.filter(func(p): return p > n)
		return {"texte": nom_sorte(s), "actif": true, "detail": "%d victoire%s : %s%s" % [n, "s" if n > 1 else "", effet(paliers_atteints(n)),
			" (prochain palier : %d)" % suivants[0] if not suivants.is_empty() else ""]})
