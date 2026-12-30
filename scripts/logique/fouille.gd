class_name Fouille
extends RefCounted
## Objets à fouiller dans les salles peintes (idée 1 de IDEES_GAMEPLAY.md, règles validées le 2026-10-20).
##
## Chaque image de salle a des emplacements prévus (``donnees/objets_salles.json``, clé « emplacements » :
## sol contre un mur ou un pilier). À sa
## première visite, chaque salle du plan tire 0 à 2 objets parmi ces emplacements (``NOMBRE_OBJETS``),
## chacun d'un type permis par l'emplacement et d'une des 4 variantes d'image. Le tirage est enregistré
## dans la salle du plan (clé « objets », avec l'image pour laquelle il a été fait), donc dans la
## sauvegarde. Un objet ne se fouille qu'une fois (« fouille » : vrai) et le reste.
##
## Résultats (``RESULTATS``, en %) : squelette : 50 rien, 35 or, 15 objet qu'il portait (équipement).
## Les coffres et les étagères ont été retirés le 2026-10-20 (ils juraient avec le décor) ; ceux d'une
## ancienne sauvegarde disparaissent au chargement de la salle (``objets_salle``).

## Nombre d'objets d'une salle : {nombre : chance en %} (valeurs choisies par Claude, à ajuster).
const NOMBRE_OBJETS := {0: 30, 1: 45, 2: 25}
const VARIANTES := 4
const RESULTATS := {
	"squelette": [["rien", 50], ["or", 35], ["objet", 15]],
}
## Or trouvé : [minimum, maximum] (valeurs choisies par Claude ; un gobelin en donne ~30). Plus multiplié par l'étage
## depuis le 2026-11-15 (décision de l'utilisateur : un seul étage, l'or de l'étage 1 partout, cryptes comprises).
const OR := {"squelette": [10, 30]}
const NOMS := {"squelette": "le squelette"}

static var _emplacements := {}

## Butin posé à la main dans l'éditeur de zones (onglet « Butin », 2026-11-03) : clé « butins » du .json de la salle,
## [{x, y, categorie, objet, quantite, potion, rang}, ...] en pixels de l'image sans miroir. Il est là à chaque
## passage dans une salle qui utilise cette image (une fois par salle du plan) et se ramasse avec E.
## categorie : or, potion, arme, equipement, divers, nourriture, ingredient. objet : nom du catalogue (« » : au
## hasard ; equipement : « armure », « bijou » ou « »). quantite : or (0 : au hasard, comme un squelette) ou nombre
## d'objets. potion : pv, mana, mixte (« » : au hasard). rang : rang de l'arme ou de l'équipement (0 : selon l'étage).
## recette (2026-11-09) : recette d'amélioration d'arme (AmeliorationsArmes), apprise en la ramassant ; objet : son
## nom (« Recette d'alchimie (feu 1d3) »), « » : une que le héros ne connaît pas, au hasard.
const CATEGORIES_BUTIN := ["or", "potion", "arme", "equipement", "divers", "nourriture", "ingredient", "recette"]
const NOMS_BUTIN := {"or": "Or", "potion": "Potion", "arme": "Arme", "equipement": "Équipement", "divers": "Objet divers",
	"nourriture": "Nourriture", "ingredient": "Ingrédient", "recette": "Recette"}
## Image du butin au sol (images/objets_salles/butin_<image>.png) selon sa catégorie.
const IMAGES_BUTIN := {"or": "or", "potion": "potion"}
## Coffres et points de fouille posés dans l'éditeur de zones (2026-11-11, demande de l'utilisateur) : clés « coffres »
## et « fouilles » du .json de la salle. Coffre : {x, y, contenu} (image provisoire images/objets_salles/coffre.png en
## attendant la sienne ; il arrête le héros ; « Ouvrir (E) »). Point de fouille : {x, y, verbe, contenu}, invisible,
## posé sur un meuble peint (armoire, tonneau…) ; verbe « fouiller » ou « ouvrir » (« Fouiller (E) », « Ouvrir (E) »).
## contenu : liste de butins (mêmes réglages qu'un butin au sol, sans x ni y), tous reçus en une fois ; vide : rien.
## Chaque salle du plan les a une fois (comme le butin au sol).
const CONTENANTS := {"coffre": "coffres", "fouille": "fouilles"}
const VERBES := ["fouiller", "ouvrir"]
## Sorte de meuble d'un point de fouille (2026-11-11, demande de l'utilisateur ; clé « meuble », « divers » si absente) :
## nom dans l'éditeur, nom dans le jeu (« Fouiller la bibliothèque (E) », « Vous fouillez la bibliothèque… »).
## Potager, verger, végétation et ossements ajoutés le 2026-12-27 avec les lieux à fouiller des salles.
const MEUBLES := ["bibliotheque", "tapis", "tonneau", "caisse_nourriture", "alchimie", "forge", "debris", "potager", "verger",
	"vegetation", "ossements", "divers"]
