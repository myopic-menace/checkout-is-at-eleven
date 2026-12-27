// The one material every solid thing in the game wears. Vertex colour gives the paint, UV gives
// metres across the surface, UV2.x picks a drawn pattern and UV2.y makes it glow.
global uniform sampler2D vision_a : filter_linear, repeat_disable;
global uniform sampler2D vision_b : filter_linear, repeat_disable;
global uniform float vision_mix;
global uniform vec4 vision_rect;
global uniform vec3 player_at;
global uniform float open_sky;
global uniform sampler2D snow_mask : filter_nearest, repeat_disable;
global uniform float snow;
global uniform float indoors; // 1 while you're in a building, and in between on the way through the door
global uniform vec4 home_rect; // that building: x, z, and the far corner
global uniform float night; // how dark it is out
global uniform vec3 plugs; // how much of the electricity there is, by thirds of the town
global uniform vec2 peek; // the least and the most of the outside there is to see from indoors
global uniform vec4 far_off; // the dark past the edge of the map, and whether things fade into it
instance uniform float dry = 0.0; // people shake it off
instance uniform vec4 flash : source_color = vec4(0.0);
varying vec3 world_at;
varying vec3 world_n;

float hash(vec2 p) {
	p = fract(p * vec2(0.1031, 0.1030) + 0.137);
	p += dot(p, p.yx + 33.33);
	return fract((p.x + p.y) * p.y * 7.31);
}

// 1 for what's in the building you're in, however high up. The outside of its walls doesn't count.
float at_home() {
	vec2 p = world_at.xz + world_n.xz * 0.2;
	float edge = world_at.y > 0.03 ? 0.12 : 0.0; // the tops of the walls, but none of the grass
	return step(home_rect.x - edge, p.x) * step(home_rect.y - edge, p.y) * step(p.x, home_rect.z + edge) * step(p.y, home_rect.w + edge);
}

// From inside, the outside is held back: a little of it through the window, close by, and the rest only just there.
float held_back(float sees) {
	float near = 1.0 - smoothstep(3.5, 11.0, length(world_at.xz - player_at.xz));
	return mix(peek.x, peek.y, smoothstep(0.45, 1.0, sees) * near);
}

