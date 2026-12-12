<div align="center">

<img src="docs/assets/art/ja/hero.svg" alt="Black Ops II をあなたの Mac で。Call of Duty: Black Ops II を 32 ビット x86 Windows から ARM64 ネイティブの macOS へ静的再コンパイルし、お手持ちの Steam 版からあなたの Mac 上でビルドします。" width="100%">

### Apple シリコンでネイティブ動作。Windows も Wine も仮想マシンも不要。

<a href="#install"><img src="docs/assets/art/ja/btn-download.svg" alt="ダウンロード" height="52"></a>&nbsp;
<a href="https://github.com/adrbn/bo2-mac/raw/main/docs/assets/gameplay.mp4"><picture>  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/ja/btn-watch-light.svg">  <img src="docs/assets/art/ja/btn-watch-dark.svg" alt="動作を見る" height="52"></picture></a>&nbsp;
<a href="#play-together"><picture>  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/ja/btn-together-light.svg">  <img src="docs/assets/art/ja/btn-together-dark.svg" alt="一緒に遊ぶ" height="52"></picture></a>

<a href="README.md">English</a> · <a href="README.fr.md">Français</a> · <a href="README.es.md">Español</a> · <a href="README.pt-BR.md">Português</a> · <a href="README.de.md">Deutsch</a> · <a href="README.it.md">Italiano</a> · <a href="README.ru.md">Русский</a> · <b>日本語</b> · <a href="README.ko.md">한국어</a> · <a href="README.zh.md">中文</a>

<img src="docs/assets/art/ja/tile-campaign.svg" alt="キャンペーン、60 fps: すべてのミッションをエンドクレジットまで" width="32%"> <img src="docs/assets/art/ja/tile-zombies.svg" alt="ゾンビ、60 fps: 6 つのマップ、ソロでも協力プレイでも" width="32%"> <img src="docs/assets/art/ja/tile-multiplayer.svg" alt="マルチプレイヤー、60 fps: ボット相手、または LAN で友だちと" width="32%">

<sub>ベースモデルの M1 で 60 fps。これはその 60 Hz 画面の上限です。<a href="https://news.ycombinator.com/item?id=50449891">Hacker News に掲載</a> · <a href="https://github.com/adrbn/bo2-mac/releases/latest">最新リリース</a></sub>

</div>

> [!IMPORTANT]
> **このリポジトリにはゲームファイルも、変換済みのゲームコードも一切含まれていません。** お手持ちの Steam 版 Black Ops II を、
> あなたの Mac 上で、あなたの Mac 用のアプリに変換するだけです。各自が自分の分をビルドし、共有してはなりません。
> 非公式のファンプロジェクトであり、Activision、Treyarch、Microsoft とは無関係です。プレイするにはゲームを購入してください。
> ベータ版: [何が実証され、何が未実証か](docs/PRERELEASE.md)をお読みください。

<a name="three-steps"></a>

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/ja/title-steps-light.svg">
  <img src="docs/assets/art/ja/title-steps-dark.svg" alt="3ステップ" height="76">
</picture>

**Steam のフォルダから、メインメニューまで。**

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/ja/steps-light.svg">
  <img src="docs/assets/art/ja/steps-dark.svg" alt="1、アプリをダウンロード。2、Steam を指定。3、プレイ。" width="100%">
</picture>

