extends RefCounted
## glb などを裏の糸で先に読んでおく。近づいてからメインの糸で読むと、1 つごとに 1 コマが止まっていた
## （2026-12-06 測定: ロッジのハンガーの人形 1 体で、M3 Max でも 58 ms。弱い PC ではその数倍）。
## 少し遠いうちに want で頼んでおき、使う前に wait で読み終わりを待つ（待つあいだもコマは進む）。
## 読み終わった物はここで持っておくので、あとの load は読み直さずにすぐ返る。

const AHEAD := 30.0   # 読み始めるのは、並べる距離より、これだけ遠いうちから (m)

static var _held := {}   # 道 → 読み終わった物（load_threaded_get で受け取ったもの。持っていないと捨てられて、load が読み直す）
static var _queue: Array[String] = []   # まだ頼んでいない道
static var _busy := ""   # いま裏で読んでいる道。1 つずつ読む（いくつも同時に読むと、読み終わりの後始末が同じコマに重なる）


## paths を裏で読む順番に並べる（もう読んである物・並べてある物はそのまま）
static func want(paths: Array) -> void:
	for p in paths:
		var path := String(p)
		if _held.has(path) or path == _busy or _queue.has(path) or ResourceLoader.has_cached(path):
			continue
		_queue.append(path)
	_pump()


## 前の物が読み終わっていたら、次の物を頼む
static func _pump() -> void:
	if _busy != "" and ResourceLoader.load_threaded_get_status(_busy) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		return
	_busy = ""
	while not _queue.is_empty():
		var path: String = _queue.pop_front()
		if _held.has(path) or ResourceLoader.has_cached(path):
			continue
		if ResourceLoader.load_threaded_get_status(path) == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
			ResourceLoader.load_threaded_request(path)
		_busy = path
		return


## path が読み終わるまで、1 コマずつ待つ。頼んでいない物はすぐ戻る（使うときにふつうに読む）
static func wait(tree: SceneTree, path: String) -> void:
	while _queue.has(path) or ResourceLoader.load_threaded_get_status(path) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		_pump()
		await tree.process_frame
	if ResourceLoader.load_threaded_get_status(path) == ResourceLoader.THREAD_LOAD_LOADED:
		_held[path] = ResourceLoader.load_threaded_get(path)
	_pump()
