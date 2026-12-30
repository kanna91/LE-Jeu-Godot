class_name EditeurSorts
extends EditeurEnnemis
## Atelier des sorts du héros (2026-12-28, demande de l'utilisateur : « un petit outil pour retravailler les sorts » ; il trouvait trop
## d'altérations sur les sorts de bas niveau). Lancer ``editeur_sorts.bat``.
##
## À gauche, tous les sorts et techniques du héros, puis les compétences des ennemis, avec leurs altérations : un clic sur une altération la retire. À droite, la fiche
## complète du sort choisi (celle de l'éditeur des ennemis : coûts, dégâts, altérations et leurs chances). Mêmes données que lui
## (``donnees/competences_editees.json``) ; un ennemi qui connaît le même sort change donc aussi. Ctrl+Z annule, Ctrl+S enregistre.

const PAS_ANNULABLES := 60

var liste_sorts: VBoxContainer
var _classes := []       # [titre du groupe, [noms de classe]]
var _historique := []
var _avant := {}


func _construire_onglets() -> void:
	get_window().title = "Atelier des sorts"
	get_window().content_scale_size = Vector2i(1280, 720)  # plus de place que dans le jeu
	var h := Personnage.nouveau()
	var sorts: Array = (h.magies_apprises + h.magies_disponibles).map(func(m): return String(m.nom_classe))
	var techniques: Array = h.competence_de_base.values().map(func(c): return String(c.nom_classe))
	_classes = [["Sorts", sorts], ["Techniques d'armes", techniques], ["Compétences des ennemis", []]]  # la 3e liste : charger
	var corps := HBoxContainer.new()
	corps.name = "Compétences"
	corps.add_theme_constant_override("separation", 12)
	onglets.add_child(corps)
	var gauche := VBoxContainer.new()
	gauche.custom_minimum_size = Vector2(500, 0)
	corps.add_child(gauche)
	var outils := HFlowContainer.new()
	gauche.add_child(outils)
	var une := _bouton("Une seule altération par sort", func(): alleger(1))
	une.tooltip_text = "Chaque sort ne garde que son altération la plus probable."
	outils.add_child(une)
	var zero := _bouton("Aucune altération", func(): alleger(0))
	zero.tooltip_text = "Retire toutes les altérations des sorts et des techniques."
	outils.add_child(zero)
	outils.add_child(_bouton("Annuler (Ctrl+Z)", annuler))
	var defile_liste := ScrollContainer.new()
	defile_liste.size_flags_vertical = Control.SIZE_EXPAND_FILL
	defile_liste.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	gauche.add_child(defile_liste)
	liste_sorts = VBoxContainer.new()
	liste_sorts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	defile_liste.add_child(liste_sorts)
	var droite := VBoxContainer.new()
	droite.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	corps.add_child(droite)
	var origine := _bouton("Remettre ce sort d'origine", remettre_competence)
	origine.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	droite.add_child(origine)
	var defile := ScrollContainer.new()
	defile.size_flags_vertical = Control.SIZE_EXPAND_FILL
	defile.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	droite.add_child(defile)
	fiche_competence = VBoxContainer.new()
	fiche_competence.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	defile.add_child(fiche_competence)
	_onglet_alterations()
	ferme.connect(func(): get_tree().quit())
	get_tree().auto_accept_quit = false


func titre_outil() -> String:
	return "Atelier des sorts"


## Croix de la fenêtre : comme « Fermer », enregistre ce qui a changé.
func _notification(quoi: int) -> void:
	if quoi == NOTIFICATION_WM_CLOSE_REQUEST:
		fermer()


func charger() -> void:
	super()
	etat.text = "Sorts chargés"
	_classes[2][1] = toutes_les_competences().filter(func(c): return not c in _classes[0][1] and not c in _classes[1][1])
	_avant = editions.duplicate(true)
	_historique.clear()
	if competence_choisie == "":
		choisir_competence(_classes[0][1][0])


## Sorts et techniques du héros : ceux que les boutons d'allègement changent.
func toutes_les_classes() -> Array:
	return _classes[0][1] + _classes[1][1]


func _change(texte := "") -> void:
	super(texte)
	_historique.append(_avant)
	if _historique.size() > PAS_ANNULABLES:
		_historique.pop_front()
	_avant = editions.duplicate(true)
	_remplir_liste_competences.call_deferred()


