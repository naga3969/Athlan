// version 0.5.1
// Sol : une texture raccordable par terrain + une carte d'identifiants (1 pixel = 1 case).
// Les frontières entre terrains sont déformées par du bruit pour éviter l'effet « carrelage »,
// et la normal map du terrain est transmise aux lumières 2D.
// L'eau (water_id) est animée ici : courant (flow_map), ridules, reflets, hauts-fonds et berges mouillées.
// La terre battue (dirt_id) reçoit des ornières dans le sens du chemin, l'herbe (grass_id) un calque de fleurs.
// L'herbe ondule sous des rafales de vent qui filent vers l'est (wind_strength, M1-9).
// Les falaises (cliff_map) sont dessinées par colonne : la face de roche occupe le bas de chaque
// colonne de cases de falaise, le dessus du plateau le reste ; ombre et éboulis au pied.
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

// Terre battue et herbe
uniform int grass_id = 0;
uniform int dirt_id = 1;
uniform sampler2D detail : filter_nearest, repeat_enable;     // fleurs posées sur l'herbe (RGBA)
uniform sampler2D detail_n : filter_nearest, repeat_enable;
uniform float detail_size = 96.0;
uniform float wind_strength = 0.0;   // 0 = herbe immobile (posé par Ambience)
uniform float wind_speed = 22.0;     // vitesse des rafales, px par seconde, vers l'est
uniform vec4 dirt_rut : source_color = vec4(0.294, 0.239, 0.169, 1.0);
uniform vec4 dirt_ridge : source_color = vec4(0.494, 0.408, 0.286, 1.0);

// Falaises
uniform bool has_cliff = false;
uniform sampler2D cliff_map : filter_nearest;                // r = 1 si la case est une falaise
uniform sampler2D cliff_face : filter_nearest, repeat_enable;  // face de roche, bas = pied
uniform sampler2D cliff_face_n : filter_nearest, repeat_enable;
uniform sampler2D cliff_top : filter_nearest, repeat_enable;   // dessus du plateau
uniform sampler2D cliff_top_n : filter_nearest, repeat_enable;
uniform vec2 face_size = vec2(128.0, 64.0);
uniform float face_height = 46.0;                            // hauteur moyenne de la face (px)
uniform vec4 cliff_0 : source_color = vec4(0.16, 0.153, 0.173, 1.0);
uniform vec4 cliff_1 : source_color = vec4(0.251, 0.239, 0.239, 1.0);
uniform vec4 cliff_3 : source_color = vec4(0.463, 0.439, 0.392, 1.0);
uniform vec4 cliff_5 : source_color = vec4(0.678, 0.639, 0.549, 1.0);
uniform vec4 grass_clump : source_color = vec4(0.235, 0.29, 0.153, 1.0);
uniform vec4 grass_b : source_color = vec4(0.373, 0.42, 0.22, 1.0);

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
	// (passe de DA M1-10 : rares sur l'eau dormante, le lac en scintillait de partout)
	float thr = mix(0.7, 0.5, f.b);
	if (g > thr && shallow < 0.5) {
		col.rgb = mix(col.rgb, water_glint.rgb, g > thr + 0.08 ? 0.75 : 0.4);
	}
	// Reflet du ciel : grandes plages un peu plus claires qui glissent lentement.
	float sky = vnoise(px / 40.0 + vec2(t * 0.05, t * 0.02));
	col.rgb = mix(col.rgb, water_shallow.rgb, step(0.68, sky) * 0.18);
	col.rgb = mix(col.rgb, water_deep.rgb, step(sky, 0.25) * 0.25);
}

// Le chemin continue-t-il dans cette case ? (hors carte : non)
bool is_track(vec2 c) {
	if (c.x < 0.0 || c.y < 0.0 || c.x >= map_cells.x || c.y >= map_cells.y) {
		return false;
	}
	return int(round(texture(splat, (c + 0.5) / map_cells).r * 255.0 / 64.0)) == dirt_id;
}

// Nombre de cases de chemin à la suite dans la direction d (au plus 5).
float run(vec2 c, vec2 d) {
	float n = 0.0;
	for (int k = 1; k <= 5; k++) {
		if (!is_track(c + d * float(k))) {
			break;
		}
		n += 1.0;
	}
	return n;
}

