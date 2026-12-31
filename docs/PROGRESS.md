# PROGRESS：项目进度与验证记录

## 2026-12-31 22:30 +08:00｜M0 计划与环境探查

**状态：M0 文档、环境基线与首提交已完成；不进入 M1，等待爸爸确认产品决策。**

### 1. 总控与仓库

- 开工时根目录没有 `AGENTS.md`，只有已初始化的空 `.git`。已从上一轮会话原文恢复“项目总控：推箱子（Sokoban）产品级实现”，还原 Markdown 转义并保留原措辞，只把原 `<填写>` 更新为已确认的 Godot 控制台绝对路径。
- `git init` 不需要执行：`git status --short --branch` 开工即显示 `## No commits yet on master`；`git remote -v` 为空。
- 全局 Git 无 `user.name`、`user.email`；系统配置启用 `credential.helper=manager`、自动换行与 LFS 默认项，用户配置只有 `safe.directory=*`。Git Credential Manager 列出已登录 GitHub 账号 `Gaoza1`。
- 为完成本地首提交，仅在本仓库设置 `user.name=Gaoza1`、`user.email=356072783+Gaoza1@users.noreply.github.com`（该 noreply 地址由已认证 GitHub API 返回的账号 ID 与登录名组成）。
- 首提交信息固定为 `chore: init repo with spec, design and task plan`；对象只含 `.gitignore`、`AGENTS.md`、`docs/SPEC.md`、`docs/DESIGN.md`、`docs/TASKS.md`、`docs/PROGRESS.md`，无游戏源码、截图或缓存。自引用不写提交哈希，以 `git log -1` 为准。

### 2. 系统与工具

| 检查 | 实际结果 |
| --- | --- |
| 当前工作目录 | `C:\Users\lenovo\Documents\ChatGPT\推箱子` |
| PowerShell | 7.6.9，Core |
| 系统 | Microsoft Windows 11 家庭版 中文版，10.0.26300，64 位 |
| 用户 | `laptop-8mntp19o\lenovo` |
| CPU／内存 | 13th Gen Intel Core i9-13900HX，24 核 32 逻辑处理器；物理内存 16,978,403,328 字节 |
| C 盘空间 | 已用 355,177,615,360 字节，可用 74,423,967,744 字节 |
| Git | `git version 2.56.0.windows.4`，来自 Codex 运行时内置 Git |
| 其他运行时 | Python 3.14.10、Node v26.13.0、Windows `curl.exe`、`tar.exe` 可用；`magick`、`ffmpeg`、`7z` 不在 PATH |

### 3. Godot 4.6 与命令能力

- `godot --version`、`godot4 --version` 都不是可识别命令。按 `AGENTS.md` 的控制台路径执行 `--version`，输出 `4.6.stable.official.89cea1439`，退出码 0；图形入口的版本信息同为 4.6 stable official。
- 安装目录 `C:\Tools\Godot\4.6-stable` 只有这一个 4.6 stable 标准版；扫描 C 盘常用安装位置未发现第二套 Godot 可执行文件。标准版不含 Mono／C#，`%APPDATA%\Godot\export_templates` 存在但为空。
- 官方 `SHA512-SUMS.txt` 中 `Godot_v4.6-stable_win64.exe.zip` 的 SHA-512 为 `3b2f0b4b3c490cb1a78db8fd2afc924412edab996b436c08e38957388976e9dfaf203cb50a8916036bc810f68da3dd6b9f16561e6549062ef225b4a97877081b`。

临时探针位于 `C:\Users\lenovo\AppData\Local\Temp\sokoban_m0_probe_20261231`，不属于产品仓库。

