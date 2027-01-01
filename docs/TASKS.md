# TASKS：M0 至 M6 执行清单

版本：0.2（M1，最终视觉与预算重排）<br>
估算单位：小时；每项不超过 4 小时（半天）。`[x]` 只表示已有实际证据完成，M0 之后的条目全部保持未勾选，直到对应里程碑实际运行验证并提交。

## 预算总览

| 阶段 | 计划 | 任务估算合计 |
| --- | ---: | ---: |
| M0 计划与环境基线 | 2h | 2h |
| M1 煤气灯案卷垂直切片 | 12h | 12h |
| M2 完整流程与持久化 | 6h | 6h |
| M3 设置与产品化补全 | 4h | 4h |
| M4 求解器、30 关与街景装饰 | 12h | 12h |
| M5 自定义关卡编辑器 | 10h | 10h |
| M6 集成、打磨与发布 | 8h | 8h |
| **计划合计** | **54h** | **54h** |
| 风险缓冲 | 8h | 两个 4h 块，不预分配功能 |
| **一周总容量** | **62h** | 7 天 × 约 8.9h；M1 视觉范围上调后的明确预算 |

## M0 计划与环境基线（2h）

- [x] **[0.25h]** 从上一轮会话原文恢复“项目总控”，还原 Markdown 标记并把已确认的 Godot 4.6 路径填入根 `AGENTS.md`。
- [x] **[0.75h]** 记录系统、Git、Godot 版本与唯一安装；在临时目录完成 `project.godot` 导入、headless 启动、独立 GDScript 测试、真实窗口 PNG 截图、GitHub 连通与凭据、CC0／GUT 下载能力探查。
- [x] **[0.75h]** 编写 `docs/SPEC.md`、`docs/DESIGN.md`、`docs/TASKS.md`、`docs/PROGRESS.md`，逐条映射验收、架构、预算与首轮证据。
- [x] **[0.25h]** 添加 Godot 4 `.gitignore`，检查暂存内容只含 `AGENTS.md`、`.gitignore` 与四份文档，创建首提交 `chore: init repo with spec, design and task plan`。

**爸爸最终授权（已完成）：** 接受全部推荐并升级为维多利亚侦探案卷视觉；公开仓库 `Gaoza1/sokoban-godot` 已创建，`main`、`origin`、M0 推送均已完成，OFL 字体与程序音频已获准。

## M1 煤气灯案卷垂直切片（12h）

- [x] **[1.00h]** 建立 `project.godot`：应用名与自定义用户目录、GL Compatibility、1280×720／`canvas_items`／`expand`、InputMap 方向键／WASD／Z／R、自动加载字号与语言入口；创建 `scenes/{app,game,ui,components}/`、`scripts/{core,services,presentation,ui}/`、`tests/`、`tools/`、`data/levels/`、`locale/`、`assets/{theme,fonts,art,shaders,audio/generated}/`。
- [x] **[1.50h]** 实现 `scripts/core/level_definition.gd`、`level_parse_result.gd`、`board_state.gd`、`move_outcome.gd`、`rule_engine.gd`：JSON schema v1、尺寸 4 至 20、字符集、恰好 1 个玩家、至少 1 箱且箱数等于目标数、对象合法；四向移动、单箱推动、阻挡原因、计数、目标与胜利，全部不依赖节点。
- [x] **[1.50h]** 建立自建 `tests/run_tests.gd`、断言工具与 `tests/unit/test_level_definition.gd`、`test_rule_engine.gd`：覆盖非法尺寸／字符／0 或 2 个玩家／箱数不等／无目标，以及撞墙、推单箱、箱前墙、不可推双箱、目标占用、过关判定、步数与推动次数；失败非零退出并输出通过／失败计数与详情。
- [x] **[1.25h]** 实现 `scripts/core/game_session.gd` 与 `tests/unit/test_game_session.gd`：有效移动快照栈、连续 64 步撤销逐项还原玩家／箱子／步数／推动数、空栈安全 no-op、新分支、重开重置并清栈、胜利锁定；全部不依赖场景树。
- [x] **[2.00h]** 收录 Cinzel 与 Noto Serif SC 字体及 OFL 原文；实现 `assets/theme/theme_tokens.gd`、`scripts/ui/ui_theme.gd`、`scripts/services/localization_service.gd`、`locale/translations.csv`：暗紫鎏金／羊皮纸／黄铜／钢灰／液态银／煤气灯常量，全局 Theme、9-slice 面板、黄铜按钮四态、系统语言首次检测、手动切换即时生效并写用户偏好。
- [x] **[2.00h]** 自绘 `assets/art/` SVG 与 `assets/shaders/{parchment_grain,liquid_silver,gaslamp_glow,rain_veil}.gdshader`，实现暗紫案卷桌、纸页颗粒、黄铜包角箱、银镜目标、归位光、提灯棋子、HUD 怀表／齿轮／银镜与煤气灯雨丝；编写 `tools/generate_audio.py` 并生成可循环雨夜 BGM 与简单 SFX WAV，写 `CREDITS.md` 登记字体／自绘／生成资源。
- [x] **[1.50h]** 实现 `scenes/app/main.tscn`、`scenes/game/gameplay.tscn`、`scenes/components/board_view.tscn`、`scenes/ui/hud.tscn`、`victory_overlay.tscn` 与控制器／视图脚本：加载 `data/levels/builtin_001.json` 教学关，InputMap 驱动规则；目标与 HUD 即时更新；0.09／0.11 秒 Tween 从当前视觉位置可重定向，快速连续输入不吞键、不双推、不错位，撤销／重开立即取消 Tween；过关显示结案报告、步数、推动数与“重玩”。
- [x] **[1.25h]** 实现可复用的窗口 `--smoke`／`--capture` 路由与 `tools/capture_screenshots.gd`：自动执行固定操作保存初始、推箱中／后、结案与英文样张到 `artifacts/m1/`，生成真实 `docs/art/style_frame.png`；运行导入、全部 headless 测试、真实截图，逐张目检中英数字／裁切／对齐／四态，修复后保存完整输出到 `PROGRESS.md` 并更新任务与提交。

