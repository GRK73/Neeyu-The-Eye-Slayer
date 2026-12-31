shader_type canvas_item;
// 두루마리의 말린 쪽. 종이 그림을 원통에 감아 turn만큼 돌린다
uniform float turn = 0.0;
void fragment() {
	float x = UV.x * 2.0 - 1.0;
	float a = asin(clamp(x, -1.0, 1.0));
	vec4 c = texture(TEXTURE, vec2(fract(turn + a * 0.045), UV.y));
	float light = 0.34 + 0.78 * pow(max(0.0, cos(a + 0.45)), 0.8);
	float layer = 1.0 - 0.10 * step(0.5, fract(a * 2.2 + turn * 48.0)) * smoothstep(0.35, 1.0, abs(x));
	COLOR = vec4(c.rgb * vec3(0.93, 0.86, 0.78) * light * layer, c.a);
}
