# 煤气灯案卷 · The Gaslamp Ledger

Godot 4.6、GDScript、gl_compatibility、Windows x64 首版的推箱子。视觉是维多利亚英伦都市、童话幻想、蒸汽／液态银工业与侦探悬疑；不存在人物立绘、NPC、头像、拟人角色或角色剧情，玩家只是一枚黄铜提灯棋子。

当前完成 **M1 垂直切片 + M2 完整流程与持久化 + M3 字体、设置、音频、手柄与响应式**。M4 正式 30 关／求解器／街景，M5 编辑器，M6 Windows 导出尚未实现。主菜单设置已启用；编辑器仍明确灰显并标 `M5 接入`。

![M3 哥特旧印刷主菜单](docs/evidence/m3/1280x720_en_main_menu.png)

## M3 已交付

### 字体：哥特短标题、旧印刷界面、中文刻本

| 角色 | 字体 | 用途 |
| --- | --- | --- |
| 英文 display／Logo | Grenze Gotisch Bold wght 700，tracking +1 px | 仅游戏名、章节、大号短结案标题与装饰字标 |
| 英文 heading／button | IM Fell English SC Regular，tracking +1 px | 界面标题、按钮、标签、HUD 说明、结算表头 |
| 英文 body／note | IM Fell English Regular，Noto 回退 | 正文、提示、札记、脚注 |
| 中文 display／Logo | ZCOOL XiaoWei Regular，tracking +3 px，Noto Serif SC 900 缺字回退 | 游戏名、章节与页面大标题 |
| 中文 heading／button | Noto Serif SC wght 600 SemiBold | 按钮、卡片标题、标签、HUD 说明 |
| 中文 body／note | Noto Serif SC wght 500 Medium | 正文、提示、札记 |
| numeric | Noto Serif SC wght 600，tracking +1 px | HUD／进度／结算数字，不使用 blackletter |

- 先以真实样张比较 UnifrakturMaguntia Book 与 Grenze Gotisch：前者 48 px 时笔画偏轻、花体辨识成本更高；按授权选 Grenze Gotisch Bold，Unifraktur 不进入仓库。
- IM Fell English 在 15 至 18 px 的矩阵截图中清晰，保留为正文；没有启用 Playfair／Noto 正文替代。
- ZCOOL XiaoWei 用于中文主标题无缺字；Noto Serif SC 500/600 承担其余中文；未启用可选 LXGW WenKai。
- 所有屏幕只调用 `UiTheme.font_display／heading／button／body／note／numeric／brand`，不写字体名或路径。
- 中文启动与主菜单大标题下方保留小号 blackletter 装饰行 `The Gaslamp Ledger`；英文主标题本身就是 blackletter。
- M1/M2 的旧英文衬线字体、`.import`、许可和活动引用已全部移除；仓库不再打包旧字体。
- 按钮左右 content margin 从 32 增至 40 px，让 IM Fell 文字与铆钉留出更清楚的间隙；长英文卡片按实际换行高度自动增高，不再出现标题第二行与状态行相撞。

### 设置、音频与全屏

- 主菜单与暂停页的“设置”均可打开同一模态调查笔记页；编辑器和确认层打开时背后输入全部冻结。
- Master／Music／SFX 三路 HSlider，0.00 至 1.00、步长 0.01、即时显示百分比；线性值转 dB，0 静音并置 -80 dB，非零解除静音。
- `AudioDirector` 全局唯一，BGM 走 Music，8 个复用 SFX voices 全走 SFX；启动从 `save.json` 应用三路音量。
- 全屏按钮即时切换，关闭时恢复进入全屏前的窗口尺寸与位置；字段写 `save.json.settings.fullscreen`，下次启动恢复。
- 语言为 AUTO／中文／English；切换时当前设置、背后菜单与后续页面即时刷新，`save.json.language` 保存 `auto/zh_CN/en`，焦点留在语言控制。
- 重置闯关进度有第二层确认：默认焦点“保留进度”，取消不改数据；确认只清内置 `unlocked_level/completed/best_steps`，保留声音、语言、全屏、`custom_best_steps` 与 `custom_order`。
- Esc／手柄 B 关闭设置或取消确认；关闭后焦点回到打开设置的原按钮。

### 手柄、键盘与鼠标

| 操作 | 键盘／鼠标 | Xbox 语义手柄 |
| --- | --- | --- |
| 移动 | 方向键或 W/A/S/D | D-pad 四向、左摇杆 |
| 菜单焦点 | 方向键、Tab | D-pad、左摇杆 |
| 确认／激活 | Enter／Space、鼠标左键 | A |
| 返回／取消 | Esc | B |
| 暂停／继续 | Esc 或 HUD 图标 | Start／Menu；暂停中 B 也可继续 |
| 撤销 | Z 或按钮 | Y |
| 重开 | R 或按钮 | X |
| 调整音量 | HSlider 获焦后左右方向键 | HSlider 获焦后 D-pad／左摇杆左右 |

