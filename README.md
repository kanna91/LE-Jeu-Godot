# LE Jeu — portage Godot

## ⬇️ Télécharger le jeu (Windows)

**[Télécharger LE_Jeu_Ultime_Windows.zip](https://github.com/kanna91/LE-Jeu-Godot/releases/latest/download/LE_Jeu_Ultime_Windows.zip)**
(environ 875 Mo, dernière version) — [toutes les versions](https://github.com/kanna91/LE-Jeu-Godot/releases)

1. Dézipper le fichier (clic droit > Extraire tout).
2. Double-cliquer sur `LE_Jeu_Ultime.exe`. Rien à installer ; garder le dossier `images` à côté du .exe.
3. Si Windows affiche « Windows a protégé votre ordinateur » : « Informations complémentaires » puis « Exécuter quand même ».

Jeu en **Godot 4.7**, en GDScript (fenêtre logique 960×540). Il est né d'un portage 2D du RPG
pygame, dont il s'est ensuite écarté (donjon d'aventure). **La version Python a été supprimée le
2026-10-31** (récupérable dans l'historique git, commit `60efa0c` et avant) : ce dossier est
désormais la seule version du jeu.

## Lancer le jeu

- **Éditeur :** ouvrir `project.godot` avec Godot 4.7 (`C:\jeux\Godot\Godot_v4.7.2-stable_win64.exe`), puis F5.
- **En ligne de commande :**
  ```powershell
  & "C:\jeux\Godot\Godot_v4.7.2-stable_win64_console.exe" --path .
  ```
- **Essayer la grande salle 5 et sa maquette 3D cachée :** double-cliquer `essai_grande5.bat` (ou
  `Godot_v4.7.2-stable_win64.exe --path . res://tests/essai_grande5.tscn`). Le héros est seul dans la salle, sorties
  murées ; **F1** montre ou cache la maquette (vert = sol, rouge = obstacles, bleu = ce qui passe devant le héros,
  jaune = sorties, cercle blanc = l'emprise des pieds).
- **Essayer les salles des prisons de la charte d'images (21 salles, 4 prisons) :** double-cliquer `essai_charte.bat`.
  On commence dans la cellule du réveil de la prison A ; les portes mènent aux salles voisines de la même prison.
  **F1** maquette (vert = sol, rouge = obstacles, jaune = portes), **F2** variante suivante de l'image (4 par salle),
  **F3** salle suivante, **F4** prison suivante. Pas d'ennemis. Voir le journal du 2026-12-15.
- **Définir soi-même les zones d'une salle :** double-cliquer `editeur_zones.bat` (ou `editeur_zones.bat grande5`
  pour ouvrir une salle précise). Voir « Éditeur de zones » ci-dessous.
- **Retravailler les compétences** (héros, ennemis) **et les altérations** : double-cliquer `editeur_sorts.bat`. Voir le journal du
  2026-12-28 (suite 16).
- La fenêtre s'ouvre en 1280×720 et s'adapte (canvas_items, proportions conservées).
- Sauvegardes : `user://sauvegardes` (sous Windows : `%APPDATA%\Godot\app_userdata\LE Jeu Ultime\sauvegardes`).
- **Version jouable Windows (.exe) :** double-cliquer `exporter_windows.bat`. Il produit
  `..\export\windows\` (`LE_Jeu_Ultime.exe` + `images\salles_peintes` et `images\objets_salles`) et
  `..\export\LE_Jeu_Ultime_Windows.zip` à distribuer (dézipper puis lancer le .exe). Réglage : `export_presets.cfg`
  (préréglage « Windows », pck intégré à l'exe, `tests/` et `outils/` exclus, `*.json` inclus). Il faut les modèles
  d'export 4.7.2 dans `%APPDATA%\Godot\export_templates\4.7.2.stable\`.

Commandes identiques à la version pygame (souris, clavier, manette : A = clic,
B = Échap, X = clic droit, Y = I, LB/RB = molette, Back = Tab, Start = C), sauf dans
l'exploration (salles peintes, voir plus bas) : quatre **flèches** toujours à la même place pour changer de salle
(clic, flèches du clavier, ZQSD ou croix de la manette ; grises : pas de passage) et une **fenêtre d'options** (clic, touches
**1 à 9**, ou stick gauche puis A) : où fouiller, à qui parler (2026-12-27 : le héros ne marche plus) ; **E** fouille le premier endroit pas encore vidé, **H** : soin hors combat (au lieu de S).

## Règles du jeu

> **Sphérier des talents supprimé le 2026-10-31** (il sera refait) : ses 791 talents, son écran
> (`menu_talents.gd`, tuile « Talents », touche T) et son test de captures. `donnees/talents.json` ne garde que
> les libellés des bonus (descriptions des effets uniques des objets). **Les fonctions sont gardées** pour le
> futur sphérier : effets en combat (`Talents.multiplicateur_degats`, `reagir`, `debut_tour`... lus aussi pour
> les effets uniques des objets), fonctions de l'arbre (`Talents.spherier`, `accessible`, `partie`,
> `cle_a_malus`, vides pour l'instant), `Talent`, `ArbreDeTalent`, `Personnage.debloquer_talent`.
>
> **Supprimée le 2026-11-03, à reforger entièrement par l'utilisateur : l'amélioration des compétences.** Plus
> d'arbre d'amélioration, de points d'amélioration, de menu « Améliorer » ni de sort « déjà amélioré » par les
> grimoires ; les ennemis n'améliorent plus leurs compétences. Restent : le niveau et l'expérience des compétences
> (sans effet pour l'instant), les champs de bonus des compétences lus par le combat (`multiplicateur_degats`,
> `bonus_toucher`, `bonus_critique`, `vol_de_vie`, `bonus_execution`, `pourcentage_types`...), tous à leur valeur
> neutre, prêts pour le nouveau système, et l'image `images/menu_améliorer_compétence.png`. Les corrections de base des
> compétences sont dans `scripts/logique/bases_competences.gd` (`BasesCompetences`).

- **Améliorations des armes : forgeron, alchimiste, enchanteresse** (2026-11-09, règles de l'utilisateur ;
  `scripts/logique/ameliorations_armes.gd`, `AmeliorationsArmes`) :
  - **Forgeron** (l'« armurier » jusqu'au 2026-11-11 ; rôle « armurier » dans le code) : ajoute des dés du type de l'arme (contondant au marteau, perforant à la lance, tranchant à
    l'épée), lancés **seulement par les attaques de l'arme** (Coup d'épée/Frénésie, Coup de lance/Balayage, Coup de
    marteau/Fracasser).
  - **Alchimiste** : dés de poison, feu, froid, foudre, arcane, chaos ou ombre, lancés **par les attaques de l'arme**
    (jamais par les sorts). Poison limité à 1d4.
  - **Enchanteresse** (rôle « enchanteur » dans le code) : dés de feu, froid, foudre, arcane, chaos ou ombre, lancés **par les sorts offensifs** du héros
    (Boule de feu, Souffle du chaos...), jamais par les coups d'arme.
  - Dés : 1d2, 1d3, 1d4 ou 1d6. Une arme reçoit **au plus 3 améliorations du forgeron** et **au plus 3 en tout
    chez l'alchimiste et l'enchanteur** (2 + 1, 1 + 2, 3 + 0... au choix). Les dés identiques s'additionnent
    (exemple de l'utilisateur : marteau 1d2 ×2 + 1d4, poison 1d3, feu des sorts 2d3).
  - Calcul : un type que la compétence fait déjà s'ajoute à ses dés (`Formules.des_type` : caractéristique,
    dégâts plats et % comptés une fois) ; un autre type devient un coup à part (`AmeliorationsArmes.types_en_plus`,
    jet × % du type, comme le dé bonus d'arme). La fiche de l'arme, l'onglet Dégâts et l'estimation des dégâts les
    montrent.
  - **Recettes** : une par dé chez le forgeron (4, « Recette de forge (1d3) » ; l'ancien nom « Recette
    d'armurier » est encore reconnu), une par élément et par dé chez l'alchimiste (27) et
    l'enchanteur (24). Elles se trouvent dans le donjon : butin « Recette » de l'éditeur de zones (ou butin d'un
    ennemi dans l'éditeur des ennemis ; objet « Au hasard » = une recette que le héros ne connaît pas). Lue en la
    ramassant, elle est connue pour toute la partie (`joueur.recettes`) et sert autant de fois qu'on veut.
  - **Prix** : or + ingrédients, dans `donnees/ameliorations_armes.json`. **À valider** : or proposé par Claude
    (1d2 = 30, 1d3 = 60, 1d4 = 100, 1d6 = 180, pour les trois) ; ingrédients vides en attendant le choix de
    l'utilisateur.
  - **Où** : le forgeron à la forge (`bloc_laboratoire_fourneaux_forge`), avec **son apprenti** ;
    l'alchimiste près des alambics (`bloc_laboratoire_distillation_cornues`), avec **son apprenti** ; l'enchanteresse
    dans la salle de lecture de la bibliothèque (`bloc_bibliotheque_lecture`). La **bibliothécaire et son assistante**
    sont dans le vestibule de la bibliothèque (`bloc_bibliotheque_vestibule`, à droite du grand bureau). Places dans
    `Aventure.COMMIS` (comme les commis, E pour parler) ; les apprentis, la bibliothécaire et l'assistante parlent
    seulement (présentation, quelques conseils). Images de l'utilisateur détourées par `outils/importer_artisans.py`
    (`images/pnj/artisan_<role>.png`, image fixe qui respire). Textes dans `donnees/dialogues.json` (armurier,
    alchimiste, enchanteur, commis_apprenti_forgeron, commis_apprenti_alchimiste, commis_bibliothecaire,
    commis_assistante), modifiables dans le menu Dialogues de l'éditeur de zones.

- **Donjon d'aventure** (2026-10-26, liste de l'utilisateur `..\liste des cohse a ajouter.odt`, feuille de route
  `FEUILLE_DE_ROUTE_AVENTURE.md`) : le jeu est centré sur l'exploration plutôt que sur le combat (l'ancien mode,
  un combat en entrant dans chaque salle, et son interrupteur `Aventure.ACTIF` ont été supprimés le 2026-10-31).
  **Décisions de l'utilisateur** :
  - **Les ennemis ne donnent plus rien** (ni expérience, ni or, ni butin ; code supprimé le
    2026-10-31), sauf les rares qui portent un équipement : une **élite** (gobelin plus fort en tête d'un groupe) lâche un objet, un
    **porteur** rend les objets confisqués qu'il porte.
  - **PV des ennemis** (2026-11-04, demande de l'utilisateur) : au début de la partie, un ennemi ordinaire encaisse
    **au moins 4 coups** du héros (3 coups de poing au maximum de leurs dés font 42, ou 57 contre un squelette) :
    50 à 60 PV (60 à 70 pour combattant, défenseur et squelette). Élites PV × 2,5 (~140), boss × 6 (~330).
  - **Données des ennemis réglables** (2026-11-04, éditeur de zones › Données › Ennemis) : PV, compétences, IA et
    butin de chaque sorte (7 gobelins, loup, squelette) dans `donnees/ennemis.json` ; réglages des compétences et
    des altérations (durée, cumul) dans `donnees/competences_editees.json`, appliqués tels quels (aussi au héros
    s'il a la même compétence). **IA** : des règles essayées dans l'ordre (compétence, chance, conditions, cible) ;
    l'ancienne IA codée en dur y est traduite avec les mêmes chances (`DonneesEnnemis.IA_DEFAUT`) ; le Chevalier de
    la mort garde sa Lame de la mort. **Butin** : vide par défaut (les ennemis ne donnent toujours rien) ; un objet
    réglé est reçu par le héros à la mort de l'ennemi, selon sa chance (`Ennemis.lacher_butin`, `Fouille.ramasser`).
  - **Plus de montée de niveau** (supprimée le 2026-10-31, avec l'expérience du héros, les points de caractéristique
    et les points passifs ; le héros reste au niveau 1). Le bandeau du haut montre l'or, les clés, les PA et les repos (plus le niveau ni l'expérience).
  - **Plus de combat en entrant dans une salle : les ennemis y rôdent, visibles** (à la Fear & Hunger), en
    **formes géométriques** en attendant leurs animations (`PresencesSalle`). Ils patrouillent ; s'ils voient le héros
    (cône de vue devant eux, **coupé par les piliers et obstacles**) ou l'entendent (il **court**, ou marche tout
    près), ils s'arrêtent (« ! ») puis le **poursuivent** ; perdu de vue, ils le cherchent (« ? ») puis reprennent
    leur ronde. **Se cacher** : rester **immobile dans l'ombre** (les zones les plus sombres du sol de l'image :
    `SallePeinte.dans_ombre`, le quart le plus sombre de chaque salle) ou derrière le premier plan ; marcher dans
    l'ombre divise leur vue par deux. Bandeau « Repéré ! », « Caché » ou « Dans l'ombre ». Un poursuivant peut
    **suivre le héros dans la salle suivante** (il entre par la même porte peu après). **Toucher un ennemi = combat**
    (on peut foncer sur eux) ; après une fuite réussie, il est repoussé et les rôdeurs se figent un instant.
  - **Fuite de combat** : nouveau bouton « Fuir » (`Combat.tenter_fuite`) : réussie, le combat s'arrête ; ratée, le
    tour est perdu. L'infobulle donne la chance.
  - **Deux sortes d'imbattables** : le **Chevalier de la mort** (« imbattable », ex-Chevalier de la mort ; fiche de
    l'utilisateur : 300 PV, chaque coup subi ramené à 1 ou 2 dégâts, 3 sur un critique ; frappe 2d6 tranchant +
    1d6 ombre ; plus lent que le héros qui marche ; une fois lancé à sa poursuite, il le **traque sur au moins
    2 salles** sans perdre sa trace ; mieux vaut le fuir) et le **geôlier** (s'il touche le héros, il l'emmène au
    cachot). **1 chevalier et 5 geôliers par étage** (décisions de l'utilisateur, 2026-10-27 et 2026-11-04 : un geôlier
    par secteur, voir « Étage carré » ; le karma négatif en
    ajoute un tous les 5 points, voir « Karma »).
  - **L'étage vit** (règles de l'utilisateur, 2026-10-27 ; `Aventure` « chasseurs », `menu_navigation._faire_vivre_l_etage`) :
    le chevalier part du **milieu des cryptes** depuis le 2026-11-10 (avant : du milieu de l'étage ;
    `Aventure.centre_etage` : la salle d'où la plus lointaine est la plus proche), les geôliers loin du départ. Le
    chevalier **change de niveau** (2026-11-10, `Aventure.PASSE_NIVEAUX`) : les escaliers entre les cryptes et l'étage
    sont pour lui des sorties de plus (pas ceux de la bibliothèque ni du laboratoire), il marche même quand le héros est
    sur l'autre niveau, et peut suivre le héros dans l'escalier s'il le poursuit. Ensuite tous vont de salle en salle **au hasard** (jamais dans la salle du
    boss, sans revenir sur leurs pas sauf impasse) à leur vitesse, **même dans les salles où le héros n'est pas** :
    seul l'affichage est réservé à sa salle. Traverser une salle prend 6 hauteurs de héros à leur vitesse de
    poursuite (`Aventure.duree_salle` : chevalier ≈ 9 s ; geôlier 6 s, fixé par l'utilisateur dans `DUREE_SALLE`). Un chasseur qui entre dans la salle du
    héros apparaît devant la porte de la salle d'où il vient ; dans la salle du héros, il fait sa ronde puis repart
    par une porte. **Un combat** les attire tous : ils apprennent dans quelle salle est le héros et y vont (à leur
    vitesse ; en entrant, ils savent où il est). Le chevalier l'entend aussi **depuis l'autre niveau** (2026-11-10) :
    il va à l'escalier du **chemin le plus court au total** (jusqu'à l'escalier, puis de sa sortie au combat ; à
    égalité, celui qui débouche le plus près du combat), le prend, puis marche jusqu'à la salle du combat
    (`but_niveau`). **Une action bruyante** (chaînes du prisonnier brisées) : le
    chevalier, s'il est à plus de 3 salles, **se téléporte à 3 salles** du héros, et il se dirige vers lui ; les
    geôliers ne se téléportent pas, ils se dirigent vers la salle du bruit. **Courir n'alerte que les ennemis de la
    salle** (ils l'entendent de plus loin), pas le reste de l'étage (décision de l'utilisateur). **Toute défaite est
    la mort** ; seul le geôlier mène en prison.
  - **Capture** (`Aventure.capturer`) : depuis le 2026-11-03 (règle de l'utilisateur), le geôlier met le héros dans la
    **prison la plus proche** de la salle où il est pris (depuis le 2026-11-04 : la prison de son coin pour un geôlier
    de coin ; sinon, des 4 prisons des coins, la plus proche par le chemin ; il se
    réveille dans sa 2e grande salle, au fond, à côté du couloir des cryptes : `Aventure.cellule_la_plus_proche`) ; le
    coffre des confiscations est près de cette prison. Sans prison (ancienne partie) : le **cachot** de l'étage (une
    salle à image « prison » la plus loin du boss, à au moins 3 salles du départ, qui sert aussi au Pacte de mort ;
    repli : le cul-de-sac le plus loin du boss). Le héros se réveille sans rien : équipement, sac et or confisqués. Chaque objet va dans le **coffre des
    confiscations** (dans une autre salle, avec tout l'or), est **perdu**, ou est **porté par un porteur**
    (gobelin rare, PV × 1,5 d'une élite, à vaincre pour le récupérer). **L'arme portée n'est jamais perdue** : elle
    est toujours dans le coffre des confiscations (rééquipée en l'ouvrant). Le geôlier repart dans une autre salle.
  - **Le boss garde sa salle** (on va à lui pour le combattre) ; « Monter » n'apparaît qu'une fois le boss vaincu.
  - **Un seul étage pour l'instant** (2026-11-03, demande de l'utilisateur : « on construit un niveau » ;
    `Donjon.NOMBRE_ETAGES` = 1, 5 avant), plus le **niveau des cryptes**, un monde à part (voir « Prisons et niveau des
    cryptes »). Vaincre le boss de l'étage puis « Monter » termine la partie.
  - **Donjon de 5 étages, généré en entier au lancement** (décisions de l'utilisateur, 2026-10-30 ; 1 étage depuis le 2026-11-03) :
    `Donjon.nouveau` crée les `Donjon.NOMBRE_ETAGES` étages d'un coup (plan, images des salles, population ;
    ≈ 400 salles en 0,6 s). Vaincre le boss du 5e étage puis « Monter » termine la partie : **écran de victoire**
    (l'écran de fin, titre « VICTOIRE », `principal.gd` résultat `["victoire"]`). Avant, le donjon était sans fin et
    chaque étage était créé à la montée. Taille d'un étage : environ 185 salles (étage carré, ci-dessous).
  - **Étage carré en 5 secteurs** (décision de l'utilisateur, 2026-11-04 ; avant : un long ruban, le boss au bout d'une
    voie de 35 à 40 salles) : un carré de 19 cases (`GenerateurEtage.COTE`). Le **boss au centre** (une seule porte,
    par le bas), le **départ au bas du secteur central** (`DEPART`), une **prison à chaque coin**, les **complexes** sur
    les côtés : laboratoire et cuisine-jardin à gauche et à droite (tirés au hasard), bibliothèque en haut ; le bas reste
    libre pour de futurs complexes. Les salles ordinaires forment **5 secteurs de patrouille** (clé « secteur » de la
    salle : 0 à 3 = coins bas gauche, bas droite, haut gauche, haut droite ; 4 = centre, `GenerateurEtage.CENTRE`) :
    au moins `SALLES_COIN` (9) salles autour de chaque prison, au moins `SALLES_CENTRE` (22) au centre. Un coin ne
    touche le centre que par **un passage** (`FRONTIERES_PAR_COIN`) ; la salle du côté du coin est une **salle
    frontière** (clé « frontiere »). Aucun autre passage ne relie deux secteurs (les complexes, fermés aux geôliers,
    les relient pour le héros). Les chemins évitent deux pas horizontaux de suite (`PENALITE_HORIZONTALE`) : une salle
    qui ne mène qu'à gauche et à droite n'a que 8 apparences parmi les images, contre 94 pour un couloir vertical.
  - **Un geôlier par secteur** (décision de l'utilisateur, 2026-11-04 : 5 geôliers par étage, `Aventure.GEOLIERS_PAR_ETAGE`) :
    chacun patrouille dans son **territoire** (`Aventure.territoires`, clés « secteur » et « territoire » du geôlier) et
    **s'arrête à son bord**, même quand il poursuit le héros (`but_permis` : il va à la salle de son territoire la plus
    proche du héros) ou le suit d'une salle à l'autre. Territoire d'un geôlier de coin : son secteur plus au moins
    `MORSURE_CENTRE` (5) salles du centre derrière sa salle frontière, et assez pour en avoir `TERRITOIRE_MIN` (20)
    (mesure : 20 à 31 salles, morsure de 5 à 8). Geôlier central : tout le centre sauf la salle du boss, plus les 4
    salles frontières (45 à 60 salles) ; il part à côté du boss. **Jamais plus de 2 geôliers dans une salle**
    (`MAX_GEOLIERS_PAR_SALLE`, `ouverte_au`). Un geôlier de coin enferme le héros dans **sa** prison ; le central, dans
    la plus proche. Anciennes parties sans secteurs : 2 geôliers qui vont partout (`GEOLIERS_SANS_SECTEURS`).

  **Ce que contient un étage** (`Aventure.preparer_etage`, une fois, enregistré dans la partie : clé « presences »
  de chaque salle, réglages de l'étage dans `donjon.aventure`) :
  - **zones d'ennemis** (2026-11-02, `donnees/zones.json`, `Zones`) : chaque zone (les salles dont l'image commence
    par un préfixe) a ses propres ennemis, modifiables sans toucher au code (mode d'emploi dans « _lisez_moi ») :
    sortes des groupes et leurs poids (« gobelin », une classe de gobelin, « squelette », « loup »), sortes des élites
    et de leur escorte,
    nombre d'élites fixe ou chance par groupe, chances de pacifiques, de loup, de féticheur menant des squelettes.
    Hors zone : « defaut » (75 % gobelins, 25 % squelettes, élite 12 %, pacifique 15 %, loup 50 %, féticheur 20 % :
    les anciennes constantes `Aventure.CHANCE_*`). **Cryptes** (décision de l'utilisateur) : **seulement des
    squelettes**, et **une seule élite, un féticheur**, dans tout le quartier. Depuis le 2026-11-06, les groupes des
    cryptes sont des squelettes ou des **guerriers squelettes** (moitié-moitié), et dans un groupe de 2 squelettes ou
    plus, un **mage squelette** (25 %) et un **élémentaliste squelette** (25 %) peuvent prendre la place d'un squelette
    (`chance_mage_squelette`, `chance_elementaliste_squelette` ; 0 hors des cryptes). Un groupe retient sa zone
    (`zone_ennemis`) ; il en tire ses ennemis même s'il en sort pour poursuivre le héros. Pas d'élite de plus dans
    les cryptes : ni la clé du boss ni l'amulette de Mariane n'en créent (s'il le faut, un squelette porte
    l'amulette). Chevaliers de la mort et geôliers ne partent jamais d'une zone, mais ils y passent ;
  - **geôliers jamais dans les cryptes** (2026-11-03, règle de l'utilisateur ; `Aventure.HORS_CRYPTES`,
    `Aventure.fermee_a`) : aucun geôlier n'est posé dans les cryptes, n'y entre en marchant, n'y est déplacé
    (capture, pacte, vacarme) ni n'y suit le héros par un passage ; un geôlier trouvé dans une crypte (ancienne
    partie) disparaît. Les cryptes sont donc sûres face à la capture (le Chevalier de la mort n'est pas concerné) ;
  - **cuisine = refuge** (2026-11-02, décision de l'utilisateur ; zone « cuisine » de zones.json, `"sans_ennemis": true`,
    `Zones.refuge`) : **aucun ennemi** n'est posé dans les 5 salles du bloc cuisine, et **aucun n'y entre** : ni
    gobelin, ni squelette, ni geôlier, ni Chevalier de la mort (`Aventure.prochaine_salle` ne choisit jamais un refuge ;
    attirés par le héros qui s'y trouve, les chasseurs renoncent à la porte ; personne ne l'y suit ; le vacarme ne
    téléporte pas le chevalier dedans ; capture, clé du boss, objets de quête et porteurs jamais dedans). Seuls les
    personnages neutres y vont (pas le gobelin blessé, `Aventure.PNJ_HORS_REFUGE`) ; l'utilisateur prépare ceux de la
    cuisine. Un ennemi qui s'y trouverait (ancienne partie) est déplacé ailleurs à la lecture de la salle ;
  - groupes de gobelins qui rôdent (salles ordinaires), parfois menés par une **élite** (appelée « chef » avant le 2026-10-31), parfois **pacifiques** (ils
    s'écartent ; au contact ils demandent grâce : les **épargner** (un peu d'or, parfois un objet, ils partent ;
    karma +1) ou les **attaquer** (karma −1 ; leur corps se fouille et leur âme se siphonne) : voir « Karma ») ;
  - Chevaliers de la mort et geôliers loin du départ ; le cachot (une grande salle d'une des **prisons des coins**, voir
    « Prisons et niveau des cryptes ») ; le boss, dont la classe est tirée dès la création de l'étage ;
  - un **coffre ancien** (cerclé de fer, sceau rouge) : l'**armure anti-boss** de l'étage (voir « Armure anti-boss ») ;
  - **diablotins** (`Rencontres.diablotin`, fiche de l'utilisateur) : ils transmettent les informations **au
    compte-gouttes** et **jamais deux fois la même dans une partie** : le **Chevalier de la mort** (14 informations,
    dans l'ordre, **un élément à la fois** depuis le 2026-10-31 : une résistance, sa lame... ; sa limite de dégâts subis reste
    secrète, aucun diablotin n'en parle), **l'étage** (faiblesse puis force du boss, direction du geôlier, du pupitre, d'une cachette,
    d'un chevalier, de la succube, d'une salle verrouillée), **« Mes affaires ? »** après une capture (où sont le
    coffre des confiscations et les porteurs) et **« Autre chose ? »** (conseils sur les mécaniques ; le lore viendra
    dans `Rencontres.LORE`). Les lieux sont donnés **depuis la salle du diablotin** (2026-10-30) : « à 3 salles d'ici,
    en partant par la sortie de gauche (ouest) » (plus court chemin, `Rencontres.direction`). Ils **peuvent mentir, mais seulement sur le donjon, jamais sur les ennemis** : une réponse
    à « Cet étage ? » sur trois (`Rencontres.CHANCE_MENSONGE`) est un mensonge (fausse direction de la cachette ou du
    pupitre, salle secrète ou coffre qui n'existent pas, lame « capable de blesser le Chevalier de la mort »), noté au
    journal comme une vraie information ; le diablotin ne se contredit jamais ensuite. Chacun répond à 2 questions puis disparaît. Chaque réponse va dans le
    **journal** du joueur (touche **J**, ou bouton « Journal » du menu Pause) ;
  - **Glossaire du compte** (2026-10-31) : les informations **générales sur les ennemis** (Chevalier de la mort,
    et les conseils qui parlent du geôlier ou des gobelins : `Rencontres.ASTUCES`, 3e champ) vont aussi dans l'onglet
    **« Glossaire »** du journal (clic, ← → ou G). Il est lié au **compte** (`Compte`, fichier `user://compte.json`) :
    il **reste quand le joueur meurt et recommence**, et un diablotin ne redit **jamais** une information sur un
    ennemi déjà apprise, même dans une autre partie. Le reste (étage, affaires, conseils généraux) ne vaut que pour
    la partie. Pendant les tests (`-s`), le compte reste en mémoire et n'écrit rien ;
  - **Statistiques du Chevalier de la mort cachées** (2026-10-31) : sa fiche détaillée et son info-bulle de combat
    affichent « ??? » à la place de chaque valeur (PV, caractéristiques, attaque, défense, compétences ; jauges
    pleines). Drapeau `stats_cachees` (posé par `Aventure.creer_imbattable`), lu par `FicheEnnemi.stats_cachees` ;
  - **Salles pièges désactivées** (2026-10-31) : `Donjon.CHANCE_PIEGE` = 0 (1 sur 15 avant ; `salle_piege` gardée) ;
  - **Potions de niveau 1** (2026-10-31) : la potion de soin rend **40 PV**, celle de mana **40 points de mana**
    (valeur fixe : `"fixe": true` dans l'effet, `Consommable.POINTS_NIVEAU_1`) ; niveaux 2 et 3 inchangés (% du
    maximum). Les potions que boivent les ennemis en combat gardent l'ancienne règle (40 PV soigneraient un gobelin
    en entier) ;
  - **Coffre des confiscations près du cachot** (2026-10-31) : le coffre (objets et or) est à **3 salles au plus** de
    la salle où le héros se réveille (`Aventure.salle_du_coffre`, `COFFRE_PRES_DU_CACHOT`), jamais dans une salle
    fermée à clé ;
  - **Blocs de salles** (2026-10-31, demande de l'utilisateur : on va remplacer petit à petit les salles tirées au
    hasard par des **blocs de salles connectés les uns aux autres**) : un lot d'images de l'utilisateur forme des
    salles reliées dans un ordre fixé (`BlocsSalles.BLOCS` : position de chaque salle sur la carte, liens **porte à
    porte**, entrées vers le reste de l'étage). Le générateur pose chaque bloc contre un côté de l'étage carré
    (depuis le 2026-11-04), ses entrées raccordées à l'étage (`GenerateurEtage._poser_bloc`) ; ses salles reçoivent leur
    image et leurs sorties dès la création de l'étage (`Donjon._habiller_blocs`) ; ses images (`bloc_*`) ne servent
    jamais ailleurs. Premier bloc, **cuisine** (un par étage) : **salle à manger** (entrée par le bas, depuis l'étage)
    → porte du fond → **cuisine** → porte du fond à gauche (elle mène vers l'avant, le nord) → **réserve de la
    cuisine** (image « petite porte de la cuisine ») → porte de gauche → **cellier gauche** (ouest), porte de droite →
    **cellier droit** (est) ; l'**arche du fond** de la réserve ressort sur l'étage (deuxième entrée). Exception
    d'orientation voulue : on entre dans un cellier par le bas de son image. Zones relevées à la main
    (`outils/importer_blocs.py`, planche `C:\IA\pont-blender\bloc_cuisine\planche_zones.png`, retouchables dans
    l'éditeur de zones) ;
    Deuxième bloc, **bibliothèque** (2026-11-04, un par étage, 14 images de l'utilisateur) : un **complexe fermé**
    de 14 salles sur 4 × 4 cases, **deux entrées** seulement (le bas du vestibule au sud, l'allée du fond de la salle
    au globe au nord), et un **refuge** (zone « bibliotheque » de `zones.json`, `"sans_ennemis": true`) : ni ennemis,
    ni geôlier, ni Chevalier de la mort n'y sont posés ni n'y entrent. Plan (choix de Claude d'après les portes
    peintes, refait le 2026-11-04 avec des portes cohérentes) : vestibule → nef → allée des lecteurs → salle au globe →
    étage ; vestibule ↔ galerie ouest (à gauche) et archives (à droite) ; nef ↔ galerie des balcons (à gauche : → salle
    des globes → salle de lecture → salle des piles) et salle aux vitraux (à droite : → galerie haute → cabinet des
    cartes → galerie aux tapis). Zones relevées par Claude (`outils/importer_blocs.py bibliotheque`, planche
    `C:\IA\pont-blender\bloc_bibliotheque\planche_zones.png`), à retoucher dans l'éditeur. Les blocs sont posés du
    plus grand au plus petit ; si l'un ne trouve pas de place, le plan de l'étage est refait (10 essais au plus,
    `GenerateurEtage.ESSAIS_BLOCS`). Les 14 salles de la bibliothèque s'ajoutent à l'étage (`"en_plus"`) : un étage
    passe d'environ 88 à environ 100 salles (environ 155 avec le laboratoire, environ 180 avec le jardin), et garde ses boucles ;
    Troisième bloc, **laboratoire d'alchimie** (2026-11-04, un par étage, 36 images de l'utilisateur en 5 groupes) :
    complexe fermé, **refuge** (zone « laboratoire »), **trois entrées** (couloir des fioles au sud, couloir de l'ouest,
    fond de l'étude à l'escalier au nord). **Structure cohérente** (demande de l'utilisateur) : une porte de gauche
    mène à la porte de droite de la salle voisine et inversement, le fond d'une salle au bas de la suivante ; 8 images
    sont affichées en **miroir** (`"miroir"` dans `BlocsSalles`) pour que leurs portes tombent du bon côté. Ailes :
    salle principale au centre (deux colonnes, la grande salle ouvre à l'ouest, au nord et à l'est), distillation à
    l'ouest, fourneaux à l'est, étude au nord ; quelques boucles là où deux portes peintes se font face. Portes relevées
    par Claude (`outils/importer_blocs.py`, `LABO`), sol et obstacles **détourés automatiquement**
    (`outils/detourer_sols.py`), à retoucher dans l'éditeur ;
  - **Jardin : potager et verger** (2026-11-04, 18 images de l'utilisateur ; une 19e était un doublon) : rattaché au
    bloc cuisine par l'**arche du fond de la réserve** (« petite porte »), et à l'étage par **deux autres entrées** (le
    fond du clos du verger et celui de la sortie du verger, au nord). Ce n'est **pas un refuge** : les ennemis ordinaires
    peuvent y être posés et y entrer, mais **ni le geôlier ni le Chevalier de la mort** (zone « jardin » de
    `zones.json`, `"sans_chasseurs": true`, `Zones.sans_chasseurs`, `Aventure.fermee_a`). Potager au sud (6 salles),
    verger au nord (11), un potager caché ; portes cohérentes (gauche ↔ droite, fond ↔ bas, 3 salles en miroir) ;
  - **Bibliothèque refaite** (2026-11-04, demande de l'utilisateur) avec la même cohérence : les salles de côté
    s'ouvrent par une porte en face (galerie ouest, archives, galerie des balcons, salle aux vitraux), et plus par le
    bas ; nouvelles portes du fond relevées (salle des globes, de lecture, cabinet des cartes) ;
  - **Blocs réassemblés** (2026-11-10, portes retracées par l'utilisateur dans toutes les salles) : les plans décrits
    ci-dessus (ordre des salles, entrées) sont remplacés par ceux de `blocs_salles.gd`, trouvés par
    `outils/assembler_blocs.py`. La règle gauche ↔ droite, fond ↔ bas tient partout, sauf les liens marqués
    **« par le bas »** (on entre dans la salle par sa porte du bas) : les 2 celliers, 3 liens de la bibliothèque, 7 du
    laboratoire (le minimum avec leurs portes actuelles). Après une retouche de portes : `tests/test_liens_blocs.gd` ;
  - **Bibliothèque et laboratoire en niveaux à part** (2026-11-10, demande de l'utilisateur : « on va tricher un
    peu ») : ils ne sont plus posés sur l'étage. Chacun est un **niveau unique**, séparé du reste du donjon comme les
    cryptes, et séparé de l'autre : bibliothèque = niveau 102 (`Donjon.NIVEAU_BIBLIOTHEQUE`), laboratoire d'alchimie
    = niveau 103 (`Donjon.NIVEAU_LABORATOIRE`) ; clé `"niveau"` du bloc (`BlocsSalles.niveau_a_part`). Le niveau
    contient seulement les salles du bloc, avec leurs liens (`Donjon.generer_niveaux_blocs`). **Chaque entrée du bloc
    est un passage**, marqué comme celui des cryptes (sortie « passage » de l'image, escalier sur la carte, changement
    de niveau en la franchissant) : il mène à une **salle ordinaire de l'étage** dont une porte, du côté d'une case
    vide (fond de préférence, sinon un côté), ramène à cette entrée (`Donjon._poser_passages_blocs`). Ces salles sont
    tirées au hasard à `Donjon.ECART_PASSAGES` (5) cases au moins du départ et des autres passages (choix de Claude) :
    2 passages pour la bibliothèque, 3 pour le laboratoire. Refuges : aucun ennemi ; l'enchanteur, l'armurier et
    l'alchimiste y sont posés. Bandeau « Bibliothèque — Salle … », « Laboratoire d'alchimie — Salle … », cartes
    « Carte de la bibliothèque », « Carte du laboratoire d'alchimie ». La cuisine et le jardin restent sur l'étage.
  - **Couloirs aux livres** (2026-11-04, 37 images de l'utilisateur, `outils/importer_couloirs_livres.py` →
    `couloir_livre01` … `couloir_livre37`) : salles ordinaires du reste de l'étage, jamais dans les cryptes, les prisons
    ni les blocs (`PlanSalles` : les salles réservées ont leurs images). Toutes leurs portes sont des **sorties
    potentielles** (une porte sans salle derrière devient un mur, sans malus) ; sol détouré automatiquement ;
  - **Cachettes** (règle de l'utilisateur, 2026-11-01) : zones « cachettes » tracées avec l'éditeur de zones (couche 6).
    Le héros qui s'y trouve n'est **ni vu ni entendu** (bandeau « Caché ») ; les ennemis **ne l'y poursuivent pas** :
    ils n'entrent pas dans la zone, perdent sa trace et ne lancent pas de combat (même le Chevalier de la mort qui le
    traque). Exception : un ennemi qui le poursuivait à moins de `PresencesSalle.PROCHE_CACHETTE` (0,6 hauteur de
    héros, choix de Claude, à valider) quand il y est entré l'a **vu entrer** et peut l'y suivre. En sortant, ce
    privilège disparaît. (À ne pas confondre avec les cachettes secrètes dans les murs, qui cachent des objets.)
  - **Prisonniers des cellules** (ébauche, 2026-11-01 ; l'utilisateur fournira dialogues, informations et quêtes) :
    un prisonnier par **zone de dialogue** « prisonniers » tracée avec l'éditeur de zones (`Aventure._poser_prisonniers`) ;
    il est peint dans l'image (rien n'est dessiné par-dessus) et on lui parle quand le héros est dans sa zone. On
    peut lui **parler** (une petite information de `donnees/prisonniers.json`, jamais deux fois, notée au journal),
    le **tuer** (karma −1, `Karma.ACTES` « tuer_prisonnier_cellule » ; son corps reste, 1 âme à siphonner) ou partir.
    Accueil et informations des prisonniers ordinaires : encore vides dans `donnees/prisonniers.json`.
  - **Quêtes des prisonniers** (2026-11-02, textes de l'utilisateur ; `scripts/logique/quetes_prisonniers.gd`) : tout
    le contenu est dans `donnees/prisonniers.json` (« quetes », « objets » ; mode d'emploi dans « _lisez_moi ») pour
    pouvoir les changer sans toucher au code. Chaque quête est posée **une fois par partie**, dans une cellule d'une
    prison d'un des étages de sa liste « etages » (les trois : étage 1, pour les essayer). Une quête est une suite
    d'**étapes** : texte (une bulle par ligne) et actions la première fois, répliques répétées ensuite, objet à
    donner (bouton « Donner : ... »), événement attendu (élite vaincu). Actions : karma, sort au hasard, objet posé
    au sol (cuisine du bloc cuisine, à ramasser avec E), objet confié à un élite (sur son corps ; « {direction} »
    dans un texte dit où il est : « vers le nord-est, à 5 salles d'ici »), élite (ou élite+, PV × 1,5) qui entre par
    une porte et attaque, Chevalier de la mort de l'étage qui entre ou attaque tout de suite, bijou de récompense,
    départ du prisonnier. On peut toujours tuer un prisonnier à quête (karma −1).
    | Prisonnier | Déroulé |
    |---|---|
    | Vieux magicien | soupe à la cuisine → karma +1 et un sort au hasard ; ensuite il dort : trois réveils, puis « GARDE ! » (un élite attaque) ; élite vaincu et on l'embête encore → malédiction, karma −2, le Chevalier de la mort entre ; puis à chaque fois « AHAHAHAHA ! » et combat direct contre le chevalier |
    | Prisonnier malade | une potion de soin → de la nourriture (soupe posée à la cuisine, ou toute nourriture) → la clé de sa cellule, sur un élite loin de lui (il dit où) → **le prisonnier était l'élite** : un élite+ « Faux prisonnier+ » surgit à sa place et attaque |
    | Mariane | son amulette, sur un élite des catacombes (salles « crypte ») : **Amulette de Mariane** (intelligence +2, Mana +1, sagesse −1, équipable : on peut la garder) → un anneau **rare** (meilleur rang de l'étage + 2 : rang 4 à l'étage 1), elle disparaît |
    Validé par l'utilisateur : élite+ = élite aux PV × 1,5 ; « bague de niveau +2 » = **rare** à l'étage 1 (meilleur
    rang de l'étage + 2 ; précieux avant, corrigé le 2026-11-02) ; les catacombes sont les salles « crypte ». Limite : le prisonnier est peint dans l'image, il y reste après son départ (on ne peut
    simplement plus lui parler) ;
  - **Commis** (2026-11-04, animations de l'utilisateur) : un **commis dans la cuisine** du bloc cuisine (celui à la
    louche) explique la cuisine (touche K, préparations, feu de camp, eau, recettes, bouillon, viande crue) ; un
    **commis dans le cellier droit** dit où trouver des ingrédients (marchand, loups, provisions au sol). Place fixe
    dans l'image (`Aventure.COMMIS`, choix de Claude), animation de repos en boucle (`images/pnj/commis_<rôle>_anim`,
    `outils/importer_commis.py`) ; on leur parle avec E, autant qu'on veut (une bulle par explication). La
    **cuisinière** (image fixe de l'utilisateur, détourée par `outils/importer_cuisiniere.py`, qui respire doucement)
    est aussi dans la cuisine, devant la table des fours ; elle bougonne et renvoie au commis pour apprendre à cuisiner.
  - **Dialogues** (2026-11-04) : les textes des personnages (commis, diablotin, succube, gobelin blessé, prisonnier
    enchaîné, autel, gobelins pacifiques, rumeurs, prisonnier des cellules sans quête) sont dans
    `donnees/dialogues.json` (`Dialogues`) ; ceux des prisonniers et de leurs quêtes restent dans
    `donnees/prisonniers.json`. Les deux se modifient dans l'éditeur de zones, menu **Dialogues** ;
  - **Viande des loups** (règle de l'utilisateur, 2026-11-04) : chaque loup d'un corps fouillé donne **1 viande crue**
    (ingrédient) en plus du reste (`Fouille.VIANDE_PAR_LOUP`) ;
  - **Catégorie « Divers »** (2026-10-31) dans l'inventaire et chez le marchand : objets neutres qui ne s'équipent ni
    ne s'utilisent (vaisselle, argenterie, gemmes, objets cassés), pour de futures quêtes ou la revente. Les **clés**
    du héros s'y affichent en tête (« Clé rouillée ×N ») ;
  - **Catégories « Nourriture » et « Ingrédients »** (2026-11-03, demande de l'utilisateur) dans l'inventaire (deux
    rangées d'onglets) et chez le marchand. La **nourriture se mange** (double-clic, hors combat) et rend des PV ; les
    **ingrédients** ne se mangent pas (ils serviront à cuisiner). Le marchand vend 2 à 4 nourritures et 1 à 3
    ingrédients. **Catalogue** (liste de l'utilisateur) : `donnees/objets_divers.json` — objets divers (gobelets,
    assiettes, chandeliers, couteaux, seau, pépite et dent en or, **pierres en 3 tailles** : petit / normal / grand
    rubis, émeraude, saphir à 80 / 160 / 240 or, grenat 40 / 80 / 120, décision de l'utilisateur), tissu, métal,
    bois, planche ; matériel de cuisine : marmite, silex, amadou, page de livre de cuisine), nourritures (**bol de
    soupe et viande grillée 35 PV, viande bouillie 30, viande séchée 25, fruits 15**, décision de l'utilisateur ;
    bouillon), ingrédients (légumes, viande crue, viande périmée, œuf, lait, farine, miel, champignon, herbes, ail).
    La nourriture ne se mange **jamais en combat** ;
  - **Cuisine** (2026-11-03, règles de l'utilisateur, conception complète dans `CUISINE.md`) : touche **K** en
    exploration. 1 à 4 ingrédients (+ un bouillon) et une préparation : sans feu, **grillé** (feu de camp ou cuisine ;
    **on ne cuit jamais à même une torche**, elle sert seulement à allumer du bois), **bouilli** (feu de camp ou
    cuisine ; hors de la cuisine : marmite + 1 L d'eau du seau de 10 L, rempli à la cuisine ou à un **point d'eau**),
    **mijoté / four** (seulement au foyer de la cuisine, eau à volonté). **Feu de camp** : bois allumé à une torche
    (brandon) ou amadou + silex ; 3 plats ou 10 minutes, puis le bois est consumé. Valeurs cachées des ingrédients
    (`donnees/cuisine.json`) ; recette = somme × multiplicateur, sinon **mixture** (½) ou **plat immonde** (¼). Recettes
    connues au départ : viande grillée, brochette, viande bouillie, compote ; les autres s'apprennent en les réussissant
    ou par une **page de livre de cuisine** (plus tard : les prisonniers). Une recette bouillie avec viande laisse un
    **bouillon** (se boit, ou s'ajoute à un plat sans remplacer l'eau). Liste complète des 14 949 mélanges :
    `python outils/cuisine_combinaisons.py` → `outils/cuisine/combinaisons.csv` ;
  - **Maux persistants** (`Maux`, règle de l'utilisateur, servira aussi à la maladie) : **intoxication alimentaire**
    (viande périmée 1 fois sur 2, viande crue 1 fois sur 4) : régénération des PV coupée, −4 PV par minute en tics de
    15 s pendant 8 minutes ; une 2ᵉ ajoute sa durée ; **peut tuer** ; compte en exploration et en combat, pas dans
    les menus. Affichée en rouge sous le bandeau du haut. Pas encore de remède (établi d'alchimie à venir) ;
  - **Coffres et points de fouille** (2026-11-11, demande de l'utilisateur) : couches « Coffres » (C) et « Fouilles »
    (F) de l'éditeur de zones (voir plus bas). Un **coffre** est posé au sol (image provisoire
    `images/objets_salles/coffre.png` en attendant la vraie), il arrête le héros, « Ouvrir (E) ». Un **point de
    fouille** est invisible, posé au pied d'un meuble peint (armoire, tonneau…), « Fouiller (E) » ou « Ouvrir (E) »
    au choix, avec sa **sorte de meuble** : bibliothèque, tonneau, caisse de nourriture, fournitures d'alchimie,
    fournitures de forge, débris ou divers (« Fouiller la bibliothèque (E) », « Vous fouillez la bibliothèque… » ;
    divers : sans nom ; `Fouille.MEUBLES`, clé « meuble »). Un point de fouille peut avoir un **butin au hasard
    selon son meuble** (case cochée d'office pour un nouveau point ; clé « hasard ») : une ligne tirée dans la table
    du meuble, `donnees/fouilles.json` (modifiable ; souvent rien : 45 % caisse de nourriture à 67 % débris ; or
    moyen sous 1 pièce par fouille ; recettes 4 % en bibliothèque, alchimie, forge, de l'artisan du lieu), en plus
    du contenu de la liste. Chacun a un **contenu** (liste de butins réglés comme le butin au sol) : le héros reçoit tout en une
    fois (« Vous ouvrez le coffre. Vous ramassez… » ; vide : « rien d'intéressant »), une seule fois par salle du plan
    (`Fouille.ouvrir`, `Fouille.CONTENANTS`, clés « coffres » et « fouilles » du .json de la salle).
  - **Butin posé à la main** (2026-11-03) : onglet « Butin » de l'éditeur de zones (voir plus bas). Le butin est sur
    le sol de chaque salle qui utilise l'image (or en tas, potion en fiole, le reste en sac ; images provisoires de
    `outils/dessiner_butin.py`), ne bloque pas le passage, se ramasse avec **E** (« Ramasser (E) ») une fois par salle
    du plan, puis disparaît (`Fouille.ramasser`). Or au hasard = comme un squelette (10-30 × étage) ; or fixé = le
    montant exact (sans le karma) ; potion du niveau de l'étage ; arme / équipement du rang choisi ou de l'étage ;
  - **choix moraux** (`Rencontres`) : gobelin blessé (le soigner avec une potion : clé ou grimoire ; l'épargner : un
    secret vrai ; l'achever : son corps reste, à fouiller et à siphonner), prisonnier (briser ses chaînes : bruyant, les ennemis de la
    salle accourent, il donne une clé ; lui demander ce qu'il sait : il dit vrai), autel de sang (offrir des PV contre
    +1 dans une caractéristique). Clémence (+1) et cruauté (−1) changent le **karma** (`donjon.moralite` les compte) ;
  - **Karma** (règles de l'utilisateur, 2026-10-31 ; `Karma`, gardé dans le héros, affiché dans le bandeau et l'écran
    des caractéristiques) : épargner des pacifiques, soigner ou épargner le gobelin blessé, libérer le prisonnier
    donnent +1 ; tuer des pacifiques ou achever le gobelin blessé −1. **Négatif**, par point : diablotins +5 % de
    mensonges, prix des marchands +5 %, **Chevalier de la mort +5 % de vitesse de déplacement** (dans la salle comme
    d'une salle à l'autre ; règle de l'utilisateur du 2026-11-03 : `Karma.facteur_vitesse_chevalier`, « facteur_vitesse »
    de la présence ; à −10, il va 50 % plus vite). Avant le 2026-11-03 : un Chevalier de la mort de plus tous les
    5 points ; ceux d'une ancienne partie repartent. **Positif**, par point : diablotins +5 % de vérité,
    prix −5 % (jamais sous 25 %, choix de Claude), **or gagné +5 % de toutes les sources** (fouilles, cachettes,
    coffres, pacifiques). **Le marchand vend plus ou moins cher, mais rachète toujours au même prix** (décision de
    l'utilisateur). Tout est réglé par trois tables de `Karma`, faites pour être nuancées facilement (l'utilisateur
    ajoutera des quêtes spéciales au karma négatif) : `ACTES` (ce que vaut chaque acte), `EFFETS` (effet d'un point,
    séparément en négatif et en positif), `PALIER` / `PALIERS` (ce qui arrive aux paliers ; `Karma.palier` sert de
    point d'entrée aux futurs systèmes). Habitants plus froids ou plus chaleureux selon le karma (accueil des
    diablotins). **Pas encore fait** : les quêtes (plus ou moins nombreuses, meilleures récompenses tous les +5),
    faute de système de quêtes ;
  - **Corps et âmes** (règles de l'utilisateur, 2026-10-31) : un ennemi vaincu (groupe, porteur, boss) laisse son
    **corps** dans la salle (`Aventure.laisser_cadavre`, enregistré avec la salle) : la dernière image de son
    animation de mort, ou, pour une sorte sans animation de mort (squelette, loup...), son image de base couchée sur
    le dos. Le gobelin blessé est dessiné en train de s'effondrer (milieu de son animation de mort) ; achevé, son
    animation va jusqu'au bout et son corps reste. Touche E : le **fouiller** (une
    fois : comme un squelette, 50 % rien, 35 % or, 15 % équipement ; corps d'un pacifique : 2 à 6 or × étage, 10 %
    potion, 2 % équipement) ou **siphonner son âme** (il disparaît alors). **1 âme par ennemi, 3 pour une élite, 5
    pour le boss de l'étage** ; **3 âmes = 1 point de caractéristique** à répartir dans l'écran
    des caractéristiques (triangles rouges, touche C). Pacifiques épargnés : 5 à 15 or × étage, 20 % une potion, 5 %
    un équipement (valeurs validées par l'utilisateur) ;
  - **succube** (`Rencontres.succube`, un étage sur deux : étages 1, 3, 5…) : pas de combat, elle propose un
    **pacte** contre une part des **PV max, perdus pour toujours** (`Aventure.PACTES`, `sceller_pacte`), puis
    disparaît (on peut refuser et revenir). Petits pactes (25 % des PV max) : **Voile** (jusqu'à la fin de
    l'étage, les ennemis voient 2 fois moins loin et le héros reste caché dans l'ombre en marchant, pas en
    courant), **Carte de chair** (tout l'étage sur la carte, avec cachettes, geôliers et Chevalier de la mort, jusqu'à la
    fin de l'étage), **Baiser du geôlier** (la prochaine capture échoue, le geôlier part dans une autre salle).
    Grands pactes (50 %) : **Apaisement** (un Chevalier de la mort de l'étage disparaît), **Pacte de mort** (la prochaine
    mort est annulée : réveil au cachot avec 1 PV, sans rien perdre). Un pacte déjà actif ne se reprend pas ;
    refusé s'il ne laisse pas au moins 1 PV max ;
  - **pupitre** (bibliothèque, un étage sur deux : un **grimoire**), **râtelier
    d'armes** (une arme), **cachettes secrètes** invisibles (une lueur quand on passe tout près, « Examiner (E) » :
    clé, grimoire, objet d'un rang de plus, ou or) ;
  - **salles verrouillées** : une partie des salles bonus (coffre, choix de bonus) ; il faut une **clé** (cachettes,
    prisonnier, gobelin soigné) ; leur coffre a un rang de plus et 50 % d'or en plus. Cadenas sur la carte.
  - **Salle du boss fermée** (décision de l'utilisateur, 2026-11-01) : elle ne s'ouvre qu'avec la **clé du boss** de
    l'étage, unique, portée par une **élite** loin du départ (au moins `Aventure.DISTANCE_CLE_BOSS` = 8 salles) : il
    faut la vaincre puis fouiller son corps (siphonner son âme fait aussi tomber la clé). Les clés rouillées n'y font
    rien. Les **diablotins** peuvent dire où rôde l'élite qui la porte (vrai : elle touche un ennemi). La clé du boss
    s'affiche dans la catégorie « Divers » de l'inventaire ;
  - **Boss au centre de l'étage** (décision de l'utilisateur, 2026-11-04 : la clé du boss suffit, plus besoin de
    l'éloigner du départ ; du 2026-11-01 au 2026-11-04 : à 35 à 40 salles du départ) ;
  - **Ennemis isolés** (décision de l'utilisateur, 2026-11-01 : plus d'ennemis, pas plus de groupes) : dans une salle
    ordinaire sans groupe, un ennemi rôde seul une fois sur six (`Aventure.CHANCE_ISOLE` ; jamais élite, pacifique
    ni loup). Mesure : ≈ 9 ennemis isolés et ≈ 30 ennemis hostiles par étage (≈ 19 avant) ;
  - **Sorts et équipement viennent de l'exploration** : le joueur ne choisit un sort **qu'au tout début** de la
    partie ; ensuite, chaque **grimoire** (pupitre, cachettes, gobelin soigné) lui apprend un **sort tiré au hasard**
    parmi les sorts de départ qu'il n'a pas pris (depuis l'épuration du 2026-11-06, il n'existe plus que les
    6 sorts de départ depuis le 2026-11-06 ; `Aventure.lire_livre`) ; s'il connaît déjà tout, le
    grimoire ne lui apprend rien (il n'est plus « déjà amélioré » depuis le 2026-11-03 : amélioration supprimée) ;
    équipement des coffres, du râtelier, des cachettes, des élites et des squelettes. Les **compétences** (attaques
    d'arme) ne s'apprennent pas encore ainsi : à décider.
  - **Touche E** : parler, lire, fouiller le râtelier, examiner, ouvrir (la présence à portée passe avant le
    squelette).

  **Valeurs choisies par Claude, à valider** (`scripts/logique/aventure.gd`, `presences_salle.gd`, `rencontres.gd`) :

  | Réglage | Valeur |
  |---|---|
  | Groupes par salle ordinaire | 0 : 80 %, 1 : 20 % (« très peu », décision de l'utilisateur du 2026-10-30 ; 35/50/15 avant) ; 2 ennemis au plus par groupe, loup compris (`Aventure.MAX_PAR_GROUPE`) ; ≈ 8 groupes par étage de 50 salles, ≈ 13 depuis les étages de 80 |
  | Élite / pacifique | 12 % / 15 % des groupes |
  | Chevalier de la mort par étage | 1 de base, + 1 par palier de 5 points de karma négatif |
  | Chevaliers / geôliers / diablotins / choix moraux par étage | 1 (+ karma) / 5, un par secteur (utilisateur) / 7 (utilisateur) / 2 |
  | Pupitre, râtelier | pupitre un étage sur deux (50 %), râtelier 1 par étage |
  | Cachettes | 2 à 3 par étage, au moins une clé par salle verrouillée ; le reste : or 45, objet 40, grimoire 15 (poids) |
  | Grimoire | un des 6 sorts de départ pas encore connu ; gobelin soigné : grimoire 25 %, clé 75 % |
  | Salles bonus verrouillées | la moitié (au moins une) des coffres et choix de bonus |
  | Fuite | 45 % + 3 % par point de dextérité − 10 % par ennemi au-delà du premier, entre 15 et 90 % ; boss 15 % |
  | Confiscation | 50 % coffre, 25 % perdu, 25 % porteur (3 objets par porteur) |
  | Vitesse des rôdeurs (× la course du héros, qui marche à 0,45) | ronde 0,22 ; poursuite : gobelins 0,58, porteur 0,5, Chevalier de la mort 0,36, geôlier 0,64, boss 0,48 (ralenties de 20 % le 2026-10-26) |
  | Vue (hauteurs du héros), cône | gobelins 2,4, Chevalier de la mort 3, geôlier 2,8, boss 1,6 ; 120° |
  | Ouïe | course 1,8 ; marche 0,7 ; caché (s'il bouge) 0,45 |
  | Perte de vue avant la recherche | 2,5 s (Chevalier de la mort 5 s, geôlier 3,5 s) ; recherche 4 s |
  | Suivre dans la salle suivante | gobelins 50 %, porteur 40 %, Chevalier de la mort 100 %, geôlier 80 % |
  | Faiblesse / force du boss | résistance −50 / +60 dans deux types tirés pour l'étage |
  | Diablotin | ment sur le donjon 1 réponse « Cet étage ? » sur 3 (utilisateur), jamais sur les ennemis ; jamais deux fois la même chose dans la partie ; 2 réponses puis disparaît (choix de Claude) ; rit quand le héros approche à 1,5 hauteur de héros, puis toutes les 8 à 16 s (choix de Claude) |
  | Chevalier de la mort (fiche de l'utilisateur) | 300 PV ; coups subis ramenés à 1-2 (3 en critique) ; **13d2 tranchant + 15 % des PV max de la cible** (2026-11-01 ; 12d2 tranchant + 6d2 ombre avant) ; chaque coup qui touche retire **6d2 + 15 % du mana max** de la cible, et **la moitié du mana retiré** (arrondie en dessous) inflige autant de dégâts d'ombre ; dés (dés fixes, pas réduits d'un cran ; l'armure et les résistances du héros s'appliquent) ; traque sur 2 salles ; vitesse 0,36 (choix de Claude : « plus lent que la marche ») ; part du milieu de l'étage, erre de salle en salle (≈ 9 s par salle, choix de Claude), attiré par les combats, téléporté à 3 salles par une action bruyante (utilisateur) |
  | Autel | 40 % des PV max contre +1 dans une caractéristique au hasard |
  | Succube (décidé par l'utilisateur) | taille 1,3 hauteur de héros ; un étage sur deux ; Voile, Carte de chair, Baiser du geôlier : 25 % des PV max ; Apaisement, Pacte de mort : 50 % (arrondi au-dessus, pour toujours) ; étages impairs (choix de Claude) |

- **Exploration dans des salles peintes où l'on marche** (au lieu d'une image fixe et de flèches) :
  les salles du banc d'essai `C:\ia image\Salle de donjon\test_salle` (salle 1, salle 2, salles
  porte 1 à 6), avec leur moteur (sol, obstacles, perspective, premier plan, décor animé — la vidéo de la salle en pleine résolution depuis le 2026-10-19 (le son a été retiré le 2026-10-18), héros
  qui marche, court et respire en 8 directions) et leur chargement rapide.
  - **Perspective** (2026-11-05, `outils/mesurer_perspective.py`) : la taille du héros est proportionnelle à la
    distance de ses pieds à l'horizon de l'image ; au haut du sol il garde 30 % de sa taille de près (toutes les
    salles, sauf réglage à la main), et sur les escaliers et balcons étroits au-dessus la taille du haut du sol.
    Ses pas vers le fond sont d'autant plus courts à l'écran qu'il est loin (`SallePeinte.compression`), comme
    sur un vrai sol vu en perspective : il ne rétrécit plus de moitié toutes les secondes.
  - **Salles orientées comme la mini-carte** (`PlanSalles.attribuer`, une fois par étage, enregistrée
    dans chaque salle du plan sous `"salle_peinte"`). Orientation **fixe** depuis le 2026-10-18 : le haut
    de l'image est toujours le haut de la mini-carte. Aller vers le fond de l'image = monter sur la
    carte ; reculer (bas de l'image) = descendre ; la porte de gauche = la salle de gauche ; la porte de
    droite = la salle de droite. Une image peut être affichée **en miroir** (gauche et droite échangées :
    image, sol, obstacles, premier plan, sorties ; aussi en combat). Pour chaque salle du plan, toutes
    les images × miroir sont essayées, et l'on garde celle dont **chaque porte mène à la salle qui est
    dans sa direction sur la carte**. Critères dans l'ordre : aucun passage sans porte, le moins de
    portes visibles sans salle derrière, puis la salle 1 pour le départ et la salle 2 pour le boss
    (tirage stable ensuite, miroir compris).
    **Chaque apparence une seule fois par étage** (2026-10-30, demande de l'utilisateur) : les 98 apparences
    (49 images × miroir) sont réparties sur tout l'étage d'un coup (affectation au meilleur total, méthode
    hongroise `PlanSalles._affectation`), sans perte de qualité mesurable (`test_cartographie_salles`).
    **Prisons et niveau des cryptes (2026-11-03)** : remplacent le quartier des prisons et le quartier des cryptes
    décrits ci-dessous (voir la section « Prisons et niveau des cryptes »).
    **Sorties potentielles (2026-11-03)** : voir « Éditeur de zones » (touche O) ; une seule des sorties potentielles
    d'un côté est ouverte s'il faut une salle de ce côté, les autres deviennent des murs invisibles, sans malus.
    *Ancien* **quartier des prisons** (2026-10-30) : les images « prison » ne vont que dans le quart de l'étage le plus loin
    du boss par le chemin (`PlanSalles.quartier_prisons`, `PART_QUARTIER_PRISONS` = 0,25 ; bonus 25 dans le
    quartier, malus 60 ailleurs) ; le cachot est pris parmi elles.
    *Ancien* **quartier des cryptes** (2026-11-02, demande de l'utilisateur) : les 14 images « crypte » servent **toutes, une
    fois chacune, sans miroir** (choix de l'utilisateur), sur chaque étage, dans **un seul groupe de salles reliées
    entre elles** (`PlanSalles.quartier_cryptes` : 14 salles, hors départ, boss, blocs et quartier des prisons ; le groupe
    prend surtout des salles qui ont une voisine à gauche ou à droite, car les cryptes ont des sorties de côté et ces
    images manquent ailleurs ; un des 4 meilleurs groupes). Aucune crypte ailleurs. Une nouvelle image `crypteN`
    agrandit le quartier d'elle-même. Vaut pour les nouvelles parties (les étages déjà créés gardent leurs images).
    **Conséquence mesurée** (100 étages) : il manque d'images à sorties de côté ailleurs, d'où **~3,6 passages sans
    porte peinte par étage** (flèche de secours ; 0 avant) et ~1,4 prison hors de son quartier par étage. Avec les
    miroirs (quartier de 28 salles), tout était parfait ; l'utilisateur a préféré 14 salles. De nouvelles images avec
    des portes à gauche et à droite résoudront le manque. Forcer les prisons dans leur quartier (pénalité 2000) coûte
    1,3 passage sans porte de plus par étage : pénalité laissée à 60.
    **Le bas de l'image peut toujours être fermé** : il est hors de l'image (derrière le spectateur).
    Sans salle en dessous, la sortie du bas devient un mur invisible (`SallePeinte.murer`) : le héros
    s'arrête, sans message. Une porte **visible** sans salle derrière est condamnée (message, le héros
    recule).
    Sorties de chaque image (dans l'ordre du .json) : salle 1, salle 2 et porte 1 (devant, bas) ; porte 2
    (devant, bas, gauche, gauche) ; porte 3 (droite, devant, bas, gauche) ; porte 4 (devant, bas,
    devant) ; porte 5 (devant, gauche, bas) ; porte 6 (devant, gauche, bas, gauche) ; cul-de-sac 1 à 7
    (bas) ; et leurs miroirs. **Deux portes du même côté** (porte 2, porte 4, porte 6) mènent à la même
    salle voisine. **Arrivée quand deux ouvertures mènent à la même salle** (2026-10-20,
    `PlanSalles.sortie_vers`) : devant celle par laquelle le héros était sorti vers cette salle
    (`"sortie_prise"` de la salle du plan, enregistrée), sinon une vraie porte plutôt qu'un passage
    (`types_sorties` du .json, tiré de l'inventaire `portes.json` par `importer_salles.py` : salle porte 6,
    porte de gauche plutôt que passage de gauche). Point d'arrivée devant une porte : `arrivee_porte` (première sortie) ou
    `arrivees[nom de la sortie]` du .json (retournés en miroir), sinon un point libre devant la sortie.
  - **Objets à fouiller** (2026-10-20, idée 1 de `IDEES_GAMEPLAY.md`, règles validées par l'utilisateur) :
    des **squelettes** (4 variantes d'image, `images/objets_salles/`, détourés par
    `outils/importer_objets.py` depuis `C:\ia image\asset pour salle`). Les coffres et les étagères ont été
    retirés le même jour à la demande de l'utilisateur (ils juraient avec le décor) ; ceux d'une ancienne
    sauvegarde disparaissent à l'entrée dans la salle. Chaque image de salle a des emplacements prévus
    (`donnees/objets_salles.json`, clé « emplacements » : sol contre un mur ou un pilier ; 30 au total). À sa
    première visite, chaque salle du plan tire **0 à 2 squelettes** (30 / 45 / 25 %, valeurs choisies par
    Claude) parmi ses emplacements (`Fouille.objets_salle`, enregistré dans la salle : clés « objets » et
    « objets_image »). Taille selon la perspective (`SallePeinte.TAILLES` : 0,5 × la hauteur du héros), triés
    avec le héros, ombre au sol, emprise qui arrête le héros, teinte assombrie, retournés au hasard, miroir géré.
    **Fouiller** : à portée d'un squelette (`PORTEE_FOUILLE` = 0,55 hauteur du héros), « Fouiller (E) »
    s'affiche au-dessus ; touche **E** (bouton X de la manette). Une seule fois (il s'assombrit ensuite).
    Résultats (`Fouille.RESULTATS`) : 50 % rien, 35 % or (10 à 30 × l'étage, montant choisi par Claude),
    15 % équipement qu'il portait (rang = l'étage, 6 au plus). Compteur « Objets fouillés » dans le bilan.
  - **Portes qui s'ouvrent** (2026-10-20) : 8 portes ont leur animation d'ouverture (salle porte 1 :
    grande porte ; porte 2 : porte du fond, porte de gauche ; porte 3 : couloir du fond ; porte 4 : porte
    du mur ; porte 5 : grande porte, porte de gauche). Une porte fermée s'ouvre **seulement quand le
    joueur marche vers elle pour la franchir** (`SallePeinte._pousser_porte` : en marchant vers la porte,
    la zone de sa sortie est à moins de `PORTEE_POUSSEE` = 0,15 hauteur du héros devant ses pieds) : rester
    près d'elle, passer à côté ou arriver par une porte voisine ne l'ouvre pas. Ses battants s'ouvrent (97 images posées sur la vidéo de la salle, `VITESSE_PORTES` = × 1,5 → 2,7 s) ;
    tant qu'elle n'est pas ouverte, sa sortie l'arrête comme un mur. La porte par laquelle on arrive est
    déjà ouverte ; les portes ouvertes le restent (retenues dans `"portes_ouvertes"` de la salle du
    plan, donc enregistrées). Une porte condamnée ne s'ouvre pas (message « Cette porte est
    condamnée. », comme avant). Images chargées en arrière-plan à l'entrée dans la salle, libérées une
    fois la porte ouverte (seule la dernière reste affichée). Données : `portes_animees` du .json
    (cadre en pixels de l'image fixe, sortie, images), écrites par `outils/importer_salles.py`
    (`PORTES_ANIMEES`) depuis `C:\ia image\Salle de donjon\salle porte N\portes_animees\`. Les
    autres portes (salle porte 6, porte de droite de la salle porte 3...) n'ont pas encore
    d'animation : elles restent sans ouverture.
  - **Répertoire des salles par direction de la carte** (contrôle : `tests/test_cartographie_salles.gd`,
    12 donjons × 5 étages, environ 3 050 salles depuis les grands étages du 2026-10-27 ; aussi dans `C:\ia image\Salle de donjon\portes\portes.json`,
    clé `directions_carte`). Le test vérifie aussi que chaque porte mène à la salle qui est dans sa
    direction sur la carte (0 erreur).

    | Passages sur la carte | Part des salles | Images exactes (haut de l'image = haut de la carte) |
    |---|---|---|
    | haut | 4 % | salle 1, salle 2, porte 1, porte 4 (bas fermé), et miroirs |
    | bas | 4 % | cul-de-sac 1 à 7, et miroirs |
    | haut + bas | 14 % | salle 1, salle 2, porte 1, porte 4, et miroirs |
    | haut + gauche | 7 % | porte 2, porte 5, porte 6 (bas fermé) |
    | haut + droite | 7 % | miroirs de porte 2, porte 5, porte 6 (bas fermé) |
    | haut + gauche + bas | 4 % | **grandes salles 1 à 10** (passage de droite muré), et miroirs |
    | haut + droite + bas | 4 % | **grandes salles** (passage de gauche muré), et miroirs |
    | haut + gauche + droite | 5 % | **grandes salles** (bas fermé), et miroirs |
    | haut + gauche + droite + bas | 9 % | **grandes salles**, et miroirs |
    | gauche, droite, gauche + bas, droite + bas | 23 % | **aucune** (virages à venir) : porte 2, 5 ou 6, porte du fond condamnée |
    | gauche + droite | 15 % | **aucune** : porte 3, porte du fond condamnée |
    | gauche + droite + bas | 4 % | **aucune** : grande salle, sortie du fond condamnée |

    (Parts mesurées sur les grands étages du 2026-10-27. Avant, les carrefours prenaient porte 2, 5, 6 ou 3.)

    Images à générer pour que tout soit exact : **virage** (porte sur un côté, pas de porte au fond ; le
    miroir donne l'autre côté ; avec ou sans retour par le bas, c'est la même image) ; **salle à deux
    portes de côté** (une porte à gauche, une à droite, pas de porte au fond).
    **Une porte ne compte que si on la voit bien** : la porte de gauche de la salle porte 1, cachée dans
    l'ombre derrière le pilier, n'est pas une sortie du jeu (`SORTIES_CACHEES` de
    `outils/importer_salles.py`). Le test de cartographie ne voit que les sorties, pas l'image :
    `tests/voir_directions.gd` capture une salle par combinaison avec la mini-carte (captures 58) et
    fait de vrais passages vers le haut, le bas, la gauche et la droite.
    Si aucune image n'avait assez de portes, le passage restant garderait une **flèche** cliquable
    (n'arrive pas : la salle porte 3 a des portes des 4 côtés).
  - **Grandes salles = carrefours** (2026-10-27, images de l'utilisateur `C:\ia image\Salle de donjon\grande
    salle`, décisions de l'utilisateur : carrefours, sorties « arches + bords », image agrandie par IA). 10 grands
    halls (`grande1` à `grande10`, triés par nom de fichier) à 4 sorties : **au fond** (arche, escalier, couloir ou
    porte de l'image), **passage de gauche** et **passage de droite** (bords du sol, type « bord » : sans salle
    derrière, ils deviennent un mur invisible sans message, comme le bas de l'image ; pas de malus au choix de
    l'image), **retour** (bas). `PlanSalles` les réserve aux salles à 3 ou 4 passages (`BONUS_CARREFOUR` = 20 ;
    `PENALITE_GRANDE_HORS_CARREFOUR` = 40 ailleurs) : tout carrefour reçoit une grande salle, miroir compris.
    Zones (sol, obstacles, piliers, sorties, perspective) relevées à la main par Claude sur une grille, dans
    `ZONES` de `outils/importer_grandes_salles.py` (planche de contrôle `C:\IA\pont-blender\grandes_salles\planche_zones.png`).
    Image fixe, sans vidéo ni portes animées ; ce qu'on voit est `fond_hd.png` (Swin2SR × 4 puis 1152 × 768 ;
    clé `fond_hd` du .json, lue par `SallePeinte.charger`) ; les zones restent en pixels du fond 768 × 512. Pas
    encore d'emplacements d'objets à fouiller (squelettes) dans ces salles. Nouvelle grande salle : déposer l'image
    dans le dossier, ajouter son entrée à `ZONES`, `python outils/importer_grandes_salles.py`.
  - **Sol détouré automatiquement** (2026-10-27, demande de l'utilisateur : les zones tracées à la main ne
    correspondaient pas à l'image, on ne comprenait pas où l'on pouvait aller). `outils/detourer_sols.py` calcule
    pour chaque salle (les 25) la zone de marche et les obstacles : profondeur de l'image (Depth Anything V2), surface
    du sol ajustée sur le bas de l'image (un sol plat suit une loi simple en profondeur ; tout ce qui se dresse de
    plus de 5 pixels au-dessus n'est pas du sol), puis découpage de l'image en morceaux par SAM (dalles, tapis,
    piliers, marches) : chaque morceau est du sol si la majorité de ses pixels suit le sol. Trous dans le sol bouchés
    sauf s'ils se dressent vraiment (bases de piliers, braseros) ; chaque sortie est reliée au sol (passage tracé si
    besoin, par exemple l'escalier de la salle 2). Résultat dans `outils/detourage/<id>.json`, appliqué aux
    `donnees/salles_peintes/<id>.json` et relu par `importer_salles.py` et `importer_grandes_salles.py` (une
    réimportation ne l'écrase pas). Anciennes zones gardées dans `outils/detourage/ancien/`. Contrôle :
    `C:\IA\pont-blender\detourage_salles\planche.png` et `controle\<id>.png` (sol vert, obstacles rouges,
    sorties jaunes). Réglages par salle (`REGLAGES`) si une salle pose problème. Les points d'arrivée relevés à la
    main qui tombent à côté du nouveau sol sont ramenés au point de sol le plus proche (`SallePeinte.sur_le_sol`) ;
    13 emplacements de squelettes ont été ramenés sur le sol dans `donnees/objets_salles.json`.
  - **Éditeur de zones** (2026-10-27, pour que l'utilisateur trace lui-même les zones) : `editeur_zones.bat`
    → `scenes/outils/editeur_zones.tscn` (script `scripts/outils/editeur_zones.gd`), dans le moteur du jeu (même
    salle, même héros, mêmes collisions). Couches : **1** sol où l'on marche (vert), **2** obstacles (rouge),
    **3** premier plan qui passe devant le héros (bleu), **4** sorties (jaune), **5 prisonniers** (violet,
    2026-11-01 : **zones de dialogue** — le héros qui entre dans une zone peut parler au prisonnier peint dans
    l'image ; clé « prisonniers » du .json de la salle), **6 cachettes** (turquoise, 2026-11-01 : zones où le héros
    n'est ni vu ni entendu ; clé « cachettes »). **Sorties** (2026-11-01) : glisser l'intérieur les déplace
    d'un bloc, clic droit dedans les supprime, tracer une forme en crée une (direction devinée d'après sa place),
    **D** sur une sortie change sa direction ; chacune est étiquetée (« 1 : fond »...). **O** sur une sortie la rend
    **potentielle** (orange, « (potentielle) ») ou ordinaire (2026-11-03, demande de l'utilisateur) : on peut tracer
    plusieurs sorties possibles à gauche, à droite ou au fond ; à la génération de l'étage, **une seule** d'un même côté
    est ouverte s'il faut une salle de ce côté (tirage stable), les autres et toutes s'il n'en faut pas deviennent des
    murs invisibles, sans malus (`PlanSalles._evaluer`, clé « sorties_potentielles » du .json) ; une sortie ordinaire
    du même côté passe avant. Une même image sert ainsi à bien plus de formes de salles. Un point d'arrivée resté à
    plus de 120 px d'une sortie déplacée n'est plus utilisé : le héros arrive devant la sortie
    (`SallePeinte.ECART_ARRIVEE_MAX`, 2026-11-03 ; ≈ 40 arrivées de cryptes, grandes salles et prisons étaient restées
    à l'ancienne place). **Changer de salle sans
    quitter** : boutons ◀ ▶ et liste en haut à droite (la salle quittée est enregistrée si elle a été modifiée).
    Une salle dont le nombre de sorties change est réattribuée dans les parties en cours (`PlanSalles.attribuer`).
    **Menus déroulants** (refonte du 2026-11-04, demande de l'utilisateur) : barre en haut avec **Fichier**
    (enregistrer, salle précédente / suivante, recharger), **Édition** (annuler, éditer / marcher, héros au départ),
    **Couche** (toutes les couches de zones, Butin, Ennemis permis ; la couche active est cochée et écrite dans le
    titre du menu), **Affichage** (vue entière, zones en marchant, héros visible, aide), **Données** (dialogues) ; à
    droite ◀ liste des salles ▶ et le bouton Édition / Marche. Le panneau de droite change selon la couche (Butin,
    Ennemis). Les raccourcis clavier restent (ils sont écrits dans les menus).
    | Commande | Effet |
    |---|---|
    | Tab ou bouton Édition / Marche | passer de l'édition à la marche (essayer la salle avec le héros, sorties murées) |
    | Maj (en marchant) | courir / marcher (bascule, comme dans le jeu ; 2026-11-04) |
    | E ou menu Couche › Ennemis permis | **couche Ennemis** (2026-11-04) : une case par sorte (gobelin combattant, lancier, archer, défenseur, sorcier, féticheur, chaman, loup, squelette, geôlier, Chevalier de la mort), cochée = permis dans la salle ; « Tout permettre » / « Tout interdire ». Un ennemi décoché n'y est **jamais posé**, n'y **entre pas** (ronde, poursuite, héros suivi d'une salle à l'autre) ; un groupe y est interdit si un de ses membres l'est (`Aventure.interdite_a`, `ecarter_des_salles_interdites`). Clé « ennemis_interdits » du .json |
    | 1 à 4 | choisir la couche |
    | 5 | couche des prisonniers (zones de dialogue, tracées comme le sol) |
    | 6 | couche des cachettes (zones où le héros est invisible) |
    | 8 ou onglet « Feux » | **onglet Feux** (2026-11-03) : des **zones** tracées au sol près des torches, comme les autres zones (clic : point ; Entrée ou 1er point : fermer ; glisser un point ou l'intérieur ; Maj+clic sur un bord : nouveau point ; clic droit : retirer). Dans le jeu, le héros dans une zone voit « Torche : allumer du bois (K) » (pas de cuisson à la torche). Clé « feux » du .json (polygones ; un ancien point devient une petite zone) |
    | 9 ou onglet « Eau » | **onglet Eau** (2026-11-04) : des **zones** tracées au sol au bord des points d'eau (puits, fontaine, bassin), mêmes gestes que l'onglet Feux. Dans le jeu, le héros dans une zone voit « Point d'eau : remplir le seau (K) » (« Point d'eau » sans seau). Clé « eaux » du .json (polygones ; un ancien point devient une petite zone) |
    | C / F (menu Couche) | **couches Coffres et Fouilles** (2026-11-11) : clic = poser un coffre / un point de fouille, clic dessus = le choisir, glisser = le déplacer, clic droit = le retirer ; à droite : action du point de fouille (Fouiller ou Ouvrir), **contenu** (liste ; Ajouter un objet / Retirer l'objet), puis les réglages de l'objet choisi, comme pour le butin. Clés « coffres » et « fouilles » du .json |
    | 7 ou onglet « Butin » | **onglet Butin** (2026-11-03) : clic = poser un butin, clic dessus = le choisir, glisser = le déplacer, clic droit = le retirer ; le **module** à droite règle le butin choisi (et les suivants) : type (or, potion, arme, équipement, objet divers, nourriture, ingrédient), objet précis du catalogue ou au hasard, sorte de potion, armure ou bijou, montant d'or (0 = au hasard), nombre, rang (0 = selon l'étage). Clé « butins » du .json |
    | D | sur une sortie : changer sa direction (fond, gauche, droite, retour) |
    | ◀ ▶, liste, Page préc./suiv. | changer de salle (la salle quittée est enregistrée si elle a été modifiée) |
    | R | en marchant : héros remis au départ (un héros posé hors du sol est aussi remis sur le sol) |
    | F1 | replier / afficher l'aide |
    | clic gauche | ajouter un point ; Entrée ou clic sur le premier point : fermer la zone ; Échap : abandonner |
    | glisser un point | le déplacer |
    | Maj + clic sur un bord | ajouter un point sur ce bord (et le glisser) |
    | clic droit | retirer le dernier point tracé, sinon le point visé, sinon la zone sous la souris |
    | molette / clic du milieu / 0 | zoom sur la souris / déplacer la vue / vue entière |
    | H | montrer ou cacher le héros pendant l'édition (caché par défaut, il revient en marchant) |
    | P | poser le héros sous la souris (et le montrer) |
    | Ctrl+Z / Ctrl+S | annuler (100 pas) / enregistrer |
    | Page préc. / Page suiv. | salle précédente / suivante (deux appuis si rien n'est enregistré) |
    | F2 | zones visibles ou non en marchant |
    | F4 ou menu Données › Ennemis | **données des ennemis** (2026-11-04, `scripts/outils/editeur_ennemis.gd`, données `DonneesEnnemis`) : 5 onglets. **Compétences** : façonner une compétence ou un sort (nom, description, coût en mana et en PA, cibles, coups, types de dégâts et, pour chacun, dés, dégâts fixes et % des PV max de la cible, multiplicateur des dégâts, altérations infligées et leur chance, tours en plus), avec un aperçu des dégâts (gobelin → héros de départ, héros → gobelin) et des bulles d'aide ; « Nouvelle (copie) » en crée une à partir de celle choisie ; « D'origine » efface les réglages (et supprime une nouvelle compétence). **Altérations** (refaites le 2026-11-06) : trois vues — **briques primaires** (les 29 effets de base), **altérations composées** (celles du jeu, réglables brique par brique, « Remettre d'origine ») et **altérations personnalisées** — classées par nom ou par type ; **« Créer une altération »** ouvre le créateur (nom, nature, durée, cumul, morceaux : briques avec leurs valeurs, ou altérations existantes avec une puissance en %), « Copier en altération personnalisée », description toujours tirée des briques. **Ennemis** : PV (par 10) et compétences de chaque sorte (« Donner cette compétence », « Retirer », « Façonner »). **IA** : règles jouées dans l'ordre (compétence, chance, jusqu'à 2 conditions, cible), ↑ ↓ ✕, « Ajouter une règle ». **Butin** : objets lâchés à la mort (catégorie, objet du catalogue ou au hasard, nombre, rang, chance). Enregistrer : Ctrl+S ; Fermer (Échap) enregistre aussi. Fichiers `donnees/ennemis.json` et `donnees/competences_editees.json` |
    | F3 ou menu Données › Dialogues | **menu Dialogues** (2026-11-04) : à gauche les personnages (ceux de `donnees/dialogues.json` et, de `donnees/prisonniers.json`, les prisonniers ordinaires, chaque quête et les objets des quêtes), au milieu leurs textes, à droite le texte choisi, modifiable. Dans une liste (bulles d'un commis, répliques d'une étape, lore...) : « Ajouter une ligne » / « Supprimer la ligne ». Les mots entre accolades ({direction}, {pv}...) sont remplacés dans le jeu. Ctrl+S ou « Enregistrer » ; « Fermer » (Échap) enregistre aussi |
    Sorties : on peut seulement déplacer ou ajouter des points (leur nombre et leur ordre servent au plan du
    donjon). Salles avec un masque de premier plan au pixel (portes, salles, culs-de-sac) : la couche bleue ne
    change pas l'affichage, seulement la vue des ennemis (un message le rappelle). **Ctrl+S** écrit
    `donnees/salles_peintes/<id>.json` (les autres données de la salle sont gardées telles quelles) et
    `outils/zones_manuelles/<id>.json` : ce second fichier passe devant le détourage automatique et la maquette 3D
    (`detourer_sols.detourage`, `detourer_sols.appliquer`, `carte3d.appliquer`), donc une réimportation ou un
    nouveau détourage n'écrase plus les zones retouchées à la main.
  - **Zones en ligne de commande** (2026-10-27, pour confier les retouches à Grok Bot) : `outils/zones.py`
    (`voir` : image des zones numérotées + quadrillage chiffré dans `C:\IA\pont-blender\zones\`, zoom possible ;
    `lister`, `ajouter`, `remplacer`, `deplacer`, `retirer`, `couche`, `annuler`, `verifier` = test des collisions
    de la salle). Mêmes fichiers que l'éditeur (données du jeu + `outils/zones_manuelles/`), historique pour
    annuler dans `outils/zones_manuelles/historique/`. Garde-fous : pas de création ni de retrait de sortie, au
    moins 3 points, points dans l'image. Notice à donner à l'assistant : `GROK_ZONES.md`. Ne pas laisser l'éditeur
    ouvert pendant ce temps (un Ctrl+S y réécrirait la salle avec son état à lui).
  - **Détourer « comme à la main »** (2026-11-06, demande de l'utilisateur, `outils/detourer_comme_main.py`) : la
    méthode que l'utilisateur a suivie à la main sur les couloirs aux livres 5 à 27, en outil. (1) **Sol** : un seul
    grand contour simple (10 à 30 points) qui couvre tout le sol visible, pieds des piliers et coins sombres compris,
    sans trous, jusqu'au bas de l'image : le sol détouré automatiquement est rempli rangée par rangée, ses creux
    bouchés (fermeture 61 px), le bas de l'image (y ≥ 450) rempli d'un bord à l'autre, puis le contour simplifié.
    Ressemblance avec les sols tracés par l'utilisateur : 0,82 en moyenne (0,79 sans ces règles), commande `regler`.
    (2) **Sorties** posées sur le passage peint (haut d'un escalier, arche du fond, ouverture de côté) et (3) **sol
    prolongé jusqu'à elles** (marches, allée). (2) et (3) demandent de regarder l'image : on les écrit dans
    `outils/reglages_detourage_main/<salle>.json` (`sorties` : n° → polygone ; `chemins` : le tracé des marches,
    sinon une enveloppe automatique entre la sortie et le sol ; `ajouts_sol`, `retraits_sol`, `sans_chemin`).
    Une salle sans passage peint visible garde ses sorties (comme couloir_livre05). Commandes :
    `python outils/detourer_comme_main.py voir <salle> [réglage.json]` (avant / après dans
    `C:\IA\pont-blender\zones\<salle>_main.png`), `appliquer <salle> [réglage.json]` (mêmes fichiers et même
    historique que `zones.py` : `python outils/zones.py annuler <salle>` revient en arrière), puis
    `python outils/zones.py verifier <salle>`. La sortie « retour » dépasse volontairement sous l'image (y = 517) :
    `appliquer` ne la refuse pas (le garde-fou de `zones.py` la refuse, lui, dans ces salles).
  - **Passage** : marcher dans une sortie → fondu au noir (0,35 s), `donjon.avancer` (combat, coffre,
    piège... comme avant), puis la nouvelle salle, le héros **devant la porte par laquelle il est
    entré** (ou en bas de l'image, de dos, pour une entrée par le bas). **Retour dans une salle déjà quittée**
    (2026-11-02) : le héros réapparaît **là où il avait franchi la sortie** pour en partir (`lieu_sortie`, retenu
    par `menu_navigation._franchir`), juste assez avancé pour ne plus être dans la sortie
    (`SallePeinte.placer_au_retour`).
  - Monter, descendre, charger une partie : on arrive en bas de l'image de la salle.
  - Les images des salles spéciales (coffre, source, bonus, piège, marchand, boss) ne sont plus
    affichées en fond ; les boutons d'action de la salle restent (en bas au centre).
  - **Combat** : le fond est la salle peinte de la salle où il a lieu (la même que dans l'exploration),
    recadrée en 16:9 sur toute la largeur (le haut de l'image est coupé, le sol gardé), animée si son
    décor est déjà prêt. `salle_combat.png` et `image_boss.png` ne servent plus qu'en secours (pas de
    salle peinte attribuée).
  - Sorties « bas » ajoutées par l'import aux salles 1, salle 2 et porte 1 (qui n'en avaient pas).

- **Mini-carte plus petite** (`menu_navigation.gd`, `RECT_CARTE` = 210×165 au lieu de
  300×236). `Carte.dessiner_mini_carte` met l'échelle des salles à la taille de la zone
  (24 px par case et salles de 16 px pour 300 px de large).
- **Boutons de droite seulement quand ils servent** (`menu_navigation.actions_visibles`,
  empilés sous la mini-carte) :
  - **Monter** : uniquement dans la salle du boss (`donjon.est_salle_boss`).
  - **Descendre** : uniquement dans la salle de départ (première salle) d'un étage,
    hors premier étage (`donjon.peut_descendre`, `donjon.est_salle_depart` : clé
    `"depart"` de la salle, ou nom `salle_debut` pour les étages d'anciennes sauvegardes).
    On arrive dans la salle du boss de l'étage inférieur.
  - **Se reposer** : uniquement dans une salle qui contient un lit
    (`donjon.peut_se_reposer` : clé `"lit": true` de la salle). **Aucun lit n'est encore
    placé dans le donjon** : le bouton n'apparaît donc jamais pour l'instant. Pour
    ajouter les lits, il suffira de mettre `"lit": true` sur les salles choisies dans
    `Donjon.generer_etage`.
  - Les fonctions de la logique (`monter_etage`, `descendre_etage`, `se_reposer`)
    appliquent les mêmes conditions et ne font rien sinon.
- **Dégâts aux dés** (refonte du combat, `Formules`) : chaque type de dégâts d'une
  compétence ou d'un sort lance ses dés (`DES_TYPES`), les mêmes pour tous, quel que soit
  le palier du sort :

  | Type | Dés | Caractéristique (+2 par point depuis le 2026-10-29 ; +1 tous les 2 points avant) |
  |---|---|---|
  | tranchant / perforant / contondant | 2d6 / 1d12 / 1d10 + 1d2 | force |
  | feu / froid / foudre (élémentaires) | 2d6 / 3d4 / 1d12 | sagesse |
  | arcane / chaos / ombre (magiques) | 2d6 / 3d4 / 2d6 | intelligence |
  | lumière (soin) | 3d6 | la plus forte des deux |
  | poison | 1d2 | aucune |

  - **Dés propres à chaque compétence** (revue des dégâts de l'utilisateur, 2026-11-01 ; `Formules.DES_HEROS`,
    `DES_ENNEMIS`) : ils remplacent les dés du type ci-dessus, sans malus des coups multiples ni palier plus bas.
    Le dé bonus d'une arme s'ajoute toujours aux attaques de l'arme. Les dés d'un coup multiple sont ceux d'un coup.

    | Héros | Dés | Ennemis | Dés |
    |---|---|---|---|
    | Coup d'épée, Coup de marteau, Coup de lance | 6d2 | Tir à l'arc ; Coup d'épée, Coup de lance (gobelins) ; morsure du loup, épée rouillée du squelette | 4d2 |
    | Frénésie (2 coups) ; Coup de poing (sans étourdissement) | 4d2 | Tir précis, Tir empoisonné, Coup de gourdin, Perforation | 3d2 |
    | Fracasser, Boule de feu, Givre, Trait arcanique, Murmure des ombres | 8d2 | Boule de feu, Grand coup de gourdin, Projectile de l'ombre, Enflammer, Trait de l'ombre | 5d2 |
    | Balayage (chaque cible) | 3d2 | Rafale de lance (3 coups), Caresse des ombres, Silence, Coup de bâton | 2d2 |
    | Éclair | 6d3 | Soin mineur | 7d2 + 15 % des PV max de la cible (`PV_CIBLE_ENNEMIS`) |
    | Souffle du chaos (chaos + feu) ; Enchaînement (2 coups, sans étourdissement) | 4d2 + 4d2 ; 3d2 | Botte secrète | 3d2 |
    | Soin | 20d2 | | |

    Coup de poing et Enchaînement : leurs options d'amélioration « étourdissement » sont devenues « trauma »
    (validé par l'utilisateur, pour garder trois choix par niveau). Gobelin combattant : **Cri de guerre** quand il a
    au moins un allié vivant et que personne n'est déjà en rage (validé par l'utilisateur : pas de cri tant que la
    rage dure) ; sinon **Botte secrète une fois sur trois** (validé par l'utilisateur, comme le lancier), Coup d'épée
    le reste du temps.
    **Tempête de feu est retirée** des sorts du héros. Murmure des ombres s'appelle **Trait de l'ombre**.
    Compétences retirées des gobelins : Soin et Soin majeur (chaman), Soin (féticheur), Éclair, Enflammer et
    Blizzard (sorcier). Élites : dégâts × 1,4 ; boss : × 1,6 (× 0,8 avant).
  - **Ennemis : chaque dé un palier plus bas** (2026-10-20, `Formules.PALIERS_DES` : 1d2, 1d4, 1d6,
    1d10, 1d12 ; `des_type`) : 1d12 → 1d10, 1d10 → 1d6, 1d8 → 1d6, 1d6 → 1d4, 1d4 → 1d2 ; 1d2 reste 1d2.
    Un gobelin fait donc 2d4 tranchants, 1d10 perforants, 1d6 + 1d2 contondants, 2d4 de feu, 3d2 de
    froid, 1d10 de foudre ; ses coups multiples 1d4 − 2. Ses soins (lumière, 3d6) ne sont pas réduits.
    Ces trois points (1d2 inchangé, 1d8 → 1d6, soins non réduits) sont validés par l'utilisateur.

  - `Formules.base_degats` : `(dés + caractéristique × 2 arrondi en dessous + dégâts plats
    du lanceur pour ce type, + dégâts physiques pour les types physiques) × pourcentages`
    (physique ou magique, puis celui du type ; poison : seulement le sien). Les
    pourcentages sont les « modificateurs » pour l'instant (à revoir).
  - Plus de dégâts de base (`degats_base`), de puissance magique, de dégâts propres
    des compétences ni de leur multiplicateur (`multiplicateur_degats`,
    `facteurs_types`, `soin_pourcentage_pv` ne sont plus lus par le combat). Les
    **améliorations de compétences ne changeaient donc plus les dégâts** (supprimées le
    2026-11-03, à reforger). Exception : l'ancienne option « +x % de dégâts d'un élément »
    (genre `second`, `pourcentage_types` de la compétence, `Formules.pourcentage_competence`)
    multiplie les dégâts de cet élément, **seulement si la compétence en inflige déjà** ; elle
    n'ajoute plus de type de dégâts (avant le 2026-10-20, un seul point ajoutait les dés
    complets de l'élément et doublait les dégâts).
  - Sorts à plusieurs types (Apocalypse...) : chaque type lance ses dés (à revoir).
  - Les armes ne donnent pas de dés en propre : une lance fait des coups perforants, dont
    les dés sont ceux du type (`DES_ARMES` : type d'arme -> type de dégâts, pour l'affichage
    « Dégâts 1d12 perforants » et le dé bonus). Depuis le 2026-10-30, une arme a une seule famille : normale
    (physique), magique ou élémentaire — voir « Objets ».
  - **Dé bonus des armes** (rare) : `GenerationObjets.CHANCES_DE_BONUS` (6 % au rang 1 à
    12 % au rang 6) ; 1d2, 1d4, 1d6, 1d8, 1d10, 1d12 du rang 1 au rang 6
    (`FACES_DE_BONUS`). Depuis le 2026-10-30 : arme physique → dé de son propre type (ajouté aux dés des
    coups de ce type, `des_type`) ; magique → arcane, ombre ou chaos ; élémentaire → feu, froid ou foudre (sur tout
    coup qui fait le type de l'arme, un coup de plus de cet élément, `de_bonus_autre_type`). Attribut
    `de_bonus` = `{"faces", "type"}`.
    **Seules les attaques de l'arme en profitent** (`Formules.ATTAQUES_ARMES`,
    `est_attaque_arme`) : Coup d'épée et Frénésie (épée), Coup de lance et Balayage (lance),
    Coup de marteau et Fracasser (marteau). Les sorts et les autres compétences gardent leurs
    propres dés, même s'ils font le type de l'arme (Marteau de givre avec un marteau).
  - **Brûlure** : 1d2 de feu par tour et par cumul (`Alterations._dot_brulure`). Les
    autres effets sur la durée (poison, saignement, gel...) n'ont pas encore été revus.
- **Défense** (règles de l'utilisateur, 2026-10-30 ; `Degats`). Trois grands types de dégâts : **physique**
  (tranchant, perforant, contondant), **magique** (arcane, ombre, chaos), **élémentaire** (feu, froid, foudre).
  Deux mécanismes distincts :
  1. **Pourcentages, d'abord** : vulnérabilités (`vulnerabilite_<type ou groupe>`, 0,40 = +40 % de dégâts reçus)
     et résistances en pourcentage (`resistance_pct_<type ou groupe>`, 75 % au plus). Elles s'additionnent
     (`Degats.multiplicateur` = 1 + vulnérabilités − résistances %) et ne touchent pas l'armure. Exemples :
     Protection −40 % physiques, Électrocution +20 % foudre, faiblesse du loup au feu +40 %.
  2. **Blocage en points, ensuite** : **2 points = 1 dégât bloqué** par coup. Défense générale (armure contre le
     physique, résistance magique, résistance élémentaire) **ou** résistance spécifique du type
     (`resistance_<type>`) : **pas de cumul**, la meilleure compte (3 d'armure + 1 de résistance tranchant = −1).
     La pénétration (d'armure contre le physique, de résistance sinon) retire ses points aux deux.
  Poison, saignement, brut et lumière ne sont ni bloqués ni modifiés (**résistance au poison supprimée**).
  Validé par l'utilisateur : ordre « pourcentages puis blocage » (« jets de dés + 40 % »), addition des
  pourcentages entre eux, plafond de 75 % gardé pour les résistances en %.
  Altérations passées en pourcentages (mêmes chiffres qu'avant) : Pétrification −20 % physiques, Électrocution
  +20 % foudre, Corruption +10 % à tout, Usure +8 % physiques par cumul, Usure magique +6 % magiques et
  élémentaires par cumul, Inflammabilité / Morsure du givre / Conductivité +25 %, Protection −40 % physiques,
  Barrière −30 % magiques, Bénédiction −10 % magiques. Armure brisée et Résistances brisées (−40 % de la défense
  en points) inchangées. Salles bonus : +4 d'armure, +4 de résistance magique, +4 de pénétration d'armure ou de
  résistance (10, 5, 15 et 20 avant ; proposé par Claude, validé par l'utilisateur).
- **Prisons et niveau des cryptes** (2026-11-03, demande de l'utilisateur) :
  - **4 prisons aux 4 coins de l'étage** (`GenerateurEtage._poser_prisons`) : chacune = **2 grandes salles de prison**
    (les 8 images « prison » du dossier `C:\ia image\Salle de donjon\prison\grande salle`, chacune une fois par étage,
    seulement là) puis un **couloir de prison** (4 images `couloir_prison1` à `4`, importées par
    `outils/importer_couloirs_prison.py`, sol détouré automatiquement, zones à affiner dans l'éditeur). Le couloir est
    au-dessus de la 2e grande salle sur la carte (on y entre par le bas de son image) ; son **fond mène aux cryptes**.
    L'étage pousse vers le haut depuis le départ : ses coins sont souvent loin de toute salle ; si besoin un **chemin
    d'accès** de salles ordinaires (au plus 12, `ACCES_PRISON_MAX`) part de la salle la plus proche et mène la prison
    à 4 cases au plus de son coin (mesuré sur 20 étages). Salles : clés « prison » (coin 0 à 3), « prison_salle »
    (« grande_a », « grande_b », « couloir »), « coin » ; « acces_prison » pour le chemin d'accès. Les 12 salles des
    prisons sont prises sur `TAILLE_ETAGE` (80) ; avec les chemins d'accès, un étage fait 79 à 99 salles (moyenne
    89 sur 30 étages), avec 3,9 boucles en moyenne (4 avant).
    **prison6** (doublon de prison3) et **prison8** (absente du dossier) sont retirées du jeu : leurs .json sont dans
    `donnees/salles_retirees/` (remettre un .json dans `donnees/salles_peintes` pour la remettre en jeu).
  - **Niveau des cryptes** (`Donjon.NIVEAU_CRYPTES` = 101, un **niveau unique** dans son monde à part :
    `Donjon.est_niveau_unique`, numéros au-delà de 100, pas de départ, de boss ni de cachot) : **14 salles** d'un seul
    tenant dans un cadre de 5 × 4 cases (`GenerateurEtage.generer_cryptes`), les 14 images « crypte » une fois chacune ;
    30 plans essayés, on garde celui que les images habillent le mieux (mesuré : aucun passage sans porte peinte).
    **4 entrées**, une par coin, chacune reliée au couloir de la prison du même coin : une sortie de l'entrée (côté
    extérieur, sans salle) ramène au couloir. Ennemis : la zone « crypte » (squelettes, une seule élite : le
    féticheur), en nombre comme au premier étage ; ni chevalier, ni geôlier, ni personnages, ni objets pour l'instant.
    Les ennemis ne suivent pas le héros d'un niveau à l'autre. Les cryptes ne sont plus sur l'étage.
  - **Passage d'un niveau à l'autre** : clé « passage_niveau » de la salle ({niveau, salle, direction}) ; pendant
    l'habillage, il compte comme une salle voisine dans sa direction (une sortie de l'image y mène), puis cette sortie
    est notée « passage » dans « salle_peinte » (`PlanSalles.PASSAGE`). Dans l'exploration, entrer dans cette sortie
    fait changer de niveau (`menu_navigation._changer_de_niveau`) : le héros arrive devant le passage de l'autre côté.
  - Plus de place pour les autres salles : sans les cryptes ni les prisons, l'étage a plus de salles que d'apparences
    (image × miroir) libres ; chaque apparence peut alors resservir (`PlanSalles.attribuer_salles`).
  - Tests : `test_prisons_cryptes.gd` (prisons, cryptes, sorties potentielles), `test_passage_cryptes.gd` (passage
    dans l'écran d'exploration, aller et retour pour les 4 prisons), `test_chevalier_niveaux.gd` (le chevalier sort des
    cryptes et y revient). Outil : `tests/sonde_plan_prisons.gd` écrit les
    plans de 4 donjons dans `user://sonde_plans.json`.
- **Caractéristiques** (règles de l'utilisateur, 2026-10-29 ; `scripts/logique/caracteristiques.gd`, les mêmes pour
  le héros et les ennemis) :

  | Caractéristique | Effet |
  |---|---|
  | Endurance | **+5 PV max et +5 PV régénérés par minute tous les 2 points** (2026-12-30 ; +2 depuis le 2026-11-03 ; +10 PV et +2 PV/min par point avant) |
  | Force | **+1d2 tous les 2 points** de dégâts physiques (tranchant, perforant, contondant ; 1d2 par point le 2026-11-02 au matin, +2 fixes avant) |
  | Dextérité | par point : +2 % de critique **physique seulement**, +1 % de toucher, +1 % d'esquive |
  | Intelligence | **+1d2 tous les 2 points** de dégâts d'arcane, d'ombre et de chaos ; +1 % de critique magique par point |
  | Sagesse | **+1d2 tous les 2 points** de dégâts de feu, de froid et de foudre ; +1 % de critique élémentaire par point (nouveau) |
  | Mana (nouvelle, clé `caracteristique_mana`) | **+5 mana max et +1 mana régénéré par minute tous les 2 points** (2026-12-30 ; +2 depuis le 2026-11-03 ; +5 et +2 par point le 2026-11-02, +10 mana par point avant) |

  Endurance et Mana comptent par tranche de 2 points comme les dés (1 point = rien, 2-3 = une tranche, 4-5 = deux ;
  `Caracteristiques.POINTS_PAR_PALIER`, `PAR_PALIER`, `paliers`) ; une altération qui change l'une d'elles donne
  les tranches gagnées ou perdues. Talent « +x PV par point d'endurance » : désormais par tranche de 2 points.
  Les 1d2 (un par paire de points : 1 point = rien, 2-3 = 1d2, 4-5 = 2d2 ; `Caracteristiques.POINTS_PAR_DE`,
  règle de l'utilisateur du 2026-11-02) sont lancés avec les dés de la compétence, à chaque coup (`Formules.des_caracteristique`,
  `Formules.valeur_jet`), puis passent par les pourcentages comme eux.
  Lumière (soins) : la plus forte entre intelligence et sagesse, pour les dégâts comme pour le critique. Poison :
  aucune caractéristique, **jamais de critique**. Critique magique et élémentaire : même multiplicateur
  (`degats_critique_magiques`). Les caractéristiques ne donnent plus ni armure, ni résistances, ni dégâts critiques,
  ni puissance magique.
- **Régénération** : en **minutes réelles pendant l'exploration** seulement (`Personnage.regenerer`, appelée par
  l'écran de navigation, en pause pendant les combats et les menus). Plus de régénération en fin de combat. Base du
  héros gardée : 5 PV et 2 mana par minute.
- **PV et mana** : héros **toutes caractéristiques à 0** : 70 PV de base (`Personnage.PV_BASE_HEROS`) et 10 mana de
  base, toucher 85 %, esquive 5 %, critique 5 % (magique et élémentaire 2,5 %), parade 2 % (valeurs de base gardées
  par l'utilisateur). Ennemis : endurance divisée par 5 pour garder leurs PV (`Gobelin.ENDURANCE_PAR_SOUS_CLASSE`,
  `Creatures.SORTES`, écrites « 1 point = 10 PV » et multipliées par 4 à la création depuis le 2026-11-03,
  `Ennemis.ENDURANCE_PAR_POINT_ENNEMI`, de même que le bonus d'endurance des repos : mêmes PV qu'avant),
  **8 à 12 points de Mana** (`Ennemis.MANA_ENNEMIS` ; 2 ou 3 avant le 2026-11-02, doublés quand un point est passé à
  5 mana, validé par l'utilisateur, puis redoublés le 2026-11-03 quand il faut 2 points pour 5 mana : ils gardent
  leurs 20 à 30 mana), le reste à 0, à reforger.
- **Coût des sorts** : au moins 2 mana (2026-11-02, `donnees/sorts.json`). Les compétences physiques (Enchaînement, Fracasser, Frénésie,
  Balayage...) restent à 1 mana (décision de l'utilisateur).
- **Dégâts des ennemis** : en entier depuis le 2026-10-27 (`Ennemis.MULTIPLICATEUR_DEGATS_ENNEMIS` = 1 ; ×0,68 avant).
  Leurs dés restent lancés un cran plus bas que ceux du héros (`Formules.des_reduits`).
- **Caractéristiques des gobelins** (`Gobelin.definir_attribut_gobelin`) : tout part de 0
  (armure, critique et parade compris). **Depuis le 2026-10-29, force, dextérité, intelligence et sagesse restent à
  0** (`POINTS_STAT_*` = [0, 0], à reforger) ; avant : principale 1 à 4, secondaire 1 à 2,
  les autres 1 à 2 (`STATS_PAR_SOUS_CLASSE`) : combattant et lancier
  force / dextérité, archer dextérité / force, défenseur force / sagesse, sorcier et
  féticheur intelligence / sagesse, chaman sagesse / intelligence. Parade 2 à 4 % pour
  combattant, lancier et défenseur, 0 pour les autres (`PARADE_PAR_SOUS_CLASSE`). Le
  critique ne vient que des caractéristiques (+1 % tous les 2 de dextérité, +0,5 % de
  critique magique tous les 2 d'intelligence). Les objets portés s'ajoutent.
- **Objets des gobelins** : les gobelins ne portent aucun équipement (leurs dégâts
  viennent des dés de leurs compétences) et ne lâchent rien à leur mort, sauf l'élite d'un
  groupe (objet généré à ce moment, orienté selon sa classe — `Ennemis.generer_objet_butin`).
- **Coups multiples** (compétences avec `nombre_attaque` > 1 : Rafale de lance, Frénésie,
  Enchaînement, Lacération, Tir rapide, Blizzard, Projectiles arcaniques) : chaque coup
  lance 1d6 au lieu des dés du type, avec −2 dégâts (`Formules.DES_COUP_MULTIPLE`,
  `MALUS_COUP_MULTIPLE`, `valeur_jet`) ; caractéristique, dégâts plats et pourcentages
  s'ajoutent comme d'habitude ; jamais moins de 0.
- **Nombre d'ennemis par rencontre** (`Donjon.ENNEMIS_PAR_ETAGE`, `tirer_nombre_ennemis`) :

  | Étage | 1 ennemi | 2 ennemis | 3 ennemis |
  |---|---|---|---|
  | 1 | 75 % | 25 % | — |
  | 2 | 50 % | 40 % | 10 % |
  | 3 | 25 % | 50 % | 25 % |
  | 4 et suivants | 20 % | 45 % | 35 % |

  Le mini-boss (une rencontre sur cinq au plus) remplace ce tirage : seul ou avec un gobelin.
  Boss et mini-boss ont **1 point d'action** (`Ennemis.BOSS` / `MINI_BOSS`, « pa » ; le boss en avait 2
  avant le 2026-10-20).
- **Objets** (refonte de l'utilisateur, 2026-10-30 ; `GenerationObjets`) : fini les budgets à 50 attributs,
  **chaque objet donne une seule option** (`objet.option`), selon son rang :

  | Option | Rangs 1-2 | 3-4 | 5-6 | Qui peut l'avoir |
  |---|---|---|---|---|
  | Caractéristique de son orientation | +1 | +2 | +3 | armures, bijoux, armes |
  | Défense (armure, rés. magique, rés. élémentaire ; une ou deux) | 2 × rang points | | | casque, plastron, jambières, bottes, ceinture, gants |
  | Dégâts de son orientation (`degats_physique` / `degats_magique` / `degats_elementaire`) | +2 | +4 | +6 | bottes, ceinture, gants, bijoux, armes |
  | Pénétration (armure ou résistance) | 2 | 4 | 6 | armes |

  Orientations : physique (force, dextérité, endurance), magique (intelligence, Mana, endurance), élémentaire
  (sagesse, Mana, endurance). **Le type est écrit dans le nom** (« Épée magique commune », « Bottes élémentaires
  communes », « Plastron physique médiocre » ; plus de « runique » ni d'« enchantée »). Une arme a l'option dégâts
  2 fois sur 5, caractéristique 2 fois sur 5, pénétration 1 fois sur 5 (`OPTIONS_ARMES`, poids choisis par Claude). Défensif : caractéristique ou
  défense ; hybride (bottes, ceinture, gants) : les trois ; bijoux : caractéristique ou dégâts (validé).
  Retirés des objets : régénérations, esquive, toucher, critique, PV, pourcentages de dégâts, dégâts d'un type
  précis, résistances spécifiques. Les **résistances spécifiques** ne viennent que de l'**armure anti-boss**.
  Les effets uniques (`UNIQUES`) sont gardés tels quels en attendant le tri de l'utilisateur, sauf les six
  « ajouts » de dégâts, remplacés le 2026-11-15 par la **conversion** : une part des dés d'un type devient **un seul**
  autre type (25, 50, 75 ou 100 %, tiré au hasard, sans lien avec le rang ; brut : 25 % au plus, et jamais type de
  départ). Le coup se calcule comme avant (dés, caractéristique d'origine, dégâts plats, %), puis la part est
  convertie : dés × % arrondi au plus proche, au moins 1 dé (`Formules.conversions`, `convertir_coups`). Départ : le
  type de l'arme physique, sinon un type de l'orientation de l'objet. Suffixe selon le type d'arrivée : des lames,
  des pointes, de l'écrasement, des braises, du givre, de l'orage, des ténèbres, du chaos, de l'arcane, du bourreau
  (brut). Qualité du rang 5 : **épique** (« unique » avant le 2026-11-15). Le % de dégâts
  magiques est séparé de l'élémentaire (`pourcentage_degats_elementaire`). La valeur en or suit le rang.
  À venir (idées de l'utilisateur) : armes spéciales à gros dégâts critiques (+100 %, critique plafonné à 5 %),
  armes qui infligent une vulnérabilité, arme anti-boss portée par un élite.
- **Armure anti-boss** (2026-10-30) : la classe du boss est tirée **à la création de l'étage** (présence
  « boss », `membres`), son type de dégâts principal calculé sur ses compétences (`Gobelin.type_degats_principal` :
  le plus fréquent, à égalité le plus fort ; provisoire, en attendant la refonte des ennemis) et noté
  `boss_type_degats` dans les réglages de l'étage. Un **coffre ancien** (présence « objet » / `coffre_gardien`, cerclé
  de fer, sceau rouge) est posé dans une salle ordinaire : il donne une armure à option défense **+ 6 points et
  20 % de résistance** à ce type (`GenerationObjets.generer_anti_boss`, « Plastron commun anti-foudre » ; valeurs
  provisoires de l'utilisateur ; « Ceinture élémentaire commune anti-foudre »). Si le geôlier la confisque, elle part avec le reste des affaires.
- **Faiblesse et force du boss** : toujours tirées au hasard (feu, froid, foudre, tranchant, perforant,
  contondant), désormais en pourcentage : **+50 %** de dégâts reçus et **60 %** de résistance (`Aventure.FAIBLESSE_BOSS`,
  `FORCE_BOSS`), en attendant la refonte des ennemis.
- **Points d'action** : le héros n'a plus qu'**1 PA** (`Personnage`, `points_d_action_max`) (les sorts à 2 PA
  ont disparu avec l'épuration des compétences du 2026-11-06).
- **Compétences et sorts du jeu (épuration du 2026-11-06, demande de l'utilisateur)** : il ne reste que ceux
  qu'utilisent le héros ou les ennemis, et les 6 sorts proposés au tout début de la partie :
  - héros : Coup d'épée, Frénésie, Coup de lance, Balayage, Coup de marteau, Fracasser, Coup de poing,
    Enchaînement (attaques d'arme) et Soin (connu dès le départ) ;
  - 6 sorts de départ (`Sorts.SORTS_DE_DEPART`) : Boule de feu, Givre, Éclair, Trait arcanique, Souffle du chaos,
    Murmure des ombres (Estafilade, Dard empoisonné et Bourrade supprimés le 2026-11-06) ;
  - ennemis (`donnees/ennemis.json`) : Botte secrète, Cri de guerre, Rafale de lance, Perforation, Tir, Tir précis,
    Tir empoisonné, Précision, Coup de gourdin, Grand coup de gourdin, Protection, Coup de bâton, Trait de l'ombre,
    Projectile de l'ombre, Caresse des ombres, Enflammer, Silence, Soin mineur, Récupe (plus Coup d'épée,
    Coup de lance et Boule de feu, partagés avec le héros).
  Soit 30 compétences (`donnees/competences.json`) et 4 sorts (`donnees/sorts.json`). Une nouvelle compétence
  d'ennemi se crée dans l'éditeur des ennemis (copie d'une compétence existante). Les anciennes parties perdent
  les sorts supprimés (`Sauvegarde.charger`, `Competences.existe`).
- **Soins des ennemis** : un ennemi n'est soigné qu'une fois par combat, par une
  compétence de soin ou une potion (`Ennemis.peut_etre_soigne`, marque `deja_soigne` ;
  vérifiée par l'IA et par `Combat.lancer`).
- **Tour perdu affiché** : quand une altération retire le tour ou le dernier PA d'un
  combattant (étourdissement, gel, lenteur, électrocution, terreur, paralysie, sommeil,
  pétrification, décrépitude), « Tour perdu (Gel) » s'affiche au-dessus de lui
  (`Combat._signaler_tour_perdu`, `EffetsCombat.signaler_texte`, attribut `cause_tour_perdu`).
  Avec 1 PA partout, un effet qui retire 1 PA fait perdre tout le tour (à revoir).
- **Combat contre un ennemi seul** : il est centré à l'écran (`menu_combat.placer_ennemis`).
- **Initiative** : le héros joue toujours en premier (`Combat.tour_de_combat`) ; les
  talents d'initiative (`Talents.chance_initiative`) n'ont donc plus d'effet.
- **Combat animé** (`scripts/interface/combat_anime.gd`, classe `CombatAnime`) : animations image
  par image faites avec Grok (banc d'essai `C:\ia image\Salle de donjon\test_salle`). Les règles
  ne changent pas, seulement l'affichage de l'écran de combat :
  - **Héros vu de dos au premier plan** (en bas, au milieu de l'écran, assez bas pour laisser voir l'ennemi du milieu, `PIEDS_HEROS`, `HAUTEUR_HEROS`) : garde
    de son arme (épée, lance, marteau ; sans arme : respiration), attaque de l'arme quand il lance
    une des deux compétences d'arme (premier et deuxième bouton), « touché » quand un coup l'atteint.
    Pas d'idle fourni pour la lance : sa garde est la 1re image de l'attaque, qui respire comme les
    images fixes (`Animations.dessiner_respirant`, ancrée aux pieds). **Magies** : lancer de sort
    (`avatar_sort_v2`, boule de feu bleue lancée vers le fond, quel que soit l'élément ; l'arme
    n'est pas tenue pendant le lancer), dégâts affichés à l'image 11 (la boule, relâchée à l'image 9,
    s'éloigne) ; aussi pour les sorts sur soi (Soin). Le coup de poing n'a pas d'animation.
  - **Gobelins combattant, archer et sorcier animés** (jeux d'images guerrier, archer, sorcier ;
    `CombatAnime.TYPES`) : attente en boucle (le guerrier à 250 ms par image comme l'archer, cycle
    de 3 s, au lieu des 110 ms des images sources : `MS_ATTENTE` de `outils/importer_animations.py`), une de leurs attaques quand ils agissent, touché,
    mort (puis fondu). Le chaman (images de `ennemis/gobelin/gobelin chaman`, réduites de moitié) a deux attaques : boule de feu
    et cercle de feu au sol, dégâts à l'image 10. Le féticheur (`ennemis/gobelin/gobelin feticheur`, réduit à 0,7, affiché à 65 % car il est
    accroupi) aussi : orbe vaudou (dégâts à l'image 10) et fumée de malédiction avec coup au sol (image 11) ; sa mort est
    la version relevée `mort/death_lift`. Lancier et défenseur gardent leur image fixe qui respire.
    Un boss ou mini-boss animé est simplement plus grand (cadre `taille_affichage`).
  - **Calage sur les coups** : `Combat.infliger_degats` donne le lanceur de chaque coup
    (`EffetsCombat.debut_coup(lanceur)`, `Impact.source`). Au premier coup d'une attaque d'un
    combattant animé, `EffetsCombat.planifier` le retarde du temps qui sépare le début de son
    animation d'attaque de son image d'impact (`CombatAnime.avance`), et l'animation démarre
    d'autant plus tôt (`CombatAnime.demarrer`) : les dégâts s'affichent quand l'arme touche. Les
    autres coups de la même action suivent l'écart habituel. Un coup mortel sur un gobelin animé
    reste à l'écran le temps de sa mort (`EffetsCombat.durees_mort`).
  - **Barre d'actions compacte** (`menu_combat.gd`, `rect_menu_actions`, `LARGEUR_BOUTON`,
    `HAUTEUR_BOUTON`) : 600 × 58 px collée au bas de l'écran, boutons de 112 × 32, texte plus petit.
  - **Cible automatique** : une compétence ou une magie à ciblage « choix » d'une seule cible, quand il
    ne reste qu'un ennemi, le vise tout de suite, sans clic sur l'ennemi (`_attendre_cibles`).
  - **Pause avant la riposte** : l'attaque d'un ennemi qui suit celle du héros démarre
    `EffetsCombat.PAUSE_RIPOSTE` (1,5 s) après le dernier coup du héros, le temps que la cible
    réagisse (touché) ; sans attaque du héros (objet, tour passé), pas de pause.
  - Images préchargées au début de chaque combat (`CombatAnime.precharger`), sinon la première
    attaque saccade.

## Organisation

| Dossier | Contenu |
|---|---|
| `scenes/principal.tscn` + `scripts/principal.gd` | Point d'entrée (`lancer_jeu` de `menu_navigation.py`). |
| `scripts/logique/caracteristiques.gd` | `Caracteristiques` : effets de chaque caractéristique (héros et ennemis), textes de l'écran des caractéristiques. |
| `scripts/noyau/` | `Dyn` (objets à attributs dynamiques, comme en Python) et `U` (équivalents de `getattr`, `random.choices`, format `%g`...). |
| `scripts/logique/` | Règles du jeu, sans affichage : personnage, ennemis, combat, donjon, objets, compétences, sorts, altérations, talents, équilibrage, marchand, sauvegarde. |
| `scripts/interface/` | Socle de l'affichage : `Ecran` (couches de dessin, entrées), `Ecrans` (ouverture des écrans), `Ui` (style commun), `Manette`, animations, effets de combat, cartes, info-bulles. |
| `scripts/ecrans/` | Un script par menu pygame (`menu_combat.gd` ↔ `menu_combat.py`, etc.). |
| `donnees/` | Données du jeu en JSON (libellés des talents, sorts, compétences, améliorations, foyers des fonds). Exportées autrefois du jeu Python, elles sont maintenant la seule source : les modifier directement. |
| `images/` | Copie des images du jeu ; `images/combat_anime/` : animations du combat (héros de dos, gobelins), copiées par `outils/importer_animations.py` ; `images/salles_peintes/` : salles peintes (image, vidéo du décor `decor.ogv`, masque) et héros en 8 directions, copiés par `outils/importer_salles.py` (≈ 84 Mo, `.gdignore` : lus à l'exécution, pas importés). |
| `outils/` | Scripts Python de préparation des images et des données ; `importer_objets.py` copie et nettoie les objets à poser dans les salles ; `affiner_premier_plan.py` détoure au pixel le premier plan des salles de test_salle ; `importer_animations.py` copie les animations de `C:\ia image` et écrit `donnees/combat_anime.json` ; `importer_salles.py` copie les salles peintes de `test_salle` et écrit `donnees/salles_peintes/<id>.json` ; `importer_grandes_salles.py` fait de même pour les grandes salles (zones relevées à la main, image agrandie par IA) ; `importer_animations_diablotin.py` copie les animations du diablotin faites par Grok. |
| `scripts/interface/salle_peinte.gd` | `SallePeinte` : moteur de salle peinte (port de `test_salle.gd` sans l'éditeur ; décor animé = vidéo Theora lue par un `VideoStreamPlayer` caché dont la texture remplace l'image fixe, `nouveau_lecteur`, `video_prete` ; `sortie_atteinte`). |
| `scripts/logique/aventure.gd`, `rencontres.gd` | Donjon d'aventure : population des étages, combats des présences, fuite, capture, objets, clés (`Aventure`) ; personnages et choix moraux (`Rencontres`). |
| `scripts/logique/dialogues.gd`, `donnees/dialogues.json` | Textes des personnages (`Dialogues.texte("diablotin/accueil/neutre", {mots})`), modifiables dans l'éditeur de zones (menu Dialogues, `scripts/outils/editeur_dialogues.gd`). |
| `scripts/interface/presences_salle.gd` | `PresencesSalle` : ennemis qui rôdent, personnages et objets dans la salle peinte (formes, vue, ouïe, poursuite, contact). |
| `scripts/ecrans/ecran_dialogue.gd` | Dialogue à choix (`Ecrans.dialogue`). |
| `scripts/logique/plan_salles.gd` | `PlanSalles` : attribution des salles peintes au plan du donjon (chaque apparence une fois par étage, quartier des prisons, quartier des cryptes) et sortie qui mène à chaque voisine. |
| `scripts/logique/zones.gd`, `donnees/zones.json` | `Zones` : ennemis de chaque zone de l'étage (cryptes : squelettes et un féticheur élite ; « defaut » ailleurs), modifiables dans le .json. |
| `scripts/ecrans/menu_options.gd` | Options (volume de la musique), depuis le menu principal et le menu pause (`Ecrans.options`). |
| `scripts/logique/generation_objets.gd` | `GenerationObjets` : objets à une seule option (caractéristique, défense, dégâts, pénétration), type dans le nom, arme de départ nue, armure anti-boss. |
| `scripts/logique/degats.gd` | `Degats` : pourcentages (vulnérabilités, résistances en %) puis blocage en points (2 points = 1 dégât, sans cumul défense générale / résistance spécifique). |
| `audio/musique/` + `scripts/noyau/musique.gd` | Musique de fond : autoload `Musique` (déclaré dans `project.godot`) qui joue en boucle le premier morceau de ce dossier (vide depuis le 2026-12-28 : pas de musique) pendant tout le jeu, même en pause (volume `VOLUME_DB` = −8 dB à 100 % ; réglage du joueur `Musique.volume`, 0 à 1, menu Options, enregistré dans `user://options.cfg` par `regler_volume` ; `Musique.jouer(chemin)`). |
| `scripts/noyau/compte.gd` | `Compte` : ce que le joueur garde d'une partie à l'autre (glossaire des ennemis), `user://compte.json`. |
| `scripts/logique/blocs_salles.gd` + `outils/importer_blocs.py` | `BlocsSalles` : blocs de salles (plan, liens porte à porte, entrées) ; import de leurs images et de leurs zones. |
| `scripts/logique/karma.gd` | `Karma` : karma du héros, vitesse des Chevaliers de la mort, effets sur les prix, l'or et les diablotins. |
| `scripts/logique/objets_divers.gd` | `ObjetsDivers` : catalogue des objets divers, nourriture et ingrédients (`donnees/objets_divers.json`), manger, affichage des clés. |
| `tests/` | Tests et outils de contrôle (voir plus bas). |

### Correspondance pygame → Godot

- Une boucle `afficher_menu_xxx()` devient un écran (`extends Ecran`) : `preparer(...)`
  reçoit les arguments, `_dessiner(ci)` dessine chaque image, `_evenement(ev)` reçoit
  les entrées simplifiées (`clic`, `touche`, `molette`), `fermer(resultat)` rend la main.
  L'appelant fait `await Ecrans.menu_xxx(...)`.
- Couches d'un écran : fond (image), particules des foyers, contenu, lumière
  (mélange additif, équivalent de `BLEND_RGB_ADD`), dessus (info-bulles, cadre de la manette).
  `couche_decoupee(zone, fonction)` remplace `set_clip` (listes défilantes).
- Les fonctions bloquantes de la logique (`mener_combat`, `avancer`, menus du
  marchand, coffres...) sont des coroutines (`await`).
- `MortDuHeros` (exception Python) devient `Statistiques.mort` / `Statistiques.cause_mort`.

## Données du jeu

Les fichiers de `donnees/` (talents, sorts, compétences, améliorations, foyers des fonds) venaient de
`outils/exporter_donnees.py`, qui lisait le jeu Python. Cet outil a été supprimé avec la version Python
(2026-10-31) : les JSON sont maintenant la source, à modifier directement.

## Testeur d'étage (durée de l'étage 1)

> Depuis le 2026-12-27 (navigation au menu, ennemis attirés par le bruit), ce testeur qui marche ne mesure plus le vrai jeu.

`testeur_etage.bat [parties] [graine]` (ou `Godot_v4.7.2-stable_win64_console.exe --headless --fixed-fps 60 --path .
-s tests/testeur_etage.gd -- [parties] [graine] [options]`) : un testeur automatique joue l'étage 1 **dans le vrai
jeu** et mesure combien de temps il faut pour trouver et vaincre le boss (objectif de l'utilisateur : environ une
heure pour un joueur moyen). Rapport : `tests/rapports/testeur_etage.txt`.

- **Déplacements réels** : il donne une direction au héros comme un stick (`SallePeinte.pilote`), en courant, sur un
  chemin calculé entre les obstacles (grille de 6 px, raccourcis en ligne droite, autres sorties évitées), puis pousse
  vers la sortie (les portes s'ouvrent comme pour un joueur).
- **Sans connaître la carte** : il ne sait que ce que montre la mini-carte (salles visitées, sorties vues) et va vers la
  salle inconnue la plus proche ; quand il a vu le boss, il y retourne jusqu'à le vaincre. Salles verrouillées
  ignorées (il ne cherche pas les clés).
- **Ennemis réels** : ils rôdent et le poursuivent ; un contact lance le combat, joué par le joueur automatique
  (`Auto`, qui fuit le Chevalier de la mort) ; les geôliers peuvent le capturer. Quand un geôlier ou le Chevalier le
  poursuit (ou est à moins de 2,5 hauteurs de héros), il sort par la sortie la plus loin de lui (« fuites devant un
  chasseur »). Il ne parle à personne, ne fouille pas, ne ramasse rien.
- **Temps** : `--fixed-fps 60` fait compter chaque image pour 1/60 s de jeu, calculée aussi vite que possible (≈ 6
  fois plus vite que le temps réel) : déplacements et fondus sont **mesurés**. Les combats du joueur automatique sont
  instantanés : leur durée est **estimée** (`TEMPS_ACTION_COMBAT` = 6 s par action du héros), comme la lecture des
  personnages croisés (`TEMPS_PERSONNAGE` = 20 s) et la découverte de chaque nouvelle salle (`TEMPS_DECOUVERTE` = 8 s).
- **Morts** : le joueur automatique joue mal (il frappe et se soigne au hasard) ; pour mesurer quand même la durée, le
  héros qui meurt se relève au cachot, soigné (Pacte de mort offert à chaque fois) ; chaque mort est comptée.
  Option `sans-relever` : la première mort termine la partie. Après `DEFAITES_GARDIEN` (3) défaites contre le boss,
  la partie s'arrête (« le joueur automatique ne bat pas le boss ») : le rapport donne alors le **temps pour
  trouver le boss** (estimé au moment où il le voit pour la première fois).
- **Ce que dit le rapport** (écrit après chaque partie) : temps pour trouver le boss, temps mesuré, estimé et total, salles visitées, passages, chaque combat (ennemis,
  actions, issue), captures, morts, **sorties abandonnées** (impossibles à prendre : zones à revoir) et salles jamais
  visitées (verrouillées, entrée jamais vue).
- Options : `trace` (où il en est toutes les 30 s de jeu), `limite=N` (N minutes de jeu au plus par partie ; 60 par
  défaut).

## Fiches techniques des ennemis

`python outils/fiches_ennemis.py` (depuis ce dossier) écrit dans le dossier de chaque ennemi (`C:\ia image\ennemis\...`)
une « fiche technique - <nom>.odt » : caractéristiques (bornes sur 300 tirages au premier étage), défenses,
compétences jouées par l'IA (coût, dés, dégâts moyens contre le héros de départ, altérations, cible), façon de se
battre, comportement dans les salles, règles communes, images et animations, et une section « Ta fiche et le jeu »
qui cite la fiche de l'utilisateur et signale les écarts. Les chiffres viennent du jeu : le script lance
`tests/exporter_fiches_ennemis.gd` (export dans `user://fiches_ennemis.json`). **À relancer après toute
modification d'un ennemi** (les fiches sont réécrites ; les notes de l'utilisateur restent dans ses propres fiches).
Les textes de comportement (IA, chasseurs, pactes) sont écrits dans le script : à mettre à jour avec le code.

## Animations du combat

Après une modification des animations sources (dans `C:\ia image`), depuis ce dossier :

```powershell
python outils/importer_animations.py   # images/combat_anime/ + donnees/combat_anime.json
& "C:\jeux\Godot\Godot_v4.7.2-stable_win64_console.exe" --headless --path . --import
```

`donnees/combat_anime.json` donne, pour chaque animation, le nombre d'images, leurs durées (ms),
l'image d'impact, la boucle, et le point des pieds dans l'image. Les images du héros sont réduites
à 75 % ; celles des gobelins sont copiées telles quelles depuis le banc d'essai `test_salle`.

**Chevalier de la mort** (`outils/importer_combat_chevalier.py`, appelé aussi par `importer_animations.py`) : images
de Grok dans `C:\ia image\ennemis\chevalier de la mort` (`attaque/` : deux coups d'épée de haut en bas ;
`recevoir dégats/` : il lève l'épée à l'horizontale, une **parade**). Jeu « chevalier » de `combat_anime.json`
(`Aventure.creer_imbattable` lui donne `anim_combat = "chevalier"` et `centre_combat` : seul, il se tient **au milieu**,
face au héros, et son épée s'abat sur lui). `attente` : première image de l'attaque, qui respire. `attaque1` /
`attaque2` : **toutes** les images, 34 ms (original 41,5) ; chaque attaque finit par son **retour en garde** fait par
Grok (`retour/retour_A`, `retour_B`) et l'attaque B commence par `retour/bonus_debut_B` (pose de repos → début de
l'attaque) : elles partent et reviennent exactement sur la pose de repos (A : 132 images, coup à l'image 76 ; B : 128,
coup à 64). Le fondu `fondu_fin` de `CombatAnime` reste disponible mais n'est plus utilisé. `touche1` / `touche2` : la garde monte (images 0 à 36 et 0 à 42, 28 ms), tient 300 ms,
puis redescend par les mêmes images à l'envers (liste `ordre`, sans fichiers en double). Au lieu d'accuser les
coups, il **pare** : quand le héros attaque, `CombatAnime.avance` retarde son coup jusqu'à ce que la garde soit
levée (environ 1 s) et `demarrer` lance la parade ; un coup raté n'est pas paré. Pas d'animation de mort : s'il
tombe, il garde son image fixe. Images recadrées sur une même boîte, réduites de moitié (285 fichiers, 480 × 476),
ancrées au milieu du casque, compressées pour la carte graphique (BPTC, sans mipmaps, ≈ 230 Ko chacune).
Essai à jouer : `voir_combat_chevalier.bat` (`tests/voir_combat_chevalier.tscn`, héros à l'épée et 999 PV).

**Marches des gobelins** (dans le jeu depuis le 2026-10-28) : Grok a fait la marche en 4 vues (face, trois quarts,
profil, dos) du guerrier, de l'archer, du chaman et du féticheur (`C:\ia image\ennemis\gobelin\gobelin <sorte>\marche\`,
même format que le geôlier ; pas encore le sorcier). Import : `python outils/importer_animations_marche.py
gobelin_guerrier gobelin_archer gobelin_chaman gobelin_feticheur` → `images/pnj/gobelin_<sorte>_anim/` (256 px de haut,
`animations.json` avec `foulee` et `visible`, part de l'image occupée par la silhouette). Dans les salles
(`PresencesSalle`) : un gobelin **qui se déplace** joue sa marche (vue selon la direction, comme le geôlier, image selon
la distance parcourue), à la taille de son image de repos du combat (`rapport_marche_gobelin`) ; arrêté, il reprend sa
respiration de combat. Le sorcier, le lancier, le défenseur, les squelettes et les loups gardent leur image de repos.
**Vitesse** (décisions de l'utilisateur) : un groupe, un porteur ou le boss qui a au moins un gobelin avec une
marche avance en ronde à la vitesse naturelle du plus lent de ceux-là (`vitesse_gobelins`, environ 0,13 à 0,19
hauteur de héros par seconde ; le héros marche à 0,81, court à 1,8) et **poursuit à 0,85** (`COURSE_GOBELINS`) : sa
marche défile alors environ 5 fois plus vite (≈ 60 images/s pour le guerrier), l'image suivant toujours la distance.
Avant ce jour : ronde 0,40 et poursuite 1,04 ; au pas en poursuite, jugé « trop facile ». Les groupes sans marche (squelettes seuls) gardent leurs vitesses.
Aperçu hors du jeu : `voir_marches_gobelins.bat` lance
`outils/apercu_marches_gobelins.py` (même traitement que `importer_animations_marche.py` : boîte commune, foulée
mesurée sur le profil) qui écrit `C:\IA\pont-blender\apercu_gobelins\` **hors du jeu**, puis ouvre
`tests/voir_marches_gobelins.tscn` : Tab = planche des 4 vues / traversée de la salle porte 2 de profil à la vitesse
de la foulée ; Espace = pause ; + / - = vitesse ; Échap. `-- capture=<dossier>` enregistre les deux vues et quitte.

## Tests

Toujours lancer d'abord un import (enregistre les classes) :

```powershell
$godot = "C:\jeux\Godot\Godot_v4.7.2-stable_win64_console.exe"
& $godot --headless --path . --import
& $godot --headless --path . -s tests/compiler_tout.gd    # compile tous les scripts
& $godot --headless --path . -s tests/test_logique.gd     # partie complète jouée sans interface
& $godot --headless --path . -s tests/test_chevalier_niveaux.gd # Chevalier de la mort : part des cryptes, en sort par les escaliers, y revient
& $godot --headless --path . -s tests/test_descente.gd    # monter puis redescendre : pas de boss rejoué
& $godot --path . -s tests/capture_perspective.gd         # perspective des salles (taille du héros au fond), captures ; fenêtre hors écran
& $godot --headless --path . -s tests/test_ameliorations_armes.gd # armurier, alchimiste, enchanteur : recettes, limites 3 + 3, bons dés pour la bonne compétence, achat, butin, placement
& $godot --headless --path . -s tests/test_des_armes.gd   # dés par type, caractéristiques, dés bonus (attaques de l'arme), défense (2 points = 1, sans cumul, pourcentages), options des armes, brûlure, % d'élément
& $godot --headless --path . -s tests/test_magie_ecran.gd # écran de combat : un sort sur soi = une action
& $godot --headless --path . -s tests/test_butin.gd       # gobelins sans équipement
& $godot --headless --path . -s tests/test_soins.gd       # un soin par ennemi et par combat, héros à 1 PA
& $godot --headless --path . -s tests/test_pv.gd          # PV = 70 (héros) + endurance × 2, caractéristiques du héros, ennemis par étage
& $godot --path . -s tests/robot.gd -- 2 36000            # partie jouée par l'interface (graine, images)
& $godot --path . -s tests/capture_salles_peintes.gd      # salles peintes : attribution, marche, portes, grandes salles (arrivées, sorties atteignables, captures 57_grandeN) (hors écran)
& $godot --headless --path . -s tests/test_niveaux_blocs.gd # bibliothèque et laboratoire en niveaux à part : salles du bloc, passages vers l'étage dans les deux sens, aucun ennemi, artisans posés
& $godot --headless --path . -s tests/test_liens_blocs.gd # chaque lien de bloc vise une porte qui existe encore sur l'image, aucune porte en double, bloc d'un seul tenant (à relancer après une retouche de portes)
& $godot --headless --path . -s tests/test_blocs.gd               # blocs de salles : un bloc cuisine et un bloc bibliothèque par étage, liens porte à porte, deux entrées, images réservées, bibliothèque fermée et refuge
& $godot --path . -s tests/capture_bloc_cuisine.gd                 # captures 120-129 : chaque salle du bloc, arrivée par chaque porte (hors écran)
& $godot --headless --path . -s tests/test_cachettes.gd           # cachettes : héros invisible, ennemis qui n'y entrent pas, sauf celui qui l'a vu entrer
& $godot --headless --path . -s tests/test_cri_de_guerre.gd       # gobelin combattant : Cri de guerre s'il est accompagné, sinon Coup d'épée
& $godot --headless --path . -s tests/test_boss_cle.gd            # boss au bout d'un seul passage, salle fermée, clé portée par une élite, ennemis isolés
& $godot --headless --path . -s tests/test_karma.gd               # karma (vitesse du chevalier, prix, or, mensonges), capture dans la prison la plus proche, pacifiques, corps et âmes
& $godot --path . -s tests/capture_karma.gd                        # captures 130-132 : corps dans une salle, dialogue du corps, points à répartir (hors écran)
& $godot --headless --path . -s tests/test_grands_etages.gd        # étage carré : taille, 5 secteurs, une frontière par coin, tout accessible, carrefours, boucles, plan en texte
& $godot --path . -s tests/capture_portes.gd               # portes : fermées tant qu'on ne marche pas vers elles, ouverture, passage, miroir, porte condamnée (hors écran)
& $godot --path . -s tests/capture_alterations_type.gd   # éditeur des ennemis : onglet Altérations classé par type (hors écran)
& $godot --headless --path . -s tests/sonde_prisons.gd      # sonde : prisons hors quartier, passages sans porte, carrefours par quartier (100 étages)
& $godot --headless --path . -s tests/test_zones.gd        # zones : quartier des cryptes d'un seul tenant (toutes les images, une fois), squelettes + un seul féticheur élite, zones.json, 1d2 tous les 2 points (150 étages)
& $godot --headless --path . -s tests/test_creatures.gd     # loups et squelettes : caractéristiques, dés, faiblesses, groupes (3000 tirages)
& $godot --headless --path . -s tests/test_squelettes.gd    # squelettes refaits : guerrier, mage, élémentaliste, invoqué ; groupes des cryptes ; invocation (2 au plus, poussière)
& $godot --headless --path . -s tests/test_briques_alterations.gd  # altérations en briques : composées, personnalisée (Brûlure à 50 %), renommages, créateur
& $godot --headless --path . -s tests/test_degats_editeur.gd  # dégâts réglés dans l'éditeur : dés, fixes, % PV max de la cible, multiplicateur, aperçu
& $godot --path . -s tests/capture_squelettes.gd           # combat contre guerrier, mage, élémentaliste, puis 2 invocations : chacun a sa place (hors écran)
& $godot --headless --path . -s tests/mesure_coups_depart.gd  # PV des ennemis : 4 coups du héros de départ au moins (et dégâts des sorts de départ)
& $godot --headless --path . -s tests/test_aventure.gd      # donjon d'aventure : peuplement, pas de récompense, Chevalier de la mort, fuite, capture, clés, personnages, sauvegarde, coffre du boss, objets à une option, 5 étages au départ, quartier des prisons
& $godot --path . -s tests/capture_aventure.gd            # rôdeurs à l'écran : ombre, vue coupée, repérage, combat au contact, diablotin, capture (captures 92-100, hors écran)
& $godot --path . -s tests/sonde_cachettes.gd             # outil : part du sol caché (ombre, premier plan) de chaque salle (hors écran)
& $godot --headless --path . -s tests/test_fouille.gd       # fouille : 0 à 2 objets par salle, résultats et leurs effets (milliers de tirages)
& $godot --headless --path . -s tests/test_emplacements.gd  # emplacements : aucune sortie bloquée, chaque objet accessible (toutes les salles, miroir)
& $godot --path . -s tests/capture_fouille.gd             # fouille à l'écran : squelette fouillé, objet assombri ; objets de chaque salle (captures 74-91, hors écran)
& $godot --headless --path . -s tests/test_arrivees.gd           # arrivée par l'ouverture qui mène à la salle quittée (porte plutôt que passage, retour par l'ouverture prise)
& $godot --headless --fixed-fps 60 --path . -s tests/test_options_salle.gd -- 0 24 # fenêtre d'options, part 1 sur 24 : lieux à fouiller, bruit, combats, personnages, sorties
& $godot --headless --path . -s tests/test_retour_salle.gd       # retour dans la salle précédente : devant la sortie prise
& $godot --path . -s tests/test_clic_sortie.gd              # changer de salle au clic et au clavier, par le vrai traitement des événements (hors écran)
& $godot --headless --path . -s tests/test_quetes_prisonniers.gd # les trois quêtes des prisonniers jouées de bout en bout (logique)
& $godot --headless --path . -s tests/test_cartographie_salles.gd   # directions de chaque salle de la carte ↔ portes de son image ; chaque apparence une seule fois par étage
& $godot --path . -s tests/voir_directions.gd             # captures 58 par combinaison + passages haut/bas/gauche/droite (hors écran)
& $godot --headless --path . -s tests/test_editeur_zones.gd   # éditeur de zones : tracer, annuler, enregistrer (porte2 remise en état), couche Ennemis, menus, course
& $godot --headless --path . -s tests/test_editeur_ennemis.gd  # données des ennemis : IA par défaut (mêmes chances), compétence réglée / copiée, altération, PV, butin, interface
& $godot --headless --path . -s tests/test_ennemis_interdits.gd  # ennemis interdits dans des salles : jamais posés ni entrés (ronde, poursuite)
& $godot --headless --path . -s tests/test_cuisine.gd         # cuisine : le jeu = la liste complète (14 949 mélanges), feu, eau, bouillon, recettes, intoxication (mortelle, cumulée)
& $godot --path . -s tests/capture_cuisine.gd             # captures 170-176 : onglets Feux et Eau, écran de cuisine, feu de camp et intoxication, indications dans une zone de feu et d'eau (hors écran)
& $godot --path . -s tests/capture_escaliers_carte.gd     # captures 180-182 : escaliers des passages prison / cryptes sur la mini-carte et la carte (hors écran)
& $godot --headless --path . -s tests/test_chasseurs_libres.gd # geôliers et Chevaliers de la mort jamais enfermés par les blocs fermés (15 donjons)
& $godot --headless --path . -s tests/test_geoliers_secteurs.gd # 5 geôliers, territoires ≥ 20 salles, ronde et poursuite sans sortir du territoire, 2 par salle au plus, capture dans sa prison
& $godot --path . -s tests/capture_jardin.gd             # captures 250-267 : chaque salle du jardin (hors écran)
& $godot --path . -s tests/capture_etage_carre.gd        # captures 270-272 : carte complète de trois étages carrés (hors écran)
& $godot --path . -s tests/capture_laboratoire.gd        # captures 210-245 : chaque salle du bloc laboratoire, arrivée par le bas (hors écran)
& $godot --path . -s tests/capture_bibliotheque.gd        # captures 190-203 : chaque salle du bloc bibliothèque, arrivée par le bas (hors écran)
& $godot --headless --path . -s tests/test_commis_dialogues.gd # commis (place, anciennes parties, animations), viande des loups, textes de dialogues.json, menu Dialogues de l'éditeur
& $godot --path . -s tests/capture_commis.gd                # captures 183-186 : commis de la cuisine et du cellier, dialogue d'un commis, menu Dialogues (hors écran)
& $godot --headless --path . -s tests/test_coffres_fouilles.gd # coffres et points de fouille : posés dans l'éditeur, enregistrés, ouverts / fouillés dans le jeu (porte2 remise en état)
& $godot --headless --path . -s tests/test_butin_pose.gd      # catalogue, onglets Nourriture/Ingrédients, manger, marchand, butin posé dans l'éditeur → ramassé dans le jeu (porte2 remise en état)
& $godot --path . -s tests/capture_butin.gd               # captures 160-165 : onglet Butin, butin dans la salle, « Ramasser (E) », inventaire et marchand (hors écran)
& $godot --path . -s tests/test_collisions_salles.gd      # le héros court dans 8 directions : pieds toujours sur le sol (cul-de-sac ; « -- toutes » : toutes les salles)
```

`capture_combat_anime.gd` (avec l'`override.cfg` ci-dessous) joue un combat contre un combattant,
un archer et un sorcier avec chaque arme, puis avec une magie (Étincelle ardente). Il vérifie que le héros et les gobelins bougent dès
l'ouverture du combat, que le guerrier respire à 250 ms par image, que l'image d'impact de l'attaque du héros tombe
sur son premier coup, que la cible réagit, que les gobelins attendent 1,5 s puis jouent leur attaque calée sur leurs
coups, puis que le héros réagit. Il vérifie aussi qu'un sort à cible unique vise seul le dernier ennemi. Un chaman seul puis un féticheur seul ripostent avec un de leurs lancers, puis meurent. Il enregistre les captures 31 à 42 et affiche
« BILAN combat animé : 0 échec(s) » si tout est correct.

`capture_salles_peintes.gd` vérifie l'attribution des salles peintes sur 4 étages (chaque passage du
plan mène à une sortie peinte ou à une flèche, chaque sortie mène à la salle qui est dans sa direction sur la carte, miroirs compris), fait marcher le
héros, franchit 4 portes (combats joués seuls, `Ecrans.auto`) et vérifie l'arrivée devant la porte
de la salle quittée ; captures 50 à 55 ; « BILAN salles peintes : 0 échec(s) ». Le robot (`robot.gd`)
franchit des sorties peintes au hasard (`_sortie_atteinte`) au lieu d'envoyer des flèches.

`capture_navigation.gd` vérifie quels boutons de droite s'affichent (départ de l'étage 1,
salle du boss, départ de l'étage 2, salle ordinaire, salle avec un lit) et enregistre les
captures 25 à 28 ; il affiche « BILAN navigation : 0 échec(s) » si tout est correct.

`capture.gd`, `capture_menus.gd` et `capture_combat_seul.gd` (ennemi seul centré, boss) enregistrent des captures
de contrôle dans `tests/captures/` (rendu interne de la fenêtre : rien n'est capturé
du bureau). Pour ne pas gêner l'utilisateur, les placer dans une fenêtre hors écran et
sans focus avec un `override.cfg` temporaire :

```ini
[display]
window/size/no_focus=true
window/size/initial_position_type=0
window/size/initial_position=Vector2i(-4000, -4000)
```

Les tests ne déplacent jamais la vraie souris : ils passent par le curseur virtuel
(`Manette.mode_manette`, `Manette.pos`) ou envoient les événements à l'écran (`_traiter`).

## Assets 3D (Blender)

Le jeu reste en 2D ; des assets 3D faits dans Blender sont prêts pour plus tard (décors, rendus de salles) :
- `assets_3d/entree_ruine/` : 48 assets `ER_*` (.gltf + .bin, textures partagées dans `textures/`) tirés de la banque
  d'images « entrée en ruine » : piles, colonnes, arcs, arcades, murs ruinés, dallage herbeux, fougères, lierre, arbres.
  Sources et régénération : `C:\IA\pont-blender\entree_ruine\LISEZMOI.md` ; liste de tous les assets 3D :
  `version 3d/Documentation/11_Catalogue_assets.md`.
- `scenes/3d/entree_ruine.tscn` : la reproduction 3D de l'image `mvpaev34yv4my7.jpeg` (99 instances, caméra, soleil, ciel,
  brouillard). Capture : `tests/capture_entree_ruine.gd` (fenêtre hors écran, voir Tests) → `tests/captures/70_entree_ruine_3d.png`.
- **Couleurs de sommet** : la teinte et la mousse des assets sont dans les couleurs de sommet ; la racine de la scène porte
  `scripts/3d/scene_assets_blender.gd`, qui les active sur les matériaux au chargement. Poser ces assets sous un nœud qui
  porte ce script, sinon ils sortent gris ou blancs.

## Décors 2D en calques

- `assets_2d/entree_ruine/` : l'image `mvpaev34yv4my7.jpeg` découpée en 16 sprites détourés (`sprites/*.png`, positions
  dans `sprites/sprites.json`) et 5 calques plein cadre 1536×1024 (`calques/`) : fond (ciel, forêt), plan moyen (murs et
  arcade vus à travers les arcs), sol, arcade (4 piles, 3 arcs), fougères. Les parties cachées derrière chaque calque
  sont reconstituées. Sources et régénération : `C:\IA\pont-blender\entree_ruine\assets_2d\LISEZMOI.md`.
- `scenes/2d/entree_ruine_2d.tscn` (générée) : redonne l'image au pixel près. Racine `scripts/2d/decor_2d.gd` :
  `image_entiere` (toute l'image avec bandes noires, ou écran rempli), `anime` (vent dans les fougères par
  `scripts/2d/vent_vegetation.gdshader`, pollen). Un personnage sur le dallage se place entre les nœuds `Sol` et `Arcade`.
- `assets_2d/salle_porte_2/` + `scenes/2d/salle_porte_2_2d.tscn` : la salle porte 2 (`mvb5lccj46iys4.jpeg`) en 18 sprites
  et 7 calques (fond, rotonde, murs, portes, sol, tapis, premier_plan) ; les 3 portes sont des sprites séparés avec un
  passage sombre derrière ; bougie animée, poussière. Chaîne générique : `C:\IA\pont-blender\decors_2d\LISEZMOI.md`.
- `scenes/2d/assemblage_salle_porte_2.tscn` : nouvelle salle symétrique en 16/9 composée avec ces sprites (miroirs,
  `region_rect`, `modulate`) : exemple de réutilisation.
- `decor_2d.gd` : `sprites_vent`, `sprites_flamme` (shader `scripts/2d/flamme.gdshader` + halo), `particules`
  (`"pollen"`, `"poussiere"` ou `""`).
- Test : `tests/capture_entree_ruine_2d.gd` (fenêtre hors écran) → captures 71 et 73 (taille de l'image, sans animation,
  identiques aux images) et 72, 74, 75 (960×540, animés).

## Règles de maintenance

- **Attribut qui peut valoir `null` :** sur un objet `Dyn`, `obj.attribut` provoque une
  erreur si la valeur est `null` (limite de `_get` dans Godot). Lire avec
  `U.ga(obj, "attribut", null)` (ou `obj.lire(...)`).
- Classes dérivées de `Dyn` : aucune variable membre, construction par `nouveau(...)`
  (la sauvegarde ne copie que le dictionnaire `_d`).
- Tout nouvel écran : `extends Ecran`, style `Ui`, zones de la manette déclarées à chaque
  image (`definir_zones`), Échap pour fermer, ouverture via une fonction de `Ecrans`.
- **Publication (décision de l'utilisateur, 2026-10-31) : à chaque commit**, (1) ne publier que ce dossier, sur
  [LE-Jeu-Godot](https://github.com/kanna91/LE-Jeu-Godot) : `git fetch godot`, `git commit-tree main:godot -p godot/main -m "message"` (écrit un
  identifiant), puis `git push godot <identifiant>:refs/heads/main`. **Plus de `git subtree split`, ni de `push --tags` ou `--force`** : l'historique local contient
  encore la musique protégée, retirée de l'historique publié le 2026-12-31 (le dépôt complet LE-Jeu-Ultime n'est plus mis à jour) ;
  (2) refaire le .exe avec `exporter_windows.bat` ; (3) publier une **nouvelle release** sur LE-Jeu-Godot (v0.2, v0.3…)
  avec `..\export\LE_Jeu_Ultime_Windows.zip`. Le lien de téléchargement en tête de ce README pointe toujours vers
  la dernière release.

## Journal des modifications

### 2026-12-28 — Combats en 1 contre 1, élites évitables, fouille toujours payante

Demandes de l'utilisateur. **Ces règles remplacent celles des sections plus haut.**

- **1 contre 1** (« pour le moment ») : `Aventure.MAX_PAR_GROUPE` = 1 et un seul ennemi (groupe ou porteur) par salle. Un loup ou
  un mage squelette prend la place de l'ennemi qu'il accompagnait ; le mage n'invoque plus (`Combat.INVOCATIONS_MAX` = 0, 2 avant).
- **Élites** dans des salles optionnelles (`Aventure.salles_optionnelles`) : on peut les éviter toutes à la fois et aller partout
  ailleurs ; jamais devant un passage de niveau. Celle qui porte la clé du boss aussi. `Aventure.ranger_ennemis` applique ces deux
  règles à la création, après une quête et à l'ouverture d'une ancienne partie.
- **Fouille** : toujours du butin. Discret 55 % (bruit +10), échec 35 % (+35), échec critique 10 % (+70) ; jamais d'échec dans un
  refuge (`Fouille.tirer_issue(refuge)`).
- **Papier déchiré** (nouvel objet, valeur 1) : plus de la moitié des fouilles de bibliothèque, 1 à 3 à la fois.
- **`project.godot`** : réglages remis après la création par erreur d'un projet « version livre » dans ce dossier ; le nom est gardé,
  les sauvegardes restent dans `app_userdata/LE Jeu Ultime` (`custom_user_dir_name`).
- Test : `tests/test_un_contre_un.gd` (nouveau).

### 2026-12-27 (fin) — Ennemis dans les salles, fuite vers la salle précédente, étage réduit, forge à part

Demandes de l'utilisateur. **Ces chiffres remplacent ceux des sections plus haut** (119 salles, 4 prisons, 5 geôliers,
bibliothèque de 14 salles, laboratoire de 36, jardin de 18).

- **Ennemis visibles** : les groupes et porteurs du plan se voient dans leur salle (`Aventure.ennemis_visibles`) ; s'ils sont
  hostiles, ils attaquent dès l'arrivée (`menu_navigation._accueil`). Environ une salle sur cinq ; jamais au départ ni dans un
  refuge. Geôliers et Chevalier de la mort restent cachés.
- **Fuite** (`_fuir`, `salle_de_repli`) : retour à la salle précédente (`donjon._d["chemin"]`, sauvegardé), même à travers un
  passage de niveau ; l'ennemi reste dans la salle fuie, la sortie qui y mène indique « ennemi ! », et il attaque au retour.
- **Étage** : 47 salles en moyenne (`GenerateurEtage` : `DEMI_COTE` 5, 2 prisons `COINS_PRISONS`), 3 geôliers, jardin de 4 salles.
  Cryptes inchangées (14 salles), avec 2 entrées.
- **Bibliothèque (102), laboratoire (103) et forge (104, `NIVEAU_FORGE`, zone « forge »)** : 4 salles chacun, une entrée. Les
  images retirées restent dans `images/salles_peintes`.
- Seules les **nouvelles parties** ont le nouvel étage ; les anciennes gardent leur plan, avec les ennemis visibles et la fuite.
- Tests : `tests/test_ennemis_fuite.gd` (nouveau), `tests/capture_forge.gd` (nouveau).

### 2026-12-27 (suite) — Navigation au menu seul, fouille par lieu et barre de bruit

- **Demande de l'utilisateur** : retirer aussi la marche automatique ; salles sans ennemis au départ ; lire la salle pour
  dire où chercher (tonneaux, bibliothèques…), avec réussite (butin), échec (rien) et échec critique (beaucoup de bruit) ;
  chaque fouille fait un peu de bruit, les échecs davantage ; une barre de bruit par salle, pleine = ennemis et combat.
- **À venir** : les ennemis qui viennent si l'on reste trop longtemps (l'utilisateur décrira la mécanique).
- Les actions sont immédiates : le héros reste où il est arrivé (recherche de chemin, trajets, course, « Se cacher » et
  « Repéré ! » retirés de l'exploration). `PresencesSalle` garde le comportement des ennemis, mais l'exploration n'y place plus
  que les personnages, les choses et le boss (immobile, combattu par son option).
- **Lieux à fouiller** : `donnees/lieux_fouille.json`, relevés image par image (161 images, 329 lieux : `meuble` = table de
  butin, `nom` = texte du menu, `x`/`y` = repère au survol). Tables ajoutées à `donnees/fouilles.json` : potager, verger,
  végétation, ossements. S'y ajoutent squelettes, meubles posés dans l'éditeur et râteliers.
- **Valeurs choisies par Claude, à ajuster** (`Fouille.CHANCES_LIEU`, `BRUIT_LIEU`, `BRUIT_MAX`) : réussite 55 % (bruit 10),
  échec 35 % (25), échec critique 10 % (60), barre de 100 ; ouvrir un coffre 10, briser les chaînes d'un prisonnier 60.
  Une réussite donne toujours du butin et vide le lieu ; après un échec on peut réessayer. La première réussite dévoile
  aussi la cache secrète de la salle. Pupitre, butin au sol et objets de quête : sans bruit.
- Bruit et lieux vidés gardés par salle (`bruit`, `lieux_vides`, dans la sauvegarde) ; le bruit ne redescend qu'après le combat.
- **Qui surgit** (`Aventure.ennemis_du_bruit`) : le boss s'il est là, sinon le groupe ou le porteur que l'étage avait placé
  dans la salle, sinon un nouveau groupe de la zone. Fuir fait disparaître les ennemis jusqu'à la prochaine barre pleine.
  La clé du boss passe à la première élite surgie. Chevalier de la mort (sauf quête), geôliers et gobelins pacifiques ne
  se montrent plus. L'élite d'une quête de prisonnier attaque aussitôt.
- **Refuges** (`sans_ennemis` de `donnees/zones.json` : cuisine, bibliothèque, laboratoire) : règle gardée, pas de bruit ni
  d'ennemis. **À confirmer par l'utilisateur.**
- **Sorties** (demande de l'utilisateur) : nommées Haut, Bas, Gauche, Droite, et cliquables dans l'image (`sorties_cliquables`,
  `SallePeinte.zone_sortie`) ; encadrées au survol. Une sortie cachée par la fenêtre ou la mini-carte a un petit bouton à côté.
- **Nom des sorties** : une sortie de côté sur la carte mais peinte au fond de l'image, seule en dehors du bas, s'appelle « Haut »
  (`_nommer_sortie_du_fond`, limité à `PORTES_AU_FOND` depuis le 2026-12-28) ; la carte garde sa vraie direction.
- **Recettes d'armes** : le journal (J) a un onglet « Recettes » (artisan, lieu, salle, prix) et le ramassage d'une recette dit où
  aller. Test au clic : `tests/test_enchantement.gd`.
- `testeur_etage.gd` mesure un jeu où l'on marche parmi les ennemis ; ses durées ne valent plus.
- Tests : `test_options_salle.gd` réécrit, `capture_options.gd`, `test_retour_salle.gd` et trois captures adaptés.

### 2026-12-27 — Fenêtre d'options à la place du déplacement manuel

- **Demande de l'utilisateur** : retirer le déplacement manuel dans les salles ; à la place, une fenêtre propose les
  options : fouiller la salle, aller dans les salles voisines, interagir avec les personnages présents. Première étape.
- `menu_navigation.options_salle` : Fouiller la salle (tout, d'un objet à l'autre, caches secrètes comprises), Parler à…,
  Examiner un corps, Affronter / Aborder des ennemis, actions de la salle (coffre, marchand, lit, escaliers), Se cacher,
  torche et point d'eau si la salle en a, puis une ligne par salle voisine (numéro, visitée ou inconnue). L'option
  survolée est montrée dans la salle par un cercle doré. Choisir une autre option en route change de but ; la même, arrête.
- Le héros marche seul (`SallePeinte.chemin_vers`, puis `pilote`) : portes, discrétion et ennemis en temps réel gardés.
  S'il reste bloqué (zone mal tracée), l'action se fait quand même. **Choix de Claude, à valider.**
- `SallePeinte.commande_manuelle` : clavier et manette ne font plus marcher que dans les bancs d'essai des salles.
- Tests : `tests/test_options_salle.gd` (`-- <part> <parts>`, avec `--fixed-fps 60`), `tests/capture_options.gd`.

### 2026-12-15 — Banc d'essai des salles de la charte d'images (prisons v2)

- **Demande de l'utilisateur** : tester dans Godot, avec son personnage, les 21 salles des 4 prisons générées pour la
  charte d'images (`C:\IA\pont-blender\charte_images`, LoRA + IP-Adapter 0,5, 4 variantes par salle), pour voir comment
  elles rendent quand on s'y déplace.
- `outils/importer_charte.py` : chaque image vient d'un plan en volumes connu (`charte_images\fiches\pv*.json`) et
  d'une caméra connue (plan large / moyen / serré). Tout est calculé sur ce plan, sans détourage : sol praticable
  (y compris derrière les objets ; trous, murs et emprises des objets retirés), obstacles, masque de premier plan au
  pixel (chaque objet posé, avec la ligne de son pied ; murs, voûte et encadrements de portes exclus), taille exacte
  d'un héros de 1,80 m à chaque ligne, portes reliées selon la table `PORTES` (schémas des prisons), départ choisi
  avec la largeur du héros. Contrôle : `C:\IA\pont-blender\essai_charte_godot\<id>.png` et `planche.png`.
- Données : `donnees/essai_charte/<id>_v<n>.json` + `index.json` ; images : `images/essai_charte/<id>/` (`.gdignore`).
  **Hors de `donnees/salles_peintes`** : le jeu ne tire jamais ces salles dans un étage.
- `SallePeinte.lire_salle` : un identifiant avec « / » est lu dans `donnees/<id>.json` (salles des bancs d'essai).
- Banc `tests/essai_charte.tscn` (+ `essai_charte.bat`) ; vérification sans fenêtre :
  `--headless --path . res://tests/essai_charte.tscn -- --verifier` (chaque salle et variante se charge, départ libre,
  point d'arrivée libre devant chaque porte, porte de retour dans la salle voisine) : 21 salles, 0 erreur.
- La cage basse (`pv4_6_cage_basse`) est vue de l'intérieur de la cage : le sol visible est dehors, on n'y marche pas
  (« vue seule » : héros caché, **Entrée** pour sortir vers la passerelle).
- Limite connue : l'image générée ne suit pas toujours le plan (gouffres rendus comme du sol, objets déplacés) ; le
  sol praticable suit le plan, pas l'image (F1 le montre).

### 2026-11-18 — Prototype de la version 3D (projet à part)

- **Demande de l'utilisateur** : une version 3D à la première personne, dans Godot, qui garde le jeu 2D tel quel.
- Projet à part : `..\..\version 3d Godot` (son README décrit tout). Ses dossiers `scripts`, `donnees`, `images`,
  `audio`, `assets_3d`, `scenes` et `outils` sont des **jonctions vers ce projet-ci** : la 3D utilise le même code et
  les mêmes données. **Tout changement ici vaut aussi pour la 3D**, ce qui est voulu. Renommer, déplacer ou casser une
  classe de `scripts/` (Combat, Personnage, Gobelin, Ecrans, écrans menu_combat, menu_sort_depart, ecran_mort...) peut
  casser la 3D.
- Rien n'a été modifié dans ce projet pour le prototype (le premier import du projet 3D a seulement réécrit des
  `.import` à l'identique).

### 2026-11-15 — Karma : bornes × 0,25 à × 1,75 ; pas d'objet maudit

- **Décisions de l'utilisateur** : A élargi (le multiplicateur du butin va de × 0,25 à × 1,75) ; les objets maudits
  sont **retirés** (afflictions au début de chaque combat « bien trop pénibles ») : le mauvais karma baisse seulement
  la qualité des objets (rang, B). Les objets maudits seront conçus plus tard : identifiés chez la bibliothécaire ou
  l'alchimiste, malus passif permanent mais pas rédhibitoire, un bonus qui compense un peu (consignes dans
  `KARMA.md`).
- Retirés : `Karma.chance_maudit`, `maudire`, `afflictions_maudites`, `AFFLICTIONS_MAUDITES`,
  `CHANCE_MAUDIT_PAR_PALIER`, l'affliction en début de combat (`Combat.nouveau`) et la ligne « Maudit » des fiches.
- `test_karma` : bornes, rang en moins au karma −5, pas d'objet maudit.

### 2026-11-15 — Karma et butin : bornes, rang des objets, paliers (A + B + C + D) ; note KARMA.md

- **Note `KARMA.md`** (demande de l'utilisateur) : tout ce qui a été décidé sur le karma, le butin, ce qui reste à
  faire (quêtes) et des idées. Principe rappelé par l'utilisateur : le karma se gagne et se perd **rarement et
  lentement** (±20 n'est pas prévu) ; +1 karma = +5 %, −1 = −5 %.
- **A** : multiplicateur du butin borné entre × 0,5 et × 1,5 (`Karma.BUTIN_MIN`, `BUTIN_MAX`).
- **B** : les armes et équipements gardent leur nombre ; chaque point de karma donne 5 % de chance d'un rang de plus
  (positif) ou de moins (négatif), entre 1 et 6 (`Karma.rang_butin`, `Karma.objet_butin`). Butins (`Fouille.ramasser`),
  corps fouillés, cadeau des pacifiques, squelettes des salles, équipement des élites, coffres des salles bonus.
- **C** : par palier de 5 : **+10 % de chance d'un objet en plus** dans les coffres (`Fouille.ouvrir`, salles bonus)
  et sur les élites (`Karma.chance_objet_en_plus`) ; **10 % de chance qu'une arme ou un équipement trouvé soit maudit**
  (`Karma.chance_maudit`, `Karma.maudire`) : « (maudit) » dans son nom, une affliction (usure, étourdissement,
  brûlure, poison, aveuglement, silence) infligée à son porteur au début de chaque combat (`Combat.nouveau`,
  `Karma.afflictions_maudites`), décrite dans sa fiche. Effet de l'objet maudit : **choix de Claude, à valider**.
- **D** : clés, objets de quête, recettes, or confisqué rendu : jamais touchés par le karma (inchangé, vérifié).
- `test_karma` réparé : il cherchait le Chevalier de la mort à l'étage 1 (il est dans les cryptes depuis le
  2026-11-10) et l'erreur arrêtait **tout le test** ; il tourne de nouveau en entier, avec A, B, C, D (0 échec).

### 2026-11-15 — Le karma multiplie le butin ; viande des loups à la fouille seulement

- **Règle de l'utilisateur** : « la valeur de base indiquée est égale au karma 0, les karmas négatifs ou positifs
  changeront ces valeurs via un multiplicateur comme pour les dégâts. Exemple : 100 pièces d'or avec karma 0,
  karma −5 = 75 pièces d'or. » → `Karma.EFFETS["butin"]` : **±5 % par point**, dans les deux sens
  (`Karma.facteur_butin`) ; avant, seulement +5 % d'or par point positif (`or_gagne`, retiré).
  - Or : tout l'or gagné passe par `Karma.or_gagne`, y compris maintenant un montant fixe réglé dans un butin
    (`Fouille.ramasser`) ; pas l'or confisqué qu'on récupère ni les ventes au marchand.
  - Objets : `Karma.quantite_butin` multiplie le nombre d'objets, la partie décimale tirée au hasard (1 objet à
    karma −5 = 75 % de chance de l'avoir ; à karma +5, 25 % de chance d'en avoir 2). Appliqué aux butins
    (`Fouille.ramasser` : à la mort, à la fouille, au sol, coffres et points de fouille), aux objets des corps fouillés,
    au cadeau des pacifiques, aux squelettes des salles et à l'équipement des élites. Les chances ne changent pas.
  - Rappel dans l'éditeur des ennemis, onglet Butin.
- **Loup** : sa viande ne tombe plus à sa mort, seulement **quand on fouille son corps** (demande de l'utilisateur) :
  les deux viandes de sa liste « butin » (100 % et 50 %) sont passées dans « fouille_par_membre » ; la viande sûre
  ajoutée par le code (ancienne `viande_des_loups`) disparaît. Un loup fouillé donne 1 ou 2 viandes (au karma 0).
- Tests : `test_karma` (karma −5 : 100 pièces → 75, 1 objet → 0,75 en moyenne), `test_commis_dialogues`.

### 2026-11-15 — Le butin du jeu se règle dans l'éditeur des ennemis

- **Demande de l'utilisateur** : « rends le butin du jeu modifiable dans l'éditeur ».
- Ce qui était en dur passe dans `donnees/ennemis.json`, **par sorte**, avec les mêmes valeurs par défaut
  (`DonneesEnnemis.BUTIN_DU_JEU_DEFAUT`, `butin_du_jeu`) :
  - `fouille` : le corps fouillé après le combat, un seul tirage pour le groupe avec la table de son **premier membre**
    (poids rien 50 / or 35 / arme ou équipement 15, or de 10 à 30) ; avant : `Fouille.RESULTATS` et `Fouille.OR`
    (ils servent encore aux squelettes posés dans les salles) ;
  - `fouille_par_membre` : butins (même format que la liste « butin ») tirés pour **chaque membre** de la sorte à la
    fouille ; le loup y a sa viande crue (avant : `Fouille.viande_des_loups`, supprimée) ;
  - `pacifique_tue` (or 2 à 6, potion 10 %, équipement 2 % ; avant `Fouille.CORPS_PACIFIQUE`) et `pacifique_epargne`
    (or 5 à 15, potion 20 %, équipement 5 % ; avant `Rencontres.PACIFIQUES_EPARGNES`), table du premier membre ;
  - `elite_objet` : chance (%) qu'une élite lâche un équipement à sa mort (100 %, avant toujours).
- Éditeur, onglet Butin : sous la liste « à sa mort », ces réglages (créatures : fouille et par membre seulement).
  `Fouille.cadeau`, `Fouille.butins_par_membre`, `DonneesEnnemis.sorte_du_groupe`.
- Tests : `test_outil_perspective` (valeurs par défaut, fouille à 500 pièces, potion par membre, cadeau des pacifiques
  réglés), `test_commis_dialogues` (viande des loups : « 2 × Viande crue »).

### 2026-11-15 — Outil de perspective, taille des ennemis, butin du jeu dans l'éditeur

- **Demandes de l'utilisateur** : « un outil pour mieux gérer les perspectives des ennemis et du personnage dans les
  salles. Dans certaines salles, le personnage marche très longtemps pour faire quelques mètres et les distances ou la
  taille du personnage et des ennemis ne sont pas raccord avec la salle » ; « pouvoir modifier la taille des ennemis
  dans l'éditeur » ; « une indication du butin des ennemis : sur la plupart, le butin est vide dans l'éditeur alors
  que ce n'est pas le cas en jeu ».
- **Couche « Perspective » de l'éditeur des salles** (touche V, menu Couche ; `scripts/outils/outil_perspective.gd`) :
  - des **règles** à gauche de l'image, une par point de `table_hauteur` : glisser le pied change la profondeur, glisser
    la tête change la taille du héros à cette profondeur ; clic ailleurs : nouvelle règle ; clic droit : la retirer ;
  - une rangée de héros du bas au haut du sol, et à la souris **le héros et l'ennemi choisi** à leur taille (taille de
    l'éditeur des ennemis comprise) ;
  - panneau : vitesse du héros, vitesse en profondeur de près (`compression_profondeur`) et **au fond**
    (`compression_min`, nouveau, réglable par salle ; `SallePeinte.COMPRESSION_MIN` = 0,25 par défaut : c'est lui qui
    fait marcher longtemps au fond) ; taille du héros près et au fond, **largeur et profondeur du sol en mètres**
    (héros = 1,75 m) et **temps pour traverser** le sol en marchant et en courant ;
  - Tab pour marcher et essayer tout de suite, Ctrl+Z, « Revenir à la perspective enregistrée ».
  - Une perspective retouchée est enregistrée avec la salle et dans `outils/zones_manuelles/<id>.json` ;
    `outils/detourer_sols.avec_perspective` (importeurs) et `outils/mesurer_perspective.py` la respectent.
- **Taille des ennemis** (éditeur des ennemis, onglet Ennemis, en %) : clé `taille` de `donnees/ennemis.json`
  (`DonneesEnnemis.taille_de`), appliquée dans les salles (`PresencesSalle._gobelin`) et en combat
  (`MenuCombat.echelle_ennemi`), en plus de l'agrandissement des élites et des boss.
- **Butin du jeu dans l'éditeur** (onglet Butin ; devenu réglable le même jour, voir plus haut) : section « Aussi en jeu », calculée depuis les valeurs du code :
  fouille du corps (rien 50 %, 10 à 30 pièces d'or 35 %, arme ou équipement 15 %), groupe pacifique, objet garanti
  de l'élite, porteur, boss, viande des loups à la fouille (en plus de la viande de leur liste : un loup donne donc 2 ou
  3 viandes).
- Test : `tests/test_outil_perspective.gd` (règles, annulation, vitesse au fond, panneau, taille, butin du jeu) ;
  capture `tests/captures/73_couche_perspective.png`.

### 2026-11-15 — Qualité « épique » au rang 5 ; conversion de dégâts des objets

- **Demande de l'utilisateur** : la qualité du rang 5 s'appelait « unique », comme les effets uniques ; elle devient
  **épique** (`GenerationObjets.QUALITES`). Qualités : médiocre, commun, précieux, rare, épique, légendaire. Les objets
  déjà trouvés gardent leur nom.
- **Conversion de dégâts** (décisions de l'utilisateur) : remplace les six effets uniques « ajout de dégâts »
  (brasier, orage, bourreau, givre, ténèbres, tempête), qui ne couvraient ni l'arcane ni le chaos et ajoutaient peu.
  Un effet convertit une part des dés d'**un** type en **un** autre type : 6d2 tranchants à 50 % → 3d2 tranchants +
  3d2 de feu. Types : tranchant, perforant, contondant, feu, froid, foudre, ombre, chaos, arcane, et brut à l'arrivée
  seulement, **25 % au plus** (« trop puissant »). Part : 25, 50, 75 ou 100 %, une chance sur quatre chacune, **pas
  liée au rang** (« un marteau qui devient perforant contre les squelettes n'est pas une bonne chose »). Option C :
  calcul comme avant (la force reste la caractéristique d'une épée convertie en feu), conversion juste avant
  d'envoyer les dégâts ; arrondi au plus proche, au moins 1 dé. Les talents « ajout » du sphérier ne changent pas.
  Test : `tests/test_conversion_degats.gd`.
- **Gardé** : les noms des altérations (malédiction comprise). Les effets défensifs sont à revoir plus tard.
- **Chevalier de la mort** : quand un combat l'attirait depuis l'autre niveau alors qu'il était déjà sur l'escalier,
  il entrait chez le héros sans savoir qu'il le cherchait (`attirer` efface « but », seul « but_niveau » restait).
  `avancer_chasseurs` compte maintenant les deux. Révélé par `test_chevalier_niveaux` (1 graine sur 6 échouait).
- **Tests de porte2** (`test_coffres_fouilles`, `test_butin_pose`, `test_editeur_zones`) : ils vident d'abord la salle
  de ce que l'utilisateur y a posé (coffre, squelettes interdits ; `tests/porte2_vide.gd`, copie de secours
  « .avant_test » le temps du test), puis la remettent comme avant.

### 2026-11-15 — Héros assombri quand il est caché

- **Demande de l'utilisateur** : « que le personnage soit assombri quand il est caché pour permettre au joueur de
  comprendre qu'il est caché ». Quand `SallePeinte.heros_cache()` est vrai (cachette, derrière le premier plan,
  immobile dans l'ombre : les cas de « Caché » à l'écran), le sprite du héros passe en 0,25 s à `TEINTE_CACHE`
  (0,1 ; 0,1 ; 0,13 et 85 % d'opacité : « assombris encore un peu et ajoute une très légère transparence » ; 0,42 puis 0,18 avant) ; son ombre au sol ne change pas.
  Capture : `tests/capture_heros_cache.gd` (74_heros_visible, 75_heros_cache).

### 2026-11-15 — Grandes salles animées

- **Demande de l'utilisateur** : brancher les salles animées de « C:\ia image\Salle de donjon\grande salle » au jeu.
  Cinq vidéos (768 × 512, 24 i/s, 20 à 27 s), reconnues par l'image de leur dossier (empreinte md5) : 01 → grande8,
  02 → grande9, 03 → grande10, 04 → grande1, 05 → grande6. Converties en Theora (`images/salles_peintes/grandeN/
  decor.ogv`) et ajoutées aux .json (`decor_video`) par `python outils/importer_grandes_salles.py --videos`, qui ne
  touche pas aux zones (retouches de l'éditeur gardées) ; table `VIDEOS` de l'outil. Le moteur les lisait déjà : la
  vidéo remplace l'image fixe dès sa première image, en exploration comme en combat.
- La caméra ne bouge pas dans les vidéos (écart moyen à l'image fixe < 2/255 à 0, 10 et 19 s) : sol, sorties et
  premier plan restent alignés.
- **Plus net** (« comment on peut les rendre plus nettes ? », solution A validée) : on garde l'image agrandie par IA
  (`fond_hd`, 1152 × 768) et on n'y ajoute que ce qui bouge : la différence entre la vidéo (768 × 512) et l'image
  fixe d'origine (`SallePeinte.materiau_mouvement`, shader `SHADER_MOUVEMENT`). Seuls 3 à 8 % des pixels bougent
  (particules, rayons, flammes). Petites différences ignorées (`SEUILS_MOUVEMENT`, compression de la vidéo) ; ce qui
  s'assombrit ne compte que pour un cinquième (`part_negative`), sinon les particules peintes dans l'image fixe
  creusaient des taches sombres. Les particules de l'image fixe restent donc visibles, immobiles, sous celles de la
  vidéo. Aussi en combat : il dessine maintenant l'image nette des grandes salles (avant, l'image 768 × 512), avec le
  mouvement (matériau de la couche du fond). Les salles sans `fond_hd` gardent la vidéo seule.
- Capture : `tests/capture_grandes_animees.gd` (76_grandeN_animee, 77_combat_grande9_anime).

### 2026-11-15 — Outil : animer les salles avec Grok Bot

- **Demande de l'utilisateur** : un outil qui regarde toutes les salles non animées, demande à Grok Bot (application
  de bureau) de les animer une par une (surtout les flammes et les particules), compare chaque résultat aux salles de
  référence avant de le valider, et lui demande de recommencer sinon.
- `outils/animer_salles_grok.py` : inventaire (141 salles sans `decor_video` le 2026-11-15, toutes 768 × 512) ; pour
  chacune, copie de l'image fixe dans `C:\ia image\Salle de donjonnimations_grok\<id>\`, message écrit dans la
  fenêtre « Grok Bot » (premier plan, clic dans la zone de saisie à `SAISIE_BAS` px du bas, coller, Entrée ; captures
  avant/après dans `captures\`), attente de `<id>_essaiN.mp4` (relance après 40 min), jugement, planche de contrôle
  `_controle.png` ; validée : Theora dans `images/salles_peintes/<id>/decor.ogv` + `decor_video` au .json ; refusée :
  Grok reçoit les raisons et recommence (3 essais, puis « échec »). État : `etat.json`, journal : `journal.txt`.
  Commandes : `--liste`, `--calibrer`, `--simuler`, `--une ID`, `--filtre`, `--max`, `--evaluer ID`, `--rebrancher`.
- `outils/qualite_animation.py` : mesures d'une animation contre son image fixe (taille, durée, images/s, caméra fixe,
  part qui bouge, morceaux en mouvement, scintillement, flammes qui bougent, raccord de la boucle, netteté) ; bornes
  tirées des 5 grandes salles animées (`references_animation.json`). Vérifié : les 5 références passent ; une vidéo
  immobile, zoomée, floue, qui clignote ou trop courte est refusée pour la bonne raison. Flammes repérées sur l'image
  fixe : petites taches claires et orangées à cœur presque blanc (pas les tapis rouges au soleil).
- Grok Bot doit avoir la conversation « animateur de salle 2d » ouverte : l'outil écrit dans la conversation affichée.
- **Vidéos en grand** (« que les images soient grandes pour éviter d'avoir à les remodifier par la suite ») : Grok
  reçoit l'image agrandie par IA en 1536 × 1024 (`TAILLE_DEMANDEE`, Swin2SR comme les `fond_hd`, faite une fois :
  `<id>_1536x1024.png`) et doit rendre une vidéo de cette taille (refusée sinon) ; l'original reste dans
  `animations_grok\<id>\`, le jeu reçoit une copie en 1152 × 768 (`TAILLE_JEU`, la taille des images nettes).
- `--dossier "C:\ia image\Salle de donjon\couloire\couloir livre"` : seulement les salles dont l'image d'origine
  (champ `source`) vient de ce dossier (ici couloir_livre01 à 37) ; l'utilisateur veut commencer par celles-là.

### 2026-11-15 — Une compétence est la même pour tout le monde ; repos et salles piège retirés

- **Demande de l'utilisateur** : « que l'éditeur de compétence ne fasse pas de distinction entre le héros et les
  ennemis. Cela crée de la confusion. Une compétence est telle qu'elle est, pour tout le monde. S'il y a des
  différences, tu peux juste faire une autre compétence », par exemple une copie « mineur ».
- **Une seule table de dés** : `Formules.DES_COMPETENCES` remplace `DES_HEROS` et `DES_ENNEMIS`. Le « palier plus
  bas » des ennemis (`PALIERS_DES`, `palier_inferieur`, `des_reduits`) est supprimé. `PV_CIBLE_ENNEMIS` devient
  `PV_CIBLE_COMPETENCES` et vaut pour tous. Le champ `des_degats_ennemis` (ajouté plus tôt le même jour) est retiré :
  l'éditeur n'a plus qu'un réglage « Dés » par type.
- **Copies « mineur »** pour les 5 compétences que les ennemis avaient en version plus faible : **Coup d'épée mineur**
  4d2, **Coup de lance mineur** 4d2, **Boule de feu mineure** 5d2, **Givre mineur** 5d2, **Éclair mineur** 4d3
  (le héros garde 6d2, 6d2, 8d2, 8d2, 6d3). Une copie est une entrée de `competences.json` ou `sorts.json` avec
  `"copie_de"` (`Competences.originale`) : elle reprend les corrections de base et le palier de l'originale, a ses
  propres dés, et un sort copié n'entre pas dans le grimoire du héros. `ennemis.json`, les compétences et l'IA par
  défaut, les attaques de secours et les anciennes listes des gobelins sont passés sur ces copies.
- Vérifié par un instantané avant/après : chaque sorte d'ennemi et le héros lancent exactement les mêmes dés qu'avant.
- **Repos** : il ne renforce plus les futurs ennemis (`Ennemis.bonus_ennemis`, `bonus_globaux` et `compteur_repos`
  supprimés ; l'ancienne valeur des sauvegardes est ignorée). Le repos dans un lit rend toujours PV et mana.
- **Salles piège supprimées** (`Donjon.salle_piege`, `CHANCE_PIEGE`, pictogramme et légende de la carte, cause de mort
  « Tué par un piège »). Les meubles piégés des fouilles restent.

### 2026-11-15 — Plus d'or multiplié par l'étage

- **Constat de l'utilisateur** : un ennemi lui a donné plus de 1000 pièces d'or, dans plusieurs parties. Cause : l'or
  était multiplié par `donjon.salle_actuelle[0]`, qui est le **numéro du niveau** et non un étage : 101 dans les
  cryptes, 102 et 103 dans la bibliothèque et le laboratoire. Fouiller un corps de squelette y donnait 1010 à 3030
  pièces au lieu de 10 à 30.
- **Décision de l'utilisateur** : plus de multiplicateur d'or par étage, l'or de l'étage 1 partout. Il n'y aura pas
  d'autre étage que le 1 (le jeu n'est plus un roguelike mais un RPG à progression lente). Les cryptes et les autres
  niveaux à part gardent leur numéro.
- Retiré dans : `Fouille` (corps, corps de pacifique, meubles, butin d'or sans quantité), `Aventure` (bourse d'une
  cachette), `Rencontres.epargner_pacifiques`, `SallesBonus.contenu_coffre` (× `Objet.compteur_etage_objet`).
- Test : `test_fouille` (l'or d'un squelette fouillé à l'étage 3 reste entre 10 et 30).

### 2026-11-15 — Les dégâts des ennemis sont ceux de leurs compétences dans l'éditeur

- **Question de l'utilisateur** : pourquoi le guerrier squelette frappe toujours sous 7 alors qu'il « est censé avoir
  6d2 » ? Réponse : il lançait **4d2** (4 à 8, moins l'armure), des dés fixes codés dans `Creatures.SORTES` (`des_fixes`)
  qui passaient avant tout ; l'éditeur affichait les 6d2 **du héros** pour le Coup d'épée, et les dés des ennemis
  (`Formules.DES_ENNEMIS`, ou ceux du type un palier plus bas) n'y étaient visibles que dans une bulle d'aide.
- **Demande** : « fais en sorte que l'éditeur modifie réellement ses dégâts ; que les dégâts des ennemis soient ceux de
  leurs compétences dans l'éditeur ».
- **Éditeur (onglet Compétences)** : chaque type de dégâts a maintenant **deux dés toujours réglables**, préremplis avec
  les dés réellement joués : **Héros** (champ `des_degats`) et **Ennemis** (nouveau champ `des_degats_ennemis`).
  La case « dés réglés » (un seul dé pour les deux) est supprimée : `des_degats` ne vaut plus que pour le héros
  (`Formules.des_competence`). Une nouvelle compétence (copie) reprend les dés de sa base. **Onglet Ennemis** : chaque
  compétence connue affiche les dés qu'il lance (« — 6d2 tranchant »).
- **Créatures** : plus de dés fixes. L'attaque de chaque créature est **sa propre compétence** (ajoutées à
  `donnees/competences.json`, copies du Coup d'épée) : **Morsure** (loup, 4d2 perforant), **Épée rouillée**
  (squelette, 4d2), **Épée longue rouillée** (guerrier squelette, **6d2**, la valeur attendue par l'utilisateur),
  **Lame ébréchée** (squelette invoqué, 3d2) ; mage et élémentaliste squelettes : **Coup de bâton** (2d2 contondant,
  comme avant). `Creatures.creer` donne exactement les compétences de l'éditeur ; `donnees/ennemis.json`,
  `DonneesEnnemis.COMPETENCES_DEFAUT`/`IA_DEFAUT` et `Ennemis.ATTAQUES_DE_SECOURS` mis à jour. Le Coup d'épée reste aux
  gobelins (4d2) : le modifier ne touche plus les squelettes.
- **Seule exception** : le Chevalier de la mort (hors éditeur) garde ses dés fixes (`Aventure.CHEVALIER`).
- Tests : `test_degats_editeur` (dés héros/ennemis séparés, affichage et réglage dans l'éditeur), `test_squelettes`
  (guerrier 6d2, dés réglés joués, loup Morsure), `test_editeur_ennemis` adaptés ; 0 échec sur les tests des ennemis,
  dégâts, aventure, cryptes et zones.

### 2026-11-11 — Butin au hasard selon le meuble

- **Demande de l'utilisateur** : « ajoute le butin au hasard pour le moment selon la sorte de meuble ; fais attention
  à ne pas être trop généreux ».
- **Effet** : un point de fouille « au hasard » tire **une** ligne de la table de son meuble (`donnees/fouilles.json`,
  poids sur 100, valeurs de Claude à ajuster) ; elle s'ajoute au contenu réglé à la main. Mesuré sur 2000 fouilles :
  rien 63 % (bibliothèque), 53 % (tonneau), 45 % (caisse de nourriture), 59 % (alchimie), 54 % (forge), 67 %
  (débris), 60 % (divers) ; or moyen par fouille 0 à 0,7 pièce ; recettes environ 4 % en bibliothèque (enchantement
  surtout), alchimie et forge (recette de l'artisan du lieu, une que le héros ne connaît pas). Le reste : objets du
  catalogue bon marché qui vont avec le meuble (légumes dans un tonneau, herbes et champignons chez l'alchimiste,
  métal rouillé à la forge, bout de tissu dans les débris…), une potion rare chez l'alchimiste.
- **Éditeur** : case « Butin au hasard selon le meuble » (cochée d'office pour un nouveau point de fouille, qui n'a
  alors aucun objet réglé à la main) ; résumé « Tonneau — Fouiller : au hasard ».
- **En passant** : une recette ramassée disait « L'armurier saura s'en servir » ; maintenant « Le forgeron »,
  « L'alchimiste », « L'enchanteresse » (`AmeliorationsArmes.apprendre`, qui sait aussi tirer la recette d'un seul
  artisan).
- Fichiers : `donnees/fouilles.json` (nouveau), `fouille.gd` (`tirer_selon_meuble`), `editeur_zones.gd`,
  `ameliorations_armes.gd`, `tests/test_coffres_fouilles.gd` (tables mesurées : souvent rien, peu d'or, recettes
  rares, objets existants). Tests : `test_coffres_fouilles`, `test_ameliorations_armes`, `test_butin_pose`,
  `compiler_tout` : 0 échec.

### 2026-11-11 — Sortes de meuble des fouilles ; forgeron, alchimiste, bibliothécaire et leurs aides

- **Demandes de l'utilisateur** : (1) pour les points de fouille, un paramètre « quel type d'objet c'est censé être » :
  bibliothèque, tonneau, caisse de nourriture, fournitures d'alchimie, fournitures de forge, débris, divers ; (2)
  ajouter la bibliothécaire et son assistante, l'alchimiste et son apprenti, le forgeron et son apprenti (images dans
  `C:\ia image\ennemis`). Décisions de l'utilisateur : le forgeron **remplace l'armurier** ; la mage (cape sombre,
  bâton) donne son image à l'enchanteur, devenu **enchanteresse**.
- **Fouilles** : choix « Sorte de meuble » dans le panneau des points de fouille (éditeur, couche Fouilles), montré
  dans l'éditeur (« Tonneau — Ouvrir : Oignon »). Dans le jeu : « Fouiller la bibliothèque (E) », « Ouvrir le tonneau
  (E) », « Vous fouillez la bibliothèque… » ; « Divers » garde le texte court. La sorte ne change pas encore le
  contenu (il reste celui réglé à la main).
- **Personnages** : `outils/importer_artisans.py` détoure les 7 images (rembg) → `images/pnj/artisan_<role>.png`,
  dessinées en image fixe qui respire (`PresencesSalle.image_artisan`), à la place des silhouettes de couleur.
  Places (`Aventure.COMMIS`, vérifiées sur le sol) : forgeron + apprenti à la forge, alchimiste + apprenti dans la
  salle des cornues, bibliothécaire + assistante dans le vestibule de la bibliothèque, enchanteresse dans la salle
  de lecture. Les quatre nouveaux parlent seulement (dialogues `commis_<rôle>`, écrits par Claude, modifiables).
- **Textes accordés aux images** : « Forgeron » (nom, présentation, fin, « améliorations du forgeron »), « Un
  alchimiste » (une alchimiste avant), « Enchanteresse » ; « Recette de forge (1dN) » au lieu de « Recette
  d'armurier » (l'ancien nom marche encore dans les butins) ; fiche d'arme « Forgeron : +… », liste « forge N/3 ».
- Fichiers : `fouille.gd`, `editeur_zones.gd`, `menu_navigation.gd`, `aventure.gd`, `presences_salle.gd`,
  `ameliorations_armes.gd`, `rencontres.gd`, `donnees/dialogues.json`, `outils/importer_artisans.py`,
  `images/pnj/artisan_*.png`. Tests : `test_coffres_fouilles` (sorte de meuble), `test_ameliorations_armes`
  (images, dialogues, les 7 posés dans les donjons générés, recette de forge), `test_niveaux_blocs`, `test_blocs`,
  `test_aventure`, `compiler_tout` : 0 échec.

### 2026-11-11 — Éditeur de salle : coffres et points de fouille

- **Demande de l'utilisateur** : deux fonctions dans l'éditeur de salle, une pour poser des coffres (le visuel arrive
  bientôt), une pour mettre l'option « Fouiller » ou « Ouvrir » à un endroit indiqué ; les deux avec un butin.
- **Éditeur** (`scripts/outils/editeur_zones.gd`) : couches **Coffres** (touche C, carrés orange) et **Fouilles**
  (touche F, losanges verts), aussi dans le menu Couche. Clic : poser ; clic dessus : choisir ; glisser : déplacer ;
  clic droit : retirer ; Ctrl+Z, Ctrl+S comme ailleurs. Le panneau de droite montre l'action proposée (points de
  fouille : « Fouiller (E) » ou « Ouvrir (E) »), le **contenu** (liste d'objets, boutons Ajouter un objet / Retirer
  l'objet) et les réglages de l'objet choisi (mêmes que le butin au sol : or, potion, arme, équipement, divers,
  nourriture, ingrédient, recette, nombre, rang). Un coffre posé reçoit un premier objet réglé comme le dernier.
- **Jeu** : le coffre s'affiche avec une **image provisoire** (`images/objets_salles/coffre.png`, dessinée par Claude)
  et arrête le héros ; le point de fouille est invisible (le meuble est peint dans l'image). À portée : « Ouvrir (E) »
  ou « Fouiller (E) » ; E donne tout le contenu en une fois, une seule fois par salle du plan (`Fouille.ouvrir`) ;
  un coffre ouvert s'assombrit, un point fouillé n'est plus proposé. Les poses ajoutées ou retirées après une
  sauvegarde suivent l'éditeur (`Fouille._ajouter_poses`).
- **Retouche du panneau du butin** : en passant de l'or à un autre type (ou l'inverse), le nombre repart de 0 (avant,
  « 40 pièces d'or » changé en potion donnait 40 potions) ; vaut aussi pour l'onglet Butin.
- **Pour la vraie image du coffre** : remplacer `images/objets_salles/coffre.png` (fond transparent, coffre posé sur le
  bas de l'image) ; sa taille à l'écran est `SallePeinte.TAILLES["coffre"]` (0,42 hauteur de héros).
- Fichiers : `editeur_zones.gd`, `fouille.gd`, `salle_peinte.gd`, `menu_navigation.gd`, `images/objets_salles/coffre.png`,
  nouveau `tests/test_coffres_fouilles.gd`. Tests : `test_coffres_fouilles`, `test_butin_pose`, `test_editeur_zones`,
  `test_butin`, `compiler_tout` : 0 échec.

### 2026-11-10 — Le chevalier prend l'escalier du chemin le plus court

- **Demande de l'utilisateur** : remplacer « l'escalier le plus proche du combat » par le chemin le plus court au total.
- **Effet** : il compte les salles jusqu'à chaque escalier plus les salles de sa sortie jusqu'au combat, et prend le
  plus court (à égalité, celui qui débouche le plus près du combat). Il ne traverse plus tout l'étage pour gagner deux
  salles de cryptes. Exemples du test : 49 s dans les deux sens (combat sur l'étage, chevalier au milieu des cryptes ;
  combat au milieu des cryptes, chevalier sur l'étage près d'un escalier), au lieu de 49 s et 7 min 9 s.
- **Code** : `Aventure.prochaine_salle` (branche « but_niveau »). Tests : `test_chevalier_niveaux`, `test_aventure`,
  `test_chasseurs_libres` : 0 échec.

### 2026-11-10 — Le chevalier vise l'escalier le plus proche du combat

- **Demande de l'utilisateur** : qu'il vise l'escalier le plus proche du combat (avant : le plus proche de lui).
- **Effet** : il choisit l'escalier dont la sortie est la plus près de la salle du combat, de l'autre côté ; à
  égalité, le plus proche de lui. Exemples du test : combat sur l'étage, chevalier au milieu des cryptes → 49 s
  (avant : 7 min 9 s) ; combat au milieu des cryptes, chevalier sur l'étage → 7 min 9 s (avant : 49 s), car
  l'escalier qui débouche à 1 salle du combat est à l'autre coin de l'étage, et il le préfère à celui d'à côté qui
  débouche à 3 salles.
- **Code** : `Aventure.prochaine_salle` (branche « but_niveau »). Test : `test_chevalier_niveaux.gd`, 0 échec ;
  `test_aventure`, `test_chasseurs_libres` : 0 échec.

### 2026-11-10 — Le Chevalier de la mort entend les combats depuis l'autre niveau

- **Demande de l'utilisateur** : qu'un combat appelle le chevalier même s'il est sur l'autre niveau (cryptes ↔ étage).
- **Effet** : au début d'un combat, le chevalier qui est sur l'autre niveau va à l'escalier le plus proche qui mène
  au niveau du héros, le prend, puis marche jusqu'à la salle du combat (à sa vitesse normale, sans saut). Exemples
  du test : combat au milieu des cryptes, chevalier sur l'étage près d'un escalier → arrivé en 49 s ; combat sur
  l'étage, chevalier au milieu des cryptes → 7 min 9 s (l'escalier le plus proche de lui ne mène pas forcément près
  du combat). Rien ne change pour un combat dans la bibliothèque ou le laboratoire (il n'y va pas).
- **Code** : `Aventure.attirer` donne « but_niveau » [niveau, salle] au chevalier des autres niveaux ;
  `Aventure.prochaine_salle` le mène à l'escalier, puis vers la salle une fois de l'autre côté.
- **Tests** : `test_chevalier_niveaux.gd` complété (6 donjons, combat sur l'étage puis dans les cryptes : il arrive
  dans la salle du combat et sait où est le héros) ; `test_aventure`, `test_chasseurs_libres`,
  `test_prisons_cryptes` : 0 échec.

### 2026-11-10 — Le Chevalier de la mort peut sortir des cryptes

- **Demande de l'utilisateur** : « fais en sorte qu'il puisse sortir des cryptes ».
- **Effet** : pour le chevalier, chaque escalier entre les cryptes et l'étage est une sortie comme une autre ; il le
  prend au hasard en errant (sur 24 h simulées : 42 sorties des cryptes, 36 retours, environ une sortie toutes les
  35 min). Il marche maintenant **même quand le héros est sur l'autre niveau**, et il entre dans la salle du héros par
  l'escalier s'il arrive de l'autre niveau. S'il poursuit le héros, il peut le suivre dans l'escalier (même chance que
  par une porte, `CHANCE_SUIVRE`). Il ne va ni dans la bibliothèque ni dans le laboratoire (choix de Claude, à
  valider). Les geôliers et les autres ennemis ne changent toujours pas de niveau.
- **Code** : `Aventure.PASSE_NIVEAUX`, `niveau_du_chevalier`, `lien_niveau`, `autre_niveau` ; une salle d'un autre
  niveau s'écrit « niveau/salle » ; `prochaine_salle`, `changer_de_salle` prennent le niveau ; `avancer_chasseurs`
  fait aussi marcher le chevalier des autres niveaux ; `PlanSalles.sortie_vers` renvoie la sortie du passage ;
  `menu_navigation._changer_de_niveau` (le chevalier qui poursuit peut suivre).
- **Tests** : nouveau `test_chevalier_niveaux.gd` (6 parties de 4 h simulées : il part des cryptes, en sort, y
  revient, entre chez le héros par l'escalier ; jamais bibliothèque ni laboratoire ; geôliers sur l'étage).
  `test_aventure`, `test_prisons_cryptes`, `test_passage_cryptes`, `test_zones`, `test_chasseurs_libres`,
  `test_grands_etages` : 0 échec. `test_geoliers_secteurs` : échecs déjà là sans ce changement (« le geôlier 4
  parcourt au moins 10 salles », selon le tirage ; le test place encore le héros dans la bibliothèque, qui n'est plus
  sur l'étage).

### 2026-11-10 — Le Chevalier de la mort commence au milieu des cryptes

- **Demande de l'utilisateur** : le Chevalier de la mort commence toutes les parties au milieu des cryptes.
- **Effet** : à chaque nouvelle partie, il part de la salle centrale du niveau des cryptes (même calcul que pour
  l'étage, `Aventure.centre_etage`). L'étage 1 n'a plus de chevalier au départ ; ceux ajoutés par la colère (karma)
  restent sur l'étage. Les parties déjà commencées ne changent pas. (Il ne pouvait pas encore sortir des cryptes :
  voir l'entrée suivante.)
- **Code** : `Aventure.preparer_etage` marque le chevalier de départ (« depart ») ; `_preparer_niveau_unique` le
  déplace au milieu des cryptes quand elles sont créées (l'étage 1 est peuplé avant elles).
- **Tests** : `test_prisons_cryptes` vérifie le chevalier au milieu des cryptes et absent de l'étage ; il accepte
  aussi tous les squelettes (guerrier, mage, élémentaliste) de `zones.json`, qui le faisaient échouer ;
  `test_aventure` adapté (l'étage 1 n'a plus de chevalier, la poursuite se teste sur l'étage 2).

### 2026-11-10 — Bibliothèque et laboratoire d'alchimie en niveaux à part

- **Demande de l'utilisateur** : « on va tricher un peu » : la bibliothèque et le laboratoire d'alchimie sont séparés
  du reste du donjon comme les cryptes, chacun dans son propre niveau (102 et 103), et chaque porte qui y mène est
  marquée comme celle des cryptes.
- **Étage** : les deux blocs n'y sont plus posés (`BlocsSalles.blocs_de_l_etage`, seule la cuisine-jardin reste). À
  la place, 5 salles ordinaires de l'étage reçoivent un passage (2 vers la bibliothèque, 3 vers le laboratoire, une
  par entrée du bloc), écartées d'au moins 5 cases du départ et entre elles (choix de Claude, à valider).
- **Niveaux** : `Donjon.generer_niveaux_blocs` crée le niveau de chaque bloc (salles, liens, images du bloc) ;
  chaque entrée est un passage vers sa salle de l'étage, et inversement. Préparation comme les cryptes
  (`Aventure._preparer_niveau_unique`), qui pose maintenant aussi les commis (enchanteur, armurier, alchimiste).
- **Textes** : « Vous entrez dans la bibliothèque. », « Vous revenez dans le donjon. » ; bandeau et titres des
  cartes selon le niveau (`Donjon.titre_niveau`, `Donjon.titre_carte`).
- **Anciennes sauvegardes** : leurs blocs restent sur l'étage tels quels ; une nouvelle partie a les niveaux à part.
- Tests : nouveau `tests/test_niveaux_blocs.gd` (10 donjons : niveaux complets, passages dans les deux sens, salles
  ordinaires, aucun ennemi, 3 artisans posés) ; `test_blocs.gd` vérifie les deux blocs dans leur niveau.
- Fichiers : `blocs_salles.gd`, `donjon.gd`, `generateur_etage.gd`, `aventure.gd`, `menu_navigation.gd`,
  `carte_complete.gd`, `tests/test_blocs.gd`, `test_zones.gd`, `test_grands_etages.gd`,
  `tests/test_niveaux_blocs.gd` (nouveau). Un étage passe d'environ 170 à environ 121 salles (115 à 128).
- **Non lié** : `test_prisons_cryptes.gd` refusait encore les guerriers squelettes dans les cryptes (corrigé le jour
  même, voir « Le Chevalier de la mort commence au milieu des cryptes »).

### 2026-11-10 — Blocs refaits d'après les portes retracées par l'utilisateur

- **Cause** : l'utilisateur a retracé les portes de toutes les salles (portes aberrantes retirées, portes ajoutées là
  où il peut y en avoir). Les liens de `BlocsSalles.BLOCS` désignant les portes par leur numéro, ils visaient des
  portes disparues ou décalées : la bibliothèque et le bloc cuisine-jardin ne se construisaient plus (erreurs
  `blocs_salles.gd:272`), d'où l'absence de l'enchanteur, des commis de cuisine et de ces deux blocs.
- **Les trois blocs sont réassemblés** (cuisine et jardin, bibliothèque, laboratoire) par un programme de Claude qui
  essaie des milliers d'assemblages porte à porte et garde celui qui a le moins d'exceptions, les ailes groupées
  et une emprise de 7 × 9 cases au plus (place d'un bloc contre un côté de l'étage). Le début reste fixe : salle à
  manger → cuisine → réserve → celliers et entrée du potager ; vestibule de la bibliothèque et couloir des fioles du
  laboratoire en entrée au sud. Positions, miroirs, liens et entrées ont changé (plans dans `blocs_salles.gd`).
- **Exceptions « par le bas »** (5e élément du lien, vérifiées par `test_blocs.gd`) : on entre dans la salle par sa
  porte du bas. Le jardin n'en a aucune (en dehors des deux celliers, déjà acceptés). La bibliothèque en a **3** et le
  laboratoire **7** : c'est le minimum possible avec leurs portes, car il n'y a pas assez de portes du fond et de côté
  pour tout relier autrement (bibliothèque : 13 liens nécessaires, 10 cohérents au plus ; laboratoire : 35 pour 28).
  Pour en enlever, il faut ajouter des portes du fond ou de côté dans ces salles, puis relancer l'assemblage.
- **Entrées** : cuisine (bas de la salle à manger, fond du verger de l'est, bas du cœur du verger), bibliothèque (bas
  du vestibule et de la galerie ouest), laboratoire (bas du couloir des fioles, de l'étude haute et de la salle de
  cuisson).
- **Les noms ne suivent plus forcément la carte** (la « galerie ouest » peut être à l'est...) : noms à revoir si besoin.
- **Après chaque retouche de portes** : `tests/test_liens_blocs.gd` (nouveau) signale tout lien vers une porte qui
  n'existe plus ; l'assemblage se refait avec `outils/exporter_portes_blocs.gd`, `outils/assembler_blocs.py` et
  `outils/ecrire_plans_blocs.py` (mode d'emploi en tête de `assembler_blocs.py`).
- Fichiers : `scripts/logique/blocs_salles.gd`, `tests/test_blocs.gd` (exceptions marquées), `tests/test_liens_blocs.gd`,
  `outils/exporter_portes_blocs.gd`, `outils/assembler_blocs.py`, `outils/ecrire_plans_blocs.py` (nouveaux).

### 2026-11-09 — Améliorations des armes : armurier, alchimiste, enchanteur

- **Trois nouveaux PNJ** qui améliorent les armes (règles dans « Règles du jeu ») : l'armurier (dés du type de
  l'arme, attaques de l'arme), l'alchimiste (poison et éléments, attaques de l'arme ; poison 1d4 au plus),
  l'enchanteur (éléments, sorts seulement). Dés 1d2, 1d3, 1d4, 1d6 ; 3 améliorations d'armurier + 3 en tout chez
  l'alchimiste et l'enchanteur. On leur parle avec E : choisir une arme, puis une recette connue, payer.
- **Recettes à trouver** : nouvelle catégorie de butin « Recette » (éditeur de zones et éditeur des ennemis) ; lue
  au ramassage, connue pour toute la partie.
- **Dégâts** : les dés s'ajoutent seulement à la bonne compétence (Coup d'épée prend l'armurier et l'alchimie, un
  sort prend l'enchantement) : `Formules.des_type`, `Formules.estimer_degats`, `Combat._infliger_degats`.
- **Correction** : Frénésie n'était pas reconnue comme attaque d'épée (`Formules.ATTAQUES_ARMES` disait
  « Frénésie » au lieu du nom de classe « Frenesie ») : elle ne prenait pas le dé bonus de l'arme. Corrigé.
- **À valider par l'utilisateur** : prix en or (proposition 30 / 60 / 100 / 180) et ingrédients
  (`donnees/ameliorations_armes.json`) ; places des PNJ dans les images.
- **Bug existant relevé (corrigé le 2026-11-10, voir plus haut)** : des liens de `BlocsSalles.BLOCS` visent une porte qui n'existe pas sur
  l'image (bibliothèque : salle au globe, salle des globes, cabinet des cartes ; bloc cuisine : entrée du potager) ;
  ces blocs ne se construisent pas (erreurs `blocs_salles.gd:272` dans les tests), donc l'enchanteur et les commis
  n'apparaissent pas tant que ce n'est pas réparé.
- Fichiers : `scripts/logique/ameliorations_armes.gd` (nouveau), `scripts/ecrans/choix_liste.gd` (nouveau, liste à
  choisir), `donnees/ameliorations_armes.json` (nouveau), `formules.gd`, `combat.gd`, `aventure.gd`,
  `rencontres.gd`, `fouille.gd`, `ecrans.gd`, `presences_salle.gd`, `description_objet.gd`,
  `menu_caracteristique.gd`, `editeur_zones.gd`, `editeur_ennemis.gd`, `donnees/dialogues.json`. Test :
  `tests/test_ameliorations_armes.gd`.

### 2026-11-06 — Détourage « comme à la main » ; couloirs aux livres terminés (sol et sorties)

- Nouvel outil `outils/detourer_comme_main.py` (voir « Détourer comme à la main ») tiré des couloirs aux livres
  retouchés par l'utilisateur (5, 7 à 19, 21 à 27), et réglé sur eux.
- Appliqué aux 16 couloirs restants : 01 à 04, 06, 20, 28 à 37. Sol simplifié partout ; sorties posées sur
  l'escalier ou l'arche peinte et sol prolongé jusqu'à elles dans 20, 28 à 37 (réglages dans
  `outils/reglages_detourage_main/`). Sorties gardées dans 01 à 04 et 06 (pas de passage peint net). Dans 30, la
  sortie de droite est au bord droit de l'image, derrière le pilier (le sol y a été prolongé). Points d'arrivée non
  touchés : ceux restés loin d'une sortie déplacée ne servent plus (le héros arrive devant la sortie).
- À faire par l'utilisateur, comme pour les autres : obstacles, premier plan et le reste (seuls sol et sorties
  sont posés).

### 2026-11-06 — Éditeur des compétences : dés, dégâts fixes, % des PV max ; multiplicateur réparé ; ergonomie

- **Demande de l'utilisateur** : « explique comment fonctionne le multiplicateur de dégâts de l'éditeur ; ajoute des
  dés de dégâts et des dégâts fixes (1d2, 1d3, 1d4, 1d6, 1d8, 1d10) et un pourcentage des PV max de la cible ;
  améliore l'ergonomie des éditeurs de compétences et d'altérations ».
- **Le multiplicateur ne faisait rien** : `multiplicateur_degats` vient de l'ancienne formule (dégâts = statistique ×
  multiplicateur). Depuis les dés (2026-11-01), le combat ne le lit plus ; il ne sert qu'au calcul de la « valeur »
  des compétences (`ValeurCompetences`, normalisation). Le régler dans l'éditeur ne changeait donc pas les dégâts,
  et les fiches du jeu affichaient ce faux « dégâts ×0,47 ». Remplacé par **`facteur_degats`** (« Multiplicateur des
  dégâts », 1 par défaut), appliqué pour de bon à tous les types (`Formules.facteur_degats`, `degats_competence`) et
  affiché dans les fiches.
- **Dégâts d'un coup**, type par type : dés (ceux du jeu, ou **réglés** : nombre × d2, d3, d4, d6, d8, d10, d12, d20,
  pour le héros comme pour les ennemis, sans la réduction d'un cran des ennemis) + **dégâts fixes** + bonus de
  caractéristique (1d2 tous les 2 points), × pourcentages du lanceur (objets) × multiplicateur ; + **part des PV max
  de la cible** ; puis les défenses de la cible. Champs `des_degats` {type : [nombre, faces]}, `degats_fixes`
  {type : valeur}, `pv_max_cible` {type : part} (`Formules.des_competence`, `valeur_jet`, `part_pv_cible`).
- **Ergonomie** : fiche de compétence en sections (Identité, Coûts et ciblage, Dégâts, Altérations infligées,
  Utilisation), bulles d'aide sur chaque réglage, **aperçu des dégâts** mis à jour en direct, une ligne de dégâts
  par type coché (avec les dés par défaut du héros et des ennemis), description de l'altération au survol.
  Onglet Altérations : recherche, sections (Réglages, Morceaux, Ajouter, Utilisation), chaque morceau dans un cadre
  avec ↑ ↓ pour le déplacer, aide de la brique au survol.
- **Tests** : nouveau `test_degats_editeur.gd` (2d6 réglés, +5 fixes, ×2, 10 % des PV max, réglages appliqués,
  aperçu) ; `capture_alterations_type.gd` capture aussi la fiche de compétence (`editeur_competence*.png`).

### 2026-11-06 — Altérations en briques : briques primaires, composées, personnalisées et créateur

- **Demande de l'utilisateur** : « un meilleur classement des altérations, en plusieurs catégories : 1 les briques
  primaires (décomposer toutes les altérations pour avoir toutes les briques séparées), 2 les altérations composées
  (celles qu'on a faites ensemble), 3 les altérations personnalisées, 4 un créateur d'altération (altération,
  pourcentage, nombre de tours, puissance des effets, chance de toucher, dégâts en pourcentage, PV max, dés...) » ;
  puis renommer Évasion, Précision, Concentration, Barrière et Protection, et ajouter un bonus de parade.
- **Décisions de l'utilisateur** : le « pourcentage » d'un morceau est sa **puissance** (une altération citée à 70 % =
  ses effets à 70 %) ; les composées sont **modifiables** dans le créateur (avec « Remettre d'origine »).
  Choix de Claude : les descriptions sont **fabriquées à partir des briques** (toujours justes après un réglage) ;
  Résistance magique et élémentaire à 30 % (feu, froid, foudre compris désormais) ; Bonus de parade +15 %, 3 tours.
- **29 briques primaires** (`scripts/logique/briques_alterations.gd`, `BriquesAlterations.BRIQUES`), en 3 familles :
  - statistiques : chance de toucher, esquive, critique, critique magique, dégâts critiques, chance de parer,
    vulnérabilité (un type ou un groupe), résistance en % (selon la puissance possible), baisse d'une statistique
    (armure, résistances, PV max, dégâts infligés...), caractéristique (part % + fixe) ;
  - effets de chaque tour : dégâts (type, fixe, % PV max, % PV actuels, dés, cumul, croissant), soin, mana, fuite de
    mana, perte de tour, perte de PA, gain de PA ;
  - effets en combat : dégâts infligés, dégâts reçus, soins reçus, bouclier, épines, vol de vie, marque, silence,
    réveil au premier coup, dégâts à la fin, drain, contagion.
- **Composées** : toutes les altérations du jeu sont maintenant des listes de briques (`BriquesAlterations.composees`),
  **mêmes valeurs et mêmes effets** qu'avant ; `BriquesAlterations.construire` en fait la définition jouée
  (`Alterations.defs`). Le moteur joue plusieurs dégâts par tour et plusieurs dégâts de fin dans une même altération
  (`dots`, `fins`). Seul écart : Trauma, Siphon de vie et Engelure ne comptaient plus les bonus de dégâts en % du
  lanceur (toujours 1 pour les ennemis qui les infligent).
- **Personnalisées** : `donnees/competences_editees.json`, clé `alterations_personnalisees` (réglages des composées :
  clé `alterations`, avec leurs `briques`). Une personnalisée peut citer une autre altération (boucles ignorées),
  se donne aux compétences comme les autres.
- **Renommées** (anciens noms compris : `Alterations.ALIAS`) : Évasion → **Bonus d'esquive**, Précision → **Bonus de
  chance de toucher**, Concentration → **Bonus de chance de coup critique**, Barrière → **Résistance magique et
  élémentaire**, Protection → **Résistance physique** (la compétence Protection garde son nom). **Nouveau** : Bonus de
  parade. Mis à jour : `BasesCompetences`, IA des ennemis (`donnees/ennemis.json`, `DonneesEnnemis.IA_DEFAUT`),
  `valeurs_competences.json`, `coefficients_equilibrage.json`, libellés de `talents.json`.
- **Tests** : nouveau `test_briques_alterations.gd` (renommages, gel, protection selon la puissance, parade,
  résistance magique et élémentaire, personnalisée avec Brûlure à 50 %, composée réglée, boucle, créateur) ;
  `capture_alterations_type.gd` capture aussi les briques et le créateur ; test_des_armes et test_editeur_ennemis
  adaptés.

### 2026-11-06 — Squelettes refaits : guerrier, mage, élémentaliste et squelette invoqué

- **Demande de l'utilisateur** : « ajoute les squelettes qui ont été refaits, les mages squelettes, élémentalistes
  squelettes et les squelettes invoqués » (images dans `C:\ia image\ennemis\squelette\<sous-dossier>`).
- **Décisions de l'utilisateur** : le guerrier squelette est une **sorte en plus** (le squelette reste) ; mage et
  élémentaliste **seulement dans les cryptes** ; le guerrier aussi ; le squelette invoqué est **faible et lié au
  mage** (il tombe en poussière si son invocateur meurt).
- **Les quatre** (`Creatures.SORTES`, morts-vivants, mêmes défenses que le squelette : perforant -20 %, contondant
  +40 %, lents comme lui) — valeurs **proposées par Claude**, réglables dans l'éditeur des ennemis (F4) :
  - **Guerrier squelette** : 80 PV (éditeur), Épée longue rouillée **6d2** tranchant depuis le 2026-11-15 (4d2 avant) ;
  - **Mage squelette** : 50-60 PV, coup de bâton 2d2 ; IA : **Invocation** (60 %, s'il a moins de 2 invoqués et
    6 mana), Trait de l'ombre (50 %, 8 mana), sinon Projectile de l'ombre ;
  - **Élémentaliste squelette** : 50-60 PV, coup de bâton 2d2 ; IA : Éclair (33 %), Givre (50 %, si le héros n'est
    pas déjà ralenti), sinon Boule de feu. Dés d'ennemi ajoutés : Givre 5d2, Éclair 4d3 (`Formules.DES_ENNEMIS`) ;
  - **Squelette invoqué** : 30 PV, Lame ébréchée 3d2 tranchant, jamais posé dans les salles.
- **Invocation** (nouvelle compétence `Invocation_squelette`, type « invocation », 1 PA, 6 mana, bloquée par le
  Silence) : un squelette invoqué rejoint le combat (`Combat.invoquer`), **2 au plus en vie par invocateur**
  (`Combat.INVOCATIONS_MAX`), il agit au tour suivant ; quand l'invocateur meurt, ses invocations tombent en
  poussière (ni comptées comme tuées, ni butin). L'écran de combat replace le groupe quand un ennemi arrive
  (`MenuCombat._mise_a_jour`). Nouvelle condition d'IA : « Il a moins de … squelettes invoqués en vie ».
- **Images** : détourées par `outils/importer_loup_squelette.py` (qui accepte maintenant les noms des créatures à
  refaire) → `images/gobelins/guerrier_squelette01.png`, `mage_squelette01.png`, `elementaliste_squelette01.png`,
  `squelette_invoque01.png` ; image fixe qui respire, pas encore d'animations.
- **Éditeur** : les 4 sortes sont dans l'onglet Ennemis (PV, compétences, IA, butin) et dans la couche « Ennemis
  permis » des salles (sauf l'invoqué). **Fiches techniques** générées dans chaque sous-dossier
  (`outils/fiches_ennemis.py`).
- **Tests** : nouveau `test_squelettes.gd` (0 échec) et capture `capture_squelettes.gd` ; `test_zones.gd` accepte les
  nouveaux squelettes dans les cryptes (ses 12 échecs « jardin sans chasseurs / refuges » existaient déjà dans la
  v0.42, liés à l'erreur `blocs_salles.gd:272`). Passent aussi : compiler_tout, test_creatures,
  test_editeur_ennemis, test_cri_de_guerre, test_soins, test_des_armes, test_magie_ecran, test_aventure, test_logique.

### 2026-11-06 — Altérations : réductions de caractéristique (une, deux, trois ou toutes)

- **Demande de l'utilisateur** : « même chose avec réduction de force, de dextérité... puis la réduction de 2
  caractéristiques, de 3, puis de toutes ; bien nettoyer pour qu'il n'y ait pas de doublon ».
- **16 réductions** (malus, 5 cumuls, 4 tours ; `Alterations.REDUCTIONS_CARACTERISTIQUES`), valeurs gardées par
  l'utilisateur :
  - **-7 % +1 par cumul** : réduction de force, de dextérité, d'endurance, d'intelligence, de sagesse, de mana ;
  - **-5 % +1 par cumul** : force et dextérité, intelligence et sagesse, endurance et force, dextérité et endurance,
    endurance et mana, sagesse et mana, intelligence et mana ; force, dextérité et endurance ; intelligence, sagesse
    et mana ;
  - **-4 % +1 par cumul** : réduction de toutes les caractéristiques (mana compris).
- **Supprimées** : Sape de force, Engourdissement, Épuisement vital, Torpeur, Trouble de l'esprit, Déchéance,
  Dissonance et Entropie (renommées, anciens noms compris par `Alterations.ALIAS`) ; Faiblesse, Maladresse et
  Débilité (doublons, rien ne les infligeait ; décision de l'utilisateur).
- Murmure des ombres inflige la réduction de force (35 %), Givre celle de dextérité (20 %), Trait arcanique celle
  d'intelligence (15 %) (`donnees/sorts.json`). Mis à jour aussi : `valeurs_competences.json`,
  `coefficients_equilibrage.json`, libellés de `talents.json`. 77 altérations : 19 améliorations, 47 malus,
  11 dégâts.
- **Tests** : test_editeur_ennemis (les 16 réductions, anciennes retirées, anciens noms convertis, réduction
  d'intelligence et de sagesse sans toucher la force). Passent : compiler_tout, test_editeur_ennemis, test_soins,
  test_cri_de_guerre, test_des_armes, test_magie_ecran, test_creatures, test_aventure, test_logique.

### 2026-11-06 — Altérations : une vulnérabilité par élément et par groupe, un bonus par caractéristique

- **Demande de l'utilisateur** : « retirer les vulnérabilités à un seul élément et ajouter la vulnérabilité à chaque
  élément (vulnérabilité au feu, à l'ombre...) ; même chose pour les bonus de stats : bonus de force, bonus de
  sagesse... ; ajouter aussi vulnérabilité élémentaire, magique, physique et totale ; retirer tous les « + magie /
  force du lanceur ».
- **Vulnérabilités** (malus, 4 tours ; `Alterations.VULNERABILITES_ELEMENTS`, `VULNERABILITES_GROUPES`) :
  - une par élément, **+25 %** de dégâts reçus de cet élément : au feu, au froid, à la foudre, à l'arcane, au chaos,
    à l'ombre. Elles remplacent Inflammabilité (→ au feu), Morsure du givre (→ au froid) et Conductivité (→ à la
    foudre). Enflammer inflige la vulnérabilité au feu (40 %), Éclair celle à la foudre (20 %) ;
  - une par groupe, **+20 %** (choix de Claude, à confirmer) : **physique** (tranchant, perforant, contondant),
    **élémentaire** (feu, froid, foudre), **magique** (arcane, chaos, ombre) ;
  - **vulnérabilité totale** : l'ancienne « Vulnérabilité » renommée (tous les dégâts reçus +25 %, 3 tours).
- **Bonus de caractéristique** (améliorations ; `Alterations.BONUS_CARACTERISTIQUES`) : bonus de force, de
  dextérité, d'endurance, d'intelligence, de sagesse et de mana (+7 % +1 par cumul, 5 cumuls, 4 tours, comme avant).
  Ils remplacent Vigueur, Agilité, Robustesse, Intellect, Sérénité ; les bonus combinés (Puissance du titan,
  Illumination, Transcendance) sont supprimés. Rien ne les inflige encore.
- **Plus de « + magie / force du lanceur »** dans les dégâts des altérations : Électrocution, Engelure, Peste, Siphon
  de vie, Condamnation (la puissance magique valait toujours 0 : dégâts inchangés) et Trauma (perd « + 5 + 3 × force
  du lanceur » : 1 + 2 % des PV max par tour). Les descriptions sont corrigées.
- Les anciens noms restent compris (`Alterations.ALIAS` : réglages de l'éditeur, anciennes parties). Mis à jour :
  `BasesCompetences`, `Talents.ALTERATIONS_ATTAQUE`, `donnees/valeurs_competences.json`,
  `coefficients_equilibrage.json`, libellés de `talents.json`. 72 altérations : 19 améliorations, 42 malus, 11 dégâts.
- **Tests** : test_editeur_ennemis (les 16 nouvelles altérations existent, les anciennes ont disparu, anciens noms
  convertis, vulnérabilité à l'ombre +25 %, vulnérabilité magique sur arcane/chaos/ombre seulement, bonus de force).
  Passent : compiler_tout, test_editeur_ennemis, test_soins, test_cri_de_guerre, test_des_armes, test_magie_ecran,
  test_creatures, test_aventure, test_logique.

### 2026-11-06 — Éditeur : altérations classées par type ; proposition de refonte des altérations

- **Demande de l'utilisateur** : « une option pour classer les altérations par type : amélioration, malus, dégâts »,
  puis « une refonte des altérations, certaines ne sont plus à jour et les noms peuvent prêter à confusion ».
- **Éditeur des ennemis, onglet Altérations** : liste déroulante « Classer par nom / Classer par type ». Par type, la
  liste est rangée sous trois titres : **Améliorations** (bonus), **Malus**, **Dégâts** (altérations qui blessent à
  chaque tour ou à la fin, comme Brûlure ou Condamnation). La fiche indique aussi le type.
  (`Alterations.categorie`, `CATEGORIES`, `NOMS_CATEGORIES` ; `EditeurEnnemis.classer_par_type`).
- **Refonte** : proposition chiffrée dans `REFONTE_ALTERATIONS.md` (29 altérations inutilisées à supprimer,
  15 noms à clarifier, 7 règles à mettre à jour), **en attente de validation : rien n'est encore changé**.
- **Tests** : test_editeur_ennemis (catégories, 3 titres dans la liste par type) ; nouvelle capture
  `tests/capture_alterations_type.gd` → `tests/captures/editeur_alterations_type.png` (hors écran).

### 2026-11-06 — Estafilade, Dard empoisonné et Bourrade supprimés

- **Demande de l'utilisateur** : « supprime également Bourrade, Estafilade et Dard empoisonné ».
- **Pour le joueur** : au début de la partie, il choisit son sort parmi **6** (Boule de feu, Givre, Éclair, Trait
  arcanique, Souffle du chaos, Murmure des ombres) ; les grimoires n'apprennent plus que ces sorts. Le texte de
  l'écran de choix ne parle plus de « sorts plus puissants du même élément » (il n'y en a plus) : « l'attribut
  indiqué augmente ses dégâts ».
- **Fichiers** : `donnees/sorts.json` (4 sorts), `valeurs_competences.json`, `Sorts.SORTS_DE_DEPART`,
  `Formules.DES_HEROS` ; les anciennes parties perdent ces sorts au chargement (`Sauvegarde.charger`).
- **Tests adaptés** : test_des_armes (Givre au lieu de Bourrade et de Dard empoisonné, Murmure des ombres dans
  l'estimation), test_editeur_ennemis (34 compétences). Passent : compiler_tout, test_des_armes, test_soins,
  test_editeur_ennemis, test_magie_ecran, test_aventure, test_logique, test_creatures.

### 2026-11-06 — Épuration des compétences : 37 au lieu de 96

- **Demande de l'utilisateur** : « il y a trop de compétences différentes ; supprime toutes celles qui ne sont pas
  équipées par des ennemis ou le joueur, ou qui ne font pas partie des 9 compétences proposées au tout début ».
- **Pour le joueur** : le grimoire ne contient plus que les 9 sorts de départ (plus de paliers 1 à 5, plus aucun
  sort de lumière) ; un grimoire trouvé apprend un de ces sorts pas encore connu. Le héros et les ennemis gardent
  toutes leurs compétences. Liste complète dans les règles (« Compétences et sorts du jeu »).
- **Supprimés** : 9 compétences jamais équipées (Feu, Attaque rapide, Attaque lourde, Tempête de feu, Coup de
  dague, Lacération, Tir rapide, Blizzard, Soin majeur) et 50 sorts de palier 1 à 5 (Étincelle ardente, Mur de
  flammes... Colère du titan), dans `donnees/competences.json`, `sorts.json` et `valeurs_competences.json`, ainsi
  que leurs lignes dans `BasesCompetences.BASES` et `ValeurCompetences.PALIERS_COMPETENCES`.
- **Code** : `Competences.existe(nom_classe)` ; `Sauvegarde.charger` retire des anciennes parties les sorts qui
  n'existent plus.
- **Tests adaptés** : test_des_armes (Bourrade au lieu de Marteau de givre, Dard empoisonné au lieu de
  Transpercer), capture_combat_anime et voir_combat_chaman (Givre au lieu d'Étincelle ardente),
  test_editeur_ennemis (37 compétences dans la liste au lieu de plus de 50). Passent : compiler_tout,
  test_des_armes, test_soins, test_creatures, test_editeur_ennemis, test_cri_de_guerre, test_magie_ecran,
  test_aventure, test_logique. (L'erreur `blocs_salles.gd:272` affichée par ces tests vient des retouches de
  sorties en cours dans l'éditeur, pas de ce changement.)

### 2026-11-05 — Perspective des salles : le héros ne devient plus minuscule en quelques pas

- **Demande de l'utilisateur** : « retravailler les perspectives quand le joueur se déplace dans les salles ;
  parfois elles sont complètement ratées, le personnage devient minuscule alors qu'il n'est pas censé être si loin ».
- **Causes trouvées** : (1) la vitesse vers le fond était proportionnelle à la taille du héros avec un écrasement
  de la profondeur fixe (0,6) : plus il était loin, plus il avançait vite au sol, et il rétrécissait de moitié à
  intervalles réguliers (grande5 : de 180 px à 37 px en 3 s de marche, puis 18 px) ; (2) les tables de taille
  étaient posées à l'œil, souvent copiées d'une salle à l'autre : au haut du sol, le héros faisait 10 % de sa
  taille de près dans certaines salles (grande5, couloirs) et 50 % dans d'autres (culs-de-sac, portes : géant au fond).
- **Pour le joueur** : le héros rétrécit progressivement en allant vers le fond, comme sur un vrai sol en
  perspective ; au fond du sol il garde **30 % de sa taille de près** dans toutes les salles (22 et 24 % dans deux
  salles à passage étroit) ; sur les escaliers et balcons étroits au-dessus du sol, il garde la taille du haut du
  sol. Traverser une salle en profondeur prend un peu plus de temps qu'avant (environ 1,5 à 2 fois), le héros ne
  « file » plus vers l'horizon. La taille de près ne change pas.
- **Jeu** : `SallePeinte.compression(y)` (nouveau, `COMPRESSION_MIN` 0,25) : l'écrasement des pas en profondeur
  suit la taille du héros (``compression_profondeur`` de près, jusqu'à un quart de cette valeur au fond) ; utilisé
  par le héros et par les ennemis (`PresencesSalle._distance`, `_avancer`, marche animée).
- **Outil** : `outils/mesurer_perspective.py` (nouveau) : profondeur métrique de chaque image (Depth Anything V2
  Metric Indoor), plan du sol, horizon ; la mesure montre que presque toutes les salles sont très profondes (le
  héros y ferait 0 à 20 % de sa taille au fond), d'où la borne de 30 % choisie pour le jeu. Écrit la `perspective`
  des 161 salles (l'ancienne reste dans `perspective_origine`) et `outils/perspective/<id>.json`, relu par tous les
  importeurs (`detourer_sols.avec_perspective`) et par `carte3d.py`, pour qu'un réimport ne revienne pas aux
  anciennes valeurs. Réglages à la main : `REGLAGES` (`r_haut`, `h_bas`). Planches avant/après :
  `C:\IA\pont-blender\perspective_salles\planche_NN.png`.
- Tests : `capture_perspective.gd` (nouveau : 161 salles vérifiées + captures `perspective_<salle>_N`) ;
  `test_collisions_salles` 0 échec, `test_aventure` 0 échec ; `test_emplacements` 178 échecs **identiques avant et
  après** (salles sans emplacements et sorties bloquées déjà présentes).

### 2026-11-04 — Données des ennemis : compétences, altérations, IA, butin

- **Demande de l'utilisateur** : dans l'éditeur, un onglet pour assigner et façonner les compétences et leurs
  altérations et les distribuer aux ennemis ; le gestionnaire de l'IA ; le butin des ennemis, avec la liste de tous
  les objets du jeu.
- **Éditeur** : menu Données › Ennemis (F4) de l'éditeur de zones, 5 onglets (Compétences, Altérations, Ennemis, IA,
  Butin) ; voir la table des commandes de l'éditeur.
- **Jeu** : `DonneesEnnemis` (nouveau) ; `Gobelin.definir_competence_gobelin` et `bornes_endurance`, `Creatures.creer`
  (PV et compétences en plus), `Competences.creer` (réglages, nouvelles compétences « base », option
  `sans_editions`), `Alterations.defs` (durée, cumul), `Ennemis.mecanique_ennemis` → `choisir_par_regles`,
  `condition_ia`, `allie_le_plus_blesse` (l'ancienne IA en `if` est remplacée par ses règles), `lacher_butin`.
- Mesuré (test) : lancier Coup de lance 68 %, Perforation 32 % (Rafale si le héros saigne) ; combattant en rage
  Botte secrète 33 % ; combattant avec un allié sans rage : Cri de guerre.
- Tests : `test_editeur_ennemis.gd` (nouveau), `test_pv.gd` (bornes de l'éditeur).

### 2026-11-04 — Éditeur : menus déroulants, course, ennemis permis par salle

- **Demandes de l'utilisateur** : un éditeur plus ergonomique avec des menus déroulants ; pouvoir courir dans
  l'éditeur ; un onglet pour dire quels ennemis peuvent se trouver ou non dans une salle.
- **Menus** : barre en haut (Fichier, Édition, Couche, Affichage, Données), salle et mode à droite ; l'ancienne
  rangée d'onglets (Zones, Butin, Feux, Eau) est remplacée par le menu Couche. Aide du bas raccourcie.
- **Course** : Maj en marchant (bascule, comme dans le jeu) ; seul l'écran du jeu écoutait cette touche.
- **Couche Ennemis** (touche E) : clé « ennemis_interdits » du .json de la salle. Dans le jeu : `Aventure.SORTES_SALLE`,
  `ennemis_interdits`, `sortes_presence`, `interdite_a` (dans `ouverte_au` : ronde, poursuite, héros suivi),
  `ecarter_des_salles_interdites` (à la préparation de l'étage et à l'entrée dans une salle qui en a).
- Fichiers : `editeur_zones.gd`, `aventure.gd`. Tests : `test_ennemis_interdits.gd` (nouveau : 242 salles toutes
  interdites, aucun ennemi), `test_editeur_zones.gd`, `test_butin_pose.gd` (menus au lieu des onglets).

### 2026-11-04 — Ennemis plus résistants (4 coups au moins)

- **Demande de l'utilisateur** : au tout début de la partie, un ennemi ne doit pas mourir avant 4 coups du héros.
- Mesure (`tests/mesure_coups_depart.gd`) : coup de poing 4 à 14 (6 en moyenne ; 6 à 19 contre un squelette, faible
  au contondant), sorts de départ 3 à 23 (10-11 en moyenne). 3 coups de poing au maximum = 42 (57 contre un squelette).
- PV : gobelins 50-60 (combattant et défenseur 60-70), loup 50-60, squelette 60 ; avant : 10-20 (20 pour combattant,
  défenseur et squelette). `Gobelin.ENDURANCE_PAR_SOUS_CLASSE`, `Creatures.SORTES`.
- Élites PV × 2,5 et boss × 6 (× 6 et × 14 avant) : ils ne gagnent qu'environ 1,5 fois leurs PV (~140 et ~330), au
  lieu de 3,7 fois (choix de Claude, à confirmer). `Ennemis.MINI_BOSS`, `Ennemis.BOSS`.
- Tests : `mesure_coups_depart.gd` (nouveau), `test_creatures.gd` mis à jour.

### 2026-11-04 — Cinq geôliers, un par secteur

- **Décision de l'utilisateur** : 5 geôliers, un par coin et un central basé au boss ; chacun s'arrête au bord de son
  secteur ; au plus 2 geôliers par salle ; un geôlier de coin peut « mordre » au moins 5 salles du centre pour avoir
  au moins 20 salles où rôder.
- `Aventure` : `GEOLIERS_PAR_ETAGE` 5, `MORSURE_CENTRE` 5, `TERRITOIRE_MIN` 20, `MAX_GEOLIERS_PAR_SALLE` 2 ;
  `territoires` (secteur + morsure en largeur depuis la salle frontière), `_poser_geoliers` (dans son secteur, loin du
  départ ; le central près du boss), `ouverte_au` (refuges, cryptes, territoire, 2 par salle), `but_permis` (poursuite
  arrêtée au bord). Appliqué à la ronde et à la poursuite (`prochaine_salle`), au héros suivi d'une salle à l'autre
  (`menu_navigation`), au départ du geôlier après une capture et au Baiser du geôlier. Capture : la prison du coin du
  geôlier (`cellule_la_plus_proche`, paramètre `prison`).
- Mesure (8 donjons) : territoires des coins de 20 à 31 salles (morsure de 5 à 8), central de 45 à 60 ; en 10 minutes,
  un geôlier de coin voit tout son territoire, le central 37 à 42 salles.
- Test : nouveau `test_geoliers_secteurs.gd`.

### 2026-11-04 — Étage carré en 5 secteurs (geôliers pas encore branchés)

- **Décision de l'utilisateur** : l'étage devient un carré, le boss au centre, une prison à chaque coin, les complexes
  sur les côtés ; 5 secteurs de patrouille (un par coin, un au centre) qui ne se touchent qu'à des salles frontières.
  Pas de longue voie jusqu'au boss : la clé suffit.
- `GenerateurEtage` réécrit (le niveau des cryptes ne change pas) : complexes collés aux bords (`_poser_bloc`), prisons
  aux coins, voie du départ au boss, un passage par coin vers le centre, entrées des complexes raccordées (dans la
  marge du carré si besoin), branches par secteur, boucles dans un même secteur, salles bonus et marchand. Clés
  « secteur » et « frontiere » sur chaque salle (copiées par `Donjon.generer_etage`). `secteurs_complets` vérifie le
  découpage ; `dernier_echec` donne la raison d'un plan raté. Supprimés : `DISTANCE_BOSS`, `distance_boss`, la voie
  principale montante, les cercles, `_relier_sans_blocs`, les chemins d'accès aux prisons.
- Chemins en escalier plutôt qu'en long couloir horizontal (`PENALITE_HORIZONTALE`) : **5,1 passages sans porte peinte
  par étage** (7,7 avec le ruban, 18,5 au premier essai du carré). La salle devant l'entrée d'un complexe garde
  toujours sa porte vers lui (`PlanSalles.PENALITE_SANS_PORTE_BLOC`).
- Mesure : environ 185 salles par étage (73 de blocs, 12 de prisons, une centaine d'ordinaires) ; coins de 9 à 20
  salles, centre d'environ 35.
- À trancher : le boss est à **4 salles** du départ (le départ est juste sous le centre) ; les ennemis hostiles passent
  d'environ 30 à **43 par étage** (plus de salles ordinaires, même densité).
- Tests : `test_grands_etages.gd` (taille, 5 secteurs), `test_boss_cle.gd` (le boss n'a qu'un passage) ; captures
  270-272 (`tests/capture_etage_carre.gd`).

### 2026-11-04 — Une image, une salle

- **Règle de l'utilisateur** : plus de taille fixe de 80 salles ; **chaque image ne sert qu'une fois** par étage. Seule
  exception : le **miroir** d'une image déjà utilisée, pour les salles en trop, **une seule fois** par image (jamais
  deux fois la même apparence, jamais trois fois la même image).
- `GenerateurEtage` : le reste de l'étage (hors blocs et prisons) vise une salle par image ordinaire
  (`salles_visees`, 62 aujourd'hui) ; `MARGE_RACCORDS` (14) salles sont gardées pour ce qui s'ajoute à la fin. Les coins
  des prisons sont pris sur l'étage **sans les blocs** (les grands blocs éloignaient les coins : les chemins d'accès
  ajoutaient des dizaines de salles).
- `PlanSalles._attribuer_ordinaires` : deux affectations ; d'abord une image neuve par salle (à l'endroit ou en miroir,
  le mieux), puis, pour les salles en trop seulement, l'autre sens d'une image déjà utilisée.
- Mesure : étages de 151 à 167 salles (73 de blocs, 12 de prisons, 66 à 82 ordinaires) ; 4 à 20 images servent deux
  fois (une fois en miroir). La voie principale (35 à 40 salles jusqu'au boss) et les chemins des prisons en prennent
  la plus grande part : de nouvelles images ordinaires réduiraient encore les miroirs.
- Défaut corrigé : sur un étage, 10 salles n'étaient accessibles qu'en traversant un bloc (le raccordement avait
  échoué) ; couloirs de raccordement plus longs (`COULOIR_REPARATION` 20) et plus d'essais de plan (`ESSAIS_BLOCS` 20).
- Défaut corrigé : un chasseur attiré par le héros calculait son chemin à travers le jardin ou les refuges, qui lui
  sont fermés ; quand ce chemin était le seul court, il renonçait et errait. Il contourne maintenant ces zones
  (`Aventure.distances_pour`).
- Tests : `test_grands_etages.gd` (taille selon les images), `test_cartographie_salles.gd` (au plus 2 fois par image,
  1 fois par apparence), `test_prisons_cryptes.gd` (coins sans les blocs), nouveau `test_chasseurs_libres.gd` (aucun
  chasseur enfermé), `test_aventure.gd` (le héros attend hors du jardin).

### 2026-11-04 — Jardin (potager et verger), bibliothèque cohérente

- **Jardin** (`C:\ia image\Salle de donjon\potager` et `...ergé`) : 18 salles ajoutées au bloc cuisine, derrière
  l'arche du fond de la réserve, deux entrées sur l'étage. Ni geôlier ni Chevalier de la mort (nouvelle règle de zone
  « sans_chasseurs ») ; les autres ennemis oui. L'ancienne entrée de la cuisine par l'arche de la réserve mène donc
  maintenant au jardin.
- **Bibliothèque** : plan refait avec des portes cohérentes (test : `test_blocs.gd` vérifie la cohérence de tous les
  blocs, sauf les deux celliers de la cuisine, exception acceptée en 2026-10-31).
- Le centre de l'étage (départ du Chevalier de la mort) n'est jamais dans le jardin.
- Sols : détourage automatique ; tracé ou complété à la main par Claude pour `potager_allee` (détourage raté) et pour
  les nouvelles portes de la bibliothèque (archives, globes, vitraux) et du clos du verger.
- Taille : un étage compte maintenant environ 180 salles (le bloc cuisine, jardin compris, s'ajoute aussi).
- Passages sans porte peinte (flèche de secours) : environ 8 par étage (3,6 avant), surtout des couloirs est-ouest ; il
  manque des images avec une porte à gauche ET à droite. Tolérance de `test_cartographie_salles.gd` portée à 9.
- Captures 250-267 : chaque salle du jardin (`tests/capture_jardin.gd`).
- Tests : `test_blocs.gd` (cohérence, jardin sans chasseurs), `test_zones.gd` (18 salles sans chasseurs, chasseurs
  attirés qui s'arrêtent aux portes du jardin), `test_aventure.gd`.

### 2026-11-04 — Laboratoire d'alchimie et couloirs aux livres

- **Laboratoire** (`C:\ia image\Salle de donjon\laboratoire d'alchimie`, 36 images) : bloc « laboratoire » de 36
  salles, complexe fermé et refuge (ni ennemis, ni geôlier, ni Chevalier de la mort), trois entrées, plan cohérent
  (porte de gauche ↔ porte de droite, fond ↔ bas, miroir si besoin), vérifié par `test_blocs.gd`. Les blocs peuvent
  maintenant afficher une salle en miroir (`"miroir"`). Ses 36 salles s'ajoutent à l'étage (`en_plus`).
- **Couloirs aux livres** (`C:\ia image\Salle de donjon\couloire\couloir livre`, 37 images) : nouvelles images des
  salles ordinaires, toutes portes potentielles. Les 4 images posées à la racine de `couloire` n'ont pas été prises
  (seulement le dossier « couloir livre », comme demandé).
- Sol et obstacles des 73 nouvelles images : détourage automatique (`detourer_sols.py`) ; il a échoué sur
  `couloir_livre33` (sol tracé à la main par Claude). Portes, perspective et plan : relevés par Claude, à retoucher
  dans l'éditeur.
- Un étage compte maintenant environ 155 salles (80 visées + 14 de la bibliothèque + 36 du laboratoire, plus les
  chemins des prisons et les salles d'entrée des blocs).
- Captures 210-245 : chaque salle du laboratoire (`tests/capture_laboratoire.gd`).
- Fichiers : `outils/importer_blocs.py` (`LABO`, sol détouré pris en compte), nouveau `outils/importer_couloirs_livres.py`,
  `blocs_salles.gd` (bloc laboratoire, miroir), `zones.json` (zone « laboratoire »), tests `test_blocs.gd` (cohérence des
  portes, miroir), `test_zones.gd` (refuges de tous les blocs).

### 2026-11-04 — La bibliothèque

- Demande de l'utilisateur : intégrer les salles « bibliothèque » (`C:\ia image\Salle de donjon\bibliothèque\bibliothèque`,
  15 images dont un doublon) en un **complexe fermé** à deux ouvertures où le Chevalier de la mort, le geôlier et les
  ennemis n'entrent pas. Fait comme le bloc cuisine : nouveau bloc **bibliothèque** (`BlocsSalles.BLOCS`, 14 salles,
  liens porte à porte, deux entrées) et nouvelle zone refuge « bibliotheque » (`donnees/zones.json`).
- Plan et zones (sol, obstacles, portes, perspective) : choix de Claude d'après les images ; seules les portes
  utilisées sont tracées, les autres portes peintes restent du décor. À retoucher dans l'éditeur de zones.
- Générateur : blocs posés du plus grand au plus petit ; plan refait si un bloc manque (`ESSAIS_BLOCS`, 10). Les
  salles de la bibliothèque s'ajoutent à l'étage (`"en_plus"` dans `BlocsSalles`) : comptées dans la taille, elles
  prenaient la place des cercles et l'étage n'avait presque plus de boucles (0,1 en moyenne au lieu de 3,8).
- **Étage relié sans les blocs** (défaut trouvé en testant) : quand une entrée de bloc donnait sur une case vide, la
  salle créée là ne touchait que le bloc ; elle (et ce qui poussait d'elle) n'était accessible qu'en traversant le
  bloc. La bibliothèque étant fermée aux ennemis, un chasseur pouvait y rester coincé. Désormais une passe de
  raccordement (`GenerateurEtage._relier_sans_blocs`) relie ces salles à l'étage (voisine directe, sinon petit couloir
  de salles), et le plan est refait s'il reste une partie isolée (`relie_sans_blocs`).
- Tests : `test_aventure.gd` choisit la salle « loin » hors des refuges ; `test_zones.gd` compte les refuges des deux
  blocs ; `test_grands_etages.gd` ajoute les 14 salles de la bibliothèque à la taille visée.
- Captures 190-203 : chaque salle de la bibliothèque (`tests/capture_bibliotheque.gd`).
- Fichiers : `outils/importer_blocs.py` (bloc « bibliotheque », import d'un seul bloc : `python outils/importer_blocs.py
  bibliotheque`), `images/salles_peintes/bloc_bibliotheque_*`, `donnees/salles_peintes/bloc_bibliotheque_*.json`,
  `blocs_salles.gd`, `generateur_etage.gd`, `zones.json`.
- Test : `test_blocs.gd` vérifie les deux blocs (complets, liens, deux entrées sur 30 étages, complexe fermé, refuge).

### 2026-11-04 — La cuisinière

- Demande de l'utilisateur : la **cuisinière** (`C:\ia image\ennemis\cuisinière et commits\cuisinière.jpeg`, vue de
  face détourée par rembg, `outils/importer_cuisiniere.py` → `images/pnj/cuisiniere.png`) est dans la cuisine, devant
  la table de droite près des fours. Image fixe qui respire ; on lui parle avec E (textes « cuisiniere » de
  `donnees/dialogues.json`, modifiables dans le menu Dialogues ; proposés par Claude).
- `Aventure.COMMIS` : une liste de personnages par image (la cuisine en a deux) ; une ancienne partie reçoit celui
  qui manque à la lecture de la salle.
- Tests : `test_commis_dialogues.gd`, capture 183 (commis et cuisinière).

### 2026-11-04 — Commis, viande des loups, menu Dialogues

- **Commis** (animations de l'utilisateur, `C:\ia image\ennemis\cuisinière et commits`) : le commis 02 (louche)
  dans la cuisine explique comment cuisiner ; le commis 01, dans le cellier droit, dit où trouver des ingrédients.
  Images importées par `outils/importer_commis.py` (repos de face, 145 images à 24 i/s, 320 px de haut). Ils sont
  posés à la création de l'étage et, dans une ancienne partie, à la lecture de leur salle.
- **Loups** : un loup fouillé donne 1 viande crue.
- **Menu Dialogues** dans l'éditeur de zones (F3 ou bouton « Dialogues ») : tous les textes des personnages,
  modifiables. Pour cela, les textes de `rencontres.gd` sont passés dans `donnees/dialogues.json` (nouveau module
  `Dialogues`) : `INFOS_CHEVALIER`, `ASTUCES`, `LORE`, `EFFETS_PACTES` deviennent `infos_chevalier()`, `astuces()`,
  `lore()` (une ligne = une histoire), `effet_pacte()`.
- Fichiers : nouveaux `scripts/logique/dialogues.gd`, `scripts/outils/editeur_dialogues.gd`, `donnees/dialogues.json`,
  `outils/importer_commis.py`, `images/pnj/commis_cuisine_anim`, `images/pnj/commis_cellier_anim` ; modifiés
  `rencontres.gd`, `aventure.gd` (`COMMIS`, `poser_commis`), `presences_salle.gd`, `fouille.gd`, `editeur_zones.gd`.
- Tests : nouveau `test_commis_dialogues.gd`, captures 183-186 (`capture_commis.gd`) ; `test_aventure.gd` et
  `capture_aventure.gd` adaptés.

### 2026-11-04 — Eau : des zones au lieu de points

- Demande de l'utilisateur : l'onglet « Eau » (touche 9) trace des **zones** comme l'onglet « Feux » (couche
  « eaux », bleue, « eau N »). Dans le jeu, le héros dans une zone d'eau peut remplir son seau
  (`SallePeinte.eau_proche`) et voit « Point d'eau : remplir le seau (K) » (« Point d'eau » s'il n'a pas de seau).
- L'éditeur n'a plus de points du tout : la mécanique des points (`POINTS`, `mode_points`, `_bouton_points`) est
  retirée ; les onglets Feux et Eau sont décrits par `ONGLETS_ZONES`. Les anciens points d'eau deviennent de petites
  zones (`SallePeinte.zones_depuis_points`, ex-`zones_feux`).
- Tests : `test_editeur_zones.gd` (zone d'eau tracée, héros dans / hors de la zone), capture 176.

### 2026-11-03 — Feux : des zones au lieu de points

- Demande de l'utilisateur : dans l'éditeur, l'onglet « Feux » (touche 8) trace des **zones** (couche « feux »,
  orange, « feu N »), avec les mêmes gestes que les autres zones ; on déplace une zone en glissant son intérieur.
- Dans le jeu, le héros **dans** une zone de feu peut allumer du bois à la torche (`SallePeinte.torche_proche`) et
  voit l'indication « Torche : allumer du bois (K) » au-dessus de lui.
- Les anciens points (un seul : `bloc_cuisine_manger`) deviennent une petite zone de la taille de l'ancienne portée
  (`SallePeinte.zones_feux`), enregistrée comme zone au prochain Ctrl+S. L'onglet « Eau » reste en points.
- Tests : `test_editeur_zones.gd` (tracé, annulation, ancien point, héros dans / hors de la zone), capture 175.

### 2026-11-03 — Les geôliers ne vont jamais dans les cryptes

- Règle de l'utilisateur. Les cryptes étant un niveau à part, aucun geôlier n'y allait déjà ; la règle est
  maintenant écrite et gardée partout : pose (`ajouter_menace`), marche (`prochaine_salle`, via `fermee_a`),
  déplacements directs (`_deplacer` refuse une crypte), capture, et ménage des anciennes parties (`presences`).
- Test : `test_prisons_cryptes.gd` (aucun geôlier dans les cryptes sur 20 donjons, les 2 geôliers sur l'étage,
  pose, déplacement, marche et ménage refusés/faits).

### 2026-11-03 — Escaliers des passages prison / cryptes sur la carte

- **Signalement de l'utilisateur** : « une seule sortie vers les prisons » dans les cryptes. Vérifié sur sa
  sauvegarde et sur des donjons générés : les 4 passages existent, sont ouverts et se franchissent à pied (les
  14 cryptes, avec ou sans miroir, ont toutes leurs sorties accessibles). Rien ne les distinguait des autres
  sorties.
- **Petit escalier** sur la mini-carte et la carte complète (`Carte.dessiner_escalier`, `_escalier_passage`) :
  collé au côté du passage, pour chaque salle à passage déjà découverte (visitée ou actuelle), sur l'étage
  (fond des couloirs de prison) comme dans les cryptes. Légende « Passage » de la carte complète.
- Titres : « Les cryptes » (mini-carte), « Carte des cryptes » (au lieu de « Carte de les cryptes »),
  « Cryptes — Salle … » dans le bandeau (au lieu de « Étage 101 »). Légende de la carte resserrée (elle passait
  sous « Fermer »).
- Captures 180-182 : `tests/capture_escaliers_carte.gd`.

### 2026-11-03 — Pas de cuisson à la torche ; points d'eau

- **Torche** (règle de l'utilisateur) : on ne grille plus à même une torche ; elle sert seulement à allumer du bois
  pour faire un feu de camp. Griller demande un feu de camp ou la cuisine (et compte comme un des 3 plats du feu).
- **Éditeur** : onglet « **Eau** » (touche 9) pour marquer les points d'eau des salles, comme les torches. Dans le jeu,
  près d'un point d'eau, l'écran de cuisine propose « Remplir le seau » (10 L).
- Fichiers : `cuisine.gd`, `salle_peinte.gd` (`eau_proche`), `menu_navigation.gd`, `menu_cuisine.gd`,
  `editeur_zones.gd` (onglets de points « feux » / « eaux ») ; tests `test_cuisine.gd`, `test_editeur_zones.gd`,
  capture 174 (`capture_cuisine.gd`).

### 2026-11-03 — La cuisine

- **Cuisine** (touche **K**) : on met 1 à 4 ingrédients dans la marmite, on choisit sans feu, grillé, bouilli ou
  mijoté, et on obtient une recette, une mixture ou un plat immonde. Griller : près d'une torche, d'un feu de camp ou
  dans la cuisine. Bouillir : feu de camp (marmite + eau du seau) ou cuisine. Mijoter et le four : seulement dans la
  cuisine. Feu de camp : bois allumé à une torche ou amadou + silex, 3 plats ou 10 minutes. Bouillon, recettes connues
  et à découvrir, pages de livre de cuisine.
- **Intoxication alimentaire** (viande périmée, viande crue) : PV qui baissent toutes les 15 s, régénération
  coupée, mortelle ; une seule mécanique, qui servira à la maladie.
- **Éditeur** : onglet « Feux » pour marquer les torches de chaque salle (à faire par l'utilisateur : sans torche
  marquée, on ne grille qu'au feu de camp ou dans la cuisine).
- **Objets** : pierres en 3 tailles, nouveaux PV (soupe et viande grillée 35, bouillie 30, séchée 25, fruits 15),
  nourriture avec du mana, nouveaux ingrédients et le matériel de cuisine ; le marchand en vend.
- Choix faits par Claude en codant : `CUISINE.md` §8 (brandon 3 min, seau trouvé vide, valeur des plats, marchand…).
- Fichiers : nouveaux `scripts/logique/cuisine.gd`, `maux.gd`, `scripts/ecrans/menu_cuisine.gd`,
  `donnees/cuisine.json`, `outils/cuisine_combinaisons.py`, tests `test_cuisine.gd`, `capture_cuisine.gd` ; modifiés
  `objets_divers.gd`, `objets_divers.json`, `personnage.gd` (régénération), `menu_navigation.gd`, `menu_combat.gd`,
  `menu_inventaire.gd`, `menu_partie.gd` (cause de mort), `salle_peinte.gd` (torches, feu de camp),
  `description_objet.gd`, `marchand.gd`, `editeur_zones.gd`, `CUISINE.md`.

### 2026-11-03 — Conception de la cuisine (document, rien de codé)

- `CUISINE.md` : règles décidées avec l'utilisateur (plats hors combat, pierres en 3 tailles, nouveaux PV, recettes
  connues ou à découvrir, mixtures ×0,5, plats immondes ×0,25, mal persistant réutilisable pour l'intoxication et
  la maladie), puis les propositions à valider : feu, eau, marmite, valeurs cachées des ingrédients et toutes les
  recettes classées.
- Suite (réponses de l'utilisateur) : feu de camp allumé à une torche ou avec amadou + silex (pas de sort de feu),
  3 plats et 10 minutes au plus ; eau infinie dans la cuisine ; mal persistant mortel, durées qui s'ajoutent, compté
  en exploration et en combat mais pas dans les menus. Règles et valeurs dans `donnees/cuisine.json` (que le jeu
  lira) ; **liste complète des 14 949 mélanges** × 4 préparations (recette, mixture ou immonde, PV, mana, raison) :
  `python outils/cuisine_combinaisons.py` → `outils/cuisine/combinaisons.csv` et `resume.md` (dossier avec
  `.gdignore`).

### 2026-11-03 — Butin posé dans l'éditeur, nourriture et ingrédients, catalogue des objets

- **Éditeur de zones, onglet « Butin »** (touche 7 ou onglet en haut à droite) : on pose du butin à un endroit précis
  de la salle (clic), on le déplace (glisser), on le retire (clic droit) ; un **module** à droite définit ce que
  c'est : or (montant ou au hasard), potion (soin, mana, régénération ou au hasard), arme, équipement (armure, bijou
  ou au hasard), objet divers, nourriture ou ingrédient (objet précis du catalogue ou au hasard), nombre, rang.
  Ctrl+Z et Ctrl+S comme pour les zones.
- **Dans le jeu** : le butin est posé au sol (tas d'or, fiole, sac), « Ramasser (E) », une fois par salle du plan.
  Le butin ajouté après une sauvegarde apparaît aussi dans les parties en cours.
- **Inventaire et marchand** : onglets **Nourriture** et **Ingrédients**. La nourriture se mange (double-clic) et
  rend des PV ; les ingrédients serviront à cuisiner. Le marchand en vend.
- **Catalogue** : la liste de l'utilisateur (41 objets) dans `donnees/objets_divers.json`. Prix, PV et classement
  nourriture/ingrédient proposés par Claude, à valider.
- Mentions corrigées : « le catalogue est vide » (règles du README, `objets_divers.gd`).
- Fichiers : `objets_divers.gd`, `objet.gd` (`est_nourriture`, `est_ingredient`), `fouille.gd` (`butins`,
  `_ajouter_butins`, `ramasser`), `salle_peinte.gd`, `menu_navigation.gd`, `menu_inventaire.gd`, `menu_marchand.gd`,
  `marchand.gd`, `description_objet.gd`, `editeur_zones.gd` ; nouveaux : `donnees/objets_divers.json`,
  `outils/dessiner_butin.py`, `images/objets_salles/butin_*.png`, tests `test_butin_pose.gd`, `capture_butin.gd`.

### 2026-11-03 — Karma : Chevalier plus rapide ; capture dans la prison la plus proche

- **Karma négatif** (règle de l'utilisateur) : plus de Chevalier de la mort supplémentaire tous les 5 points ; à la
  place, **chaque point négatif rend le Chevalier de la mort 5 % plus rapide** (dans la salle et d'une salle à
  l'autre). Message « le Chevalier de la mort presse le pas (+x % de vitesse) » quand le karma baisse sous 0,
  « il ralentit » quand il remonte. Anciennes parties : les chevaliers venus du karma repartent.
- **Capture par le geôlier** (règle de l'utilisateur) : le héros se réveille dans la **prison la plus proche** de la
  salle où il a été pris (2e grande salle de la prison, au fond), le coffre des confiscations près d'elle.
- Code : `Karma` (`EFFETS["vitesse_chevalier"]`, `facteur_vitesse_chevalier`, `synchroniser` ; plus de
  `chevaliers`), `Aventure.duree_salle`, `Aventure.cellule_la_plus_proche`, `PresencesSalle._avancer`. Test :
  `test_karma` (vitesse, pas de chevalier de plus, capture sur 12 salles au hasard).

### 2026-11-03 — Prisons aux 4 coins, niveau des cryptes, sorties potentielles

- **Pour le joueur** : un seul étage pour l'instant (les autres sont désactivés). Aux 4 coins de l'étage, une
  **prison** : 2 grandes salles de prison puis un couloir ; au fond du couloir, on descend dans **les cryptes**, un
  niveau à part de 14 salles (squelettes et un seul féticheur élite), avec 4 entrées qui ramènent chacune à sa prison.
  Les cryptes ne sont plus sur l'étage. Le cachot est une grande salle de prison.
- **Éditeur de zones** : touche **O** sur une sortie = sortie **potentielle** (orange). Plusieurs sorties possibles
  d'un même côté : une seule est ouverte à la génération s'il faut une salle de ce côté, les autres sont des murs
  invisibles. Un point d'arrivée resté loin d'une sortie déplacée n'est plus utilisé (le héros arrive devant elle).
- **Images** : 4 couloirs de prison importés (`outils/importer_couloirs_prison.py`, sol détouré, zones à affiner) ;
  prison6 (doublon) et prison8 retirées (`donnees/salles_retirees/`). Retouches de zones de l'utilisateur (cryptes,
  grandes salles, prisons, porte2, porte4, salle1, salle2, cellier).
- **Mesures** (20 à 60 étages) : prisons à 4 cases au plus de leur coin ; étage de 79 à 99 salles (chemins d'accès
  aux prisons compris) ; 0,9 passage sans porte peinte par étage (3,6 avant : les cryptes prenaient les images à
  sorties de côté) ; cryptes : aucun passage sans porte.
- **Code** : `PlanSalles` (groupes réservés, `attribuer_salles`, sorties potentielles, `PASSAGE`, plus de quartier
  des prisons ni des cryptes), `GenerateurEtage` (`_poser_prisons`, `_chemin_acces`, `generer_cryptes`, `coins`),
  `Donjon` (`NOMBRE_ETAGES` = 1, `NIVEAU_CRYPTES`, `est_niveau_unique`, `nom_niveau`, `generer_cryptes`),
  `Aventure._preparer_niveau_unique`, `menu_navigation._changer_de_niveau`, `SallePeinte.ECART_ARRIVEE_MAX`,
  éditeur de zones (touche O). Tests : nouveaux `test_prisons_cryptes`, `test_passage_cryptes` ; adaptés
  `test_aventure`, `test_zones`, `test_boss_cle`, `test_blocs`, `test_grands_etages` (taille, boucles ≥ 3,5),
  `test_cartographie_salles` (une apparence peut resservir), `test_retour_salle` (80 px), `test_quetes_prisonniers`
  (élite+ comparée à la même élite) ; `test_editeur_zones` remet aussi les zones retouchées de porte2 (il les
  écrasait) ; `sonde_prisons` supprimée, `sonde_plan_prisons` ajoutée.

### 2026-11-03 — Amélioration des compétences supprimée ; endurance et mana tous les 2 points

- **Pour le joueur** : l'amélioration des compétences n'existe plus (l'utilisateur va la reforger entièrement) :
  plus de points d'amélioration à la montée de niveau d'une compétence, plus de triangle rouge ni de « Clic :
  améliorer » dans le grimoire, plus d'écran des améliorations ; un grimoire apprend un sort sans l'améliorer (et
  n'apprend rien si le héros connaît déjà tout) ; la pastille de la tuile Magie ne compte plus que les magies à
  apprendre ; l'index des altérations ne cite plus les sources « par amélioration » ; la fiche d'un ennemi ne liste
  plus ses améliorations. Les ennemis n'améliorent plus leurs compétences (avant : de plus en plus à chaque étage, à
  60 % de la force du héros).
- **Endurance** : +5 PV max et +2 PV régénérés par minute **tous les 2 points** (+10 PV et +2 PV/min par point
  avant). **Mana** : +5 mana max et +2 mana régénérés par minute **tous les 2 points** (par point avant). Écran des
  caractéristiques mis à jour (textes, « endurance +x » et « mana +x » des ressources).
- **Ennemis inchangés** (choix de Claude, comme pour le mana le 2026-11-02) : leur endurance est multipliée par 4 à
  la création (mêmes PV : loup 10-20, squelette 20...) et leur Mana passe à 8-12 points (mêmes 20 à 30 mana).
- **Anciennes parties** : les compétences déjà améliorées reprennent leurs valeurs de base au chargement (nom,
  niveau et expérience gardés, `Sauvegarde._oublier_ameliorations`) ; le bonus de PV par endurance du héros passe de
  10 à 5 (les talents acquis restent).
- **Code** : supprimés `scripts/logique/ameliorations.gd` (`Ameliorations`), `scripts/ecrans/menu_ameliorer_competence.gd`,
  `donnees/ameliorations.json`, le champ `points_amélioration` (competences.json, sorts) et dans `Competence` :
  `améliorer_compétence`, `ameliorations_possibles`, les coûts et points d'amélioration ; `Aventure.POINTS_LIVRE`,
  `ameliorer_au_hasard`. Gardés dans `BasesCompetences` (nouveau) : les corrections de base des compétences
  (`BASES`, `preparer`) et les plafonds d'altérations lus par `ValeurCompetences`. `Caracteristiques` :
  `PAR_PALIER`, `POINTS_PAR_PALIER`, `paliers()`. Tests adaptés (test_aventure, test_des_armes, capture_menus).

### 2026-11-02 — La cuisine, refuge sans ennemis

- **Pour le joueur** : aucun ennemi dans le bloc cuisine (salle à manger, cuisine, petite porte, celliers) ; aucun
  gobelin, geôlier ni Chevalier de la mort n'y entre, même en poursuite : la cuisine est un abri. Seuls les PNJ
  neutres y vont (ceux de la cuisine sont en préparation par l'utilisateur).
- Modulable : zone « cuisine » (images `bloc_cuisine*`) avec `"sans_ennemis": true` dans `donnees/zones.json` ; toute
  zone peut devenir un refuge. Code : `Zones.refuge`, `Aventure.salles_pour_ennemis`, `ENNEMIS`, `PNJ_HORS_REFUGE`,
  `prochaine_salle`, `vacarme`, `ecarter_des_salles_paisibles`, `ajouter_menace`, `capturer`, `repousser_geolier`,
  `QuetesPrisonniers.confier_a_elite`, `menu_navigation` (suiveurs). Test : `test_zones` (cuisine vide, 2000 pas
  d'errance des chasseurs attirés vers la cuisine, intrus chassé).

### 2026-11-02 — Quartier des cryptes, zones d'ennemis, 1d2 tous les 2 points

- **Pour le joueur** : les 14 salles « crypte » forment désormais **un seul quartier** de salles voisines sur chaque
  étage (toutes utilisées, une fois chacune), au lieu d'être dispersées. On n'y croise **que des squelettes**, et
  **un seul élite : un féticheur**.
- **Zones modulables** : nouveau fichier `donnees/zones.json` (lu par `scripts/logique/zones.gd`, `Zones`) : pour
  chaque zone (préfixe d'image), sortes d'ennemis, élites, nombre d'élites, chances (pacifique, loup, féticheur).
  « defaut » reprend les anciennes valeurs (`Aventure.CHANCE_ELITE`, `CHANCE_PACIFIQUE`, `CHANCE_GROUPE_SQUELETTES`,
  `CHANCE_FETICHEUR_SQUELETTES`, `CHANCE_LOUP`, supprimées) ; « suite_elite » : escorte d'une élite (gobelins hors
  zone, comme avant ; squelettes dans les cryptes).
- **Caractéristiques** : force, intelligence et sagesse donnent **+1d2 de dégâts tous les 2 points** (et plus à
  chaque point) : `Caracteristiques.POINTS_PAR_DE`, `Formules.des_caracteristique`, textes de l'écran des
  caractéristiques. Les critiques par point (intelligence, sagesse) ne changent pas.
- Fichiers : `plan_salles.gd` (`quartier_cryptes`, `_attribuer_cryptes`, `images_cryptes`, `est_crypte`),
  `aventure.gd` (`nouveau_groupe` avec zone, `_fixer_elites`, `membres`, `ecarter_des_salles_paisibles`,
  `_poser_cle_boss`, départ des chasseurs hors zones), `quetes_prisonniers.gd` (`confier_a_elite`), `creatures.gd`
  (commentaire), `caracteristiques.gd`, `formules.gd`, `menu_caracteristique.gd`, `tests/test_des_armes.gd`,
  `tests/exporter_fiches_ennemis.gd` ; nouveau test `tests/test_zones.gd`.
- Choix de l'utilisateur (questionnaire) : 14 cryptes sans miroir plutôt que 28 avec miroirs, en acceptant ~3,6
  passages sans porte peinte par étage (mesure : `tests/sonde_prisons.gd`, nouvelle sonde). `test_cartographie_salles`
  tolère désormais 5 passages sans porte par étage en moyenne (0 exigé avant) et signale seulement les salles sans
  image exacte ; `test_aventure` tolère 2 prisons hors quartier par étage.
- L'escorte d'une élite suit « suite_elite » (gobelins hors zone, comme avant ; squelettes dans les cryptes).
- Les parties déjà commencées gardent leurs étages (cryptes dispersées, anciens ennemis) : `PlanSalles.VERSION`
  n'est pas augmentée, sinon les salles des blocs seraient ré-habillées au hasard.

### 2026-11-02 — Inventaire des règles des objets ; anneau de Mariane rare

- Nouveau document **`OBJETS_REGLES.md`** : toutes les règles liées aux objets (sortes, emplacements, rangs, options,
  armes et dés bonus, effets uniques, objets spéciaux, défenses, potions, sources, prix, confiscation), numérotées
  O1 à O24, avec les points à trancher ensemble (dégâts des objets en dés plutôt qu'en plats, demandé par
  l'utilisateur).
- Mariane donne un anneau **rare** à l'étage 1 (« +2 » = meilleur rang de l'étage + 2 ; c'était précieux).

### 2026-11-02 — Quêtes des prisonniers, suite ; Récupe

- Prisonnier malade : il **était l'élite** (idée de l'utilisateur). Une fois la cellule ouverte, « Ahahah ! » : un
  élite+ « Faux prisonnier+ » surgit à sa place (action `elite_attaque` avec `depuis_prisonnier` et `nom`).
- Choix validés par l'utilisateur : élite+ aux PV × 1,5, anneau du rang de l'étage + 2, catacombes = salles crypte.
- Récupe : la ligne « + 5 % des PV max de la cible » est retirée (`Ameliorations.BASES`) ; ce bonus n'était jamais
  appliqué. Les sorts de lumière (Lumière apaisante, Égide sacrée, Aube réparatrice, Purification, Miracle) ont le
  même « + % des PV max » affiché sans être appliqué : signalé à l'utilisateur, pas changé.

### 2026-11-02 — Quêtes des prisonniers

- **Pour le joueur** : trois prisonniers à quête dans les cellules de l'étage 1 (pour les essayer) : le vieux
  magicien (bol de soupe), le prisonnier malade (potion, nourriture, clé sur un élite) et Mariane (son amulette,
  sur un élite des catacombes). Textes de l'utilisateur (fautes de frappe corrigées). Voir « Quêtes des
  prisonniers » plus haut.
- **Modulable** : tout est dans `donnees/prisonniers.json` (étapes, répliques, objets, actions, étages) ; le moteur
  `QuetesPrisonniers` le joue. Nouveaux objets : Bol de soupe (nourriture), Clé de la cellule (objet de quête),
  Amulette de Mariane (amulette équipable).
- Branchements : `Aventure._poser_prisonniers` (pose des quêtes), `ennemis_de` (élite+), `laisser_cadavre` /
  `cadavre` (objets de quête sur les corps), `apres_victoire` (événement), `utiliser_objet` (ramasser) ;
  `Rencontres.prisonnier_a_quete` (dialogues, bouton Donner) ; `menu_navigation._suites_quete` (ennemi qui entre,
  combat direct) ; `SallePeinte.point_interieur` ; dessin de l'objet au sol (`presences_salle.gd`).
- Tests : `test_quetes_prisonniers` (0 échec), `capture_quetes_prisonniers` (soupe en cuisine, élite qui entre puis
  combat : 0 échec), `capture_quetes_chevalier` (combat direct contre le chevalier : 0 échec) ; `test_aventure` :
  0 échec.

### 2026-11-02 — Tableau des dégâts de l'écran des stats

- **Pour le joueur** : l'onglet « Dégâts » des caractéristiques n'affichait plus les bons dés (anciens dés par type,
  2d6, 1d12...). Chaque ligne liste maintenant **vos attaques** de ce type (les deux de l'arme équipée, les magies
  apprises) avec leurs dés et leur moyenne par coup, par exemple « Coup de lance 6d2 (9.0) · Balayage 3d2 (4.5) » ;
  le dé bonus d'une arme d'un autre type y apparaît aussi (« dé de l'arme »). Colonnes : + carac. (Nd2), + objets,
  × %, critique.
- La description des armes ne donne plus de dés de base (ils ne servent plus) : « Dégâts perforants + 1d6 de feu ».
- `menu_caracteristique.attaques_du_heros` / `texte_attaques` ; `DescriptionObjet.ligne_des`.

### 2026-11-02 — Mana, coût des sorts et dés de caractéristique

- **Pour le joueur** : un point de Mana donne +5 mana max (au lieu de +10) ; Estafilade, Dard empoisonné et Bourrade
  coûtent 2 mana (au lieu de 1) ; chaque point de force, d'intelligence ou de sagesse ajoute **1d2** de dégâts par
  coup (1,5 en moyenne) au lieu de +2.
- Ennemis : 4 à 6 points de Mana au lieu de 2 ou 3, pour garder leurs 20 à 30 mana (validé par l'utilisateur).
- Les compétences physiques restent à 1 mana (décision de l'utilisateur).
- Écran des caractéristiques, onglet Dégâts : la colonne de la caractéristique affiche « +Nd2 ».
- `Caracteristiques.MANA_PAR_POINT` = 5, `FACES_PAR_POINT` = 2 (remplace `DEGATS_PAR_POINT`) ;
  `Formules.des_caracteristique` ; `test_des_armes` adapté. Tests : dés, aventure, karma, magie écran, soins,
  créatures, cri de guerre : 0 échec.

### 2026-11-02 — Retour dans la salle précédente

- **Pour le joueur** : en revenant dans une salle, le héros réapparaît là où il avait franchi la sortie pour en
  partir, et plus au milieu du bas de l'image (sortie par le bas) ou à un point d'arrivée fixe loin de la porte.
- `menu_navigation._franchir` retient la position du héros par salle voisine (`lieu_sortie`, sauvegardé avec le
  plan) ; `SallePeinte.placer_au_retour` l'y replace, avancé vers l'intérieur hors de la sortie. Première arrivée
  dans une salle : inchangée.
- Nouveau test `tests/test_retour_salle.gd` (12 allers-retours, sorties bas, gauche, droite et du fond : 0 échec) ;
  `test_arrivees` : 0 échec.

### 2026-11-01 — Revue des dégâts, suite

- Enchaînement 3d2 par coup ; Botte secrète 3d2 ; Souffle du chaos 4d2 chaos + 4d2 feu (l'ombre redevient du feu).
- Plus d'étourdissement pour Coup de poing et Enchaînement, ni de base ni dans leurs améliorations (devenu trauma).
- Le gobelin combattant pousse son Cri de guerre quand il est accompagné, et utilise Botte secrète une fois sur trois.

### 2026-11-01 — Revue des dégâts du niveau 1

- Valeurs de l'utilisateur pour toutes les compétences et sorts du héros et des ennemis : **dés propres à chaque
  compétence** (`Formules.DES_HEROS`, `DES_ENNEMIS`, voir « Dégâts aux dés »), nouveau bonus en part des PV max de
  la cible (`Formules.PV_CIBLE_ENNEMIS`, `pourcentage_pv_cible` d'un lanceur) : Soin mineur des gobelins, Lame de la mort.
- Chevalier de la mort : 13d2 tranchant + 15 % des PV max ; mana retiré 6d2 + 15 % du mana max ; la moitié du mana
  retiré en dégâts d'ombre.
- Tempête de feu retirée ; Murmure des ombres renommé Trait de l'ombre ; Souffle du chaos chaos + ombre ; Coup de poing
  sans étourdissement ; soins et sorts retirés au chaman, au féticheur et au sorcier ; élites × 1,4, boss × 1,6.
- `soin_pourcentage_pv` retiré de Soin, Soin mineur et Soin majeur (jamais lu par le combat, seulement affiché).
- Nouvel outil `tests/exporter_revue_heros.gd` (compétences et sorts du héros au niveau 1, avec dégâts moyens).

### 2026-11-01 — Zones de cachette, nouvelles salles retouchées
- **Cachettes** : couche 6 de l'éditeur de zones ; dans une cachette, le héros n'est ni vu ni entendu et les ennemis
  ne l'y poursuivent pas, sauf celui qui le poursuivait tout près quand il y est entré.
- **Salles retouchées par l'utilisateur** : bloc cuisine (salle à manger, cuisine, réserve, cellier droit), crypte8,
  crypte10, crypte11, grande2, grande4, grande5, grande7, porte1, porte3, porte5, prison2 à prison7, prison9.
- Fichiers : `editeur_zones.gd`, `salle_peinte.gd` (`dans_cachette`, `heros_en_cachette`), `presences_salle.gd`
  (`PROCHE_CACHETTE`, `_suivre_cachette`) ; test `test_cachettes.gd`.

### 2026-11-01 — Éditeur de zones plus souple, zones de dialogue des prisonniers, premières salles retouchées
- **Éditeur** : prisonniers en **zones de dialogue** (et non plus en points) ; sorties déplaçables d'un bloc,
  supprimables, ajoutables, direction changeable (D), étiquetées ; changement de salle sans quitter (◀ ▶, liste) ;
  aide affichée (F1 pour la replier) ; héros jamais bloqué hors du sol (P le pose sur le sol, R le ramène au départ).
- **Jeu** : on parle au prisonnier quand le héros est dans sa zone ; une salle dont le nombre de sorties change est
  réattribuée dans les parties en cours.
- **Salles retouchées par l'utilisateur** (en cours, d'autres sessions suivront) : prison1, prison2 (2 prisonniers),
  prison5, grande1, grande5, porte2 (petite porte de gauche retirée), porte6, salle2, et le bloc cuisine (cuisine,
  réserve, cellier droit).
- Fichiers : `editeur_zones.gd`, `aventure.gd`, `presences_salle.gd`, `rencontres.gd`, `plan_salles.gd`,
  `donnees/salles_peintes/*.json`, `outils/zones_manuelles/*.json` ; test `test_editeur_zones.gd`.

### 2026-11-01 — Prisonniers des cellules (ébauche) et leur placement dans l'éditeur
- **Éditeur de zones** : couche **5 « Prisonniers »** (points) pour décider où seront les prisonniers de chaque salle.
- **Jeu** : un prisonnier sur chaque point ; parler (informations de `donnees/prisonniers.json`, vide pour l'instant),
  le tuer (karma −1, corps et âme) ou partir. Quêtes : pas encore.
- Fichiers : `editeur_zones.gd`, `aventure.gd` (`_poser_prisonniers`), `rencontres.gd` (`prisonnier_cellule`),
  `karma.gd`, `presences_salle.gd`, `statistiques.gd`, `donnees/prisonniers.json` ; test `test_editeur_zones.gd`.

### 2026-11-01 — Boss plus loin et fermé à clé, ennemis isolés, « gardien » devient « boss »
- **Boss** à 35-40 salles du départ (15-24 avant), sans raccourci ; sa salle ne s'ouvre qu'avec la **clé du boss**,
  portée par une élite (les diablotins aident à la trouver).
- **Ennemis isolés** en plus des groupes (une salle sans groupe sur six) : ≈ 30 ennemis hostiles par étage.
- Le « gardien » s'appelle **boss** partout (textes du jeu, commentaires, README ; les clés internes ne changent pas).
- Fichiers : `generateur_etage.gd` (`DISTANCE_BOSS`, `_raccourcit`), `aventure.gd` (`CHANCE_ISOLE`,
  `_poser_cle_boss`, `ouvrir_verrou`, clé sur le corps), `rencontres.gd` (indice des diablotins), `objets_divers.gd`,
  `menu_inventaire.gd` ; test `test_boss_cle.gd`.

### 2026-10-31 — « Chef » renommé « élite »
- Le gobelin plus fort qui mène parfois un groupe s'appelle maintenant **élite** partout (nom affiché « Élite … »,
  clé `elite`, `Aventure.CHANCE_ELITE`, `AMES_ELITE`) ; les anciennes sauvegardes sont converties au chargement.
  Origine du « chef » : interprétation de Claude du 2026-10-26 (anciens mini-boss du jeu Python + « équipement sur
  certains ennemis rares » de la liste de l'utilisateur), gardée telle quelle pour l'instant (décision de l'utilisateur).
- Mesures : un étage fait **77 à 83 salles** (80 visées : les salles bonus, le bloc et les cercles font varier le total) ;
  **2,6 groupes hostiles** en moyenne sur le chemin le plus court jusqu'au gardien, **aucun sur 6 % des étages**
  (`GROUPES_PAR_SALLE` : un groupe dans 20 % des salles, décision de l'utilisateur du 2026-10-30).
- Fichiers : `aventure.gd`, `presences_salle.gd`, `gobelin.gd`, `ennemis.gd`, `sauvegarde.gd`, `outils/fiches_ennemis.py`, tests.

### 2026-10-31 — Retours sur le karma
- Le marchand **rachète toujours au même prix** (le karma ne change que ce qu'il vend).
- Karma réglé par des tables faciles à nuancer (`Karma.ACTES`, `EFFETS`, `PALIERS`, `palier`, `acte`), en vue des
  quêtes spéciales du karma négatif.
- Corps : animation de mort jusqu'au bout pour le gobelin blessé achevé ; sortes sans animation de mort couchées sur
  le dos.
- Fichiers : `karma.gd`, `marchand.gd`, `rencontres.gd`, `aventure.gd`, `presences_salle.gd` ; tests `test_karma.gd`,
  `capture_karma.gd` (133 : gobelin achevé).

### 2026-10-31 — Karma, corps à fouiller, âmes
- **Karma** : clémence +1, cruauté −1 ; effets sur les mensonges des diablotins, les prix, l'or gagné, l'accueil des
  diablotins ; un Chevalier de la mort de plus sur chaque étage tous les 5 points négatifs (par paliers, il repart en
  remontant de 5). Remplace l'ancienne règle (« tuer un pacifique = un chevalier de plus » aussitôt).
- **Pacifiques** : les épargner rapporte un peu d'or et parfois un objet ; les tuer donne une âme.
- **Corps** : les ennemis vaincus laissent un corps à fouiller (comme un squelette) ; siphonner son âme le fait
  disparaître. **Âmes** : 1 par ennemi, 3 par chef, 5 par gardien ; 3 âmes = 1 point de caractéristique (les
  triangles rouges de l'écran des caractéristiques reviennent).
- Pas encore fait : quêtes (aucun système de quêtes pour l'instant).
- Fichiers : `scripts/logique/karma.gd` (nouveau), `aventure.gd` (`laisser_cadavre`, `cadavre`, `ames_de`),
  `rencontres.gd` (`epargner_pacifiques`, `accueil_diablotin`, `_noter_moralite`), `fouille.gd` (`fouiller_corps`),
  `personnage.gd` (`gagner_ames`, `distribuer_points`), `marchand.gd` (`prix_rachat`), `presences_salle.gd` (corps),
  `menu_navigation.gd`, `menu_caracteristique.gd`, `menu_marchand.gd`, `salles_bonus.gd`, `statistiques.gd` ;
  tests `test_karma.gd`, `capture_karma.gd`.

### 2026-10-31 — Premier bloc de salles : la cuisine
- **Blocs de salles** (`BlocsSalles`) : des lots d'images reliés porte à porte, posés tels quels dans l'étage ; le
  reste de l'étage reste aléatoire pour l'instant. Premier bloc : **cuisine** (salle à manger, cuisine, réserve,
  deux celliers), un par étage, deux entrées (bas de la salle à manger, arche du fond de la réserve).
- Images importées par `outils/importer_blocs.py` (zones relevées à la main, fond agrandi par IA).
- Fichiers : `scripts/logique/blocs_salles.gd`, `outils/importer_blocs.py` (nouveaux), `generateur_etage.gd`
  (`_poser_bloc`), `donjon.gd` (`_habiller_blocs`), `plan_salles.gd` (images de bloc réservées) ; tests
  `test_blocs.gd`, `capture_bloc_cuisine.gd`, `test_cartographie_salles.gd` (salles de bloc à part).
- À faire : pas encore d'emplacements de squelettes à fouiller dans les salles du bloc (`test_emplacements` : 41
  échecs, 36 avant, comme les prisons et les cryptes).

### 2026-10-31 — Retours sur la v0.3
- Les diablotins ne parlent plus de la **limite de dégâts subis** du Chevalier (elle reste secrète) : 14 informations.
  Si un compte l'avait apprise en v0.3, le glossaire ne la montre plus (`Rencontres.info_ennemi_valide`).
- **Objets divers** : catalogue vidé (l'utilisateur fera la liste) ; `ObjetsDivers.creer(nom, sorte, valeur,
  description)` et `depuis_catalogue(nom)` sont prêts. **Fouille** remise comme avant (50 rien, 35 or, 15 objet).
- Potions des ennemis en pourcentage : validé par l'utilisateur.

### 2026-10-31 — Chevalier caché, glossaire du compte, objets divers, potions, coffre près du cachot
- **Chevalier de la mort** : fiche et info-bulle en « ??? » (aucun chiffre).
- **Diablotins** : le Chevalier est expliqué un élément à la fois (15 informations au lieu de 5, la première ne liste
  plus toutes ses résistances) ; conseil « courir l'attire » corrigé (seul le bruit, chaînes brisées, l'attire).
- **Glossaire** (onglet du journal), lié au compte et gardé après une mort ; un diablotin ne redit jamais une
  information sur un ennemi, même dans une autre partie.
- **Salles pièges** désactivées ; **potions de niveau 1** : 40 PV / 40 mana ; **coffre des confiscations** à 3 salles
  au plus du cachot.
- **Catégorie « Divers »** (inventaire et marchand), clés affichées dans l'inventaire, objets divers trouvés sur les
  squelettes.
- Fichiers : `scripts/noyau/compte.gd`, `scripts/logique/objets_divers.gd` (nouveaux), `rencontres.gd`,
  `journal.gd`, `fiche_ennemi.gd` (interface et écran), `aventure.gd`, `donjon.gd`, `consommable.gd`, `ennemis.gd`,
  `fouille.gd`, `objet.gd`, `description_objet.gd`, `menu_inventaire.gd`, `menu_marchand.gd`,
  `choix_objet_combat.gd` ; tests : `test_aventure.gd` (glossaire, nouveautés), `capture_divers_glossaire.gd`
  (captures 110 à 115).

### 2026-10-31 — Nouvelle version Windows et règle de publication
- Release **v0.2** (version nettoyée) sur LE-Jeu-Godot.
- Règle de publication ajoutée (« Règles de maintenance ») : à chaque commit, seulement LE-Jeu-Godot, .exe refait
  et nouvelle release.

### 2026-10-31 — Grand nettoyage du code
- **Version Python supprimée** (décision de l'utilisateur) : les 188 fichiers de la racine (jeu pygame, `class/`,
  `images/`, `donnees/`, `outils/`, `REFERENCE_JEU.md`, `DOC_*.md`), avec `outils/exporter_donnees.py`,
  `outils/exporter_controle.py` et le test `test_controle` (≈ 290 écarts, la version Godot s'étant écartée).
  Récupérable dans l'historique git. Les commentaires qui renvoyaient aux fichiers .py ont été retirés.
- **Niveaux du héros supprimés** (et plus seulement désactivés) : expérience du héros, montée de niveau, points
  de caractéristique (triangles rouges de l'écran des caractéristiques), points passifs, compteur « Expérience
  reçue ». L'expérience des **compétences** (progression à l'usage) est conservée.
- **Récompenses des ennemis supprimées** : expérience, or et butin à leur mort (`Ennemis.loot`, paliers de
  butin, `Combat.recompence`, ligne « Récompenses » de la fiche d'un ennemi). Le chef d'un groupe lâche toujours
  son objet ; « Boss vaincus » est toujours compté.
- **Code mort retiré** : 21 fonctions jamais appelées (dont `Ui.texte_ombre`, `U.max_par`, `Musique.arreter`,
  `Talents.immunise`, doublon d'une vérification d'`Alterations`), 9 constantes, 13 valeurs de départ du donjon
  jamais lues (`nb_salle_par_etage = 15`, `nb_etages_donjon = 100`, compteurs d'ennemis...), 3 fichiers `.uid`
  orphelins, 9 anciennes images (`pnj/chevalier_1`, `geolier_1` à `4`, `diablotin_1` et `2`, deux images de
  `gobelins/`) et 8 images égarées (`salles_peintes/heros/course/*/idle_*.png`).
- Les anciennes sauvegardes se chargent toujours (les clés disparues sont simplement ignorées).
- Tests : `compiler_tout` et tous les `test_*` à 0 échec, sauf `test_emplacements` (36 échecs, déjà présents
  avant le nettoyage).
- **Deuxième passe** (demande de l'utilisateur) : **sphérier supprimé** (données, écran, tuile « Talents » et
  touche T, test `capture_talents` ; les fonctions sont gardées, voir « Règles du jeu ») ; **ancien mode du
  donjon supprimé** (`Aventure.ACTIF`, `Donjon.menace`, `menace_serieuse`, `compteur_menace` ; `test_descente`
  vérifie maintenant que le gardien reste vaincu) ; lignes « Niveau atteint » et « Talents appris » retirées du
  bilan de fin de partie ; dernières sauvegardes de la version Python effacées (`..\sauvegardes\`).

### 2026-10-31 — Lien de téléchargement
- Lien vers la dernière release Windows en tête de ce README (et du README racine de LE-Jeu-Ultime).

### 2026-10-31 — Version exécutable Windows
- **Le jeu s'exporte en .exe** (demande de l'utilisateur, pour faire jouer d'autres personnes) :
  `exporter_windows.bat` + `export_presets.cfg` ; résultat dans `..\export\` (zip d'environ 650 Mo).
- Correctif : `images/salles_peintes` et `images/objets_salles` ont un `.gdignore`, donc Godot ne les met pas
  dans le .exe. `SallePeinte.chemin` les lit maintenant à côté du .exe dans le jeu exporté (inchangé dans
  l'éditeur) ; le script d'export les y copie. Vérifié : salle du geôlier affichée dans une version exportée.
- Fichiers : `scripts/interface/salle_peinte.gd`, `export_presets.cfg`, `exporter_windows.bat`.

### 2026-10-30 — Donjon complet de 5 étages, quartier des prisons, écran de victoire
- **Donjon généré en entier au lancement** (demande de l'utilisateur) : `Donjon.nouveau` crée les 5 étages
  (`Donjon.NOMBRE_ETAGES`, choisi par l'utilisateur) : plan, images, population ; ≈ 400 salles en 0,6 s.
  Régénérer un étage efface d'abord ses anciens réglages (sinon il restait vide).
- **Victoire** : gardien du 5e étage vaincu puis « Monter » → écran de fin titré « VICTOIRE » (`ecran_mort.gd`,
  cause « victoire » ; `menu_navigation.faire_action`, `principal.gd`).
- **Quartier des prisons** (décision de l'utilisateur) : les images « prison » vont dans le quart de l'étage le plus
  loin du gardien (`PlanSalles.quartier_prisons`), et le cachot est la cellule la plus loin du gardien. Mesuré : toutes
  les prisons dans le quartier, cachot toujours une cellule (vérifié par `test_aventure`).
- Correctifs : « Étage le plus haut » et « Salles explorées » du bilan comptaient les salles de départ de tous les
  étages (marquées visitées dès leur création, donc maintenant les 5 étages) ; la liste du bilan débordait sous les
  boutons de l'écran de fin.
- Fichiers : `donjon.gd`, `plan_salles.gd`, `aventure.gd` (cachot), `menu_navigation.gd`, `principal.gd`,
  `ecran_mort.gd`, `statistiques.gd` ; test `test_aventure.gd` (5 étages, prisons, cachot). Capture 23 (victoire).
- **Fiches techniques des ennemis régénérées** (`python outils/fiches_ennemis.py`) après les changements du jour :
  résistances et faiblesses en pourcentage, groupes de 2 au plus, 80 % de salles vides ; textes du script adaptés.

### 2026-10-30 — Étages de 80 salles
- Demande de l'utilisateur : `GenerateurEtage.TAILLE_ETAGE` 50 → **80** (76 à 83 mesurées), `SALLES_CERCLES` 16 → 26
  (même part de l'étage). La voie départ → gardien garde sa longueur : les salles en plus vont aux branches et aux
  cercles. Carte jusqu'à 22 cases de large (17 avant) : la carte complète s'adapte (capture 22).
- Chaque apparence de salle reste unique par étage (98 apparences, `test_cartographie_salles` : 0 doublon, même
  qualité des portes).
- Correctif révélé par les grands étages : le cachot pouvait tomber pile à la limite de la moitié « loin du gardien »
  (salles à égalité de distance comptées avec la médiane) ; on compte maintenant les salles strictement plus près.
- Restent fixes par étage : 7 diablotins, 2 à 3 cachettes, 2 geôliers, 1 Chevalier, 2 rencontres, 6 salles bonus ;
  les groupes d'ennemis suivent le nombre de salles (20 % des salles ordinaires, ≈ 13 par étage).
- Fichiers : `generateur_etage.gd`, `aventure.gd` (cachot), `test_grands_etages.gd`.

### 2026-10-30 — Chaque apparence de salle une seule fois par étage
- Demande de l'utilisateur : sur les 98 apparences (49 images × miroir), aucune ne revient deux fois dans un étage.
  `PlanSalles.attribuer` répartit désormais les apparences sur tout l'étage d'un coup (affectation au meilleur total
  des scores, méthode hongroise `_affectation`) au lieu de choisir salle par salle ; `VERSION` 7 (les étages déjà
  attribués sont refaits). Environ 56 salles par étage pour 98 apparences.
- Mesuré sur 60 étages (`test_cartographie_salles`, qui vérifie aussi l'unicité) : aucun doublon, aucun passage sans
  porte, toutes les formes qui ont une image exacte la reçoivent toujours, pas de porte condamnée en plus. Les
  cryptes, prisons et grandes salles servent maintenant aussi aux salles à deux passages.
- Fichiers : `plan_salles.gd` (`attribuer`, `_affectation`, `_evaluer`), `test_cartographie_salles.gd`.

### 2026-10-30 — Menu Options, moins d'ennemis, diablotins précis, info-bulles lisibles
- **Menu Options** (`ecrans/menu_options.gd`, `Ecrans.options`) depuis le menu principal et le menu pause : volume de la
  musique de 0 à 100 % (barre, − / +, flèches), enregistré dans `user://options.cfg` (`Musique.regler_volume`).
- **Moins d'ennemis** (décision de l'utilisateur : « très peu ») : 80 % des salles ordinaires sans groupe, 20 % avec un
  seul ; 2 ennemis au plus par groupe, loup compris (`Aventure.GROUPES_PAR_SALLE`, `MAX_PAR_GROUPE`). Environ 8 groupes
  par étage au lieu de 33.
- **Diablotins** : au lieu de « à l'est », ils donnent le chemin depuis leur salle : « à 3 salles d'ici, en partant par
  la sortie de gauche (ouest) » (plus court chemin, `Rencontres.direction`) ; leurs mensonges ont la même forme.
- **Arme de départ sans bonus** (« Épée physique médiocre », `GenerationObjets.generer_arme_nue`) et **coffres des
  salles bonus** à rang étage + 1 (étage + 2 avant), décisions de l'utilisateur.
- **Info-bulles d'objets** : les lignes trop longues passent à la ligne (elles étaient coupées) ; la bulle s'élargit
  puis rapetisse si elle dépasse l'écran.
- Fichiers : `musique.gd`, `menu_options.gd` (nouveau), `ecrans.gd`, `menu_demarrage.gd`, `menu_pause.gd`, `aventure.gd`,
  `rencontres.gd`, `generation_objets.gd`, `personnage.gd`, `salles_bonus.gd`, `description_objet.gd`, `menu_inventaire.gd`.

### 2026-10-30 — Objets : type dans le nom, caractéristique possible sur les armes
- Choix validés par l'utilisateur (salles bonus à +4, pourcentages avant le blocage, pourcentages additionnés,
  options par emplacement). Les armes peuvent aussi donner une caractéristique (poids dégâts 2, caractéristique 2,
  pénétration 1). Chaque objet porte son type dans son nom : physique, magique ou élémentaire (accordé :
  « Bottes magiques communes »), à la place de « runique » et « enchantée ».
- Fichiers : `generation_objets.gd` (`OPTIONS_ARMES`, `ADJECTIFS_ORIENTATION`, `nom_avec_type`), `test_des_armes.gd`.

### 2026-10-30 — Refonte des objets et des résistances
- Règles de l'utilisateur (voir « Défense », « Objets » et « Armure anti-boss » plus haut) : 2 points de défense
  = 1 dégât bloqué, défense générale et résistance spécifique sans cumul, vulnérabilités et résistances en
  pourcentage à part ; résistance au poison supprimée ; objets à une seule option (caractéristique, défense,
  dégâts d'un des 3 grands types, pénétration) ; armes à une famille ; armure anti-boss dans un coffre ancien.
- Ennemis : loup +40 % feu, squelette +40 % contondant et −20 % perforant, chaman −15 % feu/froid/foudre et +40 %
  ombre, boss +50 % / −60 % (mêmes chiffres, en pourcentage) ; objets lâchés par un chaman : élémentaires.
- Écrans : onglet Défense refait (défenses en points, dégâts bloqués et pourcentages pour les 9 types),
  description des objets (nouvelles lignes, « −20 % » pour une résistance en %), inventaire (rés. magique et
  élémentaire), fiche ennemi (vulnérabilités, résistances en points et en %).
- Correctif : le diablotin disait « il se moque de des lames ».
- Sauvegardes de test effacées (accord de l'utilisateur).
- Choix de Claude validés ensuite par l'utilisateur : salles bonus à +4, ordre et addition des pourcentages,
  répartition des options par emplacement.
- Fichiers : `degats.gd`, `generation_objets.gd` (réécrit), `alterations.gd`, `ameliorations.gd`, `formules.gd`,
  `objet.gd`, `objets.gd`, `personnage.gd`, `ennemis.gd`, `gobelin.gd`, `creatures.gd`, `aventure.gd`,
  `rencontres.gd`, `salles_bonus.gd`, `presences_salle.gd`, `description_objet.gd`, `fiche_ennemi.gd`,
  `menu_caracteristique.gd`, `menu_inventaire.gd` ; tests `test_des_armes`, `test_creatures`, `test_aventure`
  (coffre du gardien, une seule option), `exporter_fiches_ennemis`, `capture_menus`. Tous les tests à 0 échec ;
  `test_controle` : 294 écarts avec la version Python (attendu).

### 2026-10-29 — Nouvelles règles des caractéristiques
- Règles de l'utilisateur (voir « Caractéristiques » plus haut) : endurance +10 PV et +2 PV/min, force +2 dégâts
  physiques, dextérité +2 % critique physique, +1 % toucher, +1 % esquive, intelligence +2 dégâts arcane/ombre/chaos
  et +1 % critique magique, sagesse +2 dégâts feu/froid/foudre et +1 % critique élémentaire (nouvelle statistique
  `chance_de_coup_critique_elementaire`), nouvelle caractéristique **Mana** (+10 mana max, +2 mana/min).
  Lumière : la plus forte d'intelligence et sagesse ; poison : pas de critique. Les anciens effets (armure, résistances,
  dégâts critiques, puissance magique, mana de la sagesse) sont retirés.
- Héros : toutes les caractéristiques à 0 (70 PV, 10 mana) ; valeurs de base gardées (toucher, esquive, critique,
  parade). Ennemis : mêmes règles, force/dextérité/intelligence/sagesse à 0, endurance divisée par 5 pour garder leurs
  PV (choix de l'utilisateur), 2 ou 3 de Mana.
- Régénération en minutes réelles pendant l'exploration (`Personnage.regenerer`), arrêtée en combat et dans les menus ;
  plus de régénération en fin de combat.
- Autel de sang : Mana fait partie des caractéristiques possibles (+1, inchangé). Altérations qui changent une
  caractéristique (Vigueur, Sérénité, Sape de force...) : leurs effets suivent les nouvelles règles (`Alterations.CONVERSIONS`).
- Lance de test : jamais confisquée par le geôlier (`Arme.est_lance_de_test`, marque `lance_de_test` ; reconnue aussi
  dans les anciennes parties : rang 0, 100 dégâts perforants).
- Prérequis des sorts corrigés : feu, froid, foudre demandent la sagesse (l'intelligence avant), perforant la force (la
  dextérité avant), lumière l'intelligence ou la sagesse (`Sorts.ATTRIBUT_ELEMENT`).
- Écran des caractéristiques refait : six caractéristiques avec leur effet par point ; ressources et régénérations par
  minute, précision, les trois critiques ; onglet « Dégâts » avec **tous** les types (arcane et chaos compris) : dés,
  bonus de caractéristique, d'objets, pourcentages, moyenne et critique. Plus de niveau ni d'expérience, ni de
  « bonus passifs » (ces points ne se gagnent plus).
- Anciennes parties : la caractéristique Mana est ajoutée à 0 et l'endurance passe à 10 PV par point
  (`Personnage._migrer_caracteristiques`) ; les caractéristiques déjà acquises sont gardées.
- Tests : `test_pv`, `test_des_armes`, `test_creatures`, `test_aventure` (la lance reste au héros) mis à jour : 0 échec,
  sauf la vérification « un chasseur erre de salle en salle » de `test_aventure`, qui dépend de l'étage tiré (elle
  échoue aussi avec la graine 2 ; le tirage a changé avec le Mana des ennemis) ; `test_controle` : 304 écarts avec le
  jeu Python (297 avant) ; `compiler_tout`, `test_descente` 0 échec.

### 2026-10-29 — Musique de fond en boucle
- Demande de l'utilisateur : jouer en boucle la musique de son dossier Musique (« Baldur's Gate Dark Alliance — Elf Song
  Tavern », 2 min 01). Copiée dans `audio/musique/elf_song_tavern.mp3` ; nouvel autoload `Musique`
  (`scripts/noyau/musique.gd`) qui la lance au démarrage, en boucle, à −8 dB, et continue pendant la pause.
- Vérifié : autoload chargé, boucle active, lecture en cours ; `compiler_tout` 0 échec.

### 2026-10-28 — Gobelins : poursuite à 0,85
- Retour de l'utilisateur après essai : poursuivre au pas (≈ 0,15) est trop facile ; poursuite montée à 0,85 hauteur
  de héros par seconde, animation adaptée (`PresencesSalle.COURSE_GOBELINS`, paramètre `course` de `_avancer`, passé
  par l'état « poursuite »). La ronde, la recherche et la fuite des pacifiques restent au pas.
- Test `capture_marches_gobelins.gd` complété (0,85 mesuré) : 0 échec ; `capture_marches`, `capture_aventure`,
  `test_aventure` 0 échec.

### 2026-10-28 — Marches des gobelins branchées dans le jeu
- Demande de l'utilisateur : brancher les marches vues dans l'aperçu. Les gobelins qui se déplacent marchent
  (guerrier, archer, chaman, féticheur), au rythme de leur animation en ronde comme en poursuite (choix de l'utilisateur
  parmi trois : les poursuites deviennent bien plus lentes, environ 0,13 à 0,19 hauteur de héros par seconde au lieu
  de 1,04). Section « Animations du combat ».
- `outils/importer_animations_marche.py` : 4 gobelins (`HAUTEURS` 256 px), clé `visible` dans `animations.json`
  (geôlier réimporté, mêmes images). `scripts/interface/presences_salle.gd` : `marche_gobelin`, `haut_tete` (sortie de
  `_gobelin`), `rapport_marche_gobelin`, `taille_membre`, `vitesse_gobelins`, `_gobelin_en_marche` ; `_avancer` (vitesse
  gardée dans `e["v_marche"]`). Images : `images/pnj/gobelin_<sorte>_anim/` (≈ 31 Mo).
- Test : `tests/capture_marches_gobelins.gd` (capture 110) 0 échec ; `capture_marches`, `capture_aventure`,
  `test_aventure`, `test_creatures` 0 échec.

### 2026-10-28 — Aperçu des marches des gobelins (avant branchement)
- Demande de l'utilisateur : voir les marches faites par Grok pour 4 gobelins avant de les brancher. Nouveaux :
  `outils/apercu_marches_gobelins.py`, `tests/voir_marches_gobelins.gd/.tscn`, `voir_marches_gobelins.bat` (section
  « Animations du combat »). Rien n'est changé dans le jeu. Mesures : 12 img/s ; foulée (hauteur de corps par image)
  archer 0,0235, féticheur 0,0190, guerrier 0,0151, chaman 0,0138.

### 2026-10-28 — Testeur d'étage ; deux bugs trouvés par lui
- Demande de l'utilisateur : savoir en combien de temps on finit l'étage 1. `tests/testeur_etage.gd` +
  `testeur_etage.bat` (section « Testeur d'étage ») : il joue l'étage dans le vrai jeu et écrit un rapport. Ajouts au
  jeu pour lui : `SallePeinte.pilote_actif` / `pilote` (direction donnée comme un stick, ignorée en jeu normal),
  `Auto.actions_combat` et `Auto.journal_combats` (compteurs).
- **Bug corrigé — ennemis inoffensifs après un contact pendant un fondu** : un ennemi qui touchait le héros pendant
  une transition (fondu d'entrée, passage) émettait un contact ignoré par l'écran (passage en cours), mais marqué comme
  émis : plus aucun ennemi de la salle ne lançait de combat jusqu'à la sortie. Le gardien qui touchait le héros à son
  entrée devenait impossible à combattre. Le contact n'est plus émis tant que le héros n'a pas la main
  (`PresencesSalle`, `salle.actif`), et un contact ignoré peut se redéclencher (`menu_navigation._contact`).
- **Bug corrigé — deuxième capture** : `Aventure.capturer` lisait `joueur.arme_equipee` sans protection ; après une
  première capture (arme confisquée, valeur vide), la seconde plantait. Lecture par `U.ga`. Même correction dans
  `tests/test_logique.gd`, qui échouait pour la même raison (il va de nouveau jusqu'au bout).
- **Premiers résultats** (6 parties, graines 2000 à 2003, 28/10) : le testeur **trouve le gardien en 5 à 14 minutes
  estimées** (environ 10 en moyenne), après avoir vu une vingtaine à une quarantaine de salles ; il ne l'a vaincu
  qu'une fois (**15 min 43 s** estimées, 25 salles visitées) : le joueur automatique joue trop mal pour le battre
  (14 fois les PV d'un gobelin, héros sans équipement trouvé) et meurt aussi souvent contre des gobelins seuls. Les
  geôliers l'ont capturé souvent (jusqu'à 7 fois en 10 minutes avant qu'il apprenne à fuir). Sortie abandonnée à
  revoir : **porte6, passage de gauche** (salle et miroir). Ces temps sont des minimums : un joueur réel hésite,
  consulte la carte, fouille, parle aux diablotins et cherche ses affaires après une capture.
- Testeur rendu robuste en chemin : chemin qui évite les autres sorties, retour vers le gardien une fois vu (et
  exploration si le chemin est inconnu), fuite devant les chasseurs, arrêt après 3 défaites contre le gardien, une
  image de jeu au moins par décision (une boucle sans image figeait le temps), rapport écrit après chaque partie.
- `tests/capture_aventure.gd` adapté aux salles paisibles (le diablotin arrive après les gobelins ; il vérifie que
  les gobelins quittent sa salle et que le geôlier reste) : 0 échec ; `test_aventure.gd` 0 échec.

### 2026-10-28 — Salle porte 3 : sol redessiné à la main
- Retour de l'utilisateur (bloqué en jeu dans cette salle) : le détourage automatique ne reliait la porte de gauche
  au sol que par un couloir en biais de quelques pixels derrière le gros pilier, la sortie du fond était sur une
  bosse de sol dans le vide, bords très dentelés. Sol redessiné (`outils/zones.py remplacer porte3 marche 0 ...`) :
  on contourne le pilier par devant pour atteindre la porte de gauche, bord lisse ; un reste d'obstacle retiré.
  `zones.py verifier porte3` : 0 échec (le héros atteint le bord gauche, salle et miroir).

### 2026-10-28 — Grandes salles refaites, lueur sur les sorties praticables
- Retour de l'utilisateur : les grandes salles étaient « un cauchemar » à naviguer. Constat : leurs sorties (posées
  par Claude à l'import) ne correspondaient à aucune ouverture visible (rectangle au milieu du sol, petits carrés
  dans les coins) et le bord du sol (redessiné par Grok le 27/10 avec `outils/zones.py`) avait jusqu'à 147 points.
- `outils/sorties_grandes_salles.py` (nouveau) : pour les 10 grandes salles, relevé à l'œil sur l'image
  (`C:\IA\pont-blender\zones\vues`) : sortie du fond au pied de l'arche, de la porte, de l'escalier ou de l'allée
  visible ; sorties de côté sur une ouverture visible de ce côté (escalier, arche, porte), sinon sur le bord de
  l'image ; sol lisse d'une quinzaine de points qui contient les sorties ; points d'arrivée devant chaque sortie.
  Obstacles et premier plan gardés (piliers des salles 5 et 9), un brasero ajouté en obstacle (salle 4). Écrit dans
  les données et dans `outils/zones_manuelles/` (historique : `python outils/zones.py annuler <id>`).
- **Lueur des sorties** (`SallePeinte._creer_lueurs`, toutes les salles) : calque additif posé sur le décor, sous les
  personnages et le premier plan. Chaque sortie praticable (ni murée ni condamnée : `sortie_praticable`, la liste
  `sorties_condamnees` vient de `definir_portes`) a un rideau de lumière dorée qui monte de son seuil (arche, porte,
  escalier) et une flaque au sol ; une sortie sur le bord de l'image luit le long du bord ; le bas (retour), plus
  discrètement. Pulsation lente (2,6 s). Réglages : `COULEUR_LUEUR`, `INTENSITE_LUEUR` (0,75), `HAUTEUR_LUEUR`.
- Les salles de prison (importées par Grok dans la nuit, mêmes 4 sorties que les grandes salles) ne sont pas
  touchées : l'utilisateur les fera reprendre après Grok, qui travaille dessus.
- Tests : `tests/capture_lueurs.gd` (nouveau, captures 109) 0 échec ; `capture_salles_peintes.gd` 0 échec (un premier
  passage, lancé pendant la modification de `salle_peinte.gd`, avait échoué sur un passage ; son message d'échec dit
  maintenant pourquoi) ; `test_collisions_salles.gd -- grande` : 0 échec (20 salles avec les miroirs : le héros
  court partout sans quitter le sol ni traverser d'obstacle).

### 2026-10-28 — Salles paisibles : diablotin et succube sans autres ennemis
- Demande de l'utilisateur : dans une salle où se trouve un diablotin et/ou une succube, **aucun autre ennemi**, sauf
  les geôliers et le Chevalier de la mort. `Aventure.salle_paisible`, `ecarter_des_salles_paisibles` : à la création
  de l'étage, les groupes de gobelins tombés dans ces salles sont déplacés dans d'autres salles ordinaires (aucun
  perdu, même densité) ; aussi appliqué à la lecture d'une salle (anciennes parties). Les porteurs créés par une
  capture n'y vont pas ; un groupe ou un porteur qui poursuit le héros ne l'y suit pas (`menu_navigation`). Les
  chasseurs vont toujours partout.
- Cachot : repli si tous les culs-de-sac sont plus près du gardien que la moitié des salles (la salle ordinaire la
  plus loin du gardien). Constat : sur les grands étages, 99 fois sur 100 les culs-de-sac sont des salles bonus ou
  celle du gardien, et le cachot était déjà la salle ordinaire la plus loin du gardien (pas un cul-de-sac).
- Tests : `test_aventure.gd` (nouveau `_salles_paisibles` : 20 étages, 160 salles paisibles, aucun intrus même après
  une capture, aucun groupe perdu) 0 échec ; le cachot respecte « loin du gardien » sur 199 étages sur 200 (le dernier
  est un cas limite). Fiches techniques régénérées.

### 2026-10-28 — Chevalier : Usure une fois sur deux, 6d2 de mana retirés
- Demande de l'utilisateur : chaque coup du Chevalier qui touche a **une chance sur deux de poser Usure** (altération
  de la lame, `type_alteration`) et **retire 6d2 de mana** au héros (`Aventure.CHEVALIER` : `usure`, `vol_mana` ;
  `vol_mana_des` sur l'ennemi, lu par `Combat._infliger_degats` pour tout lanceur qui l'a ; pas sur un coup raté ni
  partiel ; jamais plus que le mana restant).
- Affichage : « −N mana » en bleu au-dessus de l'**orbe de mana** (`EffetsCombat.signaler_texte(..., pres_mana)`,
  `EffetsDessin.post_traitement`) ; les autres chiffres du héros restent au-dessus de l'orbe de vie.
- Tests : `test_aventure.gd` mesure 400 coups (Usure ≈ 47 % des coups qui touchent, en comptant celle du tranchant ;
  6 à 12 de mana) ; son test des mensonges des diablotins a maintenant sa propre graine (il échouait ≈ 3 % du temps
  selon le hasard des tests précédents). `capture_combat_chevalier.gd` 0 échec. Fiche technique régénérée.

### 2026-10-27 — Chevalier : retours en garde de Grok, 12d2 tranchant + 6d2 ombre
- Animations de Grok branchées (`C:\ia image\ennemis\chevalier de la mort\retour`) : après chaque attaque il se relève
  jusqu'à sa pose de repos (`retour_A`, `retour_B`), et l'attaque B commence par une courte transition depuis la pose
  de repos (`bonus_debut_B`). Plus de fondu ni de saut : début et fin des attaques identiques au pixel près à la pose
  de repos. `outils/importer_combat_chevalier.py` (341 fichiers).
- **Dégâts : 12d2 tranchant + 6d2 ombre** (demande de l'utilisateur ; 2d12 + 1d2 avant) : 18 à 36 avant armure,
  27 en moyenne, très réguliers.
- Tests : `capture_combat_chevalier.gd` (garde levée à l'impact, épée au coup, il se relève, retour en garde sans
  fondu) 0 échec ; `test_aventure` 0 échec. Fiches techniques régénérées.

### 2026-10-27 — Geôlier et Chevalier au rythme de leur marche (plus de glissade)
- Retour de l'utilisateur : le geôlier glissait sur le sol. Sa marche de Grok est lente (≈ 0,19 hauteur de héros/s à
  12 images/s) alors qu'il avançait ≈ 2 fois plus vite en ronde et 6 fois en poursuite (chevalier : ≈ 3 fois).
  **Choix de l'utilisateur** : tous deux avancent toujours au rythme de leur animation, en ronde comme en poursuite
  (geôlier ≈ 0,19, chevalier ≈ 0,18 hauteur de héros/s ; le héros marche à 0,81) ; et l'image suit la distance
  parcourue (`parcouru`), une foulée par image.
- Foulée mesurée sur les images : Grok a stabilisé la marche sur place, donc dans la vue de profil le pied posé recule
  à la vitesse où le personnage devrait avancer (`outils/importer_animations_marche.py`, `foulee` dans
  `animations.json` : geôlier 0,0137, chevalier 0,0117 hauteur d'image par image).
- Code : `PresencesSalle.vitesse_marche`, `_avancer` (vitesse des marcheurs, distance au sol), `_marche_animee`.
  Le temps de traversée d'une salle hors de vue (chevalier ≈ 9 s, geôlier 6 s) ne change pas.
- Tests : `capture_marches.gd` (2 s de marche = 24 images, pour les deux) 0 échec ; `test_aventure`,
  `capture_aventure`, `compiler_tout` 0 échec ; fiches techniques régénérées.

### 2026-10-27 — Le geôlier marche (animations de Grok)
- Marche du geôlier faite par Grok (`C:\ia image\ennemis\geollier\marche`, 4 vues : dos 46, face 53, profil 52,
  trois quarts 29 images, 12 images/s) branchée dans les salles, comme celle du Chevalier : la vue suit sa direction,
  miroir pour la gauche (profil, trois-quarts), première image quand il s'arrête.
- Code commun aux deux chasseurs : `outils/importer_animations_marche.py` (nouveau ; `importer_animations_chevalier.py`
  l'appelle pour le chevalier) → `images/pnj/<nom>_anim/` + `animations.json` (nombre d'images et cadence, lus par
  le jeu au lieu d'être écrits dans le code) ; `PresencesSalle.MARCHES`, `images_marche`, `vue_marche`,
  `_marche_animee` (remplacent `images_chevalier`, `vue_chevalier`, `_chevalier_anime`). Images fixes gardées.
- Essai à jouer : `voir_geolier.bat` (`tests/voir_geolier.tscn`) : un geôlier fait sa ronde dans la salle de la
  porte 2 ; sa première capture échoue (pacte « baiser »), la suivante mène au cachot.
- Test `tests/capture_marches.gd` (capture 108 : 4 geôliers dans les 4 directions et le chevalier) 0 échec ;
  `test_aventure`, `capture_aventure`, `compiler_tout` 0 échec. Fiche technique du geôlier régénérée.

### 2026-10-27 — Résistances du chaman (fiche de l'utilisateur)
- « particularité des chamans.odt » appliquée : 15 % de résistance au feu, au froid et à la foudre, 40 % de faiblesse
  à l'ombre (`Gobelin.RESISTANCES_PAR_SOUS_CLASSE`, posées par `definir_attribut_gobelin` : chamans ordinaires, chefs,
  porteurs et gardiens chamans ; la faiblesse/force tirée du gardien remplace la valeur de son type).
- L'utilisateur valide les valeurs proposées pour les loups et les squelettes (entrée suivante).
- `test_creatures.gd` vérifie aussi le chaman (20 dégâts bruts → 17 en feu/froid/foudre, 28 en ombre) : 0 échec ;
  `test_aventure` et `compiler_tout` 0 échec ; fiches techniques régénérées (plus d'écart pour le chaman).

### 2026-10-27 — Loups et squelettes, Chevalier à 2d12 + 1d2
- **Loups et squelettes** (`scripts/logique/creatures.gd`, classe `Creatures`), dès le premier étage. Décidé par
  l'utilisateur (fiches dans `C:\ia image\ennemis\loup` et `...\squelette`) : loup faible au feu (−40 %), frappe
  perforant, toujours avec un archer ou un chaman gobelin ; squelette résiste au perforant (20 %), faible au
  contondant (−40 %), frappe 1d10 tranchant, peut être seul, accompagné seulement de squelettes (et d'un féticheur).
  **Proposé par Claude, validé par l'utilisateur** : loup 14–18 PV, morsure 1d8 ; squelette 18–22 PV ; un loup suit 50 % des groupes
  qui ont un archer ou un chaman (`Aventure.CHANCE_LOUP`), 25 % des groupes sans chef ni pacifiques sont des
  squelettes (`CHANCE_GROUPE_SQUELETTES`), un féticheur en mène 20 % à partir de 2 (`CHANCE_FETICHEUR_SQUELETTES`),
  groupe de squelettes plus lent (0,45 au lieu de 0,58, `VITESSE_SQUELETTES`, clé `vitesse_poursuite` de la présence).
- Leurs dés comptent tels quels (`des_fixes`) : précision de l'utilisateur, le « dé un cran plus bas » est un réglage
  fait à la main pour les gobelins, pas une règle pour tous les ennemis. IA : leur seule attaque (`classe` « creature »
  dans `Ennemis.mecanique_ennemis`). Composition des groupes : `Aventure.membres`.
- Images : une image de Grok par créature détourée (BiRefNet, module `rembg`) et cadrée comme les gobelins
  (`outils/importer_loup_squelette.py` → `images/gobelins/loup01.png`, `squelette01.png`) ; image fixe qui respire.
- **Chevalier de la mort : 2d12 tranchant + 1d2 ombre** (2d6 + 1d6 avant), demande de l'utilisateur : « que le joueur
  réalise que c'est un combat ingagnable » (3 à 26 dégâts, 14,5 en moyenne, contre 100 PV).
- Objectif de l'utilisateur : se concentrer sur le premier étage, qu'un joueur moyen termine en environ une heure.
- Incident : `outils/importer_creatures.py` (images fixes du Chevalier et des geôliers) a été écrasé par erreur, puis
  restauré depuis l'historique de la session qui l'avait écrit (avec sa modification « lanternes »).
- Tests : `test_creatures.gd` (nouveau) 0 échec ; `test_aventure`, `test_grands_etages`, `test_pv`, `test_des_armes`,
  `compiler_tout` 0 échec ; captures `tests/capture_creatures.gd` (105 salle, 106-107 combat). Fiches techniques
  régénérées (loup et squelette complètes).

### 2026-10-27 — Fiches techniques des ennemis
- Demande de l'utilisateur : un document par ennemi, dans son dossier, qui décrit tout ce qui le compose.
  `outils/fiches_ennemis.py` + `tests/exporter_fiches_ennemis.gd` (section « Fiches techniques des ennemis ») :
  12 fiches .odt (gobelins : règles communes, guerriers (combattant, lancier, défenseur), archer, sorcier, féticheur,
  chaman ; Chevalier de la mort, geôlier, diablotin, succube ; loup et squelette, pas encore dans le jeu).
- Écart relevé : la fiche du chaman (« particularité des chamans.odt » : 15 % de résistance au feu, au froid et à
  la foudre, 40 % de faiblesse à l'ombre) n'est **pas encore dans le jeu**.
- Relevé aussi en lisant le code : les gobelins possèdent des compétences que leur IA n'utilise jamais (un archer
  a Coup d'épée, Botte secrète et Cri de guerre) ; les fiches les listent à part.

### 2026-10-27 — Héros à 100 PV, ennemis à pleins dégâts
- Décision de l'utilisateur : le héros démarre à **100 PV** (`Personnage.PV_BASE_HEROS` = 70, plus 2 PV par point
  d'endurance comme avant : 30 au départ) ; la réduction commune des dégâts des ennemis est **retirée**
  (`Ennemis.MULTIPLICATEUR_DEGATS_ENNEMIS` 0,68 → 1, constante gardée pour pouvoir la remettre). Gardés, au choix de
  l'utilisateur : les dés des ennemis un cran plus bas que ceux du héros et le plafond des coups subis par le Chevalier.
- Les anciennes sauvegardes gardent leurs PV.
- Tests mis à jour : `test_pv.gd` (100 PV), `test_aventure.gd` (le Chevalier a ses propres animations de combat).
  0 échec : compiler_tout, test_pv, test_aventure, test_descente, test_des_armes, test_butin, test_soins, test_fouille.
  Deux tests échouent pour une raison sans rapport avec ces changements (non vérifié sur la version d'avant) :
  `test_logique.gd` lit `joueur.arme_equipee` sur un héros sans arme ; `test_controle.gd` relève 297 écarts avec le
  jeu Python, dont la version Godot s'est écartée.

### 2026-10-27 — Chevalier de la mort en combat : centré, toutes les images, fin d'attaque en fondu
- Retours de l'utilisateur : mal centré (impression étrange quand il frappe), coupure à la fin de l'attaque, images
  manquantes dans la parade.
- **Centrage** : ancré au milieu du casque (le bas de l'image mêle cape et pointe d'épée) et placé au milieu de
  l'écran, face au héros (`centre_combat`, `MenuCombat.placer_ennemis`) : son épée s'abat sur le héros.
- **Toutes les images** (une sur deux avant), compressées BPTC pour la mémoire ; la garde redescend par toutes
  les images de la montée (une sur trois avant).
- **Parade sans saut** : le coup du héros attend que la garde soit levée (avant, quand le coup arrivait vite, la
  parade démarrait à moitié levée).
- **Fin d'attaque** : les sources s'arrêtent accroupi, épée au sol, sans retour à la pose debout : fondu de 0,35 s
  vers la pose de repos. Une vraie animation de retour (faite par Grok) le remplacerait.
- Tests : `capture_combat_chevalier.gd` 0 échec (garde levée à l'impact, épée au coup, fondu), `capture_combat_anime.gd`
  (gobelins) 0 échec.

### 2026-10-27 — Le Chevalier de la mort animé en combat (attaques et parades)
- Animations de Grok branchées : deux attaques (épée qui s'abat au moment du coup) et deux parades (au lieu
  d'accuser les coups, il lève l'épée à l'horizontale juste avant que le coup du héros arrive). Détails :
  section « Animations du combat ». Les animations du dossier « recevoir dégats » s'appellent « attaque_2_horizontal »
  dans leur notice : elles servent de parade (c'est ce qu'elles montrent).
- Fichiers : `outils/importer_combat_chevalier.py` (nouveau), `outils/importer_animations.py` (l'appelle),
  `scripts/interface/combat_anime.gd` (jeu d'images propre `anim_combat`, parades anticipées, pas de mort
  obligatoire), `scripts/logique/aventure.gd`, `images/combat_anime/gobelins/chevalier/`, `donnees/combat_anime.json`.
- Test `tests/capture_combat_chevalier.gd` (captures 43_chevalier_*) : 0 échec (garde levée à l'image d'impact
  quand le coup du héros arrive, épée qui s'abat au coup du chevalier, deux échanges ; un coup raté ne déclenche
  pas de parade). Godot plante parfois en quittant ce test, après le BILAN (sans effet sur le résultat).
  `tests/capture_combat_anime.gd` (gobelins) : toujours 0 échec. Essai jouable `voir_combat_chevalier.bat`.

### 2026-10-27 — Le Chevalier de la mort frappe vraiment 2d6 tranchant + 1d6 ombre
- Vérification demandée par l'utilisateur. Les dés étaient bons, mais la réduction commune des ennemis
  (`Ennemis.MULTIPLICATEUR_DEGATS_ENNEMIS`, ×0,68) s'appliquait aussi à lui : 1 à 8 tranchant + 1 à 4 ombre
  (moyenne 7,1 au lieu de 10,5). **Correctif** : `Aventure.creer_imbattable` remet ses pourcentages de dégâts
  physiques et magiques à 1.
- Mesuré sur 400 vrais coups (`Combat.infliger_degats`, héros de départ neuf à chaque coup) : 3 à 18 subis,
  moyenne 10,3 ; environ 18 % de coups ratés ; parade du héros (2 %) : moitié des dégâts tranchants. Restent,
  comme pour toute attaque : les altérations du type tranchant (Saignement, Usure) parfois posées sur le héros,
  et un rare critique magique (×1,25 sur l'ombre, 2 coups sur 400).
- `tests/test_aventure.gd` : 0 échec.

### 2026-10-27 — Zones en ligne de commande pour Grok Bot
- L'utilisateur trouve l'éditeur pénible et veut confier les retouches à Grok Bot, qui lance des commandes sur le
  PC : `outils/zones.py` (voir, lister, ajouter, remplacer, deplacer, retirer, couche, annuler, verifier) et sa
  notice `GROK_ZONES.md` (rôle de chaque couleur, règles, méthode). Section « Zones en ligne de commande ».
- Essayé sur grande5 (ajout, refus de retirer une sortie, refus d'un point hors image, annulations : salle revenue à
  l'identique) ; `verifier grande5` : BILAN collisions 0 échec.

### 2026-10-27 — Éditeur de zones : rouvre la dernière salle
- Sans salle demandée, l'éditeur rouvre la dernière salle affichée (`user://editeur_zones_derniere_salle.txt`).
- Pour essayer puis corriger : rester dans l'éditeur (Tab marche / édition), le banc `essai_grande5` ne sert qu'à voir.

### 2026-10-27 — Éditeur de zones : héros caché pendant l'édition
- Le héros masquait la salle : il est caché en édition et revient en marchant (Tab) ; **H** le montre ou le
  cache, **P** le pose sous la souris et le montre.

### 2026-10-27 — Éditeur de zones des salles
- Demande de l'utilisateur : un petit outil pour définir soi-même les zones. `editeur_zones.bat` ouvre
  `scenes/outils/editeur_zones.tscn` (`scripts/outils/editeur_zones.gd`) : tracer, déplacer, retirer les zones de
  sol, d'obstacles, de premier plan et les points des sorties, zoom, annuler, essayer la salle en marchant (Tab),
  enregistrer (Ctrl+S). Commandes : section « Éditeur de zones ».
- Les zones enregistrées vont aussi dans `outils/zones_manuelles/<id>.json`, que `detourer_sols.py` (`detourage`,
  `appliquer`) et `carte3d.py` (`appliquer`) font passer devant leurs propres calculs : plus rien ne les écrase.
- Test `tests/test_editeur_zones.gd` (tracer, Ctrl+Z, déplacer un point, enregistrer puis relire ; remet porte2 comme
  avant) : 0 échec. Vérifié aussi : le fichier réécrit garde toutes les autres données de la salle à l'identique.
  Capture hors écran `tests/captures/62_editeur_zones.png` (`-- <salle> --capture`).

### 2026-10-27 — Banc d'essai jouable de la grande salle 5
- Pour essayer la maquette 3D invisible avant de l'étendre aux autres salles : `essai_grande5.bat` lance
  `tests/essai_grande5.tscn` (script `tests/essai_grande5.gd`) : héros seul dans la grande salle 5, sans ennemis,
  sorties murées, commandes du jeu. **F1** affiche la maquette par-dessus l'image (sol, obstacles, premier plan,
  sorties, emprise des pieds).
- `-- --capture` : capture `tests/captures/61_essai_grande5.png` (maquette visible) puis quitte (vérifié hors écran).
- Correctif : F1 ne faisait rien (l'écran d'exploration garde toutes les touches dans `Ecran._input`) ; elle est
  maintenant lue à chaque image (`Input.is_physical_key_pressed`).
- Aucun changement du jeu lui-même.

### 2026-10-27 — Vue coupée par ce qui n'est pas du sol, sols corrigés à la main dans 3 salles
- **Correctif** : depuis le nouveau détourage, les piliers sont des creux du sol et plus des « obstacles » ; ils ne
  coupaient donc plus la vue des ennemis (on ne pouvait plus se cacher derrière). `SallePeinte.vue_bouchee` : tout
  ce qui n'est pas du sol (pilier, rocher, mur) coupe maintenant la vue. Test `capture_aventure.gd` adapté (il
  cherche lui-même deux points du sol séparés par un pilier).
- **Sols ajoutés à la main** (`REGLAGES[...]["ajouts"]` de `outils/detourer_sols.py`) là où la profondeur se
  trompait : dalles du fond du cul-de-sac 1, allée dallée du fond de la grande salle 10, chemin vers la brume de la
  grande salle 3 (le héros n'atteignait pas le fond).

### 2026-10-27 — Essai : maquette 3D invisible sous la grande salle 5
- Idée de l'utilisateur : reproduire grossièrement l'image en 3D avec des formes simples, posées directement sur
  l'image ; le joueur voit l'image, mais marche sur la maquette. Essai sur **grande5** (`outils/carte3d.py`).
- **Caméra** retrouvée : horizon à la ligne 302 (profondeur de l'image), champ de vision 65°, œil à 2,05 m,
  inclinée de 4,4° vers le haut ; un héros de 1,80 m mesure 184 px au bas de l'image (comme avant).
- **Maquette** : sol, 2 piliers (cylindres de 14 m), socle de mousse, rebord gauche, gravats, rocher, masse du
  bord droit (blocs), chacun posé par des points de l'image au sol. Contrôle :
  `C:\IA\pont-blender\carte3d\grande5_maquette.png` (arêtes de la maquette, quadrillage d'un mètre, héros témoins).
- **Dans le jeu** : la maquette projetée remplace le détourage de la salle : sol praticable, obstacles (emprise au
  sol), premier plan (silhouette des piliers et de la masse : le héros passe derrière et est « Caché »), taille
  du héros à chaque ligne (table de perspective calculée par la caméra). Rien à changer dans le moteur.
  Écrit dans `outils/detourage/grande5.json` (clé `carte3d` : caméra et formes en mètres).
- Test `tests/capture_carte3d.gd` (captures 60_carte3d_N) : devant, derrière les piliers, au fond ; le pied du
  pilier et le rocher arrêtent le héros ; « BILAN carte 3D : 0 échec(s) ».

### 2026-10-27 — Le Chevalier de la mort marche (animations de Grok)
- Dans les salles, le chevalier n'est plus une image fixe : il marche avec les animations de Grok
  (`C:\ia image\ennemis\chevalier de la mort\marche`, 4 vues). La vue suit sa direction : **de dos** s'il
  s'éloigne, **de face** s'il vient vers le spectateur, **profil** ou **trois-quarts** sur les côtés (miroir pour la
  gauche) ; immobile, il garde la première image de sa vue. En combat, son image fixe reste.
- Images recadrées sur une même boîte (les pieds ne sautent pas d'une vue à l'autre), 360 px de haut :
  `python outils/importer_animations_chevalier.py` → `images/pnj/chevalier_anim/` (55 + 31 + 37 + 36 images).
- Fichiers : `outils/importer_animations_chevalier.py` (nouveau), `scripts/interface/presences_salle.gd`
  (`VUES_CHEVALIER`, `vue_chevalier`, `_chevalier_anime`, `t_bouge`). Test des collisions : on peut choisir les
  salles par le début de leur nom (`-- grande`, `-- porte`...), `-- toutes` dépassant 10 minutes. Détourage : réglage
  propre au cul-de-sac 1 (`REGLAGES` : tolérance 9 px) pour inclure le fond du couloir.

### 2026-10-27 — Sols de toutes les salles détourés à nouveau, 7 diablotins, cachot loin du gardien
- **Sols** : les 25 salles (salle 1 et 2, portes 1 à 6, culs-de-sac 1 à 7, grandes salles 1 à 10) ont une nouvelle
  zone de marche calculée sur l'image (profondeur + SAM, voir « Sol détouré automatiquement ») à la place des
  polygones tracés à la main : on marche sur ce qui est du sol dans l'image, les bases de piliers, marches,
  braseros, murs et gravats arrêtent le héros. Points d'arrivée ramenés sur le sol, 13 emplacements de squelettes
  déplacés de quelques pixels.
- **7 diablotins par étage** (décision de l'utilisateur ; 1 à 2 avant).
- **Cachot** : le cul-de-sac le plus loin de la salle du gardien (à au moins 3 salles du départ) ; avant, le plus
  loin du départ, donc souvent à côté du gardien (« les geôliers ne devraient pas me rapprocher autant de la salle
  du boss »).
- Fichiers : `outils/detourer_sols.py` (nouveau), `outils/detourage/` (nouveau), `outils/importer_salles.py`,
  `outils/importer_grandes_salles.py`, `donnees/salles_peintes/*.json`, `donnees/objets_salles.json`,
  `scripts/interface/salle_peinte.gd` (`sur_le_sol`), `scripts/logique/aventure.gd` (`DIABLOTINS_PAR_ETAGE`,
  `CACHOT_DEPART`, choix du cachot) ; test `test_aventure.gd` (7 diablotins, cachot loin du gardien).

### 2026-10-27 — Geôliers : 6 s par salle
- Un geôlier met **6 s** à traverser une salle quand il parcourt l'étage (décision de l'utilisateur ; ≈ 5 s avant,
  tiré de sa vitesse). Le chevalier garde ≈ 9 s. Les autres choix de l'entrée précédente sont validés par
  l'utilisateur. Fichiers : `scripts/logique/aventure.gd` (`DUREE_SALLE`, `duree_salle`), test `test_aventure.gd`.

### 2026-10-27 — Le chevalier et les geôliers parcourent l'étage
- **1 Chevalier de la mort et 2 geôliers par étage** (décision de l'utilisateur ; avant : 0 chevalier à l'étage 1,
  1 ensuite, et 1 geôlier). La colère ajoute toujours des chevaliers.
- **L'étage vit** : le chevalier part du milieu de l'étage, puis le chevalier et les geôliers vont de salle en salle
  au hasard à la recherche du héros, à leur vitesse, dans tout l'étage (seul l'affichage est limité à la salle du
  héros). Ils entrent par la porte de la salle d'où ils viennent et repartent par une porte.
- **Combat** : il attire tous les chasseurs de l'étage vers la salle du héros. **Action bruyante** (chaînes
  brisées) : le chevalier à plus de 3 salles se téléporte à 3 salles et va vers le héros ; les geôliers vont vers la
  salle du bruit sans se téléporter. **Courir** n'alerte plus que les ennemis de la salle (avant : 3 s de course
  faisaient venir le chevalier 5 s plus tard ; supprimé, comme `Aventure.bruit`, `BRUIT_COURSE`, `DELAI_BRUIT` et le
  signal `PresencesSalle.bruit`).
- Choix de Claude, à valider : temps pour traverser une salle (6 hauteurs de héros à la vitesse de poursuite :
  chevalier ≈ 9 s, geôlier ≈ 5 s) ; ils ne vont jamais dans la salle du gardien ; la ronde dans la salle du héros
  dure aussi une traversée avant de repartir ; les chasseurs sont figés pendant les écrans de combat, de dialogue
  et de pause.
- Correctif : à l'ouverture du coffre des confiscations, c'est bien l'arme qu'on portait qui est rééquipée (elle
  est rendue en premier ; avant, une autre arme du coffre pouvait prendre sa place).
- Fichiers : `scripts/logique/aventure.gd` (`CHEVALIERS_PAR_ETAGE`, `GEOLIERS_PAR_ETAGE`, `centre_etage`,
  `chasseurs`, `duree_salle`, `prochaine_salle`, `changer_de_salle`, `avancer_chasseurs`, `attirer`, `vacarme`),
  `scripts/interface/presences_salle.gd` (`faire_venir` par une porte, `chasseurs_en_ronde`, `quitter`, état
  « depart », signal `parti`), `scripts/interface/salle_peinte.gd` (`point_entree`), `scripts/ecrans/menu_navigation.gd`
  (`_faire_vivre_l_etage`, `_chasseur_parti`, `_bruit`, combat qui attire) ; test `test_aventure.gd` (milieu de
  l'étage, errance sur 10 minutes, combat, vacarme, 9 s par salle).

### 2026-10-27 — Grands étages (≈ 50 salles, carrefours, cercles) et grandes salles
- **Étages deux fois plus grands** (décision de l'utilisateur : environ 50 salles, 29 avant ;
  `GenerateurEtage.TAILLE_ETAGE`). Voie principale plus longue (16 salles + étage − 1, au plus 24 ; 12 avant).
  Des **branches** partent surtout des salles à 1 ou 2 passages, qui deviennent des **carrefours** (12 en moyenne
  par étage). Des **cercles** : des tours de salles en rectangle qui partent d'une salle et y reviennent, plus des
  boucles entre deux salles voisines éloignées par le chemin (au moins 6 salles) et quelques petites boucles
  (5 à 6 boucles en moyenne, au moins 2). Salles bonus et marchand comme avant. Mesuré sur 200 étages :
  49 à 51 salles en moyenne, de 47 à 53.
- **Grandes salles** (10 images de l'utilisateur) : tous les carrefours (3 ou 4 passages) reçoivent une grande
  salle, avec une sortie au fond, des passages sur les bords gauche et droit du sol et le retour par le bas. Voir
  « Grandes salles = carrefours » plus haut.
- Choix de Claude, à valider : longueurs des branches (2 à 6), tailles des cercles (1 à 3 cases sur 1 ou 2),
  4 boucles entre salles éloignées, 12 % de petites boucles ; emplacement des sorties de chaque grande salle
  (planche de contrôle) ; hauteur du héros dans chaque grande salle. **Inchangé, à décider** : le nombre de
  Chevaliers de la mort, de geôliers et de diablotins par étage reste le même alors que l'étage a deux fois plus
  de salles (les groupes de gobelins, eux, sont tirés salle par salle et suivent la taille).
- `PlanSalles.VERSION` 6 : les salles des parties enregistrées reçoivent leur image à nouveau (les anciens étages
  gardent leur plan de 29 salles ; seuls les nouveaux étages sont grands).
- Fichiers : `scripts/logique/generateur_etage.gd`, `plan_salles.gd` (`grande_salle`, `BONUS_CARREFOUR`,
  `formes_couvertes` avec les bords), `scripts/interface/salle_peinte.gd` (`fond_hd`),
  `scripts/ecrans/menu_navigation.gd` (bords murés), `outils/importer_grandes_salles.py` (nouveau),
  `donnees/salles_peintes/grande1..10.json`, `images/salles_peintes/grande1..10/` (nouveaux) ; tests
  `test_grands_etages.gd` (nouveau), `test_cartographie_salles.gd` (bords non condamnés), `capture_salles_peintes.gd`
  (grandes salles).

### 2026-10-27 — Diablotins menteurs sur le donjon, diablotin animé
- **Mensonges** (fiche de l'utilisateur `diablotin 1.odt`, fréquence décidée par l'utilisateur) : une réponse à
  « Cet étage ? » sur trois est un mensonge sur le **donjon**, jamais sur les ennemis ni sur les affaires confisquées :
  fausse direction de la cachette ou du pupitre, salle secrète ou coffre plein d'or qui n'existent pas, lame bénie
  « qui blesse le Chevalier de la mort ». Le mensonge va dans le journal comme une vraie information (il y est marqué
  `mensonge` pour les tests, sans que le joueur le voie) ; après une fausse direction, la vraie n'est plus jamais donnée.
  Remplace « ils ne mentent plus » de l'entrée précédente.
- **Diablotin animé** (animations de Grok, `C:\ia image\ennemis\diablotin\diablotin 01`) : il respire en boucle
  dans la salle et **rit** quand le héros s'approche (1,5 hauteur de héros), puis toutes les 8 à 16 s (choix de Claude).
  Il ne flotte plus. Toutes les images sont recadrées sur une même boîte (les pieds ne bougent pas), réduites à
  320 px de haut : `python outils/importer_animations_diablotin.py` → `images/pnj/diablotin_anim/` (48 + 73 images).
  Les anciennes images fixes `diablotin_1/2.png` ne servent plus.
- Fichiers : `scripts/logique/rencontres.gd` (`CHANCE_MENSONGE`, `mensonges_diablotin`, `repondre`, `noter_journal`),
  `scripts/interface/presences_salle.gd` (`ANIMS_DIABLOTIN`, `_rire_diablotin`, `image_diablotin`),
  `outils/importer_animations_diablotin.py` (nouveau) ; test `test_aventure.gd` (mensonges rangés avec l'étage,
  environ 1 sur 3, pas de vérité après un mensonge).

### 2026-10-27 — Chevalier de la mort, diablotins messagers, journal, geôlier et succube en images
- **Le Sans-Visage devient le Chevalier de la mort** (fiche de l'utilisateur) : 300 PV ; chaque coup qu'il subit
  est ramené à 1 ou 2 dégâts (3 sur un critique : `Degats._encaisser`, `plafond_degats`) ; il frappe 2d6 tranchant
  + 1d6 ombre (dés imposés `des_fixes`, pas réduits d'un palier : `Formules.des_type`) ; plus lent que le héros qui
  marche (0,36) ; il traque le héros sur au moins 2 salles (« traque ») ; le **bruit** (3 s de course dans une
  salle, chaînes du prisonnier brisées) fait venir le chevalier le plus proche dans la salle 5 s plus tard
  (`Aventure.bruit`, signal `PresencesSalle.bruit`, `faire_venir`). Image détourée (salle et combat).
- **Diablotins** (fiche de l'utilisateur) : ils ne mentent plus ; ils transmettent au compte-gouttes, sans jamais
  se répéter dans la partie, des informations sur le Chevalier de la mort (ses 5 points, dans l'ordre), l'étage,
  les affaires confisquées après une capture, et des conseils ; 2 réponses par diablotin, puis il disparaît.
- **Journal du joueur** : nouvel écran (`scripts/ecrans/journal.gd`), touche **J** ou menu Pause ; il garde tout ce
  que les diablotins ont appris, par rubrique.
- **Geôlier** en images (4 variantes, provisoires : l'utilisateur les retravaillera) ; **succube** plus grande
  (1,3 hauteur de héros au lieu de 1).
- Images : `python outils/importer_creatures.py [chevalier|geolier]` (nouvel importeur commun : boîte, points et
  objets tenus par image) → `images/pnj/chevalier_1.png`, `geolier_1..4.png`, `images/gobelins/chevalier_de_la_mort.png`.
- Choix de Claude, à valider : vitesse 0,36 ; bruit = 3 s de course cumulées dans une salle ou chaînes brisées,
  arrivée 5 s plus tard ; 2 réponses par diablotin ; textes des conseils ; diablotins qui ne mentent plus (annulé
  le jour même : voir l'entrée « Diablotins menteurs sur le donjon »).
- Fichiers : `scripts/logique/aventure.gd`, `rencontres.gd`, `degats.gd`, `formules.gd`,
  `scripts/interface/presences_salle.gd`, `combat_anime.gd`, `auto.gd`, `ecrans.gd`, `scripts/ecrans/menu_navigation.gd`,
  `menu_pause.gd`, `journal.gd` ; tests `test_aventure.gd` (chevalier, bruit, diablotins), `capture_aventure.gd`
  (capture 104 : journal).

### 2026-10-27 — La succube et ses pactes
- Nouvelle créature, la **succube** (un étage sur deux, à partir du premier) : pas de combat ; elle échange un pacte
  contre des PV max, perdus pour toujours. Petits pactes (25 %) : Voile, Carte de chair, Baiser du geôlier ; grands
  pactes (50 %) : Apaisement, Pacte de mort (détail dans « Ce que contient un étage »). Dialogue en deux temps
  (petits / grands pactes) puis confirmation ; elle disparaît une fois le pacte scellé. Nouvelle statistique
  « Pactes scellés ».
- Images : trois variantes détourées (`python outils/importer_succube.py`, SAM ; une boîte et des points par
  image dans `CORPS`, la queue dans `QUEUES`, miettes retirées) → `images/pnj/succube_N.png`.
- Pacte de mort : la mort se déroule normalement (le combat s'arrête), puis `menu_navigation._apres_action` la
  rattrape (`Aventure.relever_par_pacte`) au lieu d'ouvrir l'écran de fin, et réaffiche la salle du cachot.
- Choix de Claude, à valider : la succube est sur les étages impairs (1, 3, 5...) ; Voile : caché en marchant dans
  l'ombre, pas en courant ; le PV max cédé est pris sur les PV max du moment et les PV actuels sont ramenés au
  nouveau maximum.
- Fichiers : `scripts/logique/aventure.gd` (`PACTES`, `ETAGES_SUCCUBE`, pactes, `_deplacer`), `rencontres.gd`
  (`succube`), `statistiques.gd`, `scripts/interface/presences_salle.gd` (image, vue réduite par le Voile,
  `retirer_parties`), `salle_peinte.gd` (`pacte_voile`), `carte.gd` (`carte_de_chair`, marques),
  `scripts/ecrans/menu_navigation.gd` (Baiser, Pacte de mort, Voile), `outils/importer_succube.py`,
  `images/pnj/succube_1..3.png` ; tests `test_aventure.gd` (`_pactes`), `capture_aventure.gd` (captures 101 à 103).

### 2026-10-27 — Gobelins plus grands et fidèles au combat, portes franchissables tout de suite
- **Taille** : dans les salles, un gobelin mesure 0,8 hauteur de héros (0,55 avant) ; chef et porteur × 1,35, gardien
  × 1,7, comme en combat (`PresencesSalle.TAILLE_GOBELIN`, `Ennemis.MINI_BOSS` / `BOSS["taille"]`).
- **L'image est l'ennemi affronté** : les gobelins d'un groupe, d'un porteur et du gardien sont tirés une fois
  (sorte et image, `Aventure.membres`, gardés dans la présence et donc dans la sauvegarde), dessinés tels quels dans
  la salle, puis recréés à l'identique au combat (`generer_gobelin` / `generer_mini_boss_gobelin` /
  `generer_boss_gobelin` acceptent une [classe, sous-classe] imposée). Lancier et défenseur, sans animation,
  apparaissent avec leur image fixe du combat, qui respire. Les anciennes sauvegardes tirent leurs membres à la
  première lecture.
- **Portes** : on franchit une porte dès qu'elle commence à s'ouvrir, sans attendre la fin de l'animation
  (`SallePeinte.libre` / `porte_fermee` : seule une porte « fermee » arrête le héros).
- Tests : `test_aventure.gd` (le combat oppose les gobelins dessinés), `capture_portes.gd` (passage pendant
  l'ouverture ; la sortie est écoutée dès le premier pas).
- Fichiers : `scripts/interface/presences_salle.gd`, `scripts/interface/salle_peinte.gd`, `scripts/logique/aventure.gd`,
  `scripts/logique/gobelin.gd`, `tests/test_aventure.gd`, `tests/capture_portes.gd`.

### 2026-10-27 — Les gobelins ont leurs images dans les salles
- Dans le donjon d'aventure, les gobelins qui rôdent (groupes, chefs, porteurs, gardien de l'étage) ne sont plus des
  capsules vertes : ils sont dessinés avec les animations de repos du combat (guerrier, archer, sorcier, chaman,
  féticheur), qui respirent, et se tournent dans le sens où ils marchent. Chaque gobelin prend une sorte tirée de son
  numéro ; le chef et le gardien gardent leur couronne (posée sur la tête), le porteur son sac, les pacifiques sont
  plus pâles. Le gobelin blessé est la dernière image de l'animation de mort, dans une flaque de sang.
- L'apparence ne disait pas encore la sorte de gobelin qu'on affronte (corrigé le même jour, entrée ci-dessus).
- Fichiers : `scripts/interface/presences_salle.gd` (`SORTES_GOBELINS`, `TEINTE_PACIFIQUE`, `_gobelin`).

### 2026-10-27 — Le diablotin a son image
- Dans les salles du donjon d'aventure, le diablotin n'est plus un triangle violet : il est dessiné avec les images
  générées (`C:\ia image\ennemis\diablotin`), détourées. Chaque diablotin prend une des deux variantes (selon son
  numéro), se tourne vers le héros et flotte légèrement ; même taille qu'avant (0,5 hauteur de héros). Le texte de
  la conversation dit désormais « diablotin rouge » (et non plus violet).
- Nouvelle image = la déposer dans le dossier source puis `python outils/importer_diablotin.py` (détourage SAM, GPU ;
  une boîte par image dans `BOITES`, la fourche fine dans `FOURCHES`) ; ajouter le fichier à `IMAGES_DIABLOTIN`.
- Fichiers : `outils/importer_diablotin.py`, `images/pnj/diablotin_1.png`, `diablotin_2.png` (nouveaux) ;
  `scripts/interface/presences_salle.gd` (`IMAGES_DIABLOTIN`, dessin du diablotin), `scripts/logique/rencontres.gd`.

### 2026-10-26 — Décor 2D « salle porte 2 » et assemblage
- La salle porte 2 devient un décor 2D en calques identique à l'image (portes séparées, bougie qui vacille,
  poussière), et une nouvelle salle symétrique 16/9 est composée avec ses sprites. Pas encore utilisées par le jeu.
- Fichiers : `assets_2d/salle_porte_2/*`, `scenes/2d/salle_porte_2_2d.tscn`, `scenes/2d/assemblage_salle_porte_2.tscn`,
  `scripts/2d/flamme.gdshader` (nouveaux) ; `scripts/2d/decor_2d.gd` (vent, flammes, particules réglables),
  `tests/capture_entree_ruine_2d.gd` (5 captures).

### 2026-10-26 — Décor 2D « entrée en ruine »
- L'image de référence de l'entrée en ruine devient un décor 2D en calques : 16 sprites (piles, arcs, murs du fond,
  sol, fougères, fond de forêt) et une scène `scenes/2d/entree_ruine_2d.tscn` identique à l'image, avec vent dans les
  fougères et pollen en option. Pas encore utilisée par le jeu.
- Fichiers : `assets_2d/entree_ruine/*`, `scenes/2d/entree_ruine_2d.tscn`, `scripts/2d/decor_2d.gd`,
  `scripts/2d/vent_vegetation.gdshader`, `tests/capture_entree_ruine_2d.gd` (nouveaux).

### 2026-10-26 — Assets 3D « entrée en ruine »
- Nouveaux assets 3D générés dans Blender (41 `.gltf` dans `assets_3d/entree_ruine/`) et scène 3D
  `scenes/3d/entree_ruine.tscn`, reproduction de l'image `mvpaev34yv4my7.jpeg` de la banque « entrée en ruine ».
  Pas encore utilisés par le jeu. Version 2 : scène refaite pour coller à l'image (48 assets, 99 instances),
  brouillard allégé ; les textures découpées dans l'image ont été abandonnées.
- Fichiers : `assets_3d/entree_ruine/*`, `scenes/3d/entree_ruine.tscn`, `scripts/3d/scene_assets_blender.gd`,
  `tests/capture_entree_ruine.gd` (nouveaux).

### 2026-10-26 — Moins de grimoires, sorts tirés au hasard, arme gardée après une capture
- **Pour le joueur** : environ 0,7 grimoire par étage au lieu de 2 à 3 (pupitre un étage sur deux, plus de
  grimoire garanti dans les cachettes, un gobelin soigné donne plutôt une clé). Un grimoire apprend un **sort au
  hasard, déjà amélioré** ; on ne choisit son sort qu'au début de la partie (le Grimoire ne propose plus d'en
  apprendre). Après une capture, **l'arme se retrouve toujours** dans le coffre des confiscations.
- `Aventure` (`CHANCE_PUPITRE`, `CONTENUS_CACHETTES`, `CHANCE_LIVRE_GOBELIN`, `POINTS_LIVRE`, `lire_livre`,
  `ameliorer_au_hasard`, `capturer`), `Rencontres`, `menu_magie` (message) ; `test_aventure.gd`.

### 2026-10-26 — Ennemis qui rôdent plus lents
- **Pour le joueur** : les ennemis des salles marchent et poursuivent environ 20 % moins vite (demande de
  l'utilisateur). Ronde 0,28 → 0,22 ; poursuite : gobelins 0,72 → 0,58, porteur 0,62 → 0,5, Sans-Visage
  0,55 → 0,45, geôlier 0,8 → 0,64, gardien 0,6 → 0,48 (× la vitesse de course du héros, qui marche à 0,45).
- `PresencesSalle.VITESSE_RONDE`, `VITESSE_POURSUITE`.

### 2026-10-26 — Le donjon d'aventure (exploration à la Fear & Hunger)
- **Pour le joueur** : on n'est plus attaqué en entrant dans une salle. Les ennemis y **rôdent, visibles** (formes
  simples en attendant leurs animations) : on peut les contourner, se cacher (immobile dans l'ombre, piliers entre
  eux et soi), fuir, ou foncer sur eux pour combattre. Repéré, on est poursuivi, parfois jusque dans la salle
  suivante. Nouveau bouton **« Fuir »** en combat. Les ennemis **ne donnent plus rien** et il n'y a **plus de
  niveaux** ; sorts (grimoires) et équipement se trouvent en explorant : pupitre, râtelier, cachettes secrètes,
  coffres, chefs de groupe. **Sans-Visage** invulnérables et **geôliers** (capture : réveil au cachot, affaires
  dispersées dans l'étage, certaines sur des porteurs). **Diablotins** menteurs une fois sur deux, **choix moraux**
  (gobelin blessé, prisonnier, autel de sang), **gobelins pacifiques** à ne pas tuer, **clés** et salles bonus
  verrouillées (cadenas sur la carte). Le boss garde sa salle ; « Monter » une fois le gardien vaincu.
  Les messages longs passent à la ligne. Valeurs choisies par Claude, à valider (tableau plus haut).
- Nouveaux : `Aventure`, `Rencontres`, `PresencesSalle`, `ecran_dialogue.gd`, `FEUILLE_DE_ROUTE_AVENTURE.md` ;
  modifiés : `Donjon` (plus de combat d'office, `boss_vaincu`), `Combat` (`issue`, `tenter_fuite`, `chance_fuite`),
  `Degats` (invulnérable), `Ennemis.mort_au_combat` (récompenses désactivées), `Personnage.verifier_montee_niveau`,
  `SallePeinte` (ombre, vue coupée, présences), `menu_navigation` (contacts, E, verrous, poursuivants), `menu_combat`
  (« Fuir », silhouette sombre), `SallesBonus` (coffre verrouillé meilleur), `Carte` (cadenas), `Ui.message`
  (retour à la ligne), `Statistiques` (fuites, captures, pacifiques tués, cachettes, grimoires), `Auto` (fuit le
  Sans-Visage) ; tests `test_aventure.gd`, `capture_aventure.gd`, `sonde_cachettes.gd`, `test_logique.gd` et
  `test_descente.gd` adaptés.

### 2026-10-20 — Coffres et étagères retirés de la fouille
- **Pour le joueur** : il ne reste que les squelettes à fouiller dans les salles ; les coffres et les
  étagères, qui juraient avec le décor peint, n'apparaissent plus (même dans une partie déjà commencée).
  Les potions, l'aiguille piégée et le vieux plan qu'ils donnaient disparaissent avec eux. Les coffres des
  salles bonus (« Coffre découvert ! ») ne changent pas.
- `Fouille` (règles du squelette seules, nettoyage des anciens tirages), `SallePeinte` (plus d'objet
  accroché au mur), `donnees/objets_salles.json` (30 emplacements de squelette), `outils/importer_objets.py`,
  images `coffre_*` et `etagere_*` supprimées ; tests `test_fouille.gd`, `capture_fouille.gd`.

### 2026-10-20 — Boss à 1 PA, dés des ennemis d'un palier plus bas
- **Pour le joueur** : le boss n'agit plus qu'une fois par tour ; tous les ennemis font moins mal, chaque
  dé de dégâts descendant d'un palier (1d12 → 1d10, 1d10 → 1d6, 1d6 → 1d4, 1d4 → 1d2).
- Choix proposés par Claude, validés par l'utilisateur le 2026-10-20 : 1d2 reste 1d2 (pas de palier plus bas) ; 1d8 (dé bonus d'arme
  de rang 4, absent de la liste) devient 1d6 ; les soins des ennemis (lumière) ne sont pas réduits.
- Fichiers : `scripts/logique/formules.gd`, `scripts/logique/ennemis.gd`, `tests/test_des_armes.gd`.

### 2026-10-20 — Fouille des salles
- **Pour le joueur** : des coffres, des squelettes et des étagères apparaissent dans les salles (0 à 2 par
  salle, au hasard, 4 variantes de chaque). En s'approchant, « Fouiller (E) » : or, potions, un équipement
  sur un squelette, un vieux plan qui dévoile la carte de l'étage... ou une aiguille piégée dans un coffre.
  Chaque objet ne se fouille qu'une fois. Les 3 anciennes images d'essai sont remplacées par les 12 nouvelles.
- `scripts/logique/fouille.gd` (règles, tirage), `SallePeinte` (objets posés sur leurs emplacements, portée
  de fouille), `menu_navigation.gd` (invite, touche E / bouton X), `Carte.etats_salles` (salles dévoilées),
  `Statistiques` (« Objets fouillés »), `donnees/objets_salles.json` (34 emplacements), `outils/importer_objets.py`
  (détourage des fonds unis), tests `test_fouille.gd`, `test_emplacements.gd`, `capture_fouille.gd`
  (`capture_objets.gd` retiré).

### 2026-10-20 — Premiers objets posés dans les salles (essai)
- **Pour le joueur** : un squelette assis contre un pilier et une niche murale (livres, poteries) dans la
  salle porte 5, un coffre dans la salle porte 1. On passe devant ou derrière eux, on ne les traverse
  pas. Pas encore d'interaction (la fouille reste à définir).
- `outils/importer_objets.py` (images nettoyées dans `images/objets_salles/`), `donnees/objets_salles.json`,
  `SallePeinte` (objets, ombres, emprise), test `tests/capture_objets.gd`.

### 2026-10-20 — Arrivées cohérentes dans la salle porte 6
- **Pour le joueur** : en entrant dans la salle porte 6 par le côté gauche (ou droit en miroir), on
  arrive devant la porte, plus devant le passage sans porte (on repartait ensuite par la porte, ce qui
  cassait l'immersion). En revenant dans une salle déjà quittée, on réapparaît devant l'ouverture par
  laquelle on en était sorti.
- `PlanSalles.sortie_vers` : ouverture prise (`sortie_prise`), sinon porte plutôt que passage
  (`types_sorties`, nouveau champ des .json de salle écrit par `outils/importer_salles.py`), sinon la
  première. `menu_navigation._franchir` retient la sortie prise.
- Nouveau test `tests/test_arrivees.gd` : 8 713 passages sur 40 donjons × 3 étages, 1 529 avec deux
  ouvertures vers la même salle (567 en salle porte 6) ; 0 échec ; aucun passage sans porte peinte.
- Fichiers : `scripts/logique/plan_salles.gd`, `scripts/ecrans/menu_navigation.gd`,
  `outils/importer_salles.py`, `donnees/salles_peintes/*.json`, `tests/test_arrivees.gd`.

### 2026-10-20 — Zones des salles revues, premier plan détouré au pixel
- **Pour le joueur** : le héros n'est plus coupé par des rectangles quand il passe derrière un pilier,
  un mur ou des éboulis : les 13 salles « porte » et « cul-de-sac » ont maintenant un premier plan
  détouré au pixel (comme les salles 1 et 2). Plus de mur invisible entre les deux portes de gauche
  de la salle porte 2 ; la porte de gauche de la salle porte 3 n'est plus cachée derrière le décor
  (on l'atteint par l'avant) ; le passage de gauche de la salle porte 6 s'atteint facilement.
- Corrections faites dans `test_salle` (voir son README), puis réimport (`outils/importer_salles.py`).
  Toutes les sorties ont au moins 40 points franchissables (sonde sur chaque salle et son miroir).
- Nouvel outil `outils/affiner_premier_plan.py` : affine les polygones de premier plan d'une salle de
  test_salle en masque au pixel (GrabCut d'OpenCV, `pip install opencv-python-headless`), l'installe
  avec ses miroirs ; aperçus `tests/captures/premier_plan_<id>.png`.
- Fichiers : `donnees/salles_peintes/*.json`, `images/salles_peintes/*/masque.png` et `piliers.json`,
  `outils/affiner_premier_plan.py`.

### 2026-10-20 — Course du héros refaite dans toutes les directions
- **Pour le joueur** : nouvelle animation de course de dos, de face et en diagonale (refaite par Grok
  dans `C:\ia image\personnage pour donjon\animation de course\` ; anciennes versions rangées dans
  `ancien_dos\` et `ancien_bras\`), en plus du profil refait plus tôt. Même format (8 images de
  448 × 448 par direction, pieds sur la même ligne) : rien à régler dans le moteur. Marche,
  respiration et animations de combat inchangées.
- Fichiers : `images/salles_peintes/heros/course/` (copiés par `outils/importer_salles.py`,
  `importer_heros`).

### 2026-10-20 — Les portes ne s'ouvrent plus toutes seules
- **Pour le joueur** : une porte s'ouvre seulement quand on marche vers elle pour la franchir. Avant,
  elle s'ouvrait dès que le héros passait près d'elle, ou dès l'arrivée dans certaines salles (porte
  voisine de celle par où l'on entre).
- `SallePeinte._pousser_porte` (appelée à chaque pas) remplace le déclenchement par la distance
  (`PORTEE_PORTES` supprimée) ; `PORTEE_POUSSEE` = 0,15 hauteur du héros, car le bord du sol arrête
  souvent ses pieds 4 à 8 px avant la zone de la porte.
- `tests/capture_portes.gd` : héros immobile devant une porte → elle reste fermée ; il marche vers elle
  → elle s'ouvre, puis il la franchit ; arrivée par la porte de gauche de la salle porte 2 → la porte du
  fond reste fermée.
- Fichiers : `scripts/interface/salle_peinte.gd`, `tests/capture_portes.gd`.

### 2026-10-20 — Nouvelle course de profil
- **Pour le joueur** : le héros court vers la gauche et la droite avec la nouvelle animation de profil
  (refaite dans `C:\ia image\personnage pour donjon\animation de course\`, l'ancienne est rangée dans
  `ancien_profil\`). Mêmes dimensions (8 images de 448 × 448, pieds sur la même ligne) : rien à régler
  dans le moteur. Les 6 autres directions sont inchangées.
- Fichiers : `images/salles_peintes/heros/course/left/`, `.../right/` (copiés par
  `outils/importer_salles.py`, fonction `importer_heros`).

### 2026-10-20 — Idées pour varier la boucle de jeu
- `IDEES_GAMEPLAY.md` : 8 propositions (fouille des salles, choix avant le combat, événements à
  choix, portes et clés, pièges à éviter, objectif par étage, ennemis variés, progression entre
  parties), avec un tableau de suivi. Rien n'est codé : les règles restent à décider.

### 2026-10-20 — Portes qui s'ouvrent dans les salles peintes
- **Pour le joueur** : en s'approchant d'une porte peinte qui a son animation (8 portes des salles
  porte 1 à 5), on la voit s'ouvrir avant de la franchir ; elle reste ouverte ensuite, et la porte par
  laquelle on arrive est déjà ouverte. Les portes condamnées restent fermées.
- Correctif : la « porte du mur » de la salle porte 4 était impossible à franchir (sa zone de sortie
  s'arrêtait 1 px au-dessus du sol praticable). Zone corrigée dans `test_salle/porte4.json` (et son
  miroir), puis réimportée.
- `outils/importer_salles.py` : copie les animations des portes (réduites à 0,75, ≈ 36 Mo) et écrit
  `portes_animees` ; cherche par son nom un fichier source déplacé (l'image de la salle 1 a été rangée
  dans `salle 1\`, `test_salle/salle.json` pointe encore vers l'ancien emplacement).
- Nouveau test `tests/capture_portes.gd` (captures 60 à 68).
- Valeurs choisies par moi, à ajuster si besoin : `VITESSE_PORTES` = 1,5 (et `PORTEE_POUSSEE` = 0,15,
  voir l'entrée suivante).
- Fichiers : `scripts/interface/salle_peinte.gd`, `scripts/ecrans/menu_navigation.gd`,
  `outils/importer_salles.py`, `donnees/salles_peintes/porte1..5.json`,
  `images/salles_peintes/porte1..5/portes/`, `tests/capture_portes.gd`.

### 2026-10-20 — Dé bonus réservé aux attaques de l'arme, « +x % d'un élément » corrigé
- **Pour le joueur** : le dé bonus d'une arme ne s'ajoute plus qu'à ses attaques (Coup d'épée,
  Frénésie, Coup de lance, Balayage, Coup de marteau, Fracasser) ; les sorts gardent leurs propres
  dés (Marteau de givre lancé avec un marteau n'en profite plus). L'amélioration « +x % de dégâts de
  foudre » (ou d'un autre élément) ne joue que si la compétence inflige déjà cet élément : elle ne
  lui ajoute plus les dés complets de l'élément (un point doublait les dégâts de Transpercer).
- Correctif : l'estimation des dégâts (fiche ennemi, équilibrage) ne compte plus deux fois un
  élément présent à la fois dans la compétence et dans le dé bonus.
- Noté en tête des « Différences voulues » : sphérier et améliorations de compétences obsolètes,
  à reforger entièrement.
- Limite : une compétence d'une ancienne sauvegarde qui avait déjà reçu un « second élément »
  garde ce type de dégâts en plus.
- Tests : `test_des_armes.gd` vérifie le dé bonus (attaque de l'arme / sort) et le pourcentage
  d'élément (Transpercer inchangé, Éclair × 1,05).
- Fichiers : `scripts/logique/formules.gd`, `combat.gd`, `ameliorations.gd`, `competence.gd`,
  `equilibrage.gd`, `tests/test_des_armes.gd`.

### 2026-10-19 — Cul-de-sac animés, sol et collisions retracés
- **Pour le joueur** : les 7 cul-de-sac (et leurs miroirs) sont animés avec leurs vidéos
  (`salle cul de sac N/couloirN_boucle.mp4`, 15,75 s en boucle, 1088×720 ; cadrage identique à l'image
  fixe, vérifié). Le sol praticable a été retracé sur la vidéo : le héros marche sur les dalles et le tapis
  jusqu'au bord du précipice, et bute sur les marches au pied des piliers et sur les massifs de
  végétation.
- Nouveau test `tests/test_collisions_salles.gd` : dans chaque cul-de-sac et son miroir, le héros court
  dans les 8 directions et en zigzag ; ses pieds restent sur le sol à chaque image (0 échec) et il atteint
  le bord du fond (3 à 5 px près). Captures 59.
- Fichiers : `outils/importer_salles.py` (vidéos des cul-de-sac dans `VIDEOS`),
  `donnees/salles_peintes/culdesac*.json`, `images/salles_peintes/culdesac*/decor.ogv`,
  `tests/test_collisions_salles.gd`.

### 2026-10-19 — Décor animé : la vidéo en pleine résolution
- **Pour le joueur** : les salles sont nettement plus belles. Le décor animé est maintenant la vidéo de
  la salle lue directement, en 1088×720 (720×480 pour la salle 1), au lieu de 145 à 666 images réduites
  à 768×512 et compressées en DXT1 (trame visible, couleurs ternes, détails brouillés). Mesure sur la
  salle porte 5 : 38,8 dB de fidélité à la vidéo d'origine contre 32,4 dB avant (PSNR).
- Plus de préparation des décors à l'entrée des salles ni de salles voisines gardées en mémoire : une
  vidéo démarre tout de suite (l'image fixe reste affichée jusqu'à sa première image). Mémoire : quelques
  Mo au lieu de 130 Mo par salle (650 Mo au plus avant).
- Le premier plan (piliers, braseros et flammes de la salle 2) est découpé dans la vidéo comme il
  l'était dans les images ; miroir et fond du combat aussi animés par la vidéo.
- `outils/importer_salles.py` : convertit la vidéo d'origine de chaque salle (table `VIDEOS`) en Theora
  (`decor.ogv`, qualité 9, sans son ; seulement si la source a changé) et supprime les anciens dossiers
  `decor/` ; `images/salles_peintes/` passe d'environ 300 Mo à 84 Mo. Cadrage vérifié : les vidéos et les
  anciennes images se superposent exactement (écart moyen 2 à 3 sur 255, bruit JPEG).
- Les cul-de-sac n'avaient pas encore de vidéo (ajoutée le même jour, voir l'entrée suivante).
- La démo de comparaison (`tests/demo_qualite.gd`, images BC7) a été retirée : choix fait (option A).
  Option B (BC7) écartée : 33,4 dB seulement (la perte venait surtout de la réduction à 768×512),
  253 Mo sur le disque par salle.
- `test_salle` (banc d'essai) garde ses images de décor : rien n'y change.
- Fichiers : `scripts/interface/salle_peinte.gd` (`lecteur_video`, `decor_pret`, `nouveau_lecteur`,
  `video_prete` ; supprimés : `decors`, `Preparation`, `garder`, compression DXT),
  `scripts/ecrans/menu_navigation.gd`, `scripts/ecrans/menu_combat.gd` (`video_fond_peint`),
  `outils/importer_salles.py`, `donnees/salles_peintes/*.json` (`decor_video` au lieu de
  `decor_anime`), `tests/capture_salles_peintes.gd` (la vidéo s'affiche et avance).

### 2026-10-19 — Démo : qualité du décor animé
- Rien ne change dans le jeu. Démo pour choisir comment afficher le décor animé (salle porte 5) :
  `tests/demo_qualite.gd` (ou double-clic sur `tests/demo_qualite/lancer_demo.bat`), touches 1 à 4 :
  actuel (666 images 768×512 en DXT1), A (vidéo lue directement, `.ogv` Theora 1088×720), B (images en
  BC7), référence (image fixe).
- Mesure à l'instant 10 s, comparé à la vidéo d'origine (PSNR, plus c'est haut mieux c'est) : actuel
  32,4 dB, A 38,8 dB, B 33,4 dB. B gagne peu : la perte vient surtout de la réduction à 768×512.
- Coûts : A = 9 Mo de fichier, quelques Mo de mémoire, décodage par le processeur ; B = 253 Mo sur le
  disque par salle (préparés à l'avance, 0,2 à 0,35 s par image), 260 Mo de mémoire graphique par salle.
- Fichiers : `tests/demo_qualite.gd`, `tests/preparer_demo_qualite.gd`, `tests/demo_qualite/`
  (`porte5.ogv`, `bc7/`, captures et planches `comparaison_zoom.png`, `comparaison_entiere.png`).

### 2026-10-18 — Salles orientées comme la mini-carte, cul-de-sac
- **Pour le joueur** : le haut de l'image est maintenant toujours le haut de la mini-carte. Reculer (bas
  de l'image) mène à la salle du dessous, la porte de gauche à la salle de gauche, etc. Avant, une salle
  pouvait être « tournée » : reculer menait par exemple à la salle de gauche sur la mini-carte.
- 7 nouvelles salles **cul-de-sac** (passage qui finit sur un précipice, seule sortie le bas de
  l'image), et leurs miroirs, découpées dans `test_salle` (`culdesac1.json` à `culdesac7.json`).
- Sans salle en dessous, le bas de l'image est un mur invisible (plus de « porte condamnée » en
  reculant).
- Les images symétriques (salle 1, cul-de-sac…) sont aussi tirées en miroir.
- Reste en attendant les virages : gauche, droite, gauche + bas, droite + bas, gauche + droite (+ bas)
  n'ont pas d'image exacte ; la porte du fond y est condamnée (38 % des salles).
- Les salles des parties en cours sont réattribuées au chargement (`PlanSalles.VERSION` 5).
- Fichiers : `scripts/logique/plan_salles.gd` (orientation fixe, `voisines_carte`, `formes_couvertes`,
  `NOMS_DIRECTIONS`), `scripts/interface/salle_peinte.gd` (`murer`, `sorties_murees`),
  `scripts/ecrans/menu_navigation.gd`, `outils/importer_salles.py` (cul-de-sac),
  `donnees/salles_peintes/culdesac*.json`, `images/salles_peintes/culdesac*/`,
  `tests/test_cartographie_salles.gd` (15 combinaisons de directions, cohérence porte ↔ carte),
  `tests/voir_directions.gd` (remplace `tests/voir_virages.gd`, captures 57 supprimées).

### 2026-10-18 — Virages : plus d'image de couloir
- Pour le joueur : dans un virage ou un T, la porte à prendre se voit toujours. Avant, la salle porte 1
  pouvait être choisie : sa porte de gauche est cachée dans l'ombre et sa grande porte du fond était
  condamnée, la salle ressemblait à un couloir fermé (signalé par l'utilisateur).
- `outils/importer_salles.py` : `SORTIES_CACHEES` (porte de gauche de la salle porte 1 retirée du jeu ;
  elle reste une sortie dans test_salle) ; la salle porte 1 redevient un couloir. `PlanSalles.VERSION` 4.
- `tests/voir_virages.gd` : captures de contrôle (57). Tests : `test_cartographie_salles`,
  `capture_salles_peintes`, `capture_navigation` (0 échec).

### 2026-10-18 — Cartographie des salles, plus de son
- Cartographie : `tests/test_cartographie_salles.gd` classe chaque salle de la carte (cul-de-sac,
  couloir, virage, T, carrefour) et vérifie que son image a exactement les portes voulues : couloirs, T
  et carrefours 100 % exacts ; virages et culs-de-sac sans image exacte (une porte condamnée, images à
  créer). Tableau dans « Exploration dans des salles peintes ». Aucun changement du choix des images.
- Plus de son dans les salles : le feu de la salle 2 n'est plus joué (`outils/importer_salles.py` ne
  copie plus le son et retire `son.wav` ; importer relancé).
- Fichiers : `tests/test_cartographie_salles.gd`, `outils/importer_salles.py`, `donnees/salles_peintes/`.

### 2026-10-18 — « (miroir) » dans le titre de la salle
- Pour le joueur : quand la salle peinte est affichée retournée (gauche et droite échangées), le titre en
  haut à gauche se termine par « (miroir) », ex. « Étage 1 — Salle 13 : … (miroir) ».
- Fichier : `scripts/ecrans/menu_navigation.gd` (`_dessiner`).
- Tests : `compiler_tout`, `capture_salles_peintes`, `capture_navigation` (0 échec) ; capture 56.

### 2026-10-18 — Ennemis plus cachés par le héros en combat
- Pour le joueur : en combat, le héros (de dos, au centre) ne cache plus l'ennemi placé juste derrière
  lui. Un espace de 110 px (`ECART_HEROS` de `menu_combat.gd`) reste libre au milieu ; la première moitié du
  groupe se place à gauche du héros, le reste à droite (un ennemi seul ou un boss : juste à gauche).
- Fichier : `scripts/ecrans/menu_combat.gd` (`placer_ennemis`).
- Tests : `compiler_tout`, `capture_combat_seul`, `capture_combat_anime` (0 échec) ; captures 29 à 35.

### 2026-10-18 — Portes de côté des salles peintes
- Pour le joueur : les portes peintes qui n'étaient que du décor s'ouvrent maintenant quand une salle est
  derrière (porte de gauche des salles porte 1, 3 et 6, deux portes de gauche de la salle porte 2,
  embrasure sombre de la salle porte 4) ; sinon elles restent condamnées. Plus de combinaisons possibles,
  donc des salles plus variées sur la carte.
- `PlanSalles` : deux portes du même côté mènent à la même voisine (avant : la seconde était condamnée) ;
  `VERSION` 3 (sorties renumérotées : l'attribution des salles des parties en cours est refaite).
- `SallePeinte._placer` : arrivée au point `arrivees[nom]` du .json (préparé dans test_salle),
  `_appliquer_miroir` le retourne.
- `outils/importer_salles.py` : directions des nouvelles sorties ; importer relancé.
- `tests/capture_salles_peintes.gd` : une voisine atteinte par deux portes n'est comptée qu'une fois.
- Tests : `compiler_tout`, `test_logique`, `capture_salles_peintes`, `capture_navigation` (0 échec).
- Fichiers : `scripts/logique/plan_salles.gd`, `scripts/interface/salle_peinte.gd`,
  `outils/importer_salles.py`, `tests/capture_salles_peintes.gd`, `donnees/salles_peintes/`.

### 2026-10-18 — Salles orientées comme la carte, miroirs
- Les portes des salles peintes correspondent maintenant à la carte : une porte à gauche mène à la
  salle qui est à gauche sur la carte (vue dans le sens de la salle), une porte du fond à celle qui est
  devant, le bas de l'image à celle de derrière. Chaque salle est tournée vers une direction de la carte
  et peut être affichée en miroir ; l'attribution essaie toutes les combinaisons et garde celle où
  toutes les portes tombent juste (voir « Différences voulues »). Les anciennes attributions des
  sauvegardes sont refaites (`"v": 2`).
- Le héros qui arrive par une porte latérale est tourné vers l'intérieur de la salle.
- La salle attend ses lectures de décors en quittant l'écran (`_exit_tree`) : un test qui se fermait
  pendant une lecture restait bloqué.
- Fichiers : `scripts/logique/plan_salles.gd` (réécrit), `scripts/interface/salle_peinte.gd`
  (`charger(..., avec_miroir)`, `_appliquer_miroir`), `scripts/ecrans/menu_navigation.gd`,
  `scripts/ecrans/menu_combat.gd` (fond en miroir), `tests/capture_salles_peintes.gd` (chaque sortie
  mène à la salle dans sa direction sur la carte ; captures 56 en miroir).
- Tests : `compiler_tout`, `capture_salles_peintes`, `capture_navigation` (0 échec), `robot.gd`.

### 2026-10-18 — Fond du combat : la salle peinte
- Le combat se déroule devant la salle peinte de la salle où il a lieu, au lieu de l'image fixe
  `salle_combat.png` (ou `image_boss.png` pour le boss) : recadrée en 16:9, animée si le décor a été
  préparé par l'exploration (sinon image fixe). `scripts/ecrans/menu_combat.gd`
  (`_preparer_salle_peinte`, `_dessiner_fond`, `RECADRAGE_HAUT`).
- Tests : `compiler_tout` (0 échec), captures `capture_combat_seul.gd` (29, 30), `robot.gd`.

### 2026-10-18 — Exploration dans les salles peintes de test_salle
- L'écran d'exploration montre une salle peinte où l'on marche (salle 1, salle 2, salles porte 1 à 6
  du banc d'essai `test_salle`), avec le chargement rapide des décors et les portes reliées : chaque
  salle du donjon reçoit une de ces salles selon ses passages ; marcher dans une porte mène à la salle
  voisine du plan (fondu, puis combat, coffre, piège...) et l'on arrive devant la porte d'où l'on vient.
  Le bas de l'image ramène en arrière ; une porte sans salle derrière est condamnée ; un passage sans
  porte peinte (salle à 4 passages) garde une flèche. Détails : « Différences voulues ».
- Commandes de l'exploration : flèches / ZQSD (stick gauche, croix) pour marcher, Maj pour courir,
  H pour le soin hors combat (S sert à marcher), stick droit pour les boutons de l'interface.
- Nouveaux fichiers : `scripts/interface/salle_peinte.gd`, `scripts/logique/plan_salles.gd`,
  `outils/importer_salles.py`, `donnees/salles_peintes/`, `images/salles_peintes/`,
  `tests/capture_salles_peintes.gd`. Modifiés : `scripts/ecrans/menu_navigation.gd` (salle peinte,
  flèches de secours, touches ; `fond_salle` et `_avancer` retirés), `scripts/interface/manette.gd`
  (stick droit quand l'écran fait marcher le héros), `scripts/principal.gd` (lectures en arrière-plan
  attendues avant de quitter), `tests/robot.gd`.
- Correction au passage (aussi présente dans `test_salle.gd`, non modifié) : une tâche de lecture des
  décors déjà attendue était réinterrogée (« Invalid Group ID » dans la console).
- Tests : `compiler_tout`, `test_logique`, `test_descente`, `capture_navigation`, `capture_salles_peintes`
  (0 échec) et `robot.gd` (graine 2, 9 000 images, aucune erreur).

### 2026-10-17 — Archer plus petit
- L'archer gobelin passe de ×0,9 à ×0,8 (table `TAILLES` de `outils/importer_animations.py`).

### 2026-10-17 — Tailles des gobelins animés
- Réglage à l'œil de la taille de chaque gobelin animé : guerrier ×1,1, archer ×0,9, sorcier ×1,
  chaman ×0,92, féticheur ×0,65 (table `TAILLES` de `outils/importer_animations.py`, qui remplace
  `TAILLE_FETICHEUR` ; la hauteur de corps de référence de `donnees/combat_anime.json` est divisée d'autant).
- `tests/voir_combat_chaman.tscn` alterne combattant + archer + chaman et sorcier + combattant + féticheur.
- `tests/voir_combat_chevalier.tscn` (`voir_combat_chevalier.bat`) : combat contre le Chevalier de la mort.

### 2026-10-17 — Féticheur encore plus petit
- Le féticheur passe de 80 % à 65 % de la taille des autres gobelins (`TAILLE_FETICHEUR = 0.65`).

### 2026-10-17 — Féticheur plus petit
- Le féticheur paraissait aussi grand que les autres gobelins alors qu'il est accroupi : il est
  affiché à 80 % de leur taille (`TAILLE_FETICHEUR` de `outils/importer_animations.py`, qui augmente
  la hauteur de corps de référence dans `donnees/combat_anime.json`).

### 2026-10-17 — Féticheur animé
- Le gobelin féticheur est animé en combat : attente, touché, mort (version `mort/death_lift`, qui ne
  passe pas sous la ligne des pieds), et deux lancers tirés au hasard : orbe vaudou (dégâts à
  l'image 10, juste après le lâcher) et fumée de malédiction suivie d'un coup au sol (dégâts à
  l'image 11, quand le nuage s'étend).
- `outils/importer_animations.py` : table `FETICHEUR_ANIMS` (pas de json fourni : durées et pieds
  repris des README), images réduites à 0,7 (corps de 343 → 240 px, comme les autres gobelins).
- `tests/voir_combat_chaman.tscn` : combattant, chaman et féticheur.
- `tests/capture_combat_anime.gd` : un féticheur seul riposte puis meurt, comme le chaman (captures 38 à 42).
- Fichiers : `scripts/interface/combat_anime.gd`, `outils/importer_animations.py`,
  `donnees/combat_anime.json`, `images/combat_anime/gobelins/feticheur/`, `tests/voir_combat_chaman.gd`,
  `tests/capture_combat_anime.gd`.

### 2026-10-17 — Chaman animé
- Le gobelin chaman est animé en combat : attente, touché, mort, et deux lancers (boule de feu,
  cercle de feu au sol) tirés au hasard quand il agit ; dégâts à l'image 10 de chacun.
- `outils/importer_animations.py` lit `C:\ia image\ennemis\gobelin\gobelin chaman` (chaman.json,
  frames/), réduit les images de moitié (`ECHELLE_CHAMAN`), pieds = (243, 581) + décalage de la cellule.
- `tests/voir_combat_chaman.tscn` : combats à jouer soi-même contre combattant, chaman et sorcier (féticheur depuis l'entrée « Féticheur animé »)
  (`Godot_v4.7.2-stable_win64.exe --path . res://tests/voir_combat_chaman.tscn`).
- `tests/capture_combat_anime.gd` : la cible automatique se fait contre un chaman seul, qui riposte
  (capture 39).
- Note : `Gobelin.generer_chaman_gobelin` crée la classe « soutient » (sans compétences, comme le jeu
  d'origine) ; le donjon tire bien « soutien ».
- Fichiers : `scripts/interface/combat_anime.gd`, `outils/importer_animations.py`,
  `donnees/combat_anime.json`, `images/combat_anime/gobelins/chaman/`, `tests/voir_combat_chaman.*`,
  `tests/capture_combat_anime.gd`.

### 2026-10-17 — Héros plus bas, barre d'actions compacte, cible automatique
- Le héros de dos est placé plus bas (pieds à 715 px au lieu de 655) : l'ennemi du milieu reste visible.
- La barre d'actions du combat est plus petite et plus basse (600 × 58 px au lieu de 668 × 88).
- Un sort ou une compétence à cible unique vise directement le dernier ennemi en vie, sans clic.
- `tests/capture_combat_anime.gd` vérifie la cible automatique (capture 38).
- Fichiers : `scripts/interface/combat_anime.gd`, `scripts/ecrans/menu_combat.gd`,
  `tests/capture_combat_anime.gd`.

### 2026-10-17 — Héros au milieu, pause avant la riposte
- Le héros de dos est placé au milieu du bas de l'écran (il était à gauche).
- Les ennemis attendent 1,5 s après le dernier coup du héros avant de lancer leur animation
  d'attaque : leur animation « touché » n'est plus coupée par leur propre attaque
  (`EffetsCombat.PAUSE_RIPOSTE`, `dernier_coup_heros`).
- `tests/capture_combat_anime.gd` vérifie la pause.
- Fichiers : `scripts/interface/combat_anime.gd`, `scripts/interface/effets_combat.gd`,
  `tests/capture_combat_anime.gd`.

### 2026-10-17 — Lancer de sort, lance qui respire
- Le héros joue le lancer de sort (animation `avatar_sort_v2`) quand il utilise une magie, depuis
  le menu Magies ; les dégâts s'affichent quand la boule s'éloigne (image 11). Sorts sur soi compris.
- Avec une lance (pas d'idle fourni), la garde n'était qu'une image figée : elle respire maintenant
  comme les images fixes des gobelins.
- `tests/capture_combat_anime.gd` lance aussi Étincelle ardente (capture 37).
- Fichiers : `scripts/interface/combat_anime.gd`, `scripts/ecrans/menu_combat.gd`,
  `outils/importer_animations.py`, `donnees/combat_anime.json`, `images/combat_anime/heros/sort/`,
  `tests/capture_combat_anime.gd`.

### 2026-10-17 — Animations dès le début du combat, guerrier plus calme
- Correctif : le héros et parfois des gobelins restaient figés sur leur première image au début du
  combat, jusqu'à 6 s. Le décalage d'attente propre à chaque combattant (`Animations.phase_de`)
  peut être négatif : le départ de l'attente tombait dans le futur. Il est ramené entre 0 et 2π
  (`CombatAnime._etat`).
- Le gobelin guerrier respire plus lentement : 250 ms par image (cycle de 3 s, comme l'archer et la
  garde du héros) au lieu de 110 ms (1,3 s). Réglage `MS_ATTENTE` de `outils/importer_animations.py` ;
  les images sources et le banc d'essai `test_salle` ne changent pas.
- `tests/capture_combat_anime.gd` vérifie les deux points.
- Fichiers : `scripts/interface/combat_anime.gd`, `outils/importer_animations.py`,
  `donnees/combat_anime.json`, `tests/capture_combat_anime.gd`.

### 2026-10-17 — Combat animé
- L'écran de combat montre le héros de dos au premier plan, avec la garde de son arme. Il joue
  l'attaque de l'épée, de la lance ou du marteau quand il utilise une compétence d'arme, et
  « touché » quand on le frappe. Les gobelins combattant, archer et sorcier sont animés : attente,
  attaque quand ils agissent, touché, mort. Les dégâts s'affichent à l'image où l'arme touche.
- Les règles ne changent pas. Les autres sous-classes gardent leur image fixe ; les magies n'ont
  pas d'animation du héros.
- Ce que montrent les animations : l'épée balaie de droite à gauche, le marteau frappe le sol à
  gauche du héros (il se baisse et sort presque de l'écran), la lance pique en diagonale vers la droite.
- Mesure : sur une partie jouée par `robot.gd` (graine 2, 9 000 images, 1 902 images d'écran de
  combat), aucune erreur ; tous les tests passent (`test_logique` inchangé : le héros y meurt
  toujours au premier combat).
- Fichiers : `scripts/interface/combat_anime.gd` (nouveau), `scripts/interface/effets_combat.gd`,
  `scripts/logique/combat.gd`, `scripts/ecrans/menu_combat.gd`, `outils/importer_animations.py`
  (nouveau), `donnees/combat_anime.json` et `images/combat_anime/` (nouveaux),
  `tests/capture_combat_anime.gd` (nouveau).

### 2026-10-16 — Caractéristiques des gobelins refaites, butin réglé
- Les gobelins partaient de force 3, dextérité 2, intelligence 3, sagesse 2, armure 5,
  10 % de critique et 10 % de parade, plus +5 ou +6 dans la caractéristique de leur
  classe et +15 % de critique pour les guerriers : bien plus que le héros.
- Nouvelles règles (voir « Caractéristiques des gobelins » plus haut). Le choix des
  caractéristiques principale et secondaire de chaque sous-classe reste à confirmer.
- Butin : il était bien activé, mais seulement 10 % par objet porté, et un gobelin ne
  portait souvent que son arme (armure lâchée par environ 5 % des gobelins). Désormais
  les gobelins ne portent plus rien : un objet est généré à leur mort, avec une chance
  par paliers de 50 % à 25 % (voir « Objets des gobelins et butin »).
- `tests/test_pv.gd` retire l'endurance des objets portés avant de vérifier le tirage ;
  nouveau `tests/test_butin.gd`.
- Fichiers : `scripts/logique/gobelin.gd`, `scripts/logique/ennemis.gd`, `tests/test_pv.gd`,
  `tests/test_butin.gd` (nouveau).

### 2026-10-16 — Un seul sort par tour depuis le menu Magies
- Bug : un sort sans choix de cible (sur soi ou de zone, comme Soin) lancé depuis le menu
  « Magies » ne refermait pas l'écran de combat. Le tour des ennemis se jouait en
  interne, mais seuls les PA du héros étaient rendus : le héros pouvait relancer le
  sort plusieurs fois de suite, sans que les ennemis rejouent. C'est aussi la cause
  probable des « tours d'affilée ».
- L'écran se ferme désormais après ce sort, comme après une attaque. Un bouton d'action
  inutilisable (PA ou mana insuffisants) ne lance plus rien.
- Les tests automatiques ne passaient pas par l'écran de combat (mode `Ecrans.auto`) :
  `tests/test_magie_ecran.gd` clique dans le vrai écran.
- Fichiers : `scripts/ecrans/menu_combat.gd`, `tests/test_magie_ecran.gd` (nouveau).

### 2026-10-16 — « Tour perdu » affiché
- Impression de jouer plusieurs tours d'affilée : ce sont les ennemis qui perdaient leur
  tour sans que l'écran le dise. Les gobelins n'ont qu'1 PA, et Gel (−1 PA par tour),
  Lenteur (−1 PA une fois sur deux), Électrocution et Décrépitude (une fois sur quatre)
  le leur retirent en entier ; l'étourdissement, la terreur, la paralysie et le sommeil
  font aussi sauter le tour. Le héros n'a pas de PA en trop (vérifié sur 300 combats).
- « Tour perdu (cause) » s'affiche désormais au-dessus du combattant concerné.
- Fichiers : `scripts/logique/combat.gd`, `alterations.gd`,
  `scripts/interface/effets_combat.gd`, `tests/test_soins.gd`.

### 2026-10-16 — Un soin par ennemi, ennemi seul centré, héros à 1 PA
- Chaque ennemi ne peut être soigné qu'une fois par combat (compétence ou potion).
- Un ennemi seul (ou le boss) est centré dans l'écran de combat.
- Le héros n'a plus qu'un point d'action ; les sorts à 2 PA lui sont inaccessibles.
- Fichiers : `scripts/logique/ennemis.gd`, `combat.gd`, `personnage.gd`,
  `scripts/ecrans/menu_combat.gd`, `tests/test_soins.gd`, `tests/capture_combat_seul.gd` (nouveaux).

### 2026-10-16 — Héros à 30 PV, rencontres par étage, coups multiples
- Héros : 15 d'endurance (30 PV), autres caractéristiques à 3.
- Nombre d'ennemis selon l'étage (75 % d'un seul à l'étage 1, jusqu'à 35 % de trois à
  partir de l'étage 4).
- Coups multiples : 1d6 − 2 par coup.
- Mesure (1 500 rencontres de l'étage 1, héros de départ) : un tour complet des ennemis
  inflige 10 dégâts en moyenne et 30 ou plus dans 0,3 % des rencontres (15 % avant).
- Fichiers : `scripts/logique/personnage.gd`, `donjon.gd`, `formules.gd`, `combat.gd`,
  `tests/test_pv.gd`, `tests/test_des_armes.gd`.

### 2026-10-16 — Plus de mort en entrant dans une salle
- Cause : les objets gardaient les valeurs de l'ancien système (1 point = 1 dégât plat).
  Un sorcier gobelin pouvait porter +30 de dégâts d'ombre, soit jusqu'à 129 dégâts sur
  un critique contre 20 PV ; et les ennemis jouaient en premier 3 fois sur 4.
- Coûts des statistiques d'objets recalibrés (voir plus haut) ; résistance élémentaire
  ajoutée aux objets ; le héros joue toujours en premier.
- Mesure (1 500 rencontres, héros de départ) : un tour complet des ennemis inflige
  12 dégâts en moyenne et en fait 20 ou plus dans 15 % des rencontres.
- Fichiers : `scripts/logique/generation_objets.gd`, `objets.gd`, `combat.gd`,
  `scripts/interface/description_objet.gd`.

### 2026-10-16 — Toutes les compétences aux dés, armure fixe
- Chaque type de dégâts lance ses dés (feu 2d6, froid 3d4, foudre 1d12, arcane 2d6,
  chaos 3d4, ombre 2d6, lumière 3d6 de soin, tranchant 2d6, perforant 1d12, contondant
  1d10 + 1d2, poison 1d2), + 1 par 2 points de force (physique), de sagesse (élémentaire),
  d'intelligence (magique) ou de la meilleure des deux (lumière), × pourcentages.
- Brûlure : 1d2 par tour et par cumul.
- Armure, résistance élémentaire (nouvelle, sagesse) et résistance magique : 10 points
  retirent 1 dégât.
- Les attaques de base d'arme n'ont plus de règle à part (`ATTAQUES_ARME`, `reference_arme`
  retirés) : elles suivent la règle générale.
- Fichiers : `scripts/logique/formules.gd`, `combat.gd`, `degats.gd`, `alterations.gd`,
  `ameliorations.gd`, `personnage.gd`, `ennemis.gd`, `generation_objets.gd`,
  `scripts/interface/description_objet.gd`, `fiche_ennemi.gd`,
  `scripts/ecrans/menu_caracteristique.gd`, `tests/test_des_armes.gd`.

### 2026-10-16 — PV issus de l'endurance
- PV max = endurance × 2 (`Ennemis.PV_PAR_ENDURANCE`), plus les bonus des objets et
  des talents ; plus de PV de départ fixes (héros 300 → 0, gobelin 20 → 0).
- Héros : 10 d'endurance au départ (20 PV). Gobelins : endurance tirée selon la
  sous-classe (`Gobelin.ENDURANCE_PAR_SOUS_CLASSE`) : combattant et défenseur 10 à 12,
  lancier, archer, sorcier, féticheur et chaman 6 à 8, plus les bonus globaux des
  ennemis. Les anciens bonus d'endurance par classe sont retirés. Boss et mini-boss
  gardent leur multiplicateur de PV (× 14 et × 6).
- Équilibrage à revoir : les coups actuels (10 à 44 dégâts) tuent souvent en un coup ;
  `test_logique` : le héros meurt au premier combat.
- Fichiers : `scripts/logique/personnage.gd`, `scripts/logique/ennemis.gd`,
  `scripts/logique/gobelin.gd`, `scripts/logique/alterations.gd`,
  `scripts/ecrans/menu_caracteristique.gd`, `tests/test_pv.gd` (nouveau).

### 2026-10-16 — Attaques de base aux dés et dés bonus des armes
- Coup d'épée, de lance et de marteau : dés de l'arme + force ÷ 2 + bonus, × pourcentages
  de dégâts ; plus de dégâts de base du héros ni de dégâts propres de la compétence.
- Armes : dé bonus rare (1d2 au rang 1 … 1d12 au rang 6), très cher en points, du type
  de l'arme ou d'un élément (feu, ombre, foudre...). Affiché sur l'objet.
- Fichiers : `scripts/logique/formules.gd`, `scripts/logique/combat.gd`,
  `scripts/logique/ameliorations.gd`, `scripts/logique/generation_objets.gd`,
  `scripts/interface/description_objet.gd`, `tests/test_des_armes.gd`.

### 2026-10-16 — Dégâts des armes aux dés
- Début de la refonte du combat : lance 1d12, épée 2d6, marteau 1d10 + 1d2, fixes pour
  toutes les armes, à la place de l'ancien bonus de dégâts physiques tiré selon le rang.
  Les autres attributs des armes restent (ils récupèrent le budget des dégâts).
- Fichiers : `scripts/logique/formules.gd`, `scripts/logique/combat.gd`,
  `scripts/logique/generation_objets.gd`, `scripts/interface/description_objet.gd`,
  `scripts/ecrans/menu_caracteristique.gd`, `tests/test_des_armes.gd` (nouveau).

### 2026-10-16 — Plus de boss rejoué en redescendant
- Correctif : redescendre d'un étage ne relance plus le combat contre le boss de l'étage
  inférieur. Monter ou descendre marque désormais la salle quittée comme visitée, et la
  salle du boss où l'on arrive en descendant l'est aussi (anciennes sauvegardes comprises).
  Remonter ne relance pas non plus de rencontre dans la salle de départ déjà visitée.
- Fichiers : `scripts/logique/donjon.gd`, `tests/test_descente.gd` (nouveau).

### 2026-10-14 — Mini-carte et boutons d'action
- Mini-carte réduite (210×165) en haut à droite, sous les tuiles des menus.
- « Monter » n'apparaît que dans la salle du boss, « Descendre » que dans la salle de
  départ d'un étage (sauf au premier), « Se reposer » que dans une salle avec un lit
  (aucun lit pour l'instant). Les boutons absents ne prennent pas de place.
- Fichiers : `scripts/ecrans/menu_navigation.gd`, `scripts/interface/carte.gd`,
  `scripts/logique/donjon.gd`, `tests/capture_navigation.gd` (nouveau).

### 2026-10-14 — Portage initial
- Jeu complet porté de pygame vers Godot 4.7 (GDScript), voir plus haut.

### 2026-12-28 (suite) — Le geôlier dans la navigation au menu

- **Un seul geôlier par étage** (3 avant ; les anciennes parties n'en gardent qu'un). Il va partout sauf dans les refuges, le
  jardin, les cryptes et la salle du boss.
- **Ronde** (`Aventure.ronde_geoliers`) : une salle à chaque changement de salle du joueur, une fois sur deux vers lui. Il n'entre
  jamais de lui-même par la ronde. Signes : « Des clés tintent au loin » (2 ou 3 salles), « des pas ! » sur la porte derrière
  laquelle il se trouve. Entrer dans sa salle, c'est tomber sur lui.
- **Minuteur caché** (`menu_navigation`) : pas à 1 min 20, clés à 1 min 45, il entre à 2 min. À zéro à chaque changement de salle ;
  arrêté dans les refuges, combats, dialogues, menus, et quand la fenêtre du jeu n'est pas au premier plan.
- **Choix** : fuir (45 % + 3 % par dextérité + 20 %), se cacher (65 %, jusqu'à 25 % avec la barre de bruit pleine ; raté : 25 % des PV
  max et la moitié de l'or perdus, puis la prison), l'affronter (une seule action, puis la prison ; 80 PV, ses blessures restent ;
  vaincu : une clé), se rendre (prison, toutes les affaires au coffre).
- **Sons** provisoires `audio/sons/pas_lourds.wav` et `cles.wav`, fabriqués par `outils/generer_sons_geolier.py` ; les remplacer par
  d'autres .wav du même nom suffit. Image de combat `images/gobelins/geolier.png` (première image de sa marche).
- Le Chevalier de la mort n'est pas changé. Test : `tests/test_geolier.gd`.

### 2026-12-28 (suite 2) — Menus fantastiques, flèches, boutiques des apprentis, bibliothèques

- **Style des menus** (demande : moins futuriste) : cuir, pierre taillée, cadres de bronze à coins de rubis, police à empattements
  (Palatino Linotype). Tout est dans `scripts/interface/ui.gd` (`rect`, `texte`) ; textures `images/interface/*.png` fabriquées par
  `outils/generer_textures_menus.py`.
- **Menus déroulants** en pierre rouge ou bleue (`scripts/interface/deroulant.gd`) : catégorie et tri du sac et du marchand ; les
  parties de la fenêtre de la salle se referment d'un clic sur leur titre. Images redessinées.
- **Flèches** : une par sortie, dans sa direction **sur la carte** (corrigé dans la journée : une porte peinte sur le côté mais seule
  dans la salle donnait « Haut »). Exceptions : la porte du fond des archives reste « Haut » ; un passage vers un autre niveau prend
  la flèche du côté où il est peint, sinon une flèche libre. Les chiffres 1 à 9 ne servent plus qu'aux fouilles et aux personnages.
- **Boutiques** (`Marchand.boutique`) : apprenti alchimiste (4 potions), apprenti forgeron (2 armes, 2 armures), assistante de
  l'enchanteresse (2 anneaux, 1 amulette), et chacun une recette de son maître, apprise dès l'achat (valeur : 2 fois le prix de
  l'amélioration). Ils ne rachètent que leur spécialité. Le stock est gardé dans la sauvegarde et ne se renouvelle pas.
- **Bibliothèques** : papier déchiré à environ 9 % des trouvailles (58 % avant) ; 10 objets nouveaux (livres, parchemin enluminé,
  loupe, sceau...).
- **Constaté, non changé** : les objets des cryptes, de la bibliothèque, du laboratoire et de la forge sortent tous au rang 6
  (légendaire), car leur numéro de niveau (101 et plus) sert de rang : `clampi(etage, 1, 6)` dans `fouille.gd` et `aventure.gd`.
- Tests : `tests/test_fleches_boutiques.gd`, captures `tests/capture_style_menus.gd`.

### 2026-12-28 (suite 3) — Images de l'utilisateur pour les menus déroulants, rubis et enluminures

- **Menus déroulants et ascenseurs** : images de l'utilisateur, copiées dans `images/interface/deroulants/rouge` et `bleu`
  (`Ui.piece`, agrandies sans flou). Couleur choisie dans **Options** (`Ui.couleur_deroulants`, `user://options.cfg`), rouge au départ,
  le temps de comparer. Sans ces dossiers, le jeu reprend ses propres barres. **Anciennes images d'interface supprimées le 2026-12-28**. L'export prend tout le dossier `images`.
- **Mini-carte** : un rubis à chaque coin (`Ui.gemme`), de la couleur des menus déroulants.
  Quatre médaillons N, S, E, O (`Carte.dessiner_mini_carte`). Cadres des deux cartes : voir « suite 5 ».
- Captures : `tests/capture_style_menus.gd -- bleu` (ou `rouge`).

### 2026-12-28 (suite 4) — Images de l'utilisateur pour les boutons

- **Boutons** (`Ui.bouton`) : `images/interface/boutons/rouge` et `bleu`, même réglage que les menus déroulants (Options, « Couleur des
  menus et des boutons »). La taille la plus proche est choisie ; image enfoncée pendant le clic, grise si l'action est impossible.
- **Onglets** (`Ui.onglet`) : en couleur s'il est choisi, pierre noire sinon. **Case à cocher** : filtre « Apprenables » du grimoire.
  **Boutons ronds** : choix de la couleur dans Options.
- Anciennes images d'interface supprimées le 2026-12-28, comme celles des menus déroulants. Sans elles, les boutons de
  pierre dessinés reviennent.

### 2026-12-28 (suite 5) — Queue de dragon, sphères de pierre, boutons qui ressortent

- **Cadres des deux cartes** : une queue de dragon en pierre sculptée (fissures, un peu de mousse) s'enroule autour de la barre d'or, à la place des enluminures à fleurs, jugées trop
  chargées (`images/interface/dragon_carte.png` et `dragon_mini_carte.png`, faites par `outils/generer_queue_dragon.py`).
- **Gemmes** : la gemme de l'utilisateur (`slider-knob.png`, 17 × 17, rouge ou bleue selon l'interface) en version lisse, calculée depuis
  ses pixels exacts par `outils/lisser_gemmes.py` (images dans `images/interface/gemmes`), jamais redessinée à l'œil. Anneau d'or quatre
  fois plus fin que l'original et sans contour noir, à sa demande (`ANNEAU`). Posées aux coins des panneaux (`Ui._cadre`) et des cartes.
- **Gemmes toujours visibles** : elles passent au-dessus des textes et des barres (`Ecran.couche_gemmes`, `Ui.gemme`). Seules une
  info-bulle ou une fenêtre ouverte par-dessus les recouvrent (`Ui._poser_gemmes`). La fenêtre de dialogue tient entre les boules de vie et de mana (`ecran_dialogue.gd`).
- **Vie et mana** : globes de verre remplis de liquide rouge ou bleu, quelle que soit la couleur de l'interface (`Dessins.sphere`, images de
  `outils/generer_boules.py`) : fenêtre et torches reflétées, lumière concentrée en bas à droite, surface du liquide au niveau de la jauge.
- **Boutons** : les « Quitter » en pierre noire, « Nouvelle partie » dans la couleur opposée à l'interface (`Ui.bouton`).

### 2026-12-28 (suite 6) — Boutons qui s'enfoncent, gouttes de déplacement, boule des âmes, plus de bandes

- **Boutons** : l'appui enfonce le bouton, l'action part au relâchement (annulée si le pointeur a quitté le bouton). Avant, l'action
  partait dès l'appui et l'écran changeait avant que l'effet se voie. Au moins 90 ms d'enfoncement, manette comprise
  (`Ecran._input`, `Ecran.appuis`, `Ui._presse`). Une zone dessinée à la main appelle `Ui.enfoncer`. Test : `test_boutons_enfonces.gd`.
- **Bandes sur les côtés** : les images de salle (3:2) sont plus étroites que l'écran ; leur bord se prolonge en miroir, lueurs comprises, et (retiré le 2026-12-28, suite 16)
  se perd dans l'ombre (`SallePeinte._placer_bords`, `marges.gdshader`). Fenêtre d'une autre forme que le jeu (agrandie) : même
  principe, flou, autour de l'image (`principal.gd`, étirement « expand »).
- **Flèches de déplacement** : gouttes de rubis ou de saphir selon l'interface, grises sans passage, deux fois plus petites, en bas à droite
  contre la boule de mana (`FLECHES`, images de `outils/generer_gouttes.py`). « Gauche : ennemi ! » s'écrit au-dessus.
- **Âmes** : boule violette en haut au milieu (`CENTRE_AMES`), remplie selon les âmes du prochain point de caractéristique.
- **Bandeau du haut** : trois lignes courtes, de la largeur des panneaux qu'il surmonte (`BANDEAU`) ; « (miroir) » n'y est plus écrit.

### 2026-12-28 (suite 7) — Dégâts d'ombre, pierres polies, gouttes au milieu

- **Dégâts d'ombre** : nouvelle animation de 1,3 s (`scripts/interface/ombre.gdshader`, posée par `EffetsDessin.placer_ombres`, fumée de
  `images/effets/fumee.png`). Une flaque noire s'ouvre sous la cible, des tentacules de fumée s'enroulent autour d'elle et la serrent
  (0,46 s), puis tout éclate et s'effiloche. Même effet sur un ennemi et sur le héros. Seul l'affichage change, pas les dégâts.
- **Boutons, barres, ascenseurs, cases** : pierre polie rouge, bleue, noire ou grise (`Ui.pierre`, images de `outils/generer_pierres.py`),
  réduite à l'échelle exacte de l'écran et jamais étirée, donc nette. Bords taillés, poli et filet de métal sont dessinés au pixel près.
  Les images d'origine de l'utilisateur (`images/interface/boutons`, `deroulants`) restent dans le projet, mais ne sont plus affichées.
- **Gouttes** : plus sombres, en bas au milieu ; les avertissements (« Gauche : ennemi ! ») s'écrivent sur les côtés (`PLACES_ALERTES`).
- **Boule des âmes** : violet plus foncé (`outils/generer_boules.py`).

### 2026-12-28 (suite 8) — Toutes les animations de dégâts, âmes en améthyste

- **Animations de dégâts** refaites (`scripts/interface/degats/`, un shader par type, règles communes dans `commun.gdshaderinc`). Elles
  entourent la cible : un plan derrière elle, un plan devant (`EffetsDessin.placer_effets`, table `EFFETS`), et une matière posée sur son
  corps (`matiere.gdshader`, table `MATIERES`) : il gèle, brûle, noircit, verdit... Le héros a sa propre couche, devant les effets des
  ennemis. `ombre.gdshader` a rejoint ce dossier.
- Ombre : tentacules qui tournent autour de la cible. Feu : brasier derrière, flammes basses devant. Froid : couronne de cristaux qui se
  brise. Foudre : tombe derrière, arcs autour. Arcane : cercle au sol et anneaux de runes. Chaos : déchirure et éclats en orbite. Lumière :
  rayons, nimbe, sceau. Poison : mare, vapeurs, bulles. Saignement : filets et flaque. Tranchant : la lame fait le tour. Perforant : trait qui
  traverse. Contondant : sol fendu, ondes, poussière. Coup raté : simple souffle gris.
- Durées dans `EffetsCombat.DUREES` (0,6 à 1,3 s). Seul l'affichage change, pas les dégâts. `prechauffer` évite une saccade au premier coup.
- **Boule des âmes** : améthyste sombre, taillée en facettes (`outils/generer_boules.py`).

### 2026-12-28 (suite 9) — Gouttes serties, âmes couleur améthyste

- **Gouttes de déplacement** : pierres taillées dans une monture d'argent et d'or à griffes, moulées à partir des pixels de l'image de
  l'utilisateur (`outils/sources/fleches_directionnelles.jpg`, `outils/generer_gouttes.py`). Rubis dans l'interface rouge, saphir dans la
  bleue, gris éteint sans passage.
- **Boule des âmes** : liquide lisse comme la vie et le mana, couleur améthyste sombre (les facettes de la suite 8 sont retirées).

### 2026-12-28 (suite 10) — Touches de déplacement triangulaires

- Les gouttes de la suite 9 sont remplacées par les triangles sertis de l'utilisateur, non déformés, à la monture affinée d'environ un
  tiers (`FINESSE` dans `outils/generer_touches.py`, qui remplace `generer_gouttes.py`). Images `gemmes/touche_{rouge,bleu,grise}_*.png`.

### 2026-12-28 (suite 11) — Fiche des caractéristiques : effets en entier

- Onglet « Général » : l'effet de chaque caractéristique commence au bord de sa ligne et n'est plus coupé (panneau de gauche élargi,
  `PANNEAU_CARACS` / `PANNEAU_EFFETS`). Le triangle rouge se place devant le nom, seulement s'il reste des points.

### 2026-12-28 (suite 12) — Icônes des menus

- Grimoire à ferrures, cristal serti et besace en cuir remplacent les pictogrammes des tuiles Grimoire, Stats et Sac. Dessins originaux
  inspirés des modèles de l'utilisateur (`outils/generer_icones_menus.py`), pierres et runes aux couleurs de l'interface (rouge ou bleu).
  Images `gemmes/menu_{magie,caracteristiques,inventaire}_{rouge,bleu}.png` ; les pictogrammes d'`Icones` restent en secours.

### 2026-12-28 (suite 13) — Reprendre, grande carte, croix des cases ; droits avant mise en ligne

- **« Reprendre »** (pause) : couleur opposée à l'interface, comme « Nouvelle partie ».
- **Grande carte** : mêmes éléments que la mini-carte (`Carte.dessiner_reperes` : N, S, E, O et gemmes aux coins), titre à gauche et
  salles explorées à droite. La queue de dragon rejoint le médaillon N (`dragon_carte.png` refaite).
- **Case à cocher** : écrin noir cerclé d'or, croix taillée dans le rubis ou le saphir (`gemmes/croix_*.png`).
- Anciennes images d'interface de `images/interface/boutons` et `deroulants` : supprimées le 2026-12-28 ; `gemmes/rouge.png` et `bleu.png` sont
  calculées depuis `slider-knob.png`, ainsi que l'anneau des boules qui en vient.

### 2026-12-28 (suite 14) — Musique retirée

- `elf_song_tavern.mp3` (Baldur's Gate: Dark Alliance, protégée) est retirée du jeu et des dépôts GitHub, à la demande de l'utilisateur.
  Pour une nouvelle musique, poser un fichier libre de droits dans `audio/musique/` : `Musique` le joue tout seul.
- Les 48 versions à télécharger (v0.1 à v0.48) et le morceau dans l'historique de LE-Jeu-Godot ont été retirés le 2026-12-31.

### 2026-12-28 (suite 15) — Images inutiles supprimées

- Demande de l'utilisateur. Supprimées : les 106 anciennes images d'interface (`images/interface/boutons` et `deroulants` ; originaux dans
  `C:\ia image`) et 27 anciennes images qu'aucun écran ne chargeait (anciens fonds, flèches, livre, orbe, sac, parchemins, pièges).
  Leurs entrées dans `foyers.json` sont retirées. Les anciennes images restent dans l'historique git.
- `gemmes/rouge.png`, `gemmes/bleu.png` et l'anneau de `gemmes/boule_verre.png` : refaits le 2026-12-31.
- Non affichées mais gardées, en attente de sa décision : 52 salles de blocs hors jeu et 2 salles retirées, `images/essai_charte`,
  `assets_2d`, `assets_3d`.

### 2026-12-28 (suite 16) — Fouilles, plein écran, cachette, atelier des sorts, captures

- **Camelote** (« Divers ») : tous les marchands l'achètent, apprentis compris. **Inventaire** : catégorie « Tout », ouverte par défaut.
- **Fouilles d'un lieu** (`Fouille.CHANCES_LIEU`, `BRUIT_LIEU`, valeurs de l'utilisateur) : réussite 35 % (bruit 5 à 20), réussite bruyante
  35 % (15 à 25), échec 25 % (5 à 20), échec bruyant 5 % (35 à 60). Un échec ne donne rien et le lieu reste à fouiller. Refuge : toujours
  réussi, sans bruit. Coffres (+10) et chaînes (+60) gardent un bruit fixe.
- **Images de salle sur tout l'écran** : plus de miroir (`marges.gdshader` supprimé). `outils/agrandir_salles.py` agrandit chaque salle en jeu
  par IA (Swin2SR, 1920 × 1280, `fond_ecran.webp`, 28 Mo pour 109 salles) ; `SallePeinte.cadrer` remplit la fenêtre sans déformer, en
  coupant un peu du haut et du bas. Nouvelle salle : relancer l'outil. Une sortie en partie cachée se clique sur ce qui en reste visible.
- **Pierre au centre des flèches** : rubis si l'interface est bleue, saphir si elle est rouge (`outils/generer_pierre_centrale.py`).
- **Cachette** (`scene_cachette.gd`) : vu de la cachette, le geôlier entre avec sa lanterne, s'arrête, puis s'éloigne ou charge. Un clic passe.
- **Atelier des sorts** (`editeur_sorts.bat`, `scripts/outils/editeur_sorts.gd`) : sorts et techniques du héros avec leurs altérations, un clic
  en retire une ; « Une seule altération par sort », « Aucune altération », annuler, fiche complète. Écrit `competences_editees.json`, comme
  l'éditeur des ennemis. Une partie déjà commencée reprend ces réglages au chargement (`Sauvegarde._relire_reglages`).
- **Capture** : toujours un seul coffre, neuf et fermé, avec au moins un objet confisqué (s'il y en a) et l'or ; il remplace l'ancien, ouvert ou
  non, et reprend ce qui n'y avait pas été récupéré. Pertes (25 %) et porteurs (25 %) inchangés.
- **Apprentis** dans une autre salle que leur maître : forgeron à la salle des creusets, alchimiste à la distillerie au lustre. L'assistante
  était déjà à part ; la cuisine ne change pas. Dans une partie en cours, ils déménagent avec leur boutique.
- Tests : `test_camelote`, `test_capture_coffre`, `test_editeur_sorts`. `test_emplacements` garde ses 180 échecs, identiques avant ces changements.

### 2026-12-28 (suite 17) — Grimoire, loups, se cacher des ennemis, discrétion

- **Icône du grimoire** refaite (`grimoire()` de `outils/generer_icones_menus.py`) : ferrures ajourées à pierres, encadrement perlé, volutes,
  deux cercles de runes, médaillon et sa pierre taillée, nerfs dorés, fermoir, signet. Rubis ou saphir selon l'interface.
- **Fouilles** : plus de pourcentage ni d'explication de bruit dans la liste ; il reste le nom de chaque lieu, et « vide ».
- **Grands espaces** (`zones.json` : `espaces_ouverts`, débuts de noms d'images `grande`, `prison`, `bloc_jardin`) : leurs ennemis suivent la zone
  `espace_ouvert` (loup 75, gobelin 15, squelette 10). Les élites et porteurs restent des gobelins. Dans une partie en cours, les groupes
  jamais vus y passent aussi. Ce n'est pas une zone de plus pour les geôliers ni pour le chevalier (`Zones.zone_ennemis`).
- **Se cacher d'un ennemi** (`_rencontre_ennemis`, `_passer_discretement`) : en entrant dans sa salle, « Combattre » ou « Me cacher »
  (`Aventure.chance_cachette`, 65 % moins le bruit). Caché : ni fouille, ni coffre, ni cuisine ; on l'affronte ou on sort (sortie au hasard des dés, remplacée le même jour par la traversée : suite 18)
  (`PASSER_BASE`, 75 %). Repéré en se cachant ou en sortant : combat, et l'ennemi joue en premier (`initiative_ennemis` de `Combat`).
  Même choix quand le bruit attire un ennemi. Le boss ne se contourne pas.
- **Discrétion**, septième caractéristique (touche 7 de la fiche ; l'autel peut en donner, aucun objet trouvé n'en porte) : tous les 2 points, −1d2 à chaque bruit et +1d2 points
  de pourcentage pour se cacher (geôlier compris) et pour passer. Relancé à chaque fois, 95 % au plus.
- **Atelier des sorts** : la liste montre aussi les compétences des ennemis. Test : `tests/test_discretion.gd`.

### 2026-12-28 (suite 18) — Pierres des flèches, traverser une salle sans être vu (traversée remplacée : suite 38)

- **Flèches de déplacement** (`outils/generer_touches.py`, `tailler`) : monture et contour de l'utilisateur inchangés, intérieur des pierres retaillé
  (cœur sombre, facettes, reflet blanc le long du côté éclairé, braise à l'opposé), aux teintes de la pierre centrale.
- **Traversée** (`scripts/interface/traversee.gd`) : une fois caché (65 % moins le bruit, comme avant), la vue de la cachette reste jusqu'à la sortie. Le
  joueur choisit une sortie (fenêtre, flèche ou clic), puis un itinéraire : « D'abri en abri » ou « Au plus court ». Il avance étape par étape
  (E, « Avancer », ou clic sur un abri), au moment qu'il choisit ; il peut revenir sur ses pas et changer d'allure (A).
  - Haltes calculées dans chaque salle : cercle plein = derrière le décor (invisible), cercle vide = dans l'ombre (vu de tout près seulement).
    Pointillés bleus : à couvert ; orange : à découvert.
  - L'ennemi fait sa ronde en temps réel, s'arrête et regarde autour de lui. Son champ de vision est montré au sol ; piliers et murs le coupent. Vu
    trop longtemps (0,1 s de près, 0,8 s au loin), touché, ou barre de bruit pleine : repéré, il joue en premier.
  - Bruit de chaque étape : 4 à 9 à pas de loup, 16 à 28 vite, selon la distance, moins la discrétion. S'il l'entend, il vient voir (« ? »).
  - Discrétion : le 1d2 % tous les 2 points sert à se cacher, puis de chance qu'un ennemi qui vient de voir le héros croie à une ombre.
  - Menus et dialogues mettent la traversée en pause.
- **Perceptions** (`scripts/logique/perceptions.gd`) : vue (hauteurs de héros), angle, ouïe, vitesse de ronde par sorte. Loup : vue courte, ouïe très
  fine ; archer : vue longue ; squelettes : presque sourds. Élites : × 1,15 en vue. Vue et ouïe se règlent en % dans l'éditeur (F4, Ennemis).
- Difficulté mesurée par `tests/test_traversee.gd` dans toutes les salles (hors refuges) : un joueur prudent passe 84 fois sur 100, un joueur
  pressé qui coupe au plus court 32 fois.

### 2026-12-31 (suite 3) — Version v0.49

- Première version Windows sans la musique (contrôlé dans le `.exe` et le `.zip`), avec tout ce qui a été fait depuis la v0.48. Le jeu exporté se lance sans erreur.
- Le `.zip` de la v0.48 (avec la musique, à ne pas publier) est gardé sur le PC : `sauvegardes_code/LE_Jeu_Ultime_Windows_v0.48.zip`.

### 2026-12-31 (suite 2) — Musique retirée des anciennes versions

- Demande de l'utilisateur. Supprimées de GitHub : les 48 versions Windows (v0.1 à v0.48) et leurs étiquettes, qui contenaient toutes la musique.
- L'historique publié de LE-Jeu-Godot est réécrit sans elle (mêmes enregistrements, même contenu). Copie complète d'avant, sur le PC seulement, à ne pas publier :
  `sauvegardes_code/historique_complet_2026-12-31.bundle`. Nouvelle façon de publier : voir « Règles de maintenance ».

### 2026-12-31 — Gemmes et anneau d'or originaux

- Demande de l'utilisateur : refaire la gemme rouge, la gemme bleue et l'anneau d'or des boules, très ressemblants aux précédents. `outils/generer_gemmes.py` les calcule
  (pierre bombée et fil d'or éclairés en haut à gauche) sans lire aucune image ; mêmes tailles, rien à changer dans les écrans.
- Relancer ensuite `outils/generer_boules.py` : l'anneau des boules (`boule_verre.png`) est celui de `rouge.png`. `outils/lisser_gemmes.py` est supprimé.
- Les trois images ne sont plus exclues par `.gitignore`.

### 2026-12-30 (suite 8) — Sauvegarde sur GitHub

- Projet envoyé sur LE-Jeu-Godot, sans nouvelle version Windows.

### 2026-12-30 (suite 7) — Fontaines de vie, fouille accroupie, compteur du geôlier

- **Salles de soins** (images de l'utilisateur, « fontaine de vie ») : `fontaine3` seulement
  (les deux premières images, essayées puis retirées à sa demande), réservée à ces salles (`PlanSalles.PREFIXE_FONTAINE`,
  `est_soin`) ; une ancienne partie change l'image de sa salle de soins à la prochaine visite de l'étage. Passages du fond, de gauche et de droite en sorties
  potentielles : la voisine peut être de n'importe quel côté. Le menu « Boire à la source » s'ouvre devant la fontaine de la salle. Lieux à fouiller : le tapis, le
  lierre, la vasque ; les vasques comptent comme un feu. Pas de vidéo de décor pour l'instant (image fixe). Import : `outils/importer_fontaines.py`, puis
  `mesurer_perspective.py --appliquer` et `agrandir_salles.py`. Test : `test_fontaines.gd`.
- **Fontaine bue** (demande de l'utilisateur) : l'eau perd sa magie en 2 s et reste ordinaire, bleu-gris, sans lueur turquoise (`SallePeinte.tarir`, « soin_utilise » de la
  salle), aussi en combat dans cette salle. Images `fond_ecran_bue.webp` calculées depuis les pixels des originales par `outils/ternir_fontaines.py`. Une vidéo de
  décor ajoutée plus tard ne sera montrée que tant que la source n'est pas bue.
- **Fouille accroupie** (images de l'utilisateur, 8 directions de 23) : il descend, fouille par terre, se relève (2,5 s, un clic abrège) ; pour ce qui est au sol
  (`Fouille.PAR_TERRE`, `NOMS_PAR_TERRE`). L'ordre des images est dans `SallePeinte.SUITE_FOUILLE`.
- **Compteur du geôlier** : quand une salle redevient silencieuse, ses barres déjà remplies (« alertes ») sont oubliées ; la suivante attire un ennemi, pas le geôlier.

### 2026-12-30 (suite 6) — Bruit des salles, geôlier

- **Bruit** (demandes de l'utilisateur) : une salle redevient silencieuse 6 minutes de jeu hors menus après son dernier bruit, que le héros y soit ou non
  (`Fouille.calmer`, `BRUIT_OUBLI`, « bruit_temps » de la salle). Après un combat, 99 au plus (`BRUIT_MAX_COMBAT`) : le combat seul n'attire plus personne.
- **Geôlier** : 380 PV (80 avant), dégâts contondants (Coup de gourdin et Botte secrète, mêmes dés). Les blessures d'une ancienne partie sont gardées. Il ne frappe
  toujours pas : après l'action du héros, il l'emmène.

### 2026-12-30 (suite 5) — Le héros fouille debout

- Images de l'utilisateur (`C:\ia image\personnage pour donjon\fouille debout`, 8 directions de 12), copiées par `python outils/importer_fouille.py debout` dans
  `images/salles_peintes/heros/fouille_debout` (contour clair du détourage retiré ; originaux intacts).
- `SallePeinte.fouiller_a` : le héros apparaît devant le lieu fouillé (`place_devant` : sol libre le plus proche), tourné vers lui, joue le geste (2,4 s, un clic ou une
  touche abrège), puis reste là. Le butin et le bruit arrivent après. `Fouille.geste` : « debout » (bibliothèques, tables, étagères, tonneaux, lierre, arbres…) ou
  « accroupi » (tapis, débris, ossements, potager, livres par terre, squelettes…).
- **Accroupi : en attente des images de l'utilisateur.** Dès qu'elles sont prêtes : `python outils/importer_fouille.py accroupi "<dossier>"`, rien d'autre à changer.
  D'ici là, ces lieux se fouillent sans geste, comme avant.
- Corrigé : un clic pendant une animation était ignoré (`Ecran._abreger`) ; la marche furtive ne pouvait donc pas être abrégée. Test : `test_fouille.gd`.

### 2026-12-30 (suite 4) — Endurance et Mana

- Demande de l'utilisateur, par tranche de 2 points : **Endurance** +5 PV régénérés par minute (2 avant), **Mana** +1 mana régénéré par minute (2 avant). Les PV et le
  mana max ne changent pas (`Caracteristiques.REGEN_PV_PAR_ENDURANCE`, `REGEN_MANA_PAR_POINT`).

### 2026-12-30 (suite 3) — Dépenser un point en cliquant sur la pierre

- Écran des caractéristiques : tant qu'il reste des points, les sept pierres brillent (`Ui.halo`, `Ui.eclairer_pierre`, couleurs `MenuCaracteristique.LUEURS`, rythme
  `BATTEMENT`) et un clic sur l'une d'elles dépense un point. Les triangles rouges sont retirés. Sans point, elles ne
  brillent pas et le clic ne change rien. Dans les deux cas, elles s'enfoncent puis remontent comme les autres boutons (`Ui.enfoncee`). Test : `test_boutons_enfonces.gd`.

### 2026-12-30 (suite 2) — Marche furtive dans les passages discrets

- Images de l'utilisateur (`C:\ia image\personnage pour donjon\marche furtive`, 8 directions de 8 images), copiées par `python outils/importer_marche_furtive.py` dans
  `images/salles_peintes/heros/furtif`. L'outil retire le contour clair du détourage, qui brillait dans le noir ; les originaux ne sont pas touchés.
- `VueCachette` : le héros caché part en marche furtive. L'image suit le chemin (`FOULEE`) à un pas égal (`ALLURE`), donc sans glisser ni accélérer au loin ; la
  traversée dure de 3 à 4,6 s selon la distance. Repéré, il se fige en plein pas, puis se redresse face à l'ennemi (image debout assombrie, `DEBOUT_SOMBRE`).
- Pas encore d'image « surpris » (`GROK_MARCHE_DISCRETE.md`). Test : `test_discretion.gd`.

### 2026-12-30 — Une pierre par caractéristique, magies apprenables en couleur

- **Caractéristiques** (onglet « Général ») : le nom est dans une plaque de pierre colorée, sertie dans la barre brune qui porte la
  description (sur deux lignes au besoin, `couper`) et la valeur. `MenuCaracteristique.PIERRES` [pierre, force de la couleur] : endurance rouge, force citrine,
  dextérité émeraude, intelligence améthyste profonde, sagesse labradorite (gris-bleu aux éclats changeants), mana bleue, discrétion noire. Citrine, améthyste et labradorite choisies par
  l'utilisateur : `python outils/generer_pierres.py caracteristiques`. Citrine, émeraude, améthyste et labradorite sont transparentes : facettes du
  dessus et du fond (`gemme` du générateur) et lumière au travers (`Ui.lumiere_gemme`, liste `MenuCaracteristique.GEMMES`). Taille des plaques : `MenuCaracteristique.PLAQUE`. Essai écarté : la barre entière en couleur (pas assez sobre).
- **Magies apprenables** (prérequis remplis) : tout le bloc est rouge ou bleu, la couleur choisie dans les options (`Ui.couleur_deroulants`), au lieu du texte vert. Le rouge
  y a les traînées exactes du bleu (`pierres/rouge_veine.png`, `python outils/generer_pierres.py brun`) ; les boutons rouges gardent leur jaspe. Les
  autres restent en brun sombre, avec ce qui manque en rouge ; les magies connues restent brunes.
- Dessin commun : `Ui.ligne_pierre(ci, r, matiere, survol, force, nom)`.

### 2026-12-29 (suite 44) — Options indisponibles plus sombres

- `Ui.LIGNE_INDISPONIBLE` (pierre) et `Ui.ENCRE_INDISPONIBLE` (texte) : fouilles vides, emplacements de sauvegarde vides, listes de choix, recettes, magies non apprises ou
  trop chères en combat. Le numéro et le détail (« vide ») s'éteignent avec le nom. Boutons éteints assombris de même (`Ui._fond_bouton`).
- Article trop cher en boutique : inchangé (seul le prix passe au rouge), on peut toujours le consulter.
- **Trait de couleur à gauche d'un objet** (inventaire, boutique) : son rang, `DescriptionObjet.RANGS` (gris médiocre, blanc commun, vert précieux, bleu rare, violet
  unique, orange légendaire). La camelote et la nourriture sont « communes », donc blanches. Question de l'utilisateur ; rien de changé.

### 2026-12-29 (suite 43) — Barres en pierre polie

- Lignes d'objets, choix et fouilles : pierre polie brune, veinée comme celle des boutons (`images/interface/pierres/brun.png`, `python outils/generer_pierres.py brun`), à la teinte
  des anciennes barres (48, 37, 26 à l'écran, choisie par l'utilisateur), à la place de la pierre brute craquelée (`pierre.png`), floue une fois agrandie. Réglage :
  `Ui.TEINTE_BARRES` (plus petit = plus sombre). Brillant : `Ui.POLI_BARRES` (1 = celui des boutons), un peu plus doux pour laisser le texte lisible. `pierre.png` ne sert plus que de secours.
- Essais écartés par l'utilisateur : la pierre grise teintée (d'abord trop claire, puis trop sombre) et une pierre sans aucune veine (trop lisse).
- La lumière du haut s'éteint avant le milieu de la barre (plus de raccord visible). La force de la couleur est `BRUN` dans `outils/generer_pierres.py` ; relancer ensuite l'import.
- « Vente en lot » et pierre craquelée : elles étaient déjà là avant le 2026-12-29 (captures du 31 octobre et du 28 décembre) ; elles ne viennent pas du travail
  sur Chronicon, dont les trois scripts principaux ne font que lire les images du jeu.

### 2026-12-29 (suite 42) — Vente en lot retirée, livres rares rendus d'affilée

- **« Vente en lot »** (panneau à droite de l'onglet « Vendre », par rang d'équipement) retirée de toutes les boutiques, à la demande de l'utilisateur. Le dialogue de
  l'apprenti ne reste plus visible derrière sa boutique.
- **Bibliothécaire** : la liste reste ouverte après chaque livre rendu ; « Tout rendre » en tête dès qu'il y en a deux. « Retour », ou le dernier livre rendu, quitte aussi le dialogue.
- Test : `test_livres_rares.gd`.

### 2026-12-29 (suite 41) — Boutique, deux codex, squelettes de prison

- **Boutique vide ou cassée** (« Vendre » chez l'assistante) : le jeu était ouvert pendant une modification des scripts ; la boutique, lue plus tard, était dans sa nouvelle
  version et le reste dans l'ancienne. Tous les scripts sont maintenant lus au lancement (`principal.charger_scripts`, environ 1 s). Une modification se voit
  donc après avoir relancé le jeu.
- **Codex réveillés** (`scripts/logique/codex.gd`) : la bibliothécaire rend le Codex qui respire et le Codex de chair au lieu de les échanger (« recompense » et
  « description_reveille » dans `objets_divers.json`). Ils agissent tant qu'ils sont dans le sac ; double-clic pour les ouvrir. Plume, sceau et loupe ne sont pas des livres.
- **Codex de chair** : par sorte (`sous_classe`, variantes réunies), compte dans `joueur.codex_chair`. Bonus dans `Formules.bonus_codex` ; réduction avant bouclier et
  armure (`_codex_reste` de `Combat`). L'info-bulle et les dégâts prévus en tiennent compte.
- **Squelettes simples** : dans la prison seulement (salles et couloirs), et ils n'en sortent pas. Zone « prison » et clé « prisons » de `zones.json` : 50 squelettes,
  30 loups, 20 gobelins (proposition de Claude). Cryptes : guerriers, mages et élémentalistes. Ailleurs : gobelins et loups. Parties en cours converties au
  chargement (`Aventure.ranger_squelettes`).
- Test : `tests/test_codex.gd`.

### 2026-12-29 (suite 40) — Codex, bruit des combats, feu et cuisine, trois diablotins

- **Livres rares** : les 20 s'appellent « Codex… », et eux seuls. Les parties en cours changent de titres au chargement (`ObjetsDivers.ANCIENS_TITRES`).
- **Diablotins** : 3 par étage (7 avant, décision du 2026-10-27), donc 6 informations au plus sur la carte. Les parties en cours perdent ceux en trop,
  en comptant ceux qui ont déjà parlé (`Aventure.garder_diablotins`).
- **Bruit** : un combat fait 30 à 45 de bruit, moins la discrétion (`Fouille.BRUIT_COMBAT`), gagné ou fui. Barre pleine une première fois dans une salle : des
  ennemis ; à partir de la deuxième : le geôlier (`Fouille.ALERTE_GEOLIER`, « alertes » de la salle). Là où il ne va pas (jardin, cryptes, boss), des ennemis.
  Son minuteur de 2 minutes ne change pas.
- **Cuisine** : bouton « Cuisiner au foyer » dans la cuisine (il fallait connaître la touche K). Feu de camp avec du bois seul dans les 149 salles où un feu est peint
  (`donnees/feux_salles.json`) ; dans les 12 autres, silex (10 feux) et amadou (6 feux), donnés au départ d'une nouvelle partie. Plus besoin d'eau
  (`eau_par_preparation` vide dans `cuisine.json`).
- Tests : `test_bruit_feu.gd` (nouveau), `test_cuisine`, `test_livres_rares`, `test_diablotins`, `test_ennemis_fuite`, `test_options_salle`.

### 2026-12-29 (suite 39) — Boutiques, endurance, prisonniers, outils

- **Quitter une boutique** d'apprenti ou de commis ferme aussi le dialogue (`Rencontres.commis`).
- **Gobelin blessé** : « Le soigner » n'est proposé qu'avec une potion dans le sac, et le bouton la nomme.
- **Endurance** : +10 PV max tous les 2 points (5 avant). Parties en cours : mises à jour au chargement (`pv_endurance_10`), PV des talents gardés. Les ennemis
  gardent leurs PV (`Ennemis.ENDURANCE_PAR_POINT_ENNEMI` 4 → 2).
- **Prisonniers des cellules** : seuls les 3 qui ont une quête restent (`Aventure.retirer_prisonniers_sans_quete`, parties en cours comprises). Les autres sont encore peints
  dans les images, mais on ne leur parle plus. Le prisonnier **enchaîné** (rencontre : il donne une clé) est gardé. « accueil » et « informations » de
  `prisonniers.json` ne servent plus.
- **Catégorie « Outils »** dans le sac et chez les marchands (`ObjetsDivers.est_outil`) : marmite, seau, silex, amadou, bois, brandon, pages et recettes, clés,
  objets de quête, cristaux d'âme, livres rares.
- **Animation de fuite** jugée pas terrible par l'utilisateur : une marche discrète est à faire par Grok, demande prête dans `GROK_MARCHE_DISCRETE.md`.
- Récompenses des livres rares : premières propositions refusées, nouvelles dans `FEUILLE_DE_ROUTE_AVENTURE.md`.
- Test : `tests/test_outils_dialogues.gd`.

### 2026-12-29 (suite 38) — Fuite animée, livres rares de la bibliothécaire

- **Cachette** : retour à la version sans interface (suite 36), avec une **animation du départ** (`VueCachette.partir`, 3 à 4 s ; un clic la passe). Le héros sort de
  l'ombre et marche vers la sortie choisie, dans le dos de l'ennemi, qui s'éloigne de l'autre côté. Raté : l'ennemi se retourne à mi-chemin, vient sur lui et frappe, puis le
  combat commence (il joue en premier). Chances inchangées (`PassageDiscret`). Loup, lancier, défenseur et squelettes n'ont pas de marche animée : ils glissent sans montrer leur dos.
- **Directions** : la porte des archives de la bibliothèque mène à gauche sur la carte (à droite en miroir), mais sa flèche disait « Haut » (exception `PORTES_AU_FOND`,
  retirée). Toutes les flèches suivent la carte, sans exception (`test_fleches_boutiques`).
- **Livres rares** : 20 livres (17 nouveaux, plus le Codex du Premier Mage, l'Évangéliaire et le Grimoire scellé), « rare » dans `donnees/objets_divers.json`. Un seul exemplaire
  chacun par partie : trouvé, même vendu, un livre ne sort plus (`joueur.livres_rares`). Le geôlier ne les perd jamais. Trouvés dans les bibliothèques (`fouilles.json`,
  poids 7 et 1) : environ 6 ou 7 par partie en fouillant les 46 bibliothèques (mesuré).
- **Bibliothécaire** (`Rencontres.bibliothecaire`) : bouton « Livres rares », la liste, un livre donné contre sa « recompense » (réglable par livre dans le catalogue). Pour
  l'instant, toujours un **cristal d'âme mineure** : double-clic dans le sac, il se brise et donne 1 âme. La suite : `FEUILLE_DE_ROUTE_AVENTURE.md`.
- Listes des artisans : 6 lignes par page au lieu de 8 (les dernières passaient sous les boutons).
- Tests : `test_livres_rares.gd` (nouveau).

### 2026-12-29 (suite 37) — Mini-jeu de la cachette remis (retiré : suite 38), diablotins sur la carte, salles en double

- **Cachette** : l'utilisateur préfère le mini-jeu (suite 18, `traversee.gd`), remis tel quel ; il le trouve trop difficile, une mécanique plus facile et plus
  ludique est à trouver. La suite 36 est revenue en suite 38. Les versions sont dans `../sauvegardes_code` : `cachette_1_traversee`, `cachette_2_des`,
  `cachette_3_lumieres` (passages éclairés, sans interface).
- **Un seul diablotin ou succube par salle** (`Aventure.separer_paisibles`, à la création de l'étage et à l'ouverture d'une partie).
- **Ce que dit un diablotin se marque sur la mini-carte et la carte** (`Rencontres.marques`, `Carte.dessiner_marque`) : geôlier, chevalier, succube, cachette, livres, clé du boss,
  salle fermée, affaires confisquées. Hors de la mini-carte : l'icône est au bord, du côté où aller. Force et faiblesse du boss : sous le titre de la carte.
  - Un **mensonge** se marque aussi, dans une salle jamais visitée ; la marque s'efface quand le héros y arrive. Une vraie marque s'efface sur place quand la chose est
    prise ou partie (geôlier, chevalier : la marque dit où ils étaient). Texte et marque désignent toujours la même salle.
- **Deux salles identiques à la suite** : `crypte7` est la copie exacte de `crypte2`, et `couloir_prison2` celle de `couloir_prison1` (même fichier importé deux fois).
  `PlanSalles.DOUBLONS` les retire du tirage ; les cryptes ont une salle par image, soit 13 au lieu de 14. Une partie déjà commencée garde ses cryptes.
- Test : `tests/test_diablotins.gd` (compare aussi toutes les images des salles).

### 2026-12-29 (suite 36) — Caché : plus d'interface, les passages s'éclairent (remis en suite 38)

- Essai demandé par l'utilisateur. Caché, **toute l'interface disparaît** et aucun dé ni pourcentage ne se voit. Les passages que le héros peut prendre
  s'éclairent un peu (`VueCachette.passages`, `RAYON`, `ECLAT`), plus fort sous la souris ; une porte verrouillée sans la clé reste noire.
- Clic sur un passage (ou flèches, ZQSD) : il part ; clic sur l'ennemi : attaque par surprise. Le cœur bat, puis le noir (réussi) ou l'ennemi qui vient (repéré).
- Le tirage et les chances de la suite 35 ne changent pas, ils ne sont plus montrés.
- Pour revenir en arrière : `../sauvegardes_code/cachette_1_traversee` (abri en abri, suite 18) et `cachette_2_des` (dés montrés, suite 35).

### 2026-12-29 (suite 35) — Caché : choisir une direction, puis les dés (retiré : suite 37)

- Demande de l'utilisateur : plus de traversée en temps réel (suite 18, `traversee.gd` supprimé). Une fois caché, la **vue occultée** de la scène reste
  (`scripts/interface/vue_cachette.gd` : salle dans le noir, l'ennemi va et vient). Le joueur choisit une direction (fenêtre, flèche ou clic sur la
  sortie) ; **deux dés de pourcentage** décident. Réussi : tout devient noir, il change de salle. Raté : l'ennemi vient, combat, il joue en premier.
- Chance de chaque sortie (`scripts/interface/passage_discret.gd`, constantes en tête du fichier), montrée avant de choisir, détail à l'info-bulle :
  - départ 85 ; −5 par longueur de héros à découvert (−40 au plus ; ombre, décor et cachettes ne coûtent rien ; le chemin préfère les abris) ;
  - −10 si le passage frôle l'ennemi ; jusqu'à −20 selon la barre de bruit ;
  - vue et ouïe de l'ennemi (`Perceptions`) : archer −6, loup −4 (+4 vue, −8 ouïe), squelettes +6 ; réglables dans l'éditeur F4 ;
  - +1d2 tous les 2 points de discrétion ; entre 10 et 95 %.
  - **demi-tour** (la salle d'où il vient, `chemin`) : 95, jusqu'à −5 selon le bruit.
- Se cacher ne vide plus la barre de bruit : elle compte pour partir, et se vide au lancé ou au combat. « Attaquer par surprise » : le héros joue en premier.
- Une porte verrouillée se vérifie avant de lancer les dés (la clé sert à ce moment).
- Mesuré dans toutes les salles, silencieux, face à un gobelin combattant (`tests/test_passage_discret.gd`) : de 29 à 85 %, une sortie sur deux à 66 % ou plus.
- `Perceptions` : angle de vue et vitesse de ronde retirés (ne servaient qu'à la traversée). `SallePeinte.guide` retiré.

### 2026-12-29 (suite 34) — Compétences des ennemis réunies : le tranchant

- Demande de l'utilisateur : trop de noms pour des attaques identiques. On garde **une attaque aux dés les plus faibles**, avec un nom simple, et la **Force** de chaque
  ennemi fait la différence (+1d2 aux coups physiques tous les 2 points, comme pour le héros).
- **Coup d'épée** des ennemis (`Coup_d_epee_mineur`, 3d2) remplace Coup d'épée mineur, Épée rouillée, Épée longue rouillée et Lame ébréchée. Force
  (`DonneesEnnemis.FORCES`, « force » de `donnees/ennemis.json`, réglable dans l'éditeur F4) : squelette invoqué 0, squelette et geôlier 2, guerriers squelettes 6.
  Dés joués inchangés : 3d2, 4d2, 6d2.
- **Double coup d'épée** (avant : Taillade furieuse), 2 coups de 3d2 ; la Force est partagée entre les deux coups. Botte secrète passe à 2d2 : 3d2 avec la Force du geôlier.
- Changent un peu, à cause de la Force : le Double coup d'épée (13,5 au lieu de 12) et le Coup de bouclier du guerrier squelette cuirassé (9 au lieu de 4,5).
- Les anciens noms des parties enregistrées sont convertis (`Competences.REUNIES`). Reste à faire : perforant, contondant, magie. Tests : `test_squelettes`, `test_degats_editeur`.

### 2026-12-29 (suite 33) — Équilibrage : mesures et propositions, rien de changé dans le jeu

- `EQUILIBRAGE.md` : écarts trop faibles entre coups d'arme, sorts de niveau 1 et de niveau 2 (signalé par l'utilisateur), nouveaux dés et sorts d'ombre
  proposés, toutes les mesures, et ce qu'il faut pour reprendre.
- `outils/equilibrage/` : simulateur de combats, dégâts par coup, série de tests. Ils utilisent des sauvegardes à part, jamais les vraies parties.

### 2026-12-29 (suite 32) — Sorts de chaos

- **Souffle du chaos** (niv. 1, 2 mana) : 5d2 chaos + 5d2 feu, vulnérabilité au chaos et au feu 10 %. Les ennemis gardent
  leur Souffle mineur (il a maintenant sa propre ligne dans `valeurs_competences.json`).
- **Niveau 2** (4 mana) : Lame du chaos (altération du héros « lame du chaos », 4 tours : chaque attaque physique qui blesse fait 3d4 chaos en plus, 25 % de
  vulnérabilité au chaos, 25 % d'affaiblissement ; brique `arme_enchantee`), Déchirure (16d2, coûte 8 PV, vulnérabilité au chaos et usure magique 100 %),
  Cataclysme (1d4 chaos + 1d2 de chacun des 8 autres types sauf la lumière, vulnérabilités magique et élémentaire 100 %).
- `contrecoup` {chance, pv} d'une compétence : PV perdus par le lanceur, une fois par lancer, jamais mortel (`Combat.lancer`).
- Le silence bloque aussi les sorts de niveau 2 sans dégâts (`Combat.est_bloquee_par_silence`).
- Test : `tests/test_chaos.gd`. Le Souffle coûtait d'abord 4 PV une fois sur quatre : retiré à la demande de l'utilisateur.

### 2026-12-29 (suite 31) — Bonus comptés une fois par sort, tous les dégâts en dés, PV et équipement

- **Bonus de dégâts des sorts** (règle de l'utilisateur) : la caractéristique, les dégâts plats de l'équipement et les dés de l'enchanteresse comptent
  une seule fois par sort. Un sort à plusieurs types (Souffle du chaos, Éruption du chaos) ne donne la caractéristique et les dégâts plats qu'à son
  premier type (`Formules.part_bonus`) ; Orage en donne un tiers à chacun de ses 3 premiers éclairs et rien aux suivants (`part_par_coup`,
  `coup_en_cours` posé par `Combat.lancer`). Les pourcentages multiplient tous les dégâts.
  Même règle pour les attaques de l'arme et celles des ennemis : Frénésie et Enchaînement donnent la moitié des bonus à chaque coup (dé bonus
  et améliorations de l'arme compris, `Formules.des_ajoutes`), Rafale de lance un tiers. Une frappe en plus donnée par un talent n'a pas de bonus.
- **Dégâts en dés** : plus de dégâts fixes dans les sorts du joueur. Éclair 4d5 et arc 2d7, Brasier 11d2, Fumée 9d2, Brise-glace +4d2 par cran,
  Surtension décharge 2d6, Surcharge +2d3 par mana (avant : +30 % du total, bonus compris), Marque arcanique 2d4. La fiche du sort montre ses dés.
- **PV et équipement** : même règle que le mana, équiper ou retirer un objet ne change que le maximum ; seul ce qui dépasse est retiré (`pv_dus` supprimé).
- Une partie enregistrée relit ces effets au chargement (`Competence.EFFETS_PROPRES`).
- Tests : `test_foudre`, `test_froid`, `test_arcane`, `test_sorts_niveau2`.

### 2026-12-29 (suite 30) — Mana et équipement, butin des niveaux à part, sorts de niveau 2 séparés

- **Mana** : équiper ou retirer un objet change le mana maximum, jamais le mana restant, sauf pour le ramener au nouveau maximum
  (`Personnage._changer_bonus_item`). Jamais négatif ; les coups à 0 mana sont toujours permis ; une ancienne partie est réparée au chargement.
- **PV** : voir la suite 31.
- **Butin** : les catacombes comptent comme l'étage 2, la bibliothèque, le laboratoire et la forge comme l'étage 1 (`Donjon.niveau_butin`) ; leur
  numéro (101 et plus) donnait du légendaire et des potions de niveau 3.
- **Sorts de niveau 2** : des sorts à part entière, avec leur propre nom, dans « Magies disponibles » (`Sorts.NIVEAU_2`). Il faut au moins 2 dans
  l'attribut de l'élément (équipement compris), connaître le sort de niveau 1, et 1 point de magie par sort. Tous peuvent être appris. Les
  livres et les prisonniers n'en donnent pas. L'écran `menu_amelioration` est supprimé.
- **Corrigé** : une élite redevenue ennemi ordinaire (`Aventure.ranger_ennemis`) pouvait être d'une espèce interdite dans sa salle.
- Tests : `tests/test_sorts_niveau2.gd` (`grimoire`, `reserves`, `niveaux_butin`).

### 2026-12-29 (suite 29) — Arcane : Trait arcanique et son niveau 2

- **Trait arcanique** : 13 dégâts, 30 % de chance de voler 1 mana (`vol_de_mana`, rendu après le paiement du sort), vulnérabilité à l'arcane 10 %. Les ennemis
  gardent l'ancien (`Trait_arcanique_mineur`).
- **Niveau 2** (valeurs de l'utilisateur après essais) : Rupture arcanique (4 mana, 10 dégâts, brûle 6 mana : `brule_mana`, 2 crans d'Usure et d'Usure magique :
  `crans_alterations`, affaiblissement 50 %), Surcharge (3 mana et jusqu'à 3 de plus, 14 dégâts +30 % par mana : `surcharge`, `Talents.mana_en_plus`), Marque
  arcanique (4 mana, 10 dégâts ; les 3 prochaines attaques physiques, dans les 6 tours, font +5 d'arcane et brûlent 2 mana : `Alterations.depenser_marque`).
- Test : `tests/test_arcane.gd`.

### 2026-12-28 (suite 28) — Les ennemis ne font plus perdre de tour

- Demande de l'utilisateur. Retirés des sorts et attaques des ennemis (`donnees/valeurs_competences.json`), leurs autres effets restent : Éclair mineur (paralysie,
  électrocution), Décharge (électrocution), Givre mineur (lenteur), Envoûtement (sommeil), Coup de bouclier (étourdissement), Trait de l'ombre (terreur), Caresse
  des ombres (décrépitude). Le Silence reste : il bloque les sorts, pas le tour. Vérifié par `tests/test_foudre.gd`.
- **Orage** : chaque éclair prend un tiers des bonus de dégâts (caractéristique, équipement, dés d'enchantement) : `coups_en_plus.part_bonus` dans
  `donnees/competences.json`. À la moitié, il était trop fort avec un équipement de rang 3 (4,8 tours contre les élites, 6 à un tiers).

### 2026-12-28 (suite 27) — Foudre : Éclair et son niveau 2

- **Éclair** : 4 à 20 dégâts (1d17 + 3), 25 % de chance d'un arc (+8, `arc`), vulnérabilité à la foudre 10 %. Plus de paralysie ni d'électrocution ; les ennemis
  ont leur propre version (`Eclair_mineur`).
- **Niveau 2** (4 mana) : Orage (3 éclairs de 2d4, chacun 20 % d'en déclencher un autre, 6 au plus : `coups_en_plus`, boucle de `Combat.lancer` ; vulnérabilité 10 % par
  éclair ; bonus réduits par éclair, voir suite 28), Coup de tonnerre (1d38, vulnérabilité 25 %), Surtension (12, altération « électrisé » 4 tours :
  40 % de chance d'une décharge de 7 à chaque attaque de celui qui l'a posée, `Alterations.decharge_de`).
- Réglés pour valoir le feu et le froid (combats simulés : 6,2 à 6,5 tours, 35 à 36 PV perdus). Test : `tests/test_foudre.gd`.

### 2026-12-28 (suite 26) — Froid : Frisson et niveau 2 de Givre

- **Frisson** (demande de l'utilisateur : les tours perdus au hasard étaient trop forts) : crans de froid, −8 % de dégâts infligés par cran, 5 tours. Au 3e, la cible
  **gèle** (1 action perdue, donc le tour pour presque tous), les crans partent et elle est **endurcie au froid** 3 tours (`Alterations._geler`). Le Gel dure 1 tour au lieu de 2.
- **Givre** : 1 cran et vulnérabilité au froid 10 % (25 % au premier essai), à la place de la lenteur et de la réduction de dextérité. Les ennemis gardent l'ancien (`Givre_mineur`).
- **Niveau 2** (4 mana, valeurs de l'utilisateur après essais) : Étreinte de glace (15, 2 crans, vulnérabilité au froid 80 %), Brise-glace (12, +6 par cran consommé :
  `degats_par_frisson`), Armure de givre (12, 1 cran, absorbe 12 dégâts pendant 3 tours — 8 et 10 au premier essai, combats trop longs ; elle ne renvoie pas de dégâts ; qui frappe le héros prend 1 cran par tour et 25 % de vulnérabilité au froid,
  même si l'armure est brisée : `Alterations.riposter`).
- Briques nouvelles : `cran_de_froid`, `insensible_froid`, `riposte_froid`. Test : `tests/test_froid.gd`.

### 2026-12-28 (suite 25) — Stocks des marchands et trajets des apprentis

- **Nouveaux stocks** (demande de l'utilisateur) : tous les marchands changent tout leur stock toutes les heures de jeu, hors menus (`Marchand.PERIODE_STOCK`,
  `joueur.temps_hors_menus` : exploration et combats). Ce que le héros leur a vendu reste à racheter. Le temps restant est écrit dans la boutique.
- **Trajets, premier pas** : les 5 dernières minutes (`Marchand.TRAJET`), les quatre apprentis sont à leur réserve (`Marchand.RESERVES`) : cellier gauche,
  réserve du laboratoire, salle du chaudron, archives. Leur boutique est fermée et ils en reviennent avec le nouveau stock (`Aventure.postes`). Ils passent d'une
  salle à l'autre sans qu'on les croise en chemin. Textes `reserve`, `absent`, `part`, `retour`, `arrive` de `donnees/dialogues.json`.
- **Livres très rares** : 180, 300 et 450 pièces (demande : entre 150 et 450). **Lettre d'amour jamais lue** : un peu moins rare.
- Test : `tests/test_reapprovisionnement.gd`.

### 2026-12-28 (suite 24) — Âmes des élites, points de magie, fouilles et livres

- **Points de magie** (demande de l'utilisateur) : siphonner l'âme d'une élite en donne 1 (`Aventure.cadavre`, `elite` du corps), en plus de ses 3 âmes.
  Il sert à apprendre un sort (double-clic, grimoire) ou à passer un sort au niveau 2 (`Sorts.ameliorer`, écran `menu_amelioration.gd`).
- **Élites garanties** : 2 facultatives par étage (`Aventure.ELITES_PAR_ETAGE`, `_garantir_elites`), en plus de celle qui porte la clé du boss, et 1 dans les
  cryptes ; dans un cul-de-sac (`GenerateurEtage.REPAIRES` passe de 2 à 3 : un repaire de plus par étage). Vaut pour les étages créés après cette date.
- **Fouilles** : 1 trouvaille (50 %), 2 (45 %) ou 3 (5 %) au lieu de 2 ou 3 (`Fouille.TIRAGES`).
- **Tapis** : 55 objets de plus, perdus ou cachés là depuis des siècles, de 1 à 60 pièces ; moins de tissu déchiré ; la lettre d'amour jamais lue est presque
  introuvable (un donjon compte 60 à 70 tapis) ; une clé rouillée, rarement (catégorie `cle` de `donnees/fouilles.json`).
- **Livres** : 40 titres de plus (`donnees/objets_divers.json`), de 2 à 60 pièces, un seul à la fois ; les plus chers sont les plus rares (`donnees/fouilles.json`).

### 2026-12-28 (suite 23) — Sorts de niveau 2 (feu), grandes vulnérabilités

- **Grandes vulnérabilités** (demande de l'utilisateur) : une pour chacune des 10 vulnérabilités, 4 tours. +40 % pour un élément (petite : 25 %) et la totale
  (25 %), +30 % pour un groupe (20 %) : `Alterations.GRANDE_VULNERABILITE_*`. Aucun cumul avec la petite du même type : la grande passe devant, la petite est
  cachée et sans effet (`data["masquee"]`), et reprend si elle dure plus longtemps. Deux types différents (feu et élémentaire) s'ajoutent toujours.
  Les talents d'une vulnérabilité valent aussi pour la grande.
- **Boule de Feu niv. 2** (4 mana), un seul choix définitif, le niveau 1 reste : Tourment du feu (4d3 ; brûlure et grande vulnérabilité au feu 100 %),
  Brasier (10d2 + 2 ; brûlure 40 %, vulnérabilité au feu 25 %), Fumée (8d2 + 1 ; aveugler 80 %, brûlure 40 %, vulnérabilité au feu 25 %).
- **Obtenu avec 1 point de magie** (suite 24) :
  `Sorts.AMELIORATIONS`, `peut_ameliorer`, `ameliorer`, et l'écran des trois choix `Ecrans.menu_amelioration(joueur, sort)`.
- **Ajouter un sort niv. 2** : une entrée dans `competences.json` (`amelioration` : son nom), une dans `valeurs_competences.json` (chances exactes),
  ses dés dans `Formules.DES_COMPETENCES`, sa classe dans `Sorts.AMELIORATIONS`. Ils sont réglables dans l'atelier des sorts.
- Écrans : le niveau d'usage d'une compétence s'appelle « Maîtrise », pour ne pas le confondre avec le niveau 2 d'un sort.
- Test : `tests/test_sorts_niveau2.gd`.

### 2026-12-28 (suite 22) — Durée des altérations

- **Défaut corrigé** : la durée de toutes les altérations baissait au début du tour du porteur, avant son action. Une gêne de 3 tours
  (aveuglement, silence, affaiblissement, caractéristiques...) ne gênait donc que 2 actions, pour le héros comme pour les ennemis.
- **Deux moments** (`BriquesAlterations.BRIQUES_FIN_DE_TOUR`, clé `fin_de_tour` calculée d'après les briques, donc aussi pour les altérations créées dans l'éditeur) :
  - à la **fin** du tour du porteur : ce qui change ses actions (toucher, critiques, caractéristiques, dégâts infligés, soins reçus, vol de vie, silence) ;
  - au **début** : dégâts, soins et mana de chaque tour, tours et PA perdus, protections, vulnérabilités, compte à rebours (condamnation).
- Un bonus que le porteur se donne ne compte pas l'action qui le pose (`data["fraiche"]`). `Alterations.fin_de_tour` est appelée par `Combat.tour_ennemis`.
- **Vulnérabilités**, armure ou résistances brisées, usure, marque (clé `expose`, `BriquesAlterations._expose_seulement`) : posées pendant le tour de l'adversaire,
  leur premier début de tour ne compte pas ; elles servent donc à autant d'attaques que leur durée (avant : une de moins), sur l'ennemi comme sur le héros.
  Celles qui ont aussi un effet de chaque tour (électrocution, corruption, gel, pétrification) sont inchangées.
- Test : `tests/test_durees_alterations.gd` (les 78 altérations, sur un ennemi et sur le héros).
- **Sorts de niveau 2** : Boule de Feu décidée (`SORTS_NIVEAU_2.md`, section 0), rien dans le jeu.

### 2026-12-28 (suite 21) — Fouilles plus risquées et plus rentables, ancien grimoire

- **Fouilles d'un lieu** (valeurs de l'utilisateur, `Fouille.CHANCES_LIEU`, `BRUIT_LIEU`) : réussite 25 % (bruit 10 à 20), réussite bruyante 40 %
  (30 à 45), échec 25 % (10 à 20), échec bruyant 10 % (50 à 65). Ratée, la fouille est à recommencer ; toujours réussie et silencieuse dans un refuge.
- **Butin** : une fouille réussie donne 2 ou 3 trouvailles différentes (`Fouille.TIRAGES`), en plus grand nombre (`donnees/fouilles.json`) : fruits et
  bois des arbres, livres, tissus et or sous les tapis (nouveau meuble « tapis »). Bibliothèque : 5 % de potion en plus (ligne « chance »).
- **Endroits** : au moins 3 par image de salle (`donnees/lieux_fouille.json`), relevés en regardant les 138 images qui en avaient 1 ou 2.
- **Grimoire** : l'ancien est remis à la demande de l'utilisateur (images et `outils/generer_icones_menus.py`).
- **Sorts** : propositions dans `SORTS_NIVEAU_2.md`, rien dans le jeu.

### 2026-12-28 (suite 20) — Variantes adoucies, commerce de cuisine, élites en cul-de-sac, grimoire, boutons de magie

- **Variantes de guerriers** : écarts légers (demande de l'utilisateur). Chacune joue les coups de l'ennemi de base, avec un seul geste en plus ;
  plus de Protection. PV : enragé 55-65, équilibré 60-70, cuirassé 65-75 (guerrier squelette 70 / 80 / 90) ; dégâts dans `DEGATS_VARIANTES`. Un
  cuirassé tient 5 à 16 % de coups de plus que l'ennemi de base (jusqu'à 60 % avant). Mêmes valeurs dans `donnees/ennemis.json`.
- **Geôlier** : l'échec au hasard de `test_geoliers_secteurs` venait du test (le geôlier était déjà dans la salle du héros) ; le jeu était juste.
- **Commis de cuisine** : « Acheter ou vendre » (`Marchand.APPRENTIS["cuisine"]`) ; il achète nourriture, ingrédients et camelote.
  `Marchand.ajouter_cuisine` lui donne, comme au marchand de la carte (aussi ceux des anciennes parties), les ingrédients de 4 plats (2 connus, 2 à
  découvrir), une marmite, un seau, un silex, de l'amadou et du bois.
- **Recettes** (écran de cuisine) : un clic sur une recette connue la cuisine avec le sac (`Cuisine.ingredients_pour`), ou dit ce qui manque ;
  celles qu'on peut faire ici sont en tête. Œufs durs : impossibles avant (œuf + œuf donnait toujours l'omelette), corrigé, liste refaite.
- **Élites** : seulement dans un cul-de-sac (`Aventure.impasse`). L'étage n'en avait aucun de libre : `GenerateurEtage.REPAIRES` en ajoute 2 (une
  seule sortie, en bas), et les cryptes en gardent toujours un. Une élite sans cul-de-sac redevient ordinaire ; sur un étage d'une ancienne partie, celle
  qui porte la clé du boss garde une salle qu'on peut contourner. Le bruit n'attire plus jamais une élite.
- **Boutons des types de magie** : `Ui.onglet_magie`, une pierre par type (`outils/generer_pierres.py`, `MAGIE`). Tranchant, perforant, contondant :
  hématite, émeraude, œil-de-tigre en attendant son choix (`PROPOSITIONS`).

### 2026-12-28 (suite 19) — Plus de potions chez les ennemis, variantes de chaque classe

- **Soins** : les ennemis n'ont plus de potion ; seuls les chamans ont Soin mineur et Récupe. Le Trait de l'ombre n'a plus de siphon de vie (il
  soignait son lanceur) : affaiblissement à la place. Le talent « butin » ne jouait que sur la potion bue par l'ennemi : il est sans effet.
- **Variantes** (`DonneesEnnemis.VARIANTES`) : trois sortes par classe, tirées à parts égales. « sous_classe » (image, animations, faiblesses,
  interdictions de salle) ne change pas ; « variante » donne PV, dégâts, compétences, IA et butin (`DonneesEnnemis.sorte_de`). Chacune se règle
  dans l'éditeur des ennemis, avec un nouveau champ « Dégâts ». Les anciennes parties en reçoivent une à la première lecture.
  - Lancier, archer, guerrier squelette : équilibré ; enragé (dégâts × 1,25, moins de PV, coups doubles) ; cuirassé (dégâts × 0,75, plus de PV,
    Protection et Coup de bouclier ou Tir précis). Au moins 50 PV : la règle des 4 coups du héros de départ tient.
  - Sorcier gobelin et mage squelette : ombre (aveugle, affaiblit), arcanes (brûle le mana, brise les résistances), chaos (dégâts forts, corruption).
  - Élémentaliste squelette et chaman : feu, foudre, froid.
  - Féticheur : maudisseur (affaiblit), envoûteur (aveugle, endort, réduit au silence), pestiféré (poison, peste, corruption).
- **Retirés pour le moment** : gobelins combattant et défenseur (`retires` de `donnees/zones.json` ; en effacer un le remet). L'IA du combattant sert
  encore au geôlier. Une variante peut être imposée à une zone : `"sorcier_arcane": 1`.
- 17 compétences en plus (`donnees/competences.json`, `sorts.json`, dés dans `Formules.DES_COMPETENCES`). Test et mesures : `tests/test_variantes.gd`.
