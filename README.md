# 煤气灯案卷 · The Gaslamp Ledger

Godot 4.6、GDScript、gl_compatibility、Windows x64 首版的推箱子。视觉是维多利亚英伦都市、童话幻想、蒸汽／液态银工业与侦探悬疑；所有人物性形象均不存在，玩家只是一枚黄铜提灯棋子。

当前完成 **M1 垂直切片 + M2 完整流程与持久化**。M3 设置、M4 正式 30 关／求解器／街景、M5 编辑器、M6 导出尚未实现。设置与编辑器在主菜单明确灰显并标出接入里程碑，不是点了无反应的按钮。

## M2 已交付

- 约 1 秒启动画面，含标题、装订页、放大镜、齿轮、火漆与加载状态；任意键、确认键或鼠标可跳过。
- 主菜单：按存档动态显示开始、继续或重温；可进选关或退出。设置标 `M3 接入`，编辑器标 `M5 接入`，两者禁用。
- 选关：**3 个 M2 阶段夹具**，中文／英文标题、序号、封存／待调查／锁定状态与最佳步数。夹具不是正式 30 关，`campaign.json` 与关卡 JSON 均标记 `fixture: true`，M4 整体替换。
- 三关流程：原教学关《煤气灯下的第一份案卷》、夹具《雾桥下的回声》《钟楼上的最后一页》；顺序解锁、下一关、最终全卷总结。
- 游戏内重新设计的案卷 HUD：关号、可换行长标题、怀表步数、齿轮推动、银镜归位、最佳步数、暂停／撤销／重开图标按钮；札记页底部自动测宽的撤销／重开／语言按钮。
- 暂停遮罩：Esc 或 HUD 打开，期间方向、撤销、重开全部被拦截；继续、重开、返回主菜单可用，设置保持禁用标 M3；再次 Esc 回到同一棋盘状态。
- 结案报告：等推动动画结束才显示；含关卡标题、本次步数、推动数、最佳步数与“新纪录／未刷新纪录”；下一关、重玩、返回目录、返回笔记全部真实可用。
- 规则真实通关才调用 `SaveService.record_completion()`；撤销或重开可取消尚未显示的过期结算。最佳只接受更小值，重复同成绩显示“未刷新纪录”。
- 统一页面淡出 0.11 秒、淡入 0.13 秒；转场期间重复请求被拒绝，旧屏立即禁用并释放；全局仅一个持久音频播放器，不因切页叠音。
- M1 组件统一修复留白：全局 spacing token `4/8/16/24/32`，按钮 content margin 左右 32、上下 14，焦点仅细金线；羊皮纸 HUD 计数框、札记长标题、按钮和结案报告已按中英文最长文案复拍。

![M2 调查笔记主菜单](docs/evidence/m2/main_menu_zh.png)

## 存档位置与规则

Windows 正常运行：

```text
%APPDATA%\Sokoban\save.json
%APPDATA%\Sokoban\save.json.bak
%APPDATA%\Sokoban\save.json.tmp        # 仅在写入瞬间出现
%APPDATA%\Sokoban\save.json.corrupt-*  # 原件损坏时保留
```

`save.json` schema_version 1 含 `settings`、`progress`、`custom_order`：

- 设置：`language` 为 `auto/zh_CN/en`，主／音乐／音效音量 0..1，`fullscreen`。M2 已实现数据存取与实际语言切换；设置控件、音量及全屏应用在 M3 接入。
- 进度：`unlocked_level`、连续前缀 `completed`、同键集 `best_steps`、独立 `custom_best_steps`。
- 每次保存：完整候选校验 → 写 `save.json.tmp` → flush 并关文件 → 旧正式改名为 `.bak` → `.tmp` 原子替换正式。
- 正式文件截断、缺字段或类型错误：原字节改名 `save.json.corrupt-<毫秒>`，尝试有效 `.bak` 并写回正式；无有效备份回退默认。主菜单显示非阻断本地化提示。
- 半写 `.tmp` 是未提交文件，不覆盖有效正式存档；下一次保存会替换它。
- schema_version > 1：只读安全模式，原文件不改名、不覆盖、不创建备份，写入操作拒绝，主菜单提示。
- 归档／恢复规则与完整设计见 [docs/DESIGN.md](docs/DESIGN.md) §7。

### M1 语言偏好迁移

M1 `%APPDATA%\Sokoban\preferences.cfg` 的 `[locale] selected` 是旧来源。M2 首次没有有效新存档时，把合法的 `zh_CN/en` 一次性写入 `save.json.settings.language`，再把旧文件改名 `preferences.cfg.migrated`。已有有效 `save.json` 永远是唯一权威；即使旧文件被重新放回，也只归档，不覆盖新选择。`LocalizationService` 不再直接读写旧 cfg。

测试与 CI 使用可注入临时根，不触碰真实 `%APPDATA%\Sokoban`。`--smoke`、`--capture=`、`--style-frame=` 自动使用并清理 `%TEMP%\sokoban_cli_runtime_<pid>`；显式 `--save-root=<绝对目录>` 可指定隔离目录。

