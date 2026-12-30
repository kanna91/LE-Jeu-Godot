extends SceneTree
## Simulateur de combats pour l'équilibrage (rien n'est écrit dans le jeu). Se lance avec combats.sh ; voir EQUILIBRAGE.md.
## args : part parts combats pv_heros elite strategies rang_equipement [physique]. Variable NV : fichier de dés à essayer (paliers_proposes.json).
## K, ARC, FOU et les stratégies c_ et f_ : essais passés, gardés pour pouvoir les refaire.
## d : dégâts ; c : crans posés ; b : dégâts par cran consommé ; p : bouclier
var K := {
	"etreinte17": {"d": 17.0, "c": 2}, "brise12+6": {"d": 12.0, "b": 6}, "brise13+5": {"d": 13.0, "b": 5},
	"etreinte10": {"d": 10.0, "c": 2}, "etreinte13": {"d": 13.0, "c": 2}, "etreinte15": {"d": 15.0, "c": 2}, "brise8+6": {"d": 8.0, "b": 6}, "brise13+6": {"d": 13.0, "b": 6}, "brise13+4": {"d": 13.0, "b": 4},
	"brise10+6": {"d": 10.0, "b": 6}, "brise10+5": {"d": 10.0, "b": 5}, "brise10+4": {"d": 10.0, "b": 4},
	"armure12": {"d": 8.0, "c": 1, "p": 12}, "armure10": {"d": 8.0, "c": 1, "p": 10}, "armure8": {"d": 8.0, "c": 1, "p": 8},
}
const FEU := {"tourment": "Tourment_du_feu", "brasier": "Brasier", "fumee": "Fumee"}
## arc : [chance, dégâts] d'Éclair ; o : [dégâts, chance d'un éclair de plus] ; t : maximum ; s : [dégâts, chance, décharge]
const VF := {"v_orage": "Orage", "v_tonnerre": "Coup_de_tonnerre", "v_surtension": "Surtension", "w_rupture": "Rupture_arcanique", "w_surcharge": "Surcharge", "w_marque": "Marque_arcanique", "k_lame": "Lame_du_chaos", "k_dech": "Dechirure_du_chaos", "k_tous": "Cataclysme"}
## p : [chance, mana volé] du Trait ; s : [dégâts, mana volé] ; c : [dégâts, par mana en plus, max en plus] ; b : [dégâts, mana brûlé, dégâts par mana brûlé]
const ARC := {"a_marque10_3_5b2": {"m": [10, 3, 5, 2]}, "a_sur3_14_25x3": {"c": [14, 0, 3, 0.25, 3]}, "a_marque8_3_4": {"m": [8, 3, 4, 1]}, "a_marque10_3_4": {"m": [10, 3, 4, 1]}, "a_marque10_3_5": {"m": [10, 3, 5, 1]}, "a_marque10_4_4": {"m": [10, 4, 4, 1]}, "a_sur3_14_30x3": {"c": [14, 0, 3, 0.30, 3]}, "a_sur3_14_35x3": {"c": [14, 0, 3, 0.35, 3]}, "a_sur3_15_30x3": {"c": [15, 0, 3, 0.30, 3]}, "a_marque10_4_5b1": {"m": [10, 4, 5, 1]},
	"a_marque10_4_5": {"m": [10, 4, 5, 2]}, "a_marque12_4_4": {"m": [12, 4, 4, 2]}, "a_marque10_3_6": {"m": [10, 3, 6, 2]}, "a_marque10_4_6": {"m": [10, 4, 6, 2]}, "a_marque8_4_6": {"m": [8, 4, 6, 2]}, "a_marque12_3_5": {"m": [12, 3, 5, 2]}, "a_marque12_4_6": {"m": [12, 4, 6, 2]}, "a_marque12_3_7": {"m": [12, 3, 7, 2]},
	"a_sur2_9_30x3": {"c": [9, 0, 3, 0.30, 2]}, "a_sur2_10_40x2": {"c": [10, 0, 2, 0.40, 2]}, "a_sur3_12_30x3": {"c": [12, 0, 3, 0.30, 3]}, "a_sur3_13_35x2": {"c": [13, 0, 2, 0.35, 3]}, "a_sur3_13_30x3": {"c": [13, 0, 3, 0.30, 3]}, "a_sur3_14_30x2": {"c": [14, 0, 2, 0.30, 3]},
	"a_surcharge14_25p": {"c": [14, 0, 4, 0.25]}, "a_surcharge14_30p": {"c": [14, 0, 4, 0.30]}, "a_surcharge15_25p": {"c": [15, 0, 4, 0.25]}, "a_surcharge15_30p": {"c": [15, 0, 4, 0.30]},
	"a_trait13_30": {"p": [0.3, 1, 13]}, "a_trait13_40": {"p": [0.4, 1, 13]}, "a_trait40": {"p": [0.4, 1]}, "a_siphon13_2": {"s": [13, 2]},
	"a_rupture14_4_1": {"b": [14, 4, 1.0]}, "a_rupture15_3_1": {"b": [15, 3, 1.0]},
	"a_trait25_1": {"p": [0.25, 1]}, "a_trait20_2": {"p": [0.2, 2]}, "a_siphon15_2": {"s": [15, 2]}, "a_siphon16_1": {"s": [16, 1]}, "a_siphon17_1": {"s": [17, 1]}, "a_siphon15_1": {"s": [15, 1]},
	"a_surcharge15_4": {"c": [15, 4, 4]}, "a_surcharge16_3": {"c": [16, 3, 4]}, "a_surcharge14_4": {"c": [14, 4, 4]}, "a_rupture12_5_1": {"b": [12, 5, 1.0]}, "a_rupture13_4_1": {"b": [13, 4, 1.0]}, "a_rupture12_4_1": {"b": [12, 4, 1.0]},
	"a_trait0": {"p": [0.0, 0]}, "a_trait30": {"p": [0.3, 1]}, "a_trait50": {"p": [0.5, 1]}, "a_trait25_2": {"p": [0.25, 2]}, "a_trait50_2": {"p": [0.5, 2]}, "a_trait40_2": {"p": [0.4, 2]}, "a_trait100_1": {"p": [1.0, 1]},
	"a_siphon10_2": {"s": [10, 2]}, "a_siphon12_2": {"s": [12, 2]}, "a_siphon12_3": {"s": [12, 3]}, "a_siphon14_2": {"s": [14, 2]},
	"a_surcharge12_3": {"c": [12, 3, 4]}, "a_surcharge12_4": {"c": [12, 4, 4]}, "a_surcharge14_3": {"c": [14, 3, 4]}, "a_surcharge10_4": {"c": [10, 4, 4]},
	"a_rupture12_6_1": {"b": [12, 6, 1.0]}, "a_rupture10_8_1": {"b": [10, 8, 1.0]}, "a_rupture12_10_05": {"b": [12, 10, 0.5]}, "a_rupture10_10_05": {"b": [10, 10, 0.5]}}
