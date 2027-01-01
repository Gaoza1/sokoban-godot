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

## 2027-01-01 03:58 +08:00｜M2 完整流程与持久化

**状态：M2 完成，等待爸爸说“确认，开始 M3”。正式 30 关、求解器、编辑器、设置页与导出均未提前实现。**

### 1. 交付与提交

- 实现提交：`6a36f8e feat: add full game flow and persistent progress`。代码、阶段夹具、主题 token、测试与工具共 48 个文件变更；后续文档与证据另作提交。
- 新增 `SaveSchema`／`SaveService`／`LevelCatalog`／`AppContext`：schema v1 与候选校验、可注入根目录、顺序解锁、更小最佳、重置保留设置与自定义、`.tmp → .bak → 正式` 原子写、半写临时文件忽略、损坏原件归档与 `.bak` 恢复、未来版本只读、规范化扩容、M1 语言偏好一次迁移。
- `AppContext` 是运行时组合根：先载入目录与存档，再由 `LocalizationService` 读取 `save.json.settings.language`；整个应用只有一份持久 `AudioDirector`。M1 `preferences.cfg` 已不再由本地化服务直接读写。
- 按审图意见新增 `NotebookSheet`：羊皮纸页、书脊阴影、左／中央装订环、纸纤维 shader；新启动、主菜单、选关、暂停、结算均以纸页为主，深紫退回桌面外层，金线更细，无外发光。
- 启动页、主菜单、选关卡片、游戏 HUD、札记、暂停遮罩、结案报告全部落地；设置与编辑器明确禁用并标 M3／M5，没有死按钮。语言按钮保留在游戏札记底部，并改为写 `save.json`。
- M2 目录明确为 `fixture: true` 的三关：`builtin_001`、`builtin_002`、`builtin_003`。SPEC 中 `FLOW-04`、正式 30 关相关项保持未闭合；`SAVE-04/07` 等只有部分证据的项标为部分取证。
- 留白规则写入 Theme 与 ART_DIRECTION：spacing `4/8/16/24/32`、按钮 content margin `32/14`、羊皮纸面板 `42/36`、紧凑 HUD 边框内至少 12 px；按钮宽度改由文本与 padding 自动测量，英文选关卡片增高到 174 px。
- 文档、CREDITS 与 README 同步；M2 四张入库证据在 `docs/evidence/m2/`，`docs/art/style_frame.png` 已按新 HUD／按钮／报告留白重拍并更新。

### 2. 存档、迁移与恢复实测

所有自动测试存档只写 `%TEMP%\sokoban_m2_tests\...`，运行后清理。正常 `--smoke`／截图使用 `%TEMP%\sokoban_cli_runtime_<pid>` 并在退出时清理；真实 `%APPDATA%\Sokoban` 检查结果：`save.json` 不存在、测试未触碰真实存档。测试注入根时逐项确认：

- 新档写出 v1 默认 JSON；修改 language、三路音量、fullscreen 后用全新 `SaveService` 读取，全部值一致；旧正式文件轮转到 `.bak`，`.tmp` 不残留。
- 首次 `builtin_001=10` 成新纪录；`12` 与再次 `10` 不改最佳；`8` 才覆盖。`completed` 无重复，`best_steps` 键集与之一致。
- 初始只开 1；跳关 2 拒绝；完成 1 解锁 2、完成 2 解锁 3；最终夹具完成返回无下一关、无继续项。新实例恢复三关完成与 `[7,3,2]`。
- 重置前加入 `custom_best_steps={"custom-test-case":19}`、`custom_order=["custom-test-case"]`、language=`en`、sfx=`0.33`；`reset_progress()` 后内置进度清空，以上自定义与设置逐项保留。
- 把正式文件改成 `{"schema_version": 1, "settings": {`：重新载入把原字节归档为 `save.json.corrupt-<timestamp>`，用默认值并重写有效正式文件，notice=`corrupt_default`。
- 先完成 1 的 7 步版本，再用 5 步覆盖，确认 `.bak` 是 7 步完整旧档；截断正式文件后新实例从 `.bak` 恢复 7 步且写回有效正式文件，notice=`backup_recovered`。
- 在有效正式文件旁写半截 `save.json.tmp`：正式进度仍完整、notice 为空；下一次设置保存替换残留临时文件并保持完整 JSON。
- 写入 `schema_version:99` 与未知 `future_payload`：`load_save()` 返回 false、`read_only=true`、notice=`future_version`；语言／设置／重置／通关全部拒绝，原文件逐字节不变，无 `.bak`、无 `.corrupt-*`。
- M1 `preferences.cfg` 写 `selected="en"`、无新档：首次加载得到 `language="en"`、旧文件改名 `preferences.cfg.migrated`、写 `save.json`；再手动改 `zh_CN` 只改新档且不重建旧 cfg；新实例不重复迁移；故意重新放回旧 cfg 后有效 `save.json` 的 `zh_CN` 仍胜出，旧文件只被再次归档。

