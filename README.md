# 煤气灯案卷 · The Gaslamp Ledger

一个以维多利亚时代英伦都市、童话幻想、蒸汽／液态银工业和侦探悬疑为视觉方向的推箱子游戏。项目使用 **Godot 4.6 stable official · GDScript · gl_compatibility**，首版目标 Windows x64。

当前仓库处于 **M1 垂直切片**：一条可玩的教学关、确定性规则内核、64 步以上撤销、重开、中英即时本地化、OFL 字体、自绘 SVG／Shader、程序生成 WAV 音效与循环 BGM、真实窗口截图和风格样张。选关、正式存档、30 关求解器与关卡编辑器按计划留给 M2 至 M5，当前没有伪装成已完成。

![煤气灯案卷 M1 美术方向样张](docs/art/style_frame.png)

样张由真实游戏窗口渲染，包含色板、Cinzel／Noto Serif SC 字体、羊皮纸面板、黄铜按钮四态、棋盘材质、HUD 与火漆结案章。**该样张等待爸爸确认后才进入 M4 的大型街景装饰铺设。**

## 当前可玩内容

- 内置教学关 `data/levels/builtin_001.json`：《煤气灯下的第一份案卷 / The First Case by Gaslight》。
- 两个黄铜机关箱、两枚银镜纹章，其中一枚初始已归位，另一枚需推动三次；固定解共 7 步、3 次推动。
- 玩家是黄铜提灯棋子，不存在人物立绘、NPC、头像、拟人角色或角色剧情。
- HUD 以怀表显示步数、齿轮显示推动次数、银镜显示归位进度。
- 所有界面文字均从 `locale/translations.csv` 的 zh_CN／en key 取得；无写死正文。
- 首次按系统语言选择；HUD 右侧黄铜按钮即时切换并写入 `%APPDATA%\Sokoban\preferences.cfg`。命令行 `--locale=zh_CN` 或 `--locale=en` 可做不改用户偏好的运行覆盖。
- 规则状态立即更新，视觉 Tween 约 0.08 至 0.11 秒；快速输入从当前视觉位置重定向，撤销与重开取消 Tween 并同步回权威状态。

## 操作

| 操作 | 键盘 |
| --- | --- |
| 上／下／左／右移动 | 方向键或 W／S／A／D |
| 撤销一步 | Z |
| 立即重开 | R |
| 操作黄铜按钮 | 鼠标左键；Tab 聚焦后 Enter／Space |
| 切换语言 | HUD 右侧语言铭牌 |
| 退出当前窗口 | Alt+F4（M1 尚无主菜单退出按钮） |

移动、撤销、重开都从 `project.godot` 的 InputMap 以动作名读取，`GameplayController` 不含硬编码键码。

## 环境要求

- Windows 10／11 x64。
- 本机 Godot：`C:\Tools\Godot\4.6-stable\Godot_v4.6-stable_win64_console.exe`。
- 从编辑器运行：打开 Godot 4.6，导入根目录 `project.godot`，按 F5 运行主场景 `scenes/app/main.tscn`。
- 生成／验证音频需要 Python 3.10+；仅运行游戏不需要 Python。
- 不依赖 GUT、gdUnit、pip 包、Node 包或 Windows 系统字体。

以下 PowerShell 命令都在仓库根执行；其他机器可把 `$godot` 换成自己的 Godot 4.6 控制台路径。

## 从零导入与运行

```powershell
$godot = 'C:\Tools\Godot\4.6-stable\Godot_v4.6-stable_win64_console.exe'

# 首次导入字体、SVG、Shader、WAV 与翻译资源
& $godot --headless --path . --import

# 真实窗口正常运行；可临时指定语言
& $godot --path . --windowed -- --locale=zh_CN
& $godot --path . --windowed -- --locale=en
```

`--locale` 放在 `--` 之后，是游戏脚本收到的用户参数；不写入用户偏好。点击 HUD 语言按钮才会持久化手动选择。

## 自动测试与冒烟

### 1. 自建 GDScript headless 测试

```powershell
& $godot --headless --path . --script res://tests/run_tests.gd
```

- 任何断言或测试失败时退出码为 1，并输出 `[FAIL]`、`[ASSERTION FAILED]`、`[FAILURE DETAILS]`；全通过退出 0。
- 覆盖非法关卡 JSON／尺寸／字符／玩家数／箱目标数、墙、单箱推动、双箱阻挡、箱前墙、目标、过关、计数、连续 64 步撤销逐状态还原、空撤销、分支、重开、InputMap、调色板常量、OFL 文件、WAV 时长、Shader、主题四态、本地化 key 完整性与硬编码文本扫描。
- M1 最终结果：31 个测试、0 失败、816 个断言、0 失败。

### 2. Headless 场景冒烟

```powershell
& $godot --headless --path . -- --smoke --locale=zh_CN
```

冒烟用真实物理键事件 `S → Z → S S A W D → R → S S A W D S ArrowDown` 驱动 InputMap：证明推动动画期间逻辑立即更新、Z 可打断动画并恢复计数、R 清空历史、最终 7 步 3 推过关、结案面板出现、全部 WAV 已加载。成功打印 `SMOKE_OK` 并退出 0。