const FOU := {"f_eclair20": {"arc": [0.20, 6]}, "f_eclair30": {"arc": [0.30, 6]}, "f_eclair25_8": {"arc": [0.25, 8]},
	"f_orage5_10": {"o": [5, 0.10]}, "f_orage5_15": {"o": [5, 0.15]}, "f_surt10_50_7": {"s": [10, 0.5, 7]}, "f_surt12_40_6": {"s": [12, 0.4, 6]}, "f_orage5": {"o": [5, 0.20]}, "f_orage5_35": {"o": [5, 0.35]}, "f_orage6": {"o": [6, 0.20]},
	"f_tonnerre36": {"t": 36}, "f_tonnerre38": {"t": 38}, "f_tonnerre40": {"t": 40},
	"f_surt12_50_6": {"s": [12, 0.5, 6]}, "f_surt12_50_7": {"s": [12, 0.5, 7]}, "f_surt12_40_8": {"s": [12, 0.4, 8]}, "f_surt12_40_7": {"s": [12, 0.4, 7]}}
var STRATS: Array = OS.get_cmdline_user_args()[5].split(",")
const VRAIS := {"etreinte15": "Etreinte_de_glace", "brise12+6": "Brise_glace", "armure10": "Armure_de_givre"}
var crans := 0
var immunite := 0
func foudre(f: Dictionary, sort, niv2: bool) -> void:
	var m := 0.0
	if not niv2:
		var arc: Array = f.get("arc", [0.25, 8])
		m = randi_range(4, 20) + (arc[1] if randf() < arc[0] else 0)
	elif f.has("o"):
		var n := 0
		var reste := 3
		while reste > 0 and n < 6:
			reste -= 1; n += 1
			if randf() < f["o"][1]: reste += 1
		sort.nombre_attaque = n
		sort.set("des_degats", {"foudre": [int(f["o"][0]), 1]})
		return
	elif f.has("t"): m = randi_range(1, f["t"])
	else: m = f["s"][0]
	sort.set("des_degats", {"foudre": [int(m), 1]})  # valeur exacte
