#!/bin/bash
# bash outils/equilibrage/degats_par_coup.sh [emplacement_1] : dégâts réels par utilisation, héros de départ et copie de la partie indiquée
. "$(dirname "$0")/commun.sh"
if [ -n "$1" ]; then cp "$VRAI/$1.sav" "$BAC/Godot/app_userdata/LE Jeu Ultime/sauvegardes/copie.sav" || exit 1; C=copie; fi
timeout 280 "$G" --headless --path "$PROJET" -s "$PROJET/outils/equilibrage/degats_par_coup.gd" -- $C 2>&1 | grep -a "^H;\|^E;\|;mana\|SCRIPT ERROR"