### 重置闯关进度

设置页中的重置确认按钮属于 M3；M2 已提供同一 `SaveService.reset_progress()` 逻辑与显式维护命令。先关闭游戏，再在仓库根执行：

```powershell
$godot = 'C:\Tools\Godot\4.6-stable\Godot_v4.6-stable_win64_console.exe'
& $godot --headless --path . --script res://tools/reset_progress.gd
```

它只清空内置 `unlocked_level/completed/best_steps`，保留 settings、custom_best_steps 与 custom_order；成功输出 `RESET_OK`。该命令只在明确手动运行时写入真实用户目录。

完全恢复首次启动可移走整个 `%APPDATA%\Sokoban\save.json` 及 `.bak`；不要删仓库文件。测试查看隔离结果可加：

```powershell
& $godot --headless --path . --script res://tools/reset_progress.gd -- --save-root=C:/Temp/sokoban-reset-test
```

## 操作

| 操作 | 键盘／鼠标 |
| --- | --- |
| 移动 | 方向键或 W／A／S／D |
| 撤销 | Z 或札记／HUD 撤销按钮 |
| 重开 | R 或札记／HUD 重开按钮；暂停时也可点重开 |
| 暂停／继续 | Esc 或 HUD 暂停图标；暂停中再按 Esc 继续 |
| 切换语言 | 游戏内札记底部的 `EN`／`中文` 按钮；切换即时并写入 `save.json` |
| 菜单／卡片／结案按钮 | 鼠标左键；Tab／Shift+Tab 移动焦点，Enter／Space 确认 |

按钮文字最小宽度由字体测量与 content margin 自动决定；HUD 的三个操作按钮是自绘矢量图标加本地化 tooltip，不在窄按钮中强塞文字。

## 导入与运行

要求 Windows 10／11 x64、Godot 4.6 stable；生成／校验音频需 Python 3.10+，运行游戏不需要 Python。

```powershell
$godot = 'C:\Tools\Godot\4.6-stable\Godot_v4.6-stable_win64_console.exe'

# 首次导入字体、SVG、Shader、WAV、CSV 翻译
& $godot --headless --path . --import

# 正常窗口运行；不带 locale 时由存档决定，初始 auto 跟系统语言
& $godot --path . --windowed

# 仅本次运行覆盖语言，不写偏好
& $godot --path . --windowed -- --locale=zh_CN
& $godot --path . --windowed -- --locale=en
```

也可打开 Godot 4.6，导入根目录 `project.godot`，按 F5 运行 `scenes/app/main.tscn`。

## 自动测试与 headless 主场景冒烟

### 1. 自建 GDScript 测试运行器

```powershell
& $godot --headless --path . --script res://tests/run_tests.gd
```

M2 最终结果：**41 tests passed，0 failed，1,236 assertions passed，0 failed**，退出码 0。任何失败会输出 `[FAIL]`／`[ASSERTION FAILED]`／`[FAILURE DETAILS]` 并退出 1。

覆盖：

- 规则：非法 JSON／尺寸／字符／玩家数／箱目标数、撞墙、单箱、防双箱、箱前墙、目标、胜利、计数、64 步撤销逐状态、空撤销、分支、重开。
- 存档：schema／默认数据、设置往返、更小最佳、顺序解锁、重置保留设置与自定义、截断 JSON 归档、`.bak` 恢复、半写 `.tmp` 忽略、未来版本只读、M1 `preferences.cfg` 一次迁移与归档。
- 工程：23 色 token、两款 OFL 字体与原文、7 个 WAV、17 个 SVG、4 个 Shader、全局按钮四态、InputMap、所有界面 key 双语非空、无硬编码 Label 文案、旧配色无回流、spacing token 与组件 content margin 下限。

### 2. 主场景完整流程冒烟

```powershell
& $godot --headless --path . -- --smoke --locale=zh_CN
```

它实际启动 Main 与 splash，等待约 1 秒自动进入菜单，使用 `InputEventKey` 物理键和真实按钮 `pressed` 信号走：

```text
启动 → 主菜单开始 → 第 1 关 → S → Esc 暂停 → 暂停中 A/Z/R/S 均不改状态 → Esc 恢复
→ 暂停重开 → 再次暂停 → 返回主菜单 → 继续 → 第 1 关 7 步通关
→ 新纪录 → 重玩 7 步同成绩保持纪录 → 结算返回目录（封存/可玩/锁定）
→ 点击已解锁第 2 关 → 3 步通关 → 结算返回主菜单 → 继续加载第 3 关
→ 2 步通关 → 全卷总结 → 返回目录 → 返回主菜单显示“重温案卷”
→ 转场重复请求被拒绝 → 新 SaveService 从同一隔离磁盘恢复 [7,3,2]
```

