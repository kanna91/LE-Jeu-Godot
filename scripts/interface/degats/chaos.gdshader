shader_type canvas_item;
render_mode blend_premul_alpha;
#include "res://scripts/interface/degats/commun.gdshaderinc"
// Chaos : une déchirure s'ouvre dans l'air derrière la cible et aspire tout en tourbillon ; des éclats de réalité tournent autour d'elle ;
// la déchirure se referme d'un coup.
const float FERME = 0.62;

void fragment() {
	vec2 p = mix(cadre.xy, cadre.zw, UV);
	vec2 g = decale();
	float apres = max(t - FERME, 0.0);
	float ouvert = sm(0.0, 0.16, t) * (1.0 - sm(FERME - 0.05, FERME + 0.06, t));
	vec3 rouge = vec3(0.95, 0.09, 0.22);
	vec3 rose = vec3(1.0, 0.25, 0.75);
	vec3 vert = vec3(0.40, 1.0, 0.25);
	float noir = 0.0;
	vec3 lueur = vec3(0.0);
	if (plan == 0) {
		// Tourbillon
		float r = length(p * vec2(1.0, 0.82));
		float a = atan(p.y * 0.82, p.x);
		float spire = a + 2.6 * log(r + 0.12) * sens + t * 6.5 * sens;
		vec2 po = vec2(cos(spire), sin(spire)) * 0.22 + vec2(r * 0.35 + t * 0.5);
		float n = texture(fumee, po + g).r * 0.6 + texture(fumee, po * 2.1 - g).b * 0.4;
		float disque = (1.0 - sm(0.75, 1.75 * ouvert + 0.02, r)) * ouvert;
		float bras = sm(0.42, 0.78, n) * disque;
		noir = disque * sm(0.15, 0.55, n + 0.15) * 0.85;
		lueur += mix(rouge * 0.55, rose, sm(0.72, 0.95, n)) * bras * 0.75;
		// Déchirure : une faille verticale aux bords brisés, noire au-dedans
		float y = p.y + 0.12;
		float l = 0.46 * ouvert * (1.0 - pow(abs(y) / 1.45, 2.0)) * force;
		float bordx = p.x + brise(y * 2.6, 3.0) * 0.17 + brise(y * 7.0, floor(t * 9.0)) * 0.055 + (n - 0.5) * 0.24 + brise(y * 21.0, floor(t * 16.0) + 40.0) * 0.022;
		float d = abs(bordx) - l;
		float dans = (1.0 - sm(-0.02, 0.01, d)) * step(0.0, l);
		noir = max(noir, dans);
		lueur *= 1.0 - dans;
		float etoile = sm(0.80, 0.98, texture(fumee, p * 1.3 + g + vec2(t * 0.3)).b);
		lueur += (rouge * 0.35 * sm(0.45, 0.9, n) + vert * etoile * 0.35) * dans;
		float b = step(0.0, l + 0.05) * ouvert;
		lueur += (vec3(1.0, 0.62, 0.70) * gauss(d, 0.011) * (0.25 + n) + rouge * gauss(d, 0.05) * (0.25 + 0.9 * n) + rouge * exp(-max(d, 0.0) / 0.16) * 0.28) * b;
		lueur += vert * gauss(d - 0.045, 0.016) * 0.55 * b * step(0.5, h1(floor(y * 7.0) + floor(t * 20.0)));
		// Fermeture
		float fl = step(FERME, t) * exp(-apres * 9.0);
		lueur += (vec3(1.0, 0.8, 0.9) * gauss(p.x, 0.02 + 0.03 * fl) * (1.0 - sm(0.7, 1.7, abs(p.y))) + rose * exp(-dot(p, p) * 1.2) * 0.9) * fl * force;
	}
	// Éclats de réalité en orbite
	for (int i = 0; i < 12; i++) {
		float k = float(i);
		float a0 = h1(k + 1.0);
		float a1 = h1(k + 5.0);
		float a = k * TOUR / 12.0 + sens * (t * (4.0 + 2.0 * a0) + 3.0 * sm(0.3, FERME, t));
		float r = (1.25 + 0.35 * a1) * (1.0 - 0.55 * sm(0.15, FERME, t)) + 3.4 * apres;
		float z = sin(a);
		if ((plan == 1) != (z > 0.0)) { continue; }
		vec2 c = vec2(cos(a) * r, (a0 - 0.55) * 1.5 + z * 0.26 * r);
		float ro = t * (5.0 + 6.0 * a1) + k;
		vec2 q = p - c;
		q = vec2(q.x * cos(ro) - q.y * sin(ro), q.x * sin(ro) + q.y * cos(ro));
		float taille = (0.055 + 0.065 * a1) * (0.85 + 0.35 * z) * sm(0.0, 0.12, t) * (1.0 - sm(FERME + 0.1, 1.15, t));
		float d = max(abs(q.x) * 1.9 + q.y * 0.55, -q.y * 1.0 + abs(q.x) * 0.4) - taille;
		float al = 1.0 - sm(-0.006, 0.004, d);
		vec3 couleur = i % 4 == 0 ? vert : (i % 3 == 0 ? rose : rouge);
		noir = mix(noir, 1.0, al);
		lueur = mix(lueur, couleur * (0.12 + 0.55 * sm(-0.6, 0.6, q.x / max(taille, 0.001))), al);
		lueur += (couleur * gauss(d, 0.010) + couleur * gauss(max(d, 0.0), 0.05) * 0.30) * step(0.01, taille);
	}
	float bord = lisiere(p, 0.3, true);
	noir = clamp(noir, 0.0, 1.0) * bord;
	COLOR = vec4(vec3(0.045, 0.0, 0.02) * noir + lueur * bord, noir);
}
