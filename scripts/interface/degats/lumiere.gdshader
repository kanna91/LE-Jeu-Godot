shader_type canvas_item;
render_mode blend_premul_alpha;
#include "res://scripts/interface/degats/commun.gdshaderinc"
// Lumière : le ciel s'ouvre au-dessus de la cible ; les rayons tombent derrière elle, un voile léger passe devant, un sceau d'or tourne au
// sol et un nimbe s'élargit.
void fragment() {
	vec2 p = mix(cadre.xy, cadre.zw, UV);
	vec3 or_ = vec3(1.0, 0.74, 0.30);
	vec3 blanc = vec3(1.0, 0.95, 0.80);
	float monte = sm(0.0, 0.20, t);
	float vie = monte * (1.0 - sm(0.75, 1.3, t));
	float choc = sm(0.28, 0.36, t) * exp(-max(t - 0.36, 0.0) * 5.0);
	// Rayons issus d'un point très haut
	vec2 source = vec2(-0.35 * sens, -5.2);
	vec2 v = p - source;
	float an = v.x / v.y;
	float axe = -source.x / -source.y;
	float ouverture = 0.215 * (0.35 + 0.65 * sm(0.0, 0.35, t));
	float cone = 1.0 - sm(ouverture * 0.45, ouverture, abs(an - axe));
	float rais = texture(fumee, vec2(an * 2.3 + t * 0.020, 0.21 + graine * 0.01)).r * 0.6 + texture(fumee, vec2(an * 6.0 - t * 0.035, 0.63)).b * 0.4;
	float descend = sm(0.0, 0.10, t * 26.0 - (p.y + 6.0));
	float sol = 1.0 - sm(SOL + 0.05, SOL + 0.32, p.y);
	float faisceau = cone * (0.30 + 1.0 * sm(0.35, 0.80, rais)) * descend * sol;
	vec3 lueur = vec3(0.0);
	if (plan == 0) {
		lueur += mix(or_, blanc, cone * 0.30) * faisceau * vie * 0.40;
		lueur += blanc * gauss(an - axe, 0.055) * descend * sol * vie * 0.22;
		// Nimbe : anneau et dards derrière la tête et le buste
		vec2 q = p + vec2(0.0, 0.42);
		float r = length(q);
		float a = atan(q.y, q.x);
		float dards = pow(abs(cos(a * 8.0 + t * 0.7 * sens)), 18.0) * (1.0 - sm(0.75, 1.55, r)) * sm(0.68, 0.76, r);
		float gr = 0.72 + 0.10 * sm(0.2, 0.9, t);
		lueur += (blanc * gauss(r - gr, 0.018) + or_ * gauss(r - gr, 0.08) * 0.6 + or_ * gauss(r - gr - 0.10, 0.012) * 0.8 + mix(or_, blanc, 0.4) * dards * 0.9) * sm(0.15, 0.36, t) * vie;
		lueur += blanc * exp(-dot(p, p) * 1.1) * choc * 0.55 * force;
		// Sceau d'or au sol
		vec2 s = (p - vec2(0.0, SOL)) * vec2(1.0, 3.3) / (0.7 + 0.6 * sm(0.0, 0.45, t));
		float rs = length(s);
		float as = atan(s.y, s.x) + t * 0.6 * sens;
		float d = gauss(rs - 1.0, 0.022) + gauss(rs - 0.88, 0.012) + gauss(rs - 0.45, 0.016);
		d += sm(0.05, 0.0, abs(sin(as * 4.0)) * rs) * step(rs, 0.88) * step(0.45, rs) * 0.8;
		lueur += (blanc * d + or_ * exp(-rs * 1.3) * 0.40) * vie;
	} else {
		lueur += mix(or_, blanc, 0.3) * faisceau * vie * 0.10;
		vec3 r = anneau(p, vec2(0.0, SOL), vec2(1.0, 0.30) * (0.5 + 1.6 * sm(0.30, 0.9, t)));
		lueur += blanc * gauss(r.y, 0.022) * cote(r.z) * choc * 1.2;
	}
	COLOR = vec4(lueur * lisiere(p, 0.3, false), 0.0);
}