var _d2
func donjon(h):
	if _d2 == null: _d2 = Donjon.nouveau(h)
	_d2._d["personnage"] = h
	return _d2
func des(m: float) -> Array:
	var bas := floori(m / 1.5)
	return [bas + (1 if randf() < m / 1.5 - bas else 0), 2]
func poser(e, h, n: int, r: Dictionary) -> void:
	if immunite > 0 or not e.est_vivant(): return
	crans += n
	for x in ["frisson 1", "frisson 2"]:
		if e.alteration.has(x): Alterations.retirer(e, x)
	if crans >= 3:
		crans = 0
		immunite = 4  # le tour perdu, puis 3 tours
		Alterations.appliquer_alterations(e, "stun", h, 100)
		if e.alteration.has("stun"): r["gel"] += 1
	else:
		Alterations.appliquer_alterations(e, "frisson %d" % crans, h, 100)
func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var part := int(a[0]); var parts := int(a[1]); var n := int(a[2])
	Ecrans.auto = true
	for x in STRATS:
		if x.begins_with("armure_"): K[x] = {"p": 10}
	Sauvegarde.reinitialiser_monde()
	for k in [1, 2]:
		var br := Alterations.brutes()["affaiblissement"].duplicate(true) as Dictionary
		br["duree"] = 5
		for b in br["briques"]: b["valeur"] = -0.08 * k
		Alterations.defs()["frisson %d" % k] = BriquesAlterations.construire(br, {}, "frisson %d" % k)
	var nv := OS.get_environment("NV")
	if nv != "":
		T = JSON.parse_string(FileAccess.get_file_as_string(nv))
		Alterations.defs()["électrisé"]["decharge"] = [0.40, de(T["decharge"])]
		Alterations.defs()["marque arcanique"]["marque_arcanique"][0] = de(T["marque"])
		Alterations.defs()["lame du chaos"]["arme_enchantee"][1] = de(T["lame"])
	var sortes := DonneesEnnemis.SORTES.filter(func(s): return not s in ["combattant", "defenseur", "squelette_invoque"])
	for i in sortes.size():
		if i % parts != part: continue
		for strat in STRATS:
			seed(100 + i)
			var r := {"v": 0, "t": 0, "tv": 0, "t2": 0.0, "pv": 0.0, "recus": 0.0, "gel": 0, "l2": 0}
			for _k in n: combat(sortes[i], strat, a[4] == "1", int(a[3]), r)
			print("R;%s;%s;%d;%d;%d;%d;%.1f;%.1f;%d;%d" % [sortes[i], strat, n, r["v"], r["t"], r["tv"], r["pv"], r["recus"], r["gel"], r["l2"]])
			print("P;%s;%.2f" % [strat, float(r.get("rip", 0)) / n])
			print("M;%s;%.2f" % [strat, r["mana"] / n])
			print("V;%s;%.2f" % [strat, r["t2"] / n - pow(float(r["t"]) / n, 2)])
	quit()
