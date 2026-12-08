# MacSideKeyMacro

[English](README.md) | [简体中文](README.zh-CN.md) | [繁體中文](README.zh-TW.md)

<p align="center"><img src="Resources/AppIcon.svg" width="128" alt="App icon"></p>

**按住滑鼠側鍵就自動執行的滑鼠 + 鍵盤巨集工具（macOS）。**

它的腳本語法**完全相容於 Windows 上 X-Mouse Button Control（XMBC）** 的「Simulated Keystrokes（模擬按鍵）」寫法，所以你在 XMBC 裡寫好的腳本可以原樣貼過來直接用；如果你沒見過 XMBC，也沒關係 —— 只要把這段腳本當成一種「巨集指令文字」照抄即可，下面是完整語法說明。

| 情境 | 說明 |
| --- | --- |
| 遊戲連招 / 自動化操作 | 按住側鍵循環執行，鬆開立刻停 |
| 從 Windows 移轉過來的巨集腳本 | XMBC 腳本語法 1:1 相容，直接貼上 |
| 反覆點按 / 組合鍵序列 | 腳本裡寫清每一次按下、抬起和毫秒級等待 |

## 特性

- **側鍵觸發**：預設「按住循環，鬆開停止」，鬆開瞬間中止並釋放所有按鍵/滑鼠鍵
  - 另可選：按一次執行一次 / 按住循環，鬆開跑完這一遍 / 點擊切換（按一下開始，再按一下停止）
  - 「點擊切換」適合側鍵只送短促點擊、沒有按住狀態的滑鼠（例如 Logitech LIFT）
- 可選側鍵：按鈕 4（側鍵 1）、按鈕 5（側鍵 2）、兩者皆可、任意額外滑鼠鍵，或點「學習側鍵」後按一下你想用的鍵自動綁定（適配不同滑鼠把側鍵對應到不同編號的情況）；可選是否攔截側鍵事件
- 觸發卡片會即時顯示「最近偵測到的滑鼠按鈕」，方便確認新滑鼠的側鍵編號
- **腳本庫**：支援多條腳本 —— 新增 / 複製 / 刪除（含確認）/ 重新命名，用下拉選單切換
  - 編輯自動儲存（防抖 0.35 秒），也可 Cmd+S 立即儲存；重新啟動後保留
  - 舊版單腳本設定會自動移轉成「預設腳本」
- **多語言介面**：簡體中文 / 繁體中文 / English，預設跟隨系統，可在「設定 → 語言」隨時切換
- 即時解析並顯示事件數與總時長，語法錯誤會直接標紅提示
- 預設按住時長可調（未寫 `{HOLDMS}` 時的按下持續時間）
- 手動「執行一次 / 停止」（Cmd+Enter）用於調時序

## 語言

「設定」卡片裡的「語言」有四個選項：

| 選項 | 說明 |
| --- | --- |
| 跟隨系統 / Follow System | 預設，按系統偏好語言自動選擇：`zh-Hant`/`zh-TW`/`zh-HK` → 繁中，其他 `zh` → 簡中，其餘 → English |
| 简体中文 | 強制簡中 |
| 繁體中文 | 強制繁中 |
| English | 強制英文 |

切換立即生效（整個視窗重繪），並保留到下次啟動；「跟隨系統」會在系統語言變更後於下次啟動自動生效。

## 下載安裝

1. 到 [Releases](../../releases) 下載最新的 `MacSideKeyMacro-<版本>.dmg`
2. 雙擊打開磁碟映像，把裡面的 `MacSideKeyMacro` 拖進「應用程式」即可
3. 首次打開：右鍵 App → 「打開」；如果提示「已損壞」，在終端機執行：
   ```bash
   xattr -dr com.apple.quarantine /Applications/MacSideKeyMacro.app
   ```
4. 打開後在「設定 → 語言」裡選語言（預設跟隨系統）
5. **授權**：系統設定 → 隱私權與安全性 → 輔助功能 → 「+」加入 `MacSideKeyMacro` 並勾選
6. 回到應用程式點「重新整理狀態」，綠燈亮起後即可使用

