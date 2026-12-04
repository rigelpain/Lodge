extends SceneTree
## 世界の形（地面・遠景の山なみ・ロッジの外側）を、決まった所と向きから撮り、面の数と描く数も書く（直す前と後を並べる用）。
## 時刻を止めて撮るので、同じ版なら同じ絵になる（雲は --plain-sky、仲間は --roam-bots=0、動物は --no-pets で止める）。
##   Godot --path game --resolution 1280x720 -s res://tools/world_views.gd -- --no-sound --roam-bots=0 --no-pets --plain-sky --time=10
##       --dir=/path/shots [--tag=before] [--q=0〜4（画質の段。書かなければ保存してある設定）] [--views=x,z,向き,目の高さ;…]
## 撮るもの: <tag>_<番号>.png（番号は --views の順）。向きは度（0 が北、90 が西、180 が南、270 が東）。目の高さは足す分 (m)
## あなたをその所に立たせ（まわりの物が出るように）、止めた別のカメラで撮る（あなたの視点は息づかいで揺れるので、絵を比べられない）。
## あなたの体と手は映さない

var args := {}
var main: Node3D
var cam: Camera3D


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=", true, 1)
		args[kv[0]] = kv[1] if kv.size() > 1 else "1"
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	current_scene = main
	AudioServer.set_bus_mute(0, true)
	DirAccess.make_dir_recursive_absolute(args.get("dir", "/tmp/world_views"))
	_run.call_deferred()


func _process(_dt: float) -> bool:
	Engine.max_fps = 0
	if main.hud:
		main.hud.visible = false
	if main.settings and main.settings.is_open:
		main.settings.set_open(false)
		main.player.menu_open = false
	var dc := root.get_node_or_null("DayCycle")
	if dc:
		dc.paused = true
	if cam and not cam.current:
		cam.make_current()
	return false


func _run() -> void:
	await create_timer(float(args.get("wait", "8"))).timeout
	if args.has("q"):
		main.settings.choose("quality", int(args.q))
	for key in ["pip", "selfcam"]:   # 小窓はコマごとに違う向きを描くので、絵も数もぶれる
		main.settings.values[key] = false
		main._apply_setting(key, false)
	await create_timer(1.0).timeout
	print("描き方 %s 窓 %s 3D の倍率 %.2f 形の粗さの切り替え %.1f 画素" % [RenderingServer.get_current_rendering_method(), str(root.size), root.scaling_3d_scale, root.mesh_lod_threshold])
	var views := String(args.get("views", "0,35,0,0;0,35,135,0;0,35,225,0;-40,98,225,0;-40,98,270,0;10,300,315,0;10,300,0,0;150,300,0,0;150,300,90,0;0,35,225,30;400,40,90,0;400,40,180,0")).split(";", false)
	var p: CharacterBody3D = main.player
	cam = Camera3D.new()
	cam.fov = 75.0
	cam.far = root.get_camera_3d().far
	cam.cull_mask = root.get_camera_3d().cull_mask & ~(1 << 1) & ~(1 << 2)   # あなたの体（層 2）と一人称の手（層 3）は映さない
	main.add_child(cam)
	for k in views.size():
		var v := views[k].split(",")
		var x := float(v[0])
		var z := float(v[1])
		p.global_position = Vector3(x, preload("res://main.gd").ground(x, z) + 0.2 + (float(v[3]) if v.size() > 3 else 0.0), z)
		p.velocity = Vector3.ZERO
		p.rotation.y = deg_to_rad(float(v[2]))
		p.reset_physics_interpolation()
		await create_timer(0.5).timeout
		cam.global_position = Vector3(x, snappedf(p.global_position.y, 0.01) + 1.55, z)
		cam.rotation = Vector3(0.0, deg_to_rad(float(v[2])), 0.0)
		cam.reset_physics_interpolation()
		await create_timer(0.2).timeout
		var d := 0
		var n := 0
		for i in 4:
			await process_frame
			d += int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
			n += int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
		var path: String = String(args.get("dir", "/tmp/world_views")).path_join("%s_%02d.png" % [args.get("tag", "now"), k])
		root.get_texture().get_image().save_png(path)
		print("%02d 所 %6.0f,%6.0f 向き %4.0f 高さ +%-3s 描く数 %5d 面 %8d  %s" % [k, x, z, float(v[2]), v[3] if v.size() > 3 else "0", d / 4, n / 4, path])
	quit()
