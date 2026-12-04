extends Node
## 画面の絵の層（CanvasLayer）を、中身が変わったコマだけ描いて、あいだは描いておいた板（SubViewport の絵）を 1 枚貼るだけにする。
## 2026-12-05 測定: HUD（hud.gd）とものづくり（craft_ui.gd）の層は、立っているだけでも 1 コマに部品 2 万 3 千・描く回数 約 520 を
## 描く仕組みに渡していた（3D の景色の 2 倍）。手芸の縫い目や糸を細かな線と形で描いているため。中身を作り直すのは変わったときだけ
## （hud.gd の _view_stamp、craft_ui.gd の _redraw_parts）だが、作った中身も毎コマ描いていた。館内 Mac で描く側の CPU が 1 コマ約 2 ms、
## 弱い PC（HD 620）では HUD を消すと約 5 ms 速くなった。
## 「変わった」の見分け:
##   - 層の中の部品が描き直された（draw の合図）
##   - 部品の出し入れ・場所・傾き・色・重なりの順、層のずらし（引っこめ）・出し入れ、窓の大きさ（描く直前に毎コマ比べる）
##   - 層の中で絵を使っている、ほかの小窓（HUD の板の 3D・回る台のソリ）が描き直された（bump()）
##   - 印刷の凹凸の陰影の場所のように、描き直しの合図なしに変わる素材の値（mark()）
## 変わったコマは、そのコマのうちに描き直す（遅れない）。ほかの小窓の絵は同じコマのどちらが先に描かれるか決まらないので、次のコマにももう一度描く。
## 板には、色に透けを掛けた形（premultiplied）で残るので、貼るときもその形で重ねる（直に描くのと同じ色）。
## 入力欄のある画面を開いているあいだ（bypass）は、板を使わずに直に描く

static var version := 0   # 層の中で絵を使っている、ほかの小窓が描き直された回数（bump）

var layer: CanvasLayer
var bypass := Callable()   # true を返すあいだは板を使わない
var vp: SubViewport
var _show: CanvasLayer
var _rect: TextureRect
var _items: Array[CanvasItem] = []
var _stamp: Array = []
var _seen := -1
var _dirty := 0
var _on := false
var _home: Viewport        # 層が元から描いていた窓（板を外すときは、ここへ戻す。custom_viewport は空にできない）
var renders := 0           # 板を描き直した回数（確かめ用）
var switches := 0          # 直に描くのから板に替えた回数（確かめ用）
var why := {}              # 描き直した理由 → 回数（確かめ用。draw:<部品の名前>・stamp・other・size）


## 層に板を付ける（はじめは使わない。set_on で使う）。板と、板を貼る層は、層のすぐあとに置く
static func make(l: CanvasLayer, bypass_fn := Callable()) -> Node:
	var c: Node = preload("res://canvas_cache.gd").new()
	c.layer = l
	c.bypass = bypass_fn
	c.name = String(l.name) + "Cache"
	l.add_sibling(c)
	return c


## 層の中で絵を使っている小窓が描き直された（次の 2 コマ、板を描き直す）
static func bump() -> void:
	version += 1


## 描き直しの合図なしに見た目が変わった（素材の値など）。n の層に板があれば、このコマに描き直す。
## frames = 2 は、n の層の中で使っている小窓の絵が描き直されたとき（同じコマのどちらが先に描かれるか決まらないので、次のコマにも）
static func mark(n: Node, frames := 1) -> void:
	var p := n
	while p and not (p is CanvasLayer):
		p = p.get_parent()
	if p and p.has_meta("canvas_cache"):
		var c = p.get_meta("canvas_cache")
		if is_instance_valid(c):
			c._dirty = maxi(c._dirty, frames)
			c._note("other")


func _ready() -> void:
	layer.set_meta("canvas_cache", self)
	_home = layer.get_viewport()
	# 層が場面から外れる前に、元の窓へ戻す（CanvasLayer は場面に入ったときの窓で、親の並び替えの知らせをつなぎ、外れるときにほどくので、
	# 板の窓のまま外れると、ほどく相手が違うと言われる）
	layer.tree_exiting.connect(func(): set_on(false))
	vp = SubViewport.new()
	vp.transparent_bg = true
	vp.disable_3d = true
	vp.gui_disable_input = true
	vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	var root := layer.get_viewport()   # 2D の描き方は元の窓と同じに（絵のぼかし方・画素への吸い付け・ふちのなめらかさ）
	vp.canvas_item_default_texture_filter = root.canvas_item_default_texture_filter
	vp.canvas_item_default_texture_repeat = root.canvas_item_default_texture_repeat
	vp.snap_2d_transforms_to_pixel = root.snap_2d_transforms_to_pixel
	vp.snap_2d_vertices_to_pixel = root.snap_2d_vertices_to_pixel
	vp.msaa_2d = root.msaa_2d
	vp.use_hdr_2d = root.use_hdr_2d
	add_child(vp)
	_show = CanvasLayer.new()
	_show.name = String(layer.name) + "Shown"
	_show.layer = layer.layer
	_show.visible = false
	layer.add_sibling(_show)   # 層の重なりの順（同じ番号のなかの順）を、元の層と同じに
	_rect = TextureRect.new()
	_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_rect.stretch_mode = TextureRect.STRETCH_SCALE
	_rect.texture = vp.get_texture()
	var m := CanvasItemMaterial.new()
	m.blend_mode = CanvasItemMaterial.BLEND_MODE_PREMULT_ALPHA
	_rect.material = m
	_show.add_child(_rect)
	get_tree().node_added.connect(_on_added)
	_collect()
	RenderingServer.frame_pre_draw.connect(_pre_draw)
	process_priority = 1000   # 層の中身を動かす処理（hud.gd・craft_ui.gd の _process）のあと


