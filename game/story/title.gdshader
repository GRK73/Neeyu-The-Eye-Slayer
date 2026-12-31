shader_type canvas_item;
// 두루마리의 제목. order에 담긴 차례대로 붓이 지나가며 나타난다. cut이 1이 되면 칼자국을 따라 위아래가 어긋난다
uniform float ink : hint_range(0.0, 1.0) = 1.0;
uniform float cut : hint_range(0.0, 1.0) = 0.0;
uniform sampler2D order : filter_nearest;
uniform vec4 blade = vec4(70.0, 486.0, 1586.0, 6.0); // 칼자국의 두 끝(그림 안의 픽셀)
uniform float gap = 5.0;
void fragment() {
	vec2 size = 1.0 / TEXTURE_PIXEL_SIZE;
	vec2 at = UV * size;
	vec2 way = normalize(blade.zw - blade.xy);
	float side = dot(at - blade.xy, vec2(-way.y, way.x)); // 위쪽이 음수
	vec2 uv = UV - way * (side < 0.0 ? 13.0 : -5.0) * cut * TEXTURE_PIXEL_SIZE;
	vec4 c = texture(TEXTURE, uv);
	vec2 part = texture(order, uv).rg; // 빨강에 큰 자리, 초록에 작은 자리
	float when = (part.r * 65280.0 + part.g * 255.0) / 65535.0;
	c.a *= smoothstep(when - 0.002, when + 0.008, ink * 1.02);
	c.a *= mix(1.0, smoothstep(gap, gap + 1.6, abs(side)), cut * step(0.1, gap));
	COLOR = c;
}
