extends Ecran
## Boutique du marchand : onglets Acheter / Vendre / Rachat,
## huit catégories (« Divers » 2026-10-31, « Nourriture » et « Ingrédients » 2026-11-03), tri, bouton
## « Inventaire ». La vente en lot par rang a été retirée le 2026-12-29 (demande de l'utilisateur). Un clic (A) sur un article l'achète, le
## vend ou le rachète.

const ZONE_LISTE := Rect2(20, 106, 470, 372)
const HAUTEUR_LIGNE := 46
const AIDES := {"Acheter": "Clic / A : acheter", "Vendre": "Clic / A : vendre", "Rachat": "Clic / A : racheter"}
const TROP_CHER := Color8(230, 90, 80)
const LIGNE := Ui.LIGNE
const LIGNE_SURVOL := Ui.LIGNE_SURVOL
const BORDURE := Color8(150, 110, 60)
const JAUNE := Color8(255, 255, 0)
const ONGLETS := {"Acheter": Rect2(20, 20, 110, 34), "Vendre": Rect2(138, 20, 110, 34), "Rachat": Rect2(256, 20, 110, 34)}
## Catégories (« Nourriture » et « Ingrédients » ajoutées le 2026-11-03).
const SOUS_ONGLETS := ["Général", "Armes", "Armures", "Bijoux", "Consommables", "Nourriture", "Ingrédients", "Outils", "Divers"]
const BOUTON_INVENTAIRE := Rect2(Ui.LARGEUR - 380, Ui.HAUTEUR - 50, 170, 34)
const BOUTON_QUITTER := Rect2(Ui.LARGEUR - 195, Ui.HAUTEUR - 50, 170, 34)
const BOURSE := Rect2(Ui.LARGEUR - 200, 20, 180, 34)

const MenuInventaire := preload("res://scripts/ecrans/menu_inventaire.gd")

static var tri_actif := "arrivee"

var marchand
var joueur
var onglet := "Acheter"
var categories := {"Acheter": "Général", "Vendre": "Général", "Rachat": "Général"}
var defilement := 0.0
var message := ""
var couleur_message := Ui.OR
var message_fin := 0.0
var choix_categorie := Deroulant.nouveau("categorie", Rect2(20, 62, 252, 30))
var choix_tri := Deroulant.nouveau("tri", Rect2(280, 62, 210, 30))
## Boutique d'un apprenti (2026-12-28) : la salle derrière, et seulement ses catégories.
var fond_salle: Texture2D = null
var objets := []
var _survol = null


func preparer(m, j, fond: Texture2D = null) -> Ecran:
	fond_ecran = "salles/menu_marchand.png"
	marchand = m
	joueur = j
	for mode in DescriptionObjet.MODES_TRI:
		choix_tri.choix.append([mode, DescriptionObjet.MODES_TRI[mode]])
	if marchand.possede("categories"):
		fond_salle = fond if fond != null else Ecrans.capture()
		particules_fond = false
	couche_decoupee(ZONE_LISTE, _dessiner_articles)
	return self


func _dessiner_fond(ci: Control) -> void:
	if fond_salle != null:
		ci.draw_texture_rect(fond_salle, Ui.plein(ci), false)
		Ui.voile(ci, 205)
	else:
		super(ci)


func categories_boutique() -> Array:
	return ["Général"] + (categories_achetees() if onglet == "Vendre" else _avec_outils(marchand._d["categories"])) if marchand.possede("categories") else SOUS_ONGLETS


## Ce qu'un apprenti achète au héros : sa spécialité et, comme tous les marchands, la camelote (« Divers » ; demande de
## l'utilisateur, 2026-12-28).
func categories_achetees() -> Array:
	return _avec_outils(marchand._d["categories"] + ([] if "Divers" in marchand._d["categories"] else ["Divers"]))


## « Outils » (2026-12-29), pris dans « Divers », se montre juste avant lui ; les boutiques des anciennes parties ne le connaissent pas.
static func _avec_outils(liste: Array) -> Array:
	if "Outils" in liste or not "Divers" in liste:
		return liste
	var k := liste.find("Divers")
	return liste.slice(0, k) + ["Outils"] + liste.slice(k)


static func filtrer_objets(liste: Array, categorie: String) -> Array:
	if categorie == "Général":
		return liste.duplicate()
	return MenuInventaire.de_categorie(liste, categorie)


func prix_affiche(objet) -> int:
	match onglet:
		"Acheter":
			return Marchand.prix_achat(objet, joueur)
		"Rachat":
			return Marchand.prix_rachat(objet, joueur)
	return Marchand.prix_vente(objet, joueur)


func source_onglet() -> Array:
	var source: Array
	if onglet == "Acheter":
		source = U.ga(marchand, "inventaire", null) if U.ga(marchand, "inventaire", null) != null else []
	elif onglet == "Vendre":
		source = joueur.inventaire
		if marchand.possede("categories"):  # un apprenti n'achète que ce qu'il connaît, et la camelote
			source = source.filter(func(o): return categories_achetees().any(func(c): return not MenuInventaire.de_categorie([o], c).is_empty()))
	else:
		source = U.ga(marchand, "objets_a_racheter", [])
	return filtrer_objets(source, categories[onglet])


