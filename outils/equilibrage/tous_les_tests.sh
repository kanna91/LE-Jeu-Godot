#!/bin/bash
# bash outils/equilibrage/tous_les_tests.sh : lance les tests de liste_tests.txt, 5 à la fois, et montre ceux qui ne passent pas.
# ff : temps accéléré, nf : temps normal. Les 4 tests des éditeurs (briques_alterations, editeur_sorts, editeur_ennemis, degats_editeur)
# n'y sont pas : ils écrivent dans donnees/, il faut les lancer sur une copie du projet.
. "$(dirname "$0")/commun.sh"
export G PROJET BAC
un() {
	f=""; [ "$1" = ff ] && f="--fixed-fps 60"; t=$2; shift 2; o="$BAC/$t$(echo "$*" | tr ' ' '_').txt"
	timeout 290 "$G" --headless $f --path "$PROJET" -s tests/$t.gd -- "$@" > "$o" 2>&1; c=$?
	echo "$t $* code=$c script=$(grep -ac 'SCRIPT ERROR' "$o") echecs=$(grep -ac 'ÉCHEC' "$o") | $(grep -aE 'BILAN|OK|échec|Terminé' "$o" | tail -1 | cut -c1-150)"
}
export -f un
md5sum "$PROJET"/donnees/*.json > "$BAC/avant.md5"
tr -d '\r' < "$ICI/liste_tests.txt" | xargs -P5 -L1 bash -c 'un "$@"' _ > "$BAC/bilan.txt" 2>&1
echo "$(grep -ac 'code=0 script=0 echecs=0' "$BAC/bilan.txt") sur $(grep -c . "$ICI/liste_tests.txt") sans erreur ; les autres :"
grep -av 'code=0 script=0 echecs=0' "$BAC/bilan.txt"
md5sum -c "$BAC/avant.md5" 2>/dev/null | grep -v ': OK' | sed 's/^/donnees changé : /'
echo "(test_enchantement montre toujours 6 erreurs de script sans conséquence)"
