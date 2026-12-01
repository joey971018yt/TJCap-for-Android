# TJCap for Android — 版本更新日誌 (Changelog)

## `v1.0.4` (2026-11-30) — 三星 S24 Ultra 僅電腦發聲與中文音訊裝置路由深度修復
* **🔇 修復 Android 13+（三星 S24 Ultra / One UI 等）在「僅電腦發聲」模式下兩邊都無聲的問題**：
  * 預設 **`🔇 僅電腦／OBS 發聲（智慧攔截模式）`** (`--mute-phone-audio`) 在 Android 13+ 改用系統級 `AudioPlaybackCapture` 獨佔迴路 (`audio_source=playback audio_dup=false` / `ROUTE_FLAG_LOOP_BACK`)，自動將手機內建喇叭靜音，且**完全不受手機實體音量調為 0 或三星 One UI `REMOTE_SUBMIX` 獨立靜音記憶影響**，確保電腦端與 OBS 始終獲得 100% 滿音量數位音訊。
  * 新增 **`🔇 僅電腦／OBS 發聲（相容備援：全系統混音 output）`** (`--mute-phone-audio-output`) 選項，供少數限制播放擷取之 App 切換使用。
* **🎧 修復繁體／簡體中文 Windows 指定輸出耳機／喇叭無聲及 VB-Cable 預設搶道問題**：
  * 修正 `android_vcam_host.exe` 在中文 Windows 下因 ANSI (`Big5/CP950`) 與 `UTF-8` 編碼不一致，導致手動選擇「🎧 指定輸出至：喇叭／耳機 (...)」時無法匹配裝置而無聲的錯誤；全面改用 `GetCommandLineW` Unicode 解析與 CoreAudio 唯一硬體識別碼 `id:<GUID>` 精準鎖定。
  * 「電腦端音訊監聽裝置」無條件預設為 **「🎧 跟隨 Windows 預設播放裝置」**，避免已安裝 `VB-Audio Virtual Cable` 的直播電腦預設把聲音送入虛擬線材造成耳機無聲。
  * 強化 WASAPI 監聽引擎：啟動時自動解除應用程式混音器靜音 (`ISimpleAudioVolume`)，並新增 7.1 環繞音效耳機驅動自動輪詢相容模式。

## `v1.0.3` (2026-11-30) — 手機／電腦雙端出聲自由控制與深色簡約科技質感 UI
* **🔇 新增「手機與電腦發聲模式」切換選單（解決 Android 13+ 如三星 S24 Ultra 無法僅讓電腦出聲的問題）**：
  * **預設 `🔇 僅電腦／OBS 發聲（手機自動靜音）`** (`--mute-phone-audio`)：ADB 直連模式下改用原生 `output` (`REMOTE_SUBMIX`) 內錄，自動將手機內建喇叭靜音並將 `48kHz` 立體聲音訊完整送往電腦耳機／喇叭與 OBS，戴電腦耳機直播或開 Discord 語音不再串音，且相容更多限制錄音權限的手遊。
  * **選用 `🔊 手機與電腦同步發聲`** (`--phone-audio-dup`)：在 Android 13+ 啟用 `audio_source=playback audio_dup=true`，讓手機喇叭與電腦同時播放聲音。
  * **選用 `🚫 純畫面投影`** (`--no-device-audio`)：完全停用手機音訊擷取，僅傳輸畫面並維持手機本機出聲。
* **🎨 全新「深色簡約科技質感風」桌面控制台 UI**：
  * 主控制台、軟體更新視窗、診斷報錯中心與獨立大視窗全面升級為曜石深色基底 (`#0A0E12`) × 懸浮科技卡片 (`#10171E`) × 賽博翠綠強調色 (`#10B981`)。
  * 支援 Windows 10 / 11 原生深色標題列 (`DWMWA_USE_IMMERSIVE_DARK_MODE`)、自繪抗閃爍圓角按鈕、現代膠囊滑動開關、深色自繪下拉選單與原生深色捲軸終端機日誌。

## `v1.0.2` (2026-11-29) — USB 穩定性重大修復與舊版過濾層自動清理
* **🛡️ 移除預設自動注入 `libusb0.sys` 核心過濾驅動（零核心驅動風險）**：
  * 安裝程式與 GUI「🔧 安裝／修復驅動」不再自動註冊或寫入 `UpperFilters = libusb0`，且清理時絕不呼叫 `DIF_PROPERTYCHANGE` 強制熱重啟 USB 節點，徹底杜絕誤傷主機板內建 MediaTek / Qualcomm 藍牙與 Wi-Fi、螢幕內建 USB Hub、無線滑鼠接收器，以及手機熱插拔時造成的 xHCI USB 控制器死機問題。
