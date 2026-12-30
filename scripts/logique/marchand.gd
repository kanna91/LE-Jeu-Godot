class_name Marchand
extends Dyn
## Marchand itinérant : vend, achète et rachète des objets.

const MAJORATION_ACHAT := 1.35


static func nouveau(nom := "marchand en fuite", donjon = "") -> Marchand:
	var m := Marchand.new()
	m._d["nom"] = nom
	m._d["inventaire"] = null
	m._d["donjon"] = donjon
	return m


## Nouveau stock : 2 à 4 armes, 2 à 4 armures, 1 à 3 bijoux, potions de soin et de mana, 1 à 3 potions au hasard,
## 2 à 4 nourritures, de quoi cuisiner (ajouter_cuisine), parfois une page de recette.
func generer_inventaire() -> void:
	_d["inventaire"] = []
	for _i in randi_range(2, 4):
		_d["inventaire"].append(Arme.generer_arme())
	for _i in randi_range(2, 4):
		_d["inventaire"].append(Armure.generer_armure())
	for _i in randi_range(1, 3):
		_d["inventaire"].append(GenerationObjets.generer_bijou())
	ajouter_potion("pv", 1)
	ajouter_potion("mana", 1)
	for _i in randi_range(1, 3):
		ajouter_potion()
	for _i in randi_range(2, 4):
		var o = ObjetsDivers.au_hasard("nourriture")
		if o != null:
			_d["inventaire"].append(o)
	ajouter_cuisine(U.ga(_d["donjon"], "personnage", null) if _d["donjon"] is Dyn else null)
	if randf() < 0.3:
		_d["inventaire"].append(ObjetsDivers.depuis_catalogue("Page de livre de cuisine"))


## De quoi cuisiner (2026-12-28, demande de l'utilisateur) : les ingrédients de PLATS_VENDUS plats (la moitié parmi les recettes
## que ``joueur`` connaît, les autres à découvrir) et MATERIEL_CUISINE. Une seule fois par marchand.
const PLATS_VENDUS := 4
const MATERIEL_CUISINE := ["Marmite", "Seau en bois", "Silex", "Amadou", "Amadou", "Amadou", "Morceau de bois", "Morceau de bois", "Morceau de bois"]


func ajouter_cuisine(joueur) -> void:
	if possede("cuisine_ajoutee"):
		return
	_d["cuisine_ajoutee"] = true
	var connues: Array = Cuisine.connues(joueur).duplicate() if joueur != null else []
	var autres: Array = Cuisine.donnees()["recettes"].map(func(r): return String(r["nom"])).filter(func(n): return not n in connues)
	connues.shuffle()
	autres.shuffle()
	var plats: Array = connues.slice(0, PLATS_VENDUS / 2)
	plats += autres.slice(0, PLATS_VENDUS - plats.size())
	for nom in plats:
		for n in Cuisine.achats(Cuisine.recette_nommee(nom)):
			_d["inventaire"].append(ObjetsDivers.depuis_catalogue(n))
	for n in MATERIEL_CUISINE:
		_d["inventaire"].append(ObjetsDivers.depuis_catalogue(n))


## Boutiques des apprentis (2026-12-28, demande de l'utilisateur) : rôle du commis → son maître (recette vendue) et ce qu'il achète.
const APPRENTIS := {
	"apprenti_alchimiste": {"nom": "apprenti alchimiste", "artisan": "alchimiste", "categories": ["Consommables", "Ingrédients"]},
	"apprenti_forgeron": {"nom": "apprenti forgeron", "artisan": "armurier", "categories": ["Armes", "Armures"]},
	"assistante": {"nom": "assistante de l'enchanteresse", "artisan": "enchanteur", "categories": ["Bijoux"]},
	# Commis de cuisine (même jour) : pas de maître, donc pas de recette d'artisan ; voir ajouter_cuisine
	"cuisine": {"nom": "commis de cuisine", "artisan": "", "categories": ["Nourriture", "Ingrédients", "Divers"]},
}
## Valeur d'une recette vendue : tant de fois le prix de l'amélioration qu'elle permet (choix de Claude).
const VALEUR_RECETTE := 2


