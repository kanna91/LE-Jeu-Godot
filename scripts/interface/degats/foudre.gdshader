shader_type canvas_item;
render_mode blend_premul_alpha;
#include "res://scripts/interface/degats/commun.gdshaderinc"
// Foudre : la foudre tombe du ciel derrière la cible (qui se découpe dessus), l'éclair court sur le sol, puis des arcs tournent autour
// d'elle. Deux frappes, trois sur un coup critique.
float eclair(vec2 p, vec2 a, vec2 b, float g, float ampleur, out float u) {
	vec2 ab = b - a;
	float l = length(ab);
	vec2 dir = ab / l;
	u = clamp(dot(p - a, dir) / l, 0.0, 1.0);
	float x = dot(p - a, vec2(-dir.y, dir.x));
	float s = u * l;
	float ecart = brise(s * 2.2, g) * 0.60 + brise(s * 5.5, g + 31.0) * 0.27 + brise(s * 14.0, g + 57.0) * 0.12;
	ecart *= ampleur * sm(0.0, 0.12, u) * sm(0.0, 0.10, 1.0 - u);
	float hors = max(dot(a - p, dir), dot(p - b, dir));
	return max(abs(x - ecart), hors);
}

void fragment() {
	vec2 p = mix(cadre.xy, cadre.zw, UV);
	vec3 or_ = vec3(1.0, 0.80, 0.30);
	vec3 froid = vec3(0.42, 0.46, 1.0);
	vec3 lueur = vec3(0.0);
	float noir = 0.0;
	float image = floor(t * 26.0);
	for (int f = 0; f < 3; f++) {
		float debut = f == 0 ? 0.0 : (f == 1 ? 0.16 : 0.30);
		float age = t - debut;
		if (age < 0.0 || age > 0.30 || (f == 2 && force < 1.1)) { continue; }
		float vie = exp(-age * 13.0) * (age < 0.16 ? (mod(floor(age * 50.0), 2.0) < 0.5 ? 1.0 : 0.62) : 1.0);
		float g = float(f) * 71.0 + floor(age * 14.0) * 13.0;
		vec2 pied = vec2((h1(float(f) + 40.0) - 0.5) * 0.35, SOL - 0.10);
		if (plan == 0) {
			vec2 ciel = vec2(pied.x + (h1(float(f) + 44.0) - 0.5) * 1.6, cadre.y - 0.1);
			float u;
			float d = eclair(p, ciel, pied, g, 0.62, u);
			lueur += (vec3(1.0, 0.99, 0.92) * sm(0.034, 0.012, d) * 1.6 + or_ * gauss(d, 0.075) * 0.95 + froid * exp(-d / 0.30) * 0.50) * vie;
			for (int b = 0; b < 4; b++) {
				float k = float(b) + float(f) * 5.0;
				float ou = 0.30 + 0.17 * float(b);
				vec2 o = mix(ciel, pied, ou);
				float ub;
				float cotebr = mod(k, 2.0) * 2.0 - 1.0;
				float db = eclair(p, o, o + vec2(cotebr * (0.45 + 0.5 * h1(k + 60.0)), 0.45 + 0.4 * h1(k + 66.0)), g + k * 9.0, 0.30, ub);
				float fin_ = 1.0 - ub * 0.8;
				lueur += (vec3(1.0, 0.97, 0.85) * sm(0.020, 0.006, db) * 0.9 + mix(or_, froid, 0.5) * gauss(db, 0.05) * 0.5) * vie * fin_;
			}
			// Contre-jour et sol frappé
			lueur += mix(or_, froid, 0.45) * exp(-dot(p, p) * 0.9) * vie * 0.75;
			vec2 s = (p - vec2(pied.x, SOL)) * vec2(1.0, 3.2);
			float r = length(s);
			float an = atan(s.y, s.x);
			float rac = abs(sin(an * 3.5 + brise(r * 5.0, g) * 1.1)) * r;
			lueur += (vec3(1.0, 0.95, 0.75) * sm(0.10, 0.0, rac) * (1.0 - sm(0.5, 1.5, r)) + or_ * exp(-r * 2.2)) * vie * 0.9;
		}
	}
	// Arcs qui tournent autour de la cible
	float reste = sm(0.05, 0.12, t) * (1.0 - sm(0.50, 0.85, t));
	for (int i = 0; i < 4; i++) {
		float k = float(i);
		float allume = step(0.38, h1(image * 1.7 + k * 5.0));
		if (reste * allume <= 0.0) { continue; }
		float y = 0.62 - 0.44 * k;
		vec2 q = p - vec2(0.0, y);
		q.y -= q.x * (h1(k + image * 0.31) - 0.5) * 0.7;
		vec2 r = vec2(0.80 - 0.08 * k, 0.20);
		vec3 a = anneau(q, vec2(0.0), r);
		float tour = a.x + t * 5.0 * (mod(k, 2.0) * 2.0 - 1.0);
		float d = abs(a.y + brise(a.x * 5.0, image * 3.0 + k) * 0.045 + brise(a.x * 13.0, image * 5.0 + k) * 0.022);
		float part = sm(-0.1, 0.5, sin(tour + k * 1.7)) * cote(a.z);
		lueur += (vec3(1.0, 0.98, 0.88) * sm(0.018, 0.005, d) + or_ * gauss(d, 0.045) * 0.65 + froid * exp(-d / 0.13) * 0.22) * part * reste;
	}
	float bord = lisiere(p, 0.3, false);
	COLOR = vec4(lueur * bord * force, noir);
}