| 能力 | 实际命令核心 | 实际结果 |
| --- | --- | --- |
| Godot 导入 | `& $godot --headless --path $probe --import` | 退出码 0；扫描、注册、导入 SVG，`.godot/imported/probe_icon.svg-…ctex` 与 `.mdx` 生成 |
| headless 启动主场景 | `& $godot --headless --path $probe --quit-after 3` | 退出码 0；`HEADLESS_OR_WINDOW_BOOT_OK name=Sokoban M0 Probe display=headless renderer=gl_compatibility` |
| headless 独立 GDScript 测试 | `& $godot --headless --path $probe --script res://tests/probe_test.gd` | 退出码 0；`HEADLESS_TEST_OK version=4.6-stable (official) major=4 minor=6 patch=0 status=stable display=headless audio=Dummy` |
| 真实窗口渲染与截图 | `& $godot --path $probe --windowed --resolution 640x360 --position 80,80 -- "--capture=<绝对路径>"` | 退出码 0；`OpenGL API 3.3.0 NVIDIA 621.47 - Compatibility - Using Device: NVIDIA - GeForce RTX 4060 Laptop GPU`；`display=Windows renderer=gl_compatibility` |

截图由探针场景在 `RenderingServer.frame_post_draw` 后读取 `get_viewport().get_texture().get_image()` 并 `save_png()`：

- 路径：`C:\Users\lenovo\AppData\Local\Temp\sokoban_m0_probe_20261231\m0_window_capture.png`
- 结果：`CAPTURE_RESULT … width=640 height=360 empty=false save_error=0`
- 文件：7,930 字节，SHA-256 `ABF033A5B1BE45D63067719A425EC10A8A2602F1D31B56FAC4FE80E8DE811DE3`
- 目视：深蓝背景、青绿／琥珀交替色块、珊瑚圆与英文标题均真实可见，不是空白图或占位日志。探针只是环境能力证据，不是产品截图，不进提交。

### 4. 网络、测试框架与可用资源

| 检查 | 实际结果与结论 |
| --- | --- |
| GitHub 网络 | `git ls-remote https://github.com/godotengine/godot.git refs/tags/4.6-stable` 返回 `89cea143987d564363e15d207438530651d943ac`，退出码 0；GitHub API 返回 HTTP 200。可访问。 |
| GitHub 推送凭据 | `gh` 未安装，也没有 `GH_TOKEN`／`GITHUB_TOKEN`；但 GCM 可提供 40 字符凭据，认证 API 返回 `login=Gaoza1`，OAuth scopes 为 `gist, read:org, repo, workflow`；可见的 7 个自有仓库均有 push 权限。网络与凭据具备，尚无 remote，未实际执行外部 push，建仓和推送必须先得到爸爸确认。 |
| 测试框架下载 | `https://github.com/bitwes/Gut/archive/refs/tags/v9.6.1.zip` 下载成功到临时目录，1,116,962 字节，SHA-256 `3901C72603B7573D7772CAD2462F50A0F50BA8748E38F8727599344CE3AADFEF`，归档含 `addons/gut/gut_cmdln.gd` 与 `plugin.cfg`。GitHub API 显示 GUT 最新 v9.6.1、gdUnit4 最新 v6.2.3。未安装到 Godot 或仓库。 |
| 测试框架现状 | 仓库、Godot 安装目录、Godot 用户数据目录均未发现 GUT／gdUnit。决定采用无插件自建 GDScript 运行器，headless 能力已验证。 |
| CC0 素材下载 | Kenney `https://kenney.nl/assets/sokoban` HTTP 200，页面标明 Sokoban、CC0 License、100 assets；实际下载到临时目录 `kenney_sokoban.zip`，1,606,642 字节，SHA-256 `D8CC8AF649A5E21D87A9F30A8A616FE2C0E94E68C80CDFE0DF8CA72EC0F208AC`，归档含 `License.txt`、211 个 PNG 文件条目。未导入仓库。 |
| 已有项目素材 | 开工仓库无任何美术、音频、字体、关卡或第三方插件可复用；临时探针与下载包只是能力检查，不是现有产品资源。默认路线为自绘／程序生成，Kenney 为待爸爸选择的备选。 |