const NOMS_MEUBLES := {"bibliotheque": "Bibliothèque", "tapis": "Tapis", "tonneau": "Tonneau", "caisse_nourriture": "Caisse de nourriture",
	"alchimie": "Fournitures d'alchimie", "forge": "Fournitures de forge", "debris": "Débris", "potager": "Potager",
	"verger": "Verger", "vegetation": "Végétation", "ossements": "Ossements", "divers": "Divers"}
const MEUBLES_JEU := {"bibliotheque": "la bibliothèque", "tapis": "le tapis", "tonneau": "le tonneau", "caisse_nourriture": "la caisse de nourriture",
	"alchimie": "les fournitures d'alchimie", "forge": "les fournitures de forge", "debris": "les débris", "potager": "le potager",
	"verger": "le verger", "vegetation": "la végétation", "ossements": "les ossements", "divers": ""}

## Lieux à fouiller d'une salle (2026-12-27, demande de l'utilisateur) : ce que montre son image (bibliothèque, tonneaux,
## ossements…), relevé dans ``donnees/lieux_fouille.json``. Réussie, une fouille donne toujours du butin (table du meuble) et
## vide le lieu ; ratée, elle ne donne rien et le lieu reste à fouiller. Jamais d'échec ni de bruit dans un refuge.
## Chances en % et bruit fait [min, max] (sur BRUIT_MAX, la barre de bruit de la salle) : valeurs de l'utilisateur (2026-12-28).
const CHANCES_LIEU := {"reussite": 25, "reussite_bruyante": 40, "echec": 25, "echec_bruyant": 10}
const BRUIT_LIEU := {"reussite": [10, 20], "reussite_bruyante": [30, 45], "echec": [10, 20], "echec_bruyant": [50, 65]}
## Nombre de trouvailles différentes d'une fouille réussie : {nombre : chance en %}. 1 ou 2, et 3 dans 5 % des cas : valeurs de
## l'utilisateur (2026-12-28, « 3 c'est trop ») ; le partage entre 1 et 2 est de Claude.
const TIRAGES := {1: 50, 2: 45, 3: 5}
## Ouvrir un coffre réussit toujours, mais grince un peu. Briser les chaînes d'un prisonnier s'entend de loin.
const BRUIT_COFFRE := 10
const BRUIT_CHAINES := 60
## Un combat s'entend aussi : [min, max] (valeurs de l'utilisateur, 2026-12-29).
const BRUIT_COMBAT := [30, 45]
## Barre pleine pour la énième fois dans la même salle : le geôlier vient (2 : règle de l'utilisateur, 2026-12-29).
const ALERTE_GEOLIER := 2
const BRUIT_MAX := 100
## Demandes de l'utilisateur (2026-12-30) : après un combat, le bruit ne remplit jamais la barre ; une salle redevient silencieuse
## BRUIT_OUBLI secondes de jeu hors menus (Marchand.temps) après le dernier bruit, que le héros y soit ou non ;
## ses barres déjà remplies (« alertes ») sont oubliées aussi : le geôlier ne vient qu'à la deuxième fois suivante.
const BRUIT_MAX_COMBAT := 99
const BRUIT_OUBLI := 360.0


## Oublie le bruit de ``salle`` s'il est assez ancien.
static func calmer(salle: Dictionary, joueur) -> void:
	if int(salle.get("bruit", 0)) <= 0 and int(salle.get("alertes", 0)) <= 0:
		return
	if not salle.has("bruit_temps"):  # ancienne partie : le compte commence maintenant
		salle["bruit_temps"] = Marchand.temps(joueur)
	elif Marchand.temps(joueur) - float(salle["bruit_temps"]) >= BRUIT_OUBLI:
		salle["bruit"] = 0
		salle["alertes"] = 0


