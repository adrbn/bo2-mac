<div align="center">

<img src="docs/assets/art/zh/hero.svg" alt="Black Ops II，在你的 Mac 上。Call of Duty: Black Ops II 从 32 位 x86 Windows 静态重编译为原生 ARM64 macOS，用你自己的 Steam 副本在你的 Mac 上构建。" width="100%">

### 在 Apple silicon 上原生运行。无需 Windows，无需 Wine，无需虚拟机。

<a href="#install"><img src="docs/assets/art/zh/btn-download.svg" alt="下载" height="52"></a>&nbsp;
<a href="https://github.com/adrbn/bo2-mac/raw/main/docs/assets/gameplay.mp4"><picture>  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/zh/btn-watch-light.svg">  <img src="docs/assets/art/zh/btn-watch-dark.svg" alt="看它运行" height="52"></picture></a>&nbsp;
<a href="#play-together"><picture>  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/zh/btn-together-light.svg">  <img src="docs/assets/art/zh/btn-together-dark.svg" alt="一起玩" height="52"></picture></a>

<a href="README.md">English</a> · <a href="README.fr.md">Français</a> · <a href="README.es.md">Español</a> · <a href="README.pt-BR.md">Português</a> · <a href="README.de.md">Deutsch</a> · <a href="README.it.md">Italiano</a> · <a href="README.ru.md">Русский</a> · <a href="README.ja.md">日本語</a> · <a href="README.ko.md">한국어</a> · <b>中文</b>

<img src="docs/assets/art/zh/tile-campaign.svg" alt="战役，60 fps：每个任务，直至片尾字幕" width="32%"> <img src="docs/assets/art/zh/tile-zombies.svg" alt="僵尸，60 fps：六张地图，单人或合作" width="32%"> <img src="docs/assets/art/zh/tile-multiplayer.svg" alt="多人模式，60 fps：对战机器人，或通过局域网和朋友一起" width="32%">

<sub>在入门款 M1 上 60 fps，即其 60 Hz 屏幕的上限。<a href="https://news.ycombinator.com/item?id=50449891">登上 Hacker News</a> · <a href="https://github.com/adrbn/bo2-mac/releases/latest">最新版本</a></sub>

</div>

> [!IMPORTANT]
> **本仓库不包含任何游戏文件，也不包含任何翻译后的游戏代码。** 它在你的 Mac 上，把你自己的 Black Ops II Steam
> 正版副本变成一个供你的 Mac 使用的应用。每位玩家都要自行构建，且不得分享。非官方的粉丝项目，与
> Activision、Treyarch 或 Microsoft 无关。要游玩，请购买游戏。测试版：请阅读[哪些已被证明，哪些尚未](docs/PRERELEASE.md)。

<a name="three-steps"></a>

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/zh/title-steps-light.svg">
  <img src="docs/assets/art/zh/title-steps-dark.svg" alt="三步开玩" height="76">
</picture>

**从你的 Steam 文件夹，到游戏主菜单。**

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/zh/steps-light.svg">
  <img src="docs/assets/art/zh/steps-dark.svg" alt="1，下载应用。2，指向 Steam。3，开玩。" width="100%">
</picture>