### 5. 当前风险

| 风险 | 等级 | 事实与应对 |
| --- | --- | --- |
| 产品方向未拍板 | 高（当前阻断 M1） | 五项见 `DESIGN.md` 第 12 节；推荐自绘矢量、零外部素材、自创 30 关、Windows、中英双语、`Gaoza1/sokoban-godot`。确认后才写代码与建远程。 |
| 一周范围大 | 高 | 规则、流程、存档、求解器、30 关、完整编辑器、音画、双语文档都要交付。用 48h 计划 + 8h 缓冲、可复用游戏场景、程序素材与自动化关卡审计控制；超时不得削减核心验收或伪造证据。 |
| 精确最优求解性能 | 中 | A* 状态空间可能膨胀，GDScript 性能未知；采用保守死锁、可采纳下界、交互超时与离线更高预算，M4 第一项先用基准夹具测速再调参，超时不算无解。 |
| 中文字体与干净 Windows 回退 | 中 | 当前真实截图只验英文；基线依赖 Godot 内置字体与 Windows 系统 CJK 回退，不复制系统字体。M3 必须做中英文截图，若回退不稳定再提出许可边界决策。 |
| 无导出模板 | 中 | `%APPDATA%\Godot\export_templates` 为空；网络与磁盘容量足够，M6 安装官方匹配模板后实际导出并启动。源仓库运行不依赖模板。 |
| 真截图依赖窗口会话 | 低 | headless 的 Dummy 音频不能证明真实像素；窗口探针已成功。产品截图固定用窗口模式，headless 只做状态／场景冒烟，失败保留日志。 |
| 真实推送与公开状态未验 | 低 | API 认证和作用域正常，但没有远程仓库，push 属外部状态变更。等爸爸同意后先建公开仓库、添加 `origin`、推首提交，再用未登录 `git ls-remote` 校验。 |
| 无实体手柄 | 低 | 本机未做硬件探测。M1／M3 至少自动断言 InputMap 事件，M6 有实体设备时再做人工验收并如实记录范围。 |

### 6. 下一步

爸爸确认五项产品决策并明确说“确认，开始 M1”后，才从 `docs/TASKS.md` 的 M1 第一项开始写 `project.godot` 与核心模型；当前停在文档基线。

## 2027-01-01 00:30 +08:00｜M1 煤气灯案卷垂直切片

**状态：M1 完成并已推送公开 `main`。下一步只等爸爸审阅 `docs/art/style_frame.png` 并说“确认，开始 M2”，不提前进入 M2。**

### 1. 最终决策、远程与提交

- 最终授权已写入 `DESIGN.md` 第 12 节：维多利亚英伦都市、童话幻想、蒸汽／液态银工业、侦探悬疑；无任何人物立绘、NPC、头像、拟人角色或角色剧情。视觉唯一依据为 `docs/ART_DIRECTION.md`，旧“深海信号”扁平配色全部作废并由契约测试防止回流。
- `git branch -M main`；通过 GCM 凭据创建公开 `Gaoza1/sokoban-godot`，`origin=https://github.com/Gaoza1/sokoban-godot.git`；M0 先推送，M1 后继续推送。最终提交以 `git log --oneline` 和远程 `refs/heads/main` 为准。
- `13474e1 docs: adopt Victorian case-file art direction`：建立唯一美术规范，替换 SPEC 视觉验收，重排 M3／M4 预算，计划由 48h 上调至 54h，保留 8h 缓冲，总计 62h。
- `3280009 feat: build gaslamp ledger M1 vertical slice`：新增 137 个文件、5,881 行文本差异，含规则、测试、字体、SVG、Shader、生成 WAV、游戏场景、HUD、案卷、结案层、实时样张、README、CREDITS、LICENSE 与证据图。
- 本 M1 共拆为 3 个提交：方向文档、实现与资源、本证据文档。没有把 `.godot/`、`artifacts/`、用户偏好、日志或构建产物纳入提交。

