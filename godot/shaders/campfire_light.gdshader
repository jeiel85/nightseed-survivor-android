shader_type canvas_item;
// The only light on the title screen: everything fades into the dark away from the fire.

uniform vec2 fire = vec2(0.0);
uniform float reach = 430.0;
uniform float power = 1.0;

varying vec2 at;

void vertex() {
	at = VERTEX;
}

void fragment() {
	float r = length((at - fire) / vec2(1.0, 0.86)) / reach;
	float lit = pow(clamp(1.0 - r, 0.0, 1.0), 1.6) * 1.7 * power + 0.07 * clamp(1.0 - r * 0.55, 0.0, 1.0);
	COLOR.rgb *= vec3(1.25, 0.86, 0.58) * min(lit, 1.05) + vec3(0.016, 0.019, 0.04);
}