## Réapprovisionnement (2026-12-28, demande de l'utilisateur) : tous les stocks changent toutes les PERIODE_STOCK secondes de jeu, hors
## menus (``joueur.temps_hors_menus`` : exploration et combats). Les TRAJET dernières secondes, l'apprenti est à sa réserve (RESERVES) :
## sa boutique est fermée, et il en revient avec le nouveau stock. Ce que le héros a vendu reste à racheter.
const PERIODE_STOCK := 3600.0
const TRAJET := 300.0
## Réserve de chaque apprenti : image d'une salle de son niveau, et sa place dedans (pixels du fond de 768 px ; choix de Claude).
const RESERVES := {
	"cuisine": {"image": "bloc_cuisine_cellier_g", "pos": [255, 395]},
	"apprenti_alchimiste": {"image": "bloc_laboratoire_reserve", "pos": [270, 405]},
	"apprenti_forgeron": {"image": "bloc_laboratoire_fourneaux_chaudron", "pos": [340, 430]},
	"assistante": {"image": "bloc_bibliotheque_archives", "pos": [232, 415]},
}


static func temps(joueur) -> float:
	return U.num(joueur, "temps_hors_menus")


static func avancer(joueur, secondes: float) -> void:
	joueur._d["temps_hors_menus"] = temps(joueur) + secondes


## Numéro du stock en cours : il augmente de 1 à chaque réapprovisionnement.
static func numero_stock(joueur) -> int:
	return int(temps(joueur) / PERIODE_STOCK)


## Secondes de jeu avant le prochain stock.
static func prochain_stock(joueur) -> float:
	return PERIODE_STOCK - fmod(temps(joueur), PERIODE_STOCK)


## Les apprentis sont-ils partis chercher leur marchandise ?
static func en_course(joueur) -> bool:
	return joueur != null and prochain_stock(joueur) <= TRAJET


## « 42 min », « 1 min » : le temps de jeu avant le prochain stock.
static func attente(joueur) -> String:
	return "%d min" % maxi(1, ceili(prochain_stock(joueur) / 60.0))


## Vrai (une fois) si le stock date d'avant le dernier réapprovisionnement. Un marchand d'une ancienne partie garde le sien jusqu'au prochain.
func _a_renouveler(joueur) -> bool:
	var numero := numero_stock(joueur)
	var perime := possede("numero_stock") and int(_d["numero_stock"]) < numero
	_d["numero_stock"] = numero
	return perime


## Boutique de l'apprenti ``p`` (présence du plan, donc gardée dans la sauvegarde), remplie à la première visite :
## alchimiste : 4 potions ; forgeron : 2 armes et 2 armures ; assistante : 2 anneaux et 1 amulette ; et une recette de leur
## maître que le héros ne connaît pas.
static func boutique(p: Dictionary, joueur) -> Marchand:
	var r: Dictionary = APPRENTIS[p["role"]]
	var neuve := not p.has("boutique")
	if neuve:
		p["boutique"] = nouveau(r["nom"])
		p["boutique"]._d["categories"] = r["categories"].duplicate()
	if p["boutique"]._a_renouveler(joueur) or neuve:
		var m: Marchand = p["boutique"]
		m._d["inventaire"] = []
		m._d.erase("cuisine_ajoutee")
		match String(p["role"]):
			"cuisine":
				m.ajouter_cuisine(joueur)
			"apprenti_alchimiste":
				for sorte in ["pv", "pv", "mana", "mixte"]:
					m.ajouter_potion(sorte)
			"apprenti_forgeron":
				for _i in 2:
					m._d["inventaire"].append(GenerationObjets.generer_objet("arme"))
				for _i in 2:
					m._d["inventaire"].append(GenerationObjets.generer_armure())
			"assistante":
				for emplacement in ["anneau", "anneau", "amulette"]:
					m._d["inventaire"].append(GenerationObjets.generer_objet(emplacement))
		var inconnues := AmeliorationsArmes.toutes_les_recettes().filter(func(id): return AmeliorationsArmes.lire_recette(id)[0] == r["artisan"] \
			and not AmeliorationsArmes.connait(joueur, id))
		if not inconnues.is_empty():
			var id: String = inconnues.pick_random()
			var o := ObjetsDivers.creer(AmeliorationsArmes.nom_recette(id), "recette",
				AmeliorationsArmes.prix(r["artisan"], AmeliorationsArmes.lire_recette(id)[2]) * VALEUR_RECETTE,
				"Apprise dès l'achat : son maître pourra s'en servir sur vos armes.")
			o._d["recette"] = id
			m._d["inventaire"].append(o)
	var b: Marchand = p["boutique"]
	# Une recette apprise entre-temps ailleurs n'est plus proposée
	b._d["inventaire"] = b._d["inventaire"].filter(func(o): return not AmeliorationsArmes.connait(joueur, String(U.ga(o, "recette", ""))))
	return b