> Release 使用穩定憑證簽名（未公證），首次打開仍可能需要在 Finder 中右鍵「打開」。
> 首次授權後，後續更新會保留輔助功能權限；如果你從舊的 ad-hoc 簽名版本升級，需要重新授權一次。
> 如果更習慣壓縮檔，Release 裡也附了 `MacSideKeyMacro-macOS.zip`（解壓後同樣拖進「應用程式」）。

## 從原始碼建置

```bash
git clone https://github.com/git8e/MacSideKeyMacro.git
cd MacSideKeyMacro
swift build            # 除錯版
swift run sidekey-macro
```

打包成 `.app`（CI 也是這麼做的）：

```bash
./Scripts/package_app.sh          # 產出 dist/MacSideKeyMacro.app（含 AppIcon.icns）
```

> CI 會從倉庫 Secrets 讀取穩定簽名憑證，對 `.app` 和 DMG 簽名，因此使用者首次授權後，更新應用程式不會遺失輔助功能權限。
> 本機建置預設使用 ad-hoc 簽名（或本機既有的 Developer ID 身分）；如需指定簽名身分，可設定 `SIGN_IDENTITY` 和 `SIGNING_KEYCHAIN`。

或者用 `make` 一把完成：

```bash
make app                          # 打包 dist/MacSideKeyMacro.app
make dmg                          # 再產生 dist/MacSideKeyMacro-<版本>.dmg（拖進 Applications 的安裝映像）
make run                          # 打包並直接打開
make test                         # 跑解析器自我測試
```

DMG 使用經典「拖進 Applications」佈局：左側 App、右側 Applications 捷徑、箭頭背景，帶自訂磁碟圖示。

應用程式圖示由 `Resources/AppIcon.svg` 產生（原始檔隨倉庫提供，MIT 可自由使用）。改完 SVG 重新產生：

```bash
./Scripts/make_icon.sh           # SVG → PNG → 裁透明圓角 → iconset → AppIcon.icns
./Scripts/package_app.sh         # 重新打包 .app
```

> `qlmanage` 渲染 SVG 會墊一層不透明白底，直接用會得到「白色邊框」圖示；
> `Scripts/fixalpha.swift` 按 SVG 中圓角矩形的幾何精確算出 alpha，把圓角外裁成透明。

命令列自我測試（不啟動介面，只驗證解析器，CI 會跑）：

```bash
swift build -c release
.build/release/sidekey-macro --self-test
```

## 巨集語法

| 寫法 | 含義 |
| --- | --- |
| `{WAITMS:120}` | 等待 120 毫秒（`{WAIT:n}` 單位為秒） |
| `{HOLDMS:750}` | 讓**下一個**按鍵/點擊按住 750 毫秒（`{HOLD:n}` 單位為秒） |
| `{LMB}` `{RMB}` `{MMB}` `{MB4}` `{MB5}` | 完整點擊：按下 → 按住 → 抬起 |
| `{LMBD}` `{LMBU}` | 單獨按下 / 單獨抬起（RMB/MMB/MB4/MB5 同理） |
| `s`、`=`、`,` 等普通字元 | 按一次該鍵（字母/數字/美式配置標點），按住時長取 `{HOLDMS}`，否則用「預設按住時長」 |
| `{VKC:24}` `{EXT:0}` | 直接送出原始虛擬鍵碼（XMBC 相容） |
| `{SHIFT}` `{CTRL}` `{ALT}` `{CMD}` | 修飾鍵，直到 `{CLEAR}` 才解除 |
| `{WAITMS:100-200}` | 隨機等待 100~200 毫秒 |

舉例 —— 按住左鍵 120ms、點一下右鍵、按住 `=` 鍵 750ms、再鬆開左鍵：

```
{LMBD}{WAITMS:120}{RMB}{HOLDMS:750}={WAITMS:350}{LMBU}
```

> 注意：`{` `}` 是標籤定界符，無法作為按鍵輸入（XMBC 同樣如此），需要時請用 `{VKC:鍵碼}`（`{` 是 33，`}` 是 30）。
> 標點按**美式鍵盤配置**對應，非美式配置下鍵位可能不同。

## 程式碼結構