### 3. 最终自动测试

```powershell
$godot = 'C:\Tools\Godot\4.6-stable\Godot_v4.6-stable_win64_console.exe'
& $godot --headless --path . --import
& $godot --headless --path . --script res://tests/run_tests.gd
```

```text
IMPORT_EXIT=0 ISSUES=0
TEST_EXIT=0
[SUITE] LevelDefinition
[SUITE] RuleEngine
[SUITE] GameSession
[SUITE] ProjectContract
[SUITE] SaveService
[PASS] SaveService :: fresh load writes schema v1 and settings survive a new process instance
[PASS] SaveService :: best steps accept only a smaller replay and completed set stays consistent
[PASS] SaveService :: sequential unlock opens exactly the next fixture and persists
[PASS] SaveService :: reset clears built-in progress only and preserves settings/custom data
[PASS] SaveService :: truncated official JSON is archived and falls back to default without backup
[PASS] SaveService :: corrupt official recovers last valid .bak and restores official
[PASS] SaveService :: half-written .tmp is ignored and the committed official remains authoritative
[PASS] SaveService :: unknown future schema is read-only and never overwritten
[PASS] SaveService :: M1 preferences.cfg language migrates once into save.json and legacy is archived
[SUMMARY] tests_passed=41 tests_failed=0 assertions_passed=1236 assertions_failed=0
```

最终日志在 `artifacts/m2/final/tests.log`。测试失败非零路径沿用 M1 实际验证过的运行器；SaveService 初版曾因 JSON 数值 `19.0` 与整数 `19` 的测试比较写法失败，修正断言比较的是数值而非删除测试，随后 41 项全绿。

### 4. Headless 主场景完整流程与语言持久化

```powershell
& $godot --headless --path . -- --smoke --locale=zh_CN
```

```text
APP_CONTEXT_READY levels=3 save_root=C:/Users/lenovo/AppData/Local/Temp/sokoban_cli_runtime_29928 save_notice= read_only=false language=auto
MAIN_READY locale=zh_CN viewport=1280x1280 route=splash args=["--smoke", "--locale=zh_CN"]
M2_SMOKE_SPLASH_AUTO elapsed_ms=1019
GAMEPLAY_READY locale=zh_CN level=builtin_001 number=1 best=0 steps=0 pushes=0 goals=1/2
GAMEPLAY_READY locale=zh_CN level=builtin_001 number=1 best=0 steps=0 pushes=0 goals=1/2
VICTORY_PANEL_SHOWN level=builtin_001 steps=7 pushes=3 best=7 new_record=true recorded=true next=builtin_002
VICTORY_PANEL_SHOWN level=builtin_001 steps=7 pushes=3 best=7 new_record=false recorded=true next=builtin_002
GAMEPLAY_READY locale=zh_CN level=builtin_002 number=2 best=0 steps=0 pushes=0 goals=0/1
VICTORY_PANEL_SHOWN level=builtin_002 steps=3 pushes=2 best=3 new_record=true recorded=true next=builtin_003
GAMEPLAY_READY locale=zh_CN level=builtin_003 number=3 best=0 steps=0 pushes=0 goals=1/2
VICTORY_PANEL_SHOWN level=builtin_003 steps=2 pushes=2 best=2 new_record=true recorded=true next=
M2_SMOKE_OK route=level_select completed=3 best=[7,3,2] transitions=12
```