## Équipement élémentaire du rang demandé, tiré par le jeu ; au rang 2 et plus, l'arme est enchantée dans l'élément du sort (1d3 ou 1d6)
func habiller(h, rang: int) -> void:
	for emplacement in ["arme", "casque", "plastron", "jambières", "bottes", "ceinture", "gants", "anneau", "amulette"]:
		var o = GenerationObjets.generer_objet(emplacement, rang, "Epée" if emplacement == "arme" else null, "physique" if OS.get_cmdline_user_args().size() > 7 else ("magique" if ELEMENT in ["arcane", "chaos", "ombre"] else "elementaire"), 0.0)
		if o != null:
			if emplacement == "arme" and rang >= 2:
				o._d["ameliorations_magiques"] = [{"pnj": "enchanteur", "type": ELEMENT, "faces": 3 if rang == 2 else 6}]
			h.equiper_item(o)
var ELEMENT := "foudre"
const MALEFICES := ["brulure", "corruption", "affaiblissement", "vulnérabilité totale", "usure", "usure magique", "aveugler", "destruction armure", "destruction résistance"]
const SOUFFLE := [15, 25, 4]
const MAL := {"aff": "affaiblissement", "cor": "corruption", "usu": "usure magique", "ter": "terreur", "ave": "aveugler"}
func pacte(plus: int, moins: int) -> void:
	var br := Alterations.brutes()["affaiblissement"].duplicate(true) as Dictionary
	br["duree"] = 3; br["nature"] = "bonus"
	br["briques"] = [{"brique": "degats_infliges", "valeur": plus / 100.0}, {"brique": "degats_recus", "valeur": moins / 100.0}]
	Alterations.defs()["pacte"] = BriquesAlterations.construire(br, {}, "pacte")
func contrecoup(h, pv: float, r: Dictionary) -> void:
	h.points_de_vie = maxf(1, h.points_de_vie - pv)
	r["soi"] = r.get("soi", 0.0) + pv