**M1 退出条件：** 教学关可由真实 InputMap 完成走、推、撤销、重开与过关；规则和非法输入测试 0 失败；初始、操作后、结案与 `style_frame.png` 为实际窗口 PNG 且已目检；全部文本走 zh／en key；无角色形象，无旧视觉元素。

## M2 完整流程与持久化（6h）

- [x] **[1.00h]** 实现 `scripts/services/save_service.gd`、`save_schema.gd` 与默认数据：schema v1、三路音量／语言／全屏字段、解锁、完成集合、内置与自定义最佳步数、`.tmp`／`.bak` 原子写、损坏恢复与未来版本保护；存储根可注入。
- [x] **[1.00h]** 编写 `tests/unit/test_save_service.gd`、headless 主场景集成冒烟 `tools/capture_screenshots.gd --smoke`：临时目录往返、只接受更小最佳步数、顺序解锁、重置只清内置进度、截断 JSON、`.bak`、半写临时文件、未来版本、M1 语言迁移；真实物理键验证暂停／重玩／返回与重启恢复。
- [x] **[0.75h]** 实现 `scripts/app/main.gd`、`scripts/services/app_context.gd`、`scripts/ui/splash_screen.gd` 与 `notebook_sheet.gd`：可跳过约 1 秒启动页、统一淡入淡出路由、旧屏禁用、重复请求防护、隔离 CLI 存储与单一持久音频。
- [x] **[0.75h]** 实现 `scripts/ui/main_menu_screen.gd`、`level_select_screen.gd`、`level_card.gd` 与 `data/levels/campaign.json` 三关夹具：开始／继续／重温、动态宽度按钮、设置与编辑器明确禁用、锁定反馈、完成／可玩／封存／最佳步数。
- [x] **[1.00h]** 重做 `hud.tscn`／`hud.gd`／`hud_counter.gd`、新增 `pause_overlay.tscn`、重做 `victory_overlay.tscn`／`gameplay_controller.gd`：HUD 关号／标题／最佳与图标入口、暂停阻断继续重开返回、结算最佳／新纪录、下一关／重玩／返回目录／返回笔记、单一 AudioDirector。
- [x] **[0.75h]** 接通真实通关写最佳与顺序解锁、仅真实通关落盘、重玩同成绩、三夹具完整流程与最终总结；`--smoke` 物理键输出 `M2_SMOKE_OK completed=3 best=[7,3,2]`，真实窗口输出 13 张 M2 截图与 manifest。
- [x] **[0.75h]** 完成组件层留白 token／content margin 修正与中英文长文案复拍；运行导入、41 项自动测试、headless 主场景冒烟、真实窗口截图与文案目检，更新文档并提交实现与证据。

**M2 退出条件：** 从启动到胜利再到下一关的闭环与重启后进度恢复均有自动测试和窗口证据。

## M3 设置与产品化补全（4h）

