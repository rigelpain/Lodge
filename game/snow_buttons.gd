extends Node3D
## 雪に縫い留められたボタン（2026-10-30 代表）。斜面の雪に、大きな木のボタンが糸で「×」にゆるく縫い付けてある。
## ソリの滑り木（米袋も）が上を通ると糸がぷつんと切れ、ボタンがぽんと跳ね上がって取れる（お金。craft.gd の財布）。
##
## 並べ方: 列は作らず、一つずつばらばらに置く（2026-10-30 代表「ボタンは列を作らずばらばらがいい」）。
##   ソリは体重移動でゆっくりしか曲がらないので、いくつも拾うには、押し出す向きで狙い、乗っている人が息を合わせて体重をかける。
## 分け方: 取ったボタンは、そのソリに乗っていた全員に 1 つずつ入る（分け合って減らない）。そのソリを押したり紐で引いたり
##   して手伝ったけれど乗らなかった人にも、少し（HELPER_SHARE。端数はためて、1 つになったら入る）。奪い合いにはしない。
## 押してもらっているあいだ（2026-11-08 代表）: 乗っていても、誰かに押されている・紐で引かれているソリでは稼げない
##   （滑った分も、斜面のボタンも、ジャンプ台も。pushed）。手が離れて、自分で滑りだしてからの分だけ
## 新しいボタン: 空からひらひら降ってきて、落ちた所に糸がするっと縫い付く（12 fps のコマ撮り）。置き場所はランダムだが、
##   高い所から長く滑るほど通れる所に出やすい（_pick_spot）。時間がたつと雪に埋もれて消える。滑りあと（sled.gd）と同じく、
##   吹きだまりのまとまりと一つずつのばらつきで、まばらに消える。
## 風: ゆるく留まっているので、風でふわっとめくれ上がったり、ころころ転がったりして、糸に引かれて戻る（見た目だけ）。
## お金の 4 段（TIERS）: 木 1・真鍮 10・白蝶貝 100・螺鈿 1000。降るのはほとんど木、たまに真鍮、まれに白蝶貝、ごくまれに螺鈿。
##   色・光り方・穴の数・大きさ・音で見分ける。光るボタンは、遠くからも分かるよう、上で星がきらっとまたたく（画面での大きさが一定）。
## 歩いて裁ちばさみで取る: 歩いて近づき F（player.gd）で、はさみを出してちょきんと切る（12 fps）。そのあいだは動けず、
##   取ったボタンは切った人だけに入る。ソリで通るほうが、たくさん・速く取れる。
## 倍率（2026-10-30 代表）: 歩いて取るのは ×1.0 のまま（どこで取っても、木 1 個は 1）。ソリは乗り物の倍率（RIDE_RATE）と
##   場所の倍率（大きな山は丘より上、高い所ほど上。MAP_RATE・ALT_RATE）で上。降るボタンも、大きな山・高い所ほど上の素材が多く、少し多く降る（MAP_RARE・RARE_ALT・MT_SPOT_ALT）
## 滑った距離と速さでも: 一回の滑り（乗って滑り出してから止まるまで）の長さと、いちばん速い所の高さで木のボタン（倍率が高いほど
##   間が詰まる。詰まりすぎたら真鍮でまとめる）、止まらずに 80 m ごとの節目で真鍮のコンボ（1・2・3…。乗り物の倍率つき）。どれも、もらえた瞬間に速さの表示（speedo.gd）の糸の上へぽんと縫い込まれ、
##   止まると糸が巻き取られて、糸の上のボタンが財布へ飛ぶ（hud.gd・craft_ui.gd）。
## 取ったボタンの流れ（2026-11-02 代表「ボタンが体に入って、体からインベントリHUDに入るようにしてほしい」）: 糸が切れて
##   ぽんと跳ね上がり、取った人の体（胸）へ飛び込む（ソリなら、乗っている人。自分が乗っていれば自分の体）。体に入った次のコマに、
##   体の画面の位置から HUD の財布へ飛び出す（craft_ui.gd。earn の btn で、このボタンが体に入り終えるコマを聞く）。
##   同じボタンが 3D と HUD の両方に同時に見えることはない。どちらも 12 fps のコマ
## 取得音: 財布に入る瞬間に、素材ごとの音（木「コッ」・真鍮「チン」・白蝶貝「シャラン」・螺鈿）を耳元で鳴らす（craft_ui.gd が
##   audio.gd の coin を呼ぶ）。ソリで取っても、はさみで取っても、滑った分でも同じ。その場では、糸が切れる「ぷつん」と「ぽん」だけ
##   分け方は雪のボタンと同じ。
## ジャンプ台（2026-11-06 代表「ジャンプ台でお金もらえる」）: 乗ってジャンプ台（mountain.gd・grand_mountain.gd の KICKERS）の縁から飛ぶと、
##   宙にいた時間に応じたボタンが、着地のあと続けて速さの表示の糸に縫い込まれる（滑った分と同じ流れ。止まると財布へ）。着地の先に紙吹雪
##
## 出来事（craft.gd・emotes.gd と同じ形。中身は数・文字・Vector3 だけ）。ホストが決めて配る:
##   drop   {id, tier, at, up, yaw, color, end}      ボタンが降る（tier は TIERS の番号）（frame から降り始める。end は埋もれきるコマ）
##   snip   {id, sled, by, at}                       ソリ（名前）が、ボタン id の糸を切った（by は、はさみで切った人の番号。ソリなら -1）
##   share  {id, gives: {番号: 数}, parts: {番号: 端数}, at}  切ったボタンを分ける。数はそのあと craft の earn で財布へ
##   shear  {id, who}                                歩いてきた人が裁ちばさみを出した（frame + SHEAR_CUT コマで snip。snip の by に人の番号）
##   ride_mark {sled, look, speed}                   滑っているソリに、ボタンが一つ縫い込まれた（look: 滑った距離と速さの分は、倍率に応じた
##                                                   一つ分（ride_unit）の素材。コンボの節目は "brass"）
##   ride_pay  {sled, dist, wood, speed, brass, value, acc, sewn, gives: {番号: 数}}  一回の滑りが終わった（まとめ）。滑った長さ（m）、
##                                                   距離の分と速さの分（倍率を掛けたあと）、コンボの真鍮の数。sewn は縫い込んだ順のボタンの並び。
##                                                   gives は手伝った人の分
##   ride_jump {sled, air, value, at}                ジャンプ台から飛んで着地した。宙にいた時間 (s)、もらえる分（木の何個分。倍率を掛けたあと）、紙吹雪を出す所
##   ride_combo {sled, n}                            止まらずに滑って、距離の節目でコンボが n 段になった（n = 0 は切れた。速さの表示の結び目と音）
##   ride_carry {who, carry}                         乗っていた人の持ち越しの端数が変わった（斜面のボタンを倍率つきで取った）
##   ride_lint {sled, frac}                          滑った分のうち、まだ一つ分に満たない端数（一つ分に対する割合 0〜1）。速さの表示の糸の上に糸くずとして積もる
##   ride_pay_one {sled, who, sewn, n, left, carry}  （carry は、その人が次の滑りへ持ち越す端数）         乗っていた一人に、その人が乗ってから縫い込まれた分（sewn、n はその値打ち）を入れる。
##                                                   止まったとき（left = false）か、途中で降りたとき（E で降りる・米袋をしまう・
##                                                   落とされる。left = true）。ほかの人の分は、それぞれ降りたときか止まったとき
## いまは一人の画面の中だけ: send() がすぐ _apply() して配る。通信を入れたら、当たりの判定（_physics_process）と
## 置き場所選び・分け方はホストだけがして、ほかの人は出来事を受けて見た目を動かす（風の揺れは各自の画面だけ）。

signal happened(ev: Dictionary)

const Doll := preload("res://doll.gd")
const Look := preload("res://look.gd")
const Props := preload("res://props.gd")
const Rope := preload("res://sled_rope.gd")
const Mountain := preload("res://mountain.gd")
const Grand := preload("res://grand_mountain.gd")

const GLB_DIR := "res://props/snow_button/"
const R := 0.25                # 木のボタンの半径 (m。glb)
const THICK := 0.058           # 木のボタンの厚み (m)
## お金のボタンの 4 段（2026-10-30 代表）。財布（craft.gd）の中は「木の何個分」で持ち、見せるときに段ごとに分ける（craft.gd の split）。
## value 値打ち、glb 形、r 半径、thick 厚み、chance 斜面に降るボタンのうちの割合、spark 遠くからも分かるまたたきの色（なしは光らない）
const TIERS := [
	{"value": 1, "look": "wood", "glb": "snow_button", "r": 0.25, "thick": 0.058, "chance": 0.9, "spark": null},
	{"value": 10, "look": "brass", "glb": "snow_button_brass", "r": 0.21, "thick": 0.047, "chance": 0.085, "spark": Color(1.0, 0.82, 0.42)},
	{"value": 100, "look": "pearl", "glb": "snow_button_pearl", "r": 0.19, "thick": 0.026, "chance": 0.013, "spark": Color(0.94, 0.97, 1.0)},
	{"value": 1000, "look": "raden", "glb": "snow_button_raden", "r": 0.23, "thick": 0.056, "chance": 0.002, "spark": Color(0.7, 1.0, 0.95)},
]
const LOOK_OF := {1: "wood", 10: "brass", 100: "pearl", 1000: "raden"}
const VALUE_OF := {"wood": 1, "brass": 10, "pearl": 100, "raden": 1000}
const SPARK_EVERY := Vector2(1.0, 2.6)   # またたきの間 (s)。値打ちが高いほど短い
const SPARK_PX := 0.0016                 # またたきの星の、画面での大きさ（Sprite3D の fixed_size）

# ---- 出し方（調整する値）
const MAX_BUTTONS := 14              # 斜面に同時に出ているボタンの数（丘）
## 山ごと・標高ごとの降るボタン（2026-10-30 代表）。大きな山は北の斜面（滑る所）に降る。高い所ほど、上の素材が出やすく、少し多く降る
const MAP_MAX := {"hill": MAX_BUTTONS, "mountain": 20, "grand": 20}   # 同時に出ている数（山ごと）
const MAP_RARE := {"hill": 1.0, "mountain": 1.3, "grand": 1.3}   # 真鍮・白蝶貝・螺鈿の出やすさ（山ごと。TIERS の chance に掛ける）
const RARE_ALT := 0.012              # 高さ 1 m ごとに、上の素材が +1.2% 出やすく（大きな山の頂上 75 m で ×1.9。山の 1.3 と合わせて ×2.5）
const MT_SPOT_ALT := 0.02            # 大きな山では、高さ 1 m ごとに置かれやすさ +2%（頂上はふもとの 2.5 倍ほど）
const FIRST_DROP := 1.5              # 始まってから最初のボタンが降るまで (s)
const FIRST_BURST := 6               # 始まってすぐ、続けて降らせる数
## 次のボタンが降るまで (s。山ごと)。歩いて切って回ると、降る数をほとんど取れてしまうので、降る数を絞り、そのぶん長く残す
## （MAP_LIFE）。ソリで滑ると、残っているボタンのうち通り道のものを拾う。歩きの 1 分あたりがソリより少なくなるように（design/snow-buttons）
const MAP_DROP_EVERY := {"hill": Vector2(12.0, 24.0), "mountain": Vector2(20.0, 40.0), "grand": Vector2(20.0, 40.0)}
const MAP_LIFE := {"hill": 1.5, "mountain": 3.0, "grand": 3.0}   # 埋もれきるまでの時間（LIFE）に掛ける
const AWAY := 3.0                    # ほかのボタンから、これより離して置く (m)
const SPOT_R := Vector2(7.0, 45.0)   # 置く、頂上からの距離 (m)
const SPOT_CANDS := 40               # 置き場所の候補の数
const SPOT_PER_TICK := 8             # 1 コマ（物理）に調べる候補の数。40 か所を 5 コマで
const COLORS := ["B8402E", "34477E", "D9A53C", "5E8A4E", "C2577E", "2F7F86"]   # 糸の色（赤・藍・からし・緑・桃・青緑）。一つずつ選ぶ
# 高い所から長く滑るほど通れる所に出やすく（_pick_spot）。
# 初めは決めた形（頂上からふもと（+z。登り道の側）へ下る道を中心に、頂上に近いほど多い）、
# 滑った跡（TRAFFIC）がたまると、実際に長く滑った所へ寄っていく
const MAIN_DIR := PI / 2             # よく滑る向き（xz の角度。+z）
const MAIN_SPREAD := 0.6             # その向きの広がり (rad)
const OFF_PATH := 0.15               # 道から外れた向きの重み（道の重みに対して）
const TRAFFIC_CELL := 4.0            # 滑った跡を数えるます目 (m)
const TRAFFIC_GAIN := 3.0            # 滑った跡の重み（決めた形の重みに足す）
const TRAFFIC_HALF := 600.0          # 滑った跡が半分に薄れるまで (s)