vec3 pattern(int k, vec3 c, vec2 uv) {
	c = pow(c, vec3(1.75)); // paint is picked by eye, light is not
	vec2 t = floor(uv * 28.0); // little squares, 28 to the metre
	float n = hash(t);
	float big = hash(floor(uv * 2.0));
	if (k == 1) { // floorboards
		float row = floor(uv.y * 5.0);
		float x = uv.x + hash(vec2(row, 3.0)) * 3.0;
		float board = hash(vec2(row, floor(x / 1.7)));
		c *= 0.86 + board * 0.22 + (hash(vec2(t.x * 0.13 + row, row * 7.0)) - 0.5) * 0.10;
		if (fract(uv.y * 5.0) < 0.12 || fract(x / 1.7) < 0.02) c *= 0.66;
	} else if (k == 2) { // bricks
		float row = floor(uv.y * 7.0);
		float x = uv.x * 3.0 + mod(row, 2.0) * 0.5;
		c *= 0.84 + hash(vec2(floor(x), row)) * 0.3;
		if (fract(uv.y * 7.0) < 0.16 || fract(x) < 0.07) c = mix(c, vec3(0.42, 0.40, 0.38), 0.6);
	} else if (k == 3) { // roof shingles
		float row = floor(uv.y * 4.0);
		float x = uv.x * 3.0 + mod(row, 2.0) * 0.5;
		c *= 0.80 + hash(vec2(floor(x), row)) * 0.3;
		c *= 0.72 + 0.42 * fract(uv.y * 4.0);
		if (fract(x) < 0.08) c *= 0.75;
	} else if (k == 4) { // carpet
		c *= 0.86 + n * 0.24;
		if (big > 0.93) c *= 0.9;
	} else if (k == 5) { // checked tiles
		vec2 q = floor(uv * 2.0);
		c = mod(q.x + q.y, 2.0) < 1.0 ? c : c * 0.62;
		vec2 f = fract(uv * 2.0);
		if (f.x < 0.05 || f.y < 0.05) c *= 0.8;
		c *= 0.95 + n * 0.08;
	} else if (k == 6 || k == 29) { // grass, and leaves, which the wind gets into
		float g = hash(floor(uv * 9.0));
		c *= 0.80 + n * 0.22 + g * 0.16;
		if (hash(floor(uv * 0.7)) > 0.6) c *= vec3(1.06, 1.0, 0.86);
		if (n > 0.985) c *= 1.35;
	} else if (k == 7) { // asphalt
		c *= 0.84 + n * 0.26;
		if (hash(floor(uv * 1.3)) > 0.86) c *= 0.88;
	} else if (k == 8) { // striped wallpaper
		float s = fract(uv.x * 3.0);
		if (s < 0.5) c *= 0.90;
		if (s < 0.06 || abs(s - 0.5) < 0.03) c *= 1.12;
		c *= 0.97 + n * 0.05;
		if (uv.y < 0.14) c = vec3(0.50, 0.44, 0.36) * (0.9 + n * 0.1);
	} else if (k == 9) { // house siding
		float f = fract(uv.y * 5.0);
		c *= 0.86 + f * 0.2;
		if (f < 0.12) c *= 0.7;
		c *= 0.95 + n * 0.07;
	} else if (k == 10) { // ship panels
		vec2 q = uv * vec2(1.0, 1.0);
		vec2 f = fract(q);
		c *= 0.90 + hash(floor(q)) * 0.14;
		if (f.x < 0.035 || f.y < 0.035) c *= 0.55;
		if (length(abs(f - 0.5) - 0.42) < 0.03) c *= 1.35;
	} else if (k == 11) { // living, squashy floor of the Vleem
		vec2 q = uv * 1.6;
		float d = 9.0; float d2 = 9.0;
		for (int i = -1; i <= 1; i++) for (int j = -1; j <= 1; j++) {
			vec2 g = floor(q) + vec2(float(i), float(j));
			float e = length(q - g - vec2(hash(g), hash(g + 7.7)));
			if (e < d) { d2 = d; d = e; } else if (e < d2) d2 = e;
		}
		c *= 0.78 + smoothstep(0.0, 0.25, d2 - d) * 0.3;
		c *= 0.95 + n * 0.08;
	} else if (k == 12) { // bare earth
		c *= 0.76 + n * 0.3 + hash(floor(uv * 5.0)) * 0.14;
		if (n > 0.97) c *= 1.3;
	} else if (k == 13) { // concrete, stained
		c *= 0.88 + n * 0.12 + (hash(floor(uv * 4.0)) - 0.5) * 0.06;
		if (big > 0.88) c *= 0.88;
	} else if (k == 14) { // small square tiles
		vec2 f = fract(uv * 4.0);
		c *= 0.93 + hash(floor(uv * 4.0)) * 0.12;
		if (f.x < 0.1 || f.y < 0.1) c *= 0.75;
	} else if (k == 15) { // cloth
		c *= 0.92 + (mod(t.x + t.y, 2.0)) * 0.07 + n * 0.05;
	} else if (k == 16) { // tartan
		vec2 f = fract(uv * 3.0);
		if (f.x < 0.3) c *= 0.72;
		if (f.y < 0.3) c *= 0.78;
		if (abs(f.x - 0.65) < 0.05 || abs(f.y - 0.65) < 0.05) c *= 1.5;
	} else if (k == 17) { // wood panelling, upright
		float x = floor(uv.x * 5.0);
		c *= 0.84 + hash(vec2(x, 4.0)) * 0.2 + (hash(vec2(x, floor(uv.y * 7.0))) - 0.5) * 0.08;
		if (fract(uv.x * 5.0) < 0.1) c *= 0.55;
	} else if (k == 18) { // cow
		vec2 q = uv * 1.7;
		float s = hash(floor(q)) * 0.5 + hash(floor(q * 2.0)) * 0.5;
		c = s > 0.56 ? vec3(0.13, 0.11, 0.11) : c;
	} else if (k == 19) { // water
		c *= 0.85 + 0.25 * hash(floor(uv * 6.0 + vec2(TIME * 0.7, sin(TIME) * 0.4)));
	} else if (k == 28) { // water with the sun in it
		vec2 a = floor(uv * 16.0) / 16.0 * 3.1;
		float t2 = TIME * 0.9;
		for (int i = 0; i < 3; i++) a += vec2(sin(a.y * 1.4 + t2 + float(i) * 2.1), cos(a.x * 1.2 - t2 * 0.8 + float(i))) * 0.55;
		float line = smoothstep(0.84, 0.99, 1.0 - abs(sin(a.x) * cos(a.y * 0.9)));
		c *= 0.80 + 0.16 * sin(a.x * 0.5) + 0.08 * hash(floor(uv * 6.0));
		c = mix(c, vec3(0.78, 0.97, 0.95), line * 0.40);
	} else {
		c *= 0.96 + n * 0.06;
	}
	return c;
}