static var _lieux := {}


## Lieux à fouiller de l'image ``image`` : [{meuble, nom, x, y}, ...] (x, y de 0 à 1, sans miroir) ; à défaut, ses recoins.
static func lieux(image: String) -> Array:
	if _lieux.is_empty():
		var d = JSON.parse_string(FileAccess.get_file_as_string("res://donnees/lieux_fouille.json"))
		_lieux = d.get("images", {}) if d is Dictionary else {}
		_lieux["_charge"] = []
	var liste: Array = _lieux.get(image, [])
	return liste if not liste.is_empty() else [{"meuble": "debris", "nom": "les recoins", "x": 0.5, "y": 0.8}]


## Geste du héros qui fouille le lieu ``l`` (MenuNavigation.lieux_salle) : « accroupi » pour ce qui est par terre, « debout » pour le reste.
const PAR_TERRE := ["tapis", "debris", "ossements", "potager"]
const NOMS_PAR_TERRE := ["les livres éparpillés", "les piles de livres", "les parchemins", "les paniers", "les broussailles", "les racines", "les buissons",
	"les fruits tombés", "l'estrade", "les recoins", "le squelette"]


static func geste(l: Dictionary) -> String:
	return "accroupi" if String(l.get("meuble", "")) in PAR_TERRE or String(l["nom"]) in NOMS_PAR_TERRE else "debout"


## Issue d'une fouille (clé de CHANCES_LIEU) ; toujours « reussite » dans un refuge.
static func tirer_issue(refuge := false) -> String:
	if refuge:
		return "reussite"
	return _tirer_pondere(CHANCES_LIEU.keys().map(func(k): return [k, CHANCES_LIEU[k]]))


static func reussie(issue: String) -> bool:
	return issue.begins_with("reussite")


## Bruit d'une fouille, tiré dans la fourchette de son issue.
static func bruit_lieu(issue: String) -> int:
	return randi_range(BRUIT_LIEU[issue][0], BRUIT_LIEU[issue][1])


## Butin d'une fouille réussie du meuble ``meuble`` : TIRAGES lignes différentes de sa table, sans les lignes vides (ni une
## recette déjà connue), et ses lignes « chance » (la potion des bibliothèques), tirées à part.
static func butin_certain(meuble: String, joueur, etage: int) -> String:
	var table: Array = tables_meubles().get(meuble, tables_meubles().get("divers", []))
	var restantes := table.filter(func(l): return l.has("categorie") and l.has("poids") and not _epuisee(l, joueur))
	var nombre: int = _tirer_pondere(TIRAGES.keys().map(func(k): return [k, TIRAGES[k]]))
	var trouve := []  # ce qui se ramasse
	var phrases := []  # recettes apprises : une phrase entière chacune
	while trouve.size() + phrases.size() < nombre and not restantes.is_empty():
		var ligne: Dictionary = _tirer_pondere(restantes.map(func(l): return [l, l["poids"]]))
		restantes.erase(ligne)
		_noter_trouvaille(ramasser(_butin_de(ligne, joueur), joueur, etage), trouve, phrases)
	for l in table:
		if l.has("chance") and randf() * 100.0 < float(l["chance"]):
			_noter_trouvaille(ramasser(_butin_de(l), joueur, etage), trouve, phrases)
	if trouve.is_empty() and phrases.is_empty():
		return ramasser({"categorie": "or", "quantite": randi_range(2, 6)}, joueur, etage)
	if not trouve.is_empty():
		phrases.push_front("Vous ramassez : %s." % ", ".join(trouve))
	return " ".join(phrases)


## Range le message d'un butin ramassé : dans ``trouve`` (son contenu) ou dans ``phrases`` (une recette) ; rien si le butin est vide.
static func _noter_trouvaille(message: String, trouve: Array, phrases: Array) -> void:
	if message == "Il n'y avait rien." or "connaissez déjà" in message:
		return
	if message.begins_with("Vous ramassez "):
		trouve.append(message.trim_prefix("Vous ramassez ").trim_prefix(": ").trim_suffix("."))
	else:
		phrases.append(message)


