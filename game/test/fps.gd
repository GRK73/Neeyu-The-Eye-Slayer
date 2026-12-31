extends "res://test/bot.gd"
## 실제 속도로 플레이하며 초당 프레임과 느린 프레임을 잰다. godot --path game -s test/fps.gd -- 방=r4b 초=12 무적

var _times: PackedFloat32Array = []
var _last := 0


func _process(delta: float) -> bool:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var now := Time.get_ticks_usec()
	if _last and t > 2.0:
		_times.append((now - _last) / 1000.0)
	_last = now
	if t > float(opt.get("초", "10")) - 0.1 and _times.size() > 10:
		var s := Array(_times)
		s.sort()
		print("방 %s 평균 %.0ffps · 느린 1%% %.1fms · 최악 %.1fms" % [opt["방"], s.size() * 1000.0 / s.reduce(func(a: float, b: float) -> float: return a + b), s[int(s.size() * 0.99)], s[-1]])
		_times.clear()
	return super(delta)