InputMap 同时包含键盘物理键与真实 JoypadButton／JoypadMotion 描述；控制器只读取动作名。暂停、结算、设置打开时棋盘输入均被阻断。M3 自动化用真实手柄事件验证菜单焦点、A 打开设置、左右调滑块、Y／X／Start／B 与跨层焦点返回；本机没有实体手柄，触感未做人工验收。

## 继续保留的完整玩法

- 约 1 秒启动页，任意键／确认／鼠标跳过；主菜单开始／继续／重温、选关、设置、退出。
- **M2/M3 仍是 3 个明确标记的阶段夹具**，不宣称正式 30 关。顺序解锁、三关通关、最终全卷总结和返回选关完整可用。
- 新纪录结案报告含关卡标题、本次步数、推动数、最佳、是否新纪录；重玩、返回目录、返回笔记、下一关／最终总结可用。
- 规则真实通关才写进度，撤销或重开可取消未显示的过期结算；最佳只接受更小值，同分显示“未刷新纪录”。
- 统一转场拒绝重复请求、旧屏立即释放；只有一份持久 BGM，不因切页叠音。

## 存档位置、迁移与重置

正常 Windows 运行：

```text
%APPDATA%\Sokoban\save.json
%APPDATA%\Sokoban\save.json.bak
%APPDATA%\Sokoban\save.json.tmp        # 仅写入瞬间
%APPDATA%\Sokoban\save.json.corrupt-*  # 损坏原件归档
```

`schema_version: 1` 包含 `settings`（language、三路 0..1 音量、fullscreen）、`progress`（unlocked_level、连续前缀 completed、同键集 best_steps、custom_best_steps）与 `custom_order`。写入按 `.tmp → .bak → 正式` 原子替换；截断／类型错误会归档原件并尝试 `.bak`，无有效备份回退默认；未来版本只读且不覆盖。M1 `preferences.cfg` 首次一次性迁入 `save.json` 并改名 `.migrated`，之后 save 为唯一来源。

设置页内重置有确认层。另保留显式维护命令：

```powershell
$godot = 'C:\Tools\Godot\4.6-stable\Godot_v4.6-stable_win64_console.exe'
& $godot --headless --path . --script res://tools/reset_progress.gd
```

它只清内置进度，保留设置与自定义数据，输出 `RESET_OK`。完全恢复首次启动可移走 `save.json` 与 `.bak`。测试全部使用 `%TEMP%\sokoban_m2_tests` 或隔离的 `%TEMP%\sokoban_cli_runtime_<pid>`，不会触碰真实用户存档。

## 导入、运行与构建检查

要求 Windows 10／11 x64、Godot 4.6 stable；生成／校验音频需 Python 3.10+，运行游戏不依赖 Python。

```powershell
$godot = 'C:\Tools\Godot\4.6-stable\Godot_v4.6-stable_win64_console.exe'
& $godot --headless --path . --import
& $godot --path . --windowed
& $godot --path . --windowed -- --locale=zh_CN
& $godot --path . --windowed -- --locale=en
```

也可在 Godot 4.6 编辑器导入 `project.godot` 后按 F5。`--locale=` 是本次运行覆盖，不持久化；正常界面在设置中改语言。

## 自动化测试、冒烟与全屏实测

```powershell
# 44 tests / 1,447 assertions；失败非零退出并给详情
& $godot --headless --path . --script res://tests/run_tests.gd

# M3：设置、滑块、静音、全屏字段、语言、重置确认、手柄、焦点、单 AudioDirector
& $godot --headless --path . -- --smoke-m3

# M2 完整流程回归
& $godot --headless --path . -- --smoke --locale=zh_CN
& $godot --headless --path . -- --smoke --smoke-locale-toggle

# M2 通关冒烟与 HUD 语言按钮跨进程持久化
python tools/generate_audio.py --verify

# 真实窗口 fullscreen → windowed → 原尺寸恢复
& $godot --path . --windowed --resolution 1280x720 --position 40,40 -- --verify-fullscreen
```

M3 测试套件：规则、64 步撤销、存档原子写／损坏恢复／未来版本／迁移、重置只清内置、三总线线性值与静音、固定播放器与路由、Joypad 事件映射、字体文件/OFL/角色 token/字重/tracking/无旧字体、spacing/按钮 padding≥40/上下14、全部界面翻译键。M3 headless 冒烟验证真实手柄事件驱动菜单焦点、设置 A 确认、D-pad 调 Master 滑块、Music/SFX 值、0 静音、全屏 ON/OFF 字段、English 即时刷新与焦点保持、取消／确认重置、跨层 B、唯一 BGM/SFX 实例。

