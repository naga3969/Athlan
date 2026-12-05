// version 0.2.0
// Sol : une texture raccordable par terrain + une carte d'identifiants (1 pixel = 1 case).
// Les frontières entre terrains sont déformées par du bruit pour éviter l'effet « carrelage »,
// et la normal map du terrain est transmise aux lumières 2D.
// L'eau (water_id) est animée ici : courant (flow_map), ridules, reflets, hauts-fonds et berges mouillées.
shader_type canvas_item;

uniform sampler2D splat : filter_nearest;
uniform vec2 map_cells = vec2(40.0, 23.0);
uniform float cell = 16.0;
uniform float tex_size = 128.0;
uniform float edge_wobble = 15.0;

uniform sampler2D t0 : filter_nearest, repeat_enable;
uniform sampler2D n0 : filter_nearest, repeat_enable;
uniform sampler2D t1 : filter_nearest, repeat_enable;
uniform sampler2D n1 : filter_nearest, repeat_enable;
uniform sampler2D t2 : filter_nearest, repeat_enable;
uniform sampler2D n2 : filter_nearest, repeat_enable;
uniform sampler2D t3 : filter_nearest, repeat_enable;
uniform sampler2D n3 : filter_nearest, repeat_enable;

// Eau
uniform int water_id = 3;
uniform sampler2D flow_map : filter_linear;   // rg = sens du courant, b = eau courante, a = eau
uniform float flow_speed = 14.0;              // px par seconde
uniform vec4 water_deep : source_color = vec4(0.145, 0.227, 0.267, 1.0);
uniform vec4 water_shallow : source_color = vec4(0.357, 0.471, 0.392, 1.0);
uniform vec4 water_glint : source_color = vec4(0.725, 0.796, 0.741, 1.0);
uniform vec4 bank_wet : source_color = vec4(0.231, 0.212, 0.161, 1.0);

float h21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = h21(i);
	float b = h21(i + vec2(1.0, 0.0));
	float c = h21(i + vec2(0.0, 1.0));
	float d = h21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

int terrain_at(vec2 px) {
	vec2 c = clamp(floor(px / cell), vec2(0.0), map_cells - 1.0);
	return int(round(texture(splat, (c + 0.5) / map_cells).r * 255.0 / 64.0));
}

// Nombre de points d'un anneau de rayon r (8 points) qui sont de l'eau (want = true)
// ou de la terre (want = false). Sert à mesurer la proximité de la berge.
float ring(vec2 q, float r, bool want) {
	float n = 0.0;
	for (int k = 0; k < 8; k++) {
		float a = float(k) * 0.7853982;
		bool w = terrain_at(q + vec2(cos(a), sin(a)) * r) == water_id;
		n += (w == want) ? 1.0 : 0.0;
	}
	return n;
}

