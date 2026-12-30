class_name Sauvegarde
extends RefCounted
## Sauvegarde et chargement des parties.
##
## Une partie (héros, donjon, état global des ennemis et des objets) est écrite
## dans ``user://sauvegardes/<nom>.sav`` : un résumé lisible seul, puis la partie.
## Les objets du jeu (Dyn) sont enregistrés par leur script et leur dictionnaire
## d'attributs ; les références partagées (lanceur d'une altération...) sont
## conservées. Trois emplacements, plus une sauvegarde temporaire (« Continuer »).

const DOSSIER := "user://sauvegardes"
const TEMPORAIRE := "temporaire"
const EMPLACEMENTS := ["emplacement_1", "emplacement_2", "emplacement_3"]
const VERSION := 1


static func chemin(nom: String) -> String:
	return "%s/%s.sav" % [DOSSIER, nom]


static func existe(nom: String) -> bool:
	return FileAccess.file_exists(chemin(nom))


static func supprimer(nom: String) -> void:
	if existe(nom):
		DirAccess.remove_absolute(chemin(nom))


# ---------------------------------------------------------------------------
# Encodage des objets
# ---------------------------------------------------------------------------

static func _encoder(v, table: Dictionary, objets: Dictionary):
	if v is Talent:
		return {"__talent": v.ident}
	if v is Dyn:
		var id: int = v.get_instance_id()
		if not table.has(id):
			table[id] = null  # réservé avant l'encodage (références circulaires)
			var donnees
			if v is ArbreDeTalent:
				donnees = {"__arbre": v.etat_sauvegarde()}
			else:
				donnees = _encoder(v._d, table, objets)
			table[id] = {"script": v.get_script().resource_path, "d": donnees}
		return {"__ref": id}
	if v is Dictionary:
		var d := {}
		for k in v:
			d[k] = _encoder(v[k], table, objets)
		return d
	if v is Array:
		var a := []
		for e in v:
			a.append(_encoder(e, table, objets))
		return a
	if v is Callable or v is Object:
		return null
	return v


static func _decoder(v, instances: Dictionary):
	if v is Dictionary:
		if v.size() == 1 and v.has("__ref"):
			return instances.get(v["__ref"])
		if v.size() == 1 and v.has("__talent"):
			return Talents.noeuds().get(v["__talent"])
		var d := {}
		for k in v:
			d[ObjetsDivers.ANCIENS_TITRES.get(k, k)] = _decoder(v[k], instances)
		return d
	if v is Array:
		var a := []
		for e in v:
			a.append(_decoder(e, instances))
		return a
	return ObjetsDivers.ANCIENS_TITRES.get(v, v) if v is String else v


static func _ecrire_objets(racine) -> Dictionary:
	var table := {}
	var encode = _encoder(racine, table, {})
	return {"racine": encode, "objets": table}


static func _lire_objets(donnees: Dictionary):
	var instances := {}
	var table: Dictionary = donnees["objets"]
	for id in table:
		var script = load(table[id]["script"])
		instances[id] = script.new()
	for id in table:
		var d = table[id]["d"]
		if d is Dictionary and d.has("__arbre"):
			instances[id].restaurer(d["__arbre"])
		else:
			instances[id]._d = _decoder(d, instances)
	for id in instances:
		if instances[id] is Competence:
			_oublier_ameliorations(instances[id])
	return _decoder(donnees["racine"], instances)


## Anciennes parties : l'amélioration des compétences est supprimée depuis le 2026-11-03 (l'utilisateur la reforge).
## Une compétence enregistrée avant reprend ses valeurs de base ; son nom, sa description, son niveau et son
## expérience sont gardés.
static func _oublier_ameliorations(comp) -> void:
	if not comp._d.has("ameliorations_possibles"):
		return
	var neuve = Competences.creer(str(comp._d.get("nom_classe", "")))
	if neuve == null:
		comp._d.erase("ameliorations_possibles")
		return
	for cle in ["nom", "description", "niveau", "experience", "experience_combat", "experience_pour_niveau_suivant"]:
		if comp._d.has(cle):
			neuve._d[cle] = comp._d[cle]
	comp._d = neuve._d


# ---------------------------------------------------------------------------
# Sauvegardes
# ---------------------------------------------------------------------------

