// version 0.1.0
// Balancement au vent d'un décor souple (roseaux) : le haut du sprite oscille, le pied reste fixe.
// Le décalage est arrondi au pixel pour garder un rendu net. La phase dépend de la position
// dans le monde, pour que deux touffes voisines ne bougent pas à l'unisson.
shader_type canvas_item;

uniform float amplitude = 1.5;   // px au sommet
uniform float height = 24.0;     // hauteur du sprite au-dessus des pieds

void vertex() {
	float k = clamp(-VERTEX.y / height, 0.0, 1.0);
	vec2 world = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xy;
	float ph = world.x * 0.07 + world.y * 0.05;
	float s = sin(TIME * 1.6 + ph) * 0.7 + sin(TIME * 0.9 + ph * 1.7) * 0.3;
	VERTEX.x += round(s * amplitude * k);
}
