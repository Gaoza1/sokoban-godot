# DESIGN：推箱子技术方案与产品基线

版本：0.1（M0）<br>
项目代号：`Sokoban`<br>
原则：Godot 4.6、一周交付、统一且可替换的产品级占位美术、规则正确性优先、所有结论以实际运行证据为准。

## 1. 目标与边界

本方案把游戏做成一个数据驱动的完整桌面产品：玩家能从启动画面进入至少 30 个经最优性验证的内置关卡，使用移动、推动、撤销与重开完成挑战；能把自创关卡画出来、校验、试玩、保存，并通过字符串码分享。规则、存档、编辑器模型和求解器都可在 headless 模式独立验证。

M0 只固定工程路线与验收口径，不写游戏源码。以下工程选择由技术负责人直接决定；视觉与外部素材、关卡来源、平台、语言默认值、公开远程仓库属于爸爸拍板的产品决策，第 12 节列出推荐项。文档中的对应内容暂按推荐基线编写，确认后转正。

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
| M3 | `feat: add unified theme, procedural audio and settings` |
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

`project.godot` 设置应用名 `Sokoban`，启用自定义用户目录并使用同名目录。Windows 下 `user://` 映射到 `%APPDATA%\Sokoban`。仓库不保存任何用户数据。

`save.json`：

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

- `language` 只取 `auto`、`zh_CN`、`en`；`auto` 首次按系统语言选择中文或英文，手动选择后持久化。
- 三个音量是 0.0 至 1.0；写 AudioServer 前把线性值转分贝，0 映射为静音。
- `best_steps` 键为内置 ID，值必须为不小于参考最少步数的正整数；更新只接受更小值。`unlocked_level` 是已开放的最大内置序号，初始 1，通关第 n 关后至少解锁 `min(n+1, 30)`。`completed` 与 `best_steps` 一致。
- `custom_order` 是自定义 UUID 列表。每关完整定义存 `%APPDATA%\Sokoban\custom_levels\<uuid>.json`，删除时移除文件与索引。自定义最佳步数与内置分开，也不影响解锁链。
- “重置闯关进度”在确认后只清空 `progress` 的内置字段，保留设置、自定义关卡与自定义最佳；删除自定义关卡单独操作。

服务先在内存构造并校验新数据，再写 `save.json.tmp`、刷新并关闭，之后把旧正式文件改名或复制为 `save.json.bak`，最后原子替换正式文件。启动读取正式文件失败时尝试 `.bak`，把原始损坏文件保留为 `save.json.corrupt-<timestamp>` 并报告可本地化提示；二者都不可用时回退默认值。未知未来版本不覆盖原文件，按只读安全模式启动并提示。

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

主题代号“深海信号”：深蓝空间加上琥珀色箱子、青绿目标与珊瑚色玩家，扁平几何矢量，圆角与细描边结合轻微内高光和软阴影，避免低分辨率像素放大。所有数值集中在 `assets/theme/theme_tokens.gd` 或等效资源，场景不各自散写颜色。

| Token | 色值 | 用途 |
| --- | --- | --- |
| `bg_abyss` | `#0B132B` | 全屏背景、遮罩基底 |
| `surface` | `#14213D` | 面板、HUD 卡 |
| `surface_raised` | `#1F3255` | 按钮、悬浮卡片 |
| `floor_a` / `floor_b` | `#223A5E` / `#263F66` | 极低对比棋盘格纹 |
| `wall` / `wall_hi` / `wall_shadow` | `#415A77` / `#6B86A8` / `#24364F` | 墙的切面与层次 |
| `goal` | `#2EC4B6` | 目标环、引导脉冲 |
| `crate` | `#F4A261` | 未归位木箱／能量箱 |
| `crate_done` | `#52B788` | 已归位状态 |
| `player` | `#EF476F` | 玩家主体 |
| `text_primary` / `text_secondary` | `#F7F3E8` / `#A9B8D0` | 主次文字 |
| `warning` / `danger` | `#FFB703` / `#EF5350` | 提示与错误 |