## 真实窗口 44 张 M3 矩阵

```powershell
& $godot --path . --windowed --resolution 1280x720 --position 40,40 -- --capture-m3=artifacts/m3/screens
```

真实 RTX 4060／OpenGL Compatibility 窗口依次设为 **960×540、1280×720、1920×1080**，每档切换 **zh_CN、en**，保存以下 7 页共 42 张，另在 1280×720 保存中英重置确认共 2 张：

`main_menu`、`settings`、`level_select`、`gameplay_hud`、`pause`、`victory`、`next_level`。

文件名格式 `WxH_locale_page.png`；`artifacts/m3/screens/manifest.json` 含 44 张实际尺寸、字节数、SHA-256、引擎、渲染器与矩阵定义。全部截图实际打开检查；过程中修复了 IM Fell 英文长标题与状态重叠、英文札记第三按钮越出控制坞、设置提示对比偏低，随后整矩阵重拍。最终 44 张均无缺字、裁切、溢出、贴边或装饰压字。

公开仓库入库 6 张代表图：

- [960×540 中文主菜单](docs/evidence/m3/960x540_zh_CN_main_menu.png)：最小分辨率、ZCOOL XiaoWei 与中文品牌黑色文字标。
- [1280×720 英文主菜单](docs/evidence/m3/1280x720_en_main_menu.png)：Grenze Gotisch、IM Fell English SC／English、数字角色。
- [1280×720 英文设置](docs/evidence/m3/1280x720_en_settings.png)：三滑块、全屏、语言、重置入口。
- [1280×720 英文游戏 HUD](docs/evidence/m3/1280x720_en_gameplay_hud.png)：旧印刷 HUD、札记、自动宽度按钮。
- [1920×1080 中文暂停](docs/evidence/m3/1920x1080_zh_CN_pause.png)：高清缩放、设置入口与焦点。
- [1920×1080 英文结算](docs/evidence/m3/1920x1080_en_victory.png)：Grenze Gotisch 短标题、IM Fell 标签、Noto 数字。

M2 公开证据 4 张已用新字体在同一界面／同一进度重拍覆盖：

- [启动](docs/evidence/m2/splash_zh.png)
- [主菜单](docs/evidence/m2/main_menu_zh.png)
- [选关进度](docs/evidence/m2/select_progress_zh.png)
- [新纪录结案](docs/evidence/m2/victory_record_zh.png)

`docs/art/style_frame.png` 也以角色 token、新 HUD／按钮／报告重拍；旧字体不出现在任何当前证据图中。

## 程序生成音频与重拍样张

```powershell
python tools/generate_audio.py
python tools/generate_audio.py --verify
& $godot --path . --windowed --resolution 1280x720 --position 40,40 -- --style-frame=docs/art/style_frame.png --locale=zh_CN
```

6 个合成 SFX 与 16 秒循环雨夜 BGM 位于 `assets/audio/generated/`，`--verify` 逐样本重算并输出 SHA-256；无外部录音或 SoundFont。

## 目录说明

```text
project.godot               1280×720 基准、gl_compatibility、键盘+Joypad InputMap、Autoload
data/levels/                M2/M3 三关夹具与 fixture 标记
locale/translations.csv     中英全部界面与 M3 设置／提示 key
assets/theme/               色板、spacing、40/14 按钮 padding、五字体路径
assets/fonts/               GrenzeGotisch／IMFellEnglishSC／IMFellEnglish／ZCOOLXiaoWei／NotoSerifSC 及 OFL
assets/art, shaders, audio  自绘 SVG、CanvasItem shader、生成 WAV
scripts/services/           SaveService、LevelCatalog、AppContext、Localization、AudioDirector
scripts/ui/                 UiTheme 角色 token、NotebookSheet、菜单／选关／HUD／暂停／结算／SettingsDialog
scripts/presentation/       BoardView、GameplayController（暂停／结算阻断与手柄动作）
scripts/app/main.gd         路由、转场、设置模态与焦点归还
tests/                      rule／save／audio／input／typography／project contract
tools/                      M2/M3 冒烟与矩阵截图、输入图生成、音频生成、重置
docs/art, docs/evidence     M3 样张与 M2/M3 入库证据
artifacts/                  被忽略的本地完整矩阵、日志与探针
```

## 许可与致谢

- 原创代码、SVG、Shader、程序音频：MIT，见 [LICENSE](LICENSE)。
- 五款字体均 SIL OFL 1.1，版权、来源 URL、字节数、SHA-256 与完整许可路径逐项见 [CREDITS.md](CREDITS.md)；许可原文在 `assets/fonts/licenses/`。
- 公开仓库：`https://github.com/Gaoza1/sokoban-godot`。