1. 从[发布页面](https://github.com/adrbn/bo2-mac/releases)下载 `Black Ops II.app` 并打开（macOS 26 或更高版本；在 14 和 15 上，
   请[从终端构建](#install)）。
2. 把它指向你的 Steam 游戏文件夹。它会在你的 Mac 上转换游戏：在 M1 上约 1 小时 45 分，先转换战役。
3. 开玩。应用会自动更新。

<a name="play-together"></a>
<img src="docs/assets/art/zh/together.svg" alt="一起玩。一个代码，好友即刻加入。同一网络，或通过 Tailscale 随处连接。" width="100%">

**通过局域网或 Tailscale**，在多人模式和 Zombies 中，从游戏自己的菜单进行：

1. 主机打开 **CUSTOM GAMES** 并开启 **LAN GAME**。会出现一个类似 `NG8A-9TB8` 的代码。如果在
   [Tailscale](https://tailscale.com) 上，**TAILSCALE** 一行会显示第二个代码。
2. 其他人选择 **JOIN LAN GAME** 并输入代码。

没有任何数据发往互联网，而且在主机开启之前，LAN GAME 一直是关闭的。尚未在两台 Mac 之间测试：欢迎告诉我们结果。

**在一台 Mac 上**，在 Zombies 中：接上第二个手柄，在大厅中按它的 Start 或 A。玩家 2 在屏幕下半部分加入
（在 M1 上约 28 fps）。

两者都是实验性的。

<img src="docs/assets/art/zh/stats.svg" alt="150,000 个函数被翻译。0 行 Wine 代码。1 个原生进程。" width="100%">

<a name="how-it-works"></a>

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/zh/title-how-light.svg">
  <img src="docs/assets/art/zh/title-how-dark.svg" alt="工作原理" height="76">
</picture>

**游戏在启动之前一次性翻译完成，之后作为 Mac 代码运行。**

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/zh/how-light.svg">
  <img src="docs/assets/art/zh/how-dark.svg" alt="检查、提升、折叠、运行时、线程" width="100%">
</picture>

- **提前翻译。** 三个可执行文件（战役、Zombies、多人模式）在你的 Mac 上从 x86 机器码转换为 ARM64 机器码，
  共约 150,000 个函数。
- **方法。** [Remill](https://github.com/lifting-bits/remill) 把每个函数提升为 LLVM IR，我们自己的 pass 让它变快，
  再由一个手写的 Win32 运行时来运行。Direct3D 11 由 Metal 绘制。
- **原生。** 没有 Wine，没有 JIT，也没有虚拟机：一个 Mac 进程。
- **安全网。** 只有版权保护所隐藏的短代码序列，以及翻译遗漏的任何代码，才在一个小型 x86 解释器中运行。
  漏洞只损失速度，不会让游戏崩溃。

**为什么**

- Black Ops II 从未登陆过 Mac。
- 在 CrossOver 下无法游玩，在 Rosetta 2 下不受支持（[AppleGamingWiki](https://www.applegamingwiki.com/wiki/Call_of_Duty:_Black_Ops_II)）。
- 在 Parallels 虚拟机中，据报告表现从 M1 Max 上的 1 fps 到 M3 和 M4 上的 60–80 不等
  （[MacGamingDB](https://macgamingdb.app/games/call-of-duty-black-ops-ii)）。
- 在这里：入门款 M1 上 60 fps，而且它可以像任何 Mac 应用一样扩展：比如 PC 版从未有过的 Zombies 分屏。

<details>
<summary><b>五个步骤详解</b>、版权保护，以及为什么不用 Wine</summary>

分五步，全部在玩家的 Mac 上完成：

1. **检查。** 转换器只接受每个可执行文件的确切 Steam 版本，通过 SHA-256 校验。
   启动器会询问你 Mac 上的 Steam 客户端，已登录的账户是否拥有该游戏，否则拒绝运行。
2. **编目与提升。** Ghidra 列出你自己可执行文件中的函数；Remill v6.0.1 把每个函数提升为
   LLVM IR。对提升器的五个补丁保存在 [tools/remill-patches/](tools/remill-patches/) 中，其中包括
   x87 舍入模式，以及一个为每个函数 fork 一个运行中的 Remill、而不是重新加载其 x86 语义的补丁。
3. **折叠。** Remill 的 IR 是正确的，但很慢：每一次客户机内存访问、标志位和 x87 压栈，都是一次调用或一次写入
   `State` 结构的存储。我们的 pass 在 `clang -O2` 之前对其进行重写：客户机的读写被内联，`lock`
   序列变为硬件原子操作，客户机的 `ret` 保留在被提升的代码之内，x87 栈则被提升为
   局部变量。
4. **运行时。** [runtime/](runtime/) 实现了游戏真正调用的 Windows 导入函数，stdcall 参数个数精确无误
   （Steam API 的部分取自 Valve 的公开头文件）。客户机内存是一块 4 GiB 的映射。Direct3D 11 是
   覆盖在 Metal 之上的伪 COM 层；DXBC 着色器经由 [HLSLcc](third_party/HLSLcc) 处理。XAudio2 对接 CoreAudio，
   视频则使用 libvpx 原生解码。
5. **线程。** 客户机线程作为协程在一个宿主线程上启动，这消除了大部分
   非确定性来源，并使一次运行可以重放。快速配置会把服务器、渲染后端、声音混音与解码，以及任务
   工作线程移到真正的宿主线程上。ARM 不是 TSO，因此这需要真正的内存屏障。

**版权保护是被执行的，而不是被绕过的。** 游戏把完整性检查藏在硬件异常、
单步陷阱以及它解密到堆中的代码之后。一个基于 Unicorn 构建的小型 x86 机器
（[x86_guest_vm.cpp](runtime/win32/x86_guest_vm.cpp)、[heap_code.cpp](runtime/win32/heap_code.cpp)）恰好运行这些
序列，然后把控制权交还给重编译后的代码。没有任何检查结果被强行指定，也没有任何密钥被手工放入。

**翻译中的漏洞被设计为损失速度，而不是崩溃。** 当游戏运行到从未被提升的 x86 代码时，
同一台机器会运行其原始字节（[interp.cpp](runtime/win32/interp.cpp)），并在下一个已翻译的块、调用或返回处，把控制权交还给
重编译后的代码。每个被解释执行的地址都会被记录（`[INTERP]`），已知会在那里运行的块会被提前翻译，并逐条指令与解释器核对。

**在线服务由本地应答。** Zombies 和多人模式期待 Demonware；一个根据
游戏自身请求编写的应答器（[dw_local.cpp](runtime/win32/dw_local.cpp)）在你的 Mac 上应答大厅、存储和票据。
没有任何数据离开这台机器，只有一台主机开启 LAN GAME 之后，游戏自身在玩家各自 Mac 之间的流量除外。

<details>
<summary>为什么不用 Wine、CrossOver、DXVK 或 DXMT？</summary>

它们在运行时翻译 Windows 调用，并把 x86 代码保留在 Rosetta 之下。而在这里，x86 代码本身已经不复存在：它在游戏启动之前就是
ARM64 机器码。DXVK 和 DXMT 是 PE DLL，通过 Wine 的
unixlib 机制访问其原生后端；这个移植版没有 Wine，它的 Direct3D 11 是自己的、建立在 32 位客户机内存之上的一层。只有着色器
翻译需要借助外部力量，而 HLSLcc 这个纯 C++ 库就能满足。
</details>

</details>

<details>
<summary><b>测量结果</b></summary>

| | 测量值 | 条件 |
|---|---|---|
| 战役 | **60 fps** | 每个任务都能加载并衔接至片尾字幕；并非所有任务都完整玩过 |
| Zombies | **60 fps** | TranZit、Mob of the Dead、Nuketown、Origins、Buried、Die Rise，单人，通过真实菜单 |
| 对战机器人的多人模式 | **60 fps** | 通过真实菜单的十一种游戏模式：完整一局、计分板、返回大厅 |
| 一起玩（局域网、Tailscale） | **2 名玩家** | 同一台 Mac 上的两个副本：在 JOIN LAN GAME 中输入的代码、主机的大厅、完整一局 Nuketown、一局 TranZit；尚未在两台 Mac 之间测试 |
| 游戏世界与真实时间 | **≈ 1.0×** | 游戏自身的服务器时钟与墙上时间对比 |
| 在玩家 Mac 上的转换 | M1 上 **约 1 小时 45 分**（仅战役：约 45 分钟） | 战役转换完成后即可游玩；Zombies 和多人模式随后跟进 |
| 磁盘 | 峰值约 **10 GB**，保留约 **4 GB** | 转换完成后，只保留链接好的二进制文件 |

帧率统计的是真正呈现到屏幕上的画面，并与 Metal HUD 对照核实。60 是 M1 的 60 Hz 屏幕的上限；繁重的场景可能会低于它。
配备 120 Hz 屏幕、速度更快的 Mac 应该能更高，但尚未测量。

</details>

<a name="findings"></a>

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/zh/title-found-light.svg">
  <img src="docs/assets/art/zh/title-found-dark.svg" alt="我们的发现" height="76">
</picture>

**十三个 bug，每个都在修复前后测量过。其中三个：**

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/zh/found-light.svg">
  <img src="docs/assets/art/zh/found-dark.svg" alt="43 到 58 fps：GPU 每帧都在接收整张地图。8 到 0：一个舍入模式让镜头抖动。12 到 0：卡顿源自我们自己的日志。" width="100%">
</picture>

<details>
<summary><b>全部十三项发现</b>：屏幕上的症状、测得的原因、修复的效果</summary>


**F1 · 提升器忽略了 x87 舍入模式。** 在 Zombies 中，俯卧视角会抖动。`fistp` 在游戏要求截断的地方
却舍入到最近值，位置在视角高度的网络编解码器之内。客户端收到的高度
在 8 个样本中有 8 个是错的，经过一个 Remill 补丁并重新提升该编解码器之后，8 个中错 0 个。

**F2 · x87 控制字中的一个保留位。** 一个战役任务卡死在特效循环中，仅在使用真实
线程时出现。提升器对控制字第 6 位的存储方式与真实硬件不同。一个单行的 Remill 补丁加上四个
重新提升的运行时函数就修好了它，且没有任何减速。

**F3 · 一个 CPU 特性标志会改变算法。** 我们的 `IsProcessorFeaturePresent` 回答了「不支持 SSE2」，于是 C
运行时采用了它的 x87 `ceil`，而这在我们的运行时下会舍入到最近值。某个特效随后永远采样索引 −1：两个
任务卡死。

**F4 · 卡顿是我们自己的日志造成的。** 170–430 毫秒的卡顿，是渲染线程被阻塞在 `write()` 中：我们的日志
被重定向到一个几乎写满的磁盘上的文件。把它通过管道发送给子进程之后，每次运行的卡顿次数从
12 和 8 降到 0 和 0。

**F5 · 着色器翻译把常量移动了 4 个字节。** HLSLcc 把一个 `float2` 放在偏移 24 处的一个 `float` 之后，而
Direct3D 在 20 处读取它。2,664 个着色器中有 31 个受到影响，其中包括眼睛和准星。

**F6 · 保护必须运行。** 选项菜单 8 次中有 8 次卡死。一个完整性检查会改写自己的返回
地址，使其指向解密到堆中的代码，而运行时忽略了这一点。像 Windows 那样运行这段代码之后，
3 次中有 3 次不再卡死。

**F7 · 我们自己的安全保护措施成了障碍。** 我们的一个保护措施在游戏进行到 28 秒时让游戏停止。该项目最大的
收益来自移除我们自己的保护措施和伪共享，而不是巧妙的代码。

**F8 · 空的 API 桩看起来像是服务坏了。** 两个什么也不返回的桩（`CryptGenRandom`、
`StringFromGUID2`）在 Zombies 中看起来像是网络故障。

**F9 · 线程优先级是程序的一部分。** `SetThreadPriority` 曾是一个桩。把混音器的请求传递给
macOS 之后，一次运行中的短音频缓冲区数量从 908–1872 降到 7–71，声音中断也随之消失。

**F10 · 原生蒙皮，逐位一致。** 用 NEON 重写的 CPU 蒙皮得到与原始 x86 相同的位，并使
一个繁重的场景从 17.8 提升到 30.3 fps。

**F11 · 贴花需要游戏的深度偏移。** 焦痕和血迹会随着镜头的轻微转动而出现或消失。游戏会为贴花请求深度偏移；我们的层把它保持为零。把游戏的值传递给 Metal 后问题得到修复。

**F12 · 渲染线程每一帧都在复制关卡几何数据。** 在多人模式和 Zombies 中，它每帧向 GPU 复制 23–63 MB
的顶点数据，其中大部分是静态的。让静态缓冲区常驻在 Metal 中，把复制量降到
每帧 3.5–5 MB：多人模式 51.8 → 60 fps，Zombies 43.1 → 58.2。同样的改动在战役中毫无作用，
因为那里的节奏由调度线程决定。一项提速只对瓶颈被它触及的模式有帮助。

**F13 · 一条指令内部的错误起点，让战斗中的帧率损失一半。** 在从全新 Steam 副本进行的最初几次转换中，只要玩家开火，Zombies 就会掉到 25 fps。热点函数在解释器中运行：
编目把下一个函数的起点放进了某个根的第一条指令之内，因此它的有界扫描
解码了零个字节，这个根就被悄无声息地丢弃了。像逐个提升的
提升器本来就做的那样，不加边界地扫描这类根，就把它们放回了已翻译的代码中。

</details>

<a name="method"></a>

<details>
<summary><b>方法</b>：先预测，再测量</summary>

**先预测，再测量。**

- 在读取结果之前先写下预测：到本测试版发布时约有 1,100 条带编号的预测。
- 每种配置至少运行三次。运行间的噪声为 30–64%，因此在 n = 3 时，低于约 40% 的差异无法看出。
- 一项改动必须证明它确实生效：日志中必须能看到它被触发。
- 从未到达关卡的运行是无效运行，而不是数据点。
- 屏幕胜过日志。当屏幕与某个探针相矛盾时，错的是探针。

**确定性录制与重放。** 由于每个客户机线程都是一个位于单一宿主线程上的协程，大部分
非确定性来源都已消除；重放是与录制核对过的，而不是想当然。三个边界捕获了所有外部输入：导入分发器、窗口消息队列的清空，以及
被消费的音频缓冲区。日志约 16 MB。它允许同一次运行执行两遍，并且只改变一个标志。

**出问题的恰恰是仪器。** 一路上有近 200 项发现被撤回。最大的一部分
（31%）是回答了另一个问题的仪器；其次（17%）是根本无法回答的仪器。因此
这里的每个判据都会说明其输入，并在缺少该输入时拒绝回答。

**对局规则的净室。** 多人模式和 Zombies 的对局规则来自一个每日补丁文件，而 Steam
已不再提供它。[runtime/match_rules/](runtime/match_rules/) 中的替代品由一个从未见过
原始脚本的团队编写：一个团队根据游戏写出行为规格说明，另一个团队仅凭
该规格说明编写代码，两者只通过书面的问答交流，并附日期保存。

**谁做什么。** AI 智能体提供吞吐量：编写垫片、对每次运行中的数百万次调用做二分排查、阅读数万
行代码。人类提供目标、根据屏幕上的真实内容做出纠正，并拒绝讨好的结论。这是一款游戏，数月的工作，以及大量的人工干预。


</details>

<a name="install"></a>

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/zh/title-install-light.svg">
  <img src="docs/assets/art/zh/title-install-dark.svg" alt="安装" height="76">
</picture>

**你需要**

- 一台有 **20 GB 可用空间** 的 Apple silicon Mac（转换峰值约 10 GB，保留约 4 GB）。
- Mac 版 Steam，已登录到拥有该游戏的账户。
- 去掉 Valve 包装器的三个游戏可执行文件（见下文的[你的游戏文件](#your-game-files)）。

**macOS 26 或更高版本：无需终端**

1. 从[发布页面](https://github.com/adrbn/bo2-mac/releases)下载 `Black Ops II.app` 并打开它。
2. 首次运行时，macOS 会提示安装 Apple 免费的命令行工具：点击**安装**，然后在应用中点击**重试**。
3. 指向你的游戏文件夹。在 M1 上转换约需 **1 小时 45 分**。

- 先转换战役，约 45 分钟，转换完即可游玩。
- Zombies 和多人模式会在你首次选择它们时转换，或在后台转换。
- 可用空间低于 8 GB 时，转换会干净地停止，之后在中断处继续。
- 应用自带翻译工具（由 [scripts/make_toolchain.sh](scripts/make_toolchain.sh) 构建），不含任何游戏文件。

**更新**

- 应用每天查找一次新版本并提示安装。
- **安装，保留此版本** 会把当前应用保留在新版本旁边，方便回退。
- 更新只重做发生变化的部分：修复运行时后，在 M1 上约需 3 分钟。

**macOS 14 或 15：从终端安装**，使用 Homebrew，然后像上面一样打开 `Black Ops II.app`：

```bash
git clone https://github.com/adrbn/bo2-mac.git && cd bo2-mac
brew install llvm@17 cmake ninja libvpx unicorn
pip3 install capstone
scripts/make_app.sh --from-source
```

要更新，或转换中途停止时：在同一文件夹中运行 `git pull && scripts/make_app.sh --from-source`。已转换的部分会被保留。
如果仍然失败，请附上它所指出的日志提交一个 issue。

<a name="your-game-files"></a>
**你的游戏文件**

- 只接受确切的 Steam 版本，通过 SHA-256 校验。
- Steam 可能会更新游戏，但本移植所转换的版本仍可下载。如果你的游戏文件夹里是更新的版本，应用会提示，它的
  **Download from Steam** 按钮会在终端中运行 `bash ~/.bo2-native/app-local/scripts/get_steam_build.sh`。它用你的 Steam 账号把该版本的三个 exe
  放到 `~/.bo2-native/steam/download/`。需要时它会用 Homebrew 安装 `steamcmd`（Valve），首次登录会要求输入密码和
  Steam Guard 验证码。然后按下文去掉这三个文件的封装。
- Steam 的可执行文件由 Valve 的 SteamStub 包装器加密，**本仓库不提供任何移除它的方法**。请用你所购买的副本，
  借助你自行选择的另一个工具，自己制作三个已解密的镜像。
- 把它们放在 `~/.bo2-native/steam/` 中，命名为 `t6sp.exe.unpacked.exe`、`t6mp.exe.unpacked.exe` 和
  `t6zm.exe.unpacked.exe`。SHA-256 校验会立刻告诉你一个文件是否正确。
- 切勿分享这些文件。
- **DLC：** 启动器会询问 Steam 你的账户拥有哪些 DLC，与游戏在 Windows 上的做法一致。当你拥有某张 DLC 地图
  且其文件位于你的游戏文件夹中时，该地图即可游玩。

<a name="limits"></a>

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/zh/title-limits-light.svg">
  <img src="docs/assets/art/zh/title-limits-dark.svg" alt="局限" height="76">
</picture>

- **没有在线游玩。** 多人模式和 Zombies 针对你 Mac 上的应答器运行。通过局域网或 Tailscale 一起玩是实验性的（参见[一起玩](#play-together)）。League Play 被拒绝。
- **对局规则是我们自己的。** 在净室中编写（参见[方法](#method)）；行为在某些地方可能与原版
  不同。
- **发热。** 长时间游玩时 Mac 会非常烫（M1 上报告 111–116 °C）。请接通电源游玩：使用电池时，
  macOS 会严重限制游戏的性能。接通电源可以避免降速，但不能避免发热。
- **每张地图的首局游戏。** 着色器在首次使用时为 Metal 翻译，因此首次加载更长，第一分钟可能会卡顿。一切
  都会被缓存：下一次，加载很快，运行也很流畅。
- **分辨率。** 游戏以 1920×1080 渲染，显示在 1280×720 的窗口中或全屏（⌘F）。
- **手柄。** 支持有线或蓝牙连接的 Xbox 和 PlayStation 手柄，带振动。目前只测试过蓝牙连接的 DualSense。
- **其他 Mac。** 只测量过一台 M1。它在 M2 Pro 上也能转换并运行（首份外部报告），但我们不声称其他 Mac 上的任何数字。
- **Zombies。** Grief 和 Turned 尚未尝试。局域网合作和本地分屏是实验性的。
- **macOS 音频。** 当系统的 `coreaudiod` 状态不正常时，战役会卡在它的第一段视频上。请检查
  `afplay -t 1 /System/Library/Sounds/Tink.aiff` 是否耗时约 1 秒；重启 Mac 可以解决。

<a name="roadmap"></a>

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/zh/title-next-light.svg">
  <img src="docs/assets/art/zh/title-next-dark.svg" alt="下一步" height="76">
</picture>

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/zh/next-light.svg">
  <img src="docs/assets/art/zh/next-dark.svg" alt="现在：两台 Mac 联机。很快：无需等待着色器、120 Hz 下超过 60 帧、辅助瞄准。以后：Grief 和 Turned、跨平台服务器。" width="100%">
</picture>

1. **你的报告**：Mac 型号、帧率以及哪里出了问题，请提交 [issue](https://github.com/adrbn/bo2-mac/issues)。
   最重要的是两台 Mac 一起玩的情况。
2. **无需等待着色器**：在第一局之前构建着色器，让每张地图的首局游戏既不用等待，也不会卡顿。
3. **更短的转换**：对很少运行的代码减少优化。三种模式只共享其 4 % 的函数，因此只转换一次共享代码收益不大。
4. **更快，且不发热**：战役受限于调度线程，有 11 个机器人的多人模式受限于服务器线程。对最热点的函数进行原生重写
   （混响已经以原生方式运行），然后是面向 120 Hz 屏幕的高于 60 的帧率。
5. **手柄**：辅助瞄准、使用 PlayStation 手柄时显示 PlayStation 按键图标。
6. **一起玩**：Grief 和 Turned、更整洁的分屏布局（[#14](https://github.com/adrbn/bo2-mac/issues/14)），
   之后是在社区跨平台服务器上联网游戏（[#17](https://github.com/adrbn/bo2-mac/issues/17)）。
7. **以后**：MetalFX、画面呈现时的后期处理，从玩家自己的副本加载的替换纹理，以及在支持硬件光线追踪的 Mac
   （M3 及更新机型）上用光线追踪实现的阴影和环境光遮蔽，然后是把录像保存在 Mac 上的 Theater。

<details>
<summary><b>仓库</b>：各部分在哪里</summary>

| 路径 | 内容 |
|---|---|
| [runtime/win32/](runtime/win32/) | Win32 运行时：kernel32、调度器、Direct3D 11、声音、输入、本地服务应答器 |
| [runtime/gfx/](runtime/gfx/) | Metal 后端：画面呈现、着色器缓存、渲染目标 |
| [runtime/match_rules/](runtime/match_rules/) | 多人模式和 Zombies 的净室对局规则 |
| [tools/](tools/) | 提升驱动、编目、IR pass、反汇编与分析工具 |
| [tools/remill-patches/](tools/remill-patches/) | 叠加在 Remill v6.0.1 之上的补丁 |
| [scripts/](scripts/) | `make_app.sh`、Steam 安装器与转换器、启动器；[scripts/lua/](scripts/lua/)，用于一起玩的菜单条目 |
| [third_party/HLSLcc](third_party/HLSLcc) | DXBC 到 Metal 的着色器翻译 |
| [docs/](docs/) | 预发布状态、工具链 |

</details>

## 法律声明

针对用户拥有的副本，在用户拥有的硬件上使用。

- 不使用引擎源代码，也不使用任何泄露的代码。
- 输入的二进制文件和重编译的输出都不会分发。不包含任何游戏文件：玩家需要自己的
  Call of Duty: Black Ops II Steam 正版副本。转换器只接受确切的 Steam 版本（SHA-256），并且
  每次游戏启动时都会由玩家自己的 Steam 客户端检查所有权：当 Steam
  未登录或账户不拥有该游戏时，游戏拒绝运行。
- 版权保护按游戏编写的方式被执行；其中没有任何内容被修补掉。本仓库不提供任何方法
  移除 Valve 的 SteamStub 包装器。
- 游戏所期待的在线服务由一个根据游戏自身请求编写的本地应答器应答：不会联系任何
  Activision 服务器，没有在线游玩，并且游戏所有权仍由玩家的 Steam 检查。
  一起玩时，流量直接在玩家的 Mac 之间通过他们的网络或 Tailscale 传输，不涉及任何服务器。
  对局规则是在净室中编写的。
- 此处编写的代码以 GPL-3.0 许可（[LICENSE](LICENSE)）。
- Unicorn（GPL-2.0）绝不会在分发的二进制文件中与 GPL-3.0 代码结合。应用携带 Unicorn 未经修改的
  库，作为紧邻其他工具的单独文件；它在玩家自己的 Mac 上被链接进游戏二进制文件
  （[tools/boot.py](tools/boot.py)），而该二进制文件从不分发。每个发布版本都会公布其所携带的
  确切 Unicorn 版本的源代码（`unicorn-<version>-source.tar.gz`），这是 GPL-2.0 所要求的。每个
  所携带工具的许可证都在应用中，位于 `Contents/Resources/toolchain/licenses`。

这是一个非官方的粉丝项目。Call of Duty 和 Black Ops 是 Activision Publishing, Inc. 的商标。Steam 是
Valve Corporation 的商标。本项目与 Activision、Treyarch、
Microsoft 或 Valve 没有隶属关系，也未获得其认可或赞助。要游玩，请购买游戏。

## 相关项目

- **Switch 和 Windows 上的 Black Ops II**：AlvaroEPena 的 [bo2-360-nx](https://github.com/AlvaroEPena/bo2-360-nx)，通过静态重编译实现的 Xbox 360 版本。它的
  加入代码以及向游戏菜单添加条目的方式，为这里的 JOIN LAN GAME 指明了方向。
- **Apple Silicon 上的 Black Ops III**：mawlicious 的 [bo3mac](https://github.com/mawlicious/bo3mac)，受 bo2-mac 启发。这是一个独立项目，与本项目无关，此处未测试。

## Star History

<a href="https://www.star-history.com/#adrbn/bo2-mac&Date">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://api.star-history.com/svg?repos=adrbn/bo2-mac&type=Date&theme=dark" />
    <source media="(prefers-color-scheme: light)" srcset="https://api.star-history.com/svg?repos=adrbn/bo2-mac&type=Date" />
    <img alt="Star History Chart" src="https://api.star-history.com/svg?repos=adrbn/bo2-mac&type=Date" />
  </picture>
</a>