# ---- 取る
const HIT := 0.12              # 滑り木がボタンの縁からこれだけ外を通っても切れる (m)
const MIN_SPEED := 2.0         # これより遅いソリでは切れない (m/s)
## 胴の下でも切れるソリ（2026-10-30 代表「当たりを広げる」「中も同様が良い」）。中と大は滑り木のあいだが広く（1.2 m・1.9 m）、
## 曲がりも遅いので、滑り木だけでは拾いにくかった（design/snow-buttons）。胴の下（左右の滑り木のあいだ）を通っても切れる
const BELLY := ["mid", "large"]
# ---- 歩いて裁ちばさみで取る
const SHEAR_REACH := 1.8       # ボタンまでこれより近く、向いていれば取れる (m)
const SHEAR_CUT := 8           # はさみを出してから、糸が切れるまで（コマ）。2 回目のちょきんは 10 コマ目
const SHEAR_END := 15          # はさみをしまい終わるまで（コマ）。このあいだは動けない
# ---- 滑った距離と速さ（一回の滑りごと）
## 倍率は、ボタン 1 個の重さではなく、もらえる間隔に効く（2026-10-30 代表「1 ボタンの重さというよりか、滑走距離に対して出る報酬の
## 間隔が狭くなるのと、達成速度に対して出る報酬の間隔が狭くなるのが良い」）。倍率（乗り物 × 人数のおまけ × 山 × 標高）が上がるほど、
## 木 1 個が出るまでに滑る距離（RIDE_M_PER_WOOD ÷ 倍率）と、いちばん速い所を上げる幅（RIDE_V_PER_WOOD ÷ 倍率）が詰まる。
## 基準の間隔は、2026-10-31 に広げた（12 m・0.3 m/s → 30 m・0.75 m/s。代表「米袋で結構稼げてしまっている。滑走距離に応じてもらえる
## お金の間隔を大きくしたほうが良さそう」）。米袋（漕ぐ）が一人で乗る小を超えず、歩きより少し上になるように（design/snow-buttons の表）
const RIDE_M_PER_WOOD := 30.0  # 倍率 ×1 のとき、これだけ滑るごとに木 1 つ (m)
const RIDE_V_FROM := 8.0       # これより速くなったら、速さでももらえる (m/s)
const RIDE_V_PER_WOOD := 0.75  # 倍率 ×1 のとき、いちばん速い所がこれだけ上がるごとに木 1 つ (m/s)
const RIDE_MIN_GAP := 2.0      # 木の間がこれより詰まったら（倍率 15 より上）、10 個分ずつ真鍮でまとめて縫い込む (m)。真鍮でも詰まれば白蝶貝
## 滑った距離の節目の真鍮は、コンボ（2026-10-30 代表「コンボ性にするとかが良い」）。止まらずに RIDE_COMBO_M 滑るたびに、
## 真鍮が 1 つ・2 つ・3 つ…と増えていく。RIDE_COMBO_KEEP より遅くなるとコンボが切れ、次の節目は 1 つから（距離も数え直す）。
## 真鍮 1 つの値打ちに乗り物の倍率（RIDE_RATE。人数・山・高さは掛けない）を掛ける（2026-10-31。倍率なしだと、漕いで止まらずに滑れる
## 米袋が得をしていた）。糸の上には真鍮をその数だけ縫い込み、倍率で増えた分は、ふつうの滑った分と同じく木の間を詰めて足す
const RIDE_COMBO_M := 80.0     # 2026-10-31 に 50 m から広げた（丘の一回 60〜90 m で 0〜1 回、大きな山の頂上から 260〜290 m で 3 回）
const RIDE_COMBO_KEEP := 1.5   # 2026-10-31 に 3 m/s から下げた（一人で乗る小が、大きな山の中腹の平らで切れないように）
## 乗り物ごとの倍率（2026-10-30 代表「乗り物によって収入倍率を変えたほうが良いな〜。米袋でもそこそこ稼げてしまうし、
## 大きなソリで頑張る理由がなくなってしまう」）。大きいソリは重く、人を集めないと押して登れない。その頑張りがお金でも報われるように。
## 歩いて裁ちばさみで取るのを ×1.0 の基準にして、乗り物はそれより上（2026-10-30 代表「歩いて取る倍率を下げると、1 が 0.3 に
## なってしまうのでは？ ソリの倍率を上げるほうが良いでしょう」）。滑った分（木の出る間隔を詰める）と、
## ソリで拾った斜面のボタン（値打ちに掛ける）の両方に。米袋は 2026-10-31 に ×1.2 から ×1.0（歩きと同じ）に下げた（代表「米袋で結構稼げて
## しまっている」。米袋は、歩くより速く回れる分だけ上で、一人で乗る小を超えないように）
const RIDE_RATE := {"sack": 1.0, "small": 2.3, "mid": 3.3, "large": 5.3}
## 場所の倍率（2026-10-30 代表「山ごと＆標高ごとに倍率と降ってくるボタンを変えましょう」）。ソリで滑った分と拾ったボタンに掛ける（place_rate）。
## 歩いて取るのには掛けない（×1.0 のまま）
const MAP_RATE := {"hill": 1.0, "mountain": 1.5, "grand": 1.5}   # 山ごと: 大きな山は丘より上。大山は大きな山と同じ（高い分は標高で上がる）
## 標高ごと: 高さ 1 m ごとに +3%（丘の頂上 18 m で ×1.54、大きな山の中腹 45 m で ×2.35、頂上 75 m で ×3.25）。滑った分は、木 1 の分を
## 滑った区間のまんなかの高さ（真鍮は速さを超えた所の高さ）、斜面のボタンは拾った所の高さで数える。
## 大きな山の頂上まで押し上げる時間は、中腹までの倍ほど。上の区間の分がそれを上回るように（design/snow-buttons の 1 分あたりの表）
const ALT_RATE := 0.03
## 一緒に乗っている人数のおまけ: 2 人目から 1 人ごとに一人ひとりの取り分が +CREW_BONUS（大に 8 人で +70%）
const CREW_BONUS := 0.1
## ジャンプ台: 宙にいた 1 秒ごとに木 JUMP_PER_SEC 個分 × 倍率（乗り物 × 人数のおまけ × 山 × 着地の高さ）。
## 一回の跳び（宙 0.7〜1.4 秒）が、その場所の斜面のボタン 1〜2 個ぶんになるように（小 65〜81・中 117〜166・大 222〜292、大きな山の 1 つ目の台で）
const JUMP_PER_SEC := 10.0
const JUMP_MIN_AIR := 0.45     # これより短い宙は跳びに数えない (s)。測った中でいちばん短いのは、遅い小の 0.55 秒
const JUMP_CLEAR := 0.35       # ソリの中心が下の面からこれより高ければ宙にいる (m)。tools/kicker_check.gd と同じ
const JUMP_AGAIN := 20.0       # 同じソリが同じ台でもう一度もらえるまで (s)。台のまわりを行き来して稼がないように
const JUMP_SEW_GAP := 0.06     # 着地のあと、ボタンを一つずつ糸に縫い込む間 (s)
const JUMP_CONFETTI := 2.2     # 着地の紙吹雪の大きさと勢い（ふつうの紙吹雪の何倍か）。速く通り過ぎるので大きめに
const RIDE_STOP_T := 1.0       # 0.5 m/s より遅いのがこれだけ続いたら、滑り終わり (s)
const HELPER_SHARE := 1.0 / 3.0   # 押して手伝ったけれど乗らなかった人に届く割合
const HELP_WINDOW := 120.0     # 滑る前のこの秒のうちに押した人を、手伝った人にする（ソリの時計 sled._trail_now）

# ---- 消える（滑りあとと同じ考え方。sled.gd の TRAIL_*）
const LIFE := 200.0            # 埋もれきるまでの時間のまんなか (s)
const LIFE_PATCH := 0.4        # 吹きだまりのまとまりで、残る時間がずれる割合（±）
const LIFE_PATCH_SIZE := 6.0   # 吹きだまりのまとまりの大きさ (m)
const LIFE_SCATTER := 0.35     # 一つずつのばらつき（±）
const BURY_PART := 0.25        # 残る時間のうち、埋もれていく時間の割合
const BURY_MIN := 6.0          # 埋もれていく時間の下限 (s)

# ---- 動き（コマ。12 コマで 1 秒）
const FALL_FRAMES := 34        # 空から降ってくる
const FALL_H := 13.0           # 降り始める高さ (m)
const SEW_FRAMES := 10         # 落ちた所に糸が縫い付く
const POP_UP := 7              # 跳ね上がる
const POP_FLY := 7             # 取った人の体へ飛んでいく
const POP_NEAR_CAM := 2.0      # 飛ぶボタンが、カメラにこれより近いと小さくする (m)
const ROLL_FRAMES := [0, 18, 37, 49, 63, 82, 108, 135, 158, 172, 180]   # 転がるとき、1 回分（180°）のめくれ角の並び（度）

const TAIL_LEN := [0.46, 0.34]   # ほどけた糸の端の長さ (m)
const TAIL_SEG := 7
const THREAD_R := 0.011          # 糸の太さ（半径 m）。遠くでは太く描く（THREAD_FAR）
const THREAD_FAR := 0.0004       # 1 m 離れるごとに足す太さ（遠くからもそよぐ糸が見えるように）
const THREAD_SIDES := 5
const DRAW_NEAR := 45.0          # これより遠いボタンの糸は、描き直さない
const DRAW_MID := 12.0           # これより遠いボタンの糸は、3 コマに 1 度だけ描き直す

var world: Node3D               # main.gd
var auto := true                # 自分で降らせる（確かめの台本は false にして drop_at で置く）
var gust_override := -1.0       # 確かめ用: 0〜1 なら、風の強さをこれに固定する
var buttons := {}               # 番号 → Btn
var crumbs := {}                # 人の番号 → ためている端数（手伝った人の分）
var ride_carry := {}            # 人の番号 → 滑った分の、次の滑りへ持ち越す端数（倍率で木 1 個に満たなかった分）
var stats := {"snip": 0, "value": 0}   # 確かめ用の数（切った数と、その値打ちの合計）
var _shears: Array = []         # 動いている裁ちばさみ {node, a, b, btn, who, f0}
var _cuts: Array = []           # ホスト: はさみで切る予定 {id, who, at}
var _next_id := 1
var _drop_t := {"hill": FIRST_DROP, "mountain": FIRST_DROP, "grand": FIRST_DROP}   # 山ごと
var _burst := {"hill": FIRST_BURST, "mountain": FIRST_BURST, "grand": FIRST_BURST}
var _rng := RandomNumberGenerator.new()
var _spot_jobs := {}            # ホスト: 山 → 途中の置き場所探し（_spot_begin）
var _spot_q: PhysicsShapeQueryParameters3D   # 置き場所の重なりを調べる球（使い回す）
var _noise := FastNoiseLite.new()   # 風
var _life_noise := FastNoiseLite.new()
var _traffic := {}              # ます目 → 重み
var _runs := {}                 # ソリ → {top: 滑り始めの高さ, cells: {ます目: true}}
var _clock := 0.0
var _confetti_mat: StandardMaterial3D
var _thread_mats := {}
var _cam_pos := Vector3.ZERO
var _cam: Camera3D
var _last_frame := -1


