class_name Competences
extends RefCounted
## Fabrique des compétences et des sorts à partir des données exportées du jeu Python.
##
## ``Competences.creer("Coup_d_epee")`` remplace ``Coup_d_epee()`` : les tirages
## au hasard des dégâts (``random.randint``) sont refaits à chaque création, puis la
## compétence est préparée (BasesCompetences.preparer : corrections de base et
## normalisation), comme ``__init_subclass__``.

static var _competences := {}
static var _sorts := {}
static var _ordre_sorts := []
## Copies (clé « copie_de » d'une entrée de competences.json ou sorts.json, 2026-11-15) : nom de classe -> compétence
## d'origine. Une compétence est la même pour tout le monde (demande de l'utilisateur) ; quand les ennemis doivent en
## avoir une autre version, c'est une copie (Coup_d_epee_mineur...). Elle reprend les corrections de base et le palier
## de l'originale (originale()), mais a ses propres dés. Un sort copié n'entre pas dans le grimoire du héros.
static var _copies := {}
## Compétences des ennemis réunies (2026-12-29) : ancien nom de classe -> nouveau, pour les parties et réglages déjà enregistrés.
const REUNIES := {"Epee_rouillee": "Coup_d_epee_mineur", "Epee_longue_rouillee": "Coup_d_epee_mineur", "Lame_ebrechee": "Coup_d_epee_mineur",
	"Taillade_furieuse": "Double_coup_d_epee"}


static func _charger() -> void:
	if not _competences.is_empty():
		return
	for c in U.charger_json("competences.json"):
		_competences[c["classe"]] = c["args"]
		if c.has("copie_de"):
			_copies[c["classe"]] = String(c["copie_de"])
	for s in U.charger_json("sorts.json"):
		_sorts[s["classe"]] = s
		if s.has("copie_de"):
			_copies[s["classe"]] = String(s["copie_de"])
		else:
			_ordre_sorts.append(s["classe"])


## Compétence d'origine d'une copie (elle-même sinon) : sert aux tables rangées par nom (BasesCompetences,
## ValeurCompetences, Formules.DES_COMPETENCES quand la copie n'a pas ses propres dés).
static func originale(nom_classe: String) -> String:
	_charger()
	return String(_copies.get(nom_classe, nom_classe))


## Noms de classe des sorts du grimoire, dans l'ordre des éléments puis des paliers (classes_de_sorts).
static func classes_de_sorts() -> Array:
	_charger()
	return _ordre_sorts


## Noms de classe des compétences, par ordre alphabétique.
static func classes_de_competences() -> Array:
	_charger()
	var noms := _competences.keys()
	for n in _copies:  # sorts copiés : hors du grimoire, mais réglables dans l'éditeur
		if _sorts.has(n):
			noms.append(n)
	noms.sort()
	return noms


## Vrai si la compétence ou le sort existe encore (35 compétences et sorts gardés depuis l'épuration du 2026-11-06).
static func existe(nom_classe: String) -> bool:
	_charger()
	nom_classe = REUNIES.get(nom_classe, nom_classe)
	return _sorts.has(nom_classe) or _competences.has(nom_classe) or DonneesEnnemis.base_de(nom_classe) != ""


static func _valeur(v):
	if v is Dictionary and v.has("alea"):
		return randi_range(int(v["alea"][0]), int(v["alea"][1]))
	return U.entiers(v)


## Crée une compétence ou un sort par le nom de sa classe Python.
## ``sans_editions`` : sans les réglages de l'éditeur des ennemis (pour montrer les valeurs d'origine).
static func creer(nom_classe: String, sans_editions := false) -> Competence:
	_charger()
	nom_classe = REUNIES.get(nom_classe, nom_classe)
	var demande := nom_classe
	# Nouvelle compétence de l'éditeur (DonneesEnnemis) : copie d'une compétence existante, puis ses réglages
	if not _sorts.has(nom_classe) and not _competences.has(nom_classe) and DonneesEnnemis.base_de(nom_classe) != "":
		nom_classe = DonneesEnnemis.base_de(nom_classe)
	var comp: Competence
	if _sorts.has(nom_classe):
		var s: Dictionary = _sorts[nom_classe]
		comp = Sort.new()
		comp.initialiser_sort(nom_classe, s["element"], int(s["palier"]), s["fiche"])
	elif _competences.has(nom_classe):
		var args := {}
		var brut: Dictionary = _competences[nom_classe]
		for cle in brut:
			args[cle] = _valeur(brut[cle])
		comp = Competence.new()
		comp.initialiser(nom_classe, args)
	else:
		push_error("Compétence inconnue : " + nom_classe)
		return null
	BasesCompetences.preparer(comp)
	if not sans_editions:
		DonneesEnnemis.appliquer_competence(comp, demande)  # réglages de l'éditeur des ennemis (2026-11-04)
	return comp