退出码 0，无泄漏告警。主场景不是纯模型：实际等待 Splash 自动路由，实际解析物理键，实际发 Button `pressed` 信号，依次验证首次开始、Esc 暂停、暂停中 `A/Z/R/S` 全被阻断、第二次 Esc 同状态恢复、暂停重开、暂停返回主菜单、继续、三关通关、新纪录、同成绩重玩显示未刷新纪录、结算返回目录进入已解锁 2、2 完成后的继续进入 3、全卷总结回目录、返回菜单显示重温、重复转场拒绝、同磁盘新服务恢复。

可见语言按钮实测：

```powershell
& $godot --headless --path . -- --smoke --smoke-locale-toggle
```

```text
APP_CONTEXT_READY levels=3 save_root=C:/Users/lenovo/AppData/Local/Temp/sokoban_cli_runtime_50964 save_notice= read_only=false language=auto
M2_LOCALE_PERSIST before=zh_CN after=en path=C:/Users/lenovo/AppData/Local/Temp/sokoban_cli_runtime_50964/save.json
M2_SMOKE_OK route=gameplay completed=3 best=[7,3,2] transitions=13
```

退出码 0。新 `SaveService` 从同一 `save.json` 读到 `language="en"`，没有新建 `preferences.cfg`。

显式进度重置工具在隔离根的实测：

```powershell
& $godot --headless --path . --script res://tools/reset_progress.gd -- --save-root=C:/Users/lenovo/Documents/ChatGPT/推箱子/artifacts/m2/reset_tool_profile_final
```

```text
RESET_OK root=C:/Users/lenovo/Documents/ChatGPT/推箱子/artifacts/m2/reset_tool_profile_final completed_before=0 completed_after=0 settings_preserved=true custom_preserved=true
```

退出码 0。`completed_before=0` 是全新隔离根；有进度时的非零清除与保留语义由单元测试 `reset clears built-in progress only...` 覆盖。

### 5. M2 真实窗口截图套件

```powershell
& $godot --path . --windowed --resolution 1280x720 --position 40,40 -- --capture=artifacts/m2/screens --locale=zh_CN
```

真实 `OpenGL API 3.3.0 NVIDIA 621.47 - Compatibility - GeForce RTX 4060 Laptop GPU`，退出码 0，13／13 `save_error=0`、1280×720；日志无 WARNING／ERROR／泄漏：

| 文件 | 字节 | SHA-256 |
| --- | ---: | --- |
| `01_splash_zh.png` | 600450 | `b5ed15861e36941becbb2f5380258d8e1109c5ad08a931a52c3903d3745ff8e0` |
| `02_main_menu_zh.png` | 662351 | `098b2149624497c2778ec8e21e4903e295fbb4be69a69ee55523154e68d068e4` |
| `03_main_menu_en.png` | 669973 | `94f87a39b275dc9fc5c144d04a95cac04730acb2065ee661636afa66e1638e26` |
| `04_select_initial_zh.png` | 672412 | `223e63c27450cc61089727d5ca427869eb24454beefe8adfef7b2225526544c9` |
| `05_select_locked_feedback_zh.png` | 677523 | `1c7fe3054ca92cbfbe63ea83a9aa63088b1e196e36424b2aac958d85b9859005` |
| `06_pause_zh.png` | 675336 | `7d4b87a5acfa2f542ac9c87d1a2fb1277b6a7fd04c880a148ad1590007c6c6de` |
| `07_victory_record_zh.png` | 709398 | `3584764089617660e96737be5a07536c848f10a146a59b24ee7e34f65c1f5d59` |
| `08_victory_record_en.png` | 715301 | `73b2d85ccb3484922b365e0e63ba0333039834f9b54793e583b789f9616a182d` |
| `09_next_level_zh.png` | 463701 | `dff0764b965479b5418b93a5c0a7a77e2a974be6b3acc6bfe2e8455b94adac6a` |
| `10_next_level_en.png` | 481759 | `6def63d87cb55dc133658eaa4652d3b8a55efe677ebb39643c9934c831ee48fb` |
| `11_level3_hud_en.png` | 508153 | `72717d376d5ce4adb58bd8349e8dff1675be5e5a0d711c12b4499afaa44147b6` |
| `12_select_progress_zh.png` | 669132 | `2596557ea0265950023a76e1bf4e611ef127efa56ad1b0e6f48b6379a50bfd9a` |
| `13_select_progress_en.png` | 683645 | `fde0cb3a9756123e15e1ab8b216f7d3ed168d66e32a85fb8186f3950e34bd3b2` |