验证语言按钮即时切换与跨进程持久化：

```powershell
& $godot --headless --path . -- --smoke --smoke-locale-toggle
& $godot --headless --path . -- --smoke
```

第一次切换并写出 `%APPDATA%\Sokoban\preferences.cfg`，第二次新进程恢复手动选择。若只想保留自动系统语言，可删除该用户偏好文件；它不属于仓库。

### 3. 真实窗口截图套件

```powershell
& $godot --path . --windowed --resolution 1280x720 --position 40,40 -- --capture=artifacts/m1/screens --locale=zh_CN
```

驱动会等待真实渲染帧，用 `get_viewport().get_texture().get_image().save_png()` 保存：

- `01_initial_zh.png`：初始中文界面，0 步 / 0 推 / 1⁄2 归位。
- `02_initial_en.png`：点击逻辑等价的即时英文切换，未重启场景。
- `03_progress_zh.png`：固定操作 `S S A W D` 后，5 步 / 2 推 / 1⁄2 归位。
- `04_victory_zh.png`：`S ArrowDown` 完成结案，7 步 / 3 推 / 2⁄2 归位与火漆报告。
- `05_victory_en.png`：结案状态即时切到英文。
- `manifest.json`：引擎、渲染器、窗口尺寸、每张 PNG 尺寸／字节数／SHA-256。

`artifacts/` 被 `.gitignore` 忽略，是本地验证证据，不会混入公开源提交。

### 4. 重拍视觉样张

```powershell
& $godot --path . --windowed --resolution 1280x720 --position 40,40 -- --style-frame=docs/art/style_frame.png --locale=zh_CN
```

同一实时控件组合也支持 `--locale=en` 输出英文样张到 `artifacts/m1/screens/style_frame_en.png`。样张脚本只读取真实引擎视口，不调用图像生成模型或离线拼图库。

## 程序生成音频

```powershell
python tools/generate_audio.py
python tools/generate_audio.py --verify
```

- 七个 WAV 位于 `assets/audio/generated/`：`move`、`push`、`goal`、`win`、`ui`、`error` 与 16 秒可循环 `bgm_rain_waltz`。
- 单声道、22,050 Hz、16 位 PCM；无外部样本、录音或 SoundFont。
- `--verify` 在内存中重算 PCM 并逐样本对比现有文件，同时输出时长、循环标记与 SHA-256；哈希登记于 `CREDITS.md`。

## 关卡 JSON 与目录

M1 教学关是 schema v1：

```json
{
  "schema_version": 1,
  "id": "builtin_001",
  "title": {"zh_CN": "煤气灯下的第一份案卷", "en": "The First Case by Gaslight"},
  "width": 10,
  "height": 8,
  "art_theme": "rain_square",
  "rows": ["##########", "#___#@___#", "…"]
}
```

- 行宽必须等于 `width`、行数等于 `height`，两者范围 4 至 20。
- 允许字符：`#` 墙、`_` 地板、`.` 目标、`$` 箱子、`*` 目标上的箱子、`@` 玩家、`+` 目标上的玩家、空格为不可进入的界外。
- 必须恰好 1 个玩家、至少 1 个箱且箱数等于目标数；已经通关的初始局面被拒绝。
- 非法 JSON、根类型、字段类型、尺寸、行列、未知字符均返回稳定 `ERR_*` 码。
- 完整视觉规则见 [docs/ART_DIRECTION.md](docs/ART_DIRECTION.md)，技术规格见 [docs/SPEC.md](docs/SPEC.md) 与 [docs/DESIGN.md](docs/DESIGN.md)。

## 目录说明

```text
project.godot              Godot 4.6 入口、1280×720、gl_compatibility、InputMap
data/levels/               M1 教学关 JSON
locale/translations.csv    中英翻译键、正文与字体样张文本
assets/theme/              唯一调色板、动效与资源常量
assets/fonts/              Cinzel、Noto Serif SC 及 OFL 原文
assets/art/                自绘 SVG：棋盘、UI、背景纹样
assets/shaders/            羊皮纸、液态银、煤气灯、雨丝 CanvasItem shader
assets/audio/generated/    脚本生成的 WAV
scripts/core/              不依赖场景树的规则、状态、会话、解析
scripts/services/          本地化、音频、启动装配
scripts/presentation/      棋盘视图与玩法控制器
scripts/ui/                主题、HUD、案卷面板、结案层、样张
scenes/                    app、game、components、ui 场景
tests/                     自建运行器、单元与项目契约测试
tools/                     音频生成、输入表生成、截图／冒烟驱动
docs/                      规格、设计、任务、进度、美术规范、样张
artifacts/                 本地验证输出，Git 忽略
```

## 许可与致谢

- 项目代码与原创美术／音频：MIT，见 [LICENSE](LICENSE)。
- Cinzel 与 Noto Serif SC：SIL OFL 1.1，原许可在 `assets/fonts/licenses/`。
- 完整来源、哈希与逐项素材说明见 [CREDITS.md](CREDITS.md)。
- 当前公共仓库：`https://github.com/Gaoza1/sokoban-godot`。
