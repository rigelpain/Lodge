extends SceneTree
## 画面の絵の板（canvas_cache.gd）の確かめ: 板を使ったときと直に描いたときで、HUD とものづくりの絵が同じか。板を描き直した回数と、描く側の時間も。
##   Godot --path game --resolution 1280x720 -s res://tools/canvas_cache_check.gd -- --no-sound --roam-bots=0 --no-pets --dir=/path/shots [--q=0]
## 3D は描かず、色の付いた背景の上に画面の絵だけを描いて撮る（透けの重ね方がちがえば、縁の色に出る）。
## 撮るもの: direct_<n>.png（直に描く）・cache_<n>.png（板）。続けて 2 コマ直に描いた絵の差（ゆらぎ）も出すので、それより大きな差がなければ同じ
## 続けて、3D も描いて 4 秒ずつ立ったまま、板あり・なしの描く側の CPU の時間と、板の描き直しの回数を出す

var args := {}
var main: Node3D
var _vp: RID


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=", true, 1)
		args[kv[0]] = kv[1] if kv.size() > 1 else "1"
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	current_scene = main
	AudioServer.set_bus_mute(0, true)
	_vp = root.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(_vp, true)
	DirAccess.make_dir_recursive_absolute(args.get("dir", "/tmp/canvas_cache"))
	_run.call_deferred()


func _process(_dt: float) -> bool:
	Engine.max_fps = 0
	if main.settings and main.settings.is_open:
		main.settings.set_open(false)
		main.player.menu_open = false
	return false


func _caches(on: bool) -> void:
	for c in main._canvas_caches:
		c.want(on)


func _shot(name: String) -> Image:
	await process_frame
	await process_frame
	var img := root.get_texture().get_image()
	img.save_png(String(args.get("dir", "/tmp/canvas_cache")).path_join(name + ".png"))
	return img


## 2 枚の絵の、色の差が 2 より大きい画素の数と、いちばん大きな差
func _diff(a: Image, b: Image) -> Array:
	var n := 0
	var worst := 0.0
	for y in range(0, a.get_height(), 1):
		for x in range(0, a.get_width(), 1):
			var ca := a.get_pixel(x, y)
			var cb := b.get_pixel(x, y)
			var d := maxf(maxf(absf(ca.r - cb.r), absf(ca.g - cb.g)), absf(ca.b - cb.b)) * 255.0
			if d > 2.0:
				n += 1
			worst = maxf(worst, d)
	return [n, worst]


func _time(label: String) -> void:
	for i in 30:
		await process_frame
	var cpu := 0.0
	var r0 := 0
	for c in main._canvas_caches:
		r0 += c.renders
	var f := 240
	var vps: Array[RID] = [_vp]   # 元の窓と、板の小窓（板を描き直したコマの分も足す）
	for c in main._canvas_caches:
		RenderingServer.viewport_set_measure_render_time(c.vp.get_viewport_rid(), true)
		vps.append(c.vp.get_viewport_rid())
	var t0 := Time.get_ticks_usec()
	for i in f:
		await process_frame
		for r in vps:
			cpu += RenderingServer.viewport_get_measured_render_time_cpu(r)
	var r := 0
	for c in main._canvas_caches:
		r += c.renders
		if c.is_on():
			var w := []
			for k in c.why:
				w.append("%s %d" % [k, c.why[k]])
			print("    %s の描き直しの理由（いままでの合計）: %s" % [c.layer.get_script().resource_path.get_file(), ", ".join(w)])
	print("%-10s 1 コマ %.2f ms  描く側の CPU（元の窓と板の小窓）%.3f ms/コマ  物 %d 描く数 %d  板の描き直し %d 回（%d コマで、層 2 つの合計）" % [label, (Time.get_ticks_usec() - t0) / 1000.0 / f, cpu / f,
		Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME), Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), r - r0, f])


func _run() -> void:
	await create_timer(float(args.get("wait", "8"))).timeout
	if args.has("q"):
		main.settings.choose("quality", int(args.q))
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var dc := root.get_node_or_null("DayCycle")
	if dc:
		dc.paused = true
	await create_timer(1.0).timeout
	print("板の数 %d" % main._canvas_caches.size())
	# 色の付いた背景（3D の代わり）
	var bg := CanvasLayer.new()
	bg.layer = -100
	var cr := ColorRect.new()
	cr.color = Color(0.35, 0.55, 0.75)
	cr.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.add_child(cr)
	root.add_child(bg)
	root.disable_3d = true
	for k in 3:
		_caches(false)
		var d0 := await _shot("direct_%d" % k)
		var d1 := await _shot("direct_%d_b" % k)
		_caches(true)
		var c0 := await _shot("cache_%d" % k)
		var base: Array = _diff(d0, d1)
		var dc0: Array = _diff(d1, c0)
		print("%d: 直に 2 コマ続けた差 %d 画素（最大 %.0f）  直と板の差 %d 画素（最大 %.0f）" % [k, base[0], base[1], dc0[0], dc0[1]])
		await create_timer(0.7).timeout
	root.disable_3d = false
	bg.queue_free()
	for r in 2:
		_caches(false)
		await _time("直に描く")
		_caches(true)
		await _time("板")
	quit()
