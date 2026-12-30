extends Ecran
## Journal du joueur (donjon d'aventure), trois onglets :
## - « Journal » : ce que les diablotins lui ont appris dans cette partie, classé par sujet, le plus récent en haut de
##   chaque sujet (``Rencontres.noter_journal``) ;
## - « Recettes » (2026-12-27) : les recettes d'amélioration d'arme connues, l'artisan qui s'en sert, où il est, son prix ;
## - « Glossaire » : les informations générales sur les ennemis, apprises au fil des parties et gardées par le compte
##   même après une mort (``Compte.glossaire``, demande de l'utilisateur, 2026-10-31), dans l'ordre où elles ont été
##   apprises.
## Touche J (exploration) ou menu Pause. Onglets : clic, ← →, G. Molette, flèches : défiler ; Échap, J ou « Fermer ».

const ONGLETS := ["Journal", "Recettes", "Glossaire"]

var joueur
var donjon
var fond_capture: Texture2D
var cadre := Rect2(70, 50, Ui.LARGEUR - 140, Ui.HAUTEUR - 110)
var bouton := Rect2(Ui.LARGEUR - 200, Ui.HAUTEUR - 52, 130, 36)
## Lignes à afficher : [texte, couleur, taille, gras].
var lignes: Array = []
var defilement := 0
var visibles := 1
var onglet := "Journal"
var onglet_rects := {}


func preparer(j, capture: Texture2D, d = null) -> Ecran:
	joueur = j
	donjon = d
	fond_capture = capture
	particules_fond = false
	for i in ONGLETS.size():
		onglet_rects[ONGLETS[i]] = Rect2(cadre.position.x + 20 + i * 140, cadre.position.y + 46, 132, 30)
	visibles = int((cadre.size.y - 104) / Ui.hauteur_ligne(15))
	_remplir()
	return self


func _remplir() -> void:
	lignes.clear()
	defilement = 0
	if onglet == "Glossaire":
		_remplir_glossaire()
	elif onglet == "Recettes":
		_remplir_recettes()
	else:
		_remplir_journal()


func _remplir_recettes() -> void:
	var largeur := cadre.size.x - 50
	for pnj in AmeliorationsArmes.PNJ:
		var recettes := Rencontres.recettes_artisan(joueur, pnj)
		if recettes.is_empty():
			continue
		lignes.append([Dialogues.texte(pnj + "/nom"), Ui.OR, 18, true])
		var ou := "Parlez-lui %s, avec une arme et de l'or." % AmeliorationsArmes.LIEUX_PNJ[pnj]
		ou += _chemin_artisan(pnj)
		if pnj == "enchanteur":
			ou += " Ses dés s'ajoutent aux sorts offensifs, jamais aux coups d'arme."
		for morceau in Ui.decouper(ou, 15, false, largeur):
			lignes.append([morceau, Ui.DETAIL, 15, false])
		for r in recettes:
			lignes.append(["• %s — %s" % [AmeliorationsArmes.nom_recette(r[0]), Rencontres.prix_texte(pnj, r[2])], Ui.TEXTE, 15, false])
		lignes.append(["", Ui.TEXTE, 8, false])
	if lignes.is_empty():
		lignes.append(["Aucune recette pour l'instant. Fouillez les salles pour en trouver.", Ui.DETAIL, 15, false])


## « Il est salle 6 ; on y entre par la salle 86. » : numéro de sa salle et des passages déjà visités vers son niveau.
func _chemin_artisan(pnj: String) -> String:
	if donjon == null:
		return ""
	for etage in donjon.plan_donjon:
		for id in donjon.plan_donjon[etage]:
			if not donjon.plan_donjon[etage][id].get("presences", []).any(func(p): return p.get("role", "") == pnj):
				continue
			var entrees := []
			for e in donjon.plan_donjon:
				for s in donjon.plan_donjon[e]:
					var salle: Dictionary = donjon.plan_donjon[e][s]
					if e != etage and salle.get("visitee", false) and int(salle.get("passage_niveau", {}).get("niveau", -1)) == int(etage):
						entrees.append(str(s))
			var texte := " C'est la salle %s de ce lieu" % id
			if entrees.is_empty():
				return texte + ", dont vous n'avez pas encore trouvé l'entrée."
			return texte + " ; on y entre par %s de l'étage." % ("la salle " + entrees[0] if entrees.size() == 1 else "les salles " + " ou ".join(entrees))
	return ""


