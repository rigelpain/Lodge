extends CanvasLayer
## 設定画面。Esc で開き、マウスで触る。値は user://settings.cfg に保存して次回も効く。
## 項目を足すときは ITEMS に 1 行足し、main.gd の _apply_setting で受ける。
## メニューの大きさ（menu_scale）はこの画面そのものを拡げ、画面に入らなければ中をスクロールする。
## HUD の大きさ（hud_scale）は hud_icons.gd の倍率に入れ、HUD の表示（札・ワッペン・持ち物の列・身ぶりの輪・日時計）にかかる。

const Icons := preload("res://hud_icons.gd")
const TuneUI := preload("res://ride_tune_ui.gd")

signal changed(key: String, value)
signal to_start                # 「スタート画面へ」を押した（main.gd が net.leave で読み直す）
signal ghost_set(on: bool)     # 霊体化の切り替えを押した（main.gd が ghost.gd の enter・leave へ）。保存しない
signal ghost_seen_set(on: bool)  # 霊体のあいだ、見える・見えないの切り替えを押した

const PATH := "user://settings.cfg"
## 画質の段: 選ぶと、下の 3D の解像度・くぼみの影・影・光のにじみが、まとめてその段の値になる（そのあと 1 つずつ変えてもよい）。
## 解像度は、縦 1080 px の画面での割合（それより大きな画面では main.gd がさらに縮める）。
## 2026-11-02 代表「あいかわらず FPS が 30 以下。低いと画面酔いすんだよね」
## ガビガビ（2026-11-13 代表「もっと低スペでも動くようなガビガビな感じのも作ってほしい」）: 3D を縦 GABI_H px の荒い粒で描き、
## 重いもの（360° 映像・自分の姿の小窓・舞う雪）も止める。GPU の弱いパソコン向けのいちばん軽い段
const QUALITY_NAMES := ["ガビガビ", "とても軽い", "軽い", "ふつう", "きれい"]
const QUALITY := [
	{"scale": 0.5, "ssao": false, "shadows": false, "shadow_detail": 0, "glow": false, "gabi": true, "pip": false, "selfcam": false, "snow": false},
	{"scale": 0.5, "ssao": false, "shadows": false, "shadow_detail": 0, "glow": false, "gabi": false},
	{"scale": 0.6, "ssao": false, "shadows": true, "shadow_detail": 0, "glow": true, "gabi": false},
	{"scale": 0.75, "ssao": true, "shadows": true, "shadow_detail": 1, "glow": true, "gabi": false},
	{"scale": 1.0, "ssao": true, "shadows": true, "shadow_detail": 2, "glow": true, "gabi": false},
]
const QUALITY_NORMAL := 3   # ふつう
const SHADOW_DETAIL_NAMES := ["粗い", "ふつう", "細かい"]
const VERSION := 4   # 既定値を変えたら上げる。古い保存は、その項目だけ既定に戻す（版 4: 画質の段の先頭にガビガビを足した）
# [鍵, 見出し, 種類, 既定, 範囲や段]
const ITEMS := [
	["quality", "画質（軽さ）", "choice", QUALITY_NORMAL, QUALITY_NAMES],   # 重いときにすぐ選べるよう、いちばん上
	["bob", "視点の揺れ（押す・引くとき）", "bool", true, null],
	["ride_shake", "滑るときの画面の揺れ", "bool", true, null],   # 2026-11-12: 押す・引くときの揺れとは別に（速いソリのガクガク。player.gd の _rattle。2026-11-14 からどのワールドでも）
	["fov_kick", "押すときに画角が少し広がる", "bool", true, null],
	["ride_fov", "滑るときに画角が広がる", "bool", true, null],
	["ride_fov_amt", "滑るときの画角の広がり", "float", 1.0, [0.0, 1.0, 0.05]],
	["pip", "右上の 360° 映像", "bool", true, null],
	["selfcam", "右下の自分の姿（前から）", "bool", true, null],
	["snow", "舞う雪", "bool", true, null],
	["wind", "風の流れ（滑るとき）", "float", 1.0, [0.0, 1.0, 0.05]],
	["ride_blur", "速いときに画面の端が流れてぼける", "float", 1.0, [0.0, 1.0, 0.05]],   # 2026-11-14: ride_blur.gd
	["ride_float", "宙に浮く感じ・着地の沈み（滑るとき）", "float", 1.0, [0.0, 1.0, 0.05]],   # 2026-11-14: player.gd の _ride_air
	["third", "三人称", "bool", false, null],
	["fov", "視野角（一人称）", "float", 75.0, [50.0, 110.0, 1.0]],
	["cam_dist", "三人称: カメラの距離", "float", 3.4, [1.4, 9.0, 0.1]],
	["cam_frame", "三人称: 人形の画面の高さ", "float", -0.2, [-0.75, 0.5, 0.05]],
	["sens", "マウスの感度", "float", 1.0, [0.3, 2.5, 0.05]],
	["scale", "3D の描画の解像度（軽さ）", "float", 0.67, [0.4, 1.0, 0.01]],
	["auto_scale", "重いときは 3D を自動で粗くして fps を保つ", "bool", true, null],   # 2026-11-19: main.gd の _auto_scale（ほかのアプリが GPU を使うときなど）
	["ssao", "くぼみの影・色の照り返し", "bool", true, null],
	["shadows", "影", "bool", true, null],
	["shadow_detail", "影の細かさ", "choice", 1, SHADOW_DETAIL_NAMES],   # 2026-11-29 代表「ゲームの影も上げて」。段は main.gd の SHADOW_DETAIL
	["glow", "明るい所の光のにじみ", "bool", true, null],
	["gabi", "ガビガビ（荒い粒で描く。いちばん軽い）", "bool", false, null],
	["vsync", "縦同期（画面のズレが気になるとき）", "bool", false, null],
	["vol_music", "音量: 音楽", "float", 0.05, [0.0, 1.0, 0.01]],
	["vol_sfx", "音量: 効果音", "float", 0.05, [0.0, 1.0, 0.01]],
	["vol_voice", "音量: ボイス", "float", 0.05, [0.0, 1.0, 0.01]],
	["hints", "操作の手引き（近づいたときのアイコン）", "bool", true, null],
	["speedo", "滑る速さの表示（糸巻き）", "bool", true, null],
	["hud_wind", "HUD が風で揺れる（滑るとき）", "bool", true, null],
	["hud_debug", "確かめ用の数字（fps・通信）", "bool", false, null],
	# 山をめぐる仲間（CPU）の数。一人で遊ぶときとホストで効き、途中で変えるとすぐ増える・減る（main.gd の set_cpu_count）。つなぐ側では触れない。
	# 2026-11-09 代表「一人モードでもホストモードでもCPUの数を設定でかえれるようにしてほしい」
	["cpus", "CPU の数", "float", 5.0, [0.0, 30.0, 1.0]],
	["menu_scale", "メニューの大きさ", "float", 1.0, [0.7, 1.6, 0.05]],
	["hud_scale", "HUD の大きさ", "float", 1.0, [0.7, 1.6, 0.05]],
]

