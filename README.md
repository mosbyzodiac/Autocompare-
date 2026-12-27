# 比價快拍（AutoCompare）

比價快拍是一款 **iPhone 專用、iOS 17+** 的 SwiftUI App。當你在小紅書看到作者關閉圖片下載的筆記時，可以用一鍵截圖把畫面送進 App，裁切商品、用裝置端 Vision OCR 抽出關鍵字，然後**直接進入四平台比價視窗**，同時查看：

- 淘寶／天貓
- 拼多多
- 京東
- 閒魚

擷取完成後會打開獨立比價頁：上方分頁切換四個保留中的網頁，底部可記錄各平台價格，並自動標出全網最低價與價差。

## 功能

- **一鍵截圖匯入**：捷徑動作「傳給比價快拍」、分享延伸功能、相簿匯入
- **範例截圖體驗**：模擬器無需權限即可走完裁切 → OCR → 四平台比價
- **互動裁切**：拖曳、縮放裁切框，去掉小紅書介面雜訊
- **裝置端 OCR**：`VNRecognizeTextRequest`，支援繁中、簡中、英文
- **四平台分頁比價**：四個 `WKWebView` 保持存活，共用登入狀態，切換分頁不重載
- **原生 App 搜圖**：複製裁切商品圖，並嘗試打開對應平台的原生搜尋／拍立淘
- **全網比價條**：記錄價格與備註，標示最低價、價差，並寫入本機紀錄
- **比價紀錄**：縮圖、關鍵字、四平台價格、最低價徽章、日期；可重開或刪除

## 用捷徑 + 背面輕點一鍵截圖

1. 打開 iPhone 內建 **捷徑** App，新增捷徑，命名為「比價快拍」。
2. 加入動作 **擷取螢幕截圖**。
3. 加入比價快拍動作 **傳給比價快拍**，把截圖接到這個動作。確認執行時會打開 App。
4. 前往 **設定 → 輔助使用 → 觸控 → 背面輕點**，將「點兩下」或「點三下」設成這個捷徑。
5. 若你的 iPhone 有動作按鈕：**設定 → 動作按鈕 → 捷徑 → 比價快拍**。

之後在小紅書筆記頁輕點背面或按下動作按鈕，就會截圖並直接進入比價快拍的裁切／比價流程。

也可以在截圖預覽或相簿分享選單選擇 **比價快拍**。分享延伸功能會把圖片寫入共享儲存，並以 `autocompare://import` 打開主 App。

## 在 Xcode / 模擬器建置

需求：

- macOS + Xcode 15 或更新版本
- [XcodeGen](https://github.com/yonaskolb/XcodeGen)（若要從 `project.yml` 重新產生專案）

```bash
# 如需重新產生 Xcode 專案
xcodegen generate

# 在 iPhone 模擬器建置（不需付費開發者帳號）
xcodebuild \
  -project AutoCompare.xcodeproj \
  -scheme AutoCompare \
  -destination 'platform=iOS Simulator,name=iPhone 27.2' \
  -derivedDataPath DerivedData \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGN_IDENTITY="" \
  build

# 跑單元測試
xcodebuild \
  -project AutoCompare.xcodeproj \
  -scheme AutoCompare \
  -destination 'platform=iOS Simulator,name=iPhone 27.2' \
  -derivedDataPath DerivedData \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGN_IDENTITY="" \
  test
```

把 `iPhone 27.2` 換成你機器上可用的 iPhone 模擬器名稱即可。專案已設定 `TARGETED_DEVICE_FAMILY = 1`，只支援 iPhone。

安裝到已開機的模擬器：

```bash
xcrun simctl install booted DerivedData/Build/Products/Debug-iphonesimulator/AutoCompare.app
xcrun simctl launch booted com.autocompare.app
```

模擬器建議先點首頁的 **範例截圖體驗**，即可看到裁切、關鍵字與四平台比價頁。

## 匯出未簽名 IPA（Sideloadly / AltStore）

未簽名 IPA 仍需由 Sideloadly 或 AltStore 用你的 Apple ID 重新簽名後才能裝到實機。App Group、分享延伸功能與捷徑動作在實機上需要有效簽署與對應的 App ID / App Group。

```bash
xcodebuild \
  -project AutoCompare.xcodeproj \
  -scheme AutoCompare \
  -configuration Release \
  -sdk iphoneos \
  -derivedDataPath DerivedData \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGN_IDENTITY="" \
  build

mkdir -p Payload
cp -R DerivedData/Build/Products/Release-iphoneos/AutoCompare.app Payload/
zip -r AutoCompare-unsigned.ipa Payload
rm -rf Payload
```

接著：

1. 用 **Sideloadly** 或 **AltStore** 打開 `AutoCompare-unsigned.ipa`
2. 登入 Apple ID，讓工具重新簽名並安裝到 iPhone
3. 到 **設定 → 一般 → VPN 與裝置管理** 信任該開發者
4. 若要用分享延伸功能與捷徑，請在重新簽名後確認 App Group `group.com.autocompare.shared` 仍有效；免費 Apple ID 對 App Group 的支援較受限，此時仍可用 App 內「範例截圖體驗」或「從相簿匯入截圖」

## 專案結構

- `project.yml`：XcodeGen 設定
- `AutoCompare.xcodeproj`：產生後的 Xcode 專案
- `AutoCompare/`：主 App（SwiftUI、App Intents、OCR、比價頁）
- `AutoCompareShareExtension/`：系統分享延伸功能
- `AutoCompareTests/`：URL、OCR 關鍵字、最低價與紀錄儲存測試

## 注意

淘寶、拼多多、京東、閒魚的網頁與 URL Scheme 可能隨官方改版調整。模擬器通常無法打開這些原生購物 App，此時仍可在 App 內網頁分頁比價，並使用底部比價條記錄價格。
