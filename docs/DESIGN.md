# DESIGN：推箱子技术方案与产品基线

版本：0.4（M3，哥特旧印刷字体、设置、音频总线与手柄已落地）<br>
项目代号：`Sokoban`／《煤气灯案卷》<br>
原则：Godot 4.6、一周交付、维多利亚侦探案卷风格、规则正确性优先、所有结论以实际运行证据为准。<br>
视觉唯一依据：[docs/ART_DIRECTION.md](ART_DIRECTION.md)。本文件涉及色彩、字体、材质、母题、阴影与动画观感的描述均服从该文件。

## 1. 目标与边界

本方案把游戏做成一个数据驱动的完整桌面产品：玩家能从启动画面进入至少 30 个经最优性验证的内置关卡，使用移动、推动、撤销与重开完成挑战；能把自创关卡画出来、校验、试玩、保存，并通过字符串码分享。规则、存档、编辑器模型和求解器都可在 headless 模式独立验证。

M0 固定了工程路线与验收口径。爸爸在 M1 开工消息中确认全部原推荐，同时把视觉改为“维多利亚时代英伦都市 + 童话幻想 + 蒸汽／液态银工业 + 侦探悬疑”，并授权字体采用 OFL、音频由仓库脚本生成 WAV。最终决策见第 12 节，旧“深海信号／现代扁平矢量”方案全部作废。

## 2. 引擎、运行基线与版本控制

| 项目 | 决定 |
| --- | --- |
| 引擎 | Godot 4.6 stable official，Windows x64 标准版，`4.6.stable.official.89cea1439` |
| 控制台入口 | `C:\Tools\Godot\4.6-stable\Godot_v4.6-stable_win64_console.exe` |
| 图形入口 | `C:\Tools\Godot\4.6-stable\Godot_v4.6-stable_win64.exe` |
| 语言 | GDScript；不引入 C#／Mono 或原生扩展 |
| 渲染器 | GL Compatibility，2D 足以覆盖粒子、Tween、着色需求，兼容性高；M0 已在本机真实窗口用 OpenGL 3.3 验证 |
| 逻辑分辨率 | 1280×720，`canvas_items` 拉伸，`expand` 宽高比策略；最小支持窗口 960×540 |
| 终端 | PowerShell；脚本和文档使用引擎绝对路径，因为 `godot`、`godot4` 不在 PATH |
| 构建辅助 | 本机 Python 3.14.10、Node 26.13.0、Git 2.56.0 可用；产品运行不依赖 Python 或 Node |
| 测试框架 | 自建轻量 GDScript headless 测试运行器，不安装 GUT／gdUnit。已确认 GUT v9.6.1 源码包可下载，但引入第三方插件对当前规模收益有限，且 Godot 4.6 兼容性需要额外验证 |

项目根 `project.godot` 是唯一引擎入口。所有正式命令从仓库根执行，例如：

```powershell
$godot = 'C:\Tools\Godot\4.6-stable\Godot_v4.6-stable_win64_console.exe'
& $godot --headless --path . --import
& $godot --headless --path . --script res://tests/run_tests.gd
& $godot --path . --windowed -- --screenshot-suite=artifacts/screenshots
```

Git 采用 `main` 或初始化时的 `master` 保持一致即可，不强制改写已有分支。每个里程碑单独提交，提交信息如下：

| 里程碑 | 提交信息 |
| --- | --- |
| M0 | `chore: init repo with spec, design and task plan` |
| M1 | `feat: implement deterministic sokoban rules and playable board` |
| M2 | `feat: add full game flow and persistent progress` |
| M3 | `feat: adopt gothic-victorian typography`、`feat: add settings, audio buses and input coverage`、`docs: record M3 evidence` |
| M4 | `feat: add solver-verified 30-level campaign` |
| M5 | `feat: add validated custom level editor` |
| M6 | `docs: finalize product polish, evidence and release documentation` |

M0 探测到本机全局 Git 没有 `user.name`、`user.email`，已登录的 Git Credential Manager 账号是 `Gaoza1`。本仓库的局部身份设置为该账号及其 GitHub noreply 地址，仅影响本仓库提交，不修改全局配置。

## 3. 目录结构

以下是 M1 起逐步形成的目标结构。M0 只创建了根说明、忽略规则与 `docs/`。

```text
/
├─ AGENTS.md
├─ project.godot
├─ README.md
├─ LICENSE
├─ CREDITS.md
├─ docs/
│  ├─ SPEC.md
│  ├─ DESIGN.md
│  ├─ TASKS.md
│  └─ PROGRESS.md
├─ data/
│  └─ levels/
│     ├─ campaign.json
│     ├─ builtin_001.json
│     ├─ …
│     └─ builtin_030.json
├─ locale/
│  └─ translations.csv
├─ assets/
│  ├─ art/                 # 自绘 SVG 或程序绘制所需源文件
│  ├─ audio/               # 仅在选择写入生成音频时使用；默认运行时合成
│  └─ theme/               # 主题资源与设计令牌
├─ scenes/
│  ├─ app/main.tscn
│  ├─ screens/splash.tscn
│  ├─ screens/main_menu.tscn
│  ├─ screens/level_select.tscn
│  ├─ game/gameplay.tscn
│  ├─ editor/editor.tscn
│  ├─ ui/pause_overlay.tscn
│  ├─ ui/victory_overlay.tscn
│  ├─ ui/settings_dialog.tscn
│  ├─ ui/confirm_dialog.tscn
│  └─ components/
│     ├─ board_view.tscn
│     ├─ player_piece.tscn
│     ├─ crate_piece.tscn
│     └─ hud.tscn
├─ scripts/
│  ├─ app/                 # 场景切换与组合根
│  ├─ core/                # 纯规则、关卡、求解器、编辑器模型
│  ├─ services/            # 存档、设置、音频、关卡目录
│  ├─ presentation/        # 棋盘、棋子、动画、HUD
│  └─ editor/              # 编辑器界面与校验展示
├─ tests/
│  ├─ run_tests.gd
│  ├─ unit/
│  ├─ integration/
│  ├─ fixtures/
│  └─ smoke/
├─ tools/
│  ├─ validate_levels.gd
│  └─ capture_screenshots.gd
└─ artifacts/              # 本机测试日志、截图、导出包；.gitignore 忽略
```