var values := {}
var is_open := false
var _panel: PanelContainer
var _scroll: ScrollContainer
var _box: VBoxContainer
var _controls := {}
var _dragging := ""          # いま動かしているスライダー（メニューの大きさは離してから当てる）
var host_slot: VBoxContainer # ホストの操作（host_panel.gd が中を作る。ホストのときだけ中身がある）
var net_note: Label          # 通信の様子（ホストの番号・つないでいる人数）。main.gd が入れる。一人なら空
var _ghost_cb: CheckButton   # 霊体化（観戦モード）。ITEMS とは別で、保存しない（起動し直すと体に戻っている）
var _seen_cb: CheckButton    # 霊体のあいだ、ほかの人から見える
var _time_sl: HSlider        # 時刻（daycycle.gd の hour）。ITEMS とは別で、保存しない（起動し直すと朝の 10 時から流れる）
var _time_num: Label
var _time_cb: CheckButton    # 時刻を止める
var _time_t := 0.0
## 乗り心地の調整（テストプレイ用。ride_tune_ui.gd）。「確かめ用の数字」を入れているときだけ、下の並びにボタンが出る
var _tune_btn: Button
var _tune: Control


func _ready() -> void:
	layer = 5
	for it in ITEMS:
		values[it[0]] = it[3]
	_load()
	Icons.user_scale = values["hud_scale"]
	_build()
	_panel.get_parent().visible = false
	_tune = TuneUI.new()
	_tune.visible = false
	_tune.back.connect(func(): _open_tune(false))
	add_child(_tune)
	get_viewport().size_changed.connect(_layout)


