shader_type canvas_item;
render_mode blend_premul_alpha;
#include "res://scripts/interface/degats/commun.gdshaderinc"
// Feu : une boule de feu s'ouvre derrière la cible, les flammes montent autour d'elle, un cercle de braises court sur le sol ;
// quelques flammes basses passent devant.
vec3 rampe(float v) {
	vec3 c = mix(vec3(0.10, 0.01, 0.0), vec3(0.85, 0.12, 0.01), sm(0.0, 0.35, v));
	c = mix(c, vec3(1.0, 0.45, 0.06), sm(0.25, 0.60, v));
	c = mix(c, vec3(1.0, 0.86, 0.45), sm(0.55, 0.90, v));
	return mix(c, vec3(1.0, 0.98, 0.88), sm(0.90, 1.25, v));
}

float flammes(vec2 p, float base, float haut, float large, float vite, vec2 g) {
	float h = (base - p.y) / haut;
	vec2 tord = texture(fumee, vec2(p.x * 0.30, p.y * 0.16 + t * 0.42 * vite) + g).rg - 0.5;
	float x = p.x + tord.x * (0.18 + 0.75 * clamp(h, 0.0, 1.0));
	float n = texture(fumee, vec2(x * 0.48, p.y * 0.24 + t * 0.95 * vite) - g).b * 0.62 + texture(fumee, vec2(x * 0.95, p.y * 0.42 + t * 1.45 * vite) + g.yx).b * 0.38;
	float langues = 0.72 + 0.28 * sin(x * 7.0 + tord.y * 8.0 + graine);
	float m = 1.0 - pow(abs(x) / (large * (1.0 - 0.45 * clamp(h, 0.0, 1.0))), 2.2);
	return (m * 0.75 + n * 1.25 - 0.62 - max(h, 0.0) * 0.92 / langues) * sm(-0.10, 0.06, h);
}

void fragment() {
	vec2 p = mix(cadre.xy, cadre.zw, UV);
	vec2 g = decale();
	float vie = sm(0.0, 0.10, t) * (1.0 - sm(0.70, 1.20, t));
	float n = texture(fumee, p * 0.22 + g + vec2(0.0, 0.40) * t).r;
	float noir = 0.0;
	vec3 lueur = vec3(0.0);
	vec3 encre = vec3(0.035, 0.028, 0.026);
	if (plan == 0) {
		// Déflagration
		float u = t / 0.38;
		if (u < 1.0) {
			float d = length(p + vec2(0.0, 0.1)) - 1.55 * (1.0 - pow(1.0 - u, 3.0)) * force;
			float boule = (1.0 - sm(-0.9, 0.0, d + (n - 0.5) * 0.9)) * (1.0 - u);
			lueur += rampe(boule * 1.3 * (0.5 + n)) * boule * 1.2;
		}
		float v = max(flammes(p, SOL + 0.10, 2.9 * vie * force + 0.05, 1.20, 1.0, g), max(flammes(p + vec2(0.72, 0.0), SOL + 0.04, 2.3 * vie * force + 0.05, 0.42, 1.15, g.yx), flammes(p - vec2(0.72, 0.0), SOL + 0.04, 2.5 * vie * force + 0.05, 0.42, 1.1, g + 0.4))) * vie;
		float a = sm(0.0, 0.16, v);
		noir = a * 0.75;
		lueur += rampe(v * 1.5) * a;
		// Fumée qui prend la suite
		float f = sm(0.35, 0.95, t) * (1.0 - sm(0.95, 1.3, t));
		float m = 1.0 - sm(0.2, 1.1, length(vec2(p.x / 1.0, (p.y + 0.55 + t * 0.4) / 1.3)));
		float fum = sm(0.62, 1.05, n * 0.75 + m * 0.6) * f * 0.75;
		noir = max(noir, fum * (1.0 - a));
		// Sol embrasé
		vec3 r = anneau(p, vec2(0.0, SOL), vec2(1.0, 0.27) * (0.5 + 0.75 * sm(0.0, 0.3, t)));
		lueur += rampe(0.45 + 0.4 * n) * (gauss(r.y, 0.05 + 0.05 * n) * 0.9 + exp(-dot((p - vec2(0, SOL)) * vec2(1.0, 3.3), (p - vec2(0, SOL)) * vec2(1.0, 3.3))) * 0.45) * vie;
	} else {
		// Devant : des flammes basses, en couronne, qui laissent voir la cible
		for (int i = 0; i < 5; i++) {
			float k = float(i) - 2.0;
			vec2 c = vec2(k * 0.46 + (h1(k + 9.0) - 0.5) * 0.2, 0.0);
			float v = flammes(p - c, SOL + 0.17 - 0.035 * k * k, (0.42 + 0.26 * abs(k) + 0.18 * h1(k + 20.0)) * vie * force + 0.02, 0.27, 1.25, g + vec2(k * 0.37, k * 0.19)) * vie;
			float a = sm(0.0, 0.18, v);
			noir = max(noir, a * 0.55);
			lueur = max(lueur, rampe(v * 1.35) * a);
		}
	}
	float bord = lisiere(p, 0.3, true);
	noir = clamp(noir, 0.0, 1.0) * bord;
	COLOR = vec4(encre * noir + lueur * bord, noir);
}
