shader_type spatial;
render_mode unshaded, depth_test_disabled, depth_draw_never, shadows_disabled, fog_disabled, cull_back;
stencil_mode read, write, compare_not_equal, 1; // one coat, however many parts overlap
// You, when you're behind something: a dark shape with a pale line round it, and whatever's in front stays whole.
// Behind a pole or a fence, most of you still shows, so there's nothing to add.
uniform sampler2D depths : hint_depth_texture, filter_nearest;
global uniform vec3 player_at;
uniform vec4 paint : source_color = vec4(0.03, 0.05, 0.06, 0.5);
uniform float grow = 0.0; // the line round it is the same again, a little bigger

// how much nearer than `z` the picture is at that spot
float ahead(vec2 uv, float z, mat4 inv) {
	vec4 v = inv * vec4(uv * 2.0 - 1.0, texture(depths, uv).r, 1.0);
	return v.z / v.w - z;
}

void vertex() { VERTEX += NORMAL * grow; }

void fragment() {
	if (ahead(SCREEN_UV, VERTEX.z, INV_PROJECTION_MATRIX) < 0.6) discard;
	float n = 0.0;
	vec3 mid = (VIEW_MATRIX * vec4(player_at, 1.0)).xyz;
	vec3 up = (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz;
	for (int i = 0; i < 5; i++) for (int j = -1; j <= 1; j++) {
		vec3 p = mid + up * (0.2 + float(i) * 0.36) + vec3(float(j) * 0.2, 0.0, 0.0);
		vec4 q = PROJECTION_MATRIX * vec4(p, 1.0);
		n += step(0.6, ahead(q.xy / q.w * 0.5 + 0.5, p.z, INV_PROJECTION_MATRIX));
	}
	ALBEDO = paint.rgb;
	ALPHA = smoothstep(5.5, 9.0, n) * paint.a;
}