func _build() -> void:
	_panel = PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.1, 0.16, 0.86)
	sb.set_corner_radius_all(14)
	sb.set_content_margin_all(22)
	sb.border_color = Color(1, 1, 1, 0.18)
	sb.set_border_width_all(1)
	_panel.add_theme_stylebox_override("panel", sb)
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	# 画面いっぱいの入れ物に置き、大きさと位置は _layout が決める（メニューの大きさで拡げ、中央へ）
	var holder := Control.new()
	holder.set_anchors_preset(Control.PRESET_FULL_RECT)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(holder)
	holder.add_child(_panel)
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_panel.add_child(_scroll)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	box.custom_minimum_size.x = 396
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.add_child(box)
	_box = box

	var title := Label.new()
	title.text = "設定"
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Color.WHITE)
	box.add_child(title)
	# ホストの操作（host_panel.gd）。ゲーム中にすぐ触れるよう、いちばん上
	host_slot = VBoxContainer.new()
	host_slot.add_theme_constant_override("separation", 8)
	box.add_child(host_slot)

	for it in ITEMS:
		var key: String = it[0]
		if it[2] == "choice":
			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 10)
			var lb := Label.new()
			lb.text = it[1]
			lb.add_theme_font_size_override("font_size", 15)
			lb.custom_minimum_size.x = 220
			row.add_child(lb)
			var ob := OptionButton.new()
			for name in it[4]:
				ob.add_item(name)
			ob.select(int(values[key]))
			ob.add_theme_font_size_override("font_size", 15)
			ob.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			ob.item_selected.connect(func(i: int): _change(key, i))
			row.add_child(ob)
			box.add_child(row)
			_controls[key] = ob
		elif it[2] == "bool":
			var cb := CheckButton.new()
			cb.text = it[1]
			cb.button_pressed = values[key]
			cb.add_theme_font_size_override("font_size", 15)
			cb.toggled.connect(func(on: bool): _change(key, on))
			box.add_child(cb)
			_controls[key] = cb
		else:
			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 10)
			var lb := Label.new()
			lb.text = it[1]
			lb.add_theme_font_size_override("font_size", 15)
			lb.custom_minimum_size.x = 220
			row.add_child(lb)
			var sl := HSlider.new()
			sl.min_value = it[4][0]
			sl.max_value = it[4][1]
			sl.step = it[4][2]
			sl.value = values[key]
			sl.custom_minimum_size.x = 150
			sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			row.add_child(sl)
			var num := Label.new()
			num.custom_minimum_size.x = 44
			num.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			num.add_theme_font_size_override("font_size", 15)
			num.text = _fmt(key, values[key])
			row.add_child(num)
			sl.value_changed.connect(func(v: float): num.text = _fmt(key, v); _change(key, v))
			sl.drag_started.connect(func(): _dragging = key)
			sl.drag_ended.connect(func(_c: bool): _dragging = ""; _layout())
			box.add_child(row)
			_controls[key] = sl
		if key == "cpus":
			_build_time(box)   # 世界の様子を変える物どうし、CPU の数の次に

	_build_ghost(box)   # 霊体化はいちばん下（2026-11-08 代表「霊体化は一番下で良いよ」）

	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 10)
	var hint := Label.new()
	hint.text = "Esc で閉じる"
	hint.add_theme_font_size_override("font_size", 13)
	hint.add_theme_color_override("font_color", Color(1, 1, 1, 0.6))
	hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	foot.add_child(hint)
	_tune_btn = Button.new()
	_tune_btn.text = "乗り心地の調整"
	_tune_btn.visible = values["hud_debug"]
	_tune_btn.pressed.connect(func(): _open_tune(true))
	foot.add_child(_tune_btn)
	var back := Button.new()
	back.text = "スタート画面へ"
	back.pressed.connect(func(): to_start.emit())
	foot.add_child(back)
	var close := Button.new()
	close.text = "閉じる"
	close.pressed.connect(func(): set_open(false))
	foot.add_child(close)
	net_note = Label.new()
	net_note.add_theme_font_size_override("font_size", 14)
	net_note.add_theme_color_override("font_color", Color(1, 1, 1, 0.8))
	box.add_child(net_note)
	box.add_child(foot)