func articles() -> Array:
	return DescriptionObjet.trier(DescriptionObjet.regrouper(source_onglet()), tri_actif)


func transaction(obj) -> Array:
	var prix := prix_affiche(obj)
	if onglet == "Vendre":
		if marchand.vendre(obj, joueur):
			return ["Vendu : %s (+%d PO)" % [obj.nom, prix], Ui.OR]
		return ["%s n'est plus dans votre inventaire." % obj.nom, TROP_CHER]
	if joueur.piece_or < prix:
		return ["Pas assez d'or pour %s : il manque %d PO." % [obj.nom, int(prix - joueur.piece_or)], TROP_CHER]
	if onglet == "Acheter" and U.ga(obj, "sorte", "") == "recette":
		return [marchand.acheter_recette(obj, joueur), Ui.OR]
	var reussi: bool = marchand.acheter(obj, joueur) if onglet == "Acheter" else marchand.racheter(obj, joueur)
	if reussi:
		var equipe: bool = obj in joueur.equipements.values()
		return ["%s : %s (−%d PO)%s" % ["Acheté" if onglet == "Acheter" else "Racheté", obj.nom, prix, " — équipé" if equipe else ""], Ui.OR]
	return ["%s n'est plus disponible." % obj.nom, TROP_CHER]


func _mise_a_jour(_delta: float) -> void:
	var liste := articles()
	var defilement_max := maxf(0, liste.size() * HAUTEUR_LIGNE - ZONE_LISTE.size.y + 8)
	var cle = Manette.cle_selectionnee(self)
	for i in liste.size():
		var r := Rect2(ZONE_LISTE.position.x + 4, ZONE_LISTE.position.y + 4 + i * HAUTEUR_LIGNE - defilement, ZONE_LISTE.size.x - 18, HAUTEUR_LIGNE - 6)
		if cle == ["article", liste[i][2]]:
			if r.end.y > ZONE_LISTE.end.y:
				defilement += r.end.y - ZONE_LISTE.end.y
			elif r.position.y < ZONE_LISTE.position.y + 4:
				defilement -= ZONE_LISTE.position.y + 4 - r.position.y
	defilement = clampf(defilement, 0, defilement_max)
	objets = []
	for i in liste.size():
		var r := Rect2(ZONE_LISTE.position.x + 4, ZONE_LISTE.position.y + 4 + i * HAUTEUR_LIGNE - defilement, ZONE_LISTE.size.x - 18, HAUTEUR_LIGNE - 6)
		objets.append([liste[i][0], r, liste[i][2], liste[i][1]])


func _dessiner_articles(ci: Control) -> void:
	var s := souris()
	for o in objets:
		var obj = o[0]
		var r: Rect2 = o[1]
		if r.end.y < ZONE_LISTE.position.y or r.position.y > ZONE_LISTE.end.y:
			continue
		var survol := r.has_point(s) and ZONE_LISTE.has_point(s)
		var prix := prix_affiche(obj)
		var abordable: bool = onglet == "Vendre" or joueur.piece_or >= prix
		var couleur_rang: Color = DescriptionObjet.rang(obj)[1]
		Ui.rect(ci, r, LIGNE_SURVOL if survol else LIGNE, 0, 5)
		Ui.rect(ci, Rect2(r.position, Vector2(5, r.size.y)), couleur_rang, 0, 2)
		Ui.texte(ci, obj.nom, r.position + Vector2(14, 4), couleur_rang, 16, true, r.size.x - 120)
		Ui.texte(ci, MenuInventaire.resume_objet(obj), r.position + Vector2(14, 23), DescriptionObjet.COULEUR_DETAIL, 13, false, r.size.x - 120)
		if o[3] > 1:
			Ui.texte(ci, "%d PO" % prix, Vector2(r.end.x - 10, r.position.y + 4), Ui.OR if abordable else TROP_CHER, 16, true, null, "topright")
			Ui.texte(ci, "×%d" % o[3], Vector2(r.end.x - 10, r.position.y + 23), JAUNE, 14, true, null, "topright")
		else:
			Ui.texte(ci, "%d PO" % prix, Vector2(r.end.x - 10, r.position.y + 12), Ui.OR if abordable else TROP_CHER, 16, true, null, "topright")


