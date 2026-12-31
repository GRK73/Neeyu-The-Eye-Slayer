shader_type canvas_item;
// 강화한 무기의 겉면. 빛이 무기를 따라 훑고 지나간다. flash는 몸이 하얗게 번쩍일 때 함께 쓴다.
uniform float flash : hint_range(0.0, 1.0) = 0.0;
uniform float level = 0.0;
uniform vec4 glow : source_color = vec4(1.0);
void fragment() {
	float band = smoothstep(0.86, 1.0, sin((UV.x + UV.y * 0.35) * 5.0 + TIME * (2.0 + level * 0.35)));
	COLOR.rgb = mix(COLOR.rgb, mix(glow.rgb, vec3(1.0), 0.65), band * min(level * 0.16, 0.8));
	COLOR.rgb = mix(COLOR.rgb, vec3(1.0), flash * 0.86);
}
