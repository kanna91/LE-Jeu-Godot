# Équilibrage des sorts — mis de côté le 2026-12-30

**En pause à la demande de l'utilisateur** : il veut plus de temps pour décider. Ne rien changer aux sorts avant qu'il en reparle.
Rien de ce qui suit n'est dans le jeu.

## La question à trancher

Combien de tours doit durer un combat ? Avec les dés proposés : environ 5 tours avec un sort de niveau 1, un peu plus de 4 avec un niveau 2.
Trop court ? Donner le nombre de tours voulu, les dés se calculent à partir de là.

## Combien de tours dure un combat

Héros de niveau 1, 70 PV, 10 de mana, sans équipement, contre un seul ennemi. Tours de soin comptés. Élites : combats gagnés seulement.

| Il utilise surtout… | Ordinaire, aujourd'hui | Ordinaire, nouveaux dés | Élite, aujourd'hui | Élite, nouveaux dés |
|---|---|---|---|---|
| Arme sans mana | 9,3 | = | 15,8 | = |
| Arme à 1 mana | 9,1 | = | 9,7 | = |
| Boule de feu | 7,1 | 5,0 | 8,3 | 7,2 |
| Givre | 7,1 | 5,2 | 8,9 | 7,5 |
| Éclair | 6,6 | 5,3 | 7,9 | 7,0 |
| Trait arcanique | 6,5 | 5,2 | 8,3 | 8,2 |
| Souffle du chaos | 5,7 | 5,0 | 7,7 | 7,2 |
| Trait de l'ombre | 7,0 | 4,9 | 9,1 | 7,8 |

Sorts de niveau 2, ennemis ordinaires, en moyenne : 6,2 tours aujourd'hui, 4,3 avec les nouveaux dés.

## Les dés proposés au niveau 1

| Sort | Aujourd'hui | Proposé |
|---|---|---|
| Boule de feu | 8d2 | 11d2 |
| Givre | 8d2 | 11d2 |
| Éclair | 4d5 | 5d5 |
| Trait arcanique | 7d2 + 1d4 | 11d2 |
| Souffle du chaos | 5d2 chaos + 5d2 feu | 6d2 chaos + 5d2 feu |
| Trait de l'ombre | 8d2 | 10d2 |

Remarque de l'utilisateur : foudre, glace et arcane ne sont pas très forts au niveau 1. Mesuré : ils font moins mal que Fracasser (13,3 dégâts, 1 mana).

## Dans l'ordre, quand on reprendra

1. La durée de combat voulue, puis les dés du niveau 1.
2. Juste après, ceux du niveau 2 : certains feraient sinon moins mal que le niveau 1.
3. Les trois sorts d'ombre de niveau 2 : Drain de vie, Malédiction, Sentence.
4. Le Soin, trop fort : 81 % de victoires contre les élites avec l'arme et Soin seulement.
5. Peut-être un peu plus de PV aux ennemis ordinaires, si les combats deviennent trop faciles.

## Où est le détail

- `EQUILIBRAGE.md` (dossier `godot`) : dés du niveau 2, fiches de l'ombre, toutes les mesures, comment les refaire.
- `des_proposes.json` (ici) : copie des dés proposés, lisible par le simulateur.
- `outils/equilibrage` : le simulateur. Il se lance de là, il ne faut pas le déplacer.
