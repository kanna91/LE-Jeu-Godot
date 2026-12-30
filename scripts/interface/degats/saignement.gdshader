shader_type canvas_item;
render_mode blend_premul_alpha;
#include "res://scripts/interface/degats/commun.gdshaderinc"
// Saignement : des filets de sang jaillissent de la cible et retombent autour d'elle ; une flaque sombre s'étale à ses pieds.
void fragment() {
	vec2 p = mix(cadre.xy, cadre.zw, UV);
	vec2 g = decale();
	float n = texture(fumee, p * 0.45 + g).b;
	float noir = 0.0;
	vec3 col = vec3(0.13, 0.0, 0.008);
	float haut = 0.0;                                                     // relief du liquide, pour ses reflets
	float fin = 1.0 - sm(0.75, 1.1, t);
	if (plan == 0) {
		float d = length((p - vec2(0.0, SOL + 0.03)) * vec2(1.0, 3.4)) - 0.95 * sm(0.18, 0.75, t) + (n - 0.5) * 0.7;
		float al = (1.0 - sm(-0.03, 0.02, d)) * sm(0.18, 0.3, t);
		noir = al * 0.88;
		haut = gauss(d + 0.07, 0.035) * al * 0.7;
	}
	for (int i = 0; i < 9; i++) {
		float k = float(i);
		if ((plan == 1) != (mod(k, 2.0) < 0.5)) { continue; }
		float age = t - 0.045 * k * 0.8;
		if (age <= 0.0) { continue; }
		float c = h1(k + 1.0) * 2.0 - 1.0;
		vec2 o = vec2(c * 0.12, -0.15 + 0.5 * (h1(k + 4.0) - 0.5));
		vec2 v = vec2((c + sign(c) * 0.35) * 1.75, -1.5 - 1.5 * h1(k + 8.0)) * force;
		float d = 9.0;
		vec2 prec = vec2(0.0);
		for (int j = 0; j <= 9; j++) {
			float ta = max(age - float(j) * 0.015, 0.0);
			vec2 pt = o + v * ta + vec2(0.0, 5.4) * ta * ta;
			if (j > 0) {
				vec2 ab = prec - pt;
				float s = clamp(dot(p - pt, ab) / max(dot(ab, ab), 1e-6), 0.0, 1.0);
				float u = (float(j) - s) / 9.0;
				float ep = 0.040 * (1.0 - u) * (0.65 + 0.5 * sin(u * 15.0 + k * 2.0 + age * 12.0) * u) * (0.7 + 0.6 * h1(k + 14.0));
				d = min(d, length(p - pt - ab * s) - ep);
			}
			prec = pt;
		}
		float sol = 1.0 - sm(SOL + 0.05, SOL + 0.14, p.y - (plan == 1 ? 0.12 : 0.0));
		float al = (1.0 - sm(-0.004, 0.008, d)) * sol;
		noir = max(noir, al);
		haut = max(haut * (1.0 - al), al * sm(0.0, -0.022, d));
		col = mix(col, vec3(0.30, 0.005, 0.012), al);
	}
	float bord = lisiere(p, 0.15, true) * fin;
	noir = clamp(noir, 0.0, 1.0) * bord;
	COLOR = vec4((col + vec3(0.24, 0.02, 0.02) * haut + vec3(0.45, 0.34, 0.34) * pow(haut, 6.0)) * noir, noir);
}
