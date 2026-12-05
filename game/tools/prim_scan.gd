extends SceneTree
## 場所と向きを回って、描く数と面の数が多い景色を探し、多い景色では main の子の種類ごとの内訳を出す。
## 弱いパソコン（内蔵 GPU）は面の数がそのまま重さになるので、どの景色で何が面を使っているかを数える（数は熱でぶれない）。
##   Godot --path game --resolution 1280x720 -s res://tools/prim_scan.gd -- --no-sound [--spots=x,z;x,z;…] [--yaws=8] [--top=3] [--deep=名前,名前] [--lods=1,2,4,8] [--no-breakdown] [--roam-bots=0]
## --spots: あなたを立たせる所（既定は遊びの巡りで面が多かった所）。--yaws: 1 か所で見回す向きの数。--top: 内訳を出す景色の数
## --deep: main からの道（Lodge や Lodge/Body）の中を、さらに子の種類ごとに数える。--eye=高さ: 目の高さを足す（宙を舞うときの見え方。既定 0）
## 見方: 「隠すと減った面」が大きい種類が、その景色の面の元

var args := {}
var main: Node3D


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=", true, 1)
		args[kv[0]] = kv[1] if kv.size() > 1 else "1"
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	current_scene = main
	AudioServer.set_bus_mute(0, true)
	_run.call_deferred()


func _process(_dt: float) -> bool:
	Engine.max_fps = 0
	if main.settings and main.settings.is_open:
		main.settings.set_open(false)
		main.player.menu_open = false
	return false


## 数コマ待って、描く数・面の数・物の数（平均）
func _count(frames := 6) -> Array:
	for i in 4:
		await process_frame
	var d := 0
	var p := 0
	var o := 0
	for i in frames:
		await process_frame
		d += int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
		p += int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
		o += int(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME))
	return [d / frames, p / frames, o / frames]


func _stand(x: float, z: float, yaw_deg: float) -> void:
	var p: CharacterBody3D = main.player
	p.global_position = Vector3(x, preload("res://main.gd").ground(x, z) + 0.2 + float(args.get("eye", "0")), z)
	p.velocity = Vector3.ZERO
	p.rotation.y = deg_to_rad(yaw_deg)
	p.reset_physics_interpolation()
	await create_timer(0.35).timeout


## 名前の数字を除いた種類ごとに、見えている子をまとめる
func _groups(parent: Node, skip: Node) -> Dictionary:
	var re := RegEx.create_from_string("[0-9@]+")
	var groups := {}
	for c in parent.get_children():
		if not (c is Node3D) or not c.visible or c == skip:
			continue
		if c.find_children("*", "GeometryInstance3D", true, false).is_empty() and not (c is GeometryInstance3D):
			continue
		var key := re.sub(String(c.name), "", true)
		if key == "":
			key = c.get_class()
		if not groups.has(key):
			groups[key] = []
		groups[key].append(c)
	return groups


func _breakdown(parent: Node, label: String) -> void:
	var groups := _groups(parent, main.player)
	var res := []
	for key in groups:
		var on: Array = await _count(3)
		for c in groups[key]:
			if is_instance_valid(c):
				c.visible = false
		var off: Array = await _count(3)
		for c in groups[key]:
			if is_instance_valid(c):
				c.visible = true
		res.append([label + String(key), groups[key].size(), on[0] - off[0], on[1] - off[1], on[2] - off[2]])
	res.sort_custom(func(a, b): return a[3] > b[3])
	for r in res:
		if absi(r[2]) > 8 or absi(r[3]) > 15000 or absi(r[4]) > 300:
			print("    %-36s x%-4d 描く数 %6d 面 %9d 物 %6d" % r)


func _run() -> void:
	await create_timer(float(args.get("wait", "8"))).timeout
	for key in ["pip", "selfcam"]:   # 小窓はコマごとに違う向きを描くので数がぶれる
		main.settings.values[key] = false
		main._apply_setting(key, false)
	print("描き方 %s 窓 %s 3D の倍率 %.2f" % [RenderingServer.get_current_rendering_method(), str(root.size), root.scaling_3d_scale])
	var spots := String(args.get("spots", "0,35;-76,26;33,52;-40,98;25,59;-65,18;0,6;36,69")).split(";", false)
	var ny := int(args.get("yaws", "8"))
	var rows := []
	for s in spots:
		var v := s.split(",")
		for k in ny:
			var yaw := 360.0 * k / ny
			await _stand(float(v[0]), float(v[1]), yaw)
			var c: Array = await _count()
			rows.append([c[1], c[0], c[2], float(v[0]), float(v[1]), yaw])
			print("所 %6.0f,%6.0f 向き %5.0f  描く数 %5d 面 %9d 物 %6d" % [float(v[0]), float(v[1]), yaw, c[0], c[1], c[2]])
	rows.sort_custom(func(a, b): return a[0] > b[0])
	var deep := String(args.get("deep", "")).split(",", false)
	for i in mini(int(args.get("top", "3")), rows.size()):
		var r: Array = rows[i]
		await _stand(r[3], r[4], r[5])
		var c: Array = await _count()
		print("--- 面が多い景色 %d: 所 %.0f,%.0f 向き %.0f  描く数 %d 面 %d 物 %d" % [i + 1, r[3], r[4], r[5], c[0], c[1], c[2]])
		if args.has("lods"):   # 形の粗さの切り替え（何画素ずれたら粗い形にするか）ごとの数。LOD を持つ形だけ減る
			var was := root.mesh_lod_threshold
			for t in String(args["lods"]).split(",", false):
				root.mesh_lod_threshold = float(t)
				var cl: Array = await _count()
				print("    粗さの切り替え %4.1f 画素: 描く数 %d 面 %d" % [float(t), cl[0], cl[1]])
			root.mesh_lod_threshold = was   # ガビガビは 4、ほかは 1（main.gd の _fit_3d_scale）
		if args.has("no-breakdown"):
			continue
		await _breakdown(main, "")
		for name in deep:   # main からの道（Lodge や Lodge/Body）
			var n := main.get_node_or_null(NodePath(name))
			if n:
				await _breakdown(n, name + "/")
	quit()