func _dessiner(ci: Control) -> void:
	var s := souris()
	for nom in ONGLETS:
		var choisi: bool = nom == onglet
		Ui.onglet(ci, ONGLETS[nom], nom, choisi, ONGLETS[nom].has_point(s), 16)
	Ui.texte(ci, String(marchand.nom).left(1).to_upper() + String(marchand.nom).substr(1), Vector2(500, 26), Ui.OR, 17, true, 256)
	Ui.texte(ci, "Nouveau stock dans " + Marchand.attente(joueur), Vector2(500, 46), DescriptionObjet.COULEUR_DETAIL, 12, false, 256)
	choix_categorie.choix = categories_boutique().map(func(nom): return [nom, "Tout" if nom == "Général" else nom])
	choix_categorie.valeur = categories[onglet]
	choix_tri.valeur = tri_actif
	choix_categorie.dessiner_barre(ci, s)
	choix_tri.dessiner_barre(ci, s, "Tri : ")
	Ui.rect(ci, ZONE_LISTE.grow(4), Color8(12, 10, 16, 205), 0, 8)
	Ui.rect(ci, ZONE_LISTE.grow(4), BORDURE, 1, 8)
	_survol = null
	for o in objets:
		if o[1].has_point(s) and ZONE_LISTE.has_point(s):
			_survol = [o[0], o[1]]
	if objets.is_empty():
		var vide: String = {"Acheter": "Rien de ce genre à vendre ici.", "Vendre": "Vous n'avez rien de ce genre à vendre.",
			"Rachat": "Aucun objet vendu à racheter."}[onglet]
		Ui.texte(ci, vide, ZONE_LISTE.position + Vector2(14, 14), DescriptionObjet.COULEUR_DETAIL, 15)
	Ui.ascenseur(ci, ZONE_LISTE, defilement, maxf(0, objets.size() * HAUTEUR_LIGNE - ZONE_LISTE.size.y + 8), ZONE_LISTE.end.x - 8)
	Ui.rect(ci, BOURSE, Color8(12, 10, 16, 205), 0, 8)
	Ui.rect(ci, BOURSE, BORDURE, 1, 8)
	Ui.texte(ci, "Or : %d PO" % int(joueur.piece_or), BOURSE.position + Vector2(14, 8), Ui.OR, 17, true)
	Ui.texte(ci, AIDES[onglet] + " · molette : défiler", Vector2(24, Ui.HAUTEUR - 46), DescriptionObjet.COULEUR_DETAIL, 13)
	if message != "" and Animations.temps() < message_fin:
		Ui.texte(ci, message, Vector2(24, Ui.HAUTEUR - 28), couleur_message, 14, true, BOUTON_INVENTAIRE.position.x - 40)
	Ui.bouton(ci, BOUTON_INVENTAIRE, "Inventaire", Ui.BOUTON_BLEU, BOUTON_INVENTAIRE.has_point(souris()))
	Ui.bouton(ci, BOUTON_QUITTER, "Quitter", Ui.BOUTON_ROUGE, BOUTON_QUITTER.has_point(souris()))
	var z := []
	for nom in ONGLETS:
		z.append([["onglet", nom], ONGLETS[nom]])
	for d in [choix_categorie, choix_tri]:
		if d.ouvert:
			definir_zones(d.zones(), [d.nom, d.valeur])
			return
		z += d.zones()
	for o in objets:
		z.append([["article", o[2]], o[1]])
	z += [[["inventaire"], BOUTON_INVENTAIRE], [["quitter"], BOUTON_QUITTER]]
	definir_zones(z, ["article", objets[0][2]] if not objets.is_empty() else ["onglet", onglet])


func _dessiner_dessus(ci: Control) -> void:
	if choix_categorie.ouvert or choix_tri.ouvert:
		choix_categorie.dessiner_liste(ci, souris())
		choix_tri.dessiner_liste(ci, souris())
		return
	if _survol == null:
		return
	var prix := prix_affiche(_survol[0])
	var abordable: bool = onglet == "Vendre" or joueur.piece_or >= prix
	var libelle: String = {"Acheter": "Prix", "Vendre": "Vous en obtenez", "Rachat": "Prix de rachat"}[onglet]
	DescriptionObjet.dessiner_infobulle(ci, _survol[0], _survol[1], joueur, ["%s : %d PO" % [libelle, prix], Ui.OR if abordable else TROP_CHER],
		AIDES[onglet] if abordable else "Pas assez d'or")


func _evenement(ev: Dictionary) -> void:
	if ev["type"] == "touche" and ev["touche"] == KEY_ESCAPE:
		fermer()
	elif ev["type"] == "molette":
		defilement -= ev["sens"] * 30
	elif ev["type"] == "clic" and ev["bouton"] == 1:
		var pos: Vector2 = ev["pos"]
		if choix_categorie.ouvert and choix_categorie.clic(pos) or choix_tri.ouvert and choix_tri.clic(pos) \
				or choix_categorie.clic(pos) or choix_tri.clic(pos):
			if choix_categorie.valeur != categories[onglet]:
				categories[onglet] = choix_categorie.valeur
				defilement = 0
			tri_actif = choix_tri.valeur
			return
		for nom in ONGLETS:
			if ONGLETS[nom].has_point(pos) and nom != onglet:
				onglet = nom
				defilement = 0
		if ZONE_LISTE.has_point(pos):
			for o in objets:
				if o[1].has_point(pos):
					var t := transaction(o[0])
					message = t[0]
					couleur_message = t[1]
					message_fin = Animations.temps() + 2.5
					break
		if BOUTON_INVENTAIRE.has_point(pos):
			await Ecrans.menu_inventaire(joueur)
		elif BOUTON_QUITTER.has_point(pos):
			fermer()
