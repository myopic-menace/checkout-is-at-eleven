// What world.gdshader and building.gdshader have in common, which is all of it but the hole.
#include "world.gdshaderinc"

void vertex() {
	world_at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_n = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
#ifdef BUILDING
	if (!IN_SHADOW_PASS && max(thin, in_the_way((INV_VIEW_MATRIX * vec4(0.0, 0.0, -1.0, 0.0)).xyz, int(UV2.x + 0.5))) > hash(floor(FRAGCOORD.xy))) discard;
#endif
	vec3 c = pattern(int(UV2.x + 0.5), COLOR.rgb, UV);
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
	fade_out(ALBEDO, EMISSION);
	ROUGHNESS = 1.0;
}