`scripts/core/` 中的脚本只用 `RefCounted`、内置值类型和算法，不读取输入设备、不创建节点、不播放声音。这样同一份规则可在游戏、编辑器试玩、求解器和 headless 测试中复用。

## 4. 场景与脚本划分

| 场景／脚本 | 职责 | 关键边界 |
| --- | --- | --- |
| `scenes/app/main.tscn`、`scripts/app/main.gd` | 应用根、页面切换、转场、全局遮罩与截图冒烟路由 | 只调度页面，不含规则；同一时刻只有一个活动页面接收输入 |
| `scripts/app/app_context.gd`（Autoload） | 组装存档、设置、关卡目录、自定义关卡库、音频与语言 | 提供可替换的存储根供测试；不把业务状态塞进场景节点 |
| `screens/splash.tscn` | 启动标识、加载、自动进入菜单、跳过 | 不依赖存档内容决定能否启动 |
| `screens/main_menu.tscn` | 继续／开始、选关、编辑器、设置、退出 | 通过信号请求 `Main` 路由 |
| `screens/level_select.tscn` | 内置与自定义卡片、锁定／最佳成绩、进入关卡 | 只读目录与进度，解锁由服务计算 |
| `game/gameplay.tscn`、`scripts/presentation/gameplay_controller.gd` | 内置、自定义、编辑器试玩三模式共用的游戏场景 | 输入映射为规则动作；动画期间锁输入；完成后才弹结算 |
| `components/board_view.tscn`、`tile_canvas.gd` | 根据 `BoardState` 画地形、目标、箱子与玩家，执行 Tween 与粒子 | 不判断某一步能否走；只消费 `MoveOutcome` 与状态 |
| `ui/hud.tscn` | 标题、步数、推动、归位、最佳与三个操作按钮 | 只显示权威状态 |
| `ui/pause_overlay.tscn`、`victory_overlay.tscn`、`settings_dialog.tscn`、`confirm_dialog.tscn` | 可复用模态层 | 暂停时阻断游戏输入；覆盖层不复制规则 |
| `editor/editor.tscn`、`scripts/editor/editor.gd` | 编辑器装配、工具选择、面板、未保存提示 | 绘制操作交给 `EditorModel` |
| `components/editor_board_view.gd` | 指针坐标到格子坐标、笔刷预览、拖拽线段 | 只把格子坐标与工具交给模型 |
| `scripts/editor/validation_panel.gd` | 展示结构错误、静态死锁与求解状态 | 不自行判定合法性，只渲染校验结果 |
| `scripts/services/audio_director.gd` | 程序合成 SFX／BGM、播放事件、总线管理 | 游戏逻辑不依赖音频节点是否存在 |
| `scripts/core/rule_engine.gd`、`game_session.gd` | 移动、推动、胜利、计数、撤销、重开 | 不引用 `Node`、`SceneTree`、`Input`、Tween 或渲染类型 |
| `scripts/core/level_definition.gd`、`level_codec.gd`、`level_validator.gd` | 关卡模型、JSON／字符串码、结构规则 | 解析不信任外部输入，所有尺寸与字符先限制 |
| `scripts/core/deadlock_detector.gd`、`solvability_solver.gd` | 静态死锁与精确最少步求解 | 结果显式区分已求解、无解、死锁、超时 |
| `scripts/services/save_service.gd`、`custom_level_store.gd` | JSON 读写、迁移／恢复、自定义关卡文件 | 注入 `user://` 根方便临时目录集成测试 |

核心模型：

- `LevelDefinition`：不可变关卡定义，包含尺寸、地形、目标、初始玩家和箱子。
- `BoardState`：某时刻的权威状态，包含玩家格、已排序箱子集合、步数、推动数和 `ACTIVE/WON`。
- `MoveOutcome`：动作类型 `WALK/PUSH/BLOCKED`、阻挡原因、动作前后玩家／箱子位置。表现层只据此做动画。
- `GameSession`：持有初始快照、当前状态与已执行有效移动栈；提供 `try_move`、`undo`、`restart`。每步历史记录只需方向、是否推箱及可恢复字段，内存随步数线性增长，不设 50 步上限。

## 5. 规则与表现分离

一次移动的数据流：

1. `GameplayController` 把输入事件映射为 `Vector2i` 方向，并检查当前不在动画锁、暂停或结算状态。
2. `GameSession.try_move(direction)` 调用独立规则，原子更新权威状态并返回 `MoveOutcome`。
3. 若有效，`BoardView` 用结果中的前后位置播放玩家和箱子的 Tween；HUD 从状态读新计数。若被阻挡，播放轻微回弹／错误反馈，状态不变。
4. 输入锁只约束表现与下一次游戏输入，不改变规则结果。动画完成后控制器确认视图位置与权威格对齐，再允许下一步。
5. 若新状态为 `WON`，控制器先等当前推动动画和目标反馈完成，再发 `level_completed`，`Main` 打开结算并让服务写进度。

这种顺序的好处是测试只需实例化 `GameSession`，无需等待 Tween；画面即使中途被跳过，规则结果也已经确定。动画持续时间初始定为普通移动约 0.10 秒、推动约 0.14 秒、撤销约 0.10 秒；统一放在主题常量中，避免散落魔法数字。暂停不启动新动画，结算后锁定方向与撤销输入。

## 6. 关卡数据、字符串码与内置目录

### 6.1 字符层

每格用且只用一个字符表示地形与占用关系：

