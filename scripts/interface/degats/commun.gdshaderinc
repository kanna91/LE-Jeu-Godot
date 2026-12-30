// Animations de dégâts (2026-12-28) : ce que partagent les effets de ce dossier. Chaque effet est posé deux fois par
// EffetsDessin.placer_effets : derrière la cible (plan 0) et devant elle (plan 1), pour qu'il l'entoure au lieu de la recouvrir.
// Repère : (0, 0) au milieu de la cible, 1 = la moitié de sa hauteur, sol à y = SOL. Alpha prémultiplié : « noir » cache ce qui
// est dessous, « lueur » ajoute de la lumière.
uniform sampler2D fumee : repeat_enable, filter_linear;  // 4 nuages raccordables (outils/generer_pierres.py)
uniform float t = 0.0;                                   // secondes depuis le coup
uniform float graine = 0.0;
uniform float force = 1.0;                               // coup critique : 1.3
uniform float sens = 1.0;                                // 1 ou -1
uniform float angle = 0.0;
uniform int plan = 0;
uniform vec4 cadre = vec4(-2.0, -2.0, 2.0, 2.0);         // coins du rectangle, dans le repère
uniform vec4 teinte = vec4(1.0);

const float SOL = 0.90;
const float TOUR = 6.2831853;

float sm(float a, float b, float x) { return smoothstep(a, b, x); }
float gauss(float d, float l) { return exp(-(d * d) / (l * l)); }
float h1(float x) { return fract(sin(x * 12.9898 + graine * 0.317) * 43758.5453); }
vec2 decale() { return vec2(graine * 0.137, graine * 0.071); }

// Bruit brisé à une dimension : des coudes francs (éclairs, fissures)
float brise(float x, float g) {
	float i = floor(x);
	return mix(h1(i + g), h1(i + 1.0 + g), x - i) * 2.0 - 1.0;
}

// Anneau couché autour de la cible : (angle, distance au trait, profondeur ; > 0 : devant)
vec3 anneau(vec2 p, vec2 c, vec2 r) {
	vec2 q = (p - c) / r;
	float l = max(length(q), 1e-4);
	return vec3(atan(q.y, q.x), (l - 1.0) * l / max(length(q / r), 1e-4), q.y);
}

// Part visible dans ce plan, selon la profondeur
float cote(float z) { return plan == 1 ? sm(-0.02, 0.10, z) : 1.0 - sm(-0.02, 0.10, z); }

// Fondu contre les bords du rectangle (le haut : seulement si ``haut``)
float lisiere(vec2 p, float marge, bool haut) {
	float b = sm(0.0, marge, p.x - cadre.x) * sm(0.0, marge, cadre.z - p.x) * sm(0.0, marge * 0.5, cadre.w - p.y);
	return haut ? b * sm(0.0, marge, p.y - cadre.y) : b;
}
