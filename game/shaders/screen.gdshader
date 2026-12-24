shader_type canvas_item;
// The last thing over the picture: darker corners, a little film grain, and the wobble of being taken.
uniform sampler2D screen : hint_screen_texture, filter_nearest;
uniform float taken = 0.0;
uniform float grain = 0.05;
float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 q = uv - 0.5;
	uv += vec2(sin(uv.y * 24.0 + TIME * 9.0), cos(uv.x * 18.0 + TIME * 7.0)) * 0.012 * taken;
	vec3 c = texture(screen, uv).rgb;
	c.g = mix(c.g, texture(screen, uv + q * 0.03).g, taken);
	float v = smoothstep(0.95, 0.35, length(q * vec2(1.1, 1.0)));
	c *= mix(0.62, 1.0, v);
	c += (hash(floor(uv * vec2(640.0, 400.0)) + floor(TIME * 12.0)) - 0.5) * grain * (0.3 + c.g);
	c = mix(c, vec3(0.72, 1.0, 0.86) * (0.6 + 0.6 * smoothstep(0.7, 0.0, length(q))), taken * 0.55);
	COLOR = vec4(c, 1.0);
}
