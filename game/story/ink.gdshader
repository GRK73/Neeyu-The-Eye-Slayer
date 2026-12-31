shader_type canvas_item;
render_mode blend_mul;
// 종이에 곱해지는 먹그림. ink가 0에서 1로 가면 먹선이 먼저, 물감이 뒤따라 번지며 그려진다. 그려진 뒤에도 선이 조금씩 살아 움직인다
uniform float ink : hint_range(0.0, 1.0) = 1.0;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
void fragment() {
	float beat = floor(TIME * 3.0);
	vec2 shake = texture(grain, UV * vec2(1.7, 0.8) + beat * vec2(0.37, 0.61)).rg - texture(grain, UV * vec2(1.7, 0.8) + beat * vec2(0.37, 0.61) + 0.23).rg;
	vec3 c = texture(TEXTURE, UV + shake * 0.006).rgb;
	float dark = 1.0 - dot(c, vec3(0.3, 0.59, 0.11));
	float blot = texture(grain, UV * vec2(2.4, 1.0) + 0.31).r * 0.6 + texture(grain, UV * vec2(5.8, 2.5)).g * 0.4;
	float start = clamp(UV.x * 0.4 + (blot - 0.5) * 0.75 + (1.0 - smoothstep(0.15, 0.75, dark)) * 0.26 + 0.16, 0.0, 0.97);
	float wet = smoothstep(start, start + 0.13, ink * 1.12);
	COLOR = vec4(mix(vec3(1.0), c, wet), 1.0);
}