`manifest.json` 2772 字节，SHA-256 `0a855c7f6ab386229c6b3668eabfd039e972b4cd61e2b059e49269beb9a69260`，suite=`m2_full_flow`、engine=`4.6-stable (official)`、renderer=`gl_compatibility`、window_size=`[1280,720]`、captures=13。

公开仓库入库的四张原样副本：

- `docs/evidence/m2/splash_zh.png`：SHA-256 `b5ed1586...`，600450 字节。
- `docs/evidence/m2/main_menu_zh.png`：SHA-256 `098b2149...`，662351 字节。
- `docs/evidence/m2/select_progress_zh.png`：SHA-256 `2596557e...`，669132 字节。
- `docs/evidence/m2/victory_record_zh.png`：SHA-256 `35847640...`，709398 字节。

全部 13 张均实际打开查看。最终视觉结论：

- 启动页左侧活页环完整，放大镜移到标题左外留白，不再压字；中英、标题与加载状态清晰。
- 主菜单为中央装订双页：左页标题／副标题／进度，右页动态宽度黄铜按钮。英文标题自然两行；禁用设置／编辑器灰显且带 M3／M5 标注；焦点为细线无外发光。
- 选关为中缝活页双页：右页三张索引卡状态清晰。中文卡高 148 px，英文卡高 174 px；最长英文《The Last Page Above the Clock Tower》两行后与状态行保持间隔，底边留白足够。锁卡点击把右页顶部提示改红，不离开页面。
- 暂停为左侧活页单页：先前底部按钮越界的缺陷已通过增高纸页到 640 px、上移流程修正；四按钮均在纸页内并留底部空白，遮罩不透明，背景被压暗但仍保留案卷上下文。
- 结案为左侧活页报告：黑底金边统计卡全部移除，三列墨字／怀表／齿轮／放大镜直接排在纸上；中英标题、三指标、新纪录／未刷新、主次按钮均无碰撞；火漆与放大镜不再压标题。
- HUD 计数改为羊皮纸签：数字／标签离边框有空间，三个图标操作按钮清楚；英文最长关卡名在 HUD 和札记中换两行，札记纸页增高到 376 px，不遮“探长提示”。札记底部撤销／重开／语言按钮按文字自动测宽，英文 `中文` 按钮仍可读。
- 复查中发现并修复：主菜单语言切换一次字体缓存 `fd is null`（按钮改随全局 Theme 字体）；锁关反馈 `SceneTreeTimer` 退出泄漏（改为绑定页面的 `Timer`）；M1 `style_frame.png` 的 HUD／按钮已随全局组件更新，并重拍为 1280×720、633269 字节、SHA-256 `dcc5b025c53a811bd19a35d545b29d926de875d72654ca05931ec474324b023a`。

### 6. 风险、边界与下一步

- M2 目录只有 3 个夹具，不能声称正式 30 关、难度曲线、求解器证明或自定义关卡区；相关 SPEC 项保持未闭合，M4／M5 替换，不重复计费。
- 主菜单设置与编辑器是有标注的禁用入口；三路音量／全屏字段的存取层已测试，实际滑块、全屏切换、AudioServer／DisplayServer 应用与设置页中重置确认按计划在 M3 接入。当前重置使用明确的手动维护脚本或服务 API。
- 结案粒子、翻页／盖印转场、完整雨夜街景仍属 M4；M2 新屏幕只使用现有案卷纸页、暗紫雨夜外层与小面积液态银。
- 截图在真实 GPU 窗口生成，动态煤气灯／银光会使重拍哈希变化；入库四张与本次 manifest 的哈希一致。测试临时输出仅在 `artifacts/`，Git 忽略。
- 下一步等爸爸审阅 M2 结果并说“确认，开始 M3”，再接入设置页、三路音量、全屏、手柄／多分辨率等 M3 范围；当前停止。

## 2027-01-01 19:22 +08:00｜M3 字体、设置、音频、手柄与多分辨率

**状态：M3 完成并推送 `main`。下一步只等爸爸说“确认，开始 M4”，当前未实现求解器、正式 30 关、编辑器或导出。**

### 1. 交付与提交

