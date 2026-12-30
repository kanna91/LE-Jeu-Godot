shader_type canvas_item;
render_mode blend_premul_alpha;
#include "res://scripts/interface/degats/commun.gdshaderinc"
// Arcane : un cercle magique s'inscrit sur le sol sous la cible ; deux anneaux de runes tournent autour d'elle, passant derrière puis
// devant ; ils se referment et éclatent.
const float SCEAU = 0.60;

float trait_(vec2 q, vec2 a, vec2 b) {
	vec2 ab = b - a;
	return length(q - a - ab * clamp(dot(q - a, ab) / dot(ab, ab), 0.0, 1.0));
}

// Rune au hasard dans une case (-1 à 1) : distance aux traits
float rune(vec2 q, float g) {
	float d = trait_(q, vec2(0.0, -0.8), vec2(0.0, 0.8));
	if (h1(g + 1.0) > 0.35) { d = min(d, trait_(q, vec2(0.0, -0.8), vec2(0.55, -0.25))); }
	if (h1(g + 2.0) > 0.45) { d = min(d, trait_(q, vec2(0.0, 0.0), vec2(-0.55, -0.5))); }
	if (h1(g + 3.0) > 0.40) { d = min(d, trait_(q, vec2(0.0, 0.1), vec2(0.55, 0.65))); }
	if (h1(g + 4.0) > 0.55) { d = min(d, trait_(q, vec2(-0.5, 0.8), vec2(0.5, 0.8))); }
	if (h1(g + 5.0) > 0.60) { d = min(d, abs(length(q - vec2(0.0, -0.25)) - 0.38)); }
	return d;
}

void fragment() {
	vec2 p = mix(cadre.xy, cadre.zw, UV);
	vec3 violet = vec3(0.62, 0.30, 1.0);
	vec3 clair = vec3(0.92, 0.78, 1.0);
	float apres = max(t - SCEAU, 0.0);
	float pose = sm(0.0, 0.22, t);
	float vie = pose * (1.0 - sm(SCEAU, SCEAU + 0.35, t));
	float serre = sm(0.22, SCEAU, t);
	float n = texture(fumee, p * 0.25 + decale() + vec2(0.0, 0.35) * t).r;
	vec3 lueur = vec3(0.0);
	if (plan == 0) {
		// Cercle au sol, en perspective
		vec2 s = (p - vec2(0.0, SOL)) * vec2(1.0, 3.3) / 1.45;
		float r = length(s);
		float a = atan(s.y, s.x) + t * 0.9 * sens;
		float e = 0.016;
		float dess = sm(0.0, 1.0, (pose * TOUR * 1.05 - mod(a + TOUR, TOUR)) * 3.0);
		float l = gauss(r - 0.97, e) + gauss(r - 0.90, e * 0.7) + gauss(r - 0.62, e * 0.8);
		vec2 q = r * vec2(cos(a), sin(a));
		for (int i = 0; i < 6; i++) {
			float x = float(i) * TOUR / 6.0;
			l += gauss(trait_(q, vec2(cos(x), sin(x)) * 0.90, vec2(cos(x + TOUR / 3.0), sin(x + TOUR / 3.0)) * 0.90), e * 0.7) * 0.9;
		}
		float cases = a / TOUR * 18.0;
		l += sm(0.30, 0.10, rune(vec2((fract(cases) - 0.5) * 3.2, (r - 0.76) * 13.0), floor(mod(cases, 18.0)) + 70.0)) * step(abs(r - 0.76), 0.11);
		lueur += (clair * l * 0.9 + violet * (exp(-abs(r - 0.93) * 9.0) * 0.45 + exp(-r * 1.6) * 0.35)) * dess * vie * (1.0 + serre * 0.8);
		// Lumière qui monte du cercle, derrière la cible
		float h = (SOL - p.y) / 2.1;
		float col = sm(1.25, 0.2, abs(p.x) / (1.0 - 0.25 * h)) * sm(0.0, 0.05, h) * (1.0 - sm(0.2, 1.0, h));
		float rais = 0.45 + 0.75 * texture(fumee, vec2(p.x * 0.55 + t * 0.06, 0.3 + graine)).b;
		lueur += violet * col * rais * vie * (0.32 + 0.45 * serre);
		// Éclatement, en contre-jour
		float fl = step(SCEAU, t) * exp(-apres * 8.0);
		lueur += mix(violet, clair, fl) * exp(-dot(p, p) * 1.0) * fl * 1.0 * force;
	}
	// Anneaux de runes autour de la cible
	for (int i = 0; i < 2; i++) {
		float k = float(i);
		float dir = (k * 2.0 - 1.0) * sens;
		vec2 c = vec2(0.0, mix(0.42 - 0.95 * k, -0.08, serre * 0.8));
		vec2 r = vec2(1.12 - 0.10 * k, 0.30) * (1.0 - 0.30 * serre * serre) * (1.0 + 3.2 * apres);
		float penche = (k - 0.5) * 0.36 * (1.0 - serre);
		vec2 q = p - c;
		q.y -= q.x * penche;
		// Bande de runes dressée comme un cylindre : on n'en voit que la face de ce plan
		float x = q.x / r.x;
		float dedans = 1.0 - sm(0.97, 1.0, abs(x));
		float z = sqrt(max(0.0, 1.0 - x * x)) * (plan == 1 ? 1.0 : -1.0);
		float tour = atan(z, x) + t * dir * 2.6;
		float cases = mod(tour / TOUR * 18.0, 18.0);
		float hauteur = 0.095;
		float dr = (q.y - z * r.y) / hauteur;
		float ru = sm(0.24, 0.08, rune(vec2((fract(cases) - 0.5) * 3.4, dr), floor(cases) + 20.0 * k)) * step(abs(dr), 1.05) * sm(0.05, 0.35, abs(z));
		float bandes = gauss(abs(q.y - z * r.y) - hauteur * 1.55, 0.012);
		float voile = (1.0 - sm(hauteur * 1.2, hauteur * 1.7, abs(q.y - z * r.y))) * 0.20 + gauss(q.y - z * r.y, 0.22) * 0.10;
		float part = vie * sm(0.05 + 0.08 * k, 0.25 + 0.08 * k, t) * exp(-apres * 6.0);
		lueur += (clair * ru * 1.1 + violet * bandes * 1.1 + violet * voile) * dedans * part * (plan == 1 ? 1.0 : 0.6) * (1.0 + 0.6 * serre);
	}
	if (plan == 1) {
		float onde = gauss(length(p * vec2(1.0, 1.15)) - 0.25 - 2.1 * (1.0 - exp(-apres * 4.0)), 0.035);
		lueur += clair * onde * step(SCEAU, t) * exp(-apres * 8.0) * 0.8;
	}
	COLOR = vec4(lueur * lisiere(p, 0.3, true) * (0.85 + 0.3 * n), 0.0);
}
