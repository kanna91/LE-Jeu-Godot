# Équilibrage des sorts : où on en est, propositions en attente, mesures

> **En pause depuis le 2026-12-30**, à la demande de l'utilisateur. Résumé : `en_attente/equilibrage_des_sorts/A_LIRE.md`.

Écrit le 2026-12-29, à la demande de l'utilisateur, avant une pause. Les règles et les sorts déjà décidés sont dans `SORTS_NIVEAU_2.md` (section 0).

## 1. Où on en est

**Dans le jeu**
- Niveau 2 du feu, du froid, de la foudre, de l'arcane et du chaos, avec les dés de la colonne « Avant » plus bas.
- Souffle du chaos : ne coûte plus de PV (demande de l'utilisateur, 2026-12-29).

**Proposé, pas dans le jeu, en attente de sa réponse**
1. Les nouveaux dés de tous les sorts (section 3).
2. Les trois sorts d'ombre et le changement du Trait de l'ombre (section 4).

**À régler ensuite** : le Soin (section 5), puis peut-être les PV des ennemis ordinaires.

Rien n'est commité.

## 2. Le problème trouvé par l'utilisateur

« Les sorts de niveau 1 ne font pas beaucoup plus mal qu'un coup d'épée, et parfois moins que Frénésie. Il devrait aussi y avoir une différence plus marquée entre
les sorts de niveau 1 et 2. » Les mesures lui donnent raison.

Dégâts réels par utilisation, héros de départ, ennemis ordinaires (63 PV en moyenne), coups ratés et résistances compris :

| Attaque | Mana | Dégâts |
|---|---|---|
| Coup d'épée / Coup de marteau / Coup de lance | 0 | 8 / 9 / 8 |
| Frénésie / Fracasser / Balayage | 1 | 10 / 13 / 4 (par cible) |
| Sorts de niveau 1 | 2 | 11 à 14 |
| Tourment du feu, Rupture, Marque arcanique | 4 | 7, 9, 9 |
| Surtension, Armure de givre, Brise-glace sans cran | 4 | 10, 11, 11 |
| Fumée, Étreinte de glace, Cataclysme, Brasier | 4 | 12, 13, 15, 15 |
| Orage, Coup de tonnerre | 4 | 17, 17 à 19 |
| Surcharge | 3 à 6 | 20 |
| Déchirure | 4 et 8 PV | 22 à 23 |

La cause : les sorts étaient réglés les uns par rapport aux autres, jamais par rapport aux coups d'arme.

## 3. Nouveaux dés proposés

Dés moyens visés : Coup d'épée 9, Frénésie 12, **niveau 1 : 15 à 17**, **niveau 2 : 18 à 33** (le bas pour ceux qui ont de gros effets).
Effets et coûts en mana inchangés. Les mêmes valeurs, lisibles par le simulateur : `outils/equilibrage/paliers_proposes.json`.

| Niveau 1 | Avant (en jeu) | Proposé |
|---|---|---|
| Boule de feu | 8d2 | 11d2 |
| Givre | 8d2 | 11d2 (10d2 avant le 2026-12-30) |
| Éclair (arc 2d7 inchangé) | 4d5 | 5d5 (4d6 avant le 2026-12-30) |
| Trait arcanique | 7d2 + 1d4 | 11d2 (10d2 avant le 2026-12-30) |
| Souffle du chaos | 5d2 chaos + 5d2 feu | 6d2 chaos + 5d2 feu |
| Trait de l'ombre | 8d2 | 10d2 |

2026-12-30, l'utilisateur en jouant : « la foudre, la glace et l'arcane ne sont pas très forts au niveau 1 ». Mesuré : 11,0, 12,7 et 12,1 dégâts réels pour 2 mana,
contre 13,3 pour Fracasser à 1 mana. D'où les trois hausses ci-dessus, remesurées (N : 260 combats, E : 520, E rang 3 : 260) :

| Sort | N | E | E rang 3 |
|---|---|---|---|
| Givre 11d2 | 5,07 / 21,8 ; 100,0 % | 9,64 / 65,4 ; 54,4 % | 5,33 / 21,2 ; 99,6 % |
| Éclair 5d5 | 5,29 / 28,3 ; 99,6 % | 9,16 / 68,8 ; 53,1 % | 5,25 / 25,0 ; 99,2 % |
| Trait arcanique 11d2 | 5,15 / 28,3 ; 100,0 % | 9,85 / 70,5 ; 58,5 % | 5,21 / 24,5 ; 98,8 % |

**En tours de combat** (demande de l'utilisateur : c'est ce qui lui parle, à donner en premier). Soins compris ; élites : combats gagnés seulement (« gagnes_en » de
`combats.sh`), 520 combats par sort ; ordinaires : 260.

| | Ordinaires, en jeu | Ordinaires, proposé | Élites, en jeu | Élites, proposé |
|---|---|---|---|---|
| Arme à 0 mana et Soin | 9,3 | = | 15,8 | = |
| Arme à 1 mana et Soin | 9,1 | = | 9,7 | = |
| Boule de feu | 7,1 | 5,0 | 8,3 | 7,2 |
| Givre | 7,1 | 5,2 | 8,9 | 7,5 |
| Éclair | 6,6 | 5,3 | 7,9 | 7,0 |
| Trait arcanique | 6,5 | 5,2 | 8,3 | 8,2 |
| Souffle du chaos | 5,7 | 5,0 | 7,7 | 7,2 |
| Trait de l'ombre | 7,0 | 4,9 | 9,1 | 7,8 |

Les résultats de la section 7 pour les sorts de niveau 2 datent d'avant ces hausses.

| Niveau 2 | Avant (en jeu) | Proposé |
|---|---|---|
| Tourment du feu | 4d3 | 12d2 |
| Brasier | 11d2 | 20d2 |
| Fumée | 9d2 | 16d2 |
| Étreinte de glace | 10d2 | 16d2 |
| Brise-glace | 8d2, +4d2 par cran | 16d2, +6d2 par cran |
| Armure de givre | 8d2 | 14d2 |
| Orage, par éclair | 2d4 | 5d2 |
| Coup de tonnerre | 1d38 | 1d60 |
| Surtension | 8d2, décharge 2d6 | 16d2, décharge 2d8 |
| Rupture arcanique | 5d3 | 14d2 |
| Surcharge | 7d3, +2d3 par mana | 15d2, +4d2 par mana |
| Marque arcanique | 5d3, +2d4 par attaque | 12d2, +3d4 par attaque |
| Lame du chaos | +3d4 par attaque | +4d4 par attaque |
| Déchirure | 16d2 | 22d2 |
| Cataclysme | 1d4 chaos + 8 × 1d2 | 1d4 chaos + 8 × 2d2 |

Si cette proposition est refusée, il reste celle d'avant pour le Souffle seul : 5d2 chaos + 4d2 feu (5d2 + 5d2 est un peu au-dessus des autres sorts de niveau 1).

## 4. L'ombre proposée

Identité : vole la vie et maudit. Aucun sort ne fait perdre de tour.

| Sort | Mana | Dés (échelle actuelle) | Dés (nouvelle échelle) | Effet |
|---|---|---|---|---|
| Trait de l'ombre (niv. 1) | 2 | 8d2 | 10d2 | affaiblissement 25 %, vulnérabilité à l'ombre 10 % (la réduction de force 45 % disparaît) |
| Drain de vie | 4 | 11d2 | 18d2 | rend 40 % des dégâts en PV, vulnérabilité à l'ombre 25 % |
| Malédiction | 4 | 4d2, puis 2d2 par tour, 4 tours | 10d2, puis 3d2 par tour, 4 tours | affaiblissement 100 % |
| Sentence | 4 | 6d2 | 14d2 | après 3 tours, la cible subit encore un tiers des dégâts reçus depuis le lancer ; vulnérabilité à l'ombre 25 % |

Avec l'échelle actuelle, Sentence est la plus forte des trois bien équipé : baisser le tiers à un quart si elle paraît trop forte.
Une altération « malédiction » (soins reçus −50 %) existe déjà : le sort Malédiction devra avoir une altération d'un autre nom.

## 5. Le Soin

Soin : 20d2 (30 en moyenne) pour 2 mana. Un héros qui ne donne que des coups d'arme sans mana et garde tout pour Soin gagne **81 %** de ses combats contre les
élites, en 17 tours ; aucun sort n'en gagne autant, même avec les nouveaux dés. Avec Frénésie ou l'équivalent (1 mana), il n'en gagne plus que 49 %.
Un sort d'attaque prend donc du mana qui servirait mieux à se soigner. L'utilisateur est prévenu ; rien n'est décidé.

## 6. Comment les mesures sont faites

Des combats entiers sont joués avec les vraies règles du jeu, un héros contre un ennemi, contre les 26 sortes d'ennemis.
- **Héros** : niveau 1, 70 PV, 10 mana. Il se soigne sous 45 % de ses PV, garde toujours 2 mana pour un Soin, lance le sort de niveau 2 quand il est utile, sinon
  celui de niveau 1, sinon frappe avec son arme.
- **N** : ennemis ordinaires, sans équipement. **E** : élites, sans équipement. **E rang 3** : élites, équipement magique ou élémentaire de rang 3 tiré par le jeu,
  arme enchantée (1d6) dans l'élément du sort.
- **Colonnes** : `n` combats, `vict` victoires, `tours` durée, `recus` PV perdus pendant le combat, soins non déduits (d'où plus de 70 parfois),
  `niv2` sorts de niveau 2 lancés par combat.

**Précision** (19 fois sur 20), pour les victoires contre les élites : ±3 points sur 1 040 combats, ±4 sur 520, ±6 sur 260.
Un écart plus petit ne veut rien dire.

**Limites**
- Un seul ennemi, un héros de niveau 1 et une façon de jouer fixe : un vrai joueur fait mieux avec les sorts à préparer.
- Les sorts d'ombre sont imités par le simulateur (altérations provisoires) : à remesurer une fois dans le jeu.
- Avec la nouvelle échelle, l'arme des stratégies « arme » est celle de départ ; leurs résultats ne dépendent pas des dés des sorts.

## 7. Résultats

### Échelle actuelle

Tours / PV perdus ; victoires. N : 520 combats, E : 1 040, E rang 3 : 520 (2 080 par sort).

| Sort | N | E | E rang 3 |
|---|---|---|---|
| Brasier | 6,29 / 35,3 ; 98,1 % | 9,53 / 71,5 ; 48,5 % | 7,14 / 32,6 ; 94,8 % |
| Souffle du chaos (niv. 1) | 5,78 / 32,1 ; 99,6 % | 9,64 / 70,9 ; 52,2 % | 5,74 / 26,7 ; 97,9 % |
| Souffle du chaos à 5d2 + 4d2 | 6,38 / 36,2 ; 99,0 % | 9,86 / 72,7 ; 50,9 % | 6,01 / 28,0 ; 98,8 % |
| Trait de l'ombre proposé (niv. 1) | 6,72 / 36,0 ; 99,0 % | 10,48 / 74,0 ; 51,6 % | 5,88 / 24,3 ; 97,9 % |
| Drain de vie | 6,55 / 34,4 ; 98,5 % | 10,20 / 71,6 ; 50,7 % | 7,02 / 28,3 ; 94,6 % |
| Malédiction | 6,55 / 34,3 ; 98,7 % | 10,34 / 71,1 ; 52,2 % | 6,47 / 26,4 ; 96,3 % |
| Sentence | 6,10 / 34,5 ; 98,5 % | 10,03 / 72,1 ; 51,6 % | 5,53 / 24,8 ; 98,1 % |

Sorts de niveau 1 seuls (N : 260 combats, E : 520, E rang 3 : 208) :

| Sort | N | E | E rang 3 |
|---|---|---|---|
| Boule de feu | 7,0 / 40 ; 99 % | 10,2 / 75 ; 49 % | 6,4 / 33 ; 95 % |
| Givre | 7,2 / 34 ; 100 % | 10,9 / 71 ; 51 % | 6,5 / 26 ; 99 % |
| Éclair | 6,5 / 38 ; 99 % | 10,0 / 74 ; 49 % | 6,0 / 30 ; 98 % |
| Trait arcanique | 6,4 / 36 ; 100 % | 10,2 / 75 ; 51 % | 6,0 / 29 ; 99 % |
| Trait de l'ombre | 6,9 / 37 ; 99 % | 10,7 / 74 ; 52 % | 6,1 / 28 ; 98 % |

Sorts de niveau 2 déjà en jeu, mesurés plus tôt le même jour (mêmes nombres de combats que le premier tableau) :

| Sort | N : tours / PV perdus | E : victoires | E rang 3 : victoires / PV perdus |
|---|---|---|---|
| Tourment du feu | 6,0 / 33,5 | 50 % | 98 % / 25 |
| Brasier | 6,2 / 35 | 49 % | 92 % / 35 |
| Fumée | 6,8 / 32 | 51 % | 95 % / 29 |
| Étreinte de glace | 6,7 / 32 | 51 % | 98 % / 24 |
| Brise-glace | 6,3 / 34 | 49 % | 98 % / 29 |
| Armure de givre | 7,35 / 29 | 54 % | 98 % / 21 |
| Orage | 5,9 / 33 | 50 % | 96 % / 30 |
| Coup de tonnerre | 6,2 / 34 | 50 % | 93 % / 33 |
| Surtension | 6,3 / 36 | 50 % | 97 % / 31 |
| Rupture arcanique | 7,0 / 36 | 59 % | 96 % / 27 |
| Surcharge | 6,1 / 34 | 50 % | 89 % / 36 |
| Marque arcanique | 6,5 / 37 | 63 % | 96 % / 43 |
| Lame du chaos | 6,3 / 34 | 63 % | 94 % / 53 |
| Déchirure | 4,4 / 37 | 47 % | 96 % / 46 |
| Cataclysme | 6,5 / 37 | 48 % | 93 % / 34 |

### Nouvelle échelle proposée

N : 260 combats, E : 520, E rang 3 : 260 (1 040 par sort).

| Sort | N | E | E rang 3 |
|---|---|---|---|
| Coups d'arme (0 mana) et Soin | 9,52 / 55,3 ; 99,6 % | 16,61 / 119,4 ; 80,6 % | 15,99 / 77,8 ; 97,3 % |
| Coups d'arme (1 mana) et Soin | 9,13 / 51,6 ; 89,2 % | 11,78 / 80,7 ; 48,8 % | 12,37 / 62,9 ; 89,2 % |
| Boule de feu (niv. 1) | 5,06 / 26,6 ; 100,0 % | 9,37 / 68,5 ; 53,8 % | 5,30 / 25,3 ; 98,8 % |
| Givre (niv. 1) | 5,72 / 25,7 ; 100,0 % | 10,12 / 67,0 ; 54,0 % | 5,82 / 22,1 ; 98,8 % |
| Éclair (niv. 1) | 5,62 / 31,6 ; 99,6 % | 9,56 / 71,7 ; 52,1 % | 5,50 / 24,4 ; 99,2 % |
| Trait arcanique (niv. 1) | 5,57 / 30,7 ; 99,6 % | 9,64 / 71,2 ; 52,3 % | 5,56 / 25,2 ; 99,6 % |
| Souffle du chaos (niv. 1) | 5,11 / 27,9 ; 99,6 % | 9,29 / 69,1 ; 53,1 % | 5,53 / 25,1 ; 99,2 % |
| Trait de l'ombre proposé (niv. 1) | 4,93 / 24,2 ; 100,0 % | 9,48 / 67,4 ; 57,5 % | 5,12 / 20,5 ; 98,5 % |
| Tourment du feu | 4,02 / 20,9 ; 99,2 % | 8,46 / 63,1 ; 58,5 % | 4,26 / 19,2 ; 98,1 % |
| Brasier | 3,27 / 14,0 ; 100,0 % | 8,34 / 60,7 ; 56,9 % | 4,90 / 20,8 ; 99,2 % |
| Fumée | 4,41 / 17,3 ; 99,6 % | 9,45 / 61,3 ; 59,8 % | 5,82 / 22,4 ; 97,3 % |
| Étreinte de glace | 4,82 / 19,1 ; 100,0 % | 9,50 / 62,9 ; 57,1 % | 4,97 / 17,3 ; 98,8 % |
| Brise-glace | 4,56 / 21,3 ; 100,0 % | 9,19 / 64,5 ; 59,6 % | 5,04 / 21,2 ; 98,5 % |
| Armure de givre | 5,52 / 15,5 ; 100,0 % | 10,24 / 59,3 ; 59,8 % | 5,94 / 15,1 ; 98,8 % |
| Orage | 3,93 / 19,7 ; 99,6 % | 8,67 / 62,9 ; 56,3 % | 5,12 / 22,8 ; 97,7 % |
| Coup de tonnerre | 4,21 / 21,1 ; 97,7 % | 8,49 / 63,3 ; 56,7 % | 5,08 / 22,6 ; 96,9 % |
| Surtension | 4,30 / 21,9 ; 100,0 % | 8,77 / 63,7 ; 58,7 % | 5,37 / 25,3 ; 98,5 % |
| Rupture arcanique | 4,76 / 22,4 ; 100,0 % | 9,35 / 61,4 ; 65,6 % | 4,89 / 19,8 ; 97,3 % |
| Surcharge | 4,22 / 20,3 ; 99,6 % | 8,52 / 64,0 ; 53,5 % | 5,30 / 24,8 ; 94,2 % |
| Marque arcanique | 4,92 / 25,5 ; 100,0 % | 9,70 / 68,5 ; 71,5 % | 7,10 / 35,2 ; 98,1 % |
| Lame du chaos | 5,60 / 29,6 ; 99,2 % | 10,69 / 74,1 ; 69,6 % | 10,35 / 49,3 ; 95,4 % |
| Déchirure | 3,05 / 28,9 ; 100,0 % | 7,21 / 69,6 ; 52,5 % | 4,04 / 36,2 ; 98,5 % |
| Cataclysme | 3,57 / 17,2 ; 100,0 % | 8,56 / 62,1 ; 56,5 % | 4,58 / 20,1 ; 96,9 % |
| Drain de vie | 3,98 / 16,5 ; 100,0 % | 9,10 / 62,4 ; 61,5 % | 4,81 / 18,2 ; 97,7 % |
| Malédiction | 3,93 / 16,5 ; 100,0 % | 8,86 / 60,0 ; 62,3 % | 4,60 / 18,5 ; 98,1 % |
| Sentence | 4,13 / 20,9 ; 100,0 % | 8,52 / 61,8 ; 62,3 % | 4,16 / 17,3 ; 98,8 % |

Moyennes : niveau 1, 5,3 tours, 28 PV perdus, 54 % d'élites ; niveau 2, 4,3 tours, 20 PV perdus, 60 % d'élites (avant : environ 6,5 tours, 36 PV et 51 %, puis
6,2 tours, 35 PV et 52 %).

À surveiller si elle est acceptée :
- les combats ordinaires deviennent plus faciles ; si c'est trop, monter un peu les PV des ennemis plutôt que rebaisser les sorts ;
- au-dessus des autres contre les élites : Marque arcanique, Lame du chaos et Rupture (déjà le cas avant) ;
- en dessous : Déchirure et Surcharge (52,5 et 53,5 %), pas mieux qu'un sort de niveau 1, même si Déchirure finit les combats bien plus vite ;
- contre les élites au rang 3, Lame du chaos reste la plus lente et celle qui coûte le plus de PV.

### Réglages essayés et écartés

- Première échelle (156 combats contre les élites) : niveau 1 à 11d2-12d2, Éclair 5d5, Tourment 10d3, Orage 2d7, Rupture et Marque 9d3, Surcharge 11d3, Déchirure 24d2.
  Le niveau 1 montait trop près du niveau 2 (53 à 59 % contre 53 à 74 %).
- Trait de l'ombre avec réduction de force 45 % et affaiblissement 26 %, ou affaiblissement 40 % : aucun écart mesurable, donc la version la plus simple.
- Drain de vie 9d2 ou 10d2 à 50 % : trop lent bien équipé (7,8 et 7,4 tours).
- Malédiction 5d2 puis 2d4, ou 6d2 puis 3d2 : trop forte (55 à 56 % des élites, 26 à 28 PV perdus en N).
- Sentence 8d2 à 50 %, 9d2 à 33 % : trop forte (5,3 et 5,6 tours en N).
- Souffle du chaos 4d2 + 4d2 : trop faible (7,1 tours, 41 PV perdus).

## 8. Refaire les mesures et les tests

Dans Git Bash, depuis le dossier `godot`. Rien n'est écrit dans le jeu, et les sauvegardes utilisées sont à part des vraies parties.

- Combats : `bash outils/equilibrage/combats.sh E 20 "brasier,k_dech"` (E ou N ; 20 × 26 combats ; ajouter `3` pour l'équipement de rang 3).
- Avec les dés proposés : `NV=outils/equilibrage/paliers_proposes.json bash outils/equilibrage/combats.sh E 20 "brasier"`.
- Dégâts par coup : `bash outils/equilibrage/degats_par_coup.sh`, ou suivi de `emplacement_1` pour y ajouter le héros de cette partie (lue sur une copie).
- Série de tests : `bash outils/equilibrage/tous_les_tests.sh`. Les 4 tests des éditeurs écrivent dans `donnees/` : à lancer sur une copie du projet.

Résultats bruts : `outils/equilibrage/mesures/`. Noms des stratégies :

| Nom | Sort |
|---|---|
| `arme`, `arme2` | coups d'arme à 0 mana et Soin ; coups d'arme à 1 mana et Soin |
| `n1_Boule_de_feu`, `n1_Givre`, `n1_Eclair`, `n1_Trait_arcanique`, `n1_Souffle_du_chaos`, `n1_Murmure_des_ombres` | niveau 1 seul |
| `tourment`, `brasier`, `fumee` | feu |
| `etreinte15`, `brise12+6`, `armure10` | Étreinte, Brise-glace, Armure de givre (les nombres viennent d'anciens essais, les valeurs du jeu sont utilisées) |
| `v_orage`, `v_tonnerre`, `v_surtension` | foudre |
| `w_rupture`, `w_surcharge`, `w_marque` | arcane |
| `k_lame`, `k_dech`, `k_tous` | Lame du chaos, Déchirure, Cataclysme |
| `s1_5d2_4d2` | Souffle du chaos avec d'autres dés (chaos, feu) |
| `o1_25_10_0_10d2` | Trait de l'ombre : affaiblissement, vulnérabilité, réduction de force (en %), dés |
| `o_drain_18d2_40` | Drain de vie : dés, % rendu |
| `o_maud_10d2_3d2_4_100` | Malédiction : dés, dés par tour, tours, affaiblissement (%) |
| `o_sent_14d2_33_3` | Sentence : dés, % des dégâts reçus, tours |

## 9. État des tests

Le 2026-12-29, après le retrait de la perte de PV du Souffle : les 55 lancements de `tous_les_tests.sh` finissent sans échec (environ 5 minutes), et les 4 tests
des éditeurs, lancés sur une copie, aussi. `donnees/` n'est pas modifié par la série.
- `test_enchantement` affiche toujours 6 erreurs de script, sans échec.
- `test_magie_ecran` a planté une fois en fermant Godot, après avoir réussi. Relancé 12 fois : aucun plantage. Cause inconnue.
- Les nouveaux dés et les sorts d'ombre n'ont été essayés que dans le simulateur : aucun test du jeu ne les couvre encore.

## 10. Pour reprendre

1. Réponse de l'utilisateur sur les nouveaux dés et sur l'ombre.
2. Dés : `Formules.DES_COMPETENCES` ; arc, crans et Surcharge dans la fiche de la compétence (`donnees/competences.json`) ; décharge, marque et lame dans `briques_alterations.gd`.
   Des tests et les tableaux de `SORTS_NIVEAU_2.md` vérifient ou citent les anciennes valeurs : à mettre à jour ensemble.
3. Ombre : fiches dans `competences.json` et `valeurs_competences.json`, `Sorts.NIVEAU_2["Murmure_des_ombres"]`, `Equilibrage.COMPETENCES_DU_JOUEUR`, altérations de Malédiction et Sentence, `tests/test_ombre.gd`.
   Le Trait de l'ombre est aussi dans `donnees/competences_editees.json` (réglages de l'utilisateur) : lui demander avant d'y toucher.
4. Remesurer dans le vrai jeu, puis parler du Soin.
