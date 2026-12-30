extends SceneTree
## Camelote (« Divers ») vendable à tous les marchands et catégorie « Tout » de l'inventaire (2026-12-28).
var echecs := 0

func verifier(ok: bool, quoi: String) -> void:
	if not ok:
		echecs += 1
		print("ÉCHEC : ", quoi)

func _initialize() -> void:
	Ecrans.racine = root
	Sauvegarde.reinitialiser_monde()
	var h := Personnage.nouveau()
	var bric = ObjetsDivers.depuis_catalogue("Gobelet en argent")
	h.inventaire = [bric, Arme.generer_arme(), Armure.generer_armure(), GenerationObjets.generer_bijou(), Consommable.creer_potion("pv", 1),
		ObjetsDivers.depuis_catalogue("Pomme"), ObjetsDivers.au_hasard("ingredient")]
	h._d["cles"] = 2
	var Menu = load("res://scripts/ecrans/menu_marchand.gd")
	var marchands := [Marchand.nouveau()]
	marchands[0]._d["inventaire"] = []
	for role in Marchand.APPRENTIS:
		marchands.append(Marchand.boutique({"role": role}, h))
	for m in marchands:
		var e = Menu.new().preparer(m, h)
		e.onglet = "Vendre"
		verifier(bric in e.source_onglet(), "%s achète la camelote" % m.nom)
		verifier("Divers" in e.categories_boutique(), "%s : catégorie Divers" % m.nom)
		e.categories["Vendre"] = "Divers"
		var avant := int(h.piece_or)
		e.transaction(bric)
		verifier(int(h.piece_or) == avant + 25 and not bric in h.inventaire, "%s : vendue 25 PO" % m.nom)
		h.inventaire.append(bric)
		e.free()
	var inv = load("res://scripts/ecrans/menu_inventaire.gd").new().preparer(h)
	inv.categorie_active = "Tout"
	verifier(inv._liste().size() == h.inventaire.size() + 1, "Tout : %d lignes pour %d objets et les clés" % [inv._liste().size(), h.inventaire.size()])
	verifier(inv.compte_categorie(h, "Tout") == h.inventaire.size() + 2, "compte de Tout")
	inv.free()
	print("BILAN camelote : %d échec(s)" % echecs)
	quit(1 if echecs else 0)
