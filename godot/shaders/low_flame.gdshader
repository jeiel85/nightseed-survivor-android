shader_type canvas_item;
render_mode blend_add;
// Short licks of fire over the embers. UV.y runs from the tips (0) to the wood (1).

uniform float power = 1.0;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
	float x = (UV.x - 0.5) * 2.0;
	float up = 1.0 - UV.y;
	float t = mod(TIME, 600.0);
	float n = noise(vec2(x * 3.4, up * 3.0 - t * 1.9)) * 0.65 + noise(vec2(x * 7.5 + 9.0, up * 6.0 - t * 3.1)) * 0.35;
	float height = (1.0 - x * x) * (0.42 + 0.42 * power);
	float body = height * (0.45 + 0.95 * n) - up;
	float a = smoothstep(0.0, 0.10, body) * smoothstep(0.0, 0.12, up);
	float hot = smoothstep(0.10, 0.42, body);
	vec3 c = mix(vec3(0.86, 0.20, 0.03), vec3(1.0, 0.72, 0.28), hot);
	COLOR = vec4(c * a * (0.55 + 0.35 * power), 1.0);
}
