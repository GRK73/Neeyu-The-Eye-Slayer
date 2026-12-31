shader_type canvas_item;
// 맞은 순간 하얗게 번쩍인다. 이빨·눈 모양이 뭉개지지 않게 외곽선은 조금 남긴다.
uniform float flash : hint_range(0.0, 1.0) = 0.0;
uniform vec4 tint : source_color = vec4(1.0);
void fragment() {
	COLOR.rgb = mix(COLOR.rgb, tint.rgb, flash * 0.86);
}
