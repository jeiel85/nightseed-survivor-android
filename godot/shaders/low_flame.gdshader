shader_type canvas_item;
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
	float up = 1.0 - UV.y;
	float t = mod(TIME, 600.0);
	float x = (UV.x - 0.5) * 2.0;
	x += (noise(vec2(up * 2.6 - t * 1.7, 3.0)) - 0.5) * 0.75 * up;
	float tongue = noise(vec2(x * 3.6 + 20.0, t * 0.9));
	float detail = noise(vec2(x * 5.5 + 7.0, up * 3.2 - t * 2.4));
	float height = (1.0 - pow(abs(x), 1.6)) * (0.28 + 0.62 * tongue) * (0.55 + 0.45 * power);
	float body = height * (0.72 + 0.56 * detail) - up * 0.92;
	float a = smoothstep(0.0, 0.035, body) * smoothstep(0.0, 0.18, up);
	vec3 c = mix(vec3(0.62, 0.10, 0.02), vec3(0.98, 0.42, 0.08), smoothstep(0.0, 0.09, body));
	c = mix(c, vec3(1.0, 0.78, 0.38), smoothstep(0.20, 0.46, body));
	COLOR = vec4(c, a * 0.92);
}