class Btn:
	var id: int
	var tier := 0               # TIERS の番号
	var thick := THICK
	var spark: Sprite3D         # 光るボタンのまたたき
	var next_spark := 0.0
	var spark0 := -99
	var r := R
	var at: Vector3             # 雪の上の置き場（世界）
	var up: Vector3
	var yaw := 0.0
	var root: Node3D            # at に置いた、雪面の向きの台（ボタンの座標の原点）
	var body: Node3D            # glb
	var holes: Array = []       # 穴の口（ボタンの座標で、休んでいるとき）
	var anchors: Array = []     # 糸が雪に潜る所（台の座標）
	var knot: Vector3           # ほどけた糸の端の根元（台の座標）
	var tail_dir: Array = []    # 端の休む向き
	var thread: MeshInstance3D
	var mesh: ArrayMesh
	var lid: MeshInstance3D     # かぶさる雪
	var start := 0              # 降り始めるコマ
	var land := 0               # 雪に着くコマ
	var end_f := 0              # 埋もれきるコマ
	var bury_f := 1             # 埋もれていくコマ数
	var state := "fall"         # fall・sew・rest・pop・gone
	var roll0 := -1             # 転がり始めたコマ
	var rolls := 1
	var next_roll := 0.0        # 次に転がれるまでの秒
	var psi := 0.0              # めくれ角（度。風の揺れと転がり）
	var pop0 := -1
	var target: Node3D          # 跳ねたあと飛び込む先（取った人。ソリなら乗っている人）
	var pop_from := Vector3.ZERO
	var drawn := -99
	var sd := 0                 # 見た目のばらつきの種
	var roll_w := Vector3.RIGHT  # 転がる向き（台の座標）
	var cut_bits := false       # 切れた糸の残り（跳ねたあと、しばらく雪に残る）


var _kicks := []                 # ジャンプ台の一覧（_kickers）
var _jump_last := {}             # 「ソリ:台」→ 最後にもらった時刻（_clock）


func _ready() -> void:
	name = "SnowButtons"
	_rng.randomize()
	_noise.seed = 21
	_noise.frequency = 0.04
	_life_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	_life_noise.frequency = 1.0 / LIFE_PATCH_SIZE
	_life_noise.seed = _rng.randi()


## 出来事を出す。ホストが呼ぶ（いまはすぐ配る）
func send(ev: Dictionary) -> void:
	if not ev.has("frame"):
		ev["frame"] = Doll.frame_index() + 1
	_apply(ev)


func _apply(ev: Dictionary) -> void:
	match ev.kind:
		"drop":
			buttons[int(ev.id)] = _make_button(ev)
		"snip":
			var b: Btn = buttons.get(int(ev.id))
			if b == null or not b.state in ["rest", "shear"]:
				return
			var to: Node3D = _person(int(ev.get("by", -1))) if int(ev.get("by", -1)) >= 0 else null
			if to == null and world:
				var s: Node3D = world.get_node_or_null(String(ev.sled))
				to = _rider_of(s) if s else null
			_pop(b, int(ev.frame), to)
		"shear":
			var b: Btn = buttons.get(int(ev.id))
			var who := _person(int(ev.who))
			if b == null or who == null:
				return
			b.state = "shear"
			_start_shears(b, who, int(ev.frame))
		"ride_jump":
			var value: float = ev.value
			_confetti(ev.at, 2 if value >= 100.0 else (1 if value >= 30.0 else 0), JUMP_CONFETTI)
		"share":
			pass   # 財布へは craft.gd の earn。ここは見た目だけ（いまはなし。HUD は earn を聞く）
	happened.emit(ev)


# ================================================================ ホスト: 出す

func _physics_process(dt: float) -> void:
	_clock += dt
	if world == null:
		return
	_track_runs(dt)
	if auto:
		for m in MAP_MAX:
			_drop_t[m] -= dt
			if _drop_t[m] <= 0.0:
				_drop_t[m] = 0.4 if _burst[m] > 0 else _rng.randf_range(MAP_DROP_EVERY[m].x, MAP_DROP_EVERY[m].y)
				_burst[m] -= 1
				if not _spot_jobs.has(m) and _live(m) < int(MAP_MAX[m]):
					_spot_jobs[m] = _spot_begin(m)
		# 置き場所探しは 1 コマに SPOT_PER_TICK か所ずつ（候補 40 か所を一度に調べると、弱い PC で 1 コマに 5〜10 ms かかっていた）
		for m in _spot_jobs.keys():
			var job: Dictionary = _spot_jobs[m]
			if _spot_step(job, SPOT_PER_TICK):
				_spot_jobs.erase(m)
				var p := _spot_end(job)
				if p != Vector3.INF and _live(m) < int(MAP_MAX[m]):
					drop_at(p)
	_check_hits()
	_do_cuts()


## 斜面に出ている数（m を渡すと、その山の分だけ）
func _live(m := "") -> int:
	var n := 0
	for b in buttons.values():
		if b.state != "gone" and b.state != "pop" and (m == "" or map_of(b.at) == m):
			n += 1
	return n


## どの山か: "hill"（丘）か "mountain"（大きな山。麓の窪地から南）か "grand"（大山。東の地面の継ぎ目から東）
static func map_of(p: Vector3) -> String:
	if Grand.on_ground(p.x, p.z):
		return "grand"
	return "mountain" if p.z > Mountain.FOOT_Z else "hill"


## 場所の倍率（山ごと × 標高ごと）。p の高さ（y）で数える
static func place_rate(p: Vector3) -> float:
	return float(MAP_RATE[map_of(p)]) * (1.0 + ALT_RATE * maxf(0.0, p.y))


## 上の素材（真鍮・白蝶貝・螺鈿）の出やすさ（山ごと × 標高ごと）
static func rare_at(p: Vector3) -> float:
	return float(MAP_RARE[map_of(p)]) * (1.0 + RARE_ALT * maxf(0.0, p.y))


## ボタンを降らせる（ホスト）。p は雪の上の点（xz だけ使う。高さと向きはここで決める）。番号を返す
## instant: 確かめ用。降ってくる動きを飛ばして、もう縫い付いた所から始める
func drop_at(p: Vector3, color_i := -1, instant := false, tier := -1) -> int:
	var id := _next_id
	_next_id += 1
	var f0 := Doll.frame_index() + 1
	if instant:
		f0 -= FALL_FRAMES + SEW_FRAMES + 1
	var at := _on_snow(p)
	var life := LIFE * float(MAP_LIFE[map_of(at)]) * maxf(0.2, 1.0 + LIFE_PATCH * clampf(_life_noise.get_noise_2d(at.x, at.z) * 1.6, -1.0, 1.0)
			+ LIFE_SCATTER * _rng.randf_range(-1.0, 1.0))
	var c: String = COLORS[_rng.randi() % COLORS.size() if color_i < 0 else color_i]
	if tier < 0:
		tier = pick_tier(_rng.randf(), rare_at(at))
	send({"kind": "drop", "id": id, "tier": tier, "at": at, "up": _normal(at), "yaw": _rng.randf() * TAU, "color": c,
			"end": f0 + FALL_FRAMES + SEW_FRAMES + int(life * Doll.FPS), "frame": f0})
	return id


## 段を選ぶ: x は 0〜1 の乱数。ほとんど木、たまに真鍮、まれに白蝶貝、ごくまれに螺鈿。rare は上の素材の出やすさ（rare_at）
static func pick_tier(x: float, rare := 1.0) -> int:
	for i in range(TIERS.size() - 1, 0, -1):
		var above := 0.0
		for j in range(i, TIERS.size()):
			above += float(TIERS[j].chance) * rare
		if x > 1.0 - above:
			return i
	return 0


## 雪の上の高さ（見た目の雪面）
func _on_snow(p: Vector3) -> Vector3:
	var y: float = world.height(p.x, p.z) + world.snow_lift(p.x, p.z)
	return Vector3(p.x, y, p.z)


func _normal(p: Vector3) -> Vector3:
	var e := 0.4
	var hx: float = world.height(p.x + e, p.z) - world.height(p.x - e, p.z)
	var hz: float = world.height(p.x, p.z + e) - world.height(p.x, p.z - e)
	return Vector3(-hx / (2.0 * e), 1.0, -hz / (2.0 * e)).normalized()


## 置いてよい所か: ロッジの近くでない、斜面の上（丘）か北の斜面（大きな山）、ほかのボタンから離れている、木や小物に重ならない
func _free_spot(p: Vector3) -> bool:
	var r := Vector2(p.x, p.z).length()
	var m := map_of(p)
	if m == "mountain" or m == "grand":
		var face: bool = Mountain.on_face(p.x, p.z) if m == "mountain" else Grand.on_face(p.x, p.z)
		if not face or _normal(p).y < cos(deg_to_rad(30.0)):
			return false
	elif r < 4.0 or r > 60.0 or world.lodge_weight(p.x, p.z) < 1.0:
		return false
	for b in buttons.values():
		if b.state != "gone" and Vector2(b.at.x - p.x, b.at.z - p.z).length() < AWAY:
			return false
	if not is_inside_tree():
		return true
	if _spot_q == null:
		var sph := SphereShape3D.new()
		sph.radius = 1.4
		_spot_q = PhysicsShapeQueryParameters3D.new()
		_spot_q.shape = sph
	_spot_q.transform = Transform3D(Basis(), _on_snow(p) + Vector3.UP * 1.6)
	for hit in get_world_3d().direct_space_state.intersect_shape(_spot_q, 4):
		var c: Object = hit.collider
		if c is StaticBody3D and (c as Node).get_child_count() > 0 and (c as Node).get_child(0) is CollisionShape3D \
				and ((c as Node).get_child(0) as CollisionShape3D).shape is HeightMapShape3D:
			continue
		if c is RigidBody3D or c is CharacterBody3D:
			continue
		return false
	return true


## 置き場所を選ぶ: 候補をいくつか取り、重み（spot_weight）で引く。m は山（"hill"・"mountain"）
func _pick_spot(m := "hill") -> Vector3:
	var job := _spot_begin(m)
	_spot_step(job, SPOT_CANDS)
	return _spot_end(job)


## 置き場所探しを始める（_spot_step で少しずつ候補を調べ、_spot_end で引く）
func _spot_begin(m: String) -> Dictionary:
	return {"m": m, "cands": [], "total": 0.0, "i": 0}


## 候補を n か所まで調べる。SPOT_CANDS か所調べ終わったら true
func _spot_step(job: Dictionary, n: int) -> bool:
	var m: String = job.m
	var cands: Array = job.cands
	var total: float = job.total
	var i0: int = job.i
	var i1 := mini(i0 + n, SPOT_CANDS)
	job.i = i1
	for i in range(i0, i1):
		var p: Vector3
		var w: float
		if m == "mountain":
			# 大きな山: 北の斜面（滑る所）の上。高い所ほど置かれやすい
			Mountain._build()
			p = Vector3(Mountain.FACE_X + _rng.randf_range(-1.0, 1.0) * Mountain.FACE_W, 0,
					_rng.randf_range(Mountain.BOTTOM_Z + 4.0, Mountain.top_z))
			w = 1.0 + MT_SPOT_ALT * maxf(0.0, world.height(p.x, p.z))
		elif m == "grand":
			# 大山: 西の斜面の上。置かれやすさは大きな山と同じ
			p = Vector3(_rng.randf_range(Grand.BOTTOM_X + 4.0, Grand.SX),  0, Grand.FACE_Z + _rng.randf_range(-1.0, 1.0) * Grand.FACE_W)
			w = 1.0 + MT_SPOT_ALT * maxf(0.0, world.height(p.x, p.z))
		else:
			var a := _rng.randf() * TAU
			var r := _rng.randf_range(SPOT_R.x, SPOT_R.y)
			p = Vector3(cos(a) * r, 0, sin(a) * r)
			w = spot_weight(p)
		if w <= 0.0 or not _free_spot(p):
			continue
		cands.append([p, w])
		total += w
	job.total = total
	return i1 >= SPOT_CANDS


