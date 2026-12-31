shader_type canvas_item;
// 방을 옮길 때 화면이 눈처럼 감겼다 떠진다. open 1 = 활짝, 0 = 감음
uniform float open : hint_range(0.0, 1.0) = 1.0;
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float edge = open * 2.1 * (1.0 - p.x * p.x * 0.42) - 0.02;
	float d = abs(p.y) - edge;
	float line = smoothstep(0.0, 0.004, d) - smoothstep(0.035, 0.04, d);
	COLOR = vec4(mix(vec3(0.42, 0.26, 0.40), vec3(0.10, 0.04, 0.12), line), smoothstep(0.0, 0.004, d));
	COLOR.rgb = mix(COLOR.rgb, vec3(0.20, 0.11, 0.24), smoothstep(0.1, 1.0, d));
}
