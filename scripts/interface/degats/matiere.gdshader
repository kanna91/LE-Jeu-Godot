shader_type canvas_item;
// Ce que le coup fait au corps de la cible : son image est redessinée par-dessus elle-même (EffetsDessin.placer_effets) et ne garde que la
// matière ajoutée. Elle gèle, brûle, noircit... ``mode`` : voir EffetsDessin.MATIERES.
uniform sampler2D fumee : repeat_enable, filter_linear;
uniform float t = 0.0;
uniform float graine = 0.0;
uniform float force = 1.0;
uniform float presence = 1.0;
uniform int mode = 0;
uniform vec2 centre = vec2(0.0);
uniform float demi = 100.0;
varying vec2 lieu;
varying vec4 couleur;

float sm(float a, float b, float x) { return smoothstep(a, b, x); }

void vertex() {
	lieu = (VERTEX - centre) / demi;
	couleur = COLOR;
}

void fragment() {
	vec4 image = texture(TEXTURE, UV) * couleur;
	vec2 p = lieu;
	vec2 g = vec2(graine * 0.137, graine * 0.071);
	float n = texture(fumee, p * 0.45 + g).r;
	float fin_ = texture(fumee, p * 1.05 - g).b;
	float gris = dot(image.rgb, vec3(0.30, 0.55, 0.15));
	float haut = 0.95 - p.y;                                              // 0 aux pieds, environ 2 à la tête
	// Contour intérieur du corps
	vec2 e = TEXTURE_PIXEL_SIZE * 5.0;
	float autour = min(min(texture(TEXTURE, UV + vec2(e.x, 0)).a, texture(TEXTURE, UV - vec2(e.x, 0)).a), min(texture(TEXTURE, UV + vec2(0, e.y)).a, texture(TEXTURE, UV - vec2(0, e.y)).a));
	float bord = image.a * (1.0 - autour);
	vec3 c = image.rgb;
	float a = 0.0;
	if (mode == 1) {          // feu : la peau noircit, des braises courent dessus
		float vie = sm(0.0, 0.10, t) * (1.0 - sm(0.70, 1.25, t));
		float r = texture(fumee, p * 0.55 + g + vec2(0.0, 0.35) * t).b;
		float braise = exp(-pow((r - 0.55) / 0.06, 2.0));
		c = image.rgb * mix(1.0, 0.30, vie) + vec3(1.0, 0.36, 0.05) * (braise * 0.75 + bord * 1.1) * vie + vec3(1.0, 0.75, 0.35) * exp(-t * 14.0) * 0.6;
		a = vie;
	} else if (mode == 2) {   // froid : le givre monte des pieds à la tête, puis se brise
		float monte = sm(0.0, 0.30, haut * -1.0 + 0.3 + sm(0.02, 0.34, t) * 2.4 + (n - 0.5) * 0.7);
		float casse = sm(0.78, 1.15, t);
		monte *= sm(casse * 1.3 - 0.12, casse * 1.3, fin_ + 0.02);
		float cristal = pow(1.0 - abs(fin_ * 2.0 - 1.0), 7.0) + pow(1.0 - abs(texture(fumee, p * 2.0 + g).b * 2.0 - 1.0), 9.0) * 0.6;
		c = mix(vec3(0.04, 0.13, 0.27), vec3(0.72, 0.90, 1.0), sm(0.02, 0.62, gris * 1.25 + 0.10)) + vec3(0.55, 0.70, 0.80) * cristal * 0.42 + vec3(0.5, 0.75, 0.95) * bord;
		a = monte * 0.90;
	} else if (mode == 3) {   // foudre : tout blanchit par à-coups, le contour crépite
		float coup = exp(-t * 13.0) + step(0.16, t) * exp(-(t - 0.16) * 13.0) + step(1.1, force) * step(0.30, t) * exp(-max(t - 0.30, 0.0) * 13.0);
		float cre = step(0.45, fract(sin(floor(t * 26.0) * 7.1 + floor(p.y * 5.0) * 3.3) * 437.5)) * (1.0 - sm(0.45, 0.85, t));
		c = mix(image.rgb * 0.25 + vec3(0.02, 0.02, 0.08), vec3(1.0, 0.96, 0.78), clamp(coup * 0.40 + bord * (coup + cre * 0.8), 0.0, 1.0));
		a = clamp(coup * 0.9 + bord * cre, 0.0, 1.0);
	} else if (mode == 4) {   // arcane : des lignes violettes parcourent le corps
		float vie = sm(0.05, 0.30, t) * (1.0 - sm(0.62, 1.0, t));
		float r = abs(fract(n * 4.0 - t * 1.6) - 0.5);
		float ligne = 1.0 - sm(0.0, 0.10, r);
		float fl = step(0.60, t) * exp(-max(t - 0.60, 0.0) * 8.0);
		c = image.rgb * (1.0 - 0.45 * vie) + vec3(0.62, 0.32, 1.0) * (ligne * 0.60 + bord * 1.2) * vie + vec3(0.9, 0.75, 1.0) * fl * 0.55;
		a = max(vie, fl);
	} else if (mode == 5) {   // chaos : l'image se décale par bandes et ses couleurs se séparent
		float vie = sm(0.0, 0.08, t) * (1.0 - sm(0.60, 0.90, t));
		float pas = floor(t * 18.0);
		float bande = floor(p.y * 9.0 + pas * 0.7);
		float al = fract(sin(bande * 91.7 + pas * 13.1) * 4375.8) - 0.5;
		float dx = al * step(0.22, abs(al)) * 0.10 * vie * force;
		vec4 r = texture(TEXTURE, UV + vec2(dx + 0.014 * vie, 0.0));
		vec4 v = texture(TEXTURE, UV + vec2(dx, 0.0));
		vec4 b = texture(TEXTURE, UV + vec2(dx - 0.014 * vie, 0.0));
		c = vec3(r.r * r.a * 1.35, v.g * v.a * 0.80, b.b * b.a * 1.10) + vec3(0.75, 0.03, 0.18) * bord * 0.9;
		a = vie;
		image.a = max(image.a, max(r.a, b.a) * 0.75);
	} else if (mode == 6) {   // ombre : les ténèbres montent le long du corps
		float vie = 1.0 - sm(0.62, 1.20, t);
		float monte = sm(0.0, 0.45, sm(0.02, 0.50, t) * 2.3 - haut + (n - 0.5) * 0.9);
		float front = monte * (1.0 - monte) * 4.0;
		c = image.rgb * vec3(0.24, 0.17, 0.34) + vec3(0.32, 0.12, 0.58) * (bord * 0.85 + front * 0.30);
		a = monte * vie * 0.92;
	} else if (mode == 7) {   // lumière : le corps se dore, brûlé par le haut
		float vie = sm(0.05, 0.36, t) * (1.0 - sm(0.60, 1.2, t));
		c = image.rgb * (1.0 + 0.45 * vie) + vec3(1.0, 0.72, 0.30) * (bord * 0.8 + 0.22 * sm(0.6, 2.0, haut)) * vie;
		a = vie;
	} else if (mode == 8) {   // poison : la peau verdit, des veines montent
		float vie = sm(0.0, 0.25, t) * (1.0 - sm(0.85, 1.3, t));
		float monte = sm(0.0, 0.5, sm(0.0, 0.55, t) * 2.6 - haut + (n - 0.5) * 0.8);
		float veine = 1.0 - sm(0.0, 0.055, abs(fin_ - 0.5));
		c = mix(image.rgb * 0.85, vec3(0.20, 0.42, 0.08) * (0.18 + gris * 1.7), 0.60) + vec3(0.36, 0.78, 0.10) * (veine * 0.26 + bord * 0.30);
		a = monte * vie;
	} else if (mode == 9) {   // coup physique : un éclair blanc, puis la douleur en rouge
		float fl = exp(-t * 20.0);
		float dl = exp(-t * 6.5);
		c = mix(image.rgb + vec3(0.60, 0.03, 0.02) * (0.35 + bord), vec3(1.0, 0.95, 0.88), fl * 0.75);
		a = clamp(max(fl, dl * 0.75), 0.0, 1.0);
	} else if (mode == 10) {  // saignement : le corps rougit à chaque battement
		float bat = pow(max(0.0, sin(t * 11.0)), 3.0) * (1.0 - sm(0.5, 1.0, t));
		c = image.rgb * vec3(1.0, 0.45, 0.45) + vec3(0.42, 0.0, 0.01) * (0.35 + bord);
		a = bat * 0.5;
	}
	COLOR = vec4(c, image.a * a * presence);
}