| 字符 | 含义 | 可站立 | 计作目标 | 计作箱子 | 计作玩家 |
| --- | --- | --- | --- | --- | --- |
| `#` | 墙 | 否 | 否 | 否 | 否 |
| `_` | 地板 | 是 | 否 | 否 | 否 |
| `.` | 地板上的目标点 | 是 | 是 | 否 | 否 |
| `$` | 地板上的箱子 | 否（被占） | 否 | 是 | 否 |
| `*` | 目标点上的箱子 | 否（被占） | 是 | 是 | 否 |
| `@` | 地板上的玩家 | 当前是 | 否 | 否 | 是 |
| `+` | 目标点上的玩家 | 当前是 | 是 | 否 | 是 |
| 半角空格 | 空格／界外，不可进入 | 否 | 否 | 否 | 否 |

JSON 字符串保留半角空格，不使用制表符；每一行在 JSON 中的字符数必须等于 `width`。空格与墙都能阻挡，但空格不绘制为墙，用来裁剪不规则棋盘轮廓。编辑器“删除”写回半角空格。

### 6.2 关卡 JSON

内置关卡示例 `data/levels/builtin_001.json`：

```json
{
  "schema_version": 1,
  "id": "builtin_001",
  "source": "builtin",
  "order": 1,
  "title": {
    "zh_CN": "第一步",
    "en": "First Push"
  },
  "difficulty": 1,
  "width": 7,
  "height": 5,
  "rows": [
    "#######",
    "#_____#",
    "#_@$._#",
    "#_____#",
    "#######"
  ],
  "reference": {
    "min_moves": 1,
    "min_pushes": 1,
    "solution": "R"
  }
}
```

模式约束（实现为显式校验器，不依赖第三方 JSON Schema 库）：

| 字段 | 类型与约束 |
| --- | --- |
| `schema_version` | 整数，当前只接受 `1` |
| `id` | 字符串；内置为 `builtin_001` 至 `builtin_030`，自定义为 `custom-<uuid>` |
| `source` | `builtin` 或 `custom` |
| `order` | 内置必填，1 至 30 的唯一整数且等于顺序；自定义省略 |
| `title.zh_CN`、`title.en` | 两个非空字符串，各 1 至 40 个 Unicode 字符，去首尾空白后仍非空 |
| `difficulty` | 内置必填整数 1 至 10，按 `order` 非递减；自定义保存时由校验器估计或省略 |
| `width`、`height` | 整数，4 至 20 |
| `rows` | 长度等于 `height` 的字符串数组，每行长度等于 `width`，只允许上表字符 |
| `reference` | 仅已证明可解关卡写入；`min_moves`、`min_pushes` 为正整数，`solution` 为由 `U/R/D/L` 组成的合法最优解，长度为 `min_moves` |

`data/levels/campaign.json` 保存显式顺序与版本：`{"schema_version":1,"levels":["builtin_001.json",…,"builtin_030.json"]}`。目录服务只加载清单项，不依赖中文标题排序。内置关卡是只读 `res://` 数据；自定义关卡由用户目录单独管理。所有关卡对象都先经过 `LevelCodec.parse_json`，业务层不直接信任字典。

### 6.3 分享字符串码

格式：`SKB1.` + 无填充 Base64URL。解码后的 UTF-8 是一个紧凑 JSON：

```json
{"v":1,"t":{"zh_CN":"第一步","en":"First Push"},"w":7,"h":5,"r":["#######","#_____#","#_@$._#","#_____#","#######"]}
```

导出时字段顺序固定，Base64URL 使用 `-`、`_` 且不带 `=`。不接受压缩数据，避免解压炸弹；外部输入限制编码长度 8192 字符、解码字节 4096 字节。导入只取标题与布局，生成新的自定义 UUID，绝不接受码内的内置 ID、进度或最优值。错误分别报告前缀／版本、Base64、UTF-8、JSON、尺寸、行列、字符或标题问题，原编辑草稿不被覆盖。

### 6.4 校验与求解

结构校验按以下顺序执行并返回带错误码的列表：尺寸范围、行数与列宽、字符集、恰好一个玩家、至少一个箱子、箱子数等于目标数、对象不在墙／空格。结果对象为 `ValidationReport`，区分 `ERROR`、`DEADLOCK`、`UNSOLVABLE`、`UNKNOWN_TIMEOUT`、`OK`。

`DeadlockDetector` 做低成本的保守判定：非目标上的角落箱；沿一面墙被冻结且无法移向目标的箱子；包含墙／非目标冻结箱的 2×2 方块。检测到死锁即可确认当前局面不可解，但不声称覆盖所有死锁。

`SolvabilitySolver` 用确定性的 A* 搜索完整状态 `(player_cell, sorted_box_cells)`，每条边是一次相邻移动，代价 1，因此到达终局的最小 `g` 就是参考最少步数。启发函数是“每个箱子到不同目标的最短静态路径距离”的最小权匹配，忽略其他箱子只穿过非墙非空格；它是真实推动次数的下界，也是移动步数下界，保持可采纳与一致。同代价解优先较少推动，再按方向固定顺序打破平局。路径记录父指针，终局回溯为 `U/R/D/L`，同时统计推动次数。

搜索前标记静态死区：从目标反向按“拉箱”规则可到达之外的非目标格，以及上述冻结死锁。交互编辑器预算约 1.5 秒或 25 万次扩展，先到者返回 `UNKNOWN_TIMEOUT`；`tools/validate_levels.gd` 给内置关卡更高上限，任何一关超时、无解、仅死锁或与文件中 `reference` 不一致都使命令失败。实现 M4 时以实际 GDScript 性能调参，但“不可把超时当无解、不可把近似值当最少步数”不变。

## 7. 存档、设置与自定义关卡存储

`project.godot` 启用自定义用户目录 `Sokoban`。Windows 正常运行下 `user://save.json` 映射为 `%APPDATA%\Sokoban\save.json`；仓库不保存任何真实用户数据。`SaveService.new(root, ordered_level_ids)` 的 `root` 可注入任意绝对临时目录：自动测试全部使用 `%TEMP%\sokoban_m2_tests\...`，不触碰真实 `%APPDATA%\Sokoban`。`--smoke`、`--capture=`、`--style-frame=` 无显式 `--save-root=` 时由 `AppContext` 使用独立 `%TEMP%\sokoban_cli_runtime_<pid>`，退出时清理。`--save-root=<绝对路径>` 只用于隔离集成验证。

