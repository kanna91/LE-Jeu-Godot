shader_type canvas_item;
render_mode blend_premul_alpha;
#include "res://scripts/interface/degats/commun.gdshaderinc"
// Contondant : le choc fend le sol sous la cible, l'onde s'écarte autour d'elle en soulevant une couronne de poussière ; l'éclat reste
// derrière, la cible se découpe dessus.
void fragment() {
	vec2 p = mix(cadre.xy, cadre.zw, UV);
	vec2 g = decale();
	vec3 ambre = vec3(1.0, 0.72, 0.40);
	vec3 blanc = vec3(1.0, 0.96, 0.86);
	float n = texture(fumee, p * 0.24 + g + vec2(0.0, 0.10) * t).r * 0.6 + texture(fumee, p * 0.55 - g + vec2(0.0, 0.16) * t).b * 0.4;
	float noir = 0.0;
	vec3 col = vec3(0.0);
	vec3 lueur = vec3(0.0);
	vec2 s = (p - vec2(0.0, SOL)) * vec2(1.0, 3.3);
	float r = length(s);
	float elan = 1.0 - exp(-t * 6.5);
	if (plan == 0) {
		// Sol fendu
		float a = atan(s.y, s.x);
		float crq = 9.0;
		for (int i = 0; i < 9; i++) {
			float k = float(i);
			float ak = (k + 0.7 * h1(k + 2.0)) * TOUR / 9.0 + brise(r * 4.5, k * 7.0) * 0.16 + brise(r * 12.0, k * 3.0) * 0.05;
			float da = abs(mod(a - ak + TOUR * 0.5, TOUR) - TOUR * 0.5) * r;
			float lg = (0.85 + 0.75 * h1(k + 11.0)) * force;
			crq = min(crq, da - 0.045 * (1.0 - r / lg) + step(lg, r) * 5.0);
		}
		float ouvre = sm(0.0, 0.07, t) * (1.0 - sm(0.65, 1.0, t));
		float fente = (1.0 - sm(-0.012, 0.010, crq)) * ouvre;
		noir = fente * 0.92;
		lueur += ambre * gauss(crq, 0.035) * ouvre * exp(-t * 5.5) * 0.9;
		// Éclat en contre-jour : un soleil irrégulier
		float rr = length(p);
		float an = atan(p.y, p.x);
		float pointes = 0.55 + 0.45 * brise(an / TOUR * 22.0, 5.0) + 0.25 * brise(an / TOUR * 44.0, 15.0);
		float portee_ = (0.70 + 0.95 * pointes) * (1.0 - exp(-t * 28.0)) * force;
		float etoile = (1.0 - sm(portee_ * 0.25, portee_, rr)) * exp(-t * 11.0);
		lueur += mix(ambre, blanc, etoile) * etoile * 1.45;
	}
	// Ondes de choc : l'une au sol, l'autre autour du corps
	vec3 o = anneau(p, vec2(0.0, SOL), vec2(1.0, 0.30) * (0.25 + 1.55 * elan * force));
	lueur += (blanc * gauss(o.y, 0.018) + ambre * gauss(o.y, 0.07) * 0.6) * cote(o.z) * exp(-t * 5.5) * 1.2;
	vec3 o2 = anneau(p, vec2(0.0, -0.05), vec2(1.0, 0.34) * (0.20 + 1.35 * elan * force));
	lueur += blanc * gauss(o2.y, 0.016 + 0.02 * elan) * cote(o2.z) * exp(-t * 8.5) * 0.8;
	// Couronne de poussière
	float rayon = 0.40 + 1.05 * elan * force;
	float haut = 0.26 + 0.62 * (1.0 - exp(-t * 4.0));
	vec2 q = vec2(p.x / rayon, 0.0);
	float arc = sqrt(max(0.0, 1.0 - q.x * q.x)) * 0.27 * rayon;
	float pied = SOL + (plan == 1 ? arc : -arc);
	float h = (pied - p.y) / haut;
	float couronne = sm(-0.30, 0.02, h) * (1.0 - sm(0.25, 1.25, h)) * (1.0 - sm(0.80, 1.18, abs(q.x)));
	float use = mix(0.42, 1.12, sm(0.12, 1.0, t));
	float pou = sm(use, use + 0.30, n * 0.70 + couronne * 0.62) * couronne * sm(0.0, 0.05, t);
	col = mix(vec3(0.02, 0.015, 0.01), mix(vec3(0.20, 0.16, 0.12), vec3(0.62, 0.53, 0.42), n + 0.25 * h), pou > 0.001 ? 1.0 : 0.0);
	noir = max(noir, pou * (plan == 1 ? 0.72 : 0.90));
	float bord = lisiere(p, 0.25, true);
	noir = clamp(noir, 0.0, 1.0) * bord;
	COLOR = vec4(col * noir + lueur * bord, noir);
}
