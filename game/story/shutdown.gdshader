shader_type canvas_item;
// 멈춘 화면이 지직거리다가(glitch) 타일로 쪼개져 꺼진다(gone). 꺼진 자리로 뒤의 시뮬레이션 방이 보인다
uniform sampler2D shot : filter_linear;
uniform float glitch = 0.0;
uniform float gone = 0.0;
uniform float clock = 0.0;
uniform vec2 focus = vec2(0.5); // 니유가 있는 곳. 여기가 마지막까지 남는다

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	float tick = floor(clock * 16.0);
	vec2 uv = UV;
	float r = hash(vec2(floor(uv.y * 22.0), tick));
	if (r < glitch * 0.42) {
		uv.x += (hash(vec2(r, tick)) - 0.5) * 0.20 * glitch;
	}
	vec2 block = floor(uv * vec2(12.0, 9.0));
	float b = hash(block + tick * 1.7);
	if (b < glitch * 0.10) {
		uv += (vec2(hash(block + 3.1), hash(block + 7.7)) - 0.5) * 0.22;
	}
	float split = 0.011 * glitch * (0.6 + hash(vec2(tick, 2.0)));
	vec3 c = vec3(texture(shot, uv + vec2(split, 0.0)).r, texture(shot, uv).g, texture(shot, uv - vec2(split, 0.0)).b);
	c = mix(c, vec3(dot(c, vec3(0.3, 0.59, 0.11))) * vec3(0.55, 1.05, 1.25), 0.45 * glitch);
	c *= 1.0 - 0.28 * glitch * step(0.5, fract(UV.y * 270.0));
	c += (hash(UV * 731.0 + tick) - 0.5) * 0.30 * glitch;
	float roll = fract(UV.y - clock * 0.55);
	c += vec3(0.25, 0.6, 0.7) * smoothstep(0.93, 1.0, roll) * glitch;

	vec2 n = vec2(32.0, 18.0);
	vec2 cell = floor(UV * n);
	vec2 f = abs(fract(UV * n) - 0.5);
	float far = length(((cell + 0.5) / n - focus) * vec2(1.0, 0.62));
	float order = clamp(0.30 * hash(cell) + 0.86 * (1.0 - far), 0.0, 1.0);
	float k = clamp((gone * 1.22 - order) / 0.20, 0.0, 1.0);
	float edge = max(f.x, f.y);
	float wire = smoothstep(0.44, 0.48, edge);
	c = mix(c, mix(vec3(0.05, 0.22, 0.32), vec3(0.55, 1.0, 1.0), wire), smoothstep(0.0, 0.35, k));
	float half_size = 0.5 * (1.0 - smoothstep(0.42, 1.0, k));
	COLOR = vec4(c, k >= 1.0 ? 0.0 : step(edge, half_size));
}