### 2. 实际交付

- **工程**：`project.godot` 主场景 `res://scenes/app/main.tscn`、GL Compatibility、1280×720、`canvas_items`／`expand`、自定义用户目录 `Sokoban`；输入动作和物理键存于 `[input]`，`GameplayController` 只按动作名处理。
- **规则**：`scripts/core/` 中 `LevelDefinition`、`BoardState`、`MoveOutcome`、`RuleEngine`、`GameSession` 均为 `RefCounted`，不引用场景节点、输入或渲染。JSON schema v1 与稳定 `ERR_*`；四向移动、单箱推动、阻挡、目标、胜利、步数／推动数、64 步以上撤销、空栈 no-op、重开、胜利锁全部实际测试。
- **教学关**：`data/levels/builtin_001.json`，10×8，玩家 1、机关箱 2、银镜目标 2，其中 `*` 初始已归位。InputMap 固定解 `S S A W D S ArrowDown`，7 步、3 推；规则内核用 64 次左右交替移动验证 64 层恢复。
- **本地化**：`locale/translations.csv` 两列 `zh_CN`／`en`；所有 UI／展示脚本引用的 key 在两种语言都有非空消息；自动测试扫描可见 `.text = "..."` 字面量与旧视觉令牌。首次按系统语言；点击 HUD 铭牌即时切换并写 `%APPDATA%\Sokoban\preferences.cfg`；`--locale=` 是不落盘的运行覆盖。
- **字体**：Cinzel 125,468 字节与 Noto Serif SC 25,125,512 字节随仓库，两份 OFL 1.1 原文在 `assets/fonts/licenses/`；无 Windows 系统字体或外部字体 CDN 依赖。
- **美术**：17 个自绘 SVG，包含 9-slice 羊皮纸、黄铜按钮四态、怀表、齿轮、银镜、放大镜、蜡封、鹅卵石、砖墙、液态银目标、未归位箱、已归位箱、无五官提灯棋子与暗纹背景。
- **Shader**：`parchment_grain` 纸纤维与旧边、`liquid_silver` 低速流动高光、`gaslamp_glow` 暖光呼吸、`rain_veil` 雨丝，全部 `shader_type canvas_item`，真实窗口 gl_compatibility 运行成功。
- **音频**：`tools/generate_audio.py` 仅用 Python 标准库确定性合成 6 个 SFX 和 16 秒循环雨夜八分音符华尔兹／音乐盒／低音弦乐／雨声；7 个 WAV 均实际入仓库，`AudioDirector` 建 Music／SFX 总线并加载循环点。
- **交互表现**：HUD 怀表步数、齿轮推动、银镜归位；案卷现场札记、三条探长提示、暗色控制坞上两个黄铜按钮；结案层含放大镜、羊皮纸报告、本次步数 7／推动 3、火漆“结案 / CASE CLOSED”与唯一重玩按钮。移动 0.09s、推动 0.11s、撤销同步 0.08s；Tween 重定向而非锁输入。
- **证据工具**：`--smoke`、`--smoke-locale-toggle`、`--capture=<dir>`、`--style-frame=<png>` 均由 `tools/capture_screenshots.gd` 驱动；截图只来自真实窗口根视口，不用生成图或离线拼图替代。

### 3. 最终验证命令与实际输出

以下均在仓库根、Godot `4.6.stable.official.89cea1439`、PowerShell 7.6.9 下实际执行；原始日志保存在本地被忽略的 `artifacts/m1/final/`。

#### 3.1 导入

```powershell
$godot = 'C:\Tools\Godot\4.6-stable\Godot_v4.6-stable_win64_console.exe'
& $godot --headless --path . --import
```