- 实现提交：`392cd76 feat: adopt gothic-victorian typography and complete settings input coverage`。新增/替换字体、设置模态、总线应用、全屏、游戏手柄、测试、M3 矩阵截图驱动；证据文档另提交。
- 字体终局全部通过 `UiTheme` 角色 token：
  - display/Logo 英文：Grenze Gotisch variable wght 700 Bold，tracking +1 px。先实际渲染 UnifrakturMaguntia Book 与 Grenze 48/64/80 px 对比，Unifraktur 48 px 笔画偏轻、花体细节降低可读性，按授权回退 Grenze；Unifraktur 只在被忽略的探针目录，没有进入仓库。
  - heading/button 英文：IM Fell English SC Regular，tracking +1 px。
  - body/note 英文：IM Fell English Regular，15 至 18 px 三档矩阵清晰，保留；未切 Playfair／Noto 正文替代。
  - display/Logo 中文：ZCOOL XiaoWei Regular，tracking +3 px，Noto 900 缺字回退；所有大标题无缺字。
  - 中文 heading/button：Noto Serif SC wght 600；body/note：wght 500；numeric：wght 600，tracking +1 px。
  - 中文启动与主菜单保留装饰性 blackletter `The Gaslamp Ledger`；英文主标题、章节与大号 `THE CASE IS SEALED` 用 blackletter，按钮／HUD／正文／长句绝不用 blackletter。
  - 可选 LXGW WenKai 未启用；Noto 承担手记与正文，保持刻本一致。
- 旧 Cinzel 字体、`.import`、OFL 移出仓库；活动脚本/主题零引用，契约测试断言旧文件不存在且没有旧 `heading_font_for`／`cjk_font()` 别名。
- `ThemeTokens` 保持 M2 spacing 阶梯，按钮 content margin 左右从 32 增至 40、上下 14，让 IM Fell 字形与铆钉分开；英文选关卡按实际换行高度动态增高；英文札记 Undo／Restart／Language 三按钮在 508 px 暗坞内重新排布，实测右边界 495（≤496）。
- `AppContext` 使用唯一持久 `AudioDirector`，启动应用保存的 Master／Music／SFX；线性值转 dB，0 静音 -80 dB并解除静音恢复。设置三 HSlider 即时、全屏按钮即时、AUTO／中文／English 即时、二次确认重置只清内置进度。
- 主菜单与暂停的“设置”启用；编辑器仍灰显 M5；设置打开时原屏 `PROCESS_MODE_DISABLED`，关闭后恢复并归还焦点。
- 手柄：D-pad/左摇杆四向、A 确认、B 返回、Y 撤销、X 重开、Start 暂停、方向键导航菜单、左右调滑块。键盘鼠标行为保留。
- 多分辨率矩阵真实窗口 44 张（42 张七页×三档×双语 + 2 张中英重置确认）；`docs/evidence/m3` 入库 6 张代表图，`docs/evidence/m2` 四张旧截图与 `docs/art/style_frame.png` 已用新字体覆盖，仓库当前证据无旧字体。

### 2. 最终命令与输出

```powershell
$godot = 'C:\Tools\Godot\4.6-stable\Godot_v4.6-stable_win64_console.exe'
& $godot --headless --path . --import
& $godot --headless --path . --script res://tests/run_tests.gd
& $godot --headless --path . -- --smoke-m3
& $godot --headless --path . -- --smoke --locale=zh_CN
& $godot --headless --path . -- --smoke --smoke-locale-toggle
python tools/generate_audio.py --verify
& $godot --path . --windowed --resolution 1280x720 --position 40,40 -- --verify-fullscreen
```

```text
IMPORT_EXIT=0 ISSUES=0

TEST_EXIT=0
[SUITE] LevelDefinition / RuleEngine / GameSession / ProjectContract / SaveService / AudioAndInput
[SUMMARY] tests_passed=44 tests_failed=0 assertions_passed=1447 assertions_failed=0

M3_SMOKE_EXIT=0
APP_CONTEXT_READY levels=3 save_root=.../sokoban_cli_runtime_... language=auto
MAIN_READY locale=zh_CN route=splash args=["--smoke-m3"]
GAMEPLAY_READY locale=en level=builtin_001 number=1 best=0 ...
M3_SMOKE_OK audio_directors=1 music_players=1 sfx_voices=8 master=0.42 music=0.21 sfx=0.63 language=en elapsed_ms=1912

M2_SMOKE_EXIT=0
M2_SMOKE_OK route=level_select completed=3 best=[7,3,2] transitions=12

LOCALE_EXIT=0
M2_LOCALE_PERSIST before=zh_CN after=en path=.../save.json

AUDIO_EXIT=0 OK=7

FULLSCREEN_EXIT=0
M3_FULLSCREEN_OK windowed=true fullscreen=true restored=true size=(1280, 720) position_before=(40, 40)
```

