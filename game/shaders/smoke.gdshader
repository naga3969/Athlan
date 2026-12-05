// version 0.1.0
// Fumée de cheminée (M1-9, scripts/chimney_smoke.gd) : chaque bouffée s'efface par une trame
// de Bayer plutôt que par transparence (pas de dégradé lisse, DA). L'opacité voulue arrive
// dans COLOR.a (modulation de draw_texture_rect_region).
shader_type canvas_item;

float bayer4(vec2 p) {
	ivec2 i = ivec2(mod(p, 4.0));
	int k = i.x + i.y * 4;
	float m[16] = float[](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);
	return (m[k] + 0.5) / 16.0;
}

void fragment() {
	// COLOR = couleur de la texture × modulation (opacité de la bouffée)
	if (COLOR.a < bayer4(FRAGCOORD.xy)) {
		discard;
	}
	COLOR.a = 1.0;
}