```text
Godot Engine v4.6.stable.official.89cea1439 - https://godotengine.org

[   0% ] first_scan_filesystem | Started 项目初始化 (5 steps)
[   0% ] first_scan_filesystem | 正在扫描文件结构……
[  16% ] first_scan_filesystem | 正在加载全局类名……
[  33% ] first_scan_filesystem | 正在校验 GDExtension……
[  50% ] first_scan_filesystem | 正在创建自动加载脚本……
[  66% ] first_scan_filesystem | 正在初始化插件……
[  83% ] first_scan_filesystem | 正在启动文件扫描……
[ DONE ] first_scan_filesystem

[   0% ] loading_editor_layout | Started 正在加载编辑器 (5 steps)
[   0% ] loading_editor_layout | 正在加载编辑器布局……
[  16% ] loading_editor_layout | 正在加载停靠面板……
[ DONE ] loading_editor_layout
```

退出码 `0`；对完整日志搜索 `ERROR|SCRIPT ERROR|Parse Error|WARNING` 命中 `0`。已导入 25 个初始资源，后续新增 `victory_overlay.tscn` 后再次导入仍退出 0、0 告警。

#### 3.2 自建 headless 测试完整输出

```powershell
& $godot --headless --path . --script res://tests/run_tests.gd
```

```text
Godot Engine v4.6.stable.official.89cea1439 - https://godotengine.org

GODOT_HEADLESS_TEST_RUNNER engine=4.6-stable (official)
[SUITE] LevelDefinition
[PASS] LevelDefinition :: loads bundled teaching level JSON
[PASS] LevelDefinition :: rejects a valid-shaped level when counts are right
[PASS] LevelDefinition :: rejects unsupported schema version
[PASS] LevelDefinition :: rejects dimensions outside 4..20
[PASS] LevelDefinition :: rejects row count and row width mismatches
[PASS] LevelDefinition :: rejects unknown cell glyphs
[PASS] LevelDefinition :: requires exactly one player
[PASS] LevelDefinition :: requires at least one box and equal boxes/goals
[PASS] LevelDefinition :: rejects a level already solved at start
[PASS] LevelDefinition :: rejects malformed JSON explicitly
[SUITE] RuleEngine
[PASS] RuleEngine :: walking into a wall does not change state or counters
[PASS] RuleEngine :: void and grid boundary block movement
[PASS] RuleEngine :: successful walk increments only steps
[PASS] RuleEngine :: single box can be pushed onto a goal and wins
[PASS] RuleEngine :: box cannot be pushed into a wall
[PASS] RuleEngine :: two adjacent boxes cannot be pushed together
[PASS] RuleEngine :: non-cardinal direction is rejected without mutation
[SUITE] GameSession
[PASS] GameSession :: empty undo is a safe no-op
[PASS] GameSession :: undo restores a push including player, box and both counters
[PASS] GameSession :: 64 consecutive undos restore every intermediate state
[PASS] GameSession :: a new move after undo discards the abandoned branch
[PASS] GameSession :: restart resets board, counters and history even after winning
[SUITE] ProjectContract
[PASS] ProjectContract :: palette constants match the approved art direction
[PASS] ProjectContract :: OFL fonts and license originals are bundled
[PASS] ProjectContract :: generated WAV assets load with expected durations
[PASS] ProjectContract :: self-drawn SVG and all four CanvasItem shaders exist
[PASS] ProjectContract :: global brass theme registers four button states and bundled fonts
[PASS] ProjectContract :: InputMap is stored in project settings with arrows plus WASD
[PASS] ProjectContract :: all referenced interface keys exist in both translations
[PASS] ProjectContract :: interface scripts contain no hard-coded visible Label text
[PASS] ProjectContract :: obsolete deep-sea flat palette is absent from product scripts
[SUMMARY] tests_passed=31 tests_failed=0 assertions_passed=816 assertions_failed=0
```

退出码 `0`。测试框架不是空壳：加入临时占位 key 的错误运行时实际输出过 `tests_passed=30 tests_failed=1 assertions_passed=818 assertions_failed=2` 且进程退出码 `1`；修正源码后才得到上列 31／0／816／0。没有放宽断言、删除测试或用 `|| true` 掩盖失败。