func combat(sorte: String, strat_: String, elite: bool, pvh: int, r: Dictionary) -> void:
	Engine.print_to_stdout = false
	Statistiques.mort = false
	var econome := strat_.begins_with("x_")
	var strat := strat_.trim_prefix("x_")
	var lances := 0
	crans = 0; immunite = 0
	var h := Personnage.nouveau()
	var d = donjon(h)
	if strat.begins_with("n1_"): ELEMENT = Sorts.element_de(Competences.creer(strat.trim_prefix("n1_")))
	elif strat.begins_with("s1_"): ELEMENT = "chaos"
	elif strat.begins_with("o"): ELEMENT = "ombre"
	else: ELEMENT = "arcane" if strat.begins_with("a_") or strat.begins_with("w_") else "chaos" if strat.begins_with("c_") or strat.begins_with("k_") else ("foudre" if strat.begins_with("v_") else ("feu" if FEU.has(strat) else "froid"))
	var niveau := int(OS.get_cmdline_user_args()[6])
	if niveau > 0: habiller(h, niveau)
	h.points_de_vie_max = pvh; h.points_de_vie = pvh; h.mana = h.mana_max
	var froid: bool = K.has(strat) or strat == "givre"
	var petit = Competences.creer("Boule_de_feu" if strat == "boule" or FEU.has(strat) else ("Souffle_du_chaos" if strat.begins_with("c_") or strat.begins_with("k_") else "Trait_arcanique" if strat.begins_with("a_") or strat.begins_with("w_") else "chaos" if strat.begins_with("c_") else "Eclair" if strat.begins_with("v_") or strat.begins_with("f_") else "Givre"))
	if strat.begins_with("n1_"): petit = Competences.creer(strat.trim_prefix("n1_"))
	var om: PackedStringArray = strat.split("_") if strat.begins_with("o") and strat[1] in ["_", "1"] else PackedStringArray()
	if strat.begins_with("s1_"):
		petit = Competences.creer("Souffle_du_chaos")
		petit.set("des_degats", {"chaos": de(strat.split("_")[1]), "feu": de(strat.split("_")[2])})
	if om.size() > 0:
		petit = Competences.creer("Murmure_des_ombres")
		petit.type_alteration = {"affaiblissement": 25, "vulnérabilité à l'ombre": 10}
		if om[0] == "o1":
			petit.type_alteration = {"affaiblissement": int(om[1]), "vulnérabilité à l'ombre": int(om[2])}
			if om.size() > 3: petit.type_alteration["réduction de force"] = int(om[3])
			if om.size() > 4: petit.set("des_degats", {"ombre": de(om[4])})
	var fou: bool = strat.begins_with("f_")
	var electrise := 0
	if fou: petit.type_alteration = {"vulnérabilité à la foudre": 10}
	
	var fort = null
	var arc: Dictionary = ARC.get(strat, {})
	var charges := 0
	var rompt: PackedStringArray = strat.trim_prefix("a_rompt_").split("_") if strat.begins_with("a_rompt_") else PackedStringArray()
	if rompt.size() > 0: arc = {"u": [int(rompt[0]), int(rompt[1]), int(rompt[2]), int(rompt[3])]}
	if not arc.is_empty():
		petit.type_alteration = {"vulnérabilité à l'arcane": 10}
		if not arc.has("p"):
			fort = Competences.creer("Trait_arcanique")
			fort.cout_mana = arc["c"][4] if arc.has("c") and arc["c"].size() > 4 else 4
			fort.type_alteration = {"vulnérabilité à l'arcane": 25}
			if arc.has("u"): fort.type_alteration = {"affaiblissement": arc["u"][2]}
	var ch: PackedStringArray = strat.split("_") if strat.begins_with("c_") else PackedStringArray()
	if ch.size() > 0:
		petit.type_alteration = {"vulnérabilité au chaos": 10, "vulnérabilité au feu": 10} if not (ch.size() > 5 and ch[5] == "c5") else {"corruption": 5}
		if ch[1] != "souffle" and ch[1] != "actuel":
			fort = Competences.creer("Souffle_du_chaos")
			fort.type_degats = ["chaos"]
			fort.cout_mana = 4 if ch[1] != "sang" else int(ch[4])
			fort.type_alteration = {"vulnérabilité au chaos": 25} if ch[1] != "dist" else {}
			fort.set("des_degats", {"chaos": de(ch[2])})
		if ch[1] == "pacte": pacte(int(ch[3]), int(ch[4]))
		if ch[1] == "actuel": petit = Competences.creer("Souffle_du_chaos")
	var lame := 0
	if ch.size() > 0 and ch[1] == "lame":
		fort.type_alteration = {}
	if ch.size() > 0 and ch[1] == "dech":
		fort.type_alteration = {"vulnérabilité au chaos": 100, MAL[ch[4]]: int(ch[5])}
	if ch.size() > 0 and ch[1] == "tous":
		var ty: Array = ["chaos", "arcane", "ombre", "feu", "froid", "foudre", "tranchant", "perforant", "contondant"].slice(0, int(ch[2]))
		fort.type_degats = ty
		var dd := {}
		for x in ty: dd[x] = de(ch[3])
		if ch.size() > 5: dd["chaos"] = de(ch[5])
		fort.set("des_degats", dd)
		fort.type_alteration = {"vulnérabilité magique": int(ch[4]), "vulnérabilité élémentaire": int(ch[4])}
	var sf: Array = [int(ch[2]), int(ch[3]), int(ch[4])] if ch.size() > 1 and ch[1] == "souffle" else SOUFFLE
	if ch.size() > 0 and ch[1] != "actuel": petit.set("des_degats", {"chaos": [5, 2], "feu": [5, 2]})
	if VF.has(strat): fort = Competences.creer(VF[strat])
	elif FEU.has(strat) and arc.is_empty() and ch.is_empty(): fort = Competences.creer(FEU[strat])
	elif K.has(strat):
		fort = Competences.creer("Armure_de_givre" if strat.begins_with("armure") else VRAIS[strat])
		if strat.begins_with("armure_"): fort.set("des_degats", {"froid": [int(strat.split("_")[1]), 1]})
	elif fou and not FOU[strat].has("arc"):
		fort = Competences.creer("Eclair")
		fort.cout_mana = 4
		fort.type_alteration = {} if FOU[strat].has("s") else {"vulnérabilité à la foudre": 10 if FOU[strat].has("o") else 25}
	if om.size() > 0 and om[0] == "o":
		fort = Competences.creer("Murmure_des_ombres")
		fort.cout_mana = 4
		fort.set("des_degats", {"ombre": de(om[2])})
		fort.type_alteration = {"vulnérabilité à l'ombre": 25}
		if om[1] == "drain": fort.set("vol_de_vie", int(om[3]) / 100.0)
		if om[1] == "maud":
			var br := Alterations.brutes()["affaiblissement"].duplicate(true) as Dictionary
			br["duree"] = int(om[4])
			br["briques"] = [{"brique": "degats_par_tour", "type": "ombre", "des": de(om[3]), "cumul": "aucun"}]
			Alterations.defs()["maudit"] = BriquesAlterations.construire(br, {}, "maudit")
			fort.type_alteration = {"maudit": 100, "affaiblissement": int(om[5])}
	var sent := 0
	var sent_pv := 0.0
	if ch.size() == 0 and not strat.begins_with("arme"): palier(petit); palier(fort)
	if om.size() > 0 and fort != null: fort.set("des_degats", {"ombre": de(om[2])})
	var soin = Competences.creer("Soin")
	var e = Aventure.ennemis_de(d, {"id": 1, "genre": "groupe", "nombre": 1, "elite": elite, "membres": [Zones.membre(sorte)]})[0]
	for x in [petit, fort]:
		if x != null: h.magies_apprises.append(x)
	var c := Combat.nouveau(h, null, [e], d)
	c._d["une_action"] = false
	var tours := 0; var armure := 0
	while tours < 60 and h.est_vivant() and not Statistiques.mort and not c.ennemis.is_empty():
		tours += 1
		c._d["joueur_passe"] = false
		var av: float = h.points_de_vie
		c.debut_tour_joueur()
		if not c._d["joueur_passe"] and not Statistiques.mort and not c.ennemis.is_empty():
			var s = null
			var cible = e
			if h.points_de_vie < h.points_de_vie_max * 0.45 and h.mana >= 2 and h.magie:
				s = soin; cible = h
			elif h.magie:
				var libre: float = h.mana - 2
				var veut: bool = fort != null and libre >= (fort.cout_mana if fort != null else 4)
				if strat == "tourment": veut = veut and not e.alteration.has("grande vulnérabilité au feu") and e.points_de_vie > 20
				elif strat.begins_with("brise"): veut = veut and crans >= 2
				elif strat.begins_with("armure"): veut = veut and armure <= 0
				elif strat.begins_with("etreinte"): veut = veut and immunite <= 0 and crans == 0
				if arc.has("u"): veut = veut and int(e.alteration.get("usure", {}).get("cumul", 0)) < arc["u"][1] * 2 and e.points_de_vie > 15
				if arc.has("m"): veut = veut and charges <= 0
				if econome: veut = veut and lances < 1
				if ch.size() > 1:
					if ch[1] == "pacte": veut = veut and not h.alteration.has("pacte")
					if ch[1] == "lame": veut = veut and lame <= 0 and e.points_de_vie > 15
					if ch[1] == "dech": veut = veut and h.points_de_vie > 28
					if ch[1] == "sang": veut = veut and h.points_de_vie > 25
				if om.size() > 1 and om[1] == "maud": veut = veut and not e.alteration.has("maudit") and e.points_de_vie > 15
				if om.size() > 1 and om[1] == "sent": veut = veut and sent <= 0 and e.points_de_vie > 25
				if strat == "k_lame": veut = veut and not h.alteration.has("lame du chaos") and e.points_de_vie > 15
				if strat == "k_dech": veut = veut and h.points_de_vie > 28
				if strat == "w_marque": veut = veut and not e.alteration.has("marque arcanique")
				if strat == "w_rupture": veut = veut and int(e.alteration.get("usure", {}).get("cumul", 0)) < 4 and e.points_de_vie > 15
				if strat == "v_surtension": veut = veut and Alterations.decharge_de(e, h).is_empty()
				if (fou and FOU[strat].has("s")): veut = veut and electrise <= 0
				if veut:
					s = fort
					r["l2"] += 1
					lances += 1
				elif libre >= 2 and not strat.begins_with("arme") and lame <= 0 and charges <= 0 and not econome and not (strat == "w_marque" and e.alteration.has("marque arcanique")) and not h.alteration.has("lame du chaos"): s = petit
			if s == null: s = c.attaques_de_base()[3 if strat == "arme2" and h.mana >= 1 else 1]
			if fou and s in [petit, fort] and s != null: foudre(FOU[strat], s, s == fort)
			var plus := 0
			if s == petit and not arc.is_empty() and arc.get("p", [0.3, 1, 13]).size() > 2: s.set("des_degats", {"arcane": [13, 1]})
			if fort != null and s == fort and not arc.is_empty():
				var dg: float = 0.0
				if arc.has("u"): dg = arc["u"][0]
				elif arc.has("m"): dg = arc["m"][0]
				elif arc.has("s"): dg = arc["s"][0]
				elif arc.has("c"):
					plus = clampi(int(h.mana) - 2 - int(fort.cout_mana), 0, arc["c"][2])  # garde un soin
					dg = arc["c"][0] + plus * arc["c"][1]
					if arc["c"].size() > 3: s.set("facteur_degats", 1.0 + plus * arc["c"][3])
				else:
					var brule := mini(int(e.mana), arc["b"][1])
					dg = arc["b"][0] + floorf(brule * arc["b"][2])
				s.set("des_degats", {"arcane": [int(dg), 1]})
			var pve: float = e.points_de_vie
			if s != soin and e.alteration.has("vulnérabilité au froid"): r["vf"] = r.get("vf", 0) + 1
			h.points_d_action = 5
			if s == fort and ch.size() > 1 and ch[1] == "lame" and int(ch[2]) == 0:
				h.mana -= 4
				h.points_d_action = 0
			else: c.lancer(s, h, d, h, [cible])
			if s == fort and strat.begins_with("armure_") and strat.count("_") == 3 and h.alteration.has("armure de givre"):
				assert(int(h.alteration["armure de givre"]["reserve"]) == 10)
				h.alteration["armure de givre"]["reserve"] = float(strat.split("_")[3])
			var touche: bool = e.points_de_vie < pve
			if om.size() > 1 and om[1] == "sent" and s == fort and touche:
				sent = int(om[4]) + 1
				sent_pv = e.points_de_vie
			h.mana -= plus
			if ch.size() > 0 and ch[1] != "actuel" and s in [petit, fort] and not Statistiques.mort:
				if s == petit:
					if randf() < sf[1] / 100.0: contrecoup(h, sf[2], r)
				elif ch[1] in ["sang", "dech"]: contrecoup(h, int(ch[3]), r)
				elif ch[1] == "lame":
					lame = int(ch[3]) + 1
				elif ch[1] == "pacte": Alterations.appliquer_alterations(h, "pacte", h, 100)
				elif ch[1] == "dist" and touche:
					var tires := MALEFICES.duplicate(); tires.shuffle()
					for x in tires.slice(0, int(ch[3])): Alterations.appliquer_alterations(e, x, h, 100)
					if randf() < int(ch[4]) / 100.0: Alterations.appliquer_alterations(h, tires[0], h, 100)
			if lame > 0 and s != fort and s != petit and s != soin and touche and e.est_vivant():
				Degats.recevoir("chaos", e, Formules.base_de_bonus(h, "chaos", Formules.jet([de(ch[4])])), 0, 0, c, h)
				if e.est_vivant():
					Alterations.appliquer_alterations(e, "vulnérabilité au chaos", h, int(ch[5]))
					Alterations.appliquer_alterations(e, "affaiblissement", h, int(ch[6]))
			if arc.has("m"):
				if s == fort: charges = arc["m"][1] if touche else 0
				elif charges > 0 and touche and s != petit and s != soin and e.est_vivant():
					charges -= 1
					e.mana = maxf(0, e.mana - arc["m"][3])
					Degats.recevoir("arcane", e, Formules.base_de_bonus(h, "arcane", arc["m"][2]), 0, 0, c, h)
			if touche and not arc.is_empty() and s in [petit, fort]:
				if s == petit:
					var p: Array = arc.get("p", [0.3, 1, 13])
					if randf() < p[0]:
						var v := mini(int(e.mana), p[1]); e.mana -= v; h.mana = minf(h.mana_max, h.mana + v)
				elif arc.has("s"):
					var v := mini(int(e.mana), arc["s"][1]); e.mana -= v; h.mana = minf(h.mana_max, h.mana + v)
				elif arc.has("u"):
					e.mana = maxf(0, e.mana - arc["u"][3])
					for _c in arc["u"][1]:
						for x in ["usure", "usure magique"]: Alterations.appliquer_alterations(e, x, h, 100)
				elif arc.has("b"): e.mana = maxf(0, e.mana - arc["b"][1])
			if electrise > 0 and e.points_de_vie < pve and e.est_vivant() and randf() < FOU[strat]["s"][1]: Degats.recevoir("foudre", e, FOU[strat]["s"][2], 0, 0, c, h)
			if (fou and FOU[strat].has("s")) and s == fort and touche: electrise = 5
			if K.has(strat) and s == fort and K[strat].has("p"): armure = 3
			c.maj_liste_ennemis()
			av = h.points_de_vie if cible == h else av
			var pt: float = h.points_de_vie
			var bou = h.alteration.get("bouclier", {}).duplicate() if armure > 0 else {}
			if not c._d["joueur_passe"] and not c.ennemis.is_empty(): 
				var rip := str(h.alteration.get("armure de givre", {}).get("ripostes", {}))
				c.passer_son_tour()
				if strat.begins_with("armure_") and e.est_vivant() and h.alteration.has("armure de givre") and str(h.alteration["armure de givre"].get("ripostes", {})) != rip:
					var rd := int(strat.split("_")[2])
					r["rip"] = r.get("rip", 0) + 1
					if rd > 0: Degats.recevoir("froid", e, rd, 0, 0, c, h)
			r["recus"] += maxf(0, av - h.points_de_vie)
		elif not c.ennemis.is_empty() and not Statistiques.mort:
			c.tour_ennemis()
		armure -= 1; electrise -= 1; lame -= 1; sent -= 1
		if sent == 0 and e.est_vivant() and not Statistiques.mort: Degats.recevoir("ombre", e, (sent_pv - e.points_de_vie) * int(om[3]) / 100.0, 0, 0, c, h)
		var gele: bool = e.alteration.has("endurci au froid")
		if gele and immunite <= 0: r["gel"] += 1
		immunite = 1 if gele else 0
		crans = Alterations.crans_de_froid(e)
		c.maj_liste_ennemis()
		h.restaurer_points_d_action()
		for x in c.ennemis: x.restaurer_points_d_action()
		if h.est_vivant() and not Statistiques.mort: c.verification_des_vivants()
	r["t"] += tours
	r["mana"] = r.get("mana", 0.0) + h.mana
	r["t2"] = r.get("t2", 0.0) + tours * tours
	if h.est_vivant() and not Statistiques.mort and c.ennemis.is_empty():
		r["v"] += 1; r["tv"] += tours; r["pv"] += h.points_de_vie
	Engine.print_to_stdout = true

func de(s: String) -> Array:
	var m := s.split("d")
	return [int(m[0]), int(m[1]) if m.size() > 1 else 1]

var T := {}
func palier(c) -> void:
	if c == null or not T.has(c.nom_classe): return
	var x = T[c.nom_classe]
	var d := {}
	for k in x["des"]: d[k] = de(x["des"][k])
	c.set("des_degats", d)
	if x.has("arc"): c.arc = {"chance": 0.25, "des": de(x["arc"])}
	if x.has("cran"): c.degats_par_frisson = de(x["cran"])
	if x.has("plus"): c.surcharge = {"max": 3, "des": de(x["plus"])}