// Eau animée : deux couches décalées le long du courant, fondues en alternance (flow map
// classique), plus une dérive lente pour que l'eau dormante frémisse aussi.
void water(vec2 px, vec2 q, out vec4 col, out vec3 nrm) {
	vec4 f = texture(flow_map, q / (map_cells * cell));
	vec2 dir = f.rg * 2.0 - 1.0;
	float t = TIME;
	float ph0 = fract(t * 0.18);
	float ph1 = fract(t * 0.18 + 0.5);
	float w1 = abs(ph0 * 2.0 - 1.0);
	vec2 drift = vec2(t * 2.0, t * 0.7);
	vec2 o0 = floor(dir * flow_speed * ph0 / 0.18 + drift);
	vec2 o1 = floor(dir * flow_speed * ph1 / 0.18 - drift.yx + vec2(41.0, 23.0));
	vec2 uv0 = (px - o0) / tex_size;
	vec2 uv1 = (px - o1) / tex_size;
	col = mix(texture(t3, uv0), texture(t3, uv1), w1);
	nrm = normalize(mix(texture(n3, uv0).rgb, texture(n3, uv1).rgb, w1) * 2.0 - 1.0) * 0.5 + 0.5;

	// Hauts-fonds : plus clair et moins profond près de la berge, en 2 paliers.
	float land2 = ring(q, 2.5, false);
	float land5 = ring(q, 5.5, false);
	float shallow = land5 > 0.0 ? (land2 > 0.0 ? 0.7 : 0.35) : 0.0;
	col.rgb = mix(col.rgb, water_shallow.rgb, shallow);
	// Liseré clair qui frémit au ras de la berge.
	float lap = step(0.55, vnoise(px / 3.0 + vec2(t * 1.3, -t)));
	if (land2 > 1.0 && lap > 0.5) {
		col.rgb = mix(col.rgb, water_glint.rgb, 0.45);
	}
	// Reflets : quelques éclats qui naissent et meurent, plus nombreux sur l'eau courante.
	// Éclats en tirets horizontaux (3 × 1 px), emportés par le courant.
	vec2 gp = floor((px - dir * f.b * flow_speed * t) / vec2(3.0, 1.0));
	float g = vnoise(gp * vec2(0.45, 0.3) + vec2(t * 0.9, t * 0.4)) * vnoise(gp * vec2(0.31, 0.2) - vec2(t * 0.5, t * 1.1) + 7.0);
	float thr = mix(0.62, 0.5, f.b);
	if (g > thr && shallow < 0.5) {
		col.rgb = mix(col.rgb, water_glint.rgb, g > thr + 0.08 ? 0.75 : 0.4);
	}
	// Reflet du ciel : grandes plages un peu plus claires qui glissent lentement.
	float sky = vnoise(px / 40.0 + vec2(t * 0.05, t * 0.02));
	col.rgb = mix(col.rgb, water_shallow.rgb, step(0.68, sky) * 0.18);
	col.rgb = mix(col.rgb, water_deep.rgb, step(sky, 0.25) * 0.25);
}

// Terre ferme : texture du terrain, assombrie en berge mouillée près de l'eau.
void land(int id, vec2 tuv, vec2 q, out vec4 col, out vec3 nrm) {
	if (id == 0) {
		col = texture(t0, tuv);
		nrm = texture(n0, tuv).rgb;
	} else if (id == 1) {
		col = texture(t1, tuv);
		nrm = texture(n1, tuv).rgb;
	} else {
		col = texture(t2, tuv);
		nrm = texture(n2, tuv).rgb;
	}
	// Berge mouillée : la terre qui touche l'eau est plus sombre, en 2 paliers.
	// (test rapide d'abord : la flow map filtrée n'est non nulle qu'à moins d'une case de l'eau)
	if (texture(flow_map, q / (map_cells * cell)).a > 0.0) {
		if (ring(q, 3.0, true) > 0.0) {
			col.rgb = mix(col.rgb, bank_wet.rgb, 0.55);
		} else if (ring(q, 6.0, true) > 0.0) {
			col.rgb = mix(col.rgb, bank_wet.rgb, 0.25);
		}
	}
}

void fragment() {
	vec2 px = floor(UV * map_cells * cell) + 0.5;
	vec2 wob = vec2(vnoise(px / 11.0), vnoise(px / 11.0 + 17.3)) - 0.5
		+ (vec2(vnoise(px / 4.0 + 5.1), vnoise(px / 4.0 + 9.7)) - 0.5) * 0.35;
	vec2 grain = vec2(h21(floor(px / 2.0)), h21(floor(px / 2.0) + 3.1)) - 0.5;
	vec2 q = px + wob * edge_wobble + grain * 3.0;
	int id = terrain_at(q);
	vec2 tuv = px / tex_size;
	vec4 col;
	vec3 nrm;
	if (id == water_id) {
		water(px, q, col, nrm);
	} else {
		land(id, tuv, q, col, nrm);
	}
	COLOR = col;
	NORMAL_MAP = nrm;
}