完整日志在 `artifacts/m3/final/`，忽略入库。测试尾部 3 个 M2 回归冒烟仍实际运行，未删除或放宽旧断言：M2 驱动的唯一更新是把“设置禁用”按 M3 授权改为“设置启用、编辑器仍禁用”，并继续跑完三关、重置、迁移、损坏恢复等全部旧测试。

### 3. M3 自动化覆盖实证

- `ProjectContract :: OFL fonts...`：五款 TTF 文件头、五个 OFL 原文；旧字体与旧许可不存在。
- `ProjectContract :: M3 typography role tokens...`：Grenze base＋wght700＋tracking、IM Fell SC heading/button＋tracking、IM Fell English body＋Noto fallback、ZCOOL display＋Noto fallback＋tracking、Noto body wght500、button wght600、numeric wght600＋tracking；活动脚本无旧字体与旧函数别名。
- `AudioAndInput :: three audio buses...`：Master 0.5／Music 0.25 线性与 dB 反算；SFX 0 静音并报告线性 0/-80 dB；Master 0、Music 0、SFX 1.0；1 BGM player、8 SFX voices、Music/SFX 路由。
- `AudioAndInput :: keyboard and gamepad events...`：D-pad/左摇杆事件描述与 `InputMap.event_is_action` 匹配、Y undo、X restart、Start pause、A/B UI；游戏控制器源码不含 `JOY_*` 原始常量。
- `--smoke-m3` 不是纯模型：真实 Splash→Menu；D-pad 上/下焦点；手柄 A 打开设置；Master 滑块焦点下 D-pad 右使值增加并即时落盘/dB；0 静音、非零恢复、Music 0.21、SFX 0.63；全屏字段 ON/OFF；英文按钮切换并保持焦点；取消保留完成 1／最佳 7，确认清到 0 且 settings 保留；B 关闭回主菜单设置按钮；新 SaveService 恢复全部设置；继续进游戏用左摇杆右、Y、D-pad 下、X、Start、暂停阻断、A 从暂停打开设置、B 关闭回仍暂停、再 B 恢复；全局仍 1 AudioDirector、BGM playing、voice pool 不变。

### 4. 真实窗口 44 张矩阵

```powershell
& $godot --path . --windowed --resolution 1280x720 --position 40,40 -- --capture-m3=artifacts/m3/screens
```

OT/OpenGL 3.3 NVIDIA RTX 4060 Laptop GPU，退出码 0，`M3_CAPTURE_OK dir=... captures=44 expected=44`，日志 WARNING/ERROR=0。实际客户区在每个组合断言为 960×540、1280×720、1920×1080；每档 zh_CN/en 保存 `main_menu`、`settings`、`level_select`、`gameplay_hud`、`pause`、`victory`、`next_level`，再加 1280×720 zh/en `settings_reset_confirm`。

- `artifacts/m3/screens/manifest.json`：9557 字节，SHA-256 `e6353e84c9bf31c983469a885f643838416e2f786b7c9aa495968d35a5789e71`；suite=`m3_settings_input_responsive_matrix`、engine=`4.6-stable (official)`、renderer=`gl_compatibility`、resolutions=3、locales=2、pages=8、captures=44，每条含实际宽高、字节、SHA-256。
- 44 张全部实际打开目检。最终结论：中文 ZCOOL 大标题、Noto 500/600 正文/标签均完整，标点（，。·…？）、中英混排、数字无缺字；英文 Grenze 仅出现在短标题/Logo/品牌字标，花体清楚但不进入按钮/正文/HUD；IM Fell English SC 按钮/卡片标题/结案大字短标签有古印刷层级且可读；IM Fell English 正文在 15 至 18 px 可读，未出现裁切、溢出、贴边或装饰压字。HUD 数值均 Noto 600，对齐稳定；960×540 缩小后仍可读，1920×1080 清晰；焦点细金线、黄铜三态与禁用态可辨。
- 实际发现并修复三处：
  1. IM Fell English SC 较长行高使英文最终卡标题 `TOWER` 与 `LOCKED · NO RECORD YET` 重叠。改用 `Label.get_minimum_size().y` 实测换行高度，卡片动态增高、状态行下移、卡片间距 4，重拍后第三卡标题两行与状态有清楚间隔且纸页底部仍留白。
  2. content margin 40 后，英文札记 Undo／Restart／中文三按钮总宽 495；初次布局到 517 越出暗坞。改为起点 16、间距 4，右边界 495≤496，`--smoke-m3` 加边界断言；中英三档重拍均在暗坞内。
  3. Settings 英文提示色偏淡，由 PAPER_EDGE 改 BRASS_DARK；最终三档可读。