```
Sources/SideKeyMacro/
├── SideKeyMacroApp.swift   進入點 + AppDelegate（啟用視窗、退出時保底釋放按鍵）
├── ContentView.swift       介面（權限/觸發/手動控制/語言/腳本庫）
├── Localization.swift      多語言文案（簡中/繁中/英文 + 跟隨系統）
├── AppModel.swift          腳本庫、設定、權限、監聽與觸發接線、持久化
├── MacroScript.swift       可儲存的腳本項目
├── MacroDSL.swift          巨集腳本解析（XMBC 語法）
├── MacroTypes.swift        事件模型
├── MacroRunner.swift       執行器（絕對時間軸排程，漂移補償，中止即釋放）
├── SideKeyMonitor.swift    CGEventTap 監聽側鍵
├── ScriptTextView.swift    原生 NSTextView 編輯器（焦點穩定）
├── InputEmitter.swift      事件送出 + 按住狀態註冊表（程序退出保底釋放）
├── SelfTest.swift          命令列自我測試（--self-test）
├── KeyCodeMap.swift        按鍵名 ↔ CGKeyCode
├── Permissions.swift       權限查詢
└── DefaultMacro.swift      預設巨集腳本
Resources/AppIcon.svg       圖示原始檔（原創，MIT）
Resources/AppIcon.icns      由 SVG 產生的應用程式圖示
Scripts/make_icon.sh        重新產生圖示
Scripts/fixalpha.swift      修正 qlmanage 白底，裁出透明圓角
Scripts/package_app.sh      打包 .app（複製 Info.plist 與圖示）
Scripts/import_signing_cert.sh CI 匯入穩定簽名憑證到暫時鑰匙圈
Scripts/make_dmg.sh         產生 DMG 安裝映像（拖進 Applications 佈局）
Scripts/make_dmg_background.swift 繪製 DMG 背景圖
Makefile                    build / app / dmg / run / test / clean
.github/workflows/build.yml CI：建置 + 自我測試 + 打包(.app/.zip/.dmg) + 穩定簽名 + 發 Release
```

## 疑難排解

- **換了滑鼠後側鍵沒反應**：不同滑鼠的側鍵編號可能不是 3/4。先看「觸發」卡片裡的「最近偵測到」，按一下側鍵；能顯示編號就點「學習側鍵」自動綁定，或直接選「任意額外滑鼠鍵」。如果按了側鍵完全沒有任何編號，說明這隻滑鼠沒有把側鍵作為滑鼠鍵回報（常見於滑鼠驅動把側鍵對應成瀏覽器上一頁/下一頁等鍵盤快速鍵）。
- **部分滑鼠在藍牙等模式下側鍵不可用**：部分滑鼠在藍牙連線等模式下不會把側鍵作為滑鼠按鍵回報；可切換到 2.4G/有線連線，或重新配對後再試。
- **側鍵只能「點一下」，按住沒反應**：部分滑鼠（已知 Logitech LIFT 的側鍵）韌體只送出很短的點擊脈衝，不暴露持續按住狀態，因此「按住循環」會剛啟動就停止。把觸發方式改成「點擊切換」即可：按一下開始循環，再按一下停止。
- **介面語言沒變**：語言立即生效；若選「跟隨系統」後系統語言變了，需重新啟動應用程式。
- **更新後又要重新授權**：Release 使用穩定憑證簽名，正常情況下更新不會重置輔助功能權限。若仍出現，先確認舊版和新版都來自本倉庫 Release；從舊的 ad-hoc 版本升級到穩定簽名版需要重新授權一次。刪除「輔助功能」裡的舊項目，再重新加入 `/Applications/MacSideKeyMacro.app`。

## 注意

- 按住類模式執行期間鬆開側鍵會立刻取消目前任務，執行器會把本次按住的滑鼠鍵和按鍵全部抬起，避免卡鍵；「點擊切換」模式則需再點一次側鍵才會停止。
- 程序被強制終止時，由 `atexit` 註冊的保底邏輯會釋放所有按住的輸入。
- 時序採用絕對時間軸（單調時鐘 + 到點喚醒），不會因為每次注入的耗時累積漂移。

## 免責

本專案是獨立實作，與 X-Mouse Button Control 及其作者無關，僅相容其腳本語法。請遵守你所玩遊戲的使用者條款，風險自負。

## License

MIT