## Enregistre la partie en cours (écrite à côté puis renommée).
static func sauvegarder(nom: String, joueur, donjon) -> void:
	DirAccess.make_dir_recursive_absolute(DOSSIER)
	var etage = donjon.salle_actuelle[0]
	var salle = donjon.salle_actuelle[1]
	var entete := {"version": VERSION, "date": Time.get_unix_time_from_system(), "nom": joueur.nom, "niveau": joueur.niveau,
		"etage": etage, "salle": salle, "pv": int(joueur.points_de_vie), "pv_max": int(joueur.points_de_vie_max),
		"or": int(joueur.piece_or)}
	var partie := _ecrire_objets({"joueur": joueur, "donjon": donjon})
	partie["compteur_etage_objet"] = Objet.compteur_etage_objet
	var provisoire := chemin(nom) + ".tmp"
	var fichier := FileAccess.open(provisoire, FileAccess.WRITE)
	if fichier == null:
		push_error("Impossible d'écrire la sauvegarde " + nom)
		return
	fichier.store_var(entete)
	fichier.store_var(partie)
	fichier.close()
	DirAccess.rename_absolute(provisoire, chemin(nom))


## Résumé d'une sauvegarde sans charger la partie (null si absente ou illisible).
static func resume(nom: String):
	if not existe(nom):
		return null
	var fichier := FileAccess.open(chemin(nom), FileAccess.READ)
	if fichier == null:
		return null
	var entete = fichier.get_var()
	return entete if entete is Dictionary else null


## Recharge une partie : [héros, donjon].
static func charger(nom: String, fenetre = null) -> Array:
	var fichier := FileAccess.open(chemin(nom), FileAccess.READ)
	fichier.get_var()
	var partie: Dictionary = fichier.get_var()
	# « bonus_globaux » des anciennes parties (renforcement des ennemis au repos, retiré le 2026-11-15) : ignoré
	Objet.compteur_etage_objet = partie["compteur_etage_objet"]
	var racine: Dictionary = _lire_objets(partie)
	var donjon = racine["donjon"]
	donjon.fenetre = fenetre
	var joueur = racine["joueur"]
	# Anciennes parties : le « chef » d'un groupe s'appelle « élite » depuis le 2026-10-31
	for etage in donjon.plan_donjon:
		for id in donjon.plan_donjon[etage]:
			for p in donjon.plan_donjon[etage][id].get("presences", []):
				if p is Dictionary and p.has("chef"):
					p["elite"] = p["chef"]
					p.erase("chef")
	# Anciennes parties : les sorts supprimés lors de l'épuration des compétences (2026-11-06) disparaissent
	for liste in ["magies_apprises", "magies_disponibles"]:
		joueur._d[liste] = Array(U.ga(joueur, liste, [])).filter(
			func(m): return m != null and Competences.existe(String(U.ga(m, "nom_classe", ""))))
	if joueur.mana < 0:  # parties enregistrées avec un mana négatif (corrigé le 2026-12-29)
		joueur.mana = 0
	joueur._d.erase("pv_dus")
	if not joueur._d.has("pv_endurance_10"):  # endurance passée à 10 PV tous les 2 points (2026-12-29)
		joueur.calculer_stats()
	for comp in joueur.magies_apprises + joueur.magies_disponibles + joueur.competence_de_base.values():
		_relire_reglages(comp)
	for cle in Objets.EMPLACEMENTS_EQUIPEMENT:
		if not joueur.equipements.has(cle):
			joueur.equipements[cle] = null
	return [joueur, donjon]


## Les réglages de l'atelier des sorts valent aussi pour une partie déjà commencée (2026-12-28) : à chaque chargement, le sort ``comp``
## reprend ses coûts, ses dégâts réglés et ses altérations du moment.
static func _relire_reglages(comp) -> void:
	var neuf = Competences.creer(String(comp._d.get("nom_classe", ""))) if Competences.existe(String(comp._d.get("nom_classe", ""))) else null
	if neuf == null:
		return
	for champ in DonneesEnnemis.CHAMPS_COMPETENCE + Competence.EFFETS_PROPRES:
		if neuf._d.has(champ):
			comp._d[champ] = neuf._d[champ]
		else:
			comp._d.erase(champ)


## Remet à zéro l'état global partagé par toutes les parties (avant une nouvelle partie).
static func reinitialiser_monde() -> void:
	Objet.compteur_etage_objet = 1
