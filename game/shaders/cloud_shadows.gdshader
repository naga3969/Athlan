// version 0.1.0
// Ombres de nuages (M1-9) : la carte de densité fx/clouds.png, agrandie et poussée par le vent,
// est projetée sur toute la carte en ombre froide (shadow_tint), à bord tramé (Bayer 4 × 4).
// Deux couches à des échelles et vitesses différentes évitent que le motif se répète à l'œil.
// strength vaut 0 la nuit (posé par Ambience selon la lumière du jour).
shader_type canvas_item;
render_mode unshaded;

uniform sampler2D clouds : filter_linear, repeat_enable;
uniform vec4 tint : source_color = vec4(0.141, 0.114, 0.227, 1.0);
uniform float strength = 0.0;      // opacité de l'ombre (0 = pas d'ombre)
uniform vec2 wind = vec2(7.0, 2.5); // px par seconde
uniform float scale = 6.0;          // agrandissement de la carte de densité
uniform float cover = 0.5;          // seuil de densité : plus haut = moins de nuages
uniform vec2 size_px = vec2(1600.0, 800.0);
uniform float tex_size = 128.0;

float bayer4(vec2 p) {
	ivec2 i = ivec2(mod(p, 4.0));
	int k = i.x + i.y * 4;
	float m[16] = float[](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);
	return (m[k] + 0.5) / 16.0;
}

void fragment() {
	if (strength <= 0.0) {
		discard;
	}
	vec2 px = floor(UV * size_px) + 0.5;
	vec2 p1 = (px - wind * TIME) / (tex_size * scale);
	vec2 p2 = (vec2(px.y, -px.x) * 1.37 + 311.0 - wind.yx * vec2(1.0, -1.0) * TIME * 1.37) / (tex_size * scale);
	float d = texture(clouds, p1).a * 0.72 + texture(clouds, p2).a * 0.28;
	float b = bayer4(px);
	// cœur de l'ombre plein, bord de 2 paliers tramés
	float core = step(cover, d + (b - 0.5) * 0.12);
	float edge = step(cover - 0.07, d + (b - 0.5) * 0.12);
	float a = max(core, edge * 0.5) * strength;
	if (a <= 0.0) {
		discard;
	}
	COLOR = vec4(tint.rgb, a);
}