## Butin au hasard selon le meuble (2026-11-11, demande de l'utilisateur : « pas trop généreux ») : un point de fouille
## « hasard » tire une ligne de la table de son meuble dans ``donnees/fouilles.json`` (poids ; ligne sans catégorie =
## rien), en plus de son contenu réglé à la main. Les nouveaux points de fouille de l'éditeur sont « au hasard ».
static var _tables_meubles := {}


static func tables_meubles() -> Dictionary:
	if _tables_meubles.is_empty():
		var d = JSON.parse_string(FileAccess.get_file_as_string("res://donnees/fouilles.json"))
		_tables_meubles = d.get("meubles", {}) if d is Dictionary else {}
		_tables_meubles["_charge"] = true
	return _tables_meubles


## Un butin tiré pour le meuble ``meuble`` (définition comme un butin posé ; {} : rien).
static func tirer_selon_meuble(meuble: String, joueur = null) -> Dictionary:
	var table = tables_meubles().get(meuble, tables_meubles().get("divers", []))
	if not (table is Array) or table.is_empty():
		return {}
	var total := 0.0
	for l in table:
		total += float(l.get("poids", 0))
	var r := randf() * total
	var ligne: Dictionary = table[0]
	for l in table:
		r -= float(l.get("poids", 0))
		if r < 0:
			ligne = l
			break
	return _butin_de(ligne, joueur) if ligne.has("categorie") and not _epuisee(ligne, joueur) else {}


## Objets d'une ligne encore à trouver : sans les livres rares que ``joueur`` a déjà trouvés.
static func _restants(ligne: Dictionary, joueur) -> Array:
	return ligne["objets"].filter(func(n): return joueur == null or not ObjetsDivers.est_livre_rare(n) or ObjetsDivers.etat_livre(joueur, n) == "")


static func _epuisee(ligne: Dictionary, joueur) -> bool:
	return ligne.has("objets") and _restants(ligne, joueur).is_empty()


## Butin d'une ligne de table (définition comme un butin posé) : objet et nombre tirés.
static func _butin_de(ligne: Dictionary, joueur = null) -> Dictionary:
	var b := {"categorie": String(ligne["categorie"]), "objet": String(ligne.get("objet", "")), "quantite": 0}
	if ligne.has("objets") and not ligne["objets"].is_empty():
		b["objet"] = String(_restants(ligne, joueur).pick_random())
	if ligne.has("min"):
		b["quantite"] = randi_range(int(ligne["min"]), int(ligne.get("max", ligne["min"])))
	if ligne.has("artisan"):
		b["artisan"] = String(ligne["artisan"])
	return b


## Ce que le héros fouille ou ouvre au point de fouille ``c`` (« la bibliothèque », « » pour divers).
static func nom_meuble(c: Dictionary) -> String:
	return String(MEUBLES_JEU.get(String(c.get("meuble", "divers")), ""))


## Butin posé à la main sur une image de salle (clé « butins » de son .json).
static func butins(image: String) -> Array:
	var d := SallePeinte.lire_salle(image)
	var liste = d.get("butins", [])
	return liste if liste is Array else []


## Emplacements d'une image de salle : [{types, x, y, mur?}, ...] (coordonnées de l'image sans miroir).
static func emplacements(image: String) -> Array:
	if _emplacements.is_empty():
		var f := FileAccess.open("res://donnees/objets_salles.json", FileAccess.READ)
		var d = JSON.parse_string(f.get_as_text()) if f != null else null
		_emplacements = d.get("emplacements", {}) if d is Dictionary else {}
		_emplacements["_charge"] = true
	return _emplacements.get(image, [])


static func _tirer_pondere(table) -> Variant:
	var total := 0
	for ligne in table:
		total += int(ligne[1])
	var r := randi_range(1, total)
	for ligne in table:
		r -= int(ligne[1])
		if r <= 0:
			return ligne[0]
	return table[0][0]