* **🧹 自動掃描並清除舊版殘留過濾層**：
  * 執行安裝或點擊「🔧 安裝／修復驅動」時，會自動掃描系統內所有 USB 裝置登錄檔（包含當前未插入／隱藏裝置），拔除舊版殘留的 `libusb0` `UpperFilters`，並在清理後提示重新啟動電腦一次以徹底卸載舊驅動。
  * 若進階使用者需啟用免開 USB 偵錯之 AOA 核心過濾層，改為明確手動執行 `android_vcam_driver_setup.exe --enable-aoa-filter`（且新增嚴格手機複合裝置驗證，排除所有晶片組網卡、藍牙、Hub、HID 與外接硬碟）。
* **⚡ 熱插拔防抖與唯讀 Hub 速率查詢保護**：
  * `WM_DEVICECHANGE` 硬體熱插拔事件新增 `700ms` 去抖動保護，且 `QueryUsbPortSpeedFromHub` 改為 `0`（唯讀查詢權限）開啟 USB Hub；執行驅動修復前強制停止背景擷取程序並暫停輪詢。
  * 新增 **`TJCAP-E205`** 診斷碼，自動偵測 Windows 裝置管理員 `CM_PROB_*` 異常與主機板 USB 埠過電流保護（OCP）／線材異常排除指引。

## `v1.0.1` (2026-11-28) — 音訊修正更新
* **🎧 電腦端監聽：新增「跟隨 Windows 預設播放裝置」**：
  * 音訊輸出選單新增「🎧 電腦監聽：跟隨 Windows 預設播放裝置（插拔耳機自動切換）」，未安裝 VB-Audio Virtual Cable 時自動預設此選項。
  * 修正「螢幕喇叭有聲音、耳機沒聲音」：切換到耳機或藍牙耳機後，約 0.5 秒內自動改從新裝置播放。
* **🔁 音訊裝置斷線自動重連**：耳機拔除、藍牙斷線或裝置失效 (`TJCAP-E501`) 時自動重新連線，不再整段失去聲音。
* **📱 Android 13+ 手機不再被靜音**：ADB 直連模式在 Android 13 以上改用 `audio_source=playback` + `audio_dup=true`，串流時手機與電腦同時出聲。
  * 註：Android 11／12 受系統限制，串流期間手機仍會靜音；禁止錄音的 App（部分遊戲／影音 App）在 Android 13+ 可能無法擷取聲音。
* Companion APK 無變更，維持 `TJCap-Companion-v1.0.0.apk`。

## `v1.0.0` (2026-11-27) — 初版正式發布
* **🟢 雙模免 Root Android USB-C 有線擷取引擎**：
  * **模式一（預設推薦 — 免裝手機 App 直連）**：內建免外部設定之獨立 `ADB` 與硬體編碼微服務 (`tjcap-server.jar`)，免 Root、免手動安裝 APK、小米/Redmi 免開安全設定，支援最高 **2K+/4K (`3840p`) @ `60 / 120 FPS` H.264** 畫面與 **Android 11+ 全系統 `48kHz` 立體聲內錄音訊**。
  * **模式二（免開 USB 偵錯備援 — `TJCap Companion APK` + `USB AOA` 配件直連）**：隨附專屬簽章 **`TJCap-Companion-v1.0.0.apk`**（完整相容 Android 8～16），專為禁止開啟「開發者選項／USB 偵錯」的手遊或管控設備設計，透過 `MediaProjection` + `USB Open Accessory` Bulk 通道高速傳輸影音。
  * **智慧雙模自動切換**：支援優先走 ADB 直連，偵測到未開 USB 偵錯時自動切換至 USB AOA 配件模式。
* **🎥 Windows 10 / 11 原生雙路 DirectShow 虛擬擷取卡**：
  * 註冊獨立 CLSID 之 **`TJCap for Android (Video)`** 與 **`TJCap for Android (Audio)`**（可與 `JCast for iOS` 在同一台電腦並存同時運作！），零黑邊自適應輸出至 OBS Studio、Discord、Zoom、Teams。
* **⚡ USB 接口速率自動辨識與鎖定畫布機制**：
  * 透過 Windows SetupAPI + USB Hub IOCTL 即時辨識 `USB 3.x (5/10/20 Gbps)`、`USB 2.0 (480 Mbps)` 與 `USB 1.1`，分級解鎖 `3840p` / `2560p` / `1280p` 上限；開始串流後全程鎖定畫布不閃爍。
* **🎬 翠綠主題控制台 × 低負載即時預覽 × 獨立無邊框全螢幕視窗 (`F11`) × 原畫質無損截圖 (`F12`)**：
  * 內建 `D3D11VA` GPU 硬體解碼與異常零中斷自動 CPU 軟解自癒 (`TJCAP-E402`)。
  * 內建四欄式串流健康度儀表板（即時 `FPS` 折線圖、`Mbps` 碼率、微秒級延遲 `ms`、健康度分級）與 **`🩺 診斷報錯中心`（含自動隱私脫敏與一鍵 GitHub Issue 回報）**。
  * 內建 GitHub Releases `SHA-256` 自動驗證與一鍵升級（支援 `Setup.exe` 安裝版與 `Portable.zip` 便攜版）。