### 5. 入库视觉证据

`docs/evidence/m3/` 六张代表图（均来自最终矩阵）：

| 文件 | 字节 | SHA-256 |
| --- | ---: | --- |
| `960x540_zh_CN_main_menu.png` | 435129 | `9aa010962f5a605bcfbb98ac4f878fc510748a43a0dd6139f5c803ead3d004a5` |
| `1280x720_en_main_menu.png` | 671762 | `29aa91f416cecae7fc0f643d8c333fb712fc133b10aa7b259d1cd848744f5fa1` |
| `1280x720_en_settings.png` | 660108 | `17db50fdead9ab5ba31299dbfa9553125aa96438a74900423eed8486d86812a7` |
| `1280x720_en_gameplay_hud.png` | 516096 | `14c07b2f59e1cc9835f726eb8262e835197f958d207b710f7341c0c831d45cdf` |
| `1920x1080_zh_CN_pause.png` | 1254751 | `853e8bdbf31b9d7340bc6b67e62fa0a7f5c85b9eac1658421401b6a4f7902907` |
| `1920x1080_en_victory.png` | 1330349 | `212dd09036852d9cdad7409b913ca58d4cd2c225df0044989b4cec5c893bb8df` |

`docs/evidence/m2/` 四张同一界面／进度重拍覆盖：

- `splash_zh.png` 597030 字节，SHA-256 `fe5f637951d2418b73822008e5c372b09ed3a31f38d69026c665fddc87e5de05`
- `main_menu_zh.png` 662661 字节，SHA-256 `68c4dd492cc8a83794cce8d84080ec92a3ac15b9e0029b475b792c86f286718b`（按 M3 要求设置入口由禁用改为启用）
- `select_progress_zh.png` 667040 字节，SHA-256 `7e756cce5ec2e003984f19e8198e20c8bb9d35f5142ce0392cea897352f9469a`
- `victory_record_zh.png` 705829 字节，SHA-256 `d256158b14de7b8cdce64fada09eafaa955e7035435ba2906b779ab3ff35df9e`

`docs/art/style_frame.png` 重拍：1280×720，636317 字节，SHA-256 `70a1fc95522661b83643995a6696c44ff79db81d219e3de1d9024733ab9ebade`。样张色板、HUD、字体卡与按钮四态已展示新角色：Grenze、IM Fell SC、IM Fell English、ZCOOL、Noto numeric；按钮加宽后仍在托盘内，报告纸片三行留白正常。

### 6. 风险、边界与下一步

- 未连接实体 Xbox 手柄；映射和输入上下文由真实 `InputEventJoypadButton`／`InputEventJoypadMotion` 自动验证，硬件握感、死区舒适度需有设备时人工确认。
- 主菜单专用 BGM 与游戏 BGM 的曲目切换未做，M3 保持同一雨夜华尔兹循环；`FLOW-12` 继续标部分取证。全屏只在当前 1280×720→原生全屏→1280×720 实机验证，未在多种 DPI／多显示器逐一人工切换。
- 1920×1080 通过 16:9 等比 canvas_items 缩放，布局与 1280 逻辑一致；超宽屏、Windows 高 DPI 缩放缩放人工检查留 M6。
- M3 仍是三关夹具；正式 30 关、求解器、街景、编辑器、Windows 导出未提前做。
- 等爸爸审阅后说“确认，开始 M4”，再进入求解器、30 关、四大难度段与雨夜街景；当前停止。
