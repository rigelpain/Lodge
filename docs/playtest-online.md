# Lodge をオンラインで一緒に遊ぶ（テストプレイの手引き）

友達どうしで、ネット越しに同じ雪山で遊ぶための手順です。ゲームの zip と、この手順の短い版は [テストプレイのページ](https://rigelpain.github.io/Lodge/playtest.html) にあります。一人が「ホスト」になり、ほかの人はホストに「つなぎ」ます。サーバーは要りません。8 人まで一緒に遊べます。

## 1. ゲームを入れる

### Windows

1. [テストプレイのページ](https://rigelpain.github.io/Lodge/playtest.html) から落とした `Lodge-windows.zip` を右クリックして「すべて展開」します。
2. 展開したフォルダの `Lodge.exe` をダブルクリックします。
3. 青い画面「Windows によって PC が保護されました」が出たら、「詳細情報」を押してから「実行」を押します（署名のない手作りのゲームなので出ます）。
4. ファイアウォールの画面が出たら、「プライベート ネットワーク」にチェックを入れて「許可」を押します。ホストになる人は、ここで許可しないと友達がつなげません。

### Mac

Apple シリコン（M1 以降）の Mac で動きます。2020 年ごろより前の Intel の Mac では動きません（「この Mac について」の「チップ」が「Apple M…」なら大丈夫です）。

1. [テストプレイのページ](https://rigelpain.github.io/Lodge/playtest.html) から落とした `Lodge-mac.zip` をダブルクリックして展開し、`Lodge.app` を「アプリケーション」フォルダへ移します。
2. `Lodge.app` を右クリック（control を押しながらクリック）して「開く」を選び、出てきた画面でもう一度「開く」を押します。
3. 「開発元を確認できないため開けません」とだけ出て開けないとき（macOS 15 以降）:
   - 「システム設定」→「プライバシーとセキュリティ」を開き、下のほうにある「Lodge.app は…」の横の「このまま開く」を押します。
   - それでも開けなければ、ターミナルで次を打ってから開きます。

```bash
xattr -cr /Applications/Lodge.app
```

## 2. Tailscale でつなぐ準備をする（はじめの 1 回だけ）

Tailscale を使うと、家のルーターの設定をいじらずに、友達のパソコンどうしをつなげられます。無料です。

1. みんな、[tailscale.com/download](https://tailscale.com/download) から Tailscale を入れて起動し、Google などのアカウントでログインします。
2. **ホストになる人**は、Tailscale の管理画面 [login.tailscale.com/admin/machines](https://login.tailscale.com/admin/machines) を開きます。自分のパソコンの行の右の「…」から「Share…」を選び、友達のメールアドレスあてに共有します。
3. **友達**は、届いた招待のメール（またはリンク）を開いて「Accept」を押します。
4. Tailscale のアイコン（Windows は右下、Mac は右上）を押して、「Connected」になっていれば準備できています。

## 3. 遊ぶ

ゲームを起動すると、雪山に紙の札が 3 枚吊るしてあります。

| 札 | 絵 | 使い方 |
|---|---|---|
| 左 | ソリを押す人と、ついて来る二人 | 一人で遊ぶ（仲間は CPU） |
| まんなか | 戸の開いた家と、歩いて来る友達 | **ホストになる**。下に出ている `100.` で始まる番号を友達に教えます。右の二枚重ねの紙を押すと、番号を写せます（LINE などに貼れます）。仲間（CPU）も一人で遊ぶときと同じ 5 人います |
| 右 | 友達の家へ歩いて行く人 | **つなぐ**。ホストから聞いた番号を欄に打ち、赤い「＞」を押します |

- ホストが先に、まんなかの札を押して待ちます。
- つなぐ人は、右の札の行くボタンの所に砂時計が出ているあいだ、つないでいるところです。つながると雪山に立ちます。
- つながらないと、家に赤い × が出ます。「4. 困ったとき」を見てください。
- 遊んでいるあいだに Esc を押すと、設定の画面の下にホストの番号と、来ている人の数が出ます。「スタート画面へ」でやめられます。
- 仲間（CPU）は 5 人（1 人目はゆき）。それぞれ山を選んで登り、米袋で滑り降りて、別の山へ移ります。動かしているのはホストのゲームです。だれが抜けても残り、ホストがやめるといなくなります。来ている人の数には入りません。
- 仲間どうしでも、近くの仲間と雪合戦の対決をしたり、ソリを一緒に押して運んで乗ったりします。ボタンがたまると、自分のソリを買って縫います（2 人まで）。ロッジのソリは、人が 40 m 以内にいなくて誰も触っていないときだけ、丘の中で使います。
- 雪玉を持って、見ている仲間に低い手のひらを差し出すと、40 m 先からでも来て雪合戦の対決ができます。ソリを押していると、30 m 以内の仲間が手伝いに来て、一緒に乗ります。

### おもな操作

| キー | すること |
|---|---|
| W A S D | 歩く・ソリをつかんでいるときは押す |
| Shift | 走る |
| Space | 跳ぶ |
| F | ソリの縁をつかむ・紐を持つ・手を離す |
| E | ソリに乗る・降りる |
| マウス | 見回す |
| C | 自分の姿が見える視点（三人称）に切り替える |
| Tab | 身ぶりの輪（手を掲げる・声） |
| 1〜7 | 身ぶりと声（ハイタッチは、向かい合って高い手のひら） |
| 左クリック | 雪玉を投げる（押しているあいだ振りかぶる） |
| Esc | 設定 |

画面のアイコンも、近づくと使えるキーを教えてくれます。

## 4. 困ったとき

**つながらない（家に × が出る）**

× が「押してすぐ」出るか、「砂時計が 8 秒ほど出てから」出るかで、原因がちがいます。

- 押してすぐ × のとき: 番号の形がちがいます。打ち間違いがないか、ホストの札の番号と見比べてください。ホストに番号を写して送ってもらい、貼るのが確かです（全角で打っても、ゲームが半角に直します）。
- 砂時計のあとに × のとき: ホストまで届いていません。下を順に確かめてください。
  - ホストがゲームでまんなかの札を押して、雪山に立っているか。
  - 二人とも Tailscale が「Connected」か。友達はホストの共有を「Accept」したか。
  - つなぐ人のパソコンで、Tailscale のアイコンの一覧にホストのパソコンが出ているか。
  - ホストが Windows なら、ファイアウォールで Lodge を許可しているか（「Windows セキュリティ」→「ファイアウォールとネットワーク保護」→「ファイアウォールによるアプリケーションの許可」で Lodge の「プライベート」にチェック）。
  - つなぐ人も Windows なら、はじめてつなぐときにファイアウォールの画面が出ます。ゲームの裏に隠れていることがあるので、Alt + Tab で探して「許可」を押してください。前に「キャンセル」を押していたら、上と同じ所で Lodge にチェックを入れてください。
- 使っているのは UDP の 24680 番です。会社や学校のネットでは通らないことがあります。

**途中で切れた**
- ホストがゲームを閉じると、みんなスタート画面に戻ります。ホストがもう一度ホストの札を押し、みんなつなぎ直してください。

**動きがかくかくする・重い**
- はじめて起動したときに、ゲームがパソコンの速さを測り、画質（軽さ）を合わせます（最初の 10〜20 秒ほど）。
- それでも重いときは、Esc の設定の「画質（軽さ）」をいちばん軽い「ガビガビ」にしてください。景色が荒い粒になるかわりに、内蔵の GPU でも動きやすくなります。
- Esc の設定で「3D の描画の解像度（軽さ）」を下げても軽くなります。
- 画質を下げても重いとき（Windows）：Lodge を閉じてから PowerShell に次を貼ると、館内のホストにつないで起動し、1 コマにかかった時間（平均と最長）を 2 秒ごとにログに書きます。がくがくする所を 1 分ほど遊んだら、閉じずに「Windows でログを送る」で送ってください（2026-12-04、HD 620 で画質を最高から最低まで下げても 30 fps のままだったので、CPU が重いのか 30 で止まっているのかを見分けるため）。

  ```powershell
  $e = Get-ChildItem "$env:USERPROFILE\Downloads", ([Environment]::GetFolderPath('Desktop')) -Recurse -Filter Lodge.exe -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending | Select-Object -First 1; & $e.FullName -- --join=100.87.199.80 --log --log-every=2
  ```

- それでも 1 秒に数コマしか動かないとき（Windows）：描き方を替えて試します。Lodge を閉じてから次のどちらかを貼り、立ったまま 20〜30 秒待って、設定の「確かめ用の数字」で左上の fps を見てください。はじめての描き方は起動に数分かかることがあります（2026-12-04、HD 620 で OpenGL が ANGLE に回され、1 秒に 1〜2 コマだった。起動のときの診断は 1 コマを 33 ms までしか数えず 30 fps と出ていた）。

  Direct3D 12（軽い描き方）

  ```powershell
  $e = Get-ChildItem "$env:USERPROFILE\Downloads", ([Environment]::GetFolderPath('Desktop')) -Recurse -Filter Lodge.exe -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending | Select-Object -First 1; & $e.FullName --rendering-method mobile --rendering-driver d3d12 -- --join=100.87.199.80 --log --log-every=2
  ```

  Vulkan（軽い描き方）

  ```powershell
  $e = Get-ChildItem "$env:USERPROFILE\Downloads", ([Environment]::GetFolderPath('Desktop')) -Recurse -Filter Lodge.exe -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending | Select-Object -First 1; & $e.FullName --rendering-method mobile --rendering-driver vulkan -- --join=100.87.199.80 --log --log-every=2
  ```

**Windows で、HUD は出るのに景色が真っ暗**
- 起動して数秒で、ゲームが自分で直します。まず「色の照り返し」を、それでも暗ければ「明るい所の光のにじみ」を切ります（このパソコンでは次からも切ったまま。Esc の設定で入れ直すと、また真っ暗になることがあります）。
- それでも真っ暗なら、描き方を替えて起動し直します（Vulkan → Direct3D 12 → OpenGL の順）。一度ウィンドウが閉じて、また開きます。
- それでも真っ暗なら、`%APPDATA%\Godot\app_userdata\Lodge\logs\godot.log` を送ってください（送り方は下の「Windows でログを送る」）。
- 設定の「確かめ用の数字（fps・通信）」を入れると、左上に通信の往復の時間（ms）が出ます。100 ms を大きく超えるときは、Wi-Fi から有線にすると良くなることがあります。

**Windows で起動にとても時間がかかる・応答なしで落ちる**
- 古いノートの内蔵 GPU（Intel HD Graphics 620 など）だと、はじめての起動で Vulkan の絵の部品の組み立てに何分もかかり、「応答なし」になることがあります（2026-12-04、借りた Windows で 7 分かかって落ちた。ログは空で、組み立てた部品の蓄えだけが 5 分後に書かれていた）。
- 2026-12-04 より後の版は、GPU の名前が Intel HD Graphics・Intel UHD Graphics なら、はじめての起動ですぐに軽い描き方（OpenGL）へ替えて起動し直します（`game/old_gpu.gd`。一度ウィンドウが閉じて、また開きます）。
- それより前の版や、ほかの GPU で同じことが起きたら、軽い描き方（OpenGL）で起動してみてください。PowerShell に次を貼ると、ダウンロードとデスクトップから `Lodge.exe` を探して起動します。

  ```powershell
  $e = Get-ChildItem "$env:USERPROFILE\Downloads", ([Environment]::GetFolderPath('Desktop')) -Recurse -Filter Lodge.exe -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending | Select-Object -First 1; & $e.FullName --rendering-method gl_compatibility
  ```

**Windows でログを送る（落ちた・応答なし・真っ暗のまま）**
- PowerShell（スタートボタンを右クリック →「ターミナル」）に次を貼ると、デスクトップに `lodge-logs.zip` ができ、その場所が開きます。それを送ってください（ゲームが開いたまま・応答なしのままでも取れます。前の `Compress-Archive` だけのやり方は、開いている godot.log を読めず「別のプロセスで使用されている」で失敗した。デスクトップが OneDrive の中にあるパソコンでも、そこへ作ります。`$env:USERPROFILE\Desktop` だとそのフォルダがなく失敗した）。

  ```powershell
  $s = "$env:APPDATA\Godot\app_userdata\Lodge"; $t = "$env:TEMP\lodge-logs"; Remove-Item $t -Recurse -Force -ErrorAction SilentlyContinue; Get-ChildItem $s -Recurse -File | ForEach-Object { $o = $t + $_.FullName.Substring($s.Length); New-Item (Split-Path $o) -ItemType Directory -Force | Out-Null; try { $i = [IO.File]::Open($_.FullName, 'Open', 'Read', 'ReadWrite'); $w = [IO.File]::Create($o); $i.CopyTo($w) } catch {} finally { if ($w) { $w.Dispose() }; if ($i) { $i.Dispose() }; $i = $w = $null } }; $d = "$([Environment]::GetFolderPath('Desktop'))\lodge-logs.zip"; Compress-Archive -Path "$t\*" -DestinationPath $d -Force; explorer.exe /select,$d
  ```

- `perfmon /rel` で「信頼性モニター」が開きます。赤い × の「Lodge.exe」を開いた画面のスクリーンショットも送ってください。

**ほかの人の画面と違うことがある（テスト中なので）**
- 斜面の雪のボタンは、それぞれの画面で切れます（お財布に入るのはホストが決めた分だけ）。
- ロッジの席は、同時に同じ席へ座ると、二人が同じ席に座れてしまうことがあります。
- 気づいたことは、スクリーンショットと一緒に教えてください。

## 作る人向け: 書き出しと配り方

Godot 4.6.3 と、その書き出し用の雛形（エディタの「エクスポートテンプレートを管理」、または公式の `Godot_v4.6.3-stable_export_templates.tpz`）が要ります。書きかけが混ざらないよう、まっさらな作業場で動かします。

```bash
git worktree add ../Lodge-release origin/main
cd ../Lodge-release && ./build_release.sh
```

`build_release.sh` は次をまとめてします。できた zip は `build/<日付>-<コミット>/` に置きます。

- 音（`sound/wav`）をゲームの中に入れる。音はふだんゲームの外から読むので、入れないと書き出したゲームは鳴りません。
- Windows は `Lodge.exe` ひとつにまとめ（中身を exe に埋め込む）、フォルダごと `Lodge-windows.zip` にする。
- Mac は Apple シリコン専用にする。Godot の雛形は Intel と Apple の両方入りしかないので、書き出したあとに Intel の分を抜いて、署名し直す（両方入りのままだと、本体が約 2 倍、zip が約 90 MB 大きくなります。Intel の Mac に配るときは、スクリプトの 5 の `lipo` を飛ばします）。Apple の公証はしていません（その場しのぎの署名だけ）。

- `build/` は git に入れません。できた zip は次で GitHub Releases に載せます。載せると [テストプレイのページ](https://rigelpain.github.io/Lodge/playtest.html)（`docs/playtest.html`）にいちばん新しい版として出て、みんなそこから落とせます（一人ずつ渡さなくてよい）。

```bash
./publish_playtest.sh
```

  - `build/` のいちばん新しい zip を `playtest-<日付>-<コミット>` の版として載せ、前の版からのコミットの題名を「変わったこと」に書きます。前に作った zip なら `./publish_playtest.sh build/2026-11-13-42403e1` のように場所を渡します。
  - `gh`（`gh auth login` 済み）が要ります。リポジトリが公開なので、載せた zip は URL を知っていればだれでも取れます。
- 書き出しの設定は `game/export_presets.cfg`。`tools/` と `shots/` は入れません。
