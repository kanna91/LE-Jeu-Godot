shader_type canvas_item;
render_mode blend_premul_alpha;
#include "res://scripts/interface/degats/commun.gdshaderinc"
// Tranchant : la lame décrit de grands arcs autour de la cible ; l'arc passe derrière elle, puis la coupe par devant. ``teinte`` : couleur
// (un coup raté est un simple souffle gris, sans la coupure).
uniform bool coupe = true;

void fragment() {
	vec2 p = mix(cadre.xy, cadre.zw, UV);
	vec3 lueur = vec3(0.0);
	float noir = 0.0;
	int nombre = coupe ? (force > 1.1 ? 3 : 2) : 1;
	for (int i = 0; i < nombre; i++) {
		float k = float(i);
		float age = t - 0.11 * k;
		if (age < 0.0) { continue; }
		float dir = (mod(k, 2.0) * 2.0 - 1.0) * sens;
		float penche = dir * (0.50 + 0.25 * h1(k + 3.0)) + (k > 1.5 ? 0.5 : 0.0);
		vec2 c = vec2(0.0, -0.05 + (h1(k + 7.0) - 0.5) * 0.35);
		vec2 q = p - c;
		q = vec2(q.x * cos(penche) + q.y * sin(penche), -q.x * sin(penche) + q.y * cos(penche));
		q.x *= dir;
		vec3 a = anneau(q, vec2(0.0), vec2(1.38, 0.42));
		// La lame part de derrière à droite, passe à gauche et finit devant à droite
		float place = mod(a.x + TOUR * 1.5, TOUR);                       // 0 : à gauche... croissant dans le sens du coup
		place = mod(TOUR * 0.5 - a.x + TOUR * 0.55, TOUR);
		float tete = TOUR * 1.04 * (1.0 - pow(1.0 - clamp(age / 0.20, 0.0, 1.0), 2.2));
		float retard = tete - place;
		float queue = mix(2.7, 1.5, clamp(age / 0.3, 0.0, 1.0));
		float sill = step(0.0, retard) * pow(clamp(1.0 - retard / queue, 0.0, 1.0), 1.1) * (1.0 - sm(0.20, 0.50, age));
		float large = 0.30 * sill * force;
		float dd = a.y;
		float lame = sm(-large, -large * 0.10, dd) * (1.0 - sm(-0.004, 0.014, dd)) * step(0.003, large);
		float fil = gauss(dd, 0.013) * step(0.003, large);
		float part = cote(a.z);
		float strie = 0.55 + 0.6 * texture(fumee, vec2(dd * 2.4, a.x * 0.05) + decale()).b;
		lueur += (teinte.rgb * lame * strie * 0.95 + vec3(1.0) * teinte.a * fil * (0.35 + sill) + teinte.rgb * gauss(dd, 0.09) * 0.18) * part * sill;
		// La coupure sur le corps : un trait blanc très fin, qui rougeoie et s'éteint
		if (coupe && plan == 1 && age > 0.10) {
			float ag = age - 0.10;
			float y = q.y - 0.42 * sqrt(max(0.0, 1.0 - q.x * q.x / 1.9)) + 0.02;
			float lg = 1.0 - sm(0.30, 0.78, abs(q.x));
			float ep = 0.016 * lg * exp(-ag * 5.0);
			lueur += mix(vec3(1.0, 0.16, 0.10), vec3(1.0, 0.97, 0.94), exp(-ag * 16.0)) * sm(ep + 0.008, ep * 0.4, abs(y)) * lg * exp(-ag * 5.0) * 1.3;
			lueur += vec3(0.75, 0.05, 0.04) * gauss(y, 0.06) * lg * exp(-ag * 6.0) * 0.5;
		}
	}
	COLOR = vec4(lueur * lisiere(p, 0.2, true), noir);
}