- [x] **[1.00h]** 完成 M3 字体改版与音频接线：五个 OFL 字体、七类 `UiTheme` 角色 token、旧字体文件与活动引用清理、自定义滑块；Master／Music／SFX 启动应用、0 静音、8 个复用 SFX voices 与单一持久 BGM。
- [x] **[1.00h]** 实现 `scenes/ui/settings_dialog.tscn` 与控制：三滑块即时生效与持久化、全屏 toggle、AUTO／中文／English、带取消／确认的重置层、完成／Esc／B；主菜单与暂停入口启用，焦点回归；单测与 `--smoke-m3` 覆盖。
- [x] **[0.75h]** 扩充 joypad D-pad／左摇杆／A／B／X／Y／Start 到 gameplay 与 ui_* 动作；44 项测试含 AudioAndInput 与 TypographyContract；headless 真事件验证菜单焦点、滑块、阻断、跨层返回及单 AudioDirector 不叠音；M2 通关回归通过。
- [x] **[1.25h]** 运行 960×540、1280×720、1920×1080 × zh／en × 主菜单／设置／选关／HUD／暂停／结算／下一关 42 张，加中英重置确认 2 张；逐张目检并修正英文长标题与札记按钮重叠，重拍最终 44 张、`style_frame.png` 与 M2 四张字体证据，更新文档并提交。

**M3 退出条件：** 主菜单、选关、暂停、设置等完整流程沿用煤气灯案卷主题，中英文与三档分辨率截图通过审图，设置与音频总线测试全绿。

## M4 求解器、30 关与街景装饰（12h）

- [ ] **[2.00h]** 实现 `scripts/core/solvability_solver.gd`、`solver_result.gd`、`solver_heuristics.gd`：静态距离与最小匹配下界、A* 完整状态、父指针路径回溯、步数／推动数并列规则、扩展预算与显式超时，不依赖场景树。
- [ ] **[1.25h]** 实现 `scripts/core/deadlock_detector.gd` 与 `tests/unit/test_solver.gd`：已知最优、可解需绕行、无解、角落／墙线／2×2 死锁、超时分类；人工可核验小关断言最优步数与解重放。
- [ ] **[1.00h]** 完成 `scripts/core/level_codec.gd` 的 JSON 解析／序列化与 `SKB1.` 字符串码、`level_validator.gd` 的结构错误码及对应测试；覆盖 `EDIT-13` 至 `EDIT-15` 的编解码层。
- [ ] **[0.75h]** 定义 `data/levels/campaign.json` 与 `tools/validate_levels.gd`：按清单加载、校验模式、求解、重放解、比对 `reference`、汇总 30 关审计；任一失败退出非零。
- [ ] **[0.75h]** 创作并录入教学与入门关 `builtin_001` 至 `builtin_010`：引入移动、单箱、目标、两箱、简单绕行；填写双语标题、标签、难度和求解结果。
- [ ] **[0.75h]** 创作并录入进阶关 `builtin_011` 至 `builtin_020`：增加障碍、次序、通道与回推；逐关试玩可读性并保持难度非递减。
- [ ] **[0.75h]** 创作并录入挑战关 `builtin_021` 至 `builtin_030`：多箱规划与更紧空间，避免靠重复体量制造难度；补齐参考最优值与可复现题面。
- [ ] **[1.50h]** 按 `ART_DIRECTION.md` 扩展四个难度段的棋盘材质：雨湿鹅卵石／冷石板／拼花木地板／暗紫织纹地板，以及墨线砖墙／铁栏／镶板书架；完成黄铜箱、银纹章、提灯棋子在四主题下的可读性与去色检查。
- [ ] **[1.50h]** 扩展雨夜伦敦童话背景：雨后煤气灯街道、鹅卵石、钟楼教堂、铁桥、屋顶塔楼分层剪影；完善雨丝、雾、煤气灯暖光与液态银动效，保持 60fps 与文字对比。
- [ ] **[1.00h]** 完善翻页、火漆盖印、齿轮旋转、过关放大镜收束与粒子；将案卷主题铺到选关、暂停、设置、结算和编辑器信息区，逐屏截图自检。
- [ ] **[0.75h]** 运行全套求解审计、规则最优解重放与真实窗口逐段选关／街景截图；修正不可解／非最优／难度断层／装饰遮挡，更新文档、30 关证据与美术样张，提交 `feat: add solver-verified campaign and illustrated case world`。

**M4 退出条件：** `campaign.json` 恰有 30 项，审计命令证明全部求解并吻合参考最优步数，选关真实显示 30 张有序卡片。

## M5 自定义关卡编辑器（10h）

