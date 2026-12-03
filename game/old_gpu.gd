extends Node
## 古い Intel の内蔵 GPU（Intel HD Graphics・Intel UHD Graphics）なら、はじめから軽い描き方で起動し直す。
## 2026-12-04、借りた Windows（Intel HD Graphics 620・ドライバ 27.20.100.8682）で測った:
## - Vulkan（ふつうの描き方）: 絵の部品の組み立てに 5 分ほどかかって「応答なし」で落ちた
## - OpenGL（gl_compatibility）: Godot がこの GPU の OpenGL を ANGLE（Direct3D 11 の上の OpenGL）に回し、1 秒に 1〜2 コマ
## - 軽い描き方（mobile）＋ Direct3D 12: 30〜55 コマ出たが、読み込みの途中で GPU が 2 秒以上止まって Windows に戻され（TDR）、落ちることがあった
## - OpenGL を ANGLE に回さず、そのまま使う: 画質「ふつう」で 30〜43 コマ、エラーなし
## なので OpenGL にして、Godot の ANGLE に回す決まり（rendering/gl_compatibility/force_angle_on_devices）を空にする。
## 前の版で OpenGL（ANGLE）にしたパソコンも、一度だけ ANGLE をやめる。
## spec.gd の診断はワールドを読み終えてから動く（そのパソコンでは起動から 2 分ほどあと）ので、その前の、自動で読む所（autoload）で見る。
## ここで普通に quit すると、Godot はそのまま重いワールドを読んでから閉じるので、新しい起動を立ててから自分を止める。
##
## - 描き方は spec.gd と同じ user://render.cfg に書く（project.godot の project_settings_override で次の起動から効く）。
##   起動の引数で描き方を選んだときは、何もしない。render.cfg がもうあるときは、ここで前に OpenGL にしたもの（[boot] auto_gl）だけ替える
## - 一度だけ（spec.cfg の [boot] auto_gl・no_angle）。うまく効かなくても、起動し直しを繰り返さない
## 確かめ用: --old-gpu で古い Intel の内蔵 GPU とみなす

# spec.gd を preload すると、そこからたどる重い物（ワールドの絵など）まで先に読んでしまうので、場所だけ同じものを書く
const SPEC_CFG := "user://spec.cfg"     # spec.gd の PATH
const RENDER_CFG := "user://render.cfg"  # spec.gd の RENDER
const OLD := ["Intel(R) HD Graphics", "Intel(R) UHD Graphics"]


static func is_old(adapter: String) -> bool:
	for o in OLD:
		if adapter.begins_with(o):
			return true
	return false


## _ready だと、ほかの自動で読む物（DayCycle など）とワールドの読み込みが先に走るので、作られたすぐ（_init）で見る
func _init() -> void:
	var adapter := RenderingServer.get_video_adapter_name()
	var method := RenderingServer.get_current_rendering_method()
	var driver := RenderingServer.get_current_rendering_driver_name()
	print("描き方: %s / %s / %s" % [adapter, method, driver])
	if Engine.is_editor_hint() or DisplayServer.get_name() == "headless":
		return
	var args := OS.get_cmdline_args()
	if "--rendering-method" in args or "--rendering-driver" in args:
		return
	var cf := ConfigFile.new()
	cf.load(SPEC_CFG)
	var rc := ConfigFile.new()
	if driver == "opengl3_angle" and cf.get_value("boot", "auto_gl", "") != "" and cf.get_value("boot", "no_angle", "") == "":
		# 前の版がここで OpenGL にして、Godot が ANGLE に回したパソコン（ANGLE の名前で見えるので、GPU の名前では見分けない）
		cf.set_value("boot", "no_angle", cf.get_value("boot", "auto_gl"))
		rc.load(RENDER_CFG)
	elif method != "gl_compatibility" and (is_old(adapter) or "--old-gpu" in OS.get_cmdline_user_args()):
		if FileAccess.file_exists(RENDER_CFG) or cf.get_value("boot", "auto_gl", "") == adapter:
			return
		cf.set_value("boot", "auto_gl", adapter)
		cf.set_value("boot", "no_angle", adapter)
	else:
		return
	cf.save(SPEC_CFG)
	rc.set_value("rendering", "renderer/rendering_method", "gl_compatibility")
	rc.set_value("rendering", "gl_compatibility/force_angle_on_devices", [])
	rc.save(RENDER_CFG)
	print("古い Intel の内蔵 GPU なので、描き方を OpenGL（ANGLE なし）にして起動し直す")
	# 「--」のあとの確かめ用の引数は渡さない（spec.gd と同じ。遊ぶ人は引数なしで起動する）
	if not OS.has_feature("template") and not "--path" in args:
		# Godot から（--path game で）起動したとき。Godot は --path を引数に残さないので、足す（書き出したゲームには要らない）
		args = PackedStringArray(["--path", ProjectSettings.globalize_path("res://")]) + args
	var pid := OS.create_process(OS.get_executable_path(), args)
	if pid > 0:
		OS.kill(OS.get_process_id())