## Achat d'une recette : elle est apprise tout de suite. Renvoie le message.
func acheter_recette(objet, personnage) -> String:
	var prix := prix_achat(objet, personnage)
	if personnage.piece_or < prix or not objet in _d["inventaire"]:
		return "Or insuffisant."
	personnage.piece_or -= prix
	Statistiques.noter(personnage, "or_depense", prix)
	_d["inventaire"].erase(objet)
	return AmeliorationsArmes.apprendre(personnage, objet._d["recette"])


func ajouter_potion(type_potion = null, niveau = null) -> void:
	if type_potion == null:
		type_potion = ["pv", "mana", "mixte"].pick_random()
	if niveau == null:
		niveau = randi_range(1, 3)
	_d["inventaire"].append(Consommable.creer_potion(type_potion, niveau))


## Ouvre l'écran du marchand (stock généré à la première visite).
func menu_marchand(donjon, personnage) -> void:
	if _a_renouveler(personnage) or _d["inventaire"] == null:
		_d["donjon"] = donjon
		_d.erase("cuisine_ajoutee")
		generer_inventaire()
	ajouter_cuisine(personnage)  # marchand rencontré dans une ancienne partie
	await Ecrans.menu_marchand(U.ga(donjon, "fenetre", null), self, personnage)


## Prix de vente du marchand : valeur + 35 %, moins les talents de marchandage, ± 5 % par point de karma.
static func prix_achat(objet, acheteur = null) -> int:
	return int(objet.valeur * MAJORATION_ACHAT * Talents.facteur_prix(acheteur) * Karma.facteur_prix(acheteur))


## Or que le marchand donne au joueur pour un objet : sa valeur, toujours (le karma ne change que ce que le marchand
## vend, décision de l'utilisateur du 2026-10-31). ``_vendeur`` : gardé pour de futures nuances.
static func prix_vente(objet, _vendeur = null) -> int:
	return int(objet.valeur)


## Prix pour racheter un objet vendu : sa valeur, ± 5 % par point de karma (comme les autres prix).
static func prix_rachat(objet, acheteur = null) -> int:
	return int(objet.valeur * Karma.facteur_prix(acheteur))


func acheter(objet, personnage) -> bool:
	var prix := prix_achat(objet, personnage)
	if personnage.piece_or < prix:
		print("Or insuffisant.")
		return false
	if objet in _d["inventaire"]:
		personnage.piece_or -= prix
		Statistiques.noter(personnage, "or_depense", prix)
		_d["inventaire"].erase(objet)
		personnage.recevoir_objet(objet)
		print("%s a acheté %s pour %d or." % [personnage.nom, objet.nom, prix])
		return true
	print("L'objet n'est plus disponible chez le marchand.")
	return false


func racheter(objet, personnage) -> bool:
	var proposes: Array = U.ga(self, "objets_a_racheter", [])
	var prix := prix_rachat(objet, personnage)
	if not (objet in proposes):
		return false
	if personnage.piece_or < prix:
		print("Or insuffisant.")
		return false
	personnage.piece_or -= prix
	Statistiques.noter(personnage, "or_depense", prix)
	proposes.erase(objet)
	personnage.recevoir_objet(objet)
	print("%s a racheté %s pour %d or." % [personnage.nom, objet.nom, prix])
	return true


func vendre(objet, personnage) -> bool:
	if objet in personnage.inventaire:
		personnage.inventaire.erase(objet)
		var gain := prix_vente(objet, personnage)
		personnage.piece_or += gain
		print("%s a vendu %s pour %d or." % [personnage.nom, objet.nom, gain])
		if not personnage.possede("vente_historique"):
			personnage.vente_historique = []
		personnage.vente_historique.append(objet)
		if not possede("objets_a_racheter"):
			_d["objets_a_racheter"] = []
		_d["objets_a_racheter"].append(objet)
		return true
	print("L'objet n'est pas dans l'inventaire du joueur.")
	return false