func _spot_end(job: Dictionary) -> Vector3:
	var cands: Array = job.cands
	if cands.is_empty():
		return Vector3.INF
	var pick := _rng.randf() * float(job.total)
	for c in cands:
		pick -= c[1]
		if pick <= 0.0:
			return c[0]
	return cands[cands.size() - 1][0]


## 置き場所の重み。高い所から長く滑るほど通れる所ほど大きい。
## 決めた形: 頂上からふもと（+z）へ下る道の向きほど、頂上に近いほど（そこより下へ滑る人みんなが通る）大きい。
## ただし頂上のすぐ下は遅いので、少し下りてから。滑った跡がたまったら、その重みを足す
func spot_weight(p: Vector3) -> float:
	var r := Vector2(p.x, p.z).length()
	var a := atan2(p.z, p.x)
	var off := absf(wrapf(a - MAIN_DIR, -PI, PI))
	var dir_w := OFF_PATH + (1.0 - OFF_PATH) * exp(-pow(off / MAIN_SPREAD, 2.0))
	var reach := smoothstep(5.0, 10.0, r) * exp(-(r - 10.0) / 22.0)
	return dir_w * reach + TRAFFIC_GAIN * _traffic.get(_cell(p), 0.0)


func _cell(p: Vector3) -> Vector2i:
	return Vector2i(floori(p.x / TRAFFIC_CELL), floori(p.z / TRAFFIC_CELL))


## 滑った跡を数える: 乗って下っているソリが通ったます目を覚えておき、滑り終わったら、その滑りで下った高さ（頂上の高さで割る）を
## 重みとして足す。長く・高くから滑った道ほど重い。古い跡は薄れていく
func _track_runs(dt: float) -> void:
	var fade := pow(0.5, dt / TRAFFIC_HALF)
	if Engine.get_physics_frames() % 60 == 0:
		for c in _traffic.keys():
			_traffic[c] *= pow(fade, 60.0)
			if _traffic[c] < 0.002:
				_traffic.erase(c)
	# 一回の滑り: 乗っている人がいて、誰にも押されて・紐で引かれていなくて、1.5 m/s より速くなったら始まり、
	# 0.5 m/s より遅いのが RIDE_STOP_T 続くか、誰も乗らなくなったら終わり。
	# 押してもらっている・紐で引いてもらっているあいだは、坂の向きによらず数えない（2026-11-08 代表「そりに乗って他人に押して
	# もらってる時もお金が稼げてしまう。できなくしてほしい」。前は押されて登っているときだけ数えなかった）。押し出してもらって
	# 手が離れてから、自分で滑った分だけ。押している途中で止まれば（RIDE_STOP_T）、そこまでの分が入る
	for s in get_tree().get_nodes_in_group("sleds"):
		var sled := s as RigidBody3D
		var v := sled.linear_velocity.length()
		var riding: bool = not sled.riders.is_empty() and not pushed(sled)
		var run: Dictionary = _runs.get(sled, {})
		if run.is_empty():
			if riding and v > 1.5:
				run = {"top": sled.global_position.y, "cells": {}, "dist": 0.0, "best": 0.0, "riders": {}, "slow": 0.0,
						"wood": 0.0, "speed": 0.0, "combo": 0, "combo_d": 0.0, "combos": 0, "sewn": [], "on": {}, "name": String(sled.name),
						"acc": 0.0, "whole": 0, "acc_at": {}, "jump": {}, "jump_q": 0.0, "jump_t": 0.0, "jump_value": 0.0}
				_runs[sled] = run
			else:
				continue
		# 乗っている人の出入り: 降りた人には、乗ってから縫い込まれた分をすぐ入れる。乗った人は、いまの所から数える
		var now_ids := {}
		for r in sled.riders:
			var rid = r.get("id")
			now_ids[int(rid) if rid != null else -1] = true
		for id in run.on.keys():
			if not now_ids.has(id):
				_rider_pay(run, id, sled.global_position, true)
		for id in now_ids:
			if not run.on.has(id):
				run.on[id] = run.sewn.size()
				run.acc_at[id] = run.acc
				run.riders[id] = true
		if riding:
			var hv := Vector2(sled.linear_velocity.x, sled.linear_velocity.z).length()
			run.dist += hv * dt
			if v > 2.0:
				run.cells[_cell(sled.global_position)] = true
			# いまの倍率（乗り物 × 人数のおまけ × 山 × いまの高さ）で、木の出る間を詰める。上限はない（速さの表示の糸の上では、
			# 10 個たまると上の素材に両替して収める。hud.gd）
			var mult := ride_mult(sled) * place_rate(sled.global_position)
			var gain := hv * dt / RIDE_M_PER_WOOD * mult
			run.wood += gain
			if v > run.best:
				var up := (maxf(v, RIDE_V_FROM) - maxf(run.best, RIDE_V_FROM)) / RIDE_V_PER_WOOD * mult
				run.speed += up
				gain += up
				run.best = v
			_ride_add(sled, run, gain, v, mult)
			# 距離の節目のコンボ
			if v < RIDE_COMBO_KEEP:
				if int(run.combo) > 0:
					send({"kind": "ride_combo", "sled": String(sled.name), "n": 0})
				run.combo = 0
				run.combo_d = 0.0
			else:
				run.combo_d += hv * dt
				if run.combo_d >= RIDE_COMBO_M:
					run.combo_d -= RIDE_COMBO_M
					run.combo += 1
					run.combos += run.combo
					send({"kind": "ride_combo", "sled": String(sled.name), "n": int(run.combo)})
					_ride_sew(sled, run, "brass", int(run.combo), v)
					var more: float = 10.0 * run.combo * (float(RIDE_RATE.get(sled.kind, 1.0)) - 1.0)   # 乗り物の倍率で増えた分
					if more > 0.0:
						_ride_add(sled, run, more, v, mult)
			_track_jump(sled, run)
			_jump_sew(sled, run, v, dt, mult)
		run.slow = run.slow + dt if (v < 0.5 or not riding) else 0.0
		if run.slow >= RIDE_STOP_T:
			var drop := (float(run.top) - sled.global_position.y) / maxf(1.0, world.height(0.0, 0.0))
			if drop > 0.05:
				for c in run.cells:
					_traffic[c] = _traffic.get(c, 0.0) + drop
			_runs.erase(sled)
			_ride_pay(sled, run)
	for s in _runs.keys():
		if not is_instance_valid(s):   # 米袋をしまった（ソリが消えた）: 乗っていた人の分を入れる
			var run: Dictionary = _runs[s]
			for id in run.on.keys():
				_rider_pay(run, id, Vector3.INF, true)
			_runs.erase(s)


## ジャンプ台の一覧: {key, lip, f}（山の名前と番号、縁の点、飛ぶ向き）
func _kickers() -> Array:
	if _kicks.is_empty():
		for i in Mountain.KICKERS.size():
			var k := Mountain.kicker(i)
			_kicks.append({"key": "m%d" % i, "lip": k.lip, "f": k.f})
		for i in Grand.KICKERS.size():
			var k := Grand.kicker(i)
			_kicks.append({"key": "g%d" % i, "lip": k.lip, "f": k.f})
	return _kicks


## 踏み切りの坂を縁へ向かって上っているソリの台（なければ空）
func _ramp_under(sled: RigidBody3D) -> Dictionary:
	var p := Vector2(sled.global_position.x, sled.global_position.z)
	var vel := Vector2(sled.linear_velocity.x, sled.linear_velocity.z)
	for k in _kickers():
		var d: Vector2 = p - k.lip
		if d.length_squared() > 49.0 or vel.dot(k.f) <= 0.0:
			continue
		var along: float = d.dot(k.f)
		if along > -Mountain.KICK_L and along < 0.0 and absf(d.cross(k.f)) < Mountain.KICK_W * 0.5 + 0.5:
			return k
	return {}


## 跳びを見張る: 坂を上って縁を越え、宙に出て、下の面に戻ったら着地。ただ台の脇を通っただけでは数えない
func _track_jump(sled: RigidBody3D, run: Dictionary) -> void:
	var j: Dictionary = run.jump
	if j.is_empty():
		var k := _ramp_under(sled)
		if not k.is_empty():
			run.jump = {"key": k.key, "lip": k.lip, "f": k.f, "air": 0.0}
		return
	var p := sled.global_position
	var along: float = (Vector2(p.x, p.z) - (j.lip as Vector2)).dot(j.f)
	if float(j.air) <= 0.0 and (along < -Mountain.KICK_L - 1.0 or along > Mountain.KICK_L + 4.0):
		run.jump = {}   # 飛ばないまま坂から出た
		return
	var q := PhysicsRayQueryParameters3D.create(p + Vector3.UP * 0.05, p + Vector3.DOWN * 40.0)
	q.exclude = [sled.get_rid()]
	var hit := sled.get_world_3d().direct_space_state.intersect_ray(q)
	var below: float = hit.position.y if not hit.is_empty() else world.height(p.x, p.z)
	if p.y - below > JUMP_CLEAR:
		j.air = float(j.air) + get_physics_process_delta_time()
	elif float(j.air) > 0.0:
		run.jump = {}
		if float(j.air) >= JUMP_MIN_AIR:
			_jump_pay(sled, run, j)


## 着地した跳びの分を、縫い込む番に入れる。紙吹雪はソリの少し先（乗っている人の目の前を流れる）
func _jump_pay(sled: RigidBody3D, run: Dictionary, j: Dictionary) -> void:
	var key := "%d:%s" % [sled.get_instance_id(), j.key]
	if _clock - float(_jump_last.get(key, -INF)) < JUMP_AGAIN:
		return
	_jump_last[key] = _clock
	var p := sled.global_position
	var value: float = float(j.air) * JUMP_PER_SEC * ride_mult(sled) * place_rate(p)
	run.jump_q += value
	run.jump_value += value
	var vel := Vector3(sled.linear_velocity.x, 0.0, sled.linear_velocity.z)
	send({"kind": "ride_jump", "sled": String(sled.name), "air": j.air, "value": value, "at": p + vel * 0.5 + Vector3.UP * 0.5})


## 跳びの分を一つずつ糸に縫い込む。100 個分は白蝶貝、10 個分は真鍮、残りは滑った分の端数へ
func _jump_sew(sled: RigidBody3D, run: Dictionary, v: float, dt: float, mult: float) -> void:
	if float(run.jump_q) <= 0.0:
		return
	run.jump_t -= dt
	if float(run.jump_t) > 0.0:
		return
	run.jump_t = JUMP_SEW_GAP
	var q: float = run.jump_q
	var val := 100 if q >= 100.0 else (10 if q >= 10.0 else 0)
	if val == 0:
		run.jump_q = 0.0
		_ride_add(sled, run, q, v, mult)
		return
	run.jump_q = q - val
	_ride_sew(sled, run, LOOK_OF[val], 1, v)


## まだ縫い込んでいない跳びの分を、端数へ移す（降りた・止まった。端数はそのときボタンにして入る）
func _jump_flush(run: Dictionary) -> void:
	run.acc += float(run.jump_q)
	run.jump_q = 0.0


## いまの倍率: 乗り物の倍率 × 人数のおまけ（いま乗っている人数で）
func ride_mult(sled: RigidBody3D) -> float:
	return float(RIDE_RATE.get(sled.kind, 1.0)) * (1.0 + CREW_BONUS * maxi(0, sled.riders.size() - 1))


## 倍率 mult のとき、一つずつ縫い込むボタンの値打ち: 木の間（RIDE_M_PER_WOOD ÷ mult）が RIDE_MIN_GAP より詰まったら 10 個分ずつ（真鍮）、
## それでも詰まれば 100 個分ずつ（白蝶貝）
static func ride_unit(mult: float) -> int:
	var u := 1
	while u < 1000 and RIDE_M_PER_WOOD * u / maxf(mult, 0.001) < RIDE_MIN_GAP:
		u *= 10
	return u