float power() { return world_at.x < 44.0 ? plugs.x : world_at.x < 77.0 ? plugs.y : plugs.z; }

// Past the edge of the map things go off into the dark.
void fade_out(inout vec3 paint, inout vec3 light) {
	vec2 past = max(vision_rect.xy - world_at.xz, world_at.xz - vision_rect.xy - vision_rect.zw);
	float left = 1.0 - clamp(length(max(past, vec2(0.0))) / 12.5, 0.0, 1.0);
	float gone = (1.0 - left * left) * far_off.a; // quick at first, so that the edge can be told
	paint *= 1.0 - gone;
	light = mix(light, far_off.rgb, gone);
}

// How well he can see a spot. Four looks a little apart, so that the edges don't come out as stairs.
float sight(vec2 at) {
	vec2 o = 0.22 / vision_rect.zw;
	float a = texture(vision_a, at + o).r + texture(vision_a, at - o).r + texture(vision_a, at + vec2(o.x, -o.y)).r + texture(vision_a, at + vec2(-o.x, o.y)).r;
	float b = texture(vision_b, at + o).r + texture(vision_b, at - o).r + texture(vision_b, at + vec2(o.x, -o.y)).r + texture(vision_b, at + vec2(-o.x, o.y)).r;
	return mix(a, b, vision_mix) * 0.25;
}

#ifdef BUILDING
global uniform float see_round; // 1 when you're out of doors
instance uniform vec4 stands = vec4(0.0); // the building: x, z, and the far corner
instance uniform float parted = 0.0; // 1 when it's down, and in between on the way
instance uniform float tall = 3.0; // how high it goes when it isn't
instance uniform float thin = 0.0; // how much of all of it's left out: a lamp post in front of whoever's talking
instance uniform float loose = 0.0; // 1 for what's been put on a roof
varying float drawn_y; // how high up this bit is just now. world_at is where it belongs
varying float lit_y; // and how high up the light finds it

const float LOW = 0.7; // Place.LOW

float cut_at() { return mix(tall, LOW, parted); }

// A building that's in the way goes down like a lift. Its walls end where the top of it has got to, and whatever faces up, its roof
// first of all, comes down and lies flat on them, so there's never a hole to look into. What was higher stays a hair higher, or it'd flicker.
// What only stands on the roof, a chimney or a clock tower, rides down on it and then isn't there: it'd be a patch in the middle of it.
bool gone(float pattern) { return parted > 0.97 && (loose > 0.5 || abs(fract(pattern) - 0.25) < 0.1); }
// What's in the yard beside it has nothing to do with it (Kit.Mesher.yard).
bool beside(float pattern) { return abs(fract(pattern) - 0.75) < 0.1; }

vec3 pressed(vec3 at, vec3 n, float pattern) {
	float cut = cut_at();
	if (at.y <= cut || n.y < 0.3 || gone(pattern)) return at;
	at.y = cut + (at.y - cut) * 0.004;
	vec2 in_ = clamp(at.xz, stands.xy - 0.08, stands.zw + 0.08); // the eaves and porch roofs go in: you can stand by the wall, and the front stays hidden
	vec2 by = abs(at.xz - in_);
	if (max(by.x, by.y) < 9.0) at.xz = mix(at.xz, in_, parted);
	return at;
}
#endif