- [ ] **[1.50h]** 实现 `scripts/editor/editor_model.gd` 与 `tests/unit/test_editor_model.gd`：空棋盘、六工具叠层规则、玩家唯一、目标与箱／玩家组合、删除、尺寸放大保留／缩小裁剪、4 至 20 边界、快照导出。
- [ ] **[1.50h]** 实现 `scenes/editor/editor.tscn`、`scripts/editor/editor.gd`、`scenes/components/editor_board_view.gd`、`scripts/editor/palette_panel.gd`：工具选择、棋盘渲染、当前格预览、尺寸控件、操作栏、校验与自定义列表布局，支持 960×540 不溢出。
- [ ] **[1.50h]** 接通左键拖拽笔刷、右键拖动删除、快速跨格线段插值、1 至 6 快捷键、尺寸变更确认、脏标记与离开／加载前确认；为指针映射与拖拽线段写模型／组件测试。
- [ ] **[1.50h]** 实现 `scripts/editor/validation_panel.gd` 与异步校验调度：结构错误即时显示并定位；120ms 防抖后台求解、过期结果丢弃；按设计区分 `OK`、阻断错误／死锁／无解、需确认的超时草稿，并完成状态测试。
- [ ] **[1.50h]** 实现 `scripts/services/custom_level_store.gd`、`scripts/editor/custom_level_panel.gd`：UUID、原子保存、列表、加载、确认删除、索引更新与损坏文件提示；集成测试覆盖重启往返与内置进度隔离。
- [ ] **[1.00h]** 把 `GameplayController` 接入 `mode=TRIAL` 并实现编辑器试玩／返回：草稿深拷贝、F5／按钮、试玩徽标、暂停与结算“返回编辑”、不写内置进度、返回后标题／布局／工具／脏状态保持。
- [ ] **[1.00h]** 实现 `scenes/ui/code_dialog.tscn` 与编辑器中导出／导入：`SKB1.` 生成、只读文本框、复制反馈、粘贴导入、逐层错误信息、新 UUID、原草稿保护；完成编解码往返与坏码 UI 测试。
- [ ] **[0.50h]** 把自定义关卡接入选关区：缓存刷新、未验证徽标、启动自定义游玩、临时最佳、删除后刷新；跑编辑器→试玩→保存→选关→通关的集成测试与真实截图，更新文档并提交 `feat: add validated custom level editor`。

**M5 退出条件：** 真实窗口中能从空白绘制一关、校验、试玩、返回、保存、重启加载、删除、导出并在另一个空白草稿导入成功。

## M6 集成、打磨与发布证据（8h）

- [ ] **[1.00h]** 完成产品化收尾：统一转场、目标点亮、过关粒子与音频时机，检查快速连续输入、暂停／设置叠层、切页释放、动画与权威状态对齐；修掉视觉硬伤。
- [ ] **[1.50h]** 扩充并运行端到端自动回归：全流程、64 步撤销、重开、最佳／解锁／重置、损坏存档、30 关审计、编辑器全部状态、字符串码、输入动作与手柄事件映射；修复失败并保留完整输出。
- [ ] **[1.50h]** 完成 `tools/capture_screenshots.gd` 与真实窗口截图套：自动遍历关键页面、三档分辨率、中英文，保存非空 PNG 到 `artifacts/m6/screenshots/` 与 manifest；如窗口异常则贴原始错误并排查，不用探针图替代。
- [ ] **[1.50h]** 人工验收矩阵：逐项对照 `SPEC.md`，检查鼠标／键盘／可用手柄、音效听感、BGM 循环、全屏恢复、安装目录无用户存档污染；记录缺陷、修复再复测。
- [ ] **[1.50h]** 完成 `README.md`、`LICENSE`、`CREDITS.md`：玩法、操作、从零导入运行、测试、截图、编辑器、JSON schema、字符串码、目录、存档、致谢、许可、已知限制；同步 `SPEC/DESIGN/TASKS/PROGRESS`。
- [ ] **[0.75h]** 安装 Godot 4.6 官方匹配的 Windows 导出模板，生成被忽略的 `build/windows/` 成品并实际启动；在全新临时克隆按 README 导入、跑测试、启动，确认没有依赖本机缓存。
- [ ] **[0.25h]** 最终检查 `git status`、提交树、许可证与进度证据，提交 `docs: finalize product polish, evidence and release documentation`；若已授权公开远程，推送并记录最终 URL。

**M6 退出条件：** `SPEC.md` 发布门禁全部有证据关闭，自动测试全绿，真实截图套完成，Windows 导出与干净克隆可运行，工作树干净。

## 风险缓冲（8h，不预分配功能）

- [ ] **[4.00h]** 缓冲块 A：吸收求解器性能、编辑器拖拽／校验、Godot 4.6 兼容或真实渲染问题；只做缺陷修复、回归和证据更新。
- [ ] **[4.00h]** 缓冲块 B：吸收平台导出、字体回退、音频或人工验收发现的问题；若无需使用则保留为提前交付余量。

## 执行纪律

1. 先完成当前里程碑的验证与提交，再开始下一里程碑；任何失败先保留原始报错并复现。
2. 每个任务完成时记录实际命令、退出码、测试汇总、截图或产物路径；不删除失败测试、不放宽断言。
3. 任务估算超出 4 小时就继续拆分；发现实际估算持续偏离预算，立即更新预算表与风险，不静默挤压测试。
4. 结构、输入、关卡格式、存档字段或产品决策变化时，同一次修改同步规格、设计、任务和进度。