## 滑った分 gain（木の何個分。倍率を掛けたあと）をためておき、一つ分（ride_unit）に届くたびに糸の上に縫い込む。
## 届かない分は糸くずとして見せる（ride_lint。いまの一つ分に対する割合）
func _ride_add(sled: RigidBody3D, run: Dictionary, gain: float, v: float, mult: float) -> void:
	run.acc += gain
	var u := ride_unit(mult)
	while float(run.acc) - float(run.whole) >= u - 0.0001:
		_ride_sew(sled, run, LOOK_OF[u], 1, v, false)
	send({"kind": "ride_lint", "sled": String(sled.name), "frac": (float(run.acc) - float(run.whole)) / u})


## 糸の上に、look のボタンを n 個縫い込む。add: ためた分（acc）にも足す（コンボの真鍮）
func _ride_sew(sled: RigidBody3D, run: Dictionary, look: String, n: int, v: float, add := true) -> void:
	var val: int = VALUE_OF[look]
	for i in n:
		if add:
			run.acc += val
		run.whole += val
		run.sewn.append(look)
		send({"kind": "ride_mark", "sled": String(sled.name), "look": look, "speed": v})


## 乗っていた一人 id に、乗ってから縫い込まれた分を入れる（降りた・止まった）。番号のない人（確かめの人形）には入れない。
## 木 1 個に満たない端数は、その人が次の滑りへ持ち越す（ride_carry）。持ち越しが 1 を超えたら、木を足して入れる
func _rider_pay(run: Dictionary, id: int, at: Vector3, left: bool) -> void:
	_jump_flush(run)
	var from: int = run.on.get(id, 0)
	var acc0: float = run.acc_at.get(id, 0.0)
	run.on.erase(id)
	if id < 0:
		return
	var pieces: Array = run.sewn.slice(from)
	var n := 0
	for look in pieces:
		n += int(VALUE_OF[look])
	var carry: float = ride_carry.get(id, 0.0) + maxf(0.0, float(run.acc) - acc0 - n)
	var extra := floori(carry + 0.0001)
	carry -= extra
	ride_carry[id] = carry
	for i in extra:
		pieces.append("wood")
	n += extra
	if n <= 0:
		send({"kind": "ride_pay_one", "sled": String(run.name), "who": id, "sewn": [], "n": 0, "left": left, "carry": carry})
		return
	send({"kind": "ride_pay_one", "sled": String(run.name), "who": id, "sewn": pieces, "n": n, "left": left, "carry": carry})
	_pay({id: n}, at, "spool", pieces, n)


# ================================================================ ホスト: 取る

## 押してもらっている・紐で引いてもらっているソリ（sled.gd の pushers。前のコマで押した・張った紐で引いた人の数）。
## 乗っている人は稼げない（滑った分も、斜面のボタンも。空のソリを押すのと同じ）。押した・引いた人の取り分（HELPER_SHARE）は、
## 手を離してから乗っている人が自分で滑って稼いだ分から、前と同じく入る
static func pushed(sled: RigidBody3D) -> bool:
	return sled.pushers > 0


## 乗っている人のいる、動いているソリの滑り木が、休んでいるボタンの上を通ったら糸を切る（押してもらっているソリは切らない）
func _check_hits() -> void:
	for s in get_tree().get_nodes_in_group("sleds"):
		var sled := s as RigidBody3D
		if sled.riders.is_empty() or sled.linear_velocity.length() < MIN_SPEED or pushed(sled):
			continue
		var c := sled.global_position
		var segs := runner_segments(sled)
		var belly: bool = sled.kind in BELLY
		for b in buttons.values():
			if b.state != "rest" or b.at.distance_squared_to(c) > 64.0:
				continue
			if _under_runner(b, segs) or (belly and _under_belly(sled, b)):
				_snip(sled, b)


## 胴の下（左右の滑り木のあいだ、滑り木の前後の長さ）をボタンが通るか
func _under_belly(sled: RigidBody3D, b: Btn) -> bool:
	var lp := sled.to_local(b.at)
	return absf(lp.y) < 0.8 and absf(lp.x) < sled.RUNNER_X and absf(lp.z) < sled.RUNNER_Z + 0.1 + b.r


## 滑り木（左右の 2 本）の、雪に触れる線（世界）
static func runner_segments(sled: RigidBody3D) -> Array:
	var out := []
	for sx in [-sled.RUNNER_X, sled.RUNNER_X]:
		out.append([sled.to_global(Vector3(sx, 0, -sled.RUNNER_Z - 0.1)), sled.to_global(Vector3(sx, 0, sled.RUNNER_Z + 0.1))])
	return out


func _under_runner(b: Btn, segs: Array) -> bool:
	for sg in segs:
		var a: Vector3 = sg[0]
		var e: Vector3 = sg[1]
		if absf((a.y + e.y) * 0.5 - b.at.y) > 0.8:
			continue
		var p := Geometry3D.get_closest_point_to_segment(Vector3(b.at.x, 0, b.at.z), Vector3(a.x, 0, a.z), Vector3(e.x, 0, e.z))
		if Vector2(p.x - b.at.x, p.z - b.at.z).length() < b.r + HIT:
			return true
	return false


func _snip(sled: RigidBody3D, b: Btn) -> void:
	send({"kind": "snip", "id": b.id, "sled": String(sled.name), "by": -1, "at": b.at})
	stats.snip += 1
	stats.value += int(TIERS[b.tier].value)
	_share(sled, b.id, int(TIERS[b.tier].value), b.at)


## 切ったボタンを分ける: 値打ち n に乗り物の倍率（RIDE_RATE。人数のおまけは掛けない。2026-10-30 代表「乗り物の倍率だけ（C）」）を掛け、
## 乗っていた全員にその分、押して手伝ったけれど乗らなかった人にその HELPER_SHARE。木 1 個に満たない端数は、乗っていた人は
## 滑った分と同じく持ち越し（ride_carry。速さの表示の糸くず）、手伝った人はためる（crumbs）
func _share(sled: RigidBody3D, id_: int, n: int, at: Vector3) -> void:
	var v := n * float(RIDE_RATE.get(sled.kind, 1.0)) * place_rate(at)
	var rider_ids: Array = sled.riders.map(func(r): return r.get("id"))
	var g := _gives(sled, rider_ids, v)
	var gives := {}
	for who in g.gives:   # 手伝った人の分
		if not who in rider_ids:
			gives[who] = g.gives[who]
	for id in rider_ids:   # 乗っていた人の分: 持ち越しの端数に足して、木 1 個分ずつ
		if id == null or int(id) < 0:
			continue
		var c: float = ride_carry.get(int(id), 0.0) + v
		var whole := floori(c + 0.0001)
		ride_carry[int(id)] = c - whole
		if whole > 0:
			gives[int(id)] = whole
		send({"kind": "ride_carry", "who": int(id), "carry": ride_carry[int(id)]})
	send({"kind": "share", "id": id_, "gives": gives, "parts": g.parts, "value": v, "at": at})
	_pay(gives, at, "", [], -1, id_)


## 財布へ（craft.gd の earn）。from: "spool" なら、画面では速さの表示の糸の上から飛ぶ。
## pieces は飛ぶボタンの並び（滑った分は縫い込んだ順）。全部（full）をもらった人にだけ付ける（手伝った人の分は段ごとに分けて飛ぶ）。
## btn は切ったボタンの番号（画面では、そのボタンが体に入り終えてから、体から飛ぶ。into_body）
func _pay(gives: Dictionary, at: Vector3, from := "", pieces := [], full := -1, btn := -1) -> void:
	var craft: Node = world.get("craft") if world else null
	if craft:
		for who in gives:
			var ev := {"kind": "earn", "who": who, "n": gives[who], "at": at, "from": from}
			if btn >= 0:
				ev["btn"] = btn
			if not pieces.is_empty() and int(gives[who]) == full:
				ev["pieces"] = pieces.duplicate()
			craft.send(ev)


## 分け方: 乗っていた人（番号の配列）に n ずつ（整数に切り下げ）、押して手伝ったけれど乗らなかった人に n × HELPER_SHARE（端数はためる）
func _gives(sled: RigidBody3D, rider_ids: Array, n: float) -> Dictionary:
	var gives := {}
	var parts := {}
	var riders := []
	for id in rider_ids:
		if id != null and int(id) >= 0:
			riders.append(int(id))
			gives[int(id)] = floori(n + 0.0001)
	var helped: Dictionary = sled.get("helped") if sled.get("helped") != null else {}
	for h in helped:
		if not is_instance_valid(h) or sled._trail_now - float(helped[h]) > HELP_WINDOW:
			continue
		var id = h.get("id")
		if id == null or int(id) < 0 or int(id) in riders:
			continue
		var c: float = crumbs.get(int(id), 0.0) + n * HELPER_SHARE
		var whole := floori(c + 0.0001)
		crumbs[int(id)] = c - whole
		parts[int(id)] = crumbs[int(id)]
		if whole > 0:
			gives[int(id)] = whole
	return {"gives": gives, "parts": parts}


# ================================================================ ホスト: 歩いて裁ちばさみで取る

## 人の番号から、その人（emotes.gd の登録）
func _person(id: int) -> Node3D:
	var hub: Node = world.get_node_or_null("Emotes") if world else null
	return hub.who_of(id) if hub and id >= 0 else null


## 人 p が歩いてはさみで取れるボタン（いちばん近いもの。なければ null）: 近く、向いていて、休んでいる
func reachable(p: Node3D) -> Btn:
	var best: Btn = null
	var bd := SHEAR_REACH
	var fwd := -p.global_basis.z
	fwd.y = 0
	for b in buttons.values():
		if b.state != "rest":
			continue
		var d: Vector3 = b.at - p.global_position
		if absf(d.y) > 1.3:
			continue
		d.y = 0
		var l := d.length()
		if l < bd and (l < 0.5 or fwd.normalized().dot(d / l) > 0.3):
			bd = l
			best = b
	return best


## 歩いてきた人 who（番号）が F を押した（player.gd）。取れるボタンがあれば、はさみを出す。断られたら false
func request_cut(who: int) -> bool:
	var p := _person(who)
	var b := reachable(p) if p else null
	if b == null:
		return false
	var f := Doll.frame_index() + 1
	send({"kind": "shear", "id": b.id, "who": who, "frame": f})
	_cuts.append({"id": b.id, "who": who, "at": f + SHEAR_CUT})
	return true


## はさみで切る予定のコマが来たら、糸を切って、切った人だけに分ける
func _do_cuts() -> void:
	var f := Doll.frame_index()
	for c in _cuts.duplicate():
		if f < int(c.at):
			continue
		_cuts.erase(c)
		var b: Btn = buttons.get(int(c.id))
		if b == null or b.state != "shear":
			continue
		var n := int(TIERS[b.tier].value)
		send({"kind": "snip", "id": b.id, "sled": "", "by": int(c.who), "at": b.at, "frame": f})
		stats.snip += 1
		stats.value += n
		# 歩いて取るのは ×1.0 のまま（2026-10-30 代表）。乗り物の倍率も場所の倍率も掛けない。木 1 個は 1
		send({"kind": "share", "id": b.id, "gives": {int(c.who): n}, "parts": {}, "value": n, "at": b.at})
		_pay({int(c.who): n}, b.at, "", [], -1, b.id)


# ================================================================ ホスト: 滑った距離と速さ

## 一回の滑り（乗って滑り出してから止まるまで）が終わった: まだ乗っている人に、それぞれ乗ってから縫い込まれた分を入れ、
## 押して手伝ったけれど乗らなかった人に、滑り全体の分の HELPER_SHARE を入れる
func _ride_pay(sled: RigidBody3D, run: Dictionary) -> void:
	for id in run.on.keys():
		_rider_pay(run, id, sled.global_position, false)
	var dist: float = run.dist
	var n: int = run.whole   # 倍率を掛けたあとの、滑り全体の分（はじめから乗っていた人の取り分）
	if n <= 0 and float(run.acc) <= 0.0:
		return
	var g := _gives(sled, run.riders.keys(), n)
	var helpers := {}
	for who in g.gives:
		if not run.riders.has(who):
			helpers[who] = g.gives[who]
	# wood は滑った距離の分、speed は速さの分（どちらも倍率を掛けたあと、端数こみ）、brass はコンボの真鍮の数。
	# value は縫い込んだ値打ち（端数 acc は持ち越しの元）
	send({"kind": "ride_pay", "sled": String(sled.name), "dist": dist, "wood": run.wood, "speed": run.speed, "brass": run.combos, "jump": run.jump_value,
			"value": n, "acc": run.acc, "sewn": run.sewn, "gives": helpers})
	_pay(helpers, sled.global_position)


