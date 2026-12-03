extends Node
## 重さ調べ: 弱いパソコンで、何がどれだけ 1 コマの時間を使っているかを、遊ぶ版のままログに書く。
## 2026-12-04 借りた Windows（Intel HD 620）でガビガビにしても 1 秒に 1〜11 コマで歩けず、代表「よわい PC でも動くようにつくりなおしてほしい」。
## 館内の Mac では軽すぎて内訳が出ないので、その Windows で測る。tools/ は書き出しに入らないので、ここに置く（起動の引数 --weigh のときだけ）。
##
## 立ったまま、ガビガビ・自動で粗くするのを切って、縦同期を切り、1 コマの時間（実時間の中央値）を測る。
## main の子（地面・山・ロッジ…）を 1 つずつ隠して、減った ms を出す。そのあと、空と霧・HUD・3D ぜんぶを切った時間も出す。
## 3D ぜんぶを切った時間が、描く以外（スクリプト・物理・通信・HUD）の重さ。

const SETTLE := 0.4   # 替えてから、測り始めるまで (s)
const SPAN := 1.6     # 測る長さ (s)
const START_WAIT := 14.0   # 起動して、つないで、落ち着くまで

var main: Node   # main.gd
var _vp: RID


func _ready() -> void:
	_vp = get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(_vp, true)
	_run.call_deferred()


func _process(_dt: float) -> void:
	Engine.max_fps = 0   # 窓が裏に回ったときの 15 コマの制限も外す（main.gd の BACKGROUND_FPS）


func _run() -> void:
	print("重さ調べ: %s / %s / %s  窓 %s" % [RenderingServer.get_video_adapter_name(), RenderingServer.get_current_rendering_method(),
		RenderingServer.get_current_rendering_driver_name(), str(get_viewport().size)])
	await get_tree().create_timer(START_WAIT).timeout
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var q: Dictionary = main.Settings.QUALITY[0]   # ガビガビ（保存はしない）
	for k in q:
		main.settings.values[k] = q[k]
		main._apply_setting(k, q[k])
	main.auto_scale = false
	main.dyn_scale = 1.0
	main._fit_h = -1
	main._fit_3d_scale()
	var base: Array = await _measure()
	print("重さ調べ: ぜんぶ %s  描く数 %d 面 %d 物 %d ノード %d" % [_fmt(base),
		Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME),
		Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME), Performance.get_monitor(Performance.OBJECT_NODE_COUNT)])
	# main の子を 1 つずつ隠す
	# （隠すたびに測り直すと長くなるので、ふだんの時間は 6 つごとに測り直す。熱などで全体がずれる分は、それで追う）
	print("重さ調べ: 隠した物 / 減った ms / 減った描く数 / 減った面")
	# 名前の数字を除いた種類ごとにまとめて隠す（FarMound0〜75 などを一度に）
	var re := RegEx.create_from_string("[0-9@]+")
	var groups := {}
	var order := []
	for c in main.get_children():
		if not (c is Node3D) or not c.visible or c == main.player:
			continue
		if c.find_children("*", "GeometryInstance3D", true, false).is_empty() and not (c is GeometryInstance3D):
			continue
		var key := re.sub(String(c.name), "", true)
		if key == "":
			key = c.get_class()
		if not groups.has(key):
			groups[key] = []
			order.append(key)
		groups[key].append(c)
	var on: Array = base
	var i := 0
	for key in order:
		if i > 0 and i % 6 == 0:
			on = await _measure()
		i += 1
		for c in groups[key]:
			if is_instance_valid(c):
				c.visible = false
		var off: Array = await _measure()
		for c in groups[key]:
			if is_instance_valid(c):
				c.visible = true
		print("重さ調べ:   %-24s x%-3d %6.1f ms %6d %9d" % [key, groups[key].size(), on[0] - off[0], on[2] - off[2], on[3] - off[3]])
	# 空と霧
	if main.env:
		var e: Environment = main.env
		var was := [e.background_mode, e.fog_enabled, e.volumetric_fog_enabled]
		var on_e: Array = await _measure()
		e.background_mode = Environment.BG_COLOR
		e.fog_enabled = false
		e.volumetric_fog_enabled = false
		var off: Array = await _measure()
		e.background_mode = was[0]
		e.fog_enabled = was[1]
		e.volumetric_fog_enabled = was[2]
		print("重さ調べ: 空と霧を切る      %6.1f ms" % (on_e[0] - off[0]))
	# HUD（2D の表示）
	var layers: Array[CanvasLayer] = []
	for n in get_tree().root.find_children("*", "CanvasLayer", true, false):
		if n.visible:
			layers.append(n)
	var on2: Array = await _measure()
	for n in layers:
		n.visible = false
	var off2: Array = await _measure()
	for n in layers:
		if is_instance_valid(n):
			n.visible = true
	print("重さ調べ: HUD を切る        %6.1f ms" % (on2[0] - off2[0]))
	# 3D ぜんぶ（残りが、描く以外の重さ）
	var vp := get_viewport()
	vp.disable_3d = true
	var floor3d: Array = await _measure()
	vp.disable_3d = false
	print("重さ調べ: 3D ぜんぶ切る %s（これが描く以外の重さ。スクリプト %.1f ms 物理 %.1f ms）" % [_fmt(floor3d),
		Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0])
	var again: Array = await _measure()
	print("重さ調べ: もう一度ぜんぶ %s" % _fmt(again))
	print("重さ調べ: おわり")
	queue_free()


## [1 コマの中央値 ms, 平均 ms, 描く数, 面]
func _measure() -> Array:
	var t := 0.0
	var last := Time.get_ticks_usec()
	while t < SETTLE:
		await get_tree().process_frame
		var now := Time.get_ticks_usec()
		t += (now - last) / 1e6
		last = now
	var ms := []
	var gpu := 0.0
	t = 0.0
	var d := 0
	var p := 0
	while t < SPAN or ms.size() < 3:
		await get_tree().process_frame
		var now := Time.get_ticks_usec()
		var f := (now - last) / 1000.0
		last = now
		t += f / 1000.0
		ms.append(f)
		gpu += RenderingServer.viewport_get_measured_render_time_gpu(_vp)
		d += int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
		p += int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
	var n := ms.size()
	var sum := 0.0
	for f in ms:
		sum += f
	ms.sort()
	return [ms[n / 2], sum / n, d / n, p / n, gpu / n]


func _fmt(m: Array) -> String:
	return "1 コマ %.1f ms（平均 %.1f ms・%.1f fps）GPU %.1f ms" % [m[0], m[1], 1000.0 / maxf(m[1], 0.001), m[4]]