## Fouille d'un corps d'ennemi vaincu (Aventure.cadavre, 2026-10-31). Depuis le 2026-11-15, réglée dans l'éditeur des
## ennemis (onglet Butin, DonneesEnnemis.butin_du_jeu) : un seul tirage pour le groupe avec la table de son premier
## membre (« fouille », ou « pacifique_tue » pour un groupe pacifique tué), puis les butins « fouille_par_membre » de
## chaque membre (1 viande crue par loup). Renvoie le message.
static func fouiller_corps(joueur, donjon, pacifique: bool, membres := []) -> String:
	var etage := Donjon.niveau_butin(donjon.salle_actuelle[0])
	Statistiques.noter(joueur, "objets_fouilles")
	var sorte := DonneesEnnemis.sorte_du_groupe(membres)
	var trouve := []
	if pacifique:
		trouve = cadeau(joueur, etage, DonneesEnnemis.butin_du_jeu(sorte, "pacifique_tue"))
	else:
		trouve = _tirage_corps(joueur, etage, DonneesEnnemis.butin_du_jeu(sorte, "fouille"))
	trouve += butins_par_membre(joueur, etage, membres)
	if trouve.is_empty():
		return "Vous fouillez le corps : rien d'intéressant."
	return "Vous fouillez le corps : " + ", ".join(trouve) + "."


## Tirage d'un corps : rien, de l'or ou un objet, selon les poids de la table ``t``. Renvoie ce qui est trouvé (textes).
static func _tirage_corps(joueur, etage: int, t: Dictionary) -> Array:
	var table := [["rien", int(t.get("rien", 0))], ["or", int(t.get("or", 0))], ["objet", int(t.get("objet", 0))]]
	if table.all(func(l): return l[1] <= 0):
		return []
	var resultat = _tirer_pondere(table.filter(func(l): return l[1] > 0))
	if resultat == "or":
		var gain := Karma.or_gagne(joueur, randi_range(int(t.get("or_min", 10)), maxi(int(t.get("or_min", 10)), int(t.get("or_max", 30)))))
		joueur.piece_or += gain
		return ["%d pièces d'or" % gain]
	if resultat == "objet":
		# Karma : rang plus ou moins haut (Karma.objet_butin)
		var objet = Karma.objet_butin(joueur, func(r): return GenerationObjets.generer_objet(null, r), clampi(etage, 1, 6))
		var equipe = joueur.recevoir_objet(objet)
		return ["%s%s" % [objet.nom, " (équipé)" if equipe else ""]]
	return []


## Cadeau d'or, de potion et d'équipement (corps d'un pacifique tué, pacifiques épargnés) : table ``t`` de l'éditeur
## (or_min, or_max, chances en % de « potion » et d'« equipement »). Renvoie ce qui est donné (textes).
static func cadeau(joueur, etage: int, t: Dictionary) -> Array:
	var trouve := []
	var or_max := maxi(int(t.get("or_min", 0)), int(t.get("or_max", 0)))
	if or_max > 0:
		var gain := Karma.or_gagne(joueur, randi_range(int(t.get("or_min", 0)), or_max))
		joueur.piece_or += gain
		trouve.append("%d pièces d'or" % gain)
	if randf() * 100.0 < float(t.get("potion", 0)):
		for _i in Karma.quantite_butin(joueur, 1):  # karma : 1 objet × facteur_butin
			var potion := Consommable.creer_potion("pv", Consommable.niveau_potion_etage(etage))
			joueur.recevoir_objet(potion)
			trouve.append(potion.nom)
	if randf() * 100.0 < float(t.get("equipement", 0)):
		var objet = Karma.objet_butin(joueur, func(r): return GenerationObjets.generer_objet(null, r), clampi(etage, 1, 6))
		joueur.recevoir_objet(objet)
		trouve.append(objet.nom)
	return trouve


## Butins « fouille_par_membre » de chaque membre (chacun tiré avec sa chance), regroupés : textes de ce qui est ramassé.
static func butins_par_membre(joueur, etage: int, membres: Array) -> Array:
	var gagnes := {}  # définition (texte) -> [butin, quantité totale]
	for m in membres:
		if not (m is Dictionary):
			continue
		for b in DonneesEnnemis.butin_du_jeu(DonneesEnnemis.sorte_de(m), "fouille_par_membre"):
			if b is Dictionary and randf() * 100.0 < float(b.get("chance", 0)):
				var cle := JSON.stringify(b)
				if not gagnes.has(cle):
					gagnes[cle] = [b, 0]
				gagnes[cle][1] += maxi(1, int(b.get("quantite", 1))) if String(b.get("categorie", "")) != "or" else int(b.get("quantite", 0))
	var textes := []
	for cle in gagnes:
		var b: Dictionary = Dictionary(gagnes[cle][0]).duplicate()
		b["quantite"] = gagnes[cle][1]
		var m := ramasser(b, joueur, etage)
		if not m.begins_with("Il n'y avait rien"):
			textes.append(m.trim_prefix("Vous ramassez ").trim_suffix("."))
	return textes