### 7.1 唯一权威数据 `save.json`

```json
{
  "schema_version": 1,
  "settings": {
    "language": "auto",
    "master_volume": 0.8,
    "music_volume": 0.55,
    "sfx_volume": 0.75,
    "fullscreen": false
  },
  "progress": {
    "unlocked_level": 1,
    "completed": [],
    "best_steps": {},
    "custom_best_steps": {}
  },
  "custom_order": []
}
```

- `schema_version` 当前为整数 `1`。未来版本（大于 1）只读安全启动：原文件不改名、不覆盖、不创建 `.bak`，回合制／设置写入全部拒绝，主菜单显示本地化非阻断提示。
- `settings` 必须完整：`language` 只取 `auto`、`zh_CN`、`en`；`auto` 首次按系统语言选择中文或英文，手动选择写入本文件。即使存档只读，运行时仍可显示，写入持久化被拒绝。
- 三个音量是 0.0 至 1.0；写 AudioServer 前把线性值转分贝，0 映射为静音。
- `completed` 是按目录顺序连续的已完成内置 ID 前缀；`best_steps` 与 `completed` 的键集合必须完全相等，值为正整数，更新只接受更小值。M4 后还会校验内置最佳不低于求解器参考下界。
- `unlocked_level` 是已开放的最大内置序号，初始 1；通关第 n 关解锁 `min(n+1, level_count)`。M2 的 `level_count=3`，M4 替换为 30；加载时对扩容后的目录将旧存档的最小可玩序号规范化并持久化。`custom_best_steps` 键为非空自定义 ID、值为正整数，不参与解锁。
- `custom_order` 是自定义 UUID 列表。每关完整定义存 `%APPDATA%\Sokoban\custom_levels\<uuid>.json`，删除时移除文件与索引。自定义最佳步数与内置分开，也不影响解锁链。
- “重置闯关进度”在确认后只清空 `progress` 的内置字段，保留设置、自定义关卡与自定义最佳；删除自定义关卡单独操作。

### 7.2 原子写、恢复与只读

1. 每次变更先复制当前数据为候选，完整修改并验证 schema、枚举、连续完成前缀、箱数映射与数值范围；任何一项失败都不落盘、不改内存。
2. 候选序列化为 UTF-8、两空格缩进的 JSON 加换行，写 `save.json.tmp`，`flush()`、检查 `FileAccess.get_error()` 并关闭。
3. 若存在旧正式文件，先移除上一份 `.bak`，把正式文件原子改名为 `save.json.bak`；再把 `.tmp` 原子改名为 `save.json`。替换失败时尽量把 `.bak` 改回正式文件；只有内存与磁盘都提交成功才更新运行状态。
4. 启动优先读取正式文件。若截断、根类型错误、缺字段、类型错误或 v1 约束失败，将原字节改名保存为 `save.json.corrupt-<毫秒时间戳>`，再尝试 `.bak`。`.bak` 为有效 v1 时恢复到内存并写回正式文件；否则使用默认数据。若目录内只有完整或半写 `.tmp` 而正式文件有效，`.tmp` 是未提交文件，绝不自动应用；下次成功保存会覆盖它。
5. 正式截断且无可用 `.bak` 时回退默认并写新的有效正式文件，原始损坏文件保留；`.bak` 有效时恢复上一份完整备份。主菜单按 `backup_recovered`、`corrupt_default`、`future_version`、`storage_unavailable` 显示相应非阻断提示。M2 未提供设置页中的自动确认按钮，提示作为调查笔记右页的旁注呈现。

### 7.3 M1 `preferences.cfg` 到 `save.json` 的一次性迁移

M1 的 `user://preferences.cfg` 只有 `[locale] selected="zh_CN"|"en"`。M2 起 `save.json.settings.language` 是唯一权威，`LocalizationService` 不再直接读写 `preferences.cfg`。

- 启动由 `AppContext` 先创建并载入 `SaveService`，`LocalizationService` 再读取 `saves.get_setting("language")`；若为 `auto` 才按系统语言选择。手动点击界面语言开关调用 `SaveService.set_language()`，只更新 `save.json`。
- 没有有效 `save.json`／`.bak` 且存在合法 M1 `preferences.cfg` 时，默认存档的 `language` 一次设为旧值，写 `save.json`，然后把旧文件改名为 `preferences.cfg.migrated`（已存在则加序号），标记 `locale_migrated`。
- 已有有效 v1 `save.json` 时其语言永远优先；即便旧工具重新放回 `preferences.cfg`，也只把旧文件改名归档，不读取其值覆盖新存档。未知未来版本只读时不触碰旧偏好。
- 因此迁移只发生一次，迁移后不产生第二份活跃偏好来源；单元测试覆盖迁移、重开不再迁移、旧文件回灌不能覆盖新存档。

### 7.4 M2 阶段性夹具目录

M2 的 `data/levels/campaign.json` 明确标记 `"fixture": true, "fixture_milestone": "M2", "replacement_milestone": "M4"`，只含 3 个夹具：`builtin_001` 原教学关、`builtin_002`《雾桥下的回声》与 `builtin_003`《钟楼上的最后一页》。后两者 JSON 也标 `fixture: true`。它们是流程、解锁、最佳步数、暂停、下一关与最终总结的测试载体，不是正式 30 关，不宣称难度曲线或求解器最优；M4 用求解器逐关证明的 30 关与正式目录整体替换，并保留 ID 前缀兼容旧进度。M2 不关闭 `FLOW-04`、`LEVEL-01` 等尚缺 30 关证据的规格项。

## 8. 编辑器数据流与交互

`EditorModel` 是 headless 可测的纯模型，持有 `EditorDraft`（宽、高、行字符、标题、脏标记、当前工具）。工具语义：

