shader_type canvas_item;
// 휘두른 자국. 원래 그림(하늘색~흰색)의 밝기는 두고 색만 바꾼다. rainbow면 자국을 따라 무지개가 흐른다.
uniform vec4 glow : source_color = vec4(0.02, 0.75, 0.96, 1.0);
uniform float amount = 0.0;
uniform float rainbow = 0.0;
vec3 hue(float h) { return clamp(abs(fract(h + vec3(0.0, 0.667, 0.333)) * 6.0 - 3.0) - 1.0, 0.0, 1.0); }
void fragment() {
	float dark = 1.0 - smoothstep(0.1, 0.4, max(COLOR.r, max(COLOR.g, COLOR.b)));
	vec3 tint = mix(glow.rgb, hue(UV.y * 1.1 - TIME * 0.7), rainbow);
	vec3 painted = mix(tint, vec3(1.0), smoothstep(0.0, 1.0, COLOR.r));
	COLOR.rgb = mix(COLOR.rgb, painted, amount * (1.0 - dark));
}
