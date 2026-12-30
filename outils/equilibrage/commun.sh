# Commun aux deux mesures : Godot, et un dossier de sauvegardes à part pour ne jamais toucher aux vraies parties.
ICI="$(cd "$(dirname "$0")" && pwd)"; PROJET="$(cd "$ICI/../.." && pwd -W 2>/dev/null || (cd "$ICI/../.." && pwd))"
G="${GODOT:-/c/jeux/Godot/Godot_v4.7.2-stable_win64_console.exe}"
[ -x "$G" ] || { echo "Godot introuvable : $G (indiquer son chemin dans GODOT)"; exit 1; }
VRAI="$APPDATA/Godot/app_userdata/LE Jeu Ultime/sauvegardes"
TMPE="$(mktemp -d)"; trap 'rm -rf "$TMPE"' EXIT
BAC="$(cygpath -m "$TMPE")"; mkdir -p "$BAC/Godot/app_userdata/LE Jeu Ultime/sauvegardes"
export APPDATA="$BAC" PYTHONIOENCODING=utf8