func _remplir_glossaire() -> void:
	var largeur := cadre.size.x - 50
	var glossaire := Compte.glossaire()
	for ennemi in glossaire:
		var connues: Array = glossaire[ennemi].filter(func(e): return Rencontres.info_ennemi_valide(String(e.get("cle", ""))))
		if connues.is_empty():
			continue
		lignes.append([ennemi, Ui.OR, 18, true])
		for e in connues:
			var morceaux := Ui.decouper(String(e.get("texte", "")), 15, false, largeur)
			for k in morceaux.size():
				lignes.append([("• " if k == 0 else "   ") + String(morceaux[k]), Ui.TEXTE, 15, false])
		lignes.append(["", Ui.TEXTE, 8, false])
	if lignes.is_empty():
		lignes.append(["Vous ne savez encore rien des créatures du donjon. Les diablotins, eux, savent...", Ui.DETAIL, 15, false])


func _remplir_journal() -> void:
	var entrees: Array = U.ga(joueur, "journal", [])
	var sujets := []
	for e in entrees:
		if not (e["sujet"] in sujets):
			sujets.append(e["sujet"])
	var largeur := cadre.size.x - 50
	for sujet in sujets:
		lignes.append([sujet, Ui.OR, 18, true])
		var du_sujet := entrees.filter(func(e): return e["sujet"] == sujet)
		du_sujet.reverse()
		for e in du_sujet:
			var texte: String = e["texte"] if String(sujet).begins_with("Étage") else "Étage %d — %s" % [int(e.get("etage", 1)), e["texte"]]
			var morceaux := Ui.decouper(texte, 15, false, largeur)
			for k in morceaux.size():
				lignes.append([("• " if k == 0 else "   ") + String(morceaux[k]), Ui.TEXTE, 15, false])
		lignes.append(["", Ui.TEXTE, 8, false])
	if lignes.is_empty():
		lignes.append(["Rien pour l'instant. Les diablotins savent beaucoup de choses...", Ui.DETAIL, 15, false])


func _changer_onglet(nom: String) -> void:
	if nom != onglet:
		onglet = nom
		_remplir()


func _dessiner_fond(ci: Control) -> void:
	if fond_capture != null:
		ci.draw_texture_rect(fond_capture, Ui.plein(ci), false)


func _dessiner(ci: Control) -> void:
	Ui.voile(ci, 200)
	Ui.panneau(ci, cadre, 235)
	Ui.texte(ci, onglet, Vector2(Ui.LARGEUR / 2, cadre.position.y + 22), Ui.OR, 24, true, null, "center")
	var s := souris()
	for nom in ONGLETS:
		Ui.onglet(ci, onglet_rects[nom], nom, nom == onglet, onglet_rects[nom].has_point(s))
	if onglet == "Glossaire":
		Ui.texte(ci, "Gardé d'une partie à l'autre", Vector2(cadre.end.x - 24, cadre.position.y + 61), Ui.DETAIL, 13, false, null, "midright")
	var y := cadre.position.y + 86
	for i in range(defilement, mini(lignes.size(), defilement + visibles)):
		var l: Array = lignes[i]
		Ui.texte(ci, l[0], Vector2(cadre.position.x + 24, y), l[1], l[2], l[3])
		y += Ui.hauteur_ligne(15)
	if lignes.size() > visibles:
		Ui.texte(ci, "Molette ou flèches : défiler (%d/%d)" % [mini(lignes.size(), defilement + visibles), lignes.size()],
			Vector2(cadre.position.x + 24, cadre.end.y + 18), Ui.DETAIL, 12, false, null, "midleft")
	Ui.bouton(ci, bouton, "Fermer", Ui.BOUTON_ROUGE, bouton.has_point(s))
	var z := []
	for nom in ONGLETS:
		z.append([["onglet", nom], onglet_rects[nom]])
	z.append([["fermer"], bouton])
	definir_zones(z, ["fermer"])


func _defiler(pas: int) -> void:
	defilement = clampi(defilement + pas, 0, maxi(0, lignes.size() - visibles))


func _evenement(ev: Dictionary) -> void:
	if ev["type"] == "touche":
		if ev["touche"] in [KEY_ESCAPE, KEY_J]:
			fermer()
		elif ev["touche"] in [KEY_DOWN, KEY_S]:
			_defiler(1)
		elif ev["touche"] in [KEY_UP, KEY_Z, KEY_W]:
			_defiler(-1)
		elif ev["touche"] in [KEY_LEFT, KEY_RIGHT, KEY_Q, KEY_D]:
			var pas := -1 if ev["touche"] in [KEY_LEFT, KEY_Q] else 1
			_changer_onglet(ONGLETS[posmod(ONGLETS.find(onglet) + pas, ONGLETS.size())])
		elif ev["touche"] == KEY_G:
			_changer_onglet("Journal" if onglet == "Glossaire" else "Glossaire")
	elif ev["type"] == "molette":
		_defiler(-3 if int(ev["sens"]) > 0 else 3)
	elif ev["type"] == "clic" and ev["bouton"] == 1:
		if bouton.has_point(ev["pos"]):
			fermer()
			return
		for nom in ONGLETS:
			if onglet_rects[nom].has_point(ev["pos"]):
				_changer_onglet(nom)