逻辑格基准 64 px，棋盘按可用宽高统一缩放，不单独拉伸某个轴。墙画成带左上高光与右下暗面的圆角块；目标画成双层青绿圆环；箱子是琥珀色圆角方块，内有对角加固纹，归位后转青绿并出现对勾形亮纹；玩家是珊瑚色圆形／圆角水滴，上有朝向前进方向的浅色标记。目标、箱子、玩家同时用轮廓、纹理与颜色区分。按钮与面板约 10 至 16 px 圆角，正文 18 至 24 px，标题 40 至 72 px，界面文字使用 Godot 4.6 内置字体与 Windows 运行时中日韩回退，不把系统字体文件复制进仓库。若 M3 在干净 Windows 或最终平台发现回退不稳定，再提出字体许可决策，不静默引入 OFL 素材。

动效节奏：页面切换约 0.18 秒淡入／轻位移；启动画面约 0.9 秒可跳过；有效移动 0.10 秒、推箱 0.14 秒；箱子到位有短促缩放和 6 至 8 个环形粒子；胜利用约 24 个同色系粒子与结算面板上浮。所有动画只改变表现节点，不晚于结算提交进度前完成关键反馈。

### 9.2 输入映射

| InputMap 动作 | 键盘 | 手柄（Xbox 语义） | 备注 |
| --- | --- | --- | --- |
| `move_up/down/left/right` | 方向键、W/S/A/D | 十字键、左摇杆方向 | 每帧每方向最多采纳一次，禁止同时触发多步 |
| `undo_move` | Z | Y（西侧按钮） | 编辑时只有非文本焦点生效 |
| `restart_level` | R | X（北侧按钮） | 游戏中立即重开；模态遮罩打开时忽略 |
| `pause_game` | Esc | Start | 暂停内再次触发为继续 |
| `ui_accept` / `ui_cancel` / `ui_*` | 内置默认加必要补充 | A 确认／B 返回 | 鼠标 hover、点击与滚轮用于菜单 |
| 编辑器工具 | 1 至 6 | 可选 LB/RB 轮换 | 鼠标左键绘制、右键删除；`F5` 试玩 |
| 保存／加载 | Ctrl+S／Ctrl+O | 不强制 | 文本输入聚焦时不触发玩法快捷键 |

物理键码优先，避免输入法或布局改变 WASD 位置。自定义手柄映射留到设置之外的后续增强，不占一周主线。

### 9.3 音频

无外部音频依赖时，`AudioDirector` 启动后用确定性算法生成 `AudioStreamWAV`：单声道 22,050 Hz、16 位足够覆盖提示音，BGM 可更高采样并用循环点无缝衔接。移动是短而轻的木质点击，推箱是更低频的摩擦／落点，到位是上行双音，过关是更长的颗粒和弦，UI 为清脆短音，错误为低沉短促提示；BGM 是慢速环境铺底加稀疏琶音，避免与提示音争频段。所有生成器与参数是项目源码，CREDITS 记录“程序生成、无第三方样本”。

总线固定为 `Master`、`Music`、`SFX`，BGM 走 `Music`，其余走 `SFX`。设置滑块线性 0 至 1 转 dB，静音时禁用或置 `-80 dB`。场景切换只发播放请求，不各自创建常驻播放器，避免重开后叠音。

### 9.4 本地化与自适应

`locale/translations.csv` 使用 Godot 翻译键（如 `MENU_START`、`EDITOR_ERR_NO_PLAYER`），中英两列键集合必须一致；自动测试检查源码引用的键与翻译表差集。默认 `auto` 时 `OS.get_locale_language()` 以 `zh` 开头选简体中文，否则英文。切换语言调用 `TranslationServer.set_locale()` 并刷新当前页面文本或立即重载当前静态页面，销毁旧实例，避免半页更新残留。

所有页面使用 `Control` 容器、锚点与最小尺寸；1280×720 是设计基准。960×540 下菜单列可滚动、编辑器侧栏可折叠或滚动，棋盘仍整体缩放；1920×1080 与超宽屏只扩展留白，不拉伸棋子。截图冒烟至少覆盖三档分辨率与中英文主要页面。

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

按 7 个日历日、每天约 8 小时有效投入，总计 56 小时：48 小时计划工作 + 8 小时（1 天）风险缓冲。每项任务不超过半天，详细拆分见 `docs/TASKS.md`。预算不是偷工减料的许可；若某阶段超时，先动用缓冲，仍不足则按产品最低验收范围裁剪增强项并向爸爸报告，不砍核心规则、求解验证、编辑器基本闭环、自动测试或真实证据。