| 工具 | 对目标格的作用 |
| --- | --- |
| 地板（`1`） | 设置为普通地板 `_`，清除该格墙、目标、箱子与玩家 |
| 墙（`2`） | 设置为 `#`，清除该格其他内容 |
| 目标（`3`） | 将可通行地板切为目标；保留箱／玩家占用，分别得到 `.`、`*`、`+`；已经是目标时保持幂等 |
| 箱子（`4`） | 放在地板或目标上得到 `$`／`*`；若该格有玩家则移除玩家，由校验提示 |
| 玩家（`5`） | 先把原玩家格还原为地板或目标，再把目标格变成 `@` 或 `+`；若目标格有箱子则移除该箱；因此草稿在正常使用玩家笔时始终只有一个玩家 |
| 删除（`6`，右键总是执行） | 写半角空格，清除该格全部内容 |

工具只对可通行层做目标叠加，墙与空格不可叠目标。左键按下确定笔刷，拖动经过的格子都应用；当指针快速跨越多个格时，由棋盘视图对相邻采样点做直线插值，保证线段连续。右键拖动始终删除。指针离开棋盘后的释放不写到棋盘外，重新进入时不会错误连线到离开前的格。尺寸修改：增大保留左上原内容，新增格为空；缩小经确认后裁掉右侧／底部，范围 4 至 20。

每次模型变化立即运行结构校验，并以约 120 毫秒防抖启动后台求解。停止旧任务的过期结果通过递增请求号丢弃，避免旧求解覆盖新草稿。校验状态决定操作：

- 结构 `ERROR`、确认的 `DEADLOCK` 或 `UNSOLVABLE`：阻止试玩、保存正式关卡与导出，显示原因并高亮相关格。
- `UNKNOWN_TIMEOUT`：明确标成“未验证”，允许试玩；保存时要求确认并写入无 `reference` 的草稿标记，选关卡片显示未验证徽标，导出同样先警告。
- `OK`：允许试玩、保存、导出，保存时记录求得的参考最优值。

保存／加载／删除走 `CustomLevelStore`，写入规则与主存档一致。加载另一关或返回主菜单前若有未保存修改，弹出确认。删除有不可撤销确认。

试玩把草稿转成 `LevelDefinition` 后复制为 `GameSession`，以 `mode=TRIAL` 进入同一个 `gameplay.tscn`。HUD 显示“试玩”徽标，`Esc` 菜单与胜利结算都提供“返回编辑”，不发出写进度事件；普通重开只重置试玩会话。返回时 `EditorModel` 从未被替换，因此标题、布局、工具、脏标记原样保留。

## 9. 呈现、输入、声音与本地化

### 9.1 初始视觉主题

主题正式切换为“煤气灯案卷”：维多利亚时代英伦都市、童话幻想、蒸汽／液态银工业与侦探悬疑。暗紫夜底与旧金、羊皮纸、黄铜、钢灰、液态银、煤气灯暖光、火漆红、雨雾蓝灰按固定比例构成；不做任何人物立绘、NPC、头像、拟人角色或角色剧情。详细色值、字体、母题、棋盘四态、UI、Shader、声音与审图门槛全部以 `docs/ART_DIRECTION.md` 为唯一依据，本节不再保留独立旧色板。

工程摘要：`assets/theme/theme_tokens.gd` 集中色板、尺寸、间距与字体路径；M3 最终随仓库打包 OFL 字体为 Grenze Gotisch Variable、IM Fell English SC、IM Fell English、ZCOOL XiaoWei、Noto Serif SC Variable，许可原文存 `assets/fonts/licenses/`；自绘 SVG 分置 `assets/art/{board,ui,background}/`；羊皮纸颗粒、液态银流动、煤气灯径向光与雨丝由 `assets/shaders/` 的 CanvasItem shader 实现；全局 `Theme` 与 `StyleBoxTexture`／`NinePatchRect` 提供纸页与黄铜按钮四态。完整雨后街景、钟楼、铁桥、屋顶塔楼、翻页与盖印转场仍留到 M4。

动效节奏：规则立即更新；普通移动约 0.09 秒、推动约 0.11 秒、撤销约 0.08 秒，新输入从当前视觉位置平滑重定向 Tween，绝不因动画丢弃逻辑输入；撤销与重开立即取消旧 Tween 并同步权威状态。液态银周期数秒、低幅度流动；煤气灯轻微呼吸；结算延迟等当前推动动画结束后出现。M4 扩展火漆盖印、翻页、齿轮与粒子收束。

### 9.2 输入映射

| InputMap 动作 | 键盘 | 手柄（Xbox 语义） | 备注 |
| --- | --- | --- | --- |
| `move_up/down/left/right` | 方向键、W/S/A/D | D-pad 四向、左摇杆 Y-/Y+/X-/X+ | InputMap 同时保存 Joypad Button 与 Motion；每帧最多一步，模态层打开时阻断 |
| `undo_move` | Z | Y（西侧面键） | 游戏中撤销；暂停／结算／设置中阻断 |
| `restart_level` | R | X（北侧面键） | 游戏中重开；模态遮罩打开时忽略 |
| `pause_game` | Esc | Start／Menu | 打开暂停；暂停中再按恢复；设置中可返回 |
| `ui_up/down/left/right` | 方向键默认 | D-pad 四向、左摇杆四向 | 菜单焦点导航；HSlider 获焦时左右键／摇杆逐 0.01 调整音量 |
| `ui_accept` | Enter／Space 默认 | A（南侧面键） | 激活当前焦点按钮、确认表单 |
| `ui_cancel` | Esc 默认 | B（东侧面键） | 关闭设置／取消重置确认；暂停中 B 恢复游戏 |
| 编辑器工具 | 1 至 6 | 可选 LB/RB 轮换 | 鼠标左键绘制、右键删除；`F5` 试玩 |
| 保存／加载 | Ctrl+S／Ctrl+O | 不强制 | 文本输入聚焦时不触发玩法快捷键 |

物理键码优先，避免输入法或布局改变 WASD 位置。游戏脚本只读取 InputMap 动作名，不出现原始键码或 `JOY_*` 常量。M3 已在 headless 主场景用真实 `InputEventJoypadButton`／`InputEventJoypadMotion` 验证菜单 D-pad 焦点、Settings 的 A 确认、Master 滑块左右调整、Y 撤销、X 重开、Start 暂停、方向阻挡、B 逐层关闭设置／恢复暂停以及焦点回到打开按钮；未连接实体手柄，硬件手感属人工风险项。

