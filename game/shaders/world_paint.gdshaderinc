// What world.gdshader and building.gdshader have in common, which is all of it but the going down.
#include "world.gdshaderinc"

void vertex() {
	world_at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	int leaf = int(UV2.x + 0.5);
	if ((leaf == 26 || leaf == 29) && world_at.y < 500.0) { // the wind, in whatever's got leaves: 26 is grass that stands up, 29 is trees
		float up = (MODEL_MATRIX * vec4(VERTEX, 1.0)).y - MODEL_MATRIX[3].y;
		float high = leaf == 26 ? smoothstep(0.02, 0.3, up) * 0.13 : smoothstep(0.3, 4.6, up) * 0.34;
		float gust = 0.45 + 0.55 * sin(TIME * 1.1 - world_at.x * 0.16 + world_at.z * 0.05);
		float own = MODEL_MATRIX[3].x * 0.7 + MODEL_MATRIX[3].z * 1.3;
		VERTEX += (inverse(MODEL_MATRIX) * vec4(vec3(0.45 + 0.55 * sin(TIME * 2.3 + own), 0.0, 0.30 * cos(TIME * 1.7 + own)) * high * (0.4 + 0.8 * gust), 0.0)).xyz;
	}
	world_n = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
#ifdef BUILDING
	drawn_y = world_at.y;
	lit_y = world_at.y;
	if (!IN_SHADOW_PASS && see_round * parted > 0.0 && !beside(UV2.x)) {
		vec3 to = pressed(world_at, world_n, UV2.x);
		if (to != world_at) {
			VERTEX = (inverse(MODEL_MATRIX) * vec4(to, 1.0)).xyz;
			NORMAL = normalize((inverse(MODEL_MATRIX) * vec4(mix(world_n, vec3(0.0, 1.0, 0.0), parted), 0.0)).xyz);
			drawn_y = cut_at();
			lit_y = tall + 0.3; // or it's in the shadow of its own tower
		}
	}
#endif
}

void fragment() {
#ifdef BUILDING
	if (!IN_SHADOW_PASS && thin > hash(floor(FRAGCOORD.xy))) discard;
	if (!IN_SHADOW_PASS && see_round * parted > 0.0 && !beside(UV2.x)) {
		if (drawn_y > cut_at() + 0.002 || gone(UV2.x)) discard;
		LIGHT_VERTEX = (VIEW_MATRIX * vec4(world_at.x, lit_y, world_at.z, 1.0)).xyz; // it's lit as it was, up there
	}
#endif
	vec3 c = pattern(int(UV2.x + 0.5), COLOR.rgb, UV);
	int kind = int(UV2.x + 0.5);
	if (kind == 6 && world_n.y > 0.7 && world_at.y > -1.0 && world_at.y < 500.0) { // and going over the grass
		vec2 cell = floor(world_at.xz * 7.0) / 7.0;
		float wave = sin(TIME * 2.4 - cell.x * 0.9 + cell.y * 0.35 + 1.6 * hash(floor(world_at.xz * 0.9)) + sin(cell.y * 0.7));
		c *= 1.0 + 0.30 * smoothstep(0.72, 1.0, wave) * step(0.35, hash(floor(world_at.xz * 9.0)));
	}
	vec2 at = (world_at.xz + world_n.xz * 0.35 - vision_rect.xy) / vision_rect.zw;
	if (snow > 0.0 && UV2.y < 0.01) { // it lies on whatever faces up, out of doors
		float lies = world_at.y > 2.3 ? 1.0 : texture(snow_mask, (world_at.xz + world_n.xz * 0.2) / vision_rect.zw).r; // half is out of doors too, only nobody's driven on it yet
		float open = step(0.25, lies);
		vec2 grit = floor(world_at.xz * 14.0);
		float lie = smoothstep(0.42, 0.62, world_n.y + (hash(grit) - 0.5) * 0.22) * open * (1.0 - dry);
		int k = int(UV2.x + 0.5);
		if (k == 7 && lies > 0.75) { // roads get driven on
			float rut = smoothstep(0.18, 0.4, abs(fract(world_at.z * 0.5 + 0.25) - 0.5));
			lie *= 0.35 + 0.6 * rut * (0.7 + 0.3 * hash(floor(world_at.xz * 1.5)));
		}
		vec3 white = vec3(0.62, 0.70, 0.86) * (0.93 + 0.09 * hash(floor(world_at.xz * 28.0)) + 0.05 * hash(floor(world_at.xz * 0.8)));
		c = mix(c, white, clamp(lie, 0.0, 1.0) * snow);
	}
	float seen = sight(at);
	float away = indoors > 0.0 && world_at.y < 500.0 ? indoors * (1.0 - at_home()) : 0.0;
	float dim = away > 0.0 ? held_back(seen) : 1.0;
	if (world_at.y > 2.62) seen = max(seen, open_sky);
	seen = max(seen, open_sky * smoothstep(0.97, 1.0, at.x)); // and past the edge of town, over the Gap
	seen = mix(seen, dim, away);
	if (world_at.y > 500.0 || world_at.y < -4.0) seen = 1.0; // portraits live far above the world, and clouds a long way under it
	c = mix(c, flash.rgb, flash.a);
	float grey = dot(c, vec3(0.3, 0.5, 0.2));
	ALBEDO = mix(vec3(grey), c, 0.35 + 0.65 * seen) * seen;
	EMISSION = c * UV2.y * seen + flash.rgb * flash.a * 0.35;
	if (kind == 27) { // a window with somebody in
		float along = abs(world_n.z) > 0.5 ? world_at.x : world_at.z;
		vec3 warm = mix(vec3(1.0, 0.50, 0.16), vec3(1.0, 0.70, 0.32), smoothstep(0.9, 2.1, world_at.y)) * (0.80 + 0.20 * step(0.5, fract(along * 7.0)));
		float on = night * power();
		ALBEDO *= 1.0 - 0.8 * on;
		EMISSION = mix(c * 0.12 * seen, warm * UV2.y * seen, on);
	} else if (kind == 28) EMISSION = c * seen * mix(0.10, 0.75, night * power());
	else if (kind == 30) EMISSION = c * UV2.y * seen * mix(0.35, 1.0, night) * power(); // neon
	fade_out(ALBEDO, EMISSION);
	ROUGHNESS = 1.0;
}
