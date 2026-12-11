<div align="center">

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/hero-public-light.svg">
  <img src="docs/assets/hero-public.svg" alt="bo2-mac: Call of Duty: Black Ops II を x86-32 Windows から ARM64 ネイティブの macOS 向けに静的再コンパイル。お手持ちの Steam 版から変換。Apple M1 で、キャンペーン 51〜60 フレーム/秒、Zombies 57〜60、ボット戦マルチプレイヤー 53〜60。" width="100%">
</picture>

# bo2-mac

**Call of Duty: Black Ops II を、32 ビット x86 Windows から ARM64 ネイティブの macOS へ静的再コンパイル。**<br>
キャンペーン、Zombies、マルチプレイヤーを、ボット相手または LAN で一緒に、お手持ちの Steam 版からあなたの Mac 上でビルドします。

<a href="README.md">English</a> · <a href="README.fr.md">Français</a> · <a href="README.es.md">Español</a> · <a href="README.pt-BR.md">Português</a> · <a href="README.de.md">Deutsch</a> · <a href="README.it.md">Italiano</a> · <a href="README.ru.md">Русский</a> · <b>日本語</b> · <a href="README.ko.md">한국어</a> · <a href="README.zh.md">中文</a>

<a href="#インストール"><img src="docs/assets/btn-play.svg" alt="プレイする" height="40"></a>&nbsp;
<a href="#結果"><img src="docs/assets/btn-results.svg" alt="結果" height="40"></a>&nbsp;
<a href="#パイプライン"><img src="docs/assets/btn-pipeline.svg" alt="パイプライン" height="40"></a>&nbsp;
<a href="#発見"><img src="docs/assets/btn-findings.svg" alt="発見" height="40"></a>&nbsp;
<a href="#ロードマップ"><img src="docs/assets/btn-roadmap.svg" alt="ロードマップ" height="40"></a>

<a href="https://news.ycombinator.com/item?id=50449891"><img src="docs/assets/btn-hackernews.svg" alt="Hacker News に掲載" height="44"></a>