## 時刻の 2 行（2026-11-14 代表「設定画面で時間いじれるようにしてほしい」）: 時刻のスライダー（0:00〜24:00、15 分きざみ）と、時刻を止める切り替え。
## 一日の巡り（daycycle.gd。自動読み込み）を直接動かす。太陽・空・灯り・気温はそこから時刻を読むので、いっしょに変わる。
## 保存はしない。時刻はつないだ人どうしでそろえていないので、変わるのは自分の画面だけ
func _build_time(box: VBoxContainer) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	var lb := Label.new()
	lb.text = "時刻"
	lb.add_theme_font_size_override("font_size", 15)
	lb.custom_minimum_size.x = 220
	row.add_child(lb)
	_time_sl = HSlider.new()
	_time_sl.min_value = 0.0
	_time_sl.max_value = 24.0
	_time_sl.step = 0.25
	_time_sl.custom_minimum_size.x = 150
	_time_sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(_time_sl)
	_time_num = Label.new()
	_time_num.custom_minimum_size.x = 44
	_time_num.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_time_num.add_theme_font_size_override("font_size", 15)
	row.add_child(_time_num)
	_time_sl.value_changed.connect(func(v: float):
		var dc := get_node_or_null("/root/DayCycle")
		if dc:
			dc.set_hour(v)
		_sync_time())
	_time_sl.drag_started.connect(func(): _dragging = "time")
	_time_sl.drag_ended.connect(func(_c: bool): _dragging = "")
	box.add_child(row)
	_time_cb = CheckButton.new()
	_time_cb.text = "時刻を止める"
	_time_cb.add_theme_font_size_override("font_size", 15)
	_time_cb.toggled.connect(func(on: bool):
		var dc := get_node_or_null("/root/DayCycle")
		if dc:
			dc.paused = on)
	box.add_child(_time_cb)
	_sync_time()


## いまの時刻を、スライダーと数字に写す（動かしているあいだは、スライダーには写さない）
func _sync_time() -> void:
	var dc := get_node_or_null("/root/DayCycle")
	if dc == null or _time_sl == null:
		return
	if _dragging != "time":
		_time_sl.set_value_no_signal(dc.hour)
	_time_num.text = dc.clock()
	_time_cb.set_pressed_no_signal(dc.paused)


## 画面が開いているあいだ、流れている時刻をスライダーに写す
func _process(dt: float) -> void:
	if not is_open:
		return
	_time_t -= dt
	if _time_t <= 0.0:
		_time_t = 0.25
		_sync_time()


## 霊体化の 2 行（ほかの切り替えと同じく字で。項目のいちばん下に、線で分けて）: 霊体になる、霊体のあいだほかの人から見える
func _build_ghost(box: VBoxContainer) -> void:
	box.add_child(HSeparator.new())
	_ghost_cb = CheckButton.new()
	_ghost_cb.text = "霊体になる（観戦モード）"
	_ghost_cb.add_theme_font_size_override("font_size", 15)
	_ghost_cb.toggled.connect(func(on: bool): ghost_set.emit(on))
	box.add_child(_ghost_cb)
	_seen_cb = CheckButton.new()
	_seen_cb.text = "霊体: ほかの人から見える"
	_seen_cb.add_theme_font_size_override("font_size", 15)
	_seen_cb.toggled.connect(func(on: bool): ghost_seen_set.emit(on))
	box.add_child(_seen_cb)
	sync_ghost(false, false)


## 霊体の様子を、画面の切り替えに写す（ghost.gd が霊体になる・戻る・見える見えないで呼ぶ）。見える・見えないは霊体のあいだだけ触れる
func sync_ghost(active: bool, seen: bool) -> void:
	if _ghost_cb == null:
		return
	_ghost_cb.set_pressed_no_signal(active)
	_seen_cb.set_pressed_no_signal(seen)
	_seen_cb.disabled = not active


func _fmt(key: String, v: float) -> String:
	match key:
		"fov": return "%d°" % v
		"cpus": return "%d 人" % roundi(v)
		"cam_dist": return "%.1f m" % v
		"cam_frame": return "%+d%%" % roundi(v * 100)
		"scale", "wind", "ride_blur", "ride_float", "ride_fov_amt", "vol_music", "vol_sfx", "vol_voice", "menu_scale", "hud_scale": return "%d%%" % round(v * 100)
		_: return "%.2f" % v


func _change(key: String, v) -> void:
	values[key] = v
	if key == "quality":   # 段の値を、それぞれの項目に入れて当てる
		var q: Dictionary = QUALITY[clampi(int(v), 0, QUALITY.size() - 1)]
		for k in q:
			sync(k, q[k])
			changed.emit(k, q[k])
	if key == "hud_scale":
		Icons.user_scale = v
	elif key == "hud_debug" and _tune_btn:
		_tune_btn.visible = v
		relayout()
	elif key == "menu_scale" and _dragging != key:
		_layout()   # 動かしている最中に拡げると、手の下でスライダーがずれて値が跳ねるので、離してから
	changed.emit(key, v)
	_save()