### 9.3 音频

采用“仓库脚本生成 WAV”的可复现路线：`tools/generate_audio.py` 只用 Python 标准库合成 `assets/audio/generated/` 下的短音效与可循环雨夜八音盒／华尔兹／低音弦乐 BGM，生成脚本与参数入库，WAV 也作为程序生成源资源入库并登记 CREDITS，不引入第三方音频样本。移动为黄铜轻响、推箱为齿轮／木箱摩擦、到位为银液上行泛音、过关为音乐盒小和弦与蜡封落印、UI 为纸页／铭牌轻击、错误为闷响的黄铜止声；BGM 叠加细雨环境循环。采样率、声道与循环点由脚本常量控制，避免与提示音争频段。

总线固定为 `Master`、`Music`、`SFX`，BGM 走 `Music`，8 个循环复用的 SFX voice 全走 `SFX`。`AppContext` 启动读取 `save.json.settings` 并立刻 `AudioDirector.apply_settings()`；线性 `v>0` 用 `linear_to_db(v)` 写总线，`v<=0.0001` 设 `AudioServer.set_bus_mute(true)` 并置 `-80 dB`，恢复非零时解除静音。设置页三个 HSlider 的 `value_changed` 即时写 `save.json` 并更新对应总线，百分比使用数字 token。全局只有 `AppContext` 下同一个 `AudioDirector`，切页与模态开关不创建页面级播放器，BGM 不重启。

### 9.4 本地化与自适应

`locale/translations.csv` 使用 Godot 翻译键，中英两列键集合必须一致；自动测试检查源码引用的键与翻译表差集。默认 `auto` 时 `OS.get_locale_language()` 以 `zh` 开头选简体中文，否则英文。M3 设置页的 AUTO／中文／English 按钮调用 `LocalizationService.set_preference()`：先应用有效 locale 并发出 `locale_changed`，再写 `save.json`；已打开的菜单、设置、暂停、游戏、结算直接 `retranslate()`，Main 重建新字体的全局 Theme，不重启、不丢焦点。`--locale=` 仅是内存覆盖，不写偏好。

所有页面使用 `Control` 容器、锚点与最小尺寸；1280×720 是设计基准。960×540 下菜单列可滚动、编辑器侧栏可折叠或滚动，棋盘仍整体缩放；1920×1080 与超宽屏只扩展留白，不拉伸棋子。截图冒烟至少覆盖三档分辨率与中英文主要页面。

### 9.5 M2 留白收敛、调查笔记组件与路由

M2 审图意见优先于旧样张中拥挤的局部排版；色板面积统计仅作参考，不再为了百分比返工棋盘。`ThemeTokens` 新增 `SPACE_1..SPACE_5 = 4/8/16/24/32`、`PANEL_PADDING=24`、`PANEL_PADDING_WIDE=32`、`COMPACT_PADDING=12`、`BUTTON_PAD_X=40`、`BUTTON_PAD_Y=14`、正文最小 14 px 与次要信息最小 12 px。全局 `UiTheme` 将黄铜按钮四态 `StyleBoxTexture.content_margin` 设为左右 40、上下 14，让文字从铆钉右侧起步；焦点只保留 2 px 细鎏金线，取消外发光阴影；羊皮纸 `Panel`／`PanelContainer` 的 content margin 保持 42/36 px。按钮最小宽度由字体测量、文案和 content margin 自动决定，不设死文字宽度；长标题用 Label 自动换行并由卡片增高，允许使用 20 至 34 px 的明确标题层级，不把正文降到 14 px 以下。

- `scripts/ui/notebook_sheet.gd` 是 M2 新屏幕的统一纸页：自绘 NinePatch 羊皮纸、纸纤维 shader、细书脊阴影、左侧或中央活页装订环；深紫仅保留为桌面背景。启动、主菜单、选关、暂停、结算全部以它为主结构。细金线只作分隔，不堆叠粗金框、铆钉面板或外发光。
- 启动页 `SplashScreen`：左侧装订单页，煤灯金齿轮、放大镜、火漆与三行文字；约 1.0 秒自动结束，任意键或点击跳过。主菜单 `MainMenuScreen`：中央装订双页，左页品牌／进度，右页纵向动态宽度按钮；M3 起设置启用，编辑器继续 `disabled=true` 并标 M5；“继续／开始／重温”按 `SaveService.next_playable_level()` 和完成数决定。
- 选关 `LevelSelectScreen` + `LevelCard`：双页装订，右页索引卡。M3 用 `Label.get_minimum_size().y` 实测 IM Fell English SC 的换行高度并自动增高卡片，保持标题第二行与状态行间距及底部 24 px；所有文本距卡片边缘至少 24 px，徽章独立占左栏。状态由蜡封对勾／放大镜／挂锁三个形状表示，不依赖颜色。锁卡可获焦点击，顶部提示变红并 2 秒后恢复，不导航；`Timer` 绑定页面，切页即释放。M2/M3 仍只显示 3 个夹具。
- 游戏内 `GameHud` 重做为深紫桌面上的页码带：左侧关卡号与可换行标题，中部三张羊皮纸紧凑计数框（每张 146×80，内容四边至少 12 px），最佳步数独立 104×72 纸签；右侧三个 66×66 黄铜图标按钮暂停／撤销／重开，用自绘矢量符号与本地化 tooltip，不靠窄按钮硬塞文字。札记页增高到 376 px 以容纳最长英文关卡名；底部暗紫控制坞的撤销、重开、语言按钮均按内容自动测宽，语言按钮调用 `SaveService.set_language()`。
- 暂停 `PauseOverlay`：左侧装订单页 650×640，四行按钮继续、重开、设置、返回调查笔记；所有按钮位于纸页内并保留底部 ≥24 px。`pause_game` 为第七个 InputMap 动作（Esc／Start）；遮罩时控制器提前拦截方向、撤销、重开快捷键与游戏手柄，重复 Esc／Start 或 B 恢复且不改权威状态。
- 结算 `VictoryOverlay`：左侧装订案卷报告，放大镜、火漆、怀表步数、齿轮推动、放大镜最佳三列墨字，不再使用黑底金边统计卡；显示 `新纪录` 或 `未刷新纪录`。主按钮下一关／最终返回目录；次按钮重玩、返回目录、返回笔记。等待推动 Tween 和反馈结束后才写 `SaveService.record_completion()` 与显示，撤销／重开会递增 generation 取消过期结算；只有真实完成才落盘，覆盖层出现后输入锁定。
- `AppContext` 先载入目录与存档，再创建唯一持久 `AudioDirector`；`LocalizationService` 跟随存档语言。`Main` 是单向路由：`splash → main_menu → level_select / gameplay`，游戏按钮可回三处。统一 `RouteTransitionFade` 0.11 秒淡出、0.13 秒淡入；`_transitioning=true` 时重复请求被拒绝并计数，旧屏立即禁用、隐藏、`queue_free`，转场结束才启用新屏。音频播放器只有一份，切页不叠 BGM。

