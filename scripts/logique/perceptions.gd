class_name Perceptions
extends RefCounted
## Vue et ouïe des ennemis (2026-12-28, demande de l'utilisateur), pour quitter une salle sans être vu (PassageDiscret).
## vue : portée en hauteurs de héros ; ouie : 1 = moyenne. ``vue`` et ``ouie`` se règlent par sorte dans l'éditeur des ennemis (donnees/ennemis.json, en % de ces valeurs).

const DEFAUT := {"vue": 3.8, "ouie": 1.0}
const SORTES := {
	"archer": {"vue": 5.0},
	"loup": {"vue": 3.0, "ouie": 1.8},
	"defenseur": {"vue": 3.3},
	"squelette": {"vue": 3.4, "ouie": 0.6},
	"guerrier_squelette": {"vue": 3.4, "ouie": 0.6},
	"mage_squelette": {"vue": 4.0, "ouie": 0.7},
	"elementaliste_squelette": {"vue": 4.0, "ouie": 0.7},
}
## Élites et porteurs : plus aux aguets.
const ELITE := 1.15


static func de_sorte(s: String) -> Dictionary:
	var r := DEFAUT.duplicate()
	r.merge(SORTES.get(DonneesEnnemis.sous_classe_de(s), {}), true)
	for c in ["vue", "ouie"]:
		r[c] *= part(s, c)
	return r


## Réglage de l'éditeur : 1 = normal.
static func part(s: String, c: String) -> float:
	return clampf(float(DonneesEnnemis.sorte(s).get(c, 1.0)), 0.2, 3.0)


static func de_presence(p: Dictionary) -> Dictionary:
	var membres := Aventure.membres(p)
	var s := DonneesEnnemis.sorte_de(membres[0]) if not membres.is_empty() else ""
	var r := de_sorte(s)
	if p.get("elite", false) or p.get("genre") in ["porteur", "imbattable"]:
		r["vue"] *= ELITE
	r["nom"] = String(DonneesEnnemis.NOMS.get(s, "Ennemi")) if p.get("genre") != "imbattable" else "Chevalier de la mort"
	return r


## « vue moyenne, ouïe fine »
static func texte(r: Dictionary) -> String:
	var v: float = r["vue"]
	var o: float = r["ouie"]
	return "vue %s, ouïe %s" % ["courte" if v < 3.4 else ("longue" if v > 4.3 else "moyenne"), "faible" if o < 0.8 else ("très fine" if o > 1.5 else "moyenne")]
