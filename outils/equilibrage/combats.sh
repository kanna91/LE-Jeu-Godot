#!/bin/bash
# bash outils/equilibrage/combats.sh N|E combats "strategies" [rang 0-3] [physique]
# N : ennemis normaux, E : élites. Combats × 26 ennemis par stratégie. NV=fichier.json pour essayer d'autres dés.
. "$(dirname "$0")/commun.sh"
[ -n "$NV" ] && export NV="$(cygpath -m "$(realpath "$NV")")"
E1=0; [ "$1" = E ] && E1=1
for k in 0 1 2 3 4 5; do timeout 580 "$G" --headless --path "$PROJET" -s "$PROJET/outils/equilibrage/simulateur.gd" -- $k 6 $2 70 $E1 "$3" ${4:-0} $5 > "$BAC/$1_$k.txt" 2>&1 & done; wait
grep -ah "SCRIPT ERROR\|Parse" "$BAC"/$1_*.txt | sort | uniq -c | head
echo "--- $1 rang ${4:-0} $5"; python "$ICI/agreger.py" "$BAC" | grep "n="