## Objets de la salle du plan ``salle`` affichée avec l'image ``image`` (tirés à la première visite).
static func objets_salle(salle: Dictionary, image: String) -> Array:
	if salle.get("objets_image", "") == image and salle.get("objets") is Array:
		var gardes := []
		for o in salle["objets"]:
			if RESULTATS.has(o.get("type", "")) or o.get("type", "") == "butin" or CONTENANTS.has(o.get("type", "")):
				gardes.append(o)  # types retirés depuis (coffre, étagère) : ils disparaissent
		salle["objets"] = gardes
		_ajouter_butins(gardes, image)
		return gardes
	var places := emplacements(image)
	var lignes := []
	for n in NOMBRE_OBJETS:
		lignes.append([n, NOMBRE_OBJETS[n]])
	var nombre := mini(int(_tirer_pondere(lignes)), places.size())
	var indices := range(places.size())
	indices.shuffle()
	var objets := []
	for i in indices.slice(0, nombre):
		var types: Array = places[i]["types"]
		objets.append({"emplacement": i, "type": types.pick_random(), "variante": randi_range(1, VARIANTES),
			"retourne": randf() < 0.5, "fouille": false})
	_ajouter_butins(objets, image)
	salle["objets"] = objets
	salle["objets_image"] = image
	return objets


## Ajoute aux objets d'une salle le butin, les coffres et les points de fouille posés sur son image (un objet par
## pose, « fouille » : ramassé, ouvert ou fouillé) ; retire ceux qui n'existent plus. Fait à chaque affichage : ce qui
## est posé après une sauvegarde apparaît aussi.
static func _ajouter_butins(objets: Array, image: String) -> void:
	_ajouter_poses(objets, SallePeinte.lire_salle(image))


## Même chose d'après les données ``d`` d'une image de salle (clés « butins », « coffres », « fouilles »).
static func _ajouter_poses(objets: Array, d: Dictionary) -> void:
	for type in ["butin", "coffre", "fouille"]:
		var cle: String = "butins" if type == "butin" else CONTENANTS[type]
		var poses = d.get(cle, [])
		if not (poses is Array):
			poses = []
		var deja := {}
		for o in objets.duplicate():
			if o.get("type", "") != type:
				continue
			var k := int(o.get("butin", -1))
			if k < 0 or k >= poses.size() or deja.has(k):
				objets.erase(o)
			else:
				deja[k] = true
				o["definition"] = poses[k].duplicate(true)  # suit les retouches de l'éditeur
		for k in poses.size():
			if not deja.has(k):
				objets.append({"type": type, "butin": k, "fouille": false, "definition": poses[k].duplicate(true)})


## Description d'affichage d'un objet tiré (pour SallePeinte.charger) : emplacement + type + image.
static func a_afficher(objets: Array, image: String) -> Array:
	var places := emplacements(image)
	var liste := []
	var poses := butins(image)
	for o in objets:
		if CONTENANTS.has(o.get("type", "")):
			var c: Dictionary = o.get("definition", {})
			liste.append({"type": o["type"], "x": c.get("x", 0), "y": c.get("y", 0), "fouille": o.get("fouille", false),
				"objet": "coffre" if o["type"] == "coffre" else "", "verbe": String(c.get("verbe", "fouiller")),
				"meuble": String(c.get("meuble", "divers")), "nom_meuble": nom_meuble(c)})
			continue
		if o.get("type", "") == "butin":
			if int(o["butin"]) >= poses.size():
				continue
			var b: Dictionary = poses[int(o["butin"])]
			liste.append({"type": "butin", "x": b["x"], "y": b["y"], "categorie": b.get("categorie", "or"),
				"objet": "butin_%s" % IMAGES_BUTIN.get(b.get("categorie", "or"), "sac"), "fouille": o.get("fouille", false)})
			continue
		if int(o["emplacement"]) >= places.size():
			continue
		var p: Dictionary = places[int(o["emplacement"])].duplicate()
		p["type"] = o["type"]
		p["objet"] = "%s_%d" % [o["type"], int(o["variante"])]
		p["retourne"] = o.get("retourne", false)
		p["fouille"] = o.get("fouille", false)
		liste.append(p)
	return liste