## メニューの大きさで画面を拡げ、中央に置く。画面の高さに入らなければ、中をスクロールにする
func _layout() -> void:
	if _panel == null or not is_inside_tree():
		return
	var k: float = values["menu_scale"]
	var view := get_viewport().get_visible_rect().size
	var margin := 22.0 * 2.0
	var need := _box.get_combined_minimum_size()
	var fit_h := (view.y - 32.0) / k - margin                 # 拡げたあとで画面に入る中身の高さ
	var bar := 14.0 if need.y > fit_h else 0.0                  # スクロールの棒のぶん
	_scroll.custom_minimum_size = Vector2(need.x + bar, minf(need.y, fit_h))
	_panel.reset_size()
	_panel.size = _panel.get_combined_minimum_size()
	_panel.scale = Vector2(k, k)
	_panel.position = ((view - _panel.size * k) / 2.0).max(Vector2(8, 8))


## 中身が変わったとき（ホストの操作の行が増えた・減った）に、大きさを合わせ直す
func relayout() -> void:
	if is_open:
		_layout.call_deferred()


## 乗り心地の調整の画面へ切り替える・設定へ戻る（どちらも設定の画面を開いたまま）
func _open_tune(on: bool) -> void:
	_tune.visible = on
	_panel.get_parent().visible = not on
	if on:
		_tune.ui_scale = values["menu_scale"]
		_tune.refresh()
		_tune.layout()
	else:
		_layout()


## 設定の画面が画面の上で占める所（px）。hud.gd の操作の札はこの左に置く
func panel_rect() -> Rect2:
	if _tune and _tune.visible:
		return _tune.panel_rect()
	if _panel == null:
		return Rect2()
	return Rect2(_panel.position, _panel.size * _panel.scale)


## 保存してある値（画面を作る前に読みたいとき。main.gd が起動のときの CPU の数に使う）。なければ fallback
static func saved(key: String, fallback):
	var cf := ConfigFile.new()
	if cf.load(PATH) != OK:
		return fallback
	return cf.get_value("settings", key, fallback)


## 項目を触れなくし、見出しの横に理由を書く（つなぐ側の CPU の数は、ホストが決める）
func lock(key: String, why: String) -> void:
	var c = _controls.get(key)
	if c is Range:
		c.editable = false
	if c is BaseButton:
		c.disabled = true
	var row = c.get_parent() if c else null
	if row is HBoxContainer and row.get_child(0) is Label:
		var lb: Label = row.get_child(0)
		lb.text += "（%s）" % why
		row.modulate.a = 0.55


## 外から値を選ぶ（起動のときの診断 spec.gd）。画面の表示を合わせ、選んだときと同じく当てて保存する
func choose(key: String, v) -> void:
	sync(key, v)
	_change(key, v)


## 外から値を変えたとき（キー操作など）に、画面の表示も合わせる
func sync(key: String, v) -> void:
	values[key] = v
	var c = _controls.get(key)
	if c is CheckButton:
		c.set_pressed_no_signal(v)
	elif c is HSlider:
		c.set_value_no_signal(v)
		var num = c.get_parent().get_child(2) if c.get_parent() else null   # スライダーの右の数字も合わせる
		if num is Label:
			num.text = _fmt(key, v)
	elif c is OptionButton:
		c.select(int(v))
	if key == "hud_scale":
		Icons.user_scale = v
	elif key == "hud_debug" and _tune_btn:
		_tune_btn.visible = v
	elif key == "menu_scale":
		_layout()
	_save()


func set_open(on: bool) -> void:
	is_open = on
	_panel.get_parent().visible = on
	if _tune:
		_tune.visible = false
	if on:
		_layout()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if on else Input.MOUSE_MODE_CAPTURED


func _load() -> void:
	var cf := ConfigFile.new()
	if cf.load(PATH) != OK:
		return
	var saved_version: int = cf.get_value("settings", "_version", 1)
	for key in values:
		if saved_version < 3 and key.begins_with("vol_"):
			continue   # 音量の既定を 5% に変えた（版 3）。古い保存の音量は読まない
		if key == "shadow_detail" and not cf.has_section_key("settings", key):   # 影の細かさを足す前の保存: 選んでいた画質の段に合わせる
			values[key] = QUALITY[clampi(int(values["quality"]), 0, QUALITY.size() - 1)].get("shadow_detail", 1)
			continue
		values[key] = cf.get_value("settings", key, values[key])
		if saved_version < 4 and key == "quality":
			values[key] = int(values[key]) + 1   # 先頭にガビガビを足したので、前の段の番号を 1 つずらす


func _save() -> void:
	var cf := ConfigFile.new()
	for key in values:
		cf.set_value("settings", key, values[key])
	cf.set_value("settings", "_version", VERSION)
	cf.save(PATH)
