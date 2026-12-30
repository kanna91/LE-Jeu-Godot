shader_type canvas_item;
render_mode blend_premul_alpha;
#include "res://scripts/interface/degats/commun.gdshaderinc"
// Ombre : une flaque noire s'ouvre sous la cible ; des tentacules en sortent, tournent autour d'elle, tantôt derrière, tantôt devant,
// se resserrent, puis tout éclate et s'effiloche. La fumée reste derrière : la cible se découpe dessus.
const float ETREINTE = 0.50;

void fragment() {
	vec2 p = mix(cadre.xy, cadre.zw, UV);
	vec2 g = decale();
	float serre = sm(0.30, ETREINTE, t) * (1.0 - sm(ETREINTE + 0.02, ETREINTE + 0.25, t));
	float apres = max(t - ETREINTE, 0.0);
	float fin = 1.0 - sm(0.95, 1.3, t);
	vec2 tord = texture(fumee, p * 0.16 + g + vec2(0.05, 0.22) * t).rg - 0.5;
	float n1 = texture(fumee, p * 0.21 + g + tord * 0.30 + vec2(0.0, 0.34) * t).r;
	float n2 = texture(fumee, p * 0.34 - g + tord * 0.40 + vec2(0.05, 0.46) * t).b;
	float n = n1 * 0.62 + n2 * 0.38;
	vec2 q = p + tord * (0.30 + 0.5 * apres);
	vec3 violet = vec3(0.27, 0.09, 0.50);
	vec3 pale = vec3(0.52, 0.32, 0.80);
	float noir = 0.0;
	vec3 lueur = vec3(0.0);

	if (plan == 0) {
		// La lumière se retire
		noir = (1.0 - sm(0.3, 2.0, length(p * vec2(0.95, 0.85)))) * 0.45 * sm(0.0, 0.12, t) * fin;
		// Flaque sous les pieds
		float ouverture = sm(0.0, 0.16, t) * (1.0 - sm(0.80, 1.3, t) * 0.75);
		float dsol = length(vec2(q.x, (q.y - SOL) * 3.4)) - 1.25 * ouverture + (n - 0.5) * 0.55;
		noir = max(noir, (1.0 - sm(-0.22, 0.10, dsol)) * fin * step(0.001, ouverture));
		lueur += violet * gauss(dsol + 0.03, 0.075) * 0.7 * ouverture * fin * (0.35 + n2);
		// Voile de fumée dressé derrière la cible, plus large et plus haut qu'elle
		float gonfle = 0.60 + 0.40 * sm(0.0, 0.16, t) - 0.10 * serre + 0.75 * apres;
		vec2 c = vec2(q.x / (1.18 * gonfle), (q.y + 0.22 + 0.5 * apres) / (1.42 * gonfle));
		float masse = 1.0 - sm(0.35, 1.05, length(c));
		float usure = mix(0.40, 1.05, sm(0.45, 1.25, t));
		float dens = sm(usure, usure + 0.30, n * 0.66 + masse * 0.62) * sm(0.0, 0.05, masse) * sm(0.0, 0.10, t);
		noir = max(noir, dens * 0.92);
		lueur += violet * dens * (1.0 - dens) * 4.0 * (0.16 + 0.26 * serre) * (0.4 + n2);
		// L'étreinte se brise : la lueur part de derrière, la cible reste en contre-jour
		float eclat = sm(ETREINTE - 0.05, ETREINTE, t) * exp(-apres * 7.0);
		lueur += mix(violet, pale, eclat) * exp(-dot(q, q) * 1.1) * eclat * 1.25 * force * (0.5 + n);
		float onde = abs(length(q) - 0.4 - 2.2 * (1.0 - exp(-apres * 3.4)));
		float vie = step(ETREINTE, t) * exp(-apres * 6.0);
		lueur += violet * gauss(onde, 0.05 + 0.10 * n) * vie * sm(0.30, 0.70, n) * 0.8;
	}

	// Tentacules : des hélices autour de la cible, vues légèrement d'en haut
	float pousse = sm(0.02, 0.40, t);
	float retrait = sm(0.66, 1.15, t);
	for (int i = 0; i < 4; i++) {
		float k = float(i);
		float alea = h1(k + 3.0);
		float tourne = mod(k, 2.0) * 2.0 - 1.0;
		float d = 9.0;
		float du = 0.0;
		vec2 avant = vec2(0.0);
		float zavant = 0.0;
		for (int j = 0; j <= 16; j++) {
			float u = float(j) / 16.0 * pousse;
			float a = k * TOUR / 4.0 + alea + tourne * (u * (5.0 + 1.6 * alea) + t * 2.2);
			float r = mix(1.10, 0.74, sm(0.0, 1.0, u)) * (1.0 - 0.26 * serre) * (1.0 + 0.8 * apres);
			vec2 pt = vec2(cos(a) * r, SOL - u * (1.55 + 0.35 * alea) + sin(a) * r * 0.24);
			float z = sin(a);
			if (j > 0) {
				vec2 ab = pt - avant;
				float s = clamp(dot(p - avant, ab) / max(dot(ab, ab), 1e-5), 0.0, 1.0);
				float zz = mix(zavant, z, s);
				if ((plan == 1) == (zz > 0.0)) {
					float uu = (float(j) - 1.0 + s) / 16.0;
					float l = (0.105 - 0.03 * uu) * pow(max(1.0 - uu, 0.0), 0.6) * force;
					float e = length(p - avant - ab * s) - l * (1.0 - retrait);
					if (e < d) { d = e; du = uu; }
				}
			}
			avant = pt;
			zavant = z;
		}
		d += (n2 - 0.5) * (0.07 + 0.35 * retrait) + (n1 - 0.5) * 0.05;
		float la = (1.0 - retrait) * step(d, 8.0);
		float corps = (1.0 - sm(-0.045, 0.030, d)) * la;
		float filet = gauss(d + 0.014, 0.026) * la;
		float ombree = plan == 1 ? 1.0 : 0.7;
		noir = mix(noir, 1.0, corps * 0.97);
		lueur *= 1.0 - corps * 0.92;
		lueur += (mix(violet, pale, 0.35 + 0.5 * serre) * filet * (0.45 + 0.6 * serre) + violet * gauss(max(d, 0.0), 0.12) * 0.10 * la) * ombree * (0.35 + 0.9 * n1);
	}
	if (plan == 1) {
		// Brume basse devant les pieds
		float brume = (1.0 - sm(0.10, 0.42, abs(q.y - 1.0))) * (1.0 - sm(0.5, 1.35, abs(q.x)));
		noir = max(noir, sm(0.45, 0.95, brume * 0.75 + n * 0.45) * 0.85 * sm(0.05, 0.25, t) * (1.0 - sm(0.7, 1.15, t)));
	}
	float bord = lisiere(p, 0.35, true);
	noir = clamp(noir, 0.0, 1.0) * bord;
	COLOR = vec4((vec3(0.020, 0.006, 0.040) + vec3(0.045, 0.016, 0.085) * n1) * noir + lueur * bord * fin, noir);
}
