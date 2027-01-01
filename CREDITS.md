# CREDITS：素材、字体与许可

版本：1.2（M1 + M2 + M3 字体改版，2027-01-01）

本项目只使用自绘、程序生成、明确许可的 OFL 字体与 Godot 引擎。M1 至 M3 均没有导入任何 Kenney、OpenGameArt、录音、第三方音乐、第三方 UI 插件或 Windows 系统字体；字体原件与许可全文均在仓库内。M2/M3 的调查笔记页面、活页装订环、矢量操作图标、设置滑块与确认弹层均由项目 GDScript／CanvasItem 原创绘制，不依赖新外部图像。

## 1. 第三方字体

M3 起全部界面由 `UiTheme` 的 display／heading／button／body／note／numeric 角色 token 选字体。M1/M2 的旧英文衬线文件、`.import` 与许可已从工作树移除，未随 M3 打包，也没有任何活动代码引用。

### Grenze Gotisch（英文装饰 display／Logo）

- 文件：`assets/fonts/GrenzeGotisch-Variable.ttf`；用途仅限游戏名、章节标题、大号短结案标题与中文界面的装饰性英文品牌字标 `The Gaslamp Ledger`。
- 版权：Copyright 2020 The Grenze Gotisch Project Authors (https://github.com/Omnibus-Type/Grenze-Gotisch)。
- 许可：SIL Open Font License 1.1；来源 Google Fonts `ofl/grenzegotisch/GrenzeGotisch[wght].ttf`。
- 文件 193,492 字节，SHA-256 `701b299d8dc002a2b4bea2ff0f1272c0e4081a2835914354804565c410d0c637`；`UiTheme` 取 wght 700 Bold。
- 许可原文 `assets/fonts/licenses/GrenzeGotisch-OFL.txt`，SHA-256 `bca29af2c3c9e142d11f523f414902ab8fb9ab8ffa3c34c63b6b72aa4e7d6acc`。
- 选择记录：曾下载评估 UnifrakturMaguntia Book（88,508 字节），其 48px 标题字重偏轻、花体辨识成本更高；按 M3 授权改用更清晰的 Grenze Gotisch Bold，Unifraktur 未进入仓库。

### IM Fell English SC（英文界面标题／按钮／标签）

- 文件：`assets/fonts/IMFellEnglishSC-Regular.ttf`，保留原字体小型大写古印刷风格。
- 版权：Copyright (c) 2010, Igino Marini (mail@iginomarini.com)。
- 许可：SIL Open Font License 1.1；来源 Google Fonts `ofl/imfellenglishsc/IMFeENsc28P.ttf`，仓库内按角色语义重命名。
- 文件 183,932 字节，SHA-256 `102324fb5434bb5da79635342b0ad44c85bbc9e7755067535c9d11464a176b`。
- 许可原文 `assets/fonts/licenses/IMFellEnglishSC-OFL.txt`，SHA-256 `2a3ca501fc4d5efcad9798531e3e06962b1e20c60e464f6cbd6c17630112c773`。

### IM Fell English（英文正文／提示／笔记）

- 文件：`assets/fonts/IMFellEnglish-Regular.ttf`；用于正文、提示、标签小字与札记。真实 960×540 至 1920×1080 截图中保持可读，未启用 Playfair Display／Noto Serif 替代分支。
- 版权：Copyright (c) 2010, Igino Marini (mail@iginomarini.com)。
- 许可：SIL Open Font License 1.1；来源 Google Fonts `ofl/imfellenglish/IMFeENrm28P.ttf`，仓库内按角色语义重命名。
- 文件 194,992 字节，SHA-256 `fe9705bbde51af802719246d4608d08d37bde956ab99d9a590da996a5221a24c`。
- 许可原文 `assets/fonts/licenses/IMFellEnglish-OFL.txt`，SHA-256 `2a3ca501fc4d5efcad9798531e3e06962b1e20c60e464f6cbd6c17630112c773`。

### ZCOOL XiaoWei 站酷小薇体（中文 display／Logo）

- 文件：`assets/fonts/ZCOOLXiaoWei-Regular.ttf`；用于中文游戏名、页面大标题与短章节标题，由 `UiTheme` 应用中文标题 tracking 并用 Noto Serif SC 900 作缺字回退。
- 版权：Copyright 2018 The ZCOOL XiaoWei Project Authors (https://github.com/googlefonts/zcool-xiaowei/)。
- 许可：SIL Open Font License 1.1；来源 Google Fonts `ofl/zcoolxiaowei/ZCOOLXiaoWei-Regular.ttf`。
- 文件 6,313,808 字节，SHA-256 `a42b620140f493db42f741351dfbf343c0936d58588ee8004b8b2a218d997ff1`。
- 许可原文 `assets/fonts/licenses/ZCOOLXiaoWei-OFL.txt`，SHA-256 `a094514ca57cf8f9c5e8d8d1adab5d8cd3a377297ff016f9df2c05b3ecd77f0a`。

### Noto Serif SC

- 文件：`assets/fonts/NotoSerifSC-Variable.ttf`
- 用途：中文正文／按钮／标签／HUD（wght 500 Medium、600 SemiBold），HUD 与计数数字（wght 600），以及 ZCOOL／IM Fell 缺字时的字形回退（最高使用 wght 900）。
- 版权声明：Copyright 2012 Google Inc. All Rights Reserved.
- 许可：SIL Open Font License, Version 1.1。
- 来源：Google Fonts 仓库 `ofl/notoserifsc/NotoSerifSC[wght].ttf`，`https://raw.githubusercontent.com/google/fonts/main/ofl/notoserifsc/NotoSerifSC%5Bwght%5D.ttf`。
- 原文件未改名、未修改字形；字体文件 25,125,512 字节，SHA-256 `050080d9255a86808f2945bffac582b31ef32bc36411ce29563b4961670c66f9`。
- 许可全文：`assets/fonts/licenses/NotoSerifSC-OFL.txt`（OFL 原文 SHA-256 `5e0da210fb04058a8c0087985d2d456b931c2579811a49655721d3cf0c36b6d6`）。

SIL OFL 1.1 允许使用、研究、修改与再分发字体，也允许嵌入游戏或随软件打包；字体本身不得单独出售。各许可要求分发时保留版权声明与许可全文，仓库中已原样保留。M3 授权明确指定这些 OFL 字体入库；未打包任何 Windows 系统字体，也未引入可选 LXGW WenKai。可选的黑色文字体回退分支（Playfair Display／Noto 正文）没有启用，以保持英文正文统一 IM Fell English。

## 2. 自绘 SVG 美术

以下文件全部为本项目在 M1 原创绘制，使用 `docs/ART_DIRECTION.md` 的色板、材质和母题；不含描摹、自动生成的外部图库、第三方图标或人物形象。项目原创素材随项目按根 `LICENSE` 分发。

### 界面与图标 `assets/art/ui/`

- `parchment_page.svg`：双页案卷、磨损边、细金线、书脊的 9-slice 羊皮纸面板。
- `brass_button_normal.svg`、`brass_button_hover.svg`、`brass_button_pressed.svg`、`brass_button_disabled.svg`：黄铜浮雕铭牌四态。
- `pocket_watch.svg`：HUD 步数怀表。
- `gear.svg`：HUD 推动次数、边饰与加载母题。
- `silver_mirror_icon.svg`：HUD 目标进度与银镜母题。
- `magnifying_glass.svg`：提示、结案报告、侦探母题。
- `wax_seal.svg`：结案火漆，文字由运行时本地化后压印。

### 棋盘 `assets/art/board/`

- `floor_cobble.svg`：暗紫与钢灰雨湿鹅卵石。
- `wall_brick.svg`：墨线钢灰砖墙与黄铜铆钉。
- `goal_silver.svg`：液态银纹章／银镜目标。
- `crate_brass.svg`：黄铜包角、铆钉、斜撑与中心机关印的木箱。
- `crate_settled.svg`：银光环、银包角、结案徽记与蜡封的归位箱。
- `player_lantern.svg`：无五官的黄铜提灯棋子。

### 背景 `assets/art/background/`

- `damask_tile.svg`：暗紫桌面与墙面用的低对比鎏金纹样。

## 3. 程序着色器

`assets/shaders/parchment_grain.gdshader`、`liquid_silver.gdshader`、`gaslamp_glow.gdshader`、`rain_veil.gdshader` 为本项目原创 CanvasItem shader，只使用色板常量对应的颜色，不含第三方 shader 代码。

## 4. 程序合成音频

`tools/generate_audio.py` 为本项目原创生成器，只使用 Python 标准库 `wave`、`math`、`struct`、`random`，不读取外部样本、SoundFont 或录音。`assets/audio/generated/` 下 WAV 均由该脚本确定性生成；脚本、参数、输出均可复现。按根 `LICENSE` 分发。

| 文件 | 时长 | 循环 | 用途 | SHA-256 |
| --- | ---: | --- | --- | --- |
| `move.wav` | 0.105s | 否 | 黄铜轻响的步行提示 | `04fe208aeff68087e0e61867b4e127a03650dd5192167e48c066b73729f51b05` |
| `push.wav` | 0.190s | 否 | 齿轮与木箱摩擦低响 | `e2143d1ca2058ba960fa89181dc2438690e88ccdac0a9565dce342f6603c9108` |
| `goal.wav` | 0.460s | 否 | 银液上行泛音 | `27396950f0aa6a6738fce2e215ed8276c337371a26c3220d4f7501021cf0f190` |
| `win.wav` | 1.520s | 否 | 音乐盒结案和弦与蜡封落印 | `97db383221d1f31ef8839b72532ac8046dac247c794fda7d52d6eac2e930b420` |
| `ui.wav` | 0.085s | 否 | 纸页与铭牌轻击 | `cc5bee9d432329e22c0abe596631ba2918832cbb5a66866a97bd4eab1f2dce5b` |
| `error.wav` | 0.220s | 否 | 黄铜闷响止声 | `4fca4a9f00825eecf9e5255172ca854ffdddfc467ec33257c713b34b5dc2857e` |
| `bgm_rain_waltz.wav` | 16.000s | 是 | 雨夜八音盒、慢华尔兹、低音弦乐与细雨环境 | `89cb3ff48144fb64112b5e5df6bcd839f8b279579d8327d46be7bf7919646a69` |

格式：单声道、22,050 Hz、16 位 PCM。循环 BGM 的周期音与音符网格共享 16 秒周期，`AudioDirector` 将其设置为 `LOOP_FORWARD`。

## 5. 引擎、测试与工具

- Godot Engine 4.6 stable official，MIT License，Copyright (c) 2014-present Godot Engine contributors，Copyright (c) 2007-2014 Juan Linietsky, Ariel Manzur。仅作为运行／编辑引擎使用，二进制不提交到源仓库；许可随本机引擎安装目录提供。
- 自动测试运行器 `tests/run_tests.gd`、截图／冒烟驱动 `tools/capture_screenshots.gd`、输入表生成脚本 `tools/setup_input_map.gd` 均为本项目自写，不引入 GUT、gdUnit、pip 包或 npm 包。
- Python 仅用于离线生成本项目原创 WAV；Godot 项目运行时不依赖 Python。

## 6. 外部素材状态

- M1 外部素材：只有上列两款 OFL 字体，没有其他外部图像、音频、字体、关卡、插件或代码。
- M1 CC0 素材：未导入。若后续爸爸决定引入，将在本文件逐项补充作者、来源 URL、原许可、是否修改、用途与文件路径。
- `docs/art/style_frame.png` 与 `artifacts/` 中的截图是真实 Godot 窗口输出，不是第三方图片；`style_frame.png` 作为 M1 审图证据提交，其他本地运行截图不进入源仓库。
- M2 的 `docs/art/style_frame.png` 已随留白与 HUD 组件修复重拍；`docs/evidence/m2/` 的 4 张截图是同一真实游戏窗口输出，仅作公开验证证据，不含用户存档内容。