1. [リリース](https://github.com/adrbn/bo2-mac/releases)から `Black Ops II.app` をダウンロードして開きます(macOS 26 以降。14 と 15 では
   [ターミナルからビルド](#install)してください)。
2. Steam のゲームフォルダを指定します。ゲームはあなたの Mac 上で変換されます。M1 で約 1 時間 45 分で、キャンペーンが最初です。
3. プレイ。アプリは自動で更新されます。

<a name="play-together"></a>
<img src="docs/assets/art/ja/together.svg" alt="一緒に遊ぶ。コードひとつで、仲間が合流。同じネットワークでも、Tailscale でどこからでも。" width="100%">

**LAN または Tailscale で**、マルチプレイヤーと Zombies を、ゲーム自身のメニューから。

1. ホストは **CUSTOM GAMES** を開いて **LAN GAME** をオンにします。`NG8A-9TB8` のようなコードが表示されます。
   [Tailscale](https://tailscale.com) に接続していれば、**TAILSCALE** の行に 2 つ目のコードが表示されます。
2. ほかの人は **JOIN LAN GAME** を選んでコードを入力します。

インターネットには何も送られず、LAN GAME はホストがオンにするまでオフのままです。2 台の Mac 間ではまだテストしていません。
結果を教えてください。

**1 台の Mac で**、Zombies では、2 つ目のコントローラーを接続し、ロビーでそのコントローラーの Start か A を押します。
プレイヤー 2 が画面の下半分で参加します(M1 で約 28 fps)。

どちらも実験的です。

<img src="docs/assets/art/ja/stats.svg" alt="変換した関数 150,000 個。Wine のコード 0 行。ネイティブプロセス 1 つ。" width="100%">

<a name="how-it-works"></a>

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/ja/title-how-light.svg">
  <img src="docs/assets/art/ja/title-how-dark.svg" alt="しくみ" height="76">
</picture>

**ゲームは起動前に一度だけ変換され、その後は Mac のコードとして動きます。**

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/ja/how-light.svg">
  <img src="docs/assets/art/ja/how-dark.svg" alt="検証、リフト、フォールド、ランタイム、スレッド" width="100%">
</picture>

- **事前に変換。** 3 つの実行ファイル(キャンペーン、Zombies、マルチプレイヤー)を、あなたの Mac 上で x86 から ARM64 の
  マシンコードへ変換します。関数は全部で約 150,000 個です。
- **方法。** [Remill](https://github.com/lifting-bits/remill) が各関数を LLVM IR にリフトし、独自のパスが高速化し、
  手書きの Win32 ランタイムが実行します。Direct3D 11 は Metal で描画されます。
- **ネイティブ。** Wine も JIT も仮想マシンもなく、Mac の 1 つのプロセスで動きます。
- **セーフティネット。** コピープロテクションが隠している短いシーケンスと、変換から漏れたコードだけが、小さな x86
  インタプリタで実行されます。穴があっても、失うのは速度で、クラッシュはしません。

**理由**

- Black Ops II は Mac 版が出ていません。
- CrossOver ではプレイ不可、Rosetta 2 では非対応です([AppleGamingWiki](https://www.applegamingwiki.com/wiki/Call_of_Duty:_Black_Ops_II))。
- Parallels の仮想マシンでは、M1 Max での 1 fps から M3 や M4 での 60〜80 まで、報告に幅があります
  ([MacGamingDB](https://macgamingdb.app/games/call-of-duty-black-ops-ii))。
- ここでは、ベースモデルの M1 で 60 fps。他の Mac アプリと同じように拡張でき、PC 版にはなかった Zombies の画面分割もあります。

<details>
<summary><b>5 つのステップの詳細</b>、コピープロテクション、そしてなぜ Wine ではないのか</summary>

5 つのステップで、すべてプレイヤーの Mac 上で行われます。

1. **検証。** コンバーターは、SHA-256 で確認できる、各実行ファイルの Steam ビルドそのものだけを受け付けます。
   ランチャーは、Mac 上の Steam クライアントにサインイン中のアカウントがゲームを所有しているかを問い合わせ、
   所有していなければ起動を拒否します。
2. **カタログ化とリフト。** Ghidra があなた自身の実行ファイルの関数を一覧化し、Remill v6.0.1 が各関数を
   LLVM IR にリフトします。リフターへの 5 つのパッチは [tools/remill-patches/](tools/remill-patches/) に収めてあり、
   その中には x87 の丸めモードの修正と、関数ごとに x86 セマンティクスを再読み込みする代わりに、動作中の Remill を
   フォークする修正が含まれます。
3. **フォールド。** Remill の IR は正しいものの遅く、ゲストメモリへのアクセス、フラグ、x87 のプッシュのたびに、
   呼び出しか `State` 構造体への書き込みが発生します。私たちのパスは `clang -O2` の前にこれを書き換えます。
   ゲストの読み書きをインライン化し、`lock` シーケンスをハードウェアのアトミック命令に置き換え、ゲストの `ret` を
   リフトしたコード内に留め、x87 スタックをローカル変数に昇格させます。
4. **ランタイム。** [runtime/](runtime/) は、ゲームが実際に呼び出す Windows のインポートを、stdcall の引数個数を
   正確に合わせて実装します(Steam API の分は Valve の公開ヘッダーに基づく)。ゲストメモリは 4 GiB の単一マッピングです。
   Direct3D 11 は Metal 上の偽 COM レイヤーで、DXBC シェーダーは [HLSLcc](third_party/HLSLcc) を通ります。XAudio2 は
   CoreAudio に、動画は libvpx でネイティブにデコードされます。
5. **スレッド。** ゲストスレッドは 1 つのホストスレッド上のコルーチンとして始まり、非決定性の大半の原因が消えて、
   実行を再現できるようになります。高速な構成では、サーバー、レンダーバックエンド、サウンドのミキシングとデコード、
   ジョブワーカーを本物のホストスレッドに移します。ARM は TSO ではないため、本物のメモリバリアが必要でした。

**コピープロテクションは回避されるのではなく、実行されます。** ゲームは、ハードウェア例外、シングルステップトラップ、
ヒープに復号されるコードの背後に整合性チェックを隠しています。Unicorn 上に作られた小さな x86 マシン
([x86_guest_vm.cpp](runtime/win32/x86_guest_vm.cpp)、[heap_code.cpp](runtime/win32/heap_code.cpp))が、まさにそれらの
シーケンスを実行し、制御を再コンパイル済みコードへ返します。チェックの結果を強制することも、鍵を手作業で置くこともありません。

**変換の穴は、クラッシュではなく速度の低下で済むように作られています。** ゲームがリフトされていない x86 コードに
到達すると、同じマシンが元のバイト列を実行し([interp.cpp](runtime/win32/interp.cpp))、次の変換済みブロック、
呼び出し、または復帰の時点で再コンパイル済みコードに制御を返します。インタプリタで実行された各アドレスはログに
記録され(`[INTERP]`)、そこで実行されることがわかっているブロックは事前に変換されて、命令ごとにインタプリタと照合されます。

**オンラインサービスにはローカルで応答します。** Zombies とマルチプレイヤーは Demonware を想定しています。ゲーム自身の
リクエストから書き起こしたレスポンダー([dw_local.cpp](runtime/win32/dw_local.cpp))が、ロビー、ストレージ、チケットに
あなたの Mac 上で応答します。マシンの外には何も出ません。ただし、ホストが LAN GAME をオンにした後の、プレイヤーの Mac 同士のゲーム自身の通信は除きます。

<details>
<summary>なぜ Wine、CrossOver、DXVK、DXMT ではないのか</summary>

これらは実行時に Windows の呼び出しを変換し、x86 コードは Rosetta の下に残します。ここでは x86 コードそのものが
なくなり、ゲームが始まる前に ARM64 マシンコードになっています。DXVK と DXMT は、Wine の unixlib の仕組みを通じて
ネイティブバックエンドに到達する PE DLL です。この移植には Wine がなく、その Direct3D 11 は 32 ビットのゲストメモリ上に
載った独自のレイヤーです。外部から必要だったのはシェーダーの変換だけで、素の C++ ライブラリである HLSLcc がそれを
担います。
</details>

</details>

<details>
<summary><b>計測結果</b></summary>

| | 計測値 | 条件 |
|---|---|---|
| キャンペーン | **60 fps** | すべてのミッションがロードされ、エンドクレジットまで連結する。最初から最後まで通しでプレイしたわけではない |
| Zombies | **60 fps** | TranZit、Mob of the Dead、Nuketown、Origins、Buried、Die Rise、ソロ、本物のメニュー経由 |
| ボット戦マルチプレイヤー | **60 fps** | 本物のメニュー経由で 11 のゲームモード: 1 ラウンド完走、スコアボード、ロビーへ戻る |
| 一緒にプレイ(LAN、Tailscale) | **2 人** | 1 台の Mac 上の 2 つのコピー: JOIN LAN GAME に入力したコード、ホストのロビー、Nuketown の 1 ラウンド完走、TranZit の 1 ゲーム。2 台の Mac 間ではまだ |
| ゲーム内世界と実時間 | **≈ 1.0×** | ゲーム自身のサーバークロックと実時間の比較 |
| プレイヤーの Mac での変換 | M1 で **約 1 時間 45 分**(キャンペーンのみ: 約 45 分) | キャンペーンは変換が終わり次第プレイ可能。Zombies とマルチプレイヤーが続く |
| ディスク | ピーク時 約 **10 GB**、保持 約 **4 GB** | 変換後に残るのはリンク済みバイナリのみ |

フレームレートは、実際に画面へ提示された画像を数えたもので、Metal HUD で確認しています。60 は M1 の 60 Hz 画面の上限で、
重いシーンではそれを下回ることがあります。120 Hz の画面を持つより速い Mac ではさらに高くなるはずですが、まだ計測していません。

</details>

<a name="findings"></a>

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/ja/title-found-light.svg">
  <img src="docs/assets/art/ja/title-found-dark.svg" alt="わかったこと" height="76">
</picture>

**13 のバグ、それぞれ修正の前後を計測。そのうち 3 つ:**

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/ja/found-light.svg">
  <img src="docs/assets/art/ja/found-dark.svg" alt="43 から 58 fps: GPU に毎フレーム、マップ全体を送っていた。8 から 0: 丸めモードひとつでカメラが揺れた。12 から 0: カクつきの原因は自前のログ。" width="100%">
</picture>

<details>
<summary><b>13 の発見すべて</b>: 画面上の症状、計測された原因、修正の効果</summary>


**F1 · リフターが x87 の丸めモードを無視していた。** Zombies で伏せ状態の視点が揺れました。`fistp` は、ゲームが切り捨てを
要求していたにもかかわらず最近接丸めを行い、それは視点の高さのネットワークコーデック内で起きていました。クライアントが
受け取る高さは 8 サンプル中 8 つで誤っており、Remill へのパッチとコーデックの再リフト後は 8 つ中 0 になりました。

**F2 · x87 コントロールワードの予約ビット 1 つ。** キャンペーンのミッションがエフェクトのループで固まりました。本物のスレッド
使用時のみです。リフターは、コントロールワードのビット 6 を実機とは異なる形で保存していました。Remill への 1 行のパッチと、
再リフトした 4 つのランタイム関数で解決し、速度低下はありません。

**F3 · CPU 機能フラグがアルゴリズムを変える。** 私たちの `IsProcessorFeaturePresent` が「SSE2 なし」と答えたため、C
ランタイムは x87 の `ceil` を使い、それがランタイム下で最近接丸めになりました。するとあるエフェクトがインデックス −1 を
延々とサンプリングし続け、2 つのミッションが固まりました。

**F4 · ログ自体がカクつきの原因だった。** 170〜430 ms のヒッチは、レンダースレッドが `write()` でブロックされていたもので、
空きの少ないディスク上のファイルにリダイレクトした私たちのログが原因でした。子プロセスへのパイプ経由に変えたところ、
1 回の実行あたりのヒッチは 12 回と 8 回から 0 回と 0 回になりました。

**F5 · シェーダー変換が定数を 4 バイトずらした。** HLSLcc は、オフセット 24 の `float` の後ろに `float2` を置きましたが、
Direct3D はそれをオフセット 20 で読みます。2,664 本のシェーダーのうち 31 本が影響を受け、その中には目とレティクルが
含まれていました。

**F6 · プロテクションは実行されなければならない。** オプションメニューが 8 回中 8 回固まりました。整合性チェックが自分の
戻りアドレスを書き換えて、ヒープに復号されたコードを指すようにしていたのに、ランタイムがそれを無視していたためです。
Windows と同じようにそのコードを実行したところ、3 回中 3 回、固まらなくなりました。

**F7 · 私たち自身の安全装置が障害だった。** 私たちの安全装置の 1 つが、プレイ開始 28 秒でゲームを止めていました。
このプロジェクトで最大の改善は、巧妙なコードではなく、自前の安全装置とフォルスシェアリングの除去から生まれました。

**F8 · 空の API スタブは壊れたサービスに見える。** 何も返さない 2 つのスタブ(`CryptGenRandom`、`StringFromGUID2`)が、
Zombies ではネットワーク障害のように見えました。

**F9 · スレッド優先度もプログラムの一部。** `SetThreadPriority` はスタブでした。ミキサーの要求を macOS に渡したところ、
1 回の実行での短いオーディオバッファの数が 908〜1872 から 7〜71 に減り、音切れもそれに伴って減りました。

**F10 · ネイティブスキニングをビット単位で一致。** NEON で書き直した CPU スキニングは元の x86 とビット単位で同じ結果を出し、
負荷の高いシーンを 17.8 から 30.3 fps に引き上げました。

**F11 · デカールにはゲームのデプスバイアスが必要。** 焦げ跡や血痕が、カメラをわずかに回すだけで現れたり消えたりしました。
ゲームはデカールにデプスバイアスを要求しますが、私たちのレイヤーはそれをゼロのままにしていました。ゲームの値を Metal に
渡すことで解決しました。

**F12 · レンダースレッドが毎フレーム、レベルのジオメトリをコピーしていた。** マルチプレイヤーと Zombies では、1 フレームあたり
23〜63 MB の頂点データを GPU にコピーしており、その大半は静的なものでした。静的バッファを Metal に常駐させることで、
コピーは 1 フレームあたり 3.5〜5 MB になりました。マルチプレイヤーは 51.8 → 60 fps、Zombies は 43.1 → 58.2 です。同じ変更は
キャンペーンでは何もしません。そこでは速度がスケジューラスレッドで決まるからです。高速化が効くのは、そのボトルネックに
触れるモードだけです。

**F13 · 1 命令の内側での誤った開始位置が、戦闘中のフレームレートを半分にした。** 新品の Steam 版からの最初の変換では、
プレイヤーが発砲するたびに Zombies が 25 fps まで落ちました。ホットな関数がインタプリタで動いていたのです。カタログが
次の関数の開始位置をルートの最初の命令の内側に置いたため、境界付きのスイープは 0 バイトしかデコードせず、ルートは
何も言わずに捨てられていました。1 つずつ処理するリフターがすでにしていたように、そのようなルートを境界なしでスイープすると、
それらは変換済みコードに戻りました。

</details>

<a name="method"></a>

<details>
<summary><b>手法</b>: 予測し、それから計測する</summary>

**予測し、それから計測する。**

- 結果を読む前に予測を書く: このベータ版の時点で、番号付きのものが約 1,100 件。
- 構成ごとに最低 3 回実行する。実行ごとのばらつきは 30〜64% なので、n = 3 では約 40% 未満の差は見えない。
- 変更は、それが有効であることを示さなければならない: ログにそれが作動したことが出ている必要がある。
- レベルに到達しなかった実行は死んだ実行であり、データ点ではない。
- 画面はログに勝つ。画面がプローブと食い違うなら、間違っているのはプローブ。

**決定論的な記録と再生。** すべてのゲストスレッドを 1 つのホストスレッド上のコルーチンにすることで、非決定性の大半の
原因はなくなります。再生は、想定するのではなく、記録と照合して確認します。外部からの入力はすべて 3 つの境界で捕捉されます。
インポートのディスパッチャー、ウィンドウメッセージの排出、消費されたオーディオバッファです。ジャーナルは約 16 MB です。
これにより、フラグをちょうど 1 つだけ変えて、同じ実行を 2 回行えます。

**失敗するのは計測器である。** 途中で、200 近い所見を撤回しました。最大の割合(31%)は、別の問いに答えていた計測器で、
次(17%)は、そもそも答えられない計測器でした。そのため、ここでのすべてのオラクルは入力を明示し、その入力がないときは
答えるのを拒否します。

**マッチルールのクリーンルーム。** マルチプレイヤーと Zombies は、マッチのルールを、Steam がもう配布していない日次パッチ
ファイルから取っています。[runtime/match_rules/](runtime/match_rules/) にある代替物は、元のスクリプトを一度も見たことのない
チームによって書かれました。一方のチームがゲームから振る舞いの仕様書を書き、もう一方のチームがその仕様書だけからコードを書き、
両者は日付つきで保管された書面の質疑応答だけを通じてやり取りしました。

**誰が何をするか。** AI エージェントはスループットを提供します。シムの作成、1 回の実行で数百万回の呼び出しに対する二分探索、
数万行の読み込みです。人間は目標を与え、実際に画面に映っているものに基づいて修正し、耳触りのよい結論を退けます。
これは 1 本のゲーム、数か月の作業、そして多くの手作業による介入です。


</details>

<a name="install"></a>

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/ja/title-install-light.svg">
  <img src="docs/assets/art/ja/title-install-dark.svg" alt="インストール" height="76">
</picture>

**必要なもの**

- **20 GB の空き容量**がある Apple シリコンの Mac(変換のピークは約 10 GB で、約 4 GB が残ります)。
- ゲームを所有するアカウントでサインインした Mac 版 Steam。
- Valve のラッパーを外した、ゲームの 3 つの実行ファイル(下の[ゲームファイル](#your-game-files)を参照)。

**macOS 26 以降: ターミナル不要**

1. [リリース](https://github.com/adrbn/bo2-mac/releases)から `Black Ops II.app` をダウンロードして開きます。
2. 初回は、macOS が Apple の無料のコマンドラインツールのインストールを案内します。**インストール**をクリックし、
   アプリで**再試行**をクリックしてください。
3. ゲームフォルダを指定します。変換は M1 で約 **1 時間 45 分**です。

- 最初にキャンペーンが約 45 分で変換され、すぐにプレイできます。
- Zombies とマルチプレイヤーは、初めて選んだとき、またはバックグラウンドで変換されます。
- 空きが 8 GB を下回ると、変換はきれいに停止し、あとで中断した場所から再開します。
- アプリは変換ツールを内蔵しており([scripts/make_toolchain.sh](scripts/make_toolchain.sh) でビルド)、ゲームファイルは含まれません。

**アップデート**

- 1 日に 1 回、アプリが新しいリリースを探し、インストールを案内します。
- **インストールして、このバージョンを残す** を選ぶと、現在のアプリが新しいアプリの隣に残るので、元に戻せます。
- アップデートは変更された部分だけをやり直します。ランタイムの修正なら M1 で約 3 分です。

**macOS 14 または 15: ターミナルから**、Homebrew を使い、そのあと上と同じように `Black Ops II.app` を開きます。

```bash
git clone https://github.com/adrbn/bo2-mac.git && cd bo2-mac
brew install llvm@17 cmake ninja libvpx unicorn
pip3 install capstone
scripts/make_app.sh --from-source
```

更新するとき、または変換が止まったときは、同じフォルダで `git pull && scripts/make_app.sh --from-source` を実行します。
すでに変換済みの部分は保持されます。それでも失敗する場合は、ログに示されたファイルを添えて issue を立ててください。

<a name="your-game-files"></a>
**ゲームファイル**

- 受け付けるのは、SHA-256 で確認できる Steam ビルドそのものだけです。
- Steam でゲームが更新されることがありますが、この移植版が変換するビルドは引き続きダウンロードできます。ゲームフォルダの
  ビルドが新しい場合はアプリがそう表示し、**Steamからダウンロード** ボタンでターミナルから `bash ~/.bo2-native/app-local/scripts/get_steam_build.sh`
  を実行します。ご自分の Steam アカウントで、そのビルドの exe 3 つを `~/.bo2-native/steam/download/` に置きます。必要なら
  Homebrew で `steamcmd`（Valve）をインストールし、初回のサインインではパスワードと Steam Guard コードを求められます。
  そのあと、この 3 つのファイルから下記のとおりラッパーを外してください。
- Steam の実行ファイルは Valve の SteamStub ラッパーで暗号化されており、**このリポジトリにはそれを除去する手段は一切ありません**。
  復号済みの 3 つのイメージは、購入したコピーから、別途お好みのツールで、ご自身で作成してください。
- それらを `~/.bo2-native/steam/` に `t6sp.exe.unpacked.exe`、`t6mp.exe.unpacked.exe`、`t6zm.exe.unpacked.exe` として置きます。
  SHA-256 の検証で、ファイルが正しいかどうかがすぐにわかります。
- これらのファイルは決して共有しないでください。
- **DLC:** ランチャーは、Windows 上でゲームがするのと同じように、アカウントが所有する DLC を Steam に問い合わせます。
  DLC マップは、所有していて、そのファイルがゲームフォルダにある場合にプレイできます。

<a name="limits"></a>

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/ja/title-limits-light.svg">
  <img src="docs/assets/art/ja/title-limits-dark.svg" alt="制限事項" height="76">
</picture>

- **オンラインプレイなし。** マルチプレイヤーと Zombies は、あなたの Mac 上のレスポンダーを相手に動作します。LAN または Tailscale で一緒にプレイするのは実験的です([一緒に遊ぶ](#play-together)を参照)。League Play は拒否されます。
- **マッチルールは私たちのもの。** クリーンルームで書かれています([手法](#method)を参照)。振る舞いが元のものと
  ところどころ異なる場合があります。
- **発熱。** 長時間のセッション中、Mac は非常に高温になります(M1 で 111〜116 °C と報告)。電源を接続してプレイしてください。
  バッテリー駆動では、macOS がゲームを強く制限します。電源に接続すると減速は避けられますが、発熱は避けられません。
- **各マップの最初のゲーム。** シェーダーは初めて使われるときに Metal 向けに変換されるため、最初のロードは長くなり、
  最初の 1 分間はカクつくことがあります。すべてキャッシュされるので、次回からは高速にロードされ、滑らかに動作します。
- **解像度。** ゲームは 1920×1080 で描画し、1280×720 のウィンドウまたはフルスクリーン(⌘F)で表示します。
- **コントローラー。** Xbox と PlayStation のコントローラーに有線または Bluetooth で対応し、振動もあります。テスト済みは Bluetooth 接続の DualSense のみです。
- **他の Mac。** 計測したのは M1 1 台のみです。M2 Pro でも変換と動作が確認されていますが(最初の外部からの報告)、
  他の Mac について数値は主張しません。
- **Zombies。** Grief と Turned は試していません。LAN 経由の協力プレイとローカルの画面分割は実験的です。
- **macOS のオーディオ。** システムの `coreaudiod` が不調のとき、キャンペーンは最初の動画で止まります。
  `afplay -t 1 /System/Library/Sounds/Tink.aiff` が約 1 秒で終わることを確認してください。Mac を再起動すると直ります。

<a name="roadmap"></a>

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/ja/title-next-light.svg">
  <img src="docs/assets/art/ja/title-next-dark.svg" alt="これから" height="76">
</picture>

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/ja/next-light.svg">
  <img src="docs/assets/art/ja/next-dark.svg" alt="今: 2 台の Mac で一緒に。もうすぐ: シェーダー待ちなし、120 Hz で 60 超え、エイムアシスト。その先: Grief と Turned、クロスプレイサーバー。" width="100%">
</picture>

1. **皆さんの報告**: Mac のモデル、フレームレート、何が壊れたかを [issue](https://github.com/adrbn/bo2-mac/issues) で。
   何よりも、2 台の Mac で一緒にプレイした結果を。
2. **シェーダー待ちなし**: シェーダーを最初のマッチの前にビルドし、マップの最初のゲームで待つこともカクつくこともなくします。
3. **変換の短縮**: ほとんど実行されないコードに対する最適化を減らします。3 つのモードで共有している関数は 4 % にすぎないため、
   共有コードを 1 度だけ変換しても得られるものは小さいでしょう。
4. **より速く、発熱なしで**: キャンペーンはスケジューラスレッドが律速で、ボット 11 体のマルチプレイヤーはサーバースレッドが
   律速です。最もホットな関数をネイティブで書き直し(リバーブはすでにネイティブで動いています)、その後 120 Hz の画面向けに
   60 を超えるフレームレートを目指します。
5. **コントローラー**: エイムアシスト、PlayStation コントローラー使用時の PlayStation ボタンアイコン。
6. **一緒に**: Grief と Turned、より整った画面分割のレイアウト([#14](https://github.com/adrbn/bo2-mac/issues/14))、
   その後、コミュニティのクロスプレイサーバーでのオンラインプレイ([#17](https://github.com/adrbn/bo2-mac/issues/17))。
7. **その先**: MetalFX、フレーム提示時のポストプロセス、プレイヤー自身のコピーから読み込む差し替えテクスチャ、
   ハードウェアレイトレーシング対応の Mac(M3 以降)でのレイトレーシングによる影とアンビエントオクルージョン、その後 Mac に録画を保存する Theater。

<details>
<summary><b>リポジトリ</b>: どこに何があるか</summary>

| パス | 内容 |
|---|---|
| [runtime/win32/](runtime/win32/) | Win32 ランタイム: kernel32、スケジューラ、Direct3D 11、サウンド、入力、ローカルサービスのレスポンダー |
| [runtime/gfx/](runtime/gfx/) | Metal バックエンド: プレゼンテーション、シェーダーキャッシュ、レンダーターゲット |
| [runtime/match_rules/](runtime/match_rules/) | マルチプレイヤーと Zombies のクリーンルームのマッチルール |
| [tools/](tools/) | リフトドライバー、カタログ、IR パス、逆アセンブルと解析のツール |
| [tools/remill-patches/](tools/remill-patches/) | Remill v6.0.1 の上に載せているパッチ |
| [scripts/](scripts/) | `make_app.sh`、Steam のインストーラーとコンバーター、ランチャー。[scripts/lua/](scripts/lua/)、一緒にプレイするためのメニュー項目 |
| [third_party/HLSLcc](third_party/HLSLcc) | DXBC から Metal へのシェーダー変換 |
| [docs/](docs/) | プレリリースの状況、ツールチェーン |

</details>

## 法的事項

ユーザーが所有するコピーを、ユーザーが所有するハードウェアで使うためのものです。

- エンジンのソースコードも、流出したコードも使用していません。
- 入力のバイナリも、再コンパイルした出力も配布しません。ゲームファイルは一切含まれていません。プレイヤーは自分自身の
  Steam 版 Call of Duty: Black Ops II が必要です。コンバーターは Steam ビルドそのもの(SHA-256)だけを受け付け、
  所有権はゲームの起動のたびに、プレイヤー自身の Steam クライアントによって確認されます。Steam にサインインしていない、
  またはアカウントがゲームを所有していない場合、ゲームは起動を拒否します。
- コピープロテクションは、ゲームが書かれたとおりに実行されます。その中のものは何もパッチで取り除かれていません。
  このリポジトリには、Valve の SteamStub ラッパーを除去する手段は一切ありません。
- ゲームが想定するオンラインサービスには、ゲーム自身のリクエストから書き起こしたローカルのレスポンダーが応答します。
  Activision のサーバーには接続せず、オンラインプレイもなく、ゲームの所有権は引き続きプレイヤーの Steam で確認されます。
  一緒にプレイする通信は、プレイヤーの Mac 同士がネットワークまたは Tailscale 経由で直接行い、サーバーは介在しません。
  マッチルールはクリーンルームで書かれました。
- ここで書かれたコードは GPL-3.0 でライセンスされています([LICENSE](LICENSE))。
- Unicorn(GPL-2.0)は、配布されるバイナリの中で GPL-3.0 のコードと結合されることは決してありません。アプリは Unicorn の
  未改変のライブラリを、他のツールの隣に別ファイルとして内蔵します。それはプレイヤー自身の Mac 上でゲームバイナリに
  リンクされ([tools/boot.py](tools/boot.py))、そのバイナリは決して配布されません。各リリースでは、GPL-2.0 が求めるとおり、
  内蔵する Unicorn のバージョンそのもののソース(`unicorn-<version>-source.tar.gz`)を公開します。内蔵するすべてのツールの
  ライセンスは、アプリの `Contents/Resources/toolchain/licenses` にあります。

これは非公式のファンプロジェクトです。Call of Duty と Black Ops は Activision Publishing, Inc. の商標です。Steam は
Valve Corporation の商標です。このプロジェクトは、Activision、Treyarch、Microsoft、Valve と提携しておらず、承認も
後援も受けていません。プレイするにはゲームを購入してください。

## 関連プロジェクト

- **Switch と Windows 上の Black Ops II**: AlvaroEPena による [bo2-360-nx](https://github.com/AlvaroEPena/bo2-360-nx)。Xbox 360 版を静的再コンパイルしたものです。その
  参加コードと、ゲームのメニューに項目を追加する方法が、ここでの JOIN LAN GAME の道しるべになりました。
- **Apple Silicon 上の Black Ops III**: mawlicious による [bo3mac](https://github.com/mawlicious/bo3mac)。bo2-mac に触発されたプロジェクトです。別のプロジェクトであり、提携関係はなく、ここではテストしていません。

## Star History

<a href="https://www.star-history.com/#adrbn/bo2-mac&Date">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://api.star-history.com/svg?repos=adrbn/bo2-mac&type=Date&theme=dark" />
    <source media="(prefers-color-scheme: light)" srcset="https://api.star-history.com/svg?repos=adrbn/bo2-mac&type=Date" />
    <img alt="Star History Chart" src="https://api.star-history.com/svg?repos=adrbn/bo2-mac&type=Date" />
  </picture>
</a>
