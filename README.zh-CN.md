# MacSideKeyMacro

[English](README.md) | [简体中文](README.zh-CN.md) | [繁體中文](README.zh-TW.md)

<p align="center"><img src="Resources/AppIcon.svg" width="128" alt="App icon"></p>

**按住鼠标侧键就自动执行的鼠标 + 键盘宏工具（macOS）。**

它的脚本语法**完全兼容 Windows 上的 X-Mouse Button Control（XMBC）** 的「Simulated Keystrokes（模拟按键）」写法，所以你在 XMBC 里写好的脚本可以原样粘贴过来直接用；如果你没见过 XMBC，也没关系 —— 只要把这段脚本当成一种「宏指令文本」照抄即可，下面是完整语法说明。

| 场景 | 说明 |
| --- | --- |
| 游戏连招 / 自动化操作 | 按住侧键循环执行，松开立刻停 |
| 从 Windows 迁移过来的宏脚本 | XMBC 脚本语法 1:1 兼容，直接粘贴 |
| 反复点按 / 组合键序列 | 脚本里写清每一次按下、抬起和毫秒级等待 |

## 特性

- **侧键触发**：默认「按住循环，松开停止」，松开瞬间中止并释放所有按键/鼠标键
  - 另可选：按一次执行一次 / 按住循环，松开跑完这一遍 / 点击切换（按一下开始，再按一下停止）
  - 「点击切换」适合侧键只发短促点击、没有按住状态的鼠标（例如 Logitech LIFT）
- 可选侧键：按钮4（侧键1）、按钮5（侧键2）、两者都可、任意额外鼠标键，或点「学习侧键」后按一下你想用的键自动绑定（适配不同鼠标把侧键映射到不同编号的情况）；可选是否拦截侧键事件
- 触发卡片会实时显示「最近检测到的鼠标按钮」，方便确认新鼠标的侧键编号
- **脚本库**：支持多条脚本 —— 新建 / 复制 / 删除（带确认）/ 重命名，用下拉框切换
  - 编辑自动保存（防抖 0.35 秒），也可 Cmd+S 立即保存；重启后保留
  - 旧版单脚本配置会自动迁移成「默认脚本」
- **多语言界面**：简体中文 / 繁體中文 / English，默认跟随系统，可在「设置 → 语言」随时切换
- 实时解析并显示事件数与总时长，语法错误会直接标红提示
- 默认按住时长可调（未写 `{HOLDMS}` 时的按下持续时间）
- 手动「运行一次 / 停止」（Cmd+Enter）用于调时序

## 语言

「设置」卡片里的「语言」有四个选项：

| 选项 | 说明 |
| --- | --- |
| 跟随系统 / Follow System | 默认，按系统首选语言自动选择：`zh-Hant`/`zh-TW`/`zh-HK` → 繁中，其他 `zh` → 简中，其余 → English |
| 简体中文 | 强制简中 |
| 繁體中文 | 强制繁中 |
| English | 强制英文 |

切换立即生效（整窗重绘），并持久化到下次启动；「跟随系统」会在系统语言变化后于下次启动自动生效。

## 下载安装

1. 到 [Releases](../../releases) 下载最新的 `MacSideKeyMacro-<版本>.dmg`
2. 双击打开镜像，把里面的 `MacSideKeyMacro` 拖进「应用程序」即可
3. 首次打开：右键 App → 「打开」；如果提示「已损坏」，在终端执行：
   ```bash
   xattr -dr com.apple.quarantine /Applications/MacSideKeyMacro.app
   ```
4. 打开后在「设置 → 语言」里选语言（默认跟随系统）
5. **授权**：系统设置 → 隐私与安全性 → 辅助功能 → 「+」添加 `MacSideKeyMacro` 并勾选
6. 回到应用点「刷新状态」，绿点亮起后即可使用

