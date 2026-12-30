shader_type canvas_item;
render_mode blend_premul_alpha;
#include "res://scripts/interface/degats/commun.gdshaderinc"
// Perforant : un trait de lumière traverse la cible. Il arrive par devant, ressort derrière elle en gerbe, et des anneaux d'air
// s'écartent le long de sa course.
const float TOUCHE = 0.09;

void fragment() {
	vec2 p = mix(cadre.xy, cadre.zw, UV);
	vec3 or_ = vec3(1.0, 0.76, 0.40);
	vec3 blanc = vec3(1.0, 0.97, 0.90);
	vec2 dir = vec2(cos(angle), sin(angle));
	float a = dot(p, dir);                                                // le long du coup, 0 au point touché
	float b = dot(p, vec2(-dir.y, dir.x));
	float apres = max(t - TOUCHE, 0.0);
	float n = texture(fumee, vec2(a * 0.12 - t * 0.9, b * 1.2) + decale()).b;
	vec3 lueur = vec3(0.0);
	float tete = -2.6 + 4.7 * sm(0.0, 0.17, t);
	float vie = 1.0 - sm(0.14, 0.42, t);
	float derriere = plan == 0 ? sm(-0.05, 0.05, a) : 1.0 - sm(-0.05, 0.05, a);
	// Le trait : pointe fine, longue traîne
	float l = tete - a;
	float ep = 0.062 * sm(0.0, 0.30, l) * (1.0 - sm(0.4, 2.6, l)) * vie * force;
	float corps = sm(ep + 0.006, ep * 0.35, abs(b)) * step(0.0, l) * step(0.001, ep) * vie;
	lueur += (blanc * corps * 1.3 + or_ * gauss(b, 0.055 + ep) * sm(0.0, 0.35, l) * (1.0 - sm(0.3, 2.4, l)) * vie * 0.75) * derriere;
	lueur += or_ * sm(0.55, 0.85, n) * gauss(b, 0.13) * sm(0.0, 0.5, l) * (1.0 - sm(0.2, 1.9, l)) * vie * 0.45 * derriere;
	// Anneaux d'air, vus de biais, enfilés sur la course
	for (int i = 0; i < 3; i++) {
		float k = float(i) - 1.0;
		float ag = apres - 0.03 * (k + 1.0);
		if (ag < 0.0 || t < TOUCHE) { continue; }
		vec2 q = vec2(a - k * 0.46 - ag * k * 0.5, b);
		float r = (0.16 + (0.62 - 0.12 * abs(k)) * (1.0 - exp(-ag * 9.0))) * force;
		vec3 an = anneau(q.yx, vec2(0.0), vec2(r, r * 0.30));
		float z = k == 0.0 ? cote(an.z * (dir.y >= 0.0 ? 1.0 : -1.0)) : (plan == (k < 0.0 ? 1 : 0) ? 1.0 : 0.0);
		lueur += (blanc * gauss(an.y, 0.014) + or_ * gauss(an.y, 0.05) * 0.5) * exp(-ag * 7.5) * z;
	}
	if (t >= TOUCHE) {
		float ec = exp(-apres * 13.0);
		if (plan == 0) {
			// Gerbe de sortie, en cône
			float ouv = abs(b) / max(a, 0.02);
			float raies = pow(abs(sin(atan(b, a) * 23.0 + graine)), 5.0) * 0.8 + 0.3;
			lueur += mix(or_, blanc, 0.4) * (1.0 - sm(0.12, 0.55, ouv)) * step(0.0, a) * raies * (1.0 - sm(0.5, 0.6 + 6.0 * apres, a + 0.4)) * exp(-apres * 8.0) * 1.2;
			lueur += or_ * exp(-dot(p, p) * 2.6) * ec * 0.9;
		} else {
			// Point touché : une petite étoile
			float r = length(p);
			float et = 0.022 / (abs(p.x) * abs(p.y) * 60.0 + r * 0.55 + 0.02);
			lueur += blanc * et * ec * (1.0 - sm(0.2, 0.75, r)) * 1.3 * force;
		}
	}
	COLOR = vec4(lueur * lisiere(p, 0.25, true), 0.0);
}
