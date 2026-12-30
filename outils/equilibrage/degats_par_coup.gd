extends SceneTree
## Dégâts réels par utilisation (toucher et esquive compris), moyenne sur les sortes d'ennemis ordinaires. Se lance avec degats_par_coup.sh [nom d'une copie de sauvegarde].
func _initialize() -> void:
	Ecrans.auto = true
	Sauvegarde.reinitialiser_monde()
	var cas := {}
	var neuf := Personnage.nouveau()
	cas["départ"] = neuf
	Engine.print_to_stdout = false
	var args := OS.get_cmdline_user_args()
	var ch = Sauvegarde.charger(args[0]) if args.size() > 0 else null
	Engine.print_to_stdout = true
	if ch != null and not ch.is_empty(): cas["joueur"] = ch[0]
	var don = Donjon.nouveau(Personnage.nouveau())
	for nom in cas:
		var h = cas[nom]
		print("H;%s;niv %s;force %s;sag %s;int %s;end %s;PV %s;mana %s;arme %s;%s" % [nom, h.niveau, h.force, h.sagesse, h.intelligence, h.endurance, h.points_de_vie_max, h.mana_max, h.arme_equipee.nom if h.arme_equipee else "-", h.magies_apprises.map(func(m): return m.nom_classe)])
		print("H; plats phys %s élem %s mag %s  pct phys %s élem %s mag %s" % [Formules.degats_plats(h, "tranchant"), Formules.degats_plats(h, "feu"), Formules.degats_plats(h, "arcane"), Formules.pourcentage(h, "tranchant"), Formules.pourcentage(h, "feu"), Formules.pourcentage(h, "arcane")])
		var noms := ["Coup_d_epee", "Frenesie", "Coup_de_marteau", "Fracasser", "Coup_de_lance", "Balayage"]
		for b in Sorts.SORTS_DE_DEPART:
			noms.append(b)
			noms += Sorts.NIVEAU_2.get(b, [])
		# Appris par le héros : sinon l'enchantement de l'arme ne compte pas pour les sorts de niveau 2 (AmeliorationsArmes.est_sort)
		var comps := {}
		for c in noms:
			comps[c] = Competences.creer(c)
			if comps[c].get("type_attaque") == "magique": h.magies_apprises.append(comps[c])
		for elite in [false, true]:
			var res := {}
			var pv := 0.0
			var n := 0
			for sorte in DonneesEnnemis.SORTES.filter(func(s): return not s in ["combattant", "defenseur", "squelette_invoque"]):
				seed(5)
				Engine.print_to_stdout = false
				var e = Aventure.ennemis_de(don, {"id": 1, "genre": "groupe", "nombre": 1, "elite": elite, "membres": [Zones.membre(sorte)]})[0]
				pv += e.points_de_vie_max; n += 1
				e.points_de_vie_max = 1000000; e.points_de_vie = 1000000
				for c in noms:
					var comp = comps[c]
					var total := 0.0
					for _i in 60:
						Alterations.retirer_tout(h); Alterations.retirer_tout(e)
						h.points_de_vie = h.points_de_vie_max; h.mana = 5 if c == "Surcharge" else 50; h.points_d_action = 5
						Alterations.acteur = h
						var cb := Combat.nouveau(h, null, [e], don); cb._d["une_action"] = false
						var av: float = e.points_de_vie
						cb.lancer(comp, h, don, h, [h] if comp.type_ciblage == "self" else [e])
						total += av - e.points_de_vie
					res[c] = res.get(c, 0.0) + total / 60
				Engine.print_to_stdout = true
			print("E;%s;%s;PV moyens %.0f" % [nom, "élite" if elite else "normal", pv / n])
			for c in noms: print("%s;%s;%s;mana %s;%.1f" % [nom, "élite" if elite else "normal", c, Competences.creer(c).cout_mana, res[c] / n])
	quit()