# ================================================================ 見た目

func _make_button(ev: Dictionary) -> Btn:
	var b := Btn.new()
	b.id = int(ev.id)
	b.at = ev.at
	b.up = ev.up
	b.yaw = float(ev.yaw)
	b.start = int(ev.frame)
	b.land = b.start + FALL_FRAMES
	b.end_f = int(ev.end)
	b.bury_f = int(maxf(BURY_MIN, (b.end_f - b.land) / float(Doll.FPS) * BURY_PART) * Doll.FPS)
	b.sd = absi(hash(b.id * 7919 + 13))
	b.next_roll = 3.0 + float(b.sd % 700) / 100.0
	b.root = Node3D.new()
	b.root.name = "Button%d" % b.id
	var bs := Basis(Quaternion(Vector3.UP, b.up.normalized())) * Basis(Vector3.UP, b.yaw)
	b.root.transform = Transform3D(bs, b.at)
	add_child(b.root)
	b.tier = clampi(int(ev.get("tier", 0)), 0, TIERS.size() - 1)
	var spec: Dictionary = TIERS[b.tier]
	b.r = spec.r
	b.thick = spec.thick
	b.body = Props.make(GLB_DIR + String(spec.glb) + ".glb")
	b.root.add_child(b.body)
	var marks := []
	for k in 4:
		var h := b.body.find_child("hole_%d" % k, true, false) as Node3D
		if h:
			marks.append(h.position)
	if marks.size() == 2:
		# 穴 2 つ: 糸は 2 つの穴のあいだを 2 回渡る（少しずらした 2 本）。× の組（0 と 2、1 と 3）に合わせて並べる
		var side: Vector3 = (marks[1] - marks[0]).cross(Vector3.UP).normalized() * 0.009
		marks = [marks[0] + side, marks[0] - side, marks[1] + side, marks[1] - side]
	for k in 4:
		b.holes.append(marks[k] if k < marks.size() else Vector3(cos(PI / 4 + PI / 2 * k), 0.7, sin(PI / 4 + PI / 2 * k)) * b.r * 0.3)
	for k in 4:
		var hp: Vector3 = b.holes[k]
		b.anchors.append(Vector3(hp.x * 1.25, -0.01, hp.z * 1.25))
	var ka := float(b.sd % 628) / 100.0
	b.knot = Vector3(cos(ka), 0, sin(ka)) * b.r * 0.92
	for k in 2:
		var ta := ka + (0.5 if k == 0 else -0.6)
		b.tail_dir.append(Vector3(cos(ta), 0, sin(ta)))
	b.mesh = ArrayMesh.new()
	b.thread = MeshInstance3D.new()
	b.thread.mesh = b.mesh
	b.thread.material_override = _thread_mat(Color(ev.color))
	b.thread.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	b.root.add_child(b.thread)
	b.lid = MeshInstance3D.new()
	var lm := SphereMesh.new()
	lm.radius = b.r * 1.25
	lm.height = b.r * 0.7
	lm.radial_segments = 16
	lm.rings = 6
	b.lid.mesh = lm
	b.lid.material_override = _lid_mat()
	b.lid.visible = false
	b.root.add_child(b.lid)
	if spec.spark != null:
		b.spark = Sprite3D.new()
		b.spark.texture = _spark_tex()
		b.spark.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		b.spark.fixed_size = true
		b.spark.pixel_size = SPARK_PX
		b.spark.shaded = false
		b.spark.double_sided = true
		b.spark.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED
		b.spark.modulate = Color(spec.spark, 0.0)
		b.spark.position = Vector3(0, b.thick + 0.06, 0)
		b.spark.render_priority = 2
		b.body.add_child(b.spark)
		b.next_spark = float(b.sd % 100) / 100.0
	b.root.visible = false
	return b


static var _spark: ImageTexture

## またたきの星: 4 本の細い光の筋と、まんなかのにじみ（白。色は modulate）
static func _spark_tex() -> ImageTexture:
	if _spark:
		return _spark
	var n := 64
	var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
	for y in n:
		for x in n:
			var p := Vector2(x - n / 2.0 + 0.5, y - n / 2.0 + 0.5) / (n / 2.0)
			var core := exp(-p.length_squared() * 18.0)
			var ray := exp(-absf(p.x) * 22.0) * maxf(0.0, 1.0 - absf(p.y)) + exp(-absf(p.y) * 22.0) * maxf(0.0, 1.0 - absf(p.x))
			var diag := Vector2(p.x + p.y, p.x - p.y) * 0.7071
			ray += 0.35 * (exp(-absf(diag.x) * 30.0) * maxf(0.0, 1.0 - absf(diag.y) * 1.6) + exp(-absf(diag.y) * 30.0) * maxf(0.0, 1.0 - absf(diag.x) * 1.6))
			img.set_pixel(x, y, Color(1, 1, 1, clampf(core + ray * 0.9, 0.0, 1.0)))
	_spark = ImageTexture.create_from_image(img)
	return _spark


## またたき（12 コマ）: いつもは小さく薄く光り、ときどき大きくきらっと（4 コマ）。螺鈿は色が虹色に移る
func _twinkle(b: Btn, f: int, bury: float) -> void:
	if b.spark == null:
		return
	b.next_spark -= 1.0 / Doll.FPS
	if b.next_spark <= 0.0:
		b.spark0 = f
		var k := 1.0 - 0.3 * (b.tier - 1)
		b.next_spark = lerpf(SPARK_EVERY.x, SPARK_EVERY.y, float((b.sd + f) % 100) / 100.0) * k
	var shape: Array = [1.0, 1.7, 1.25, 0.7]
	var j := f - b.spark0
	var big: float = shape[j] if j >= 0 and j < shape.size() else 0.0
	var col: Color = TIERS[b.tier].spark
	if b.tier == 3:
		col = Color.from_hsv(fposmod(f * 0.07 + b.sd * 0.01, 1.0), 0.45, 1.0)
	var a := (0.45 + 0.55 * minf(big, 1.0)) * (1.0 - bury)
	b.spark.modulate = Color(col, a)
	var sc := (0.55 + big * 0.9) * (1.0 - 0.5 * bury)
	b.spark.scale = Vector3.ONE * sc
	b.spark.rotation.z = big * 0.3 + (f % 4) * 0.04


func _thread_mat(c: Color) -> StandardMaterial3D:
	var key := c.to_html(false)
	if not _thread_mats.has(key):
		var m: StandardMaterial3D = Rope.material().duplicate()
		m.albedo_color = c * 1.15
		m.rim = 0.35
		_thread_mats[key] = m
	return _thread_mats[key]


static var _lid: StandardMaterial3D

static func _lid_mat() -> StandardMaterial3D:
	if _lid == null:
		_lid = Look.snow()
	return _lid


func _process(_dt: float) -> void:
	var cam := get_viewport().get_camera_3d()
	_cam = cam
	if cam:
		_cam_pos = cam.global_position
	var f := Doll.frame_index()
	var t := f / float(Doll.FPS)   # 風もコマ撮り: 12 コマの時刻で読む
	var stepped := f != _last_frame
	_last_frame = f
	if not stepped:
		return
	_update_shears(f)
	for id in buttons.keys():
		var b: Btn = buttons[id]
		_update_button(b, f, t)
		if b.state == "gone":
			if is_instance_valid(b.root):
				b.root.queue_free()
			buttons.erase(id)


## 風の向き（水平）と、その場の強さ 0〜1（ときどき強い突風）
func wind(p: Vector3, t: float) -> Array:
	var a := 0.7 + 0.9 * _noise.get_noise_1d(t * 0.6)
	var g := clampf(0.5 + 0.9 * _noise.get_noise_3d(p.x * 1.5, p.z * 1.5, t * 6.0), 0.0, 1.0)
	if gust_override >= 0.0:
		g = gust_override
	return [Vector3(cos(a), 0, sin(a)), g]


func _update_button(b: Btn, f: int, t: float) -> void:
	if b.state == "gone":
		return
	if f < b.start:
		return
	b.root.visible = true
	match b.state:
		"fall":
			if f >= b.land:
				b.state = "sew"
				_audio("land", b.at, f)
				_audio("sew", b.at, f + 2)
				_puff(b.at, b.up, 0.4)
			else:
				_pose_fall(b, f)
				_draw_thread(b, f, t)
				return
		"sew":
			if f >= b.land + SEW_FRAMES:
				b.state = "rest"
		"pop":
			_pose_pop(b, f)
			_draw_thread(b, f, t)
			_twinkle(b, f, 0.0)
			return
		"shear":   # はさみが来るのを待つ（風でめくれず、じっと）
			_draw_thread(b, f, t)
			_twinkle(b, f, 0.0)
			return
	if b.state in ["sew", "rest"]:
		# 埋もれる
		if f >= b.end_f:
			b.state = "gone"
			b.root.visible = false
			return
		var bury := clampf(float(f - (b.end_f - b.bury_f)) / b.bury_f, 0.0, 1.0)
		_pose_rest(b, f, t, bury)
		_draw_thread(b, f, t, bury)
		_twinkle(b, f, bury)


## 降ってくる: 木の葉のように左右へ揺れ、揺れに合わせて傾きながら、ゆっくり落ちる
func _pose_fall(b: Btn, f: int) -> void:
	var k := float(f - b.start) / FALL_FRAMES                  # 0 → 1
	var h := FALL_H * (1.0 - k) * (1.0 - 0.35 * k)                 # 終わりほどゆっくり
	var ph := float(f - b.start) / 12.0 * TAU / 1.3 + float(b.sd % 100) / 16.0
	var sway := sin(ph) * 1.1 * (1.0 - k * 0.8)
	var side := Vector3(cos(b.sd % 7), 0, sin(b.sd % 7))
	var tilt := cos(ph) * 0.6 * (1.0 - k * 0.7)
	var spin := k * 2.5
	var bs := Basis(side.cross(Vector3.UP).normalized(), tilt) * Basis(Vector3.UP, spin)
	b.body.transform = Transform3D(bs, Vector3(0, h, 0) + side * sway + Vector3(0.6, 0, 0.4) * (1.0 - k) * 2.0)
	b.lid.visible = false


## 休んでいる: 風でふわっとめくれ、ときどき（強い突風）ころころ転がって、糸に引かれて戻る
func _pose_rest(b: Btn, f: int, t: float, bury: float) -> void:
	var w := wind(b.at, t)
	var wd: Vector3 = b.root.global_basis.inverse() * (w[0] as Vector3)
	wd.y = 0
	wd = wd.normalized() if wd.length() > 0.01 else Vector3.RIGHT
	var g: float = w[1] * (1.0 - bury)
	b.next_roll -= 1.0 / Doll.FPS
	if b.roll0 < 0 and b.state == "rest" and g > 0.85 and b.next_roll <= 0.0 and bury <= 0.0:
		b.roll0 = f
		b.rolls = 2 if (b.sd + f) % 3 == 0 else 1
		b.next_roll = 8.0 + float((b.sd + f) % 1200) / 100.0
		b.roll_w = wd
	var psi := 0.0
	var lift := 0.0
	if b.roll0 >= 0:
		wd = b.roll_w
		psi = _roll_angle(b, f - b.roll0)
		if psi < 0.0:
			b.roll0 = -1
			psi = 0.0
	if b.roll0 < 0:
		# ふわっとめくれる: 突風で風上の縁が持ち上がる（コマごとに少し震える）
		var flut := smoothstep(0.45, 0.95, g)
		psi = flut * (15.0 + 6.0 * sin(f * 1.7 + b.sd))
		lift = flut * 0.035
	b.psi = psi
	b.body.transform = _flip(b, wd, psi, lift)
	b.body.position -= Vector3.UP * bury * b.thick * 1.4
	b.lid.visible = bury > 0.0
	if bury > 0.0:
		b.lid.scale = Vector3(1.0, smoothstep(0.0, 1.0, bury) * 1.0 + 0.02, 1.0) * lerpf(0.6, 1.0, bury)
		b.lid.position = Vector3(0, -b.r * 0.35 * (1.0 - bury) - 0.02, 0)