### 9.6 M3 哥特旧印刷字体、设置、音频、手柄与全屏

**字体终局。** M3 用 `ThemeTokens` 的五个路径和 `UiTheme` 的七类角色函数替代 M1/M2 旧字体，全部界面只引用角色 token，不写字体名。英文 display 在实测 UnifrakturMaguntia Book 与 Grenze Gotisch 可变字重后选 **Grenze Gotisch Bold wght 700、tracking +1 px**：前者 48 px 花体笔画偏轻、单词辨识成本更高；后者只用于游戏名、章节、大号短结案标题与装饰字标。英文界面标题／按钮／小标签为 **IM Fell English SC Regular +1 px**，正文／提示／札记为 **IM Fell English Regular**；15 至 18 px 真实窗口可读，未切换 Playfair／Noto 正文替代。中文 Logo／大标题为 **ZCOOL XiaoWei Regular +3 px、Noto 900 缺字回退**，中文正文／按钮／标签为 **Noto Serif SC wght 500/600**；HUD 与计数数字统一 **Noto Serif SC wght 600 +1 px**，不使用 blackletter 数字或正文。中文启动与主菜单标题下保留非本地化装饰行 `The Gaslamp Ledger`（Grenze 700），英文主标题本身即 blackletter。未启用可选 LXGW WenKai。旧英文衬线文件、import 与许可已删除，契约测试扫描活动脚本并断言无旧字体引用。

**SettingsDialog。** 单例模态挂在 Main，可从主菜单与暂停页打开，打开时当前屏 `process_mode=DISABLED`，遮罩拦截鼠标与游戏输入；打开后 Master 滑块获焦，关闭后焦点回到原按钮（主菜单设置或暂停设置）。左侧装订纸页含：Master／Music／SFX 自绘样式 HSlider（0..1，步长 0.01，显示百分比）；全屏 toggle 按钮；AUTO／中文／English 选项；有确认层的“重置闯关进度”；完成按钮。Esc、`ui_cancel`、手柄 B 关闭；确认层打开时先取消确认。滑块、按钮的 hover／focus／pressed／disabled 用新字体验证；设置页下沿按钮与纸边留 ≥24 px。

**重置确认。** 取消不写盘且焦点回重置按钮。确认调用 `SaveService.reset_progress()`，仅清 `unlocked_level/completed/best_steps`，保留 settings、custom_best_steps、custom_order；状态行显示本地化“已重置”。实机三档矩阵另存中英确认模态截图，自动冒烟验证取消保留 1 完成／7 步，确认后归零且音量、语言、全屏保持。

**全屏与几何。** `AppContext.apply_fullscreen(enabled)` 读取保存字段并启动应用。窗口化进入全屏前记录窗口尺寸和位置；Disable 时先回 `WINDOW_MODE_WINDOWED`，再恢复保存的尺寸与位置。headless 只记录字段（用于逻辑测试），真实窗口由 `--verify-fullscreen` 实测 fullscreen→windowed→size 还原。SettingsDialog 的按钮只调用 `set_fullscreen_setting()`，避免 UI 直接操作 DisplayServer。

**音频。** 见 9.3，启动值 0.8／0.55／0.75 已通过 dB/线性反算、0 静音、非零解除静音测试；固定 1 个 Music player、8 个 SFX voices，`AudioDirector` 注册到 `audio_directors` 组，M3 冒烟在多次路由与模态后断言仍只有同一实例且 BGM playing。

**响应式矩阵。** `--capture-m3=artifacts/m3/screens` 在真实窗口依次将客户区设为 960×540、1280×720、1920×1080，逐一断言 `DisplayServer.window_get_size()` 并切 zh_CN/en；每组合保存主菜单、设置、选关、游戏 HUD、暂停、结算、下一关 7 页，共 42 张，另存 1280×720 中英重置确认 2 张，共 44 张。`canvas_items + expand` 保持 16:9 逻辑布局与比例缩放；矩阵逐张目检并修复了 IM Fell 长标题卡重叠（动态增高）、英文札记三按钮越出暗坞（自动宽度后重排进 508 px）与设置提示对比偏低（改深铜色）。

## 10. 测试、截图与冒烟方案

`tests/run_tests.gd` 继承 `SceneTree`，注册测试套件并逐个运行，打印每个断言与最终 `PASS/FAIL` 计数；存在失败或脚本错误时 `quit(1)`。测试不依赖真实用户存档，`SaveService` 注入临时根；测试夹具在 `res://tests/fixtures/`。计划套件：