![source: x86-32 Windows](https://img.shields.io/badge/source-x86--32%20Windows-ff6a00?style=flat-square&labelColor=0b0b0c)
![target: ARM64 macOS](https://img.shields.io/badge/target-ARM64%20macOS-ff6a00?style=flat-square&labelColor=0b0b0c)
![lifter: Remill, LLVM 17](https://img.shields.io/badge/lifter-Remill%20%E2%86%92%20LLVM%2017-ff6a00?style=flat-square&labelColor=0b0b0c)
![renderer: D3D11 to Metal](https://img.shields.io/badge/renderer-D3D11%20%E2%86%92%20Metal-ff6a00?style=flat-square&labelColor=0b0b0c)
![Wine: none](https://img.shields.io/badge/Wine-none-ff6a00?style=flat-square&labelColor=0b0b0c)
![game files in this repository: none](https://img.shields.io/badge/game%20files-none-f4f1ea?style=flat-square&labelColor=0b0b0c)
[![latest release](https://img.shields.io/github/v/release/adrbn/bo2-mac?style=flat-square&labelColor=0b0b0c&color=ff6a00&label=release)](https://github.com/adrbn/bo2-mac/releases/latest)
![status: beta](https://img.shields.io/badge/status-beta-f4f1ea?style=flat-square&labelColor=0b0b0c)

<sub>[なぜ作るのか](#なぜ作るのか) · [概要](#概要) · [手法](#手法) · [制限事項](#制限事項) · [リポジトリ](#リポジトリ) · [法的事項](#法的事項)</sub><br>
<sub>ベータ版、2026-11-03 · Apple M1 1 台で計測(パフォーマンスコア 4 + 高効率コア 4、16 GB)</sub>

</div>

<p align="center"><a href="https://github.com/adrbn/bo2-mac/raw/main/docs/assets/gameplay.mp4"><img src="docs/assets/preview.gif" alt="macOS 上でネイティブ動作するキャンペーン、Zombies、マルチプレイヤー" width="560"></a><br>
<sub>Apple M1 でのキャンペーン(Angola)、Zombies(Town)、マルチプレイヤー(Hijacked、ボット戦)。プレイ中に録画したもので、右上の数字はフレーム/秒です。画面収録自体が負荷となり、特にキャンペーンでは数字がいくらか下がります。<a href="https://github.com/adrbn/bo2-mac/raw/main/docs/assets/gameplay.mp4">80 秒の動画(MP4、20 MB)</a></sub></p>

> [!IMPORTANT]
> **このリポジトリにはゲームファイルも、変換済みのゲームコードも一切含まれていません。** お手持ちの Steam 版 Black Ops
> II を、あなたの Mac 上で、あなたの Mac 用のアプリに変換するだけです。ゲームのコードはそのアプリの中に入るため、
> 完成品を配布することは誰にもできません。各自が自分の分をビルドし、共有してはなりません。非公式のファンプロジェクトであり、
> Activision、Treyarch、Microsoft とは無関係です。プレイするにはゲームを購入してください。ベータ版: [何が実証され、何が未実証か](docs/PRERELEASE.md)をお読みください。

---

<img src="docs/assets/rule-01.svg" alt="" width="100%">

## なぜ作るのか

Black Ops II は Mac 版が出ておらず、Apple Silicon ではこれまで実質的にプレイできませんでした。
[AppleGamingWiki](https://www.applegamingwiki.com/wiki/Call_of_Duty:_Black_Ops_II) では、CrossOver ではプレイ不可、
Rosetta 2 では非対応とされています。残る手段は Parallels 上の Windows ARM 仮想マシンで、報告されるフレームレートは
M1 Max での対戦中 1 フレーム/秒から、M3 や M4 での 60〜80 まで幅があります
([MacGamingDB](https://macgamingdb.app/games/call-of-duty-black-ops-ii))。ここではゲームを起動前に一度だけ
ネイティブの ARM64 アプリへ変換します。ベースモデルの M1 で 51〜60 フレーム/秒、Windows も仮想マシンも不要です。
ネイティブであることは、他の Mac アプリと同じように修正や拡張ができることも意味します。PC 版にはなかった画面分割が、
Zombies に実験的オプションとして入っているのもその一例です。

## 概要

bo2-mac は、Black Ops II の 3 つの実行ファイル、すなわちキャンペーン(`t6sp.exe`)、Zombies(`t6zm.exe`)、
マルチプレイヤー(`t6mp.exe`)を受け取り、その x86 マシンコードを事前に ARM64 マシンコードへ変換します。
[Remill](https://github.com/lifting-bits/remill) が各関数を LLVM IR にリフトし、独自のパスの連なりがその IR を書き換え、
結果は手書きの Win32 ランタイムとリンクされます。そのランタイム上の Direct3D 11 は Metal で描画されます。
Wine も JIT もなく、ゲームは 1 つのプロセスでネイティブコードとして動作します。3 つの実行ファイル全体で約 150,000 個の
関数が変換されます。コピープロテクションが隠している短いシーケンスだけが小さな x86 インタプリタで実行され、
変換から漏れたコードも同様です。そのため、穴があってもゲームがクラッシュするのではなく、速度が落ちるだけで済むように作られています。

Apple M1 では、キャンペーンは **51〜60 フレーム/秒** で動作し、すべてのミッションがロードされて次のミッションへ引き継がれ、
エンドクレジットまで到達します。Zombies は **6 つのマップ** をゲーム本来のメニューからソロでプレイでき、**57〜60** です。
マルチプレイヤーは本物のメニューからボット相手に 11 のゲームモードをプレイでき、**53〜60** です。1 つのアプリ
`Black Ops II.app` でキャンペーンが起動し、各メニューの CAMPAIGN / ZOMBIES / MULTIPLAYER の項目で
他のゲームに切り替わります。マルチプレイヤーと Zombies は、LAN または Tailscale 経由で一緒にプレイすることもでき、
ゲーム自身のメニューからコードで参加します(実験的: 1 台の Mac 上の 2 つのコピーでテスト済み)。

あなた自身以外のどこからも何もダウンロードしません。コンバーターはあなたが購入したコピーの実行ファイルを読み取り、
バイト単位で検証し、あなたのマシン上でアプリをビルドします。

<img src="docs/assets/rule-02.svg" alt="" width="100%">

## 結果

| | 計測値 | 条件 |
|---|---|---|
| キャンペーン | **51〜60 fps** | すべてのミッションがロードされ、エンドクレジットまで連結する。最初から最後まで通しでプレイしたわけではない |
| Zombies | **57〜60 fps**(Die Rise 43〜58) | TranZit、Mob of the Dead、Nuketown、Origins、Buried、Die Rise、ソロ、本物のメニュー経由 |
| ボット戦マルチプレイヤー | **53〜60 fps** | 本物のメニュー経由で 11 のゲームモード: 1 ラウンド完走、スコアボード、ロビーへ戻る |
| 一緒にプレイ(LAN、Tailscale) | **2 人** | 1 台の Mac 上の 2 つのコピー: JOIN LAN GAME に入力したコード、ホストのロビー、Nuketown の 1 ラウンド完走、TranZit の 1 ゲーム。2 台の Mac 間ではまだ |
| ゲーム内世界と実時間 | **≈ 1.0×** | ゲーム自身のサーバークロックと実時間の比較 |
| プレイヤーの Mac での変換 | M1 で **約 1 時間 45 分**(キャンペーンのみ: 約 45 分) | キャンペーンは変換が終わり次第プレイ可能。Zombies とマルチプレイヤーが続く |
| ディスク | ピーク時 約 **10 GB**、保持 約 **4 GB** | 変換後に残るのはリンク済みバイナリのみ |

フレームレートは、実際に画面へ提示されたドローアブルを数えたもので、画面と Metal HUD で確認しています。

**プレイできる内容**

<table>
<tr>
<td width="33%" valign="top"><img src="docs/assets/card-public-campaign.svg" alt="キャンペーン" width="100%"><br>
本物のメインメニュー: NEW STORY、RESUME STORY、REPLAY MISSION。<code>angola</code> からエンドクレジットまで、
ミッションがロードされて次へ引き継がれます。Strike Force ミッションはクリックで開始します。</td>
<td width="33%" valign="top"><img src="docs/assets/card-public-zombies.svg" alt="Zombies" width="100%"><br>
6 つのマップをソロで: メインメニュー、ロビー、マッチ、Game Over、スコアボード、そして同じプロセス内で次のマッチ。
DLC マップは Steam アカウントが所有していればプレイできます。2 人用の画面分割と LAN 経由の協力プレイは実験的です。</td>
<td width="33%" valign="top"><img src="docs/assets/card-public-multi.svg" alt="マルチプレイヤー" width="100%"><br>
本物のメニューからボット相手のカスタムゲーム: CHOOSE CLASS、HUD、1 ラウンド完走、スコアボード、
そしてロビーへ戻る。ほかのプレイヤーはコードで LAN 経由で参加します。マッチのルールは本プロジェクト独自のスクリプトです。</td>
</tr>
</table>

3 つのモードすべてで、キーボードとマウス、または GameController.framework 経由で XInput として扱う DualSense が使えます。
サウンドあり。移動キーはキーボード上の位置に従います(AZERTY なら ZQSD、QWERTY なら WASD)。ただし、ゲームのオプションで
自分で割り当てた場合は除きます。

<img src="docs/assets/rule-03.svg" alt="" width="100%">

## パイプライン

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
記録されます(`[INTERP]`)。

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

<img src="docs/assets/rule-04.svg" alt="" width="100%">

## 発見

各項目は、画面上で見えた症状、計測された原因、そして修正の効果です。

<details>
<summary><b>13 の発見</b>、x87 の丸めモードから、1 命令の内側での誤った開始位置まで</summary>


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

<img src="docs/assets/rule-05.svg" alt="" width="100%">

## 手法

**予測し、それから計測する。**

- 結果を読む前に予測を書く: このベータ版の時点で、番号付きのものが約 1,100 件。
- 構成ごとに最低 3 回実行する。実行ごとのばらつきは 30〜64% なので、n = 3 では約 40% 未満の差は見えない。
- 変更は、それが有効であることを示さなければならない: ログにそれが作動したことが出ている必要がある。
- レベルに到達しなかった実行は死んだ実行であり、データ点ではない。
- 画面はログに勝つ。画面がプローブと食い違うなら、間違っているのはプローブ。

<details>
<summary><b>記録と再生、撤回、クリーンルーム、誰が何をするか</b></summary>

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

<img src="docs/assets/rule-07.svg" alt="" width="100%">

## 制限事項

- **オンラインプレイなし。** マルチプレイヤーと Zombies は、あなたの Mac 上のレスポンダーを相手に動作します。LAN または Tailscale で一緒にプレイするのは実験的です([インストール](#インストール)を参照)。League Play は拒否されます。
- **マッチルールは私たちのもの。** クリーンルームで書かれています([手法](#手法)を参照)。振る舞いが元のものと
  ところどころ異なる場合があります。
- **発熱。** 長時間のセッション中、Mac は非常に高温になります(M1 で 111〜116 °C と報告)。電源を接続してプレイしてください。
  バッテリー駆動では、macOS がゲームを強く制限します。電源に接続すると減速は避けられますが、発熱は避けられません。
- **各マップの最初のゲーム。** Zombies とマルチプレイヤーでは、マップのロード中にシェーダーが Metal 向けに変換されるため、
  最初のロードは長くなり、最初の 1 分間はまだ少しカクつくことがあります。キャンペーンでは、シェーダーは初めて現れたときに
  変換されるため、ロード中のシネマティックは滑らかなままで、ある場所を初めて通過するときにカクつくことがあります。
  すべてキャッシュされるので、次回からは高速にロードされ、滑らかに動作します。
- **ウィンドウ。** ゲームは 1280×720 のウィンドウで動作します。
- **他の Mac。** 計測したのは M1 1 台のみです。M2、M3、M4 はより高速なはずですが、数値は主張しません。
- **キャンペーン。** すべてのミッションがロードされ連結しますが、すべてを最初から最後まで通してプレイしたわけではありません。
- **Zombies。** LAN または Tailscale 経由の協力プレイは実験的で、Grief と Turned は試していません。2 人用のローカル画面分割は
  実験的で、プレイヤー 2 はラウンド 1 の開始時に登場します。
- **macOS のオーディオ。** システムの `coreaudiod` が不調のとき、キャンペーンは最初の動画で止まります。
  `afplay -t 1 /System/Library/Sounds/Tink.aiff` が約 1 秒で終わることを確認してください。Mac を再起動すると直ります。

<img src="docs/assets/rule-08.svg" alt="" width="100%">

## インストール

必要なものは、Apple シリコンの Mac、**20 GB 以上の空き容量**(変換のピークは約 10 GB で、約 4 GB が残ります)、
そしてゲームを所有するアカウントでサインインした Mac 版 Steam です。

**macOS 26 以降: ターミナル不要。** [リリース](https://github.com/adrbn/bo2-mac/releases)から `Black Ops II.app` を
ダウンロードして開きます。変換ツール(LLVM 17、Remill、Unicorn、libvpx、HLSLcc、capstone。
[scripts/make_toolchain.sh](scripts/make_toolchain.sh) でビルド)を内蔵しており、ゲームファイルは含まれません。初回は、
macOS が Apple の無料のコマンドラインツールのインストールを案内します。「インストール」をクリックし、その後アプリのウィンドウで
「再試行」をクリックしてください。
1 日に 1 回、起動時にアプリが新しいリリースを探し、インストールを案内します。「インストールして、このバージョンを残す」を
選ぶと、現在のアプリがバージョン名を付けた名前で隣に残るので、それを開けば元に戻せます。アップデートは変換済みのものを残し、変更が関わる部分だけをやり直します。ランタイムの修正なら、M1 で 3 つのモードの再リンクに約 3 分かかります。

**macOS 14 または 15: ターミナルから**、Homebrew を使います。

```bash
git clone https://github.com/adrbn/bo2-mac.git && cd bo2-mac
brew install llvm@17 cmake ninja libvpx unicorn
pip3 install capstone
scripts/make_app.sh --from-source
```

`Black Ops II.app` を開き、ゲームフォルダを指定して変換させます。M1 で約 1 時間 45 分で、キャンペーンが最初に約 45 分です。
キャンペーンは変換が終わり次第プレイできます。その時点でプレイすれば、Zombies とマルチプレイヤーは、ゲームのメニューで
初めて選んだときに変換されます。そうでなければ、変換は 3 つすべてに対して続きます。ディスクの空きが
8 GB を下回ると、変換はきれいに停止し、中断した場所から再開します。

**Zombies 画面分割(実験的)。** 2 つ目のコントローラーを接続し、Zombies のロビーでそのコントローラーの Start か A を
押すと、コンソールと同じようにプレイヤー 2 が参加します。そのコントローラーの B を押すか、接続を外すとプレイヤー 2 は抜けます。
プレイヤー 1 が上半分、プレイヤー 2 が下半分をプレイします。画面は試合開始時に分割され、プレイヤー 2 はラウンド 1 の開始時に
登場します。誰も参加しなければ、ゲームは 1 人用の全画面のままです。チェックを入れる項目はありません。

**LAN または Tailscale で一緒にプレイ(実験的)。** マルチプレイヤーと Zombies を、ゲーム自身のメニューから。ホストは
**CUSTOM GAMES** を開いて **LAN GAME** をオンにします。その行に `NG8A-9TB8` のようなコードが表示され、Mac が
[Tailscale](https://tailscale.com) に接続していれば **TAILSCALE** の行に 2 つ目のコードが表示されます。ほかの人は MULTIPLAYER または
ZOMBIES メニューの **JOIN LAN GAME** を選んでコードを入力します。同じネットワークからは LAN のコード、ホストの tailnet 内ならどこからでも
Tailscale のコードです。コードはホストのアドレスそのものなので、間に何も必要ありません。LAN GAME はホストがオンにするまでオフで、
その後は記憶されます。オフの間は、ネットワーク上の何もゲームに到達できません。macOS がローカルネットワークの使用を許可するか
一度尋ねます。許可してください。インターネットには何も送られません。1 台の Mac 上の 2 つのコピーで、Tailscale を含めてテスト済みです。
2 台の Mac 間ではまだです。

**更新するとき、または変換が止まったとき。** リポジトリのフォルダで `git pull && scripts/make_app.sh --from-source` を
実行します。すでに変換済みの部分は保持され、変換は再開されます。更新では、その変更が影響する部分だけをやり直します。
ランタイムの修正なら、再変換する代わりに M1 で約 3 分で 3 つのモードを再リンクします。それでも失敗する場合は、
ログに示されたファイルを添えて issue を立ててください。

コンバーターは、SHA-256 で確認できる、Steam ビルドそのものだけを受け付けます。Steam の実行ファイルは Valve の SteamStub
ラッパーで暗号化されており、**このリポジトリにはそれを除去する手段は一切ありません**。コンバーターは、復号済みの 3 つの
イメージが `~/.bo2-native/steam/` にあることを前提とします(`t6sp.exe.unpacked.exe`、`t6mp.exe.unpacked.exe`、
`t6zm.exe.unpacked.exe`)。それらは、購入したコピーから、別途お好みのツールで、ご自身で作成してください。除去すべきなのは
ラッパーだけです。上記のファイル名と SHA-256 の検証によって、ファイルが正しいかどうかがすぐにわかります。これらのファイルは
決して共有しないでください。

**DLC。** ランチャーは、Windows 上でゲームがするのとまったく同じように、アカウントが所有する DLC を Steam クライアントに
問い合わせます。DLC マップは、所有していて、そのファイルがゲームフォルダにある場合にプレイできます。

<img src="docs/assets/rule-09.svg" alt="" width="100%">

## リポジトリ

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

<img src="docs/assets/rule-10.svg" alt="" width="100%">

## ロードマップ

1. **このベータ版**: 新品の Steam 版からの 3 つのモードを、ビルドした Mac 以外の Mac で。皆さんの報告
   (Mac のモデル、フレームレート、何が壊れたか)が次に進む方向を決めます。
   最初の外部からの報告、2026-11-05: M2 Pro(16 GB)で、途中で見つかった 3 つの修正の後に、変換が完了してゲームが
   起動しました([#4](https://github.com/adrbn/bo2-mac/issues/4)、[#5](https://github.com/adrbn/bo2-mac/issues/5)、[#6](https://github.com/adrbn/bo2-mac/issues/6))。
2. **ターミナル不要**: 完了。ダウンロードして開くだけの 1 つのアプリで、ビルド済みのツールを内蔵しているため、
   Mac 上でコンパイルされるのはゲーム本体だけです。自動更新にも対応します(macOS 26 以降。macOS 14 と 15 は
   ターミナルでのインストールのままです)。
3. **完全に変換**: Unicorn インタプリタ経由でまだ動いている 46 個のコードブロックを事前に変換し、変換されたすべての命令を
   インタプリタと照合して検証します。変換済みの任意の関数をインタプリタに戻して、二分法で誤った関数を見つけられます。
4. **シェーダー待ちなし**: シェーダーを、起動時(マルチプレイヤーで約 3 分)やプレイ中(新しいエフェクトが現れたときの
   フリーズ)ではなく、最初のマッチの前にビルドします。着手済み: シェーダーはバッチでコンパイルされるようになり、
   直近のセッションのものは起動時にバックグラウンドでコンパイルされます。Xcode のない M1 でのマルチプレイヤー
   (数回の試行であり、ベンチマークではありません)では、マッチ最初の 2 分間のシェーダーコンパイルが、初回起動で
   18〜25 秒から 10〜14 秒に、次の起動で約 5 秒になりました。300 ms を超えるフリーズは 15〜22 回から 13〜15 回、
   そして 7 回になりました。初回起動では、フリーズの頻度はまだほぼ同じです。
5. **変換の短縮**: M1 で約 2.5 時間から 1 時間 45 分へ(2026-11-06、3 つのモードすべてで計測: 準備は実行ファイルを
   1 度だけ読み、リフトとフォールドはメモリが許す限りのすべてのコアを使います)。更新では、変更のあった部分だけを
   やり直すようになりました(ランタイムの修正: 約 3 分)。次は、ほとんど実行されないコードに対する最適化の軽減です。
   3 つのモードで共有している関数は 4 % にすぎないため、共有コードを 1 度だけ変換しても得られるものは小さいでしょう。
6. **より速く、発熱なしで**: キャンペーンは描画ではなくスケジューラスレッドが律速で、ボット 11 体のマルチプレイヤーは
   サーバースレッドが律速です。着手済み: リバーブは 3 つのモードすべてでネイティブに動き、サウンドスレッドの時間が約 40 % 減りました。他の最もホットな関数のネイティブでの書き直しが次に来て、その後に 120 Hz の画面向けに
   60 を超えるフレームレートが続きます。
7. **コントローラー**: 振動とエイムアシスト。
8. **一緒に**: PC 版にはなかった Zombies のローカル画面分割は、実験的です(1 本のゲーム、2 人のプレイヤー、
   上下の半分ずつ、M1 で約 28 fps)。アプリのメニューにスイッチがあります。LAN または Tailscale 経由のマルチプレイヤーと Zombies の
   協力プレイは、1 台の Mac 上の 2 つのコピーの間で動作し、ゲーム自身のメニューからコードで参加します。次は 2 台の Mac、その後は Grief と Turned です。その後は、コミュニティのクロスプレイサーバーでのオンラインプレイです([#17](https://github.com/adrbn/bo2-mac/issues/17))。
9. **その先**: MetalFX、フレーム提示時のポストプロセス、プレイヤー自身のコピーから読み込む差し替えテクスチャ、ハードウェアレイトレーシング対応の Mac（M3 以降）でのレイトレーシングによる影とアンビエントオクルージョン。

<img src="docs/assets/rule-11.svg" alt="" width="100%">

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

<div align="center"><img src="docs/assets/footer.svg" alt="" width="100%"></div>
