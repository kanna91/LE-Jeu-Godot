extends SceneTree
## Durée des altérations (2026-12-28, demande de l'utilisateur) : une altération de N tours gêne N actions du porteur, le héros comme les
## ennemis ; un bonus qu'on se donne vaut N actions suivantes ; les effets de début de tour jouent N fois.
## godot --headless --path . -s tests/test_durees_alterations.gd

var echecs := 0
var donjon


func verifier(ok: bool, texte: String) -> void:
	if not ok:
		echecs += 1
		print("ÉCHEC ", texte)


## Ennemi qui ne fait rien, mais note les altérations qu'il porte au moment d'agir.
class Temoin extends Gobelin:
	var vues := []

	var pose := ""  # altération à poser sur le héros à sa prochaine action
	var porte := false  # le héros portait-il l'altération suivie quand il a agi ?
	var suivie := ""

	func mecanique_ennemis(p, _donjon, _combat) -> void:
		if self.points_d_action > 0:
			porte = suivie != "" and p.alteration.has(suivie)
			if pose != "":
				Alterations.appliquer_alterations(p, pose, self, 100)
				suivie = pose
				pose = ""
			vues.append(self.alteration.keys() if self.alteration != null else [])
		self.points_d_action = 0


func _initialize() -> void:
	seed(5)
	Ecrans.auto = true
	Sauvegarde.reinitialiser_monde()
	var heros := Personnage.nouveau()
	donjon = Donjon.nouveau(heros)
	var debut := []
	var fin := []
	var exposent := []
	for nom in Alterations.defs():
		var d: Dictionary = Alterations.definition(nom)
		(fin if d["fin_de_tour"] else debut).append(nom)
		var par_action: bool = d["fin_de_tour"]
		# 1. Posée par le héros sur un ennemi
		heros = Personnage.nouveau()
		heros.points_de_vie_max = 100000
		heros.points_de_vie = 100000
		var e := Temoin.new()
		e._d = Gobelin.nouveau(donjon)._completer("guerrier", "lancier")._d.duplicate()
		e.points_de_vie_max = 100000
		e.points_de_vie = 100000
		var c := Combat.nouveau(heros, null, [e], donjon)
		Alterations.appliquer_alterations(e, nom, heros, 100)
		var gene := 0
		var tours_effets := 0
		for _t in 9:
			var porte: bool = e.alteration.has(nom)
			tours_effets += int(porte)
			var avant: int = e.vues.size()
			c.debut_tour_joueur()
			c.passer_son_tour()
			gene += int(e.vues.size() > avant and nom in e.vues[-1])
			e.restaurer_points_d_action()
		verifier(tours_effets == d["duree"], "%s : %d débuts de tour au lieu de %d" % [nom, tours_effets, d["duree"]])
		if par_action and not d.has("perte_tour") and not d.has("perte_pa"):
			verifier(gene == d["duree"], "%s : gêne %d actions de l'ennemi au lieu de %d" % [nom, gene, d["duree"]])
		# 2. Posée par un ennemi sur le héros
		heros.alteration = {}
		Alterations.appliquer_alterations(heros, nom, e, 100)
		gene = 0
		for _t in 9:
			c._d["joueur_passe"] = false
			c.debut_tour_joueur()
			gene += int(heros.alteration.has(nom))
			if c._d["joueur_passe"]:
				c.tour_ennemis()
			else:
				c.passer_son_tour()
			heros.restaurer_points_d_action()
			e.restaurer_points_d_action()
		if par_action:
			verifier(gene == d["duree"], "%s : gêne %d actions du héros au lieu de %d" % [nom, gene, d["duree"]])
		# 3. Bonus que le héros se donne pendant son tour : l'action qui le pose ne compte pas
		if d["nature"] == "bonus" and par_action:
			heros.alteration = {}
			c.debut_tour_joueur()
			Alterations.appliquer_alterations(heros, nom, heros, 100)
			c.passer_son_tour()
			gene = 0
			for _t in 9:
				c.debut_tour_joueur()
				gene += int(heros.alteration.has(nom))
				c.passer_son_tour()
			verifier(gene == d["duree"], "%s : le bonus vaut %d actions au lieu de %d" % [nom, gene, d["duree"]])
		# 4. Vulnérabilité posée pendant le tour de l'adversaire : elle sert à autant d'attaques que sa durée, dans les deux sens
		if d["expose"]:
			exposent.append(nom)
			c.debut_tour_joueur()
			Alterations.appliquer_alterations(e, nom, heros, 100)
			c.passer_son_tour()
			gene = 0
			for _t in 9:
				e.restaurer_points_d_action()
				c.debut_tour_joueur()
				gene += int(e.alteration.has(nom))
				c.passer_son_tour()
			verifier(gene == d["duree"], "%s : sert à %d attaques du héros au lieu de %d" % [nom, gene, d["duree"]])
			e.pose = nom
			gene = 0
			for _t in 9:
				e.restaurer_points_d_action()
				e.porte = false
				c.debut_tour_joueur()
				c.passer_son_tour()
				gene += int(e.porte)
			verifier(gene == d["duree"], "%s : sert à %d attaques de l'ennemi au lieu de %d" % [nom, gene, d["duree"]])
		verifier(not heros.alteration.has(nom) and not e.alteration.has(nom), nom + " : toujours là après 9 tours")
	print("DÉBUT DE TOUR (%d) : %s" % [debut.size(), ", ".join(debut)])
	print("FIN DE TOUR (%d) : %s" % [fin.size(), ", ".join(fin)])
	print("VULNÉRABILITÉS (%d) : %s" % [exposent.size(), ", ".join(exposent)])
	print("BILAN durées : %d échec(s)" % echecs)
	quit(1 if echecs else 0)