> Release 使用稳定证书签名（未公证），首次打开仍可能需要在 Finder 中右键「打开」。
> 首次授权后，后续更新会保留辅助功能权限；如果你从旧的 ad-hoc 签名版本升级，需要重新授权一次。
> 如果更习惯压缩包，Release 里也附了 `MacSideKeyMacro-macOS.zip`（解压后同样拖进「应用程序」）。

## 从源码构建

```bash
git clone https://github.com/git8e/MacSideKeyMacro.git
cd MacSideKeyMacro
swift build            # 调试版
swift run sidekey-macro
```

打包成 `.app`（CI 也是这么做的）：

```bash
./Scripts/package_app.sh          # 产出 dist/MacSideKeyMacro.app（含 AppIcon.icns）
```

> CI 会从仓库 Secrets 读取稳定签名证书，对 `.app` 和 DMG 签名，因此用户首次授权后，更新应用不会丢失辅助功能权限。
> 本地构建默认使用 ad-hoc 签名（或本机已有的 Developer ID 身份）；如需指定签名身份，可设置 `SIGN_IDENTITY` 和 `SIGNING_KEYCHAIN`。

或者用 `make` 一把梭：

```bash
make app                          # 打包 dist/MacSideKeyMacro.app
make dmg                          # 再生成 dist/MacSideKeyMacro-<版本>.dmg（拖进 Applications 的安装镜像）
make run                          # 打包并直接打开
make test                         # 跑解析器自检
```

DMG 用经典「拖进 Applications」布局：左侧 App、右侧 Applications 快捷方式、箭头背景，带自定义卷图标。

应用图标由 `Resources/AppIcon.svg` 生成（源文件随仓库提供，MIT 可自由使用）。改完 SVG 重新生成：

```bash
./Scripts/make_icon.sh           # SVG → PNG → 裁透明角 → iconset → AppIcon.icns
./Scripts/package_app.sh         # 重新打包 .app
```

> `qlmanage` 渲染 SVG 会垫一层不透明白底，直接用会得到「白色边框」图标；
> `Scripts/fixalpha.swift` 按 SVG 中圆角矩形的几何精确算出 alpha，把圆角外裁成透明。

命令行自检（不启动界面，只验证解析器，CI 会跑）：

```bash
swift build -c release
.build/release/sidekey-macro --self-test
```

## 宏语法

| 写法 | 含义 |
| --- | --- |
| `{WAITMS:120}` | 等待 120 毫秒（`{WAIT:n}` 单位为秒） |
| `{HOLDMS:750}` | 让**下一个**按键/点击按住 750 毫秒（`{HOLD:n}` 单位为秒） |
| `{LMB}` `{RMB}` `{MMB}` `{MB4}` `{MB5}` | 完整点击：按下 → 按住 → 抬起 |
| `{LMBD}` `{LMBU}` | 单独按下 / 单独抬起（RMB/MMB/MB4/MB5 同理） |
| `s`、`=`、`,` 等普通字符 | 按一次该键（字母/数字/美式布局标点），按住时长取 `{HOLDMS}`，否则用「默认按住时长」 |
| `{VKC:24}` `{EXT:0}` | 直接发送原始虚拟键码（XMBC 兼容） |
| `{SHIFT}` `{CTRL}` `{ALT}` `{CMD}` | 修饰键，直到 `{CLEAR}` 才解除 |
| `{WAITMS:100-200}` | 随机等待 100~200 毫秒 |

举例 —— 按住左键 120ms、点一下右键、按住 `=` 键 750ms、再松开左键：

```
{LMBD}{WAITMS:120}{RMB}{HOLDMS:750}={WAITMS:350}{LMBU}
```

> 注意：`{` `}` 是标签定界符，无法作为按键输入（XMBC 同样如此），需要时请用 `{VKC:键码}`（`{` 是 33，`}` 是 30）。
> 标点按**美式键盘布局**映射，非美式布局下键位可能不同。

## 代码结构

