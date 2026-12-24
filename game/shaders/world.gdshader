shader_type spatial;
render_mode cull_back, specular_disabled;

#include "world.gdshaderinc"

void vertex() {
	world_at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_n = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec3 c = pattern(int(UV2.x + 0.5), COLOR.rgb, UV);
#ifdef SEE_THROUGH
	// melt a hole where a wall, roof or tree would hide the player
	if (!IN_SHADOW_PASS && peek > 0.01) {
		vec3 p = (VIEW_MATRIX * vec4(player_at + vec3(0.0, 0.8, 0.0), 1.0)).xyz;
		float d = length(VERTEX.xy - p.xy);
		vec2 px = floor(FRAGCOORD.xy);
		float dither = mod(px.x + px.y * 2.0, 5.0) / 5.0;
		if (VERTEX.z > p.z + 0.7 && world_at.y > 0.25 && d < (1.5 + dither * 0.9) * peek) discard;
	}
#endif
	vec2 at = (world_at.xz + world_n.xz * 0.35 - vision_rect.xy) / vision_rect.zw;
	if (snow > 0.0 && UV2.y < 0.01) { // it lies on whatever faces up, out of doors
		float open = world_at.y > 2.3 ? 1.0 : texture(snow_mask, (world_at.xz + world_n.xz * 0.2) / vision_rect.zw).r;
		vec2 grit = floor(world_at.xz * 14.0);
		float lie = smoothstep(0.42, 0.62, world_n.y + (hash(grit) - 0.5) * 0.22) * open * (1.0 - dry);
		int k = int(UV2.x + 0.5);
		if (k == 7) { // roads get driven on
			float rut = smoothstep(0.18, 0.4, abs(fract(world_at.z * 0.5 + 0.25) - 0.5));
			lie *= 0.35 + 0.6 * rut * (0.7 + 0.3 * hash(floor(world_at.xz * 1.5)));
		}
		vec3 white = vec3(0.62, 0.70, 0.86) * (0.93 + 0.09 * hash(floor(world_at.xz * 28.0)) + 0.05 * hash(floor(world_at.xz * 0.8)));
		c = mix(c, white, clamp(lie, 0.0, 1.0) * snow);
	}
	float seen = sight(at);
	if (world_at.y > 2.62) seen = max(seen, open_sky);
	if (world_at.y > 500.0) seen = 1.0; // portraits live far above the world
	c = mix(c, flash.rgb, flash.a);
	float grey = dot(c, vec3(0.3, 0.5, 0.2));
	ALBEDO = mix(vec3(grey), c, 0.35 + 0.65 * seen) * seen;
	EMISSION = c * UV2.y * seen + flash.rgb * flash.a * 0.35;
	fade_out(ALBEDO, EMISSION);
	ROUGHNESS = 1.0;
}