func annuler() -> void:
	if _historique.is_empty():
		etat.text = "Rien à annuler"
		return
	editions = _historique.pop_back()
	_avant = editions.duplicate(true)
	_cache_brutes = {}
	_cache_definitions = {}
	_noms_competences = {}
	modifie = true
	etat.text = "Annulé (pas encore enregistré)"
	_remplir_liste_competences()
	_remplir_liste_alterations()
	choisir_competence(competence_choisie)


## Ne garde que les ``combien`` altérations les plus probables de chaque sort (0 : aucune).
func alleger(combien: int) -> void:
	var touches := 0
	for classe in toutes_les_classes():
		var alts := alterations_de(classe)
		if alts.size() <= combien:
			continue
		var noms := alts.keys()
		noms.sort_custom(func(a, b): return float(alts[a]) > float(alts[b]))
		var gardees := {}
		for n in noms.slice(0, combien):
			gardees[n] = alts[n]
		if not editions["competences"].has(classe):
			editions["competences"][classe] = {}
		editions["competences"][classe]["type_alteration"] = gardees
		touches += 1
	if touches == 0:
		etat.text = "Rien à alléger"
		return
	_change("%d sorts allégés" % touches)
	choisir_competence(competence_choisie)


func alterations_de(classe: String) -> Dictionary:
	return _alterations_de(classe, Competences.creer(base_competence(classe), true))


func choisir_competence(classe: String) -> void:
	super(classe)
	_remplir_liste_competences()


func _remplir_liste_competences() -> void:
	if liste_sorts == null:
		return
	_vider(liste_sorts)
	for groupe in _classes:
		liste_sorts.add_child(_etiquette(groupe[0], COULEUR_TITRE, 15))
		for classe in groupe[1]:
			liste_sorts.add_child(_carte(classe))


## Un sort de la liste : son nom et son résumé (clic : sa fiche), puis ses altérations (clic : retirée).
func _carte(classe: String) -> Control:
	var comp = competence_travail(classe)
	var cadre := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.17, 0.14, 0.10) if classe == competence_choisie else Color(0.11, 0.10, 0.13)
	style.set_corner_radius_all(4)
	style.set_content_margin_all(5)
	style.border_width_left = 4
	style.border_color = DescriptionObjet.couleur_competence(comp)
	cadre.add_theme_stylebox_override("panel", style)
	var colonne := VBoxContainer.new()
	cadre.add_child(colonne)
	var nom := _bouton("%s%s" % [comp.nom, "  ✎" if editions["competences"].has(classe) else ""], choisir_competence.bind(classe))
	nom.flat = true
	nom.alignment = HORIZONTAL_ALIGNMENT_LEFT
	nom.add_theme_font_size_override("font_size", 15)
	var ligne := HBoxContainer.new()
	colonne.add_child(ligne)
	ligne.add_child(nom)
	var total := 0.0
	if not Array(comp.type_degats).is_empty():
		var refs := _references()
		for r in Formules.estimer_degats(refs[0], comp, refs[1]):
			total += absf(float(r[2]))
	ligne.add_child(_etiquette("%d mana · %d PA%s" % [int(comp.cout_mana), int(comp.cout_action),
		" · ≈ %s dégâts" % U.g(snappedf(total * maxi(1, int(comp.nombre_attaque)), 0.1)) if total > 0.0 and not "lumière" in comp.type_degats else ""],
		Color(0.68, 0.66, 0.72)))
	var alts := alterations_de(classe)
	var origine := Competences.creer(base_competence(classe), true)
	var rangee := HFlowContainer.new()
	colonne.add_child(rangee)
	for n in alts:
		if float(alts[n]) <= 0:
			continue
		var b := _bouton("%s %s %%  ✕" % [libelle_alteration(String(n)), U.g(float(alts[n]))], _retirer_alteration.bind(classe, origine, String(n)))
		var d := definition_travail(Alterations.nom_canonique(String(n)))
		b.tooltip_text = "Cliquer pour la retirer.\n" + (BriquesAlterations.decrire(d) if not d.is_empty() else "")
		b.add_theme_font_size_override("font_size", 12)
		rangee.add_child(b)
	if rangee.get_child_count() == 0:
		rangee.add_child(_etiquette("Aucune altération", Color(0.5, 0.5, 0.55), 12))
	return cadre


func _unhandled_key_input(ev: InputEvent) -> void:
	if ev is InputEventKey and ev.pressed and ev.ctrl_pressed and ev.keycode == KEY_Z:
		annuler()
		get_viewport().set_input_as_handled()
		return
	super(ev)