#### 3.3 音频生成可复现性

```powershell
python tools/generate_audio.py --verify
```

```text
VERIFY_OK move.wav duration=0.105s loop=false sha256=04fe208aeff68087e0e61867b4e127a03650dd5192167e48c066b73729f51b05
VERIFY_OK push.wav duration=0.190s loop=false sha256=e2143d1ca2058ba960fa89181dc2438690e88ccdac0a9565dce342f6603c9108
VERIFY_OK goal.wav duration=0.460s loop=false sha256=27396950f0aa6a6738fce2e215ed8276c337371a26c3220d4f7501021cf0f190
VERIFY_OK win.wav duration=1.520s loop=false sha256=97db383221d1f31ef8839b72532ac8046dac247c794fda7d52d6eac2e930b420
VERIFY_OK ui.wav duration=0.085s loop=false sha256=cc5bee9d432329e22c0abe596631ba2918832cbb5a66866a97bd4eab1f2dce5b
VERIFY_OK error.wav duration=0.220s loop=false sha256=4fca4a9f00825eecf9e5255172ca854ffdddfc467ec33257c713b34b5dc2857e
VERIFY_OK bgm_rain_waltz.wav duration=16.000s loop=true sha256=89cb3ff48144fb64112b5e5df6bcd839f8b279579d8327d46be7bf7919646a69
```

退出码 `0`，7／7 `VERIFY_OK`。验证是内存重算 PCM 后逐样本对比，不是只检查文件名。

#### 3.4 Headless 场景与真实物理键冒烟

```powershell
& $godot --headless --path . -- --smoke --locale=zh_CN
```

```text
Godot Engine v4.6.stable.official.89cea1439 - https://godotengine.org

GAMEPLAY_READY locale=zh_CN level=builtin_001 steps=0 pushes=0 goals=1/2
MAIN_READY locale=zh_CN viewport=1280x1280 args=["--smoke", "--locale=zh_CN"]
VICTORY_PANEL_SHOWN steps=7 pushes=3
SMOKE_OK scene=main locale=zh_CN steps=7 pushes=3 goals=2/2 victory_panel=true audio_streams=true animation_running=false
```

退出码 `0`，无 ObjectDB／资源泄漏告警。headless 的虚拟方形视口为 1280×1280；真实窗口仍是 1280×720。驱动实际解析 `InputEventKey`：`S` 后立即逻辑 1 步 1 推且 Tween 正在运行，`Z` 打断并还原到 0；`S S A W D` 达 5／2／1；`R` 清零并清历史；`S S A W D S ArrowDown` 达 7／3／2 并弹结案。

#### 3.5 语言按钮即时切换与跨进程持久化

```powershell
& $godot --headless --path . -- --smoke --smoke-locale-toggle
# 新进程，不带 locale 覆盖或切换参数
& $godot --headless --path . -- --smoke
```

```text
GAMEPLAY_READY locale=zh_CN level=builtin_001 steps=0 pushes=0 goals=1/2
LOCALE_TOGGLE_PERSIST before=zh_CN after=en persisted=true path=C:/Users/lenovo/AppData/Roaming/Sokoban/preferences.cfg
SMOKE_OK scene=main locale=en steps=7 pushes=3 goals=2/2 victory_panel=true audio_streams=true animation_running=false

GAMEPLAY_READY locale=en level=builtin_001 steps=0 pushes=0 goals=1/2
MAIN_READY locale=en viewport=1280x1280 args=["--smoke"]
SMOKE_OK scene=main locale=en steps=7 pushes=3 goals=2/2 victory_panel=true audio_streams=true animation_running=false
```