## 確かめ用: 置いてあるボタンを全部片づける
func clear() -> void:
	for b in buttons.values():
		if is_instance_valid(b.root):
			b.root.queue_free()
	buttons.clear()
	_spot_jobs.clear()


## 確かめ用: 番号 id のボタンを、いま風下（向き wd・世界）へ rolls 回転がす
func force_roll(id: int, rolls: int, wd: Vector3) -> void:
	var b: Btn = buttons[id]
	var l := b.root.global_basis.inverse() * wd
	l.y = 0
	b.roll_w = l.normalized()
	b.roll0 = Doll.frame_index() + 1
	b.rolls = rolls


## 確かめ用: 番号 id のボタン（Btn。なければ null）
func button(id: int) -> Btn:
	return buttons.get(id)


## 転がる角の並び（度）。1 回か 2 回めくれて、少し止まり（糸がぴんと張る）、引かれて戻る。終われば -1
func _roll_angle(b: Btn, k: int) -> float:
	var one: Array = ROLL_FRAMES
	var out := []
	for a in one:
		out.append(float(a))
	if b.rolls == 2:
		for a in one.slice(1):
			out.append(180.0 + float(a))
	var top: float = out[out.size() - 1]
	for i in 3:   # 張って止まる。少し戻りかけて震える
		out.append(top - (6.0 if i == 1 else 0.0))
	var back := []
	for a in one:   # 引かれて戻る（同じ並びを逆に、少し速く）
		back.append(float(a))
	back.reverse()
	for n in b.rolls:
		for i in range(0, back.size(), 2 if n == 0 else 1):
			out.append(back[i] + 180.0 * (b.rolls - 1 - n))
	out.append(0.0)
	if k < 0:
		return 0.0
	return out[k] if k < out.size() else -1.0


## めくれ角 psi（度。0〜360）のときのボタンの置き方。風下の縁を軸に、風上の縁が持ち上がってめくれる。
## 180° を超えたら、裏返ったボタンが次の縁を軸にもう一度めくれる
func _flip(b: Btn, wd: Vector3, psi: float, lift: float) -> Transform3D:
	var ax := Vector3.UP.cross(wd).normalized()
	var n := int(clampf(floorf(psi / 180.0), 0.0, 1.0))
	var p := psi - 180.0 * n
	var base := Transform3D()
	if n == 1:
		var piv0 := wd * b.r + Vector3.UP * b.thick * 0.5
		base = Transform3D(Basis(ax, PI), piv0 - Basis(ax, PI) * piv0)
	var piv := wd * (b.r + 2.0 * b.r * n) + Vector3.UP * b.thick * 0.5
	var rot := Basis(ax, deg_to_rad(p))
	var tr := Transform3D(rot, piv - rot * piv) * base
	tr.origin += Vector3.UP * lift
	return tr


## 跳ね上がって、取った人の体（胸）へ飛び込む
func _pose_pop(b: Btn, f: int) -> void:
	var k := f - b.pop0
	if k < 0:
		return
	var top := Vector3.UP * 1.5
	var spin := Basis(Vector3(1, 0, 0.4).normalized(), k * 0.9) * Basis(Vector3.UP, k * 0.5)
	if k <= POP_UP:
		var u := float(k) / POP_UP
		var y := top.y * (1.0 - pow(1.0 - u, 2.0))   # ぽんと上がって、上で止まりかける
		b.body.transform = Transform3D(spin.scaled(Vector3.ONE * _near_cam(b.root.to_global(Vector3(0, y, 0)))), Vector3(0, y, 0))
		if k == 0:
			b.pop_from = b.root.to_global(Vector3(0, y, 0))
		return
	var u2 := float(k - POP_UP) / POP_FLY
	if u2 > 1.0 or b.target == null or not is_instance_valid(b.target):
		b.state = "gone"
		b.root.visible = false
		return
	var from := b.root.to_global(top)
	var to := chest_of(b.target)
	var p := from.lerp(to, u2 * u2) + Vector3.UP * sin(u2 * PI) * 0.8
	var sc := lerpf(1.0, 0.35, u2 * u2) * _near_cam(p)
	b.body.global_transform = Transform3D(b.root.global_basis * spin.scaled(Vector3.ONE * sc), p)


## カメラのすぐ近くの、跳ねたボタンの縮め方（一人称で、自分の下で切れて跳ね上がるときや、自分の胸へ来るときは、
## 目の前を通るので小さく。画面いっぱいにならない）
func _near_cam(p: Vector3) -> float:
	var cam := get_viewport().get_camera_3d()
	return clampf(p.distance_to(cam.global_position) / POP_NEAR_CAM, 0.15, 1.0) if cam else 1.0


func _pop(b: Btn, f: int, to: Node3D) -> void:
	b.state = "pop"
	b.pop0 = f
	b.target = to
	b.roll0 = -1
	b.lid.visible = false
	b.cut_bits = true
	_audio("snap", b.at, f, 0, to)
	_audio("pop", b.at, f + 1, 0, to)   # 素材ごとの取得音は、財布に入る瞬間に耳元で（craft_ui.gd → audio.gd の coin）
	_confetti(b.at + b.up * 0.15, b.tier)
	# 切れた糸の残りは、しばらく雪に残って消える
	get_tree().create_timer(4.0).timeout.connect(func() -> void:
		if is_instance_valid(b.thread):
			b.thread.visible = false)


## ソリで切ったボタンが飛び込む人: 自分が乗っていれば自分（この画面で、自分の体に入って自分の財布へ）、ほかは前の席の人。
## 誰も乗っていなければソリ
func _rider_of(sled: Node3D) -> Node3D:
	var rs = sled.get("riders")
	if rs == null:
		return sled
	var me: Node3D = world.get("player") if world else null
	if me and me in rs:
		return me
	for r in rs:
		if is_instance_valid(r):
			return r
	return sled


## 体の胸の所（世界）。人形がなければ（ソリなど）、少し上
static func chest_of(n: Node3D) -> Vector3:
	var d = n.get("doll")
	if d is Doll and is_instance_valid(d):
		return d.chest_point()
	return n.global_position + Vector3.UP * 0.7


## 切ったボタン id が体に入り終えたあとのコマ（この画面で 3D のボタンが消えるコマ）と、その体。craft_ui.gd が、そのコマに体から
## 財布へ飛ばす。at は取った所（同じボタンか確かめる。通信では、ほかの人の画面のボタンは別もの）。跳ねていなければ空
func into_body(id: int, at: Vector3) -> Dictionary:
	var b: Btn = buttons.get(id)
	if b == null or b.state != "pop" or b.at.distance_to(at) > 0.3 or b.target == null or not is_instance_valid(b.target):
		return {}
	return {"frame": b.pop0 + POP_UP + POP_FLY + 1, "body": b.target}


# ---------------------------------------------------------------- 糸

## × の糸、雪に潜る所、ほどけた端を描き直す（12 コマごと、近いボタンだけ）
func _draw_thread(b: Btn, f: int, t: float, bury := 0.0) -> void:
	if b.drawn == f:
		return
	var d := _cam_pos.distance_to(b.at)
	if b.drawn >= 0 and b.state == "rest":
		if d > DRAW_NEAR:
			return
		# 画面の外の糸は組み直さない。少し遠い糸は 3 コマに 1 度（ボタンが増えるほど重くなるので。2026-11-05 測定）
		if _cam and not _cam.is_position_in_frustum(b.at):
			return
		if d > DRAW_MID and (f + b.sd) % 3 != 0:
			return
	b.drawn = f
	var m := b.mesh
	m.clear_surfaces()
	var rad := THREAD_R + d * THREAD_FAR
	var paths := []
	var bt := b.body.transform
	var w := wind(b.at, t)
	var wd: Vector3 = b.root.global_basis.inverse() * (w[0] as Vector3)
	wd.y = 0
	wd = wd.normalized() if wd.length() > 0.01 else Vector3.RIGHT
	var g: float = w[1] * (1.0 - bury)
	match b.state:
		"fall":
			# 降ってくるあいだは、穴に通った短い糸の端が 2 本、後ろへたなびく
			var top0: Vector3 = bt * (b.holes[0] + Vector3.UP * 0.01)
			var top2: Vector3 = bt * (b.holes[2] + Vector3.UP * 0.01)
			paths.append(PackedVector3Array([top0, top2]))
			for k in 2:
				var s := top0 if k == 0 else top2
				var tl := PackedVector3Array([s])
				for j in 5:
					var u := (j + 1) / 5.0
					tl.append(s + Vector3.UP * u * 0.3 + bt.basis.x * sin(f * 1.3 + u * 4.0 + k) * 0.06 * u)
				paths.append(tl)
		"sew", "rest":
			var full := _sew_path(b, bt)
			if b.state == "sew":
				# 縫い付く: 糸が雪の中から穴を通って × を渡り、また潜る。コマごとに伸びていく
				var u := clampf(float(f - b.land + 1) / (SEW_FRAMES - 2), 0.0, 1.0)
				full = _cut_path(full, u)
			paths.append(full)
			if b.state == "rest" or f >= b.land + SEW_FRAMES - 3:
				for k in 2:
					paths.append(_tail(b, k, wd, g, f, bury, 1.0 if b.state == "rest" else 0.6))
		"pop":
			# 切れた糸: 雪に潜る所から、ちぎれた短い端が 4 本、上へはねて倒れる。ほどけた端はそのまま
			var k0 := f - b.pop0
			for k in 4:
				var a: Vector3 = b.anchors[k]
				var out := (a * Vector3(1, 0, 1)).normalized()
				var lay := clampf(k0 / 4.0, 0.0, 1.0)
				var tip := a + Vector3.UP * (0.16 * (1.0 - lay) + 0.01) + out * (0.06 + 0.12 * lay)
				paths.append(PackedVector3Array([a, a.lerp(tip, 0.5) + Vector3.UP * 0.03 * (1.0 - lay), tip]))
			for k in 2:
				paths.append(_tail(b, k, wd, g * 0.6, f, 0.0, 1.0))
	if paths.is_empty():
		return
	# 管ごとの輪の点を 1 つの配列に並べ、四角の並び（添字）は道すじの点の数の組ごとに 1 度だけ作って使い回す。
	# 前は 1 頂点ごとに法線・UV・点の 3 回エンジンを呼び（休んでいるボタン 1 個で約 2,200 回）、弱い PC のスクリプトでいちばん重かった
	# （_tube 0.47 ms/コマ。2026-12-05）。三角の形・法線・UV は前と同じ値
	var ring := THREAD_SIDES + 1
	var total := 0
	var key := PackedInt32Array()
	for p in paths:
		if (p as PackedVector3Array).size() >= 2:
			total += (p as PackedVector3Array).size()
			key.append((p as PackedVector3Array).size())
	if total == 0:
		return
	_tb_pos.resize(total * ring)
	_tb_nor.resize(total * ring)
	_tb_uv.resize(total * ring)
	var base := 0
	for p in paths:
		if (p as PackedVector3Array).size() >= 2:
			_tube(p, rad, base)
			base += (p as PackedVector3Array).size() * ring
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = _tb_pos
	arr[Mesh.ARRAY_NORMAL] = _tb_nor
	arr[Mesh.ARRAY_TEX_UV] = _tb_uv
	arr[Mesh.ARRAY_INDEX] = _tube_index(key)
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)