// Ornières : deux sillons de roues (écartement ≈ 14 px) dans le sens du chemin, et une
// bande d'herbe au milieu. Le chemin est reconnu à sa forme : long dans un sens, 2 à 4 cases
// de large dans l'autre. Aux croisements et sur les petites taches de terre : pas d'ornières.
// Lumière du haut-gauche : la paroi du sillon côté haut (ou gauche) est à l'ombre, l'autre au soleil.
void ruts(vec2 px, inout vec4 col, inout vec3 nrm) {
	vec2 c = floor(px / cell);
	float u = run(c, vec2(0.0, -1.0));
	float d = run(c, vec2(0.0, 1.0));
	float l = run(c, vec2(-1.0, 0.0));
	float r = run(c, vec2(1.0, 0.0));
	float v_len = u + d + 1.0;
	float h_len = l + r + 1.0;
	float across;
	float along;
	float width;
	bool horiz;
	if (h_len >= 4.0 && v_len >= 2.0 && v_len <= 4.0 && h_len > v_len) {
		across = px.y - (c.y - u) * cell;
		width = v_len * cell;
		along = px.x;
		horiz = true;
	} else if (v_len >= 4.0 && h_len >= 2.0 && h_len <= 4.0 && v_len > h_len) {
		across = px.x - (c.x - l) * cell;
		width = h_len * cell;
		along = px.y;
		horiz = false;
	} else {
		return;
	}
	float mid = width * 0.5 + floor((vnoise(vec2(along / 41.0, 3.3)) - 0.5) * 3.0);
	// bande d'herbe entre les roues, clairsemée
	if (abs(across - mid) < 2.5 && vnoise(px / 4.0 + 11.0) > 0.45) {
		col = mix(col, texture(t0, px / tex_size), 0.85);
		return;
	}
	for (int k = 0; k < 2; k++) {
		float side = k == 0 ? -1.0 : 1.0;
		float pos = mid + side * 7.0 + floor((vnoise(vec2(along / 17.0, float(k) * 5.0)) - 0.5) * 2.5);
		float dd = across - pos;
		// le sillon s'interrompt par endroits (terre éboulée, flaque séchée)
		if (vnoise(vec2(along / 9.0, float(k) * 7.0 + 1.0)) < 0.22) {
			continue;
		}
		vec3 wall = horiz ? vec3(0.0, 1.0, 0.0) : vec3(-1.0, 0.0, 0.0);
		if (abs(dd) < 1.0) {
			col.rgb = mix(col.rgb, dirt_rut.rgb, 0.75);
			nrm = vec3(0.5, 0.5, 1.0);
		} else if (dd >= -2.0 && dd < -1.0) {
			col.rgb = mix(col.rgb, dirt_rut.rgb * 0.82, 0.8);
			nrm = normalize(vec3(-wall.x, -wall.y, 0.0) * 0.6 + vec3(0.0, 0.0, 1.0)) * 0.5 + 0.5;
		} else if (dd >= 1.0 && dd <= 2.0) {
			col.rgb = mix(col.rgb, dirt_ridge.rgb, 0.55);
			nrm = normalize(wall * 0.6 + vec3(0.0, 0.0, 1.0)) * 0.5 + 0.5;
		} else if (dd > -3.0 && dd < -2.0 && h21(px) > 0.4) {
			col.rgb = mix(col.rgb, dirt_ridge.rgb, 0.35);
		}
	}
}

// Fleurs : calque de détails, montré par grandes plages (prairie fleurie / herbe nue).
void flowers(vec2 px, inout vec4 col, inout vec3 nrm) {
	if (vnoise(px / 37.0 + 3.7) < 0.4) {
		return;
	}
	vec4 f = texture(detail, px / detail_size);
	if (f.a > 0.99) {
		col = f;
		nrm = texture(detail_n, px / detail_size).rgb;
	} else if (f.a > 0.0) {
		col.rgb = mix(col.rgb, f.rgb, f.a);
	}
}