```
Sources/SideKeyMacro/
├── SideKeyMacroApp.swift   入口 + AppDelegate（激活窗口、退出时兜底释放按键）
├── ContentView.swift       界面（权限/触发/手动控制/语言/脚本库）
├── Localization.swift      多语言文案（简中/繁中/英文 + 跟随系统）
├── AppModel.swift          脚本库、设置、权限、监听与触发接线、持久化
├── MacroScript.swift       可保存的脚本条目
├── MacroDSL.swift          宏脚本解析（XMBC 语法）
├── MacroTypes.swift        事件模型
├── MacroRunner.swift       执行器（绝对时间轴调度，漂移补偿，中止即释放）
├── SideKeyMonitor.swift    CGEventTap 监听侧键
├── ScriptTextView.swift    原生 NSTextView 编辑器（焦点稳定）
├── InputEmitter.swift      事件发送 + 按住状态注册表（进程退出兜底释放）
├── SelfTest.swift          命令行自检（--self-test）
├── KeyCodeMap.swift        按键名 ↔ CGKeyCode
├── Permissions.swift       权限查询
└── DefaultMacro.swift      默认宏脚本
Resources/AppIcon.svg       图标源文件（原创，MIT）
Resources/AppIcon.icns      由 SVG 生成的应用图标
Scripts/make_icon.sh        重新生成图标
Scripts/fixalpha.swift      修正 qlmanage 白底，裁出透明圆角
Scripts/package_app.sh      打包 .app（拷贝 Info.plist 与图标）
Scripts/import_signing_cert.sh CI 导入稳定签名证书到临时钥匙串
Scripts/make_dmg.sh         生成 DMG 安装镜像（拖进 Applications 布局）
Scripts/make_dmg_background.swift 绘制 DMG 背景图
Makefile                    build / app / dmg / run / test / clean
.github/workflows/build.yml CI：构建 + 自检 + 打包(.app/.zip/.dmg) + 稳定签名 + 发 Release
```

## 故障排查

- **换了鼠标后侧键没反应**：不同鼠标的侧键编号可能不是 3/4。先看「触发」卡片里的「最近检测到」，按一下侧键；能显示编号就点「学习侧键」自动绑定，或直接选「任意额外鼠标键」。如果按了侧键完全没有任何编号，说明这只鼠标没有把侧键作为鼠标键上报（常见于鼠标驱动把侧键映射成了浏览器前进/后退等键盘快捷键）。
- **部分鼠标在蓝牙等模式下侧键不可用**：部分鼠标在蓝牙连接等模式下不会把侧键作为鼠标按键上报；可切换到 2.4G/有线连接，或重新配对后再试。
- **侧键只能“点一下”，按住没反应**：部分鼠标（已知 Logitech LIFT 的侧键）固件只发送很短的点击脉冲，不暴露持续按住状态，因此「按住循环」会刚启动就停止。把触发方式改成「点击切换」即可：按一下开始循环，再按一下停止。
- **界面语言没变**：语言立即生效；若选「跟随系统」后系统语言变了，需重启应用。
- **更新后又要重新授权**：Release 使用稳定证书签名，正常情况下更新不会重置辅助功能权限。若仍出现，先确认旧版和新版都来自本仓库 Release；从旧的 ad-hoc 版本升级到稳定签名版需要重新授权一次。删除「辅助功能」里的旧条目，再重新添加 `/Applications/MacSideKeyMacro.app`。

## 注意

- 按住类模式执行期间松开侧键会立刻取消当前任务，执行器会把本次按住的鼠标键和按键全部抬起，避免卡键；「点击切换」模式则需再点一次侧键才会停止。
- 进程被强杀时由 `atexit` 注册的兜底逻辑会释放所有按住的输入。
- 时序采用绝对时间轴（单调时钟 + 到点唤醒），不会因为每次注入的耗时累积漂移。

## 免责

本项目是独立实现，与 X-Mouse Button Control 及其作者无关联，仅兼容其脚本语法。请遵守你所玩游戏的用户协议，风险自负。

## License

MIT
