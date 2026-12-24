shader_type spatial;
render_mode unshaded, cull_disabled, depth_test_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// Dark outlines and light creases on the small picture, so that models read like drawn sprites.
uniform sampler2D screen : hint_screen_texture, filter_nearest;
uniform sampler2D depths : hint_depth_texture, filter_nearest;
uniform sampler2D normals : hint_normal_roughness_texture, filter_nearest;
uniform float strength = 0.5;
global uniform vec4 far_off;
void vertex() { POSITION = vec4(VERTEX.xy, 1.0, 1.0); }
float far(vec2 uv, mat4 inv) {
	vec4 v = inv * vec4(uv * 2.0 - 1.0, texture(depths, uv).r, 1.0);
	return -v.z / v.w;
}
void fragment() {
	vec2 p = 1.0 / VIEWPORT_SIZE;
	float d = far(SCREEN_UV, INV_PROJECTION_MATRIX);
	vec3 n = texture(normals, SCREEN_UV).xyz * 2.0 - 1.0;
	float edge = 0.0; float crease = 0.0;
	vec2 o[4] = {vec2(p.x, 0.0), vec2(-p.x, 0.0), vec2(0.0, p.y), vec2(0.0, -p.y)};
	for (int i = 0; i < 4; i++) {
		float e = far(SCREEN_UV + o[i], INV_PROJECTION_MATRIX) - d;
		edge += smoothstep(0.25, 0.6, e);
		vec3 m = texture(normals, SCREEN_UV + o[i]).xyz * 2.0 - 1.0;
		if (abs(e) < 0.15) crease += step(0.35, 1.0 - dot(n, m)) * step(dot(m, vec3(0.3, 0.8, 0.4)), dot(n, vec3(0.3, 0.8, 0.4)));
	}
	vec3 c = texture(screen, SCREEN_UV).rgb;
	if (distance(c, far_off.rgb) < 0.012) edge = 0.0; // out where everything's gone dark there's nothing to draw round
	c *= 1.0 - clamp(edge, 0.0, 1.0) * strength;
	c *= 1.0 + clamp(crease, 0.0, 1.0) * 0.16 * step(edge, 0.1);
	ALBEDO = c;
}