## 縫い目の道すじ（台の座標）: 端の根元 → 雪に潜る 0 → 穴 0 → × を渡って穴 2 → 潜る 2 → 雪の下 → 潜る 1 → 穴 1 → 穴 3 → 潜る 3
func _sew_path(b: Btn, bt: Transform3D) -> PackedVector3Array:
	var lift := Vector3.UP * 0.008
	var h := []
	for k in 4:
		h.append(bt * (b.holes[k] + lift))
	var mid0: Vector3 = (h[0] + h[2]) * 0.5 + bt.basis.y * 0.012
	var mid1: Vector3 = (h[1] + h[3]) * 0.5 + bt.basis.y * 0.022   # 上に重なる糸は少し高く
	return PackedVector3Array([b.knot, b.anchors[0], h[0], mid0, h[2], b.anchors[2], b.anchors[1], h[1], mid1, h[3], b.anchors[3]])


## 道すじの、はじめから割合 u までを返す
func _cut_path(p: PackedVector3Array, u: float) -> PackedVector3Array:
	var total := 0.0
	for i in p.size() - 1:
		total += p[i].distance_to(p[i + 1])
	var want := total * u
	var out := PackedVector3Array([p[0]])
	for i in p.size() - 1:
		var l := p[i].distance_to(p[i + 1])
		if want <= l:
			if want > 0.001:
				out.append(p[i].lerp(p[i + 1], want / l))
			break
		want -= l
		out.append(p[i + 1])
	return out


## ほどけた糸の端: 根元から休む向きへ伸び、風が強いほど風下へなびいて持ち上がり、波打つ（12 コマごとに形が変わる）
func _tail(b: Btn, k: int, wd: Vector3, g: float, f: int, bury: float, grow: float) -> PackedVector3Array:
	var tl: float = TAIL_LEN[k] * grow * (1.0 - 0.7 * bury)
	var rest: Vector3 = b.tail_dir[k]
	var dir := rest.lerp(wd, clampf(0.25 + g * 0.8, 0.0, 1.0)).normalized()
	var side := Vector3.UP.cross(dir).normalized()
	var pts := PackedVector3Array()
	var p := b.knot + Vector3.UP * 0.006
	pts.append(p)
	var ph := f * 1.9 + k * 2.1 + float(b.sd % 50)
	for j in TAIL_SEG:
		var u := (j + 1.0) / TAIL_SEG
		var wave := sin(ph - u * 7.0) * (0.03 + 0.09 * g) * u
		var rise := (0.01 + 0.13 * g * g) * u * (1.0 - bury) + 0.012 * sin(ph * 0.7 + u * 3.0) * g
		p = b.knot + dir * tl * u + side * wave + Vector3.UP * (0.008 + rise)
		pts.append(p)
	return pts


static var _TUBE_COS := _tube_ring(true)
static var _TUBE_SIN := _tube_ring(false)


static func _tube_ring(want_cos: bool) -> PackedFloat32Array:
	var a := PackedFloat32Array()
	for k in THREAD_SIDES + 1:
		var ang := TAU * k / THREAD_SIDES
		a.append(cos(ang) if want_cos else sin(ang))
	return a


static var _tb_pos := PackedVector3Array()   # _draw_thread の作業用（管の輪の点・法線・UV。形へ写したあとは使い回す）
static var _tb_nor := PackedVector3Array()
static var _tb_uv := PackedVector2Array()
static var _tb_idx := {}                     # 道すじの点の数の組 → 四角の並び（添字）


## 管ごとの四角の並び: 輪 i と輪 i+1 のあいだの面を、前と同じ巻き方の 2 つの三角で
static func _tube_index(counts: PackedInt32Array) -> PackedInt32Array:
	var got = _tb_idx.get(counts)
	if got != null:
		return got
	var sides := THREAD_SIDES
	var w := sides + 1
	var idx := PackedInt32Array()
	var base := 0
	for n in counts:
		for i in n - 1:
			var a0 := base + i * w
			var a1 := a0 + w
			for k in sides:
				idx.append_array([a0 + k, a1 + k, a0 + k + 1, a0 + k + 1, a1 + k, a1 + k + 1])
		base += n * w
	if _tb_idx.size() > 64:
		_tb_idx.clear()
	_tb_idx[counts] = idx
	return idx


## 太さ rad の管の輪の点を、作業用の配列の base から書く（点ごとの輪を、前の点の向きから最小の回転で運ぶ）。
## U は周り、V は長さ（撚りの模様の PITCH で 1）
static func _tube(pts: PackedVector3Array, rad: float, base0: int) -> void:
	var n := pts.size()
	if n < 2:
		return
	var sides := THREAD_SIDES
	var w := sides + 1
	var t0 := (pts[1] - pts[0]).normalized()
	var nv := t0.cross(Vector3.UP if absf(t0.y) < 0.9 else Vector3.RIGHT).normalized()
	var s := 0.0
	for i in n:
		var t: Vector3 = pts[mini(i + 1, n - 1)] - pts[maxi(i - 1, 0)]
		if t.length() < 1e-5:
			t = t0
		t = t.normalized()
		nv = nv - t * nv.dot(t)
		nv = nv.normalized() if nv.length() > 1e-4 else t.cross(Vector3.UP).normalized()
		var bv := t.cross(nv)
		var r := rad * (0.55 if i == 0 or i == n - 1 else 1.0)
		var base := base0 + i * w
		var p: Vector3 = pts[i]
		if i > 0:
			s += p.distance_to(pts[i - 1])
		var v := s / Rope.PITCH
		for k in w:
			var dv: Vector3 = nv * _TUBE_COS[k] + bv * _TUBE_SIN[k]
			_tb_pos[base + k] = p + dv * r
			_tb_nor[base + k] = dv
			_tb_uv[base + k] = Vector2(float(k) / sides, v)
		t0 = t


# ---------------------------------------------------------------- 粒と音

## 小さな紙吹雪: 色とりどりの紙の切れはしが、ぱっと舞って、ひらひら落ちる
func _confetti(at: Vector3, tier := 0, big := 1.0) -> void:
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.amount = 22 + 14 * tier   # 値打ちが高いほど多く
	p.lifetime = 1.8
	p.explosiveness = 0.95
	p.local_coords = false
	p.direction = Vector3.UP
	p.spread = 50.0
	p.initial_velocity_min = 1.8 * big
	p.initial_velocity_max = 3.4 * big
	p.gravity = Vector3(0, -2.2, 0)
	p.damping_min = 1.6
	p.damping_max = 2.6
	p.angular_velocity_min = -420.0
	p.angular_velocity_max = 420.0
	p.angle_max = 360.0
	p.scale_amount_min = 0.7
	p.scale_amount_max = 1.3
	p.particle_flag_rotate_y = true
	var cr := Gradient.new()
	cr.offsets = PackedFloat32Array([0.0, 0.2, 0.4, 0.6, 0.8, 1.0])
	cr.colors = PackedColorArray([Color("F1E8D6"), Color("D2553A"), Color("D9A53C"), Color("34477E"), Color("E59AA8"), Color("5E8A4E")])
	cr.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
	p.color_initial_ramp = cr
	var q := QuadMesh.new()
	q.size = Vector2(0.07, 0.045) * big
	if _confetti_mat == null:
		_confetti_mat = StandardMaterial3D.new()
		_confetti_mat.vertex_color_use_as_albedo = true
		_confetti_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		_confetti_mat.roughness = 0.9
	q.material = _confetti_mat
	p.mesh = q
	add_child(p)
	p.global_position = at
	p.emitting = true
	get_tree().create_timer(p.lifetime + 0.5).timeout.connect(p.queue_free)


## 雪の粉がぽふっと（降ってきて着いたとき）
func _puff(at: Vector3, up: Vector3, size: float) -> void:
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.amount = 12
	p.lifetime = 0.7
	p.explosiveness = 1.0
	p.local_coords = false
	p.direction = up
	p.spread = 80.0
	p.initial_velocity_min = 0.6
	p.initial_velocity_max = 1.3
	p.gravity = Vector3(0, -2.5, 0)
	p.damping_min = 2.0
	p.damping_max = 3.0
	p.scale_amount_min = 0.8
	p.scale_amount_max = 1.5
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.2, 1.0])
	ramp.colors = PackedColorArray([Color(1, 1, 1, 0.0), Color(1, 1, 1, 0.85), Color(1, 1, 1, 0.0)])
	p.color_ramp = ramp
	p.mesh = preload("res://snowball.gd")._cotton_quad(0.16 * size / 0.4)
	add_child(p)
	p.global_position = at + up * 0.05
	p.emitting = true
	get_tree().create_timer(1.5).timeout.connect(p.queue_free)


## who はその音を出した人（ほかの人なら、音はほかの人の音の決まりで。audio.gd）
func _audio(what: String, at: Vector3, f: int, tier := 0, who: Node3D = null) -> void:
	var a: Node = world.get_node_or_null("Audio") if world else null
	if a and a.has_method("button"):
		a.button(what, at, f, tier, who != null and who != a.player)


# ---------------------------------------------------------------- 裁ちばさみ

## はさみの開き（度）と、手もと（0）からボタン（1）までの位置の並び（コマごと）。8 と 10 コマ目で「ちょきん」
const SHEAR_OPEN := [0, 0, 0, 14, 28, 38, 40, 12, 0, 26, 0, 0, 0, 0, 0]
const SHEAR_GO := [0.0, 0.0, 0.0, 0.35, 0.7, 0.92, 1.0, 1.0, 1.0, 1.0, 1.0, 0.7, 0.35, 0.0, 0.0]
const SHEAR_SCALE := [0.3, 1.15, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 0.45]
const SHEAR_SIZE := 1.7        # はさみの大きさ（glb の 0.46 m に掛ける。人形の手に持たせて、遠くからも読めるように）


func _start_shears(b: Btn, who: Node3D, f0: int) -> void:
	var n := Node3D.new()
	n.name = "Shears"
	var ha := Props.make(GLB_DIR + "shears_a.glb")
	var hb := Props.make(GLB_DIR + "shears_b.glb")
	n.add_child(ha)
	n.add_child(hb)
	n.visible = false
	add_child(n)
	_shears.append({"node": n, "a": ha, "b": hb, "btn": b, "who": who, "f0": f0})
	_audio("swish", who.global_position + Vector3.UP, f0, 0, who)
	_audio("shears", b.at, f0 + SHEAR_CUT, 0, who)
	_audio("shears", b.at, f0 + SHEAR_CUT + 2, 0, who)


## はさみを動かす（12 コマ）: 手から出て、ボタンの糸へ伸び、開いて、ちょきん、ちょきん。戻ってしまう
func _update_shears(f: int) -> void:
	for s in _shears.duplicate():
		var k: int = f - int(s.f0)
		var n: Node3D = s.node
		var who: Node3D = s.who
		var b: Btn = s.btn
		if k >= SHEAR_OPEN.size() or not is_instance_valid(who):
			n.queue_free()
			_shears.erase(s)
			continue
		if k < 0:
			continue
		n.visible = true
		var fwd := -who.global_basis.z
		fwd.y = 0
		fwd = fwd.normalized()
		var right := fwd.cross(Vector3.UP)
		var hand := who.global_position + Vector3.UP * 1.0 + fwd * 0.35 + right * 0.2
		var to: Vector3 = b.at + b.up * (b.thick + 0.05) - (b.at - who.global_position).normalized() * 0.12
		to.y = maxf(to.y, b.at.y + b.thick + 0.04)
		var p := hand.lerp(to, float(SHEAR_GO[k]))
		var dir := (to - hand).normalized() if hand.distance_to(to) > 0.05 else fwd
		if float(SHEAR_GO[k]) > 0.5:
			dir = (dir * Vector3(1, 0.4, 1)).normalized()   # 糸に近づいたら、刃を寝かせてすべり込ませる
		n.global_transform = Transform3D(Basis.looking_at(dir, Vector3.UP).scaled(Vector3.ONE * float(SHEAR_SCALE[k]) * SHEAR_SIZE), p)
		var op := deg_to_rad(float(SHEAR_OPEN[k])) * 0.5
		(s.a as Node3D).rotation.y = -op
		(s.b as Node3D).rotation.y = op
