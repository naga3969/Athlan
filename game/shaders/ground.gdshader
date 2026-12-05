// version 0.1.0
// Sol : une texture raccordable par terrain + une carte d'identifiants (1 pixel = 1 case).
// Les frontières entre terrains sont déformées par du bruit pour éviter l'effet « carrelage »,
// et la normal map du terrain est transmise aux lumières 2D.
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

void fragment() {
	vec2 px = floor(UV * map_cells * cell) + 0.5;
	vec2 wob = vec2(vnoise(px / 11.0), vnoise(px / 11.0 + 17.3)) - 0.5
		+ (vec2(vnoise(px / 4.0 + 5.1), vnoise(px / 4.0 + 9.7)) - 0.5) * 0.35;
	vec2 grain = vec2(h21(floor(px / 2.0)), h21(floor(px / 2.0) + 3.1)) - 0.5;
	int id = terrain_at(px + wob * edge_wobble + grain * 3.0);
	vec2 tuv = px / tex_size;
	vec4 col;
	vec3 nrm;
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
	COLOR = col;
	NORMAL_MAP = nrm;
}