## Fouille un objet : applique le résultat et renvoie le message à afficher. ``certain`` : fouille réussie, jamais « rien ».
static func fouiller(objet: Dictionary, joueur, donjon, certain := false) -> String:
	if objet.get("fouille", false):
		return "Vous avez déjà fouillé %s." % NOMS.get(objet["type"], "cet objet")
	objet["fouille"] = true
	var etage := Donjon.niveau_butin(donjon.salle_actuelle[0])
	if objet.get("type", "") == "butin":
		return ramasser(objet.get("definition", {}), joueur, etage)
	if CONTENANTS.has(objet.get("type", "")):
		var c: Dictionary = objet.get("definition", {})
		if not certain or not (bool(c.get("hasard", false)) or c.get("contenu", []).is_empty()):
			return ouvrir(objet["type"], c, joueur, etage)
		# Lieu fouillé avec succès : son contenu posé à la main, puis le butin d'un lieu au lieu du seul tirage « au hasard »
		c = c.duplicate()
		c["hasard"] = false
		return ouvrir(objet["type"], c, joueur, etage).replace(" : rien d'intéressant.", ".") + " " + butin_certain(String(c.get("meuble", "divers")), joueur, etage)
	Statistiques.noter(joueur, "objets_fouilles")
	var genre: String = objet["type"]
	var resultat = _tirer_pondere(RESULTATS.get(genre, [["rien", 1]]).filter(func(l): return not certain or l[0] != "rien"))
	var nom: String = NOMS.get(genre, "l'objet")
	if resultat == "or":
		var bornes: Array = OR.get(genre, [10, 30])
		var gain := Karma.or_gagne(joueur, randi_range(bornes[0], bornes[1]))
		joueur.piece_or += gain
		return "Vous fouillez %s : %d pièces d'or !" % [nom, gain]
	if resultat == "objet":
		var trouve = Karma.objet_butin(joueur, func(r): return GenerationObjets.generer_objet(null, r), clampi(etage, 1, 6))
		var equipe = joueur.recevoir_objet(trouve)
		return "Le squelette portait encore %s%s." % [trouve.nom, " (équipé)" if equipe else ""]
	return "Vous fouillez %s : rien d'intéressant." % nom


## Ouvre un coffre ou fouille un point de fouille (``type`` : « coffre » ou « fouille », ``c`` : sa définition) : le
## héros reçoit tout son contenu ; renvoie le message.
static func ouvrir(type: String, c: Dictionary, joueur, etage: int) -> String:
	Statistiques.noter(joueur, "objets_fouilles")
	var verbe := "ouvrir" if type == "coffre" else String(c.get("verbe", "fouiller"))
	var debut := "Vous ouvrez le coffre" if type == "coffre" else ("Vous ouvrez" if verbe == "ouvrir" else "Vous fouillez")
	if type == "fouille" and nom_meuble(c) != "":
		debut += " " + nom_meuble(c)
	var messages := []
	for b in c.get("contenu", []):
		if b is Dictionary:
			messages.append(ramasser(b, joueur, etage))
	if type == "fouille" and bool(c.get("hasard", false)):
		var tire := tirer_selon_meuble(String(c.get("meuble", "divers")), joueur)
		if not tire.is_empty():
			messages.append(ramasser(tire, joueur, etage))
	# Karma positif (KARMA.md, C) : à chaque palier, +10 % de chance d'un objet en plus dans un coffre
	if type == "coffre" and randf() < Karma.chance_objet_en_plus(joueur):
		var objet = Karma.objet_butin(joueur, func(r): return GenerationObjets.generer_objet(null, r), clampi(etage, 1, 6))
		var equipe = joueur.recevoir_objet(objet)
		messages.append("Tout au fond : %s%s." % [objet.nom, " (équipé)" if equipe else ""])
	messages = messages.filter(func(m): return m != "Il n'y avait rien.")
	if messages.is_empty():
		return "%s : rien d'intéressant." % debut
	return "%s. %s" % [debut, " ".join(messages)]


