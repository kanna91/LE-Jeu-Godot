shader_type canvas_item;
render_mode blend_premul_alpha;
#include "res://scripts/interface/degats/commun.gdshaderinc"
// Poison : une mare toxique bouillonne sous la cible, les vapeurs montent derrière elle, des bulles tournent autour et crèvent.
void fragment() {
	vec2 p = mix(cadre.xy, cadre.zw, UV);
	vec2 g = decale();
	float vie = sm(0.0, 0.20, t) * (1.0 - sm(0.85, 1.3, t));
	vec2 tord = texture(fumee, p * 0.17 + g + vec2(0.03, 0.16) * t).rg - 0.5;
	float n = texture(fumee, p * 0.24 + tord * 0.35 + g + vec2(0.0, 0.26) * t).r;
	float n2 = texture(fumee, p * 0.50 + tord * 0.4 - g + vec2(0.0, 0.40) * t).b;
	vec3 vert = vec3(0.34, 0.85, 0.12);
	vec3 acide = vec3(0.80, 1.0, 0.38);
	vec3 fond = vec3(0.03, 0.10, 0.015);
	float noir = 0.0;
	vec3 col = fond;
	vec3 lueur = vec3(0.0);
	if (plan == 0) {
		vec2 q = p + tord * 0.4;
		float m = 1.0 - sm(0.25, 1.05, length(vec2(q.x / 1.22, (q.y + 0.10 + 0.35 * t) / 1.45)));
		float use = mix(0.62, 1.10, sm(0.5, 1.3, t)) - 0.12 * sm(0.0, 0.3, t);
		float dens = sm(use, use + 0.38, (n * 0.6 + n2 * 0.4) * 0.80 + m * 0.60) * sm(0.0, 0.08, m) * sm(0.0, 0.18, t);
		noir = dens * 0.72;
		col = mix(fond, vec3(0.16, 0.36, 0.05), n2);
		lueur += vert * dens * (1.0 - dens) * 4.0 * 0.20;
		float d = length((q - vec2(0.0, SOL)) * vec2(1.0, 3.3)) - 1.22 * sm(0.0, 0.28, t) + (n2 - 0.5) * 0.5;
		float al = (1.0 - sm(-0.05, 0.03, d)) * vie;
		noir = max(noir, al * 0.92);
		col = mix(col, mix(vec3(0.05, 0.16, 0.02), vec3(0.30, 0.66, 0.08), sm(0.35, 0.8, n2)), al);
		lueur += (acide * gauss(d, 0.035) * 0.75 + vert * gauss(d, 0.14) * 0.35) * vie;
	}
	for (int i = 0; i < 16; i++) {
		float k = float(i);
		float a = k * 2.4 + t * 1.6 * (mod(k, 2.0) * 2.0 - 1.0);
		float z = sin(a);
		if ((plan == 1) != (z > 0.0)) { continue; }
		float nait = 0.55 * h1(k + 2.0);
		float age = (t - nait) / (0.42 + 0.30 * h1(k + 6.0));
		if (age < 0.0 || age > 1.12) { continue; }
		float r = (0.045 + 0.060 * h1(k + 9.0)) * sm(0.0, 0.35, age) * (1.0 + 0.5 * sm(0.92, 1.1, age)) * force;
		vec2 c = vec2(cos(a) * (0.70 + 0.5 * h1(k + 12.0)), SOL + z * 0.25 - age * (0.55 + 0.95 * h1(k + 15.0)) + sin(age * 9.0 + k) * 0.02);
		vec2 q = (p - c) / max(r, 0.001);
		float l = length(q);
		float creve = sm(0.95, 1.0, age);
		float dans = (1.0 - sm(0.93, 1.02, l)) * (1.0 - creve);
		float paroi = dans * (0.22 + 0.78 * pow(clamp(l, 0.0, 1.0), 4.0));
		noir = mix(noir, 0.55, dans * 0.6);
		col = mix(col, vec3(0.10, 0.28, 0.03), dans * 0.6);
		lueur += (vert * paroi * 0.55 + acide * gauss(l - 0.95, 0.09) * 0.55 * (1.0 - creve) + vec3(0.95, 1.0, 0.85) * gauss(length(q - vec2(-0.40, -0.45)), 0.17) * dans * 0.95);
		lueur += acide * gauss(l - 1.0 - 0.6 * creve, 0.08) * creve * (1.0 - sm(1.0, 1.12, age)) * 0.6 * step(0.3, fract(atan(q.y, q.x) * 1.6));
	}
	if (plan == 1) {
		float brume = (1.0 - sm(0.05, 0.38, abs(p.y + tord.y * 0.4 - 1.0))) * (1.0 - sm(0.5, 1.45, abs(p.x)));
		float b = sm(0.50, 1.0, brume * 0.7 + n * 0.45) * vie;
		noir = max(noir, b * 0.45);
		lueur += vert * b * 0.12;
	}
	float bord = lisiere(p, 0.3, true);
	noir = clamp(noir, 0.0, 1.0) * bord;
	COLOR = vec4(col * noir + lueur * bord, noir);
}