// Rafale de vent au pixel px : 0 (calme), 1 ou 2 (herbe couchée). Des bandes irrégulières
// filent vers l'est ; leur force monte et retombe lentement. Les touffes couchées sont
// décalées d'1 ou 2 px vers l'est et montrent le revers plus clair des brins.
float gust(vec2 px) {
	if (wind_strength <= 0.0) {
		return 0.0;
	}
	vec2 p = vec2(px.x - TIME * wind_speed + px.y * 0.35, px.y);
	float n = vnoise(p / vec2(34.0, 56.0)) * 0.65 + vnoise(p / vec2(13.0, 19.0) + 7.3) * 0.35;
	float swell = vnoise(vec2(TIME * 0.08, px.y / 240.0 + px.x / 520.0));
	float g = n * (0.55 + 0.6 * swell) * wind_strength;
	return step(0.56, g) + step(0.66, g);
}

// Terre ferme : texture du terrain, assombrie en berge mouillée près de l'eau.
void land(int id, vec2 tuv, vec2 q, out vec4 col, out vec3 nrm) {
	float bend = 0.0;
	if (id == grass_id) {
		bend = gust(tuv * tex_size);
		tuv.x -= bend / tex_size;
	}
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
	vec2 px = tuv * tex_size;
	if (id == dirt_id) {
		ruts(px, col, nrm);
	} else if (id == grass_id) {
		flowers(px, col, nrm);
		col.rgb = mix(col.rgb, col.rgb * 1.1 + vec3(0.025, 0.03, 0.0), bend * 0.5);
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

// --- Falaises ---------------------------------------------------------------------

bool is_cliff(vec2 c) {
	if (c.y >= map_cells.y) {
		return false;
	}
	c = clamp(c, vec2(0.0), map_cells - 1.0);  // hors carte en haut et sur les côtés : la falaise continue
	return texture(cliff_map, (c + 0.5) / map_cells).r > 0.5;
}

// Pied de la falaise dans la colonne de pixels x, pour une case de falaise c : bas de la dernière
// case de falaise de la colonne, relevé de 0 à 3 px par un bruit (pied irrégulier).
float cliff_base(vec2 c, float x) {
	float k = 0.0;
	for (int i = 1; i <= 12; i++) {
		if (!is_cliff(c + vec2(0.0, float(i)))) {
			break;
		}
		k += 1.0;
	}
	return (c.y + k + 1.0) * cell - floor(vnoise(vec2(x / 6.0, 1.7)) * 4.0);
}

// Hauteur de la face dans la colonne x (≈ face_height ± 6 px).
float face_h(float x) {
	return face_height + floor((vnoise(vec2(x / 13.0, 5.1)) - 0.5) * 10.0) + floor(vnoise(vec2(x / 4.0, 9.3)) * 3.0);
}

// Dessine la falaise si le pixel en fait partie. Renvoie faux sinon (le sol normal prend le relais).
bool cliff(vec2 px, out vec4 col, out vec3 nrm) {
	col = vec4(0.0);
	nrm = vec3(0.5, 0.5, 1.0);
	vec2 c = floor(px / cell);
	if (!is_cliff(c)) {
		return false;
	}
	float base = cliff_base(c, px.x);
	float d = base - px.y;           // hauteur au-dessus du pied (px)
	if (d <= 0.0) {
		return false;
	}
	// Bords latéraux : la falaise s'arrête un peu avant le bord de case, de façon irrégulière.
	float fx = px.x - c.x * cell;
	bool open_l = !is_cliff(c + vec2(-1.0, 0.0));
	bool open_r = !is_cliff(c + vec2(1.0, 0.0));
	float jl = floor(vnoise(vec2(2.3, px.y / 5.0)) * 4.0);
	float jr = floor(vnoise(vec2(7.9, px.y / 5.0)) * 4.0);
	if ((open_l && fx < jl) || (open_r && fx > cell - jr)) {
		return false;
	}
	float h = face_h(px.x);
	if (d < h) {
		// Face de roche, alignée sur le pied.
		vec2 uv = vec2(px.x / face_size.x, (face_size.y - d) / face_size.y);
		col = texture(cliff_face, uv);
		nrm = texture(cliff_face_n, uv).rgb;
		// Touffes d'herbe qui débordent de l'arête sur le haut de la face.
		float lip = floor(h21(vec2(px.x, 3.0)) * 3.0) * step(0.35, vnoise(vec2(px.x / 5.0, 2.0)));
		if (h - d < lip) {
			col.rgb = mix(grass_clump.rgb, grass_b.rgb, step(h - d, 1.0) * 0.6);
		} else if (h - d < lip + 1.0) {
			col.rgb = mix(col.rgb, cliff_0.rgb, 0.5);   // ombre des touffes sur la roche
		}
		// Arête d'un ressaut : la colonne voisine avance ou recule (pied plus bas ou plus haut).
		if (!open_l && fx < 2.0) {
			float bl = cliff_base(c + vec2(-1.0, 0.0), px.x - fx - 1.0);
			if (bl < base - 2.0) {
				col.rgb = mix(col.rgb, cliff_5.rgb, 0.5);   // on avance : arête gauche au soleil
			}
		}
		if (!open_r && fx > cell - 5.0) {
			float br = cliff_base(c + vec2(1.0, 0.0), px.x - fx + cell);
			if (br > base + 2.0) {
				col.rgb = mix(col.rgb, cliff_0.rgb, 0.45);  // la voisine avance : ombre sur nous
			}
		}
	} else {
		// Dessus du plateau ; arête claire au bord de la face.
		col = texture(cliff_top, px / tex_size);
		nrm = texture(cliff_top_n, px / tex_size).rgb;
		if (d - h < 1.0) {
			col.rgb = mix(col.rgb, cliff_5.rgb, 0.55);
		} else if (d - h < 2.0) {
			col.rgb = mix(col.rgb, cliff_3.rgb, 0.4);
		}
		// Bord nord du plateau (rare : le plateau ne touche pas le haut de la carte) : ligne sombre.
		if (!is_cliff(c + vec2(0.0, -1.0)) && px.y - c.y * cell < 2.0) {
			col.rgb = mix(col.rgb, cliff_0.rgb, 0.6);
		}
	}
	// Côtés : flanc gauche au soleil, flanc droit à l'ombre (lumière du haut-gauche).
	if (open_l && fx < jl + 3.0) {
		col.rgb = mix(col.rgb, fx < jl + 1.0 ? cliff_5.rgb : cliff_3.rgb, 0.55);
		nrm = vec3(0.2, 0.5, 0.85);
	}
	if (open_r && fx > cell - jr - 4.0) {
		col.rgb = mix(col.rgb, fx > cell - jr - 1.0 ? cliff_0.rgb : cliff_1.rgb, 0.6);
		nrm = vec3(0.8, 0.5, 0.85);
	}
	return true;
}

// Au pied de la falaise (et du côté droit, à l'ombre) : sol assombri et cailloux tombés.
void cliff_foot(vec2 px, inout vec4 col) {
	vec2 c = floor(px / cell);
	for (int i = 0; i <= 1; i++) {
		vec2 cc = c - vec2(0.0, float(i));
		if (!is_cliff(cc) || is_cliff(cc + vec2(0.0, 1.0))) {
			continue;
		}
		float dist = px.y - cliff_base(cc, px.x);
		if (dist > 0.0 && dist < 8.0) {
			col.rgb = mix(col.rgb, cliff_0.rgb, dist < 2.0 ? 0.55 : (dist < 5.0 ? 0.35 : 0.15));
			if (h21(px) > 0.86 - dist * 0.02 && dist < 6.0) {
				col.rgb = mix(cliff_3.rgb, cliff_1.rgb, step(0.5, h21(px + 7.0)));
			}
		}
	}
	// Ombre portée à droite d'un flanc de falaise.
	if (!is_cliff(c) && is_cliff(c + vec2(-1.0, 0.0))) {
		float fx = px.x - c.x * cell;
		if (fx < 6.0 - floor(vnoise(vec2(px.y / 4.0, 3.0)) * 3.0)) {
			col.rgb = mix(col.rgb, cliff_0.rgb, 0.35);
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
	if (!(has_cliff && cliff(px, col, nrm))) {
		if (id == water_id) {
			water(px, q, col, nrm);
		} else {
			land(id, tuv, q, col, nrm);
		}
		if (has_cliff) {
			cliff_foot(px, col);
		}
	}
	COLOR = col;
	NORMAL_MAP = nrm;
}
