shader_type canvas_item;
render_mode blend_premul_alpha;
#include "res://scripts/interface/degats/commun.gdshaderinc"
// Froid : des cristaux jaillissent du sol en couronne, les grands derrière la cible, les petits devant ; le givre s'étale au sol, puis
// la glace se brise.
const float BRIS = 0.78;

void fragment() {
	vec2 p = mix(cadre.xy, cadre.zw, UV);
	vec2 g = decale();
	float n = texture(fumee, p * 0.20 + g + vec2(0.10, 0.03) * t).r;
	float fin_grain = texture(fumee, p * 0.85 + g).b;
	float apres = max(t - BRIS, 0.0);
	float casse = sm(BRIS, BRIS + 0.42, t);
	float noir = 0.0;
	vec3 col = vec3(0.0);
	vec3 lueur = vec3(0.0);
	if (plan == 0) {
		// Souffle glacé et givre au sol
		float souffle = (1.0 - sm(0.2, 1.9, length(p * vec2(0.9, 0.8)))) * sm(0.0, 0.12, t) * (1.0 - sm(0.6, 1.3, t));
		lueur += vec3(0.16, 0.34, 0.52) * souffle * (0.35 + n * 0.9);
		vec2 s = (p - vec2(0.0, SOL)) * vec2(1.0, 3.4);
		float r = length(s);
		float givre = (1.0 - sm(0.0, 0.35, r - 1.45 * sm(0.0, 0.28, t) + (fin_grain - 0.5) * 0.9)) * (1.0 - sm(0.95, 1.3, t));
		noir = givre * 0.55;
		col = vec3(0.62, 0.82, 0.95) * (0.65 + 0.5 * fin_grain);
		lueur += vec3(0.5, 0.8, 1.0) * gauss(r - 1.5 * sm(0.0, 0.3, t), 0.10) * (1.0 - sm(0.25, 0.5, t)) * 0.7;
	}
	int nombre = plan == 0 ? 11 : 6;
	for (int i = 0; i < nombre; i++) {
		float k = float(i) + float(plan) * 20.0;
		float a1 = h1(k + 1.0);
		float a2 = h1(k + 2.3);
		float x = (float(i) + 0.5) / float(nombre) * 2.0 - 1.0;
		vec2 base = plan == 0 ? vec2(x * 1.02, SOL - 0.24 * sqrt(1.0 - x * x * 0.9)) : vec2(x * 1.08, SOL + 0.05 + 0.18 * sqrt(1.0 - x * x * 0.9));
		base += vec2((a1 - 0.5) * 0.14, 0.0);
		float lg = (plan == 0 ? 1.05 + 0.85 * a2 - 0.35 * abs(x) : 0.22 + 0.22 * a2 + 0.34 * abs(x)) * force;
		float pousse = sm(0.02 + 0.10 * a1, 0.13 + 0.12 * a1, t);
		lg *= pousse * (1.0 + 0.08 * sin(pousse * 3.14));
		float inclin = x * (plan == 0 ? 0.55 : 0.75) + (a1 - 0.5) * 0.35;
		// Brisée : les morceaux s'écartent et tombent
		vec2 q = p - base - vec2(x * 0.7, -0.35) * apres - vec2(0.0, 1.9) * apres * apres;
		vec2 dir = vec2(sin(inclin), -cos(inclin));
		float a = dot(q, dir);
		float b = dot(q, vec2(-dir.y, dir.x));
		float w = (plan == 0 ? 0.105 + 0.055 * a2 : 0.055 + 0.035 * a2);
		float forme = min(1.0, (lg - a) / (lg * 0.30 + 0.02)) * mix(0.72, 1.0, sm(0.0, 0.5, a / max(lg, 0.01)));
		float d = max(abs(b) - w * forme, -a);
		d = max(d, a - lg);
		// Éclats : la glace se perce de vides en se brisant
		float vide = sm(casse * 1.25 - 0.10, casse * 1.25, texture(fumee, q * 0.75 + g + vec2(k)).b + 0.02);
		float al = (1.0 - sm(-0.008, 0.006, d)) * vide * step(0.02, lg);
		if (al <= 0.0) { continue; }
		// Facettes : trois pans d'éclairement différent, arêtes blanches
		float arete = w * forme * (0.15 + 0.5 * (a1 - 0.5));
		float pan = b < arete - w * 0.42 * forme ? 0.92 : (b < arete + w * 0.30 * forme ? 0.62 : 0.34);
		vec3 glace = mix(vec3(0.05, 0.16, 0.32), vec3(0.66, 0.88, 1.0), pan * (0.72 + 0.28 * sm(0.0, 1.0, a / max(lg, 0.01))));
		glace += vec3(0.25, 0.35, 0.42) * sm(0.70, 0.95, texture(fumee, vec2(b * 1.4, a * 0.35) + vec2(k * 0.31)).b) * 0.6;
		float vif = gauss(b - arete + w * 0.42 * forme, 0.008) + gauss(b - arete - w * 0.30 * forme, 0.007) * 0.6 + gauss(d + 0.006, 0.010) * 0.8;
		glace = mix(glace, vec3(0.95, 0.99, 1.0), clamp(vif, 0.0, 1.0));
		float opaque = plan == 0 ? 0.92 : 0.84;
		col = mix(col, glace, al);
		noir = mix(noir, opaque, al);
		lueur *= 1.0 - al * 0.7;
		lueur += vec3(0.6, 0.85, 1.0) * gauss(a - lg + 0.03, 0.05) * gauss(b, 0.05) * al * (1.0 - casse);
	}
	if (plan == 1) {
		float brume = (1.0 - sm(0.05, 0.40, abs(p.y - 1.0))) * (1.0 - sm(0.6, 1.6, abs(p.x)));
		lueur += vec3(0.30, 0.46, 0.60) * sm(0.35, 0.9, brume * 0.6 + n * 0.5) * brume * 0.6 * sm(0.0, 0.2, t) * (1.0 - sm(0.8, 1.3, t));
		// Le bris : un éclair blanc bref et un fin cercle
		lueur += vec3(0.6, 0.85, 1.0) * gauss(length(p) - 0.3 - apres * 4.0, 0.05) * step(BRIS, t) * exp(-apres * 11.0) * 0.7;
	}
	float bord = lisiere(p, 0.25, true);
	noir = clamp(noir, 0.0, 1.0) * bord;
	COLOR = vec4(col * noir + lueur * bord, noir);
}