## Ramasse un butin posé à la main (``b`` : sa définition, voir CATEGORIES_BUTIN) ; renvoie le message.
static func ramasser(b: Dictionary, joueur, etage: int) -> String:
	var categorie := String(b.get("categorie", "or"))
	var nom_objet := String(b.get("objet", ""))
	var quantite := maxi(0, int(b.get("quantite", 0)))
	var rang = int(b.get("rang", 0)) if int(b.get("rang", 0)) > 0 else clampi(etage, 1, 6)
	if categorie == "or":
		# Montant réglé au karma 0 : le karma le multiplie (Karma.facteur_butin, 2026-11-15), comme le montant au hasard
		var gain := Karma.or_gagne(joueur, quantite if quantite > 0 else randi_range(OR["squelette"][0], OR["squelette"][1]))
		joueur.piece_or += gain
		return "Vous ramassez %d pièces d'or." % gain
	if categorie == "cle":  # clé rouillée (sous un tapis), seulement dans donnees/fouilles.json
		joueur._d["cles"] = int(U.ga(joueur, "cles", 0)) + 1
		return "Vous ramassez : une clé rouillée (clés : %d)." % joueur.cles
	if categorie == "recette":
		return AmeliorationsArmes.apprendre(joueur, nom_objet, String(b.get("artisan", "")))
	var trouves := []
	# Karma (KARMA.md) : le nombre d'objets qu'on compte est multiplié (Karma.quantite_butin) ; une arme ou un
	# équipement garde son nombre, mais son rang peut monter ou descendre (Karma.objet_butin)
	var rare := ObjetsDivers.est_livre_rare(nom_objet)
	if rare and ObjetsDivers.etat_livre(joueur, nom_objet) != "":
		nom_objet = ""  # posé à la main, mais déjà trouvé : un objet ordinaire à la place
		rare = false
	elif rare:
		ObjetsDivers.noter_livre(joueur, nom_objet, "trouve")
		quantite = 1
	var unique := rare or categorie in ["arme", "equipement"]
	for _i in (maxi(1, quantite) if unique else Karma.quantite_butin(joueur, maxi(1, quantite))):
		var o = null
		match categorie:
			"potion":
				var sorte := String(b.get("potion", ""))
				o = Consommable.creer_potion(sorte if sorte in ["pv", "mana", "mixte"] else ["pv", "mana", "mixte"].pick_random(),
					Consommable.niveau_potion_etage(etage))
			"arme":
				o = Karma.objet_butin(joueur, func(r): return GenerationObjets.generer_objet("arme", r), rang)
			"equipement":
				if nom_objet == "bijou":
					o = Karma.objet_butin(joueur, func(r): return GenerationObjets.generer_bijou(r), rang)
				elif nom_objet == "armure":
					o = Karma.objet_butin(joueur, func(r): return GenerationObjets.generer_armure(r), rang)
				else:
					o = Karma.objet_butin(joueur, func(r): return GenerationObjets.generer_armure(r) if randf() < 0.7 else GenerationObjets.generer_bijou(r), rang)
			_:
				o = ObjetsDivers.depuis_catalogue(nom_objet) if nom_objet != "" else null
				if o == null:
					o = ObjetsDivers.au_hasard(categorie)
		if o == null:
			continue
		var equipe = joueur.recevoir_objet(o)
		trouves.append(o.nom + (" (équipé)" if equipe else ""))
	if trouves.is_empty():
		return "Il n'y avait rien."
	# Objets identiques regroupés : « 3 × Pomme »
	var comptes := {}
	var ordre := []
	for t in trouves:
		if not comptes.has(t):
			ordre.append(t)
			comptes[t] = 0
		comptes[t] += 1
	var textes := []
	for t in ordre:
		textes.append(t if comptes[t] == 1 else "%d × %s" % [comptes[t], t])
	return "Vous ramassez : %s." % ", ".join(textes)