两个进程退出码均 `0`。首次无手动偏好时系统语言为 `zh_CN`，按真实 HUD 按钮信号切到 `en`，写出 `[locale] selected="en"`；新进程启动即恢复 `en`。测试后已把本机测试偏好移到被忽略的 `artifacts/m1/preferences_test_artifact.cfg`，恢复“无手动偏好、首次跟系统”的初始状态。

#### 3.6 真实窗口截图套件

```powershell
& $godot --path . --windowed --resolution 1280x720 --position 40,40 -- --capture=artifacts/m1/screens --locale=zh_CN
```

```text
Godot Engine v4.6.stable.official.89cea1439 - https://godotengine.org
OpenGL API 3.3.0 NVIDIA 621.47 - Compatibility - Using Device: NVIDIA - GeForce RTX 4060 Laptop GPU

GAMEPLAY_READY locale=zh_CN level=builtin_001 steps=0 pushes=0 goals=1/2
MAIN_READY locale=zh_CN viewport=1280x720 args=["--capture=artifacts/m1/screens", "--locale=zh_CN"]
CAPTURE_OK file=01_initial_zh.png size=1280x720 bytes=502117 sha256=99a14edd423a191b79ad2ba9456479f89be454c8436ef59e8d0ba716d52ae990 save_error=0
CAPTURE_OK file=02_initial_en.png size=1280x720 bytes=519996 sha256=8e164ec12960cdc3ab366dffeb43ece0b7e8ebee02a32eef5b90893f3b45056d save_error=0
CAPTURE_OK file=03_progress_zh.png size=1280x720 bytes=503304 sha256=faf597dbd07a1ac99e6c5716a0e8026023f34dd641f0f3f96f7a6d73588cee4e save_error=0
VICTORY_PANEL_SHOWN steps=7 pushes=3
CAPTURE_OK file=04_victory_zh.png size=1280x720 bytes=553894 sha256=63ce732731101c7b6979f774917de9ce58c973399511938e0648010bb3236549 save_error=0
CAPTURE_OK file=05_victory_en.png size=1280x720 bytes=566105 sha256=5a650dea7323849c49fa3d56dfeaa42f5c3e38b4be8dfd242ce49944e7e6bb50 save_error=0
CAPTURE_SUITE_OK dir=C:/Users/lenovo/Documents/ChatGPT/推箱子/artifacts/m1/screens captures=5 manifest=C:/Users/lenovo/Documents/ChatGPT/推箱子/artifacts/m1/screens/manifest.json
```

退出码 `0`；五张全部 `size=1280x720`、`save_error=0`、字节为非空图片。`manifest.json` 1156 字节，SHA-256 `53c409441bd39c189cb0400585c78f9e1290d10c10bae3a8de3c3aeb92b218c3`。液态银、煤气灯与雨丝带 `TIME` 动效，不同运行周期像素哈希可变化，清单与截图来自同一次最终运行。

#### 3.7 真实窗口最终样张

```powershell
& $godot --path . --windowed --resolution 1280x720 --position 40,40 -- --style-frame=docs/art/style_frame.png --locale=zh_CN
```

```text
Godot Engine v4.6.stable.official.89cea1439 - https://godotengine.org
OpenGL API 3.3.0 NVIDIA 621.47 - Compatibility - Using Device: NVIDIA - GeForce RTX 4060 Laptop GPU

MAIN_READY locale=zh_CN viewport=1280x720 args=["--style-frame=docs/art/style_frame.png", "--locale=zh_CN"]
STYLE_FRAME_CAPTURED path=C:/Users/lenovo/Documents/ChatGPT/推箱子/docs/art/style_frame.png width=1280 height=720 bytes=619323 sha256=e1f9a1fe2c59d5104d2d7f9182406ca7bfe49c9864c4d07f4c02f96bc8c134f5 empty=false save_error=0
```

退出码 `0`；最终提交的 `docs/art/style_frame.png` 为 619,323 字节，SHA-256 `e1f9a1fe2c59d5104d2d7f9182406ca7bfe49c9864c4d07f4c02f96bc8c134f5`。英文样张本地路径 `artifacts/m1/screens/style_frame_en.png`，1280×720、635,506 字节，也已目检。