func _exit_tree() -> void:
	if RenderingServer.frame_pre_draw.is_connected(_pre_draw):
		RenderingServer.frame_pre_draw.disconnect(_pre_draw)


func set_on(v: bool) -> void:
	if v == _on or (v and not is_inside_tree()) or not layer.is_inside_tree():
		return
	_on = v
	if v:
		vp.size = _size()
		layer.custom_viewport = vp
		_show.visible = layer.visible
		_dirty = 2
		switches += 1
	else:
		layer.custom_viewport = _home
		_show.visible = false
		vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
		_stamp = []


func is_on() -> bool:
	return _on


func _size() -> Vector2i:
	var s := layer.get_viewport().get_visible_rect().size
	return Vector2i(maxi(1, int(s.x)), maxi(1, int(s.y)))


func _collect() -> void:
	_items.clear()
	for c in layer.find_children("*", "CanvasItem", true, false):
		_hook(c as CanvasItem)


func _hook(ci: CanvasItem) -> void:
	if ci == null or ci in _items:
		return
	_items.append(ci)
	if not ci.draw.is_connected(_on_draw):
		ci.draw.connect(_on_draw.bind(ci))
	if not ci.tree_exiting.is_connected(_on_gone):
		ci.tree_exiting.connect(_on_gone.bind(ci))


func _on_added(n: Node) -> void:
	if n is CanvasItem and layer.is_ancestor_of(n):
		_hook(n as CanvasItem)
		_dirty = maxi(_dirty, 1)


func _on_gone(ci: CanvasItem) -> void:
	_items.erase(ci)
	_dirty = maxi(_dirty, 1)


func _on_draw(ci: CanvasItem) -> void:
	_dirty = maxi(_dirty, 1)
	if _on:
		_note("draw:" + _label(ci))


func _label(ci: CanvasItem) -> String:
	var part = ci.get("part")
	return "%s%s" % [ci.get_class(), ("(" + String(part) + ")") if part != null else ""]


func _note(k: String) -> void:
	if _why_frame != Engine.get_frames_drawn():
		_why_frame = Engine.get_frames_drawn()
		_why_now.clear()
	_why_now[k] = true


var _why_frame := -1
var _why_now := {}


## 直近 BUSY_N コマのうち、板の描き直しが要ったコマの数で、板を使うか決める。ほぼ毎コマ描き直すあいだ（滑っていて速さのリボンが
## 毎コマ動くときなど）は、描き直しに板を貼る分が足されて直に描くより重いので、直に描く。直に描いているあいだも、要ったかどうかは数える
const BUSY_N := 30
const BUSY_OFF := 24   # これ以上なら直に描く
const BUSY_ON := 12    # これ以下に落ち着いたら板に戻す
var _hist := PackedByteArray()
var _hist_i := 0
var _busy_n := 0
var _busy := false


func _process(_dt: float) -> void:
	if _busy_n >= BUSY_OFF:
		_busy = true
	elif _busy_n <= BUSY_ON:
		_busy = false
	set_on(_want and not _busy and not (bypass.is_valid() and bypass.call()))


var _want := false

## 使うかどうか（画質の段で決める。main.gd の _fit_canvas_cache）
func want(v: bool) -> void:
	_want = v
	set_on(v and not (bypass.is_valid() and bypass.call()))


## 描く直前: 変わっていたら、このコマに板を描き直す（直に描いているあいだは、描き直しが要ったかだけ数える）
func _pre_draw() -> void:
	if not _want:
		return
	if _hist.is_empty():
		_hist.resize(BUSY_N)
	if not _on:
		var need := _dirty > 0 or version != _seen
		_seen = version
		_dirty = 0
		var st0 := _make_stamp(_size())
		if st0 != _stamp:
			_stamp = st0
			need = true
		_count_busy(need)
		return
	_show.visible = layer.visible
	if not layer.visible:
		_count_busy(false)
		return
	var sz := _size()
	if vp.size != sz:
		vp.size = sz
		_dirty = maxi(_dirty, 1)
	if version != _seen:
		_seen = version
		_dirty = 2
		_note("other")
	var st := _make_stamp(sz)
	if st != _stamp:
		_stamp = st
		_dirty = maxi(_dirty, 1)
		_note("stamp")
	_count_busy(_dirty > 0)
	if _dirty > 0:
		_dirty -= 1
		renders += 1
		vp.render_target_update_mode = SubViewport.UPDATE_ONCE
		if _why_frame != Engine.get_frames_drawn():
			_why_now.clear()
		for k in (_why_now.keys() if not _why_now.is_empty() else ["(続き)"]):
			why[k] = why.get(k, 0) + 1
		_why_now.clear()


func _count_busy(need: bool) -> void:
	_busy_n += int(need) - _hist[_hist_i]
	_hist[_hist_i] = int(need)
	_hist_i = (_hist_i + 1) % BUSY_N


func _make_stamp(sz: Vector2i) -> Array:
	var st := [sz, layer.transform, layer.follow_viewport_enabled]
	for ci in _items:
		if not is_instance_valid(ci):
			continue
		st.append(ci.visible)
		if not ci.visible:
			continue
		st.append(ci.get_global_transform())
		st.append(ci.modulate)
		st.append(ci.self_modulate)
		st.append(ci.z_index)
	return st