成功打印 `M2_SMOKE_OK route=level_select completed=3 best=[7,3,2] transitions=...`，退出码 0，无 ObjectDB 泄漏。

验证可见语言按钮即时切换与保存：

```powershell
& $godot --headless --path . -- --smoke --smoke-locale-toggle
```

输出含 `M2_LOCALE_PERSIST before=zh_CN after=en path=.../save.json`。不能同时传 `--locale=`，否则按设计使用不落盘的临时覆盖。

## 真实窗口 M2 截图

```powershell
& $godot --path . --windowed --resolution 1280x720 --position 40,40 -- --capture=artifacts/m2/screens --locale=zh_CN
```

真实 RTX 4060／OpenGL Compatibility 窗口输出 13 张 PNG 与 `artifacts/m2/screens/manifest.json`：

| 文件 | 内容 |
| --- | --- |
| `01_splash_zh.png` | 中文启动页 |
| `02_main_menu_zh.png` / `03_main_menu_en.png` | 中英调查笔记主菜单，禁用项与焦点 |
| `04_select_initial_zh.png` | 首次选关：第 1 关可玩，2／3 锁定 |
| `05_select_locked_feedback_zh.png` | 点击锁卡后的非阻断红字反馈 |
| `06_pause_zh.png` | 暂停页、底层 2 步／2 推状态被遮罩冻结 |
| `07_victory_record_zh.png` / `08_victory_record_en.png` | 中英新纪录结案报告 |
| `09_next_level_zh.png` / `10_next_level_en.png` | 第 2 关初始 HUD／棋盘 |
| `11_level3_hud_en.png` | 最长英文标题在中英组件内的换行检查 |
| `12_select_progress_zh.png` / `13_select_progress_en.png` | 已完成＋最佳 7、下一关可玩、最终关锁定 |

`artifacts/` 被 Git 忽略。为公开仓库留存 4 张关键图：

- [启动画面](docs/evidence/m2/splash_zh.png)
- [中文主菜单](docs/evidence/m2/main_menu_zh.png)
- [选关进度](docs/evidence/m2/select_progress_zh.png)
- [新纪录结案报告](docs/evidence/m2/victory_record_zh.png)

四张均已实际打开目检：中文、英文、数字无缺字或裁切；标题、按钮、HUD、卡片、暂停与报告均有明确内边距；装订环、放大镜、齿轮、蜡封不压文字；焦点用细鎏金线；HUD 不遮棋盘；最长英文标题换行后不与提示标题重叠。

重拍 M2 更新后的视觉样张：

```powershell
& $godot --path . --windowed --resolution 1280x720 --position 40,40 -- --style-frame=docs/art/style_frame.png --locale=zh_CN
```

## 程序生成音频

```powershell
python tools/generate_audio.py
python tools/generate_audio.py --verify
```

6 个程序合成 SFX 与 16 秒循环雨夜八音盒／华尔兹／大提琴低音／细雨 BGM，位于 `assets/audio/generated/`。`--verify` 逐样本重算对比并输出 SHA-256；无外部录音或 SoundFont。`AppContext` 只创建一个 `AudioDirector`，所有页面与结算共用。

## 目录说明

```text
project.godot               入口、1280×720、gl_compatibility、7 个 InputMap 动作、3 个 Autoload
data/levels/                M2 三关夹具 JSON 与标记 fixture 的 campaign.json
locale/translations.csv     中英界面、卡片、暂停、结算、提示全部 key
assets/theme/               调色板、spacing token、动效常量
assets/fonts/               Cinzel、Noto Serif SC 及 OFL 原文
assets/art/                 自绘 SVG：棋盘、UI、纹样
assets/shaders/             羊皮纸、液态银、煤气灯、雨丝 CanvasItem shader
assets/audio/generated/     生成 WAV
scripts/services/           SaveService、SaveSchema、LevelCatalog、AppContext、Localization、AudioDirector
scripts/ui/                 NotebookSheet、Splash、MainMenu、LevelCard、LevelSelect、Hud、Pause、Victory、StyleFrame
scripts/presentation/       BoardView、GameplayController
scripts/app/main.gd         主路由、淡入淡出、旧屏释放、重复请求防护
scenes/                     app／game／ui／components 场景
tests/                      自建运行器、状态规则、SaveService、项目契约
tools/                      M2 冒烟／截图驱动、音频生成、InputMap 配置、重置进度
docs/                       SPEC、DESIGN、ART_DIRECTION、TASKS、PROGRESS、样张与 M2 证据
artifacts/                  被忽略的本地日志与完整截图套
```

## 许可与致谢

- 项目原创代码、SVG 与程序音频：MIT，见 [LICENSE](LICENSE)。
- Cinzel、Noto Serif SC：SIL OFL 1.1；完整许可在 `assets/fonts/licenses/`。
- 逐项来源、哈希、用途与许可见 [CREDITS.md](CREDITS.md)。
- 公开仓库：`https://github.com/Gaoza1/sokoban-godot`。