| 里程碑 | 时间预算 | 累计 | 交付结果与退出条件 |
| --- | ---: | ---: | --- |
| M0 计划与环境基线 | 2 小时（0.25 天） | 2h | 总控、规格、设计、任务、进度、`.gitignore`、首个提交；环境导入／headless／窗口截图证据 |
| M1 工程骨架与规则内核 | 8 小时（1 天） | 10h | 基础工程、纯规则、计数、胜利、撤销、重开、64 步测试；可操作并带动画的基础棋盘场景 |
| M2 完整流程与持久化 | 6 小时（0.75 天） | 16h | 启动、菜单、选关夹具、HUD、暂停、结算、下一关、JSON 存档、最佳／解锁／重置及测试 |
| M3 产品化主题与设置 | 6 小时（0.75 天） | 22h | 统一主题、棋子绘制、程序音效与 BGM、三路音量、全屏、中英文、多分辨率真实截图 |
| M4 求解器与 30 关战役 | 8 小时（1 天） | 30h | 精确求解器、死锁检测、JSON 校验、目录清单、30 个递增关卡全部最优验证 |
| M5 自定义关卡编辑器 | 10 小时（1.25 天） | 40h | 编辑模型、六工具拖拽、尺寸调整、实时校验、试玩往返、自定义存档、导入导出、进入选关 |
| M6 集成、打磨与发布证据 | 8 小时（1 天） | 48h | 全流程回归、转场与粒子收尾、真实截图套件、README／LICENSE／CREDITS、Windows 导出与干净克隆验证 |
| 风险缓冲 | 8 小时（1 天） | 56h | 仅用于缺陷修复、兼容性、重测与文档同步；未用则提前交付 |

## 12. 需要爸爸拍板的产品决策

以下问题无法仅凭工程原则替爸爸决定。推荐项是当前采用的工作基线，未收到确认前不改仓库为公开远程、不把外部素材或字体引入产品。

| # | 决策 | 推荐选项与理由 | 备选及代价 |
| --- | --- | --- | --- |
| 1 | 视觉风格与是否使用 CC0 素材 | **现代扁平矢量 + 自绘／程序生成素材，零第三方美术**。深海蓝、琥珀、青绿、珊瑚的主题统一，SVG／程序绘制可高 DPI、易改色，许可最干净；本机已验证 Kenney Sokoban CC0 包可下载，但保留为有需要时的替补。 | 直接采用 Kenney Sokoban CC0 图块能省绘制时间，但 2017 年套件风格与自定义 UI 的融合、图块尺寸与授权清单仍需额外整理；若改选，只在 CREDITS 逐文件登记后引入。 |
| 2 | 关卡来源 | **30 关自创，求解器证明并记录最少步数**。能精确控制教学曲线、双语标题与难度递增，不引入外部关卡许可争议。 | 使用 CC0 关卡改编可省出题时间，但需确认每一关来源、许可、是否允许改名和再分发，并重新求解；混合来源会增加标注工作。 |
| 3 | 目标平台 | **第一期仅 Windows x64**。原始要求以 Windows 为基线，本机已能真实窗口渲染；只需安装匹配的官方导出模板。Web 会额外引入浏览器输入、音频解锁、中文回退、下载体积与无桌面截图验证。 | Windows + Web 或移动端需增加导出模板、输入与布局回归，建议作为 M6 后增强。 |
| 4 | 语言与首次默认 | **中英双语完整覆盖，首次按系统语言自动选择，手动选择持久化**。这是产品最低清单要求，中文系统默认中文、其他默认英文，后续可切换。 | 先中文后补英文会留下缺失验收项；仅英文不满足双语文案。 |
| 5 | 公开仓库名与建远程时机 | **确认后即创建公开 `Gaoza1/sokoban-godot` 并添加 `origin` 推送**。命名清楚、与引擎一致；GCM 已有 `repo` 权限且网络可达，早推送也便于备份和核对公开可访问性。 | 可由爸爸指定其他名称或暂缓公开；在获得明确确认前本环境只完成本地提交，不调用 GitHub 创建或推送接口。 |
