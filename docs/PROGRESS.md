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