| 层级 | 覆盖 |
| --- | --- |
| 单元 | 规则边界、四向移动、推一箱、禁推双箱、目标、计数、胜利；连续 64 次撤销与初始无操作；重开；关卡字符解析；结构校验；字符串码往返及坏输入；静态死锁；求解器已知最优／无解／超时 |
| 模型／集成 | `GameSession` 动画无关状态序列；`EditorModel` 六工具、拖拽线段、唯一玩家、缩放裁剪、宽度边界；`SaveService` 原子写、最佳步数、解锁、重置、损坏恢复；`CustomLevelStore` 增删改查；多种模式进度隔离 |
| 关卡审计 | `tools/validate_levels.gd` 加载 30 关、逐关求解、重放参考解、比对最优步数与推动数、检查难度不下降 |
| 场景冒烟 | headless 下实例化主场景并依次发出路由请求，检查节点进入／退出、信号连接、暂停锁、设置即时应用与隐藏按钮错误；不需要像素的断言在此完成 |
| 真实截图 | 独立窗口运行，使用真实渲染驱动，依次展示 splash、主菜单、选关、游戏初始、推箱中／归位、暂停、胜利、设置、编辑器错误态、编辑器可解态；等待 `RenderingServer.frame_post_draw` 和至少两个 process frame 后调用根视口 `get_texture().get_image().save_png()` |

截图输出到被忽略的 `artifacts/screenshots/<run-id>/`，附 `manifest.json`：引擎版本、时间、模式、窗口实际尺寸、每张 PNG 路径、字节数、SHA-256、视口非空检查。若窗口模式创建失败、图像为空或保存错误非 `OK`，进程返回非零；不生成假图、不把临时探针图当产品截图。自动化图像断言先检查尺寸、文件签名与颜色方差，视觉层级由人工审图。

## 11. 里程碑与时间预算

按 7 个日历日投入，M1 起视觉升级为更重的自绘维多利亚案卷体系，计划工作由 48 小时上调为 54 小时，另保留 8 小时（1 天）风险缓冲，总计 62 小时，平均每天约 8.9 小时。每项任务不超过半天，详细拆分见 `docs/TASKS.md`。预算上调来自字体整合、SVG／Shader 母题、程序音频与 M4 街景装饰；超时先动用缓冲，仍不足时优先保住玩法闭环、30 关求解、编辑器、双语、Windows 构建、测试与证据，再裁大型插画。

| 里程碑 | 时间预算 | 累计 | 交付结果与退出条件 |
| --- | ---: | ---: | --- |
| M0 计划与环境基线 | 2 小时 | 2h | 总控、规格、设计、任务、进度、`.gitignore`、首个提交；环境导入／headless／窗口截图证据 |
| M1 煤气灯案卷垂直切片 | 12 小时 | 14h | 工程骨架、纯规则与错误拒绝、64 步撤销、教学关 JSON、双语全 key、OFL 字体、主题／SVG／Shader／生成音频、可玩棋盘与结案面板、真实截图与 `style_frame.png` |
| M2 完整流程与持久化 | 6 小时 | 20h | 启动、菜单、选关夹具、暂停、下一关、JSON 存档、最佳／解锁／重置及测试；沿用 M1 主题组件 |
| M3 设置与产品化补全 | 4 小时 | 24h | 三路音量、全屏、语言选择持久化接入正式设置页、多分辨率、手柄映射验证与主题控件补缺；不再从零建主题 |
| M4 求解器、30 关与街景装饰 | 12 小时 | 36h | 精确求解器、死锁检测、JSON 校验、目录与 30 关全部最优验证；四个难度段主题化，铺开雨夜街道、钟楼／铁桥／塔楼、翻页／盖印／齿轮转场 |
| M5 自定义关卡编辑器 | 10 小时 | 46h | 编辑模型、六工具拖拽、尺寸调整、实时校验、试玩往返、自定义存档、导入导出、进入选关；沿用案卷主题 |
| M6 集成、打磨与发布证据 | 8 小时 | 54h | 全流程回归、真实截图套件、README／LICENSE／CREDITS、Windows 导出与干净克隆验证 |
| 风险缓冲 | 8 小时（1 天） | 62h | 仅用于缺陷修复、兼容性、重测与文档同步；未用则提前交付 |

## 12. 已确认产品决策（最终授权）

爸爸的 M1 开工消息是最终授权，与此前推荐或冲突处以该消息为准。以下决策不再待定。

| # | 决策 | 最终结论 |
| --- | --- | --- |
| 1 | 美术方向 | **维多利亚时代英伦都市 + 童话幻想 + 蒸汽／液态银工业 + 侦探悬疑**。暗紫鎏金、羊皮纸、黄铜、钢灰、液态银；无人物立绘、NPC、头像、拟人角色或角色剧情。唯一视觉依据为 `docs/ART_DIRECTION.md`，M0 深海蓝／青绿／琥珀／珊瑚扁平矢量全部作废。 |
| 2 | 关卡 | **30 关全部自创**，求解器逐关证明可解并记录参考最少步数；分 4 个难度段，含教学关。M1 只做 1 个教学关，求解器与 30 关在 M4 完成。 |
| 3 | 平台 | **首版仅 Windows x64**；Godot 4.6 编辑器直接运行；M6 安装官方 4.6 模板并真实导出。 |
| 4 | 语言 | **中英双语**，首次按系统语言，手动选择持久化，切换即时生效；M1 起所有界面文字走本地化 key，不写死。 |
| 5 | 仓库 | 公开 `https://github.com/Gaoza1/sokoban-godot`，分支 `main`，`origin` 已配置并已推送 M0；后续每个本地提交可推送并最终核对远程。 |
| 6 | 素材与许可 | 美术自绘 SVG／程序生成并记入 CREDITS；音频由入库 Python 脚本合成 WAV；M1 的通用 OFL 字体授权在 M3 细化为最终五款：Grenze Gotisch、IM Fell English SC、IM Fell English、ZCOOL XiaoWei、Noto Serif SC，全部许可原文随字体入库并逐项登记；不打包 Windows 系统字体；外部素材仅限 CC0；测试只用自建 GDScript headless 运行器。旧字体在 M3 被替代并已移除，见 `CREDITS.md`。 |
| 7 | M1 视觉闸门 | `docs/art/style_frame.png` 必须由真实窗口生成并实际目检中英文数字、按钮四态、棋盘状态、HUD 与结算；爸爸确认样张后才在 M4 批量铺开大型装饰。 |