### 4. 实际目检与修正

每张图均用本地图片查看器实际打开，不是凭日志推断：

- 初稿发现棋盘地形被 z_index 更高的黄铜框遮住 → BoardView 提到 z=2，复拍后暗紫鹅卵石、砖墙、银纹章、黄铜箱、提灯全部正确显示。
- 初稿 HUD 左上标题／副标题／案卷号纵向重叠，且多一个无标签银镜图标 → 调整标题 3 行基线与右移语言按钮，删除冗余图标；复拍中英文三行清晰不压底线。
- 初稿样张色板说明使用过长双语串相互挤压、英文按钮字压铆钉、结算统计与英文长标题／蜡封相撞 → 说明改为短本地化名，按钮加宽并降英文字号，暗色控制坞独立，报告改为标题／统计上下两行；最终中英文均无缺字、裁切或重叠。
- 初稿羊皮纸面积偏高 → 札记页缩到 508×360，黄铜按钮移到暗紫控制坞；样张按钮区改暗紫丝绒托盘、字体纸页缩为 380×150，保留右侧案卷棋盘。最终 `style_frame.png` 按“最近批准色板锚点”的验证性像素统计约为：暗紫／钢灰 64.3%，羊皮纸 25.1%，金铜 8.9%，液态银 0.7%，蜡封 1.0%；其余为雨雾／抗锯齿混合。六张最终界面截图的主色均只来自令牌。
- 中文标题使用 Cinzel 回退区会缺字，因此标题动态按 locale 选择 Noto Serif SC；英文标题用 Cinzel，英文正文仍由 Noto Serif SC 承担，截图中英文、中文、数字 `0 1 2 3 5 7 1891 0123456789` 全部正常。
- 按钮四态：normal 拉丝黄铜稳定；hover 上沿更亮并带柔光；pressed 下移、阴影收紧且更暗；disabled 低饱和钢灰无光；焦点为环状鎏金光圈，结案重玩按钮截图中可见。
- 将最终棋盘 `board_grayscale_check.png` 实际打开，640×512 去色后仍可凭形状／明暗区分：厚内陷墙、圆环银纹章、带斜撑方箱、带光环和完成徽记的已归位箱、圆顶提灯棋子。装饰未遮盖格子。

### 5. 阶段风险与边界

- `docs/art/style_frame.png` 是 M1 视觉闸门，当前只是技术自检通过，**仍需爸爸确认**；未确认前不进入 M4 大型街景装饰铺开。
- 初始游戏画面的粗略最近锚点统计暗紫／钢灰约 67.6%，略高于 65% 目标上限约 2.6 个百分点；羊皮纸 23.1%、金铜 8.7%、液态银 0.6% 均在目标附近。原因是棋盘、外框与 HUD 天然深色。是否进一步提亮或增加铜饰由爸爸看真实样张决定，不以粗略统计替代审美验收。
- M1 按最终指令只做 1 个教学关；30 关、精确求解器、记录通关进度的正式 JSON、选关、主菜单、暂停、设置页、编辑器、Windows 导出均未越界实现，留给 M2 至 M6。
- WAV 已自动验证可加载、时长、采样率、声道、循环与逐样本可复现；真实窗口冒烟加载全部流，未发生缺失资源。听感属于主观验收，爸爸可在正常音量下边玩边判断。
- 手写日志、截图与首轮灰度检查在 `artifacts/`，被 Git 忽略；公开仓库内的可审样张是 `docs/art/style_frame.png`。

### 6. 下一步

请爸爸先打开并审阅 `docs/art/style_frame.png`。确认视觉样张并明确说“确认，开始 M2”后，再实现启动画面、主菜单、选关、暂停、正式进度存档与下一关流程；M1 在此停止。
