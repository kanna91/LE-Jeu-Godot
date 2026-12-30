# Demande pour Grok : le héros se faufile

> **2026-12-30 : la marche est faite et branchée** (8 directions, `outils/importer_marche_furtive.py`). Il ne reste que `surpris`, si l'utilisateur le veut.

But : quand le héros est caché, il quitte la salle en passant dans le dos de l'ennemi. Aujourd'hui il marche debout, comme en promenade. Il faut le
voir **accroupi, prudent, prêt à s'enfuir**.

## Le personnage

Images de référence, à respecter exactement (mêmes habits, mêmes proportions) : `C:\ia image\personnage pour donjon\idle_up.png` (dos),
`idle_up_right.png` (dos, trois quarts droite), `idle_right.png` (profil droit), `idle_down.png` (face).

## À faire, par ordre d'importance

| Dossier | Vue | Mouvement |
|---|---|---|
| `dos_trois_quarts` | dos, tourné vers la droite | marche discrète, en boucle |
| `profil` | profil droit | marche discrète, en boucle |
| `dos` | de dos | marche discrète, en boucle |
| `face` | de face | marche discrète, en boucle |
| `surpris` | profil droit | une seule fois : il se fige en pleine foulée, tourne la tête, puis recule d'un pas, une main levée |

La gauche n'est pas à faire : le jeu retourne l'image.

## Message à donner à Grok (changer la vue à chaque fois)

> Anime ce personnage encapuchonné, sans changer ses habits ni ses proportions, vu **de profil, tourné vers la droite**. Il marche sur la pointe des
> pieds, très lentement et sans bruit : genoux pliés, dos courbé, tête rentrée dans la capuche, une main tendue devant lui pour garder l'équilibre,
> l'autre serre sa robe pour qu'elle ne frotte pas le sol. À chaque pas, il pose d'abord la pointe du pied, attend un court instant, puis transfère son poids.
> Il marche **sur place**, au centre de l'image, caméra fixe. Boucle parfaite : la dernière image rejoint la première. Fond uni, sans ombre au sol,
> lumière neutre, aucun effet.

Pour `surpris` :

> Le même personnage, même vue, part de la pose accroupie. Il se fige d'un coup, tourne vivement la tête vers la gauche, derrière lui, puis recule d'un pas en levant une main pour se
> protéger. Caméra fixe, fond uni, une seule fois, environ une seconde et demie.

## Format des images

- `C:\ia image\personnage pour donjon\marche discrete\<dossier>\frame_000.png`, `frame_001.png`…
- PNG à fond transparent, **896 × 896**, 24 images par seconde, deux pas complets par boucle (environ 48 images).
- Même taille de personnage dans toutes les vues : debout, il ferait 856 pixels de haut ; accroupi, il est donc plus petit. Pieds à 12 pixels du bas.

## Plus tard, si le résultat plaît

- Le loup, le lancier, le défenseur et les squelettes n'ont pas de marche : dans cette scène, ils ne montrent jamais leur dos. Mêmes vues que les
  autres gobelins (`dos`, `face`, `profil`, `trois_quarts`).
