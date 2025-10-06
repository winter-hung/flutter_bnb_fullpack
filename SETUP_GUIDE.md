# BnB Booking App 安裝與環境配置指南

本文件提供詳細的步驟來設置和配置 Flutter + Flask BnB 預訂應用程式的開發環境。適用於開發者、測試人員或任何想要運行此應用的人員。

## 目錄

1. [系統需求](#系統需求)
2. [後端設置](#後端設置)
3. [前端設置](#前端設置)
4. [配置多平台開發環境](#配置多平台開發環境)
5. [常見問題排解](#常見問題排解)
6. [開發環境最佳實踐](#開發環境最佳實踐)

---

## 系統需求

### 硬體建議

- **CPU**: 至少雙核心處理器，推薦四核心
- **記憶體**: 最少 8GB，推薦 16GB
- **儲存空間**: 至少 10GB 可用空間

### 軟體需求

#### 通用需求

- **Git**: 2.0 或更高版本
- **終端機/命令列工具**

#### 後端需求

- **Python**: 3.6 或更高版本 (推薦 Python 3.9+)
- **pip**: 最新版本
- **虛擬環境工具**: venv 或 conda

#### 前端需求

- **Flutter SDK**: 3.3.0 或更高版本
- **Dart SDK**: 2.18.0 或更高版本
- **平台特定開發工具**:
  - **iOS**: macOS、Xcode 13+、CocoaPods
  - **Android**: Android Studio、Android SDK
  - **Web**: Chrome 瀏覽器
  - **macOS**: Xcode 命令列工具

---

## 後端設置

### 步驟 1: 下載代碼

首先，克隆或下載專案代碼:

```bash
git clone <repository-url>
cd flutter_bnb_fullpack
```

如果您已經下載了代碼，進入專案根目錄。

### 步驟 2: 設置 Python 虛擬環境

建立並啟動虛擬環境:

```bash
cd backend/booking_api
python3 -m venv venv

# 在 macOS/Linux 上啟動
source venv/bin/activate

# 在 Windows 上啟動
# venv\Scripts\activate
```

### 步驟 3: 安裝後端依賴

```bash
pip install -r requirements.txt
```

這將安裝所有必要的 Python 庫，包括:

- Flask (Web 框架)
- Flask-CORS (跨域資源共享支持)
- PyJWT (JWT 身份驗證)
- passlib (密碼雜湊)
- SQLAlchemy (ORM)

### 步驟 4: 配置環境變數 (可選)

默認情況下，應用程式使用預定義的設置。您可以通過設置以下環境變數進行自定義:

```bash
# JWT 密鑰 (強烈推薦在生產環境中更改)
export JWT_SECRET="your-secure-secret-key"

# JWT 令牌有效期 (分鐘)
export ACCESS_MIN=60

# 數據庫連接字符串
# 默認使用 SQLite
# export DATABASE_URL="sqlite:///booking.db"
# MySQL 示例
# export DATABASE_URL="mysql+pymysql://user:pass@host:3306/dbname?charset=utf8mb4"
```

### 步驟 5: 啟動後端伺服器

```bash
python src/main.py
```

伺服器將在 `http://127.0.0.1:5001` 啟動，API 端點位於 `/api/v1`。

您應該會看到類似的輸出:

```
* Serving Flask app 'main'
* Debug mode: on
* Running on all addresses (0.0.0.0)
* Running on http://127.0.0.1:5001
* Running on http://[your-ip]:5001
```

#### 後端健康檢查

確認伺服器運行正常:

```bash
curl http://127.0.0.1:5001/api/health
# 應返回: {"status":"ok"}
```

---

## 前端設置

### 步驟 1: 安裝 Flutter SDK

如果您尚未安裝 Flutter，請按照 [Flutter 官方安裝指南](https://flutter.dev/docs/get-started/install) 進行安裝。

安裝完成後，驗證安裝:

```bash
flutter --version
```

確保版本至少為 3.3.0。

### 步驟 2: 檢查 Flutter 環境

運行 Flutter 醫生命令檢查環境是否正確配置:

```bash
flutter doctor
```

解決任何報告的問題，確保您計劃開發的目標平台顯示為就緒。

### 步驟 3: 安裝前端依賴

進入前端目錄並獲取所有 Flutter 依賴:

```bash
cd booking_app
flutter pub get
```

### 步驟 4: 配置 API 連接

應用程式使用環境變數來確定 API 的基本 URL。當使用 `flutter run` 命令時，您可以通過 `--dart-define` 參數設置這個變數。

您不需要手動更改任何文件，因為這將在運行應用程式時指定。

### 步驟 5: 運行應用程式

#### 在 iOS 模擬器上運行

首先確保您已安裝 Xcode 並設置了 iOS 模擬器:

```bash
# 列出可用的模擬器
xcrun simctl list devices

# 啟動應用程式
flutter run -d ios --dart-define=API_BASE=http://127.0.0.1:5001/api/v1
```

#### 在 Android 模擬器上運行

確保您已設置 Android 模擬器:

```bash
# 啟動模擬器 (通過 Android Studio 或命令行)
# 然後運行:
flutter run -d android --dart-define=API_BASE=http://10.0.2.2:5001/api/v1
```

注意：Android 模擬器使用特殊 IP `10.0.2.2` 來訪問主機的 localhost。

#### 在 macOS 上運行

```bash
flutter run -d macos --dart-define=API_BASE=http://127.0.0.1:5001/api/v1
```

#### 在 Web 瀏覽器上運行

```bash
flutter run -d chrome --dart-define=API_BASE=http://localhost:5001/api/v1
```

---

## 配置多平台開發環境

### iOS 開發配置

#### 必要條件

- macOS 作業系統
- 已安裝 Xcode
- Apple 開發者帳號 (如需部署到實體設備)

#### 步驟

1. **安裝 Xcode**:
   從 Mac App Store 下載並安裝 Xcode。

2. **安裝 CocoaPods**:
   ```bash
   sudo gem install cocoapods
   ```

3. **接受 Xcode 許可協議**:
   ```bash
   sudo xcodebuild -license accept
   ```

4. **設置 iOS 模擬器**:
   在 Xcode 中，通過 "Xcode > Open Developer Tool > Simulator" 開啟模擬器。

5. **配置應用程式標識符**:
   如果需要部署到實體設備，在 Apple 開發者帳戶中創建應用程式 ID。

### Android 開發配置

#### 必要條件

- 已安裝 Android Studio
- 已配置 Android SDK

#### 步驟

1. **安裝 Android Studio**:
   從 [官方網站](https://developer.android.com/studio) 下載並安裝。

2. **安裝 Android SDK**:
   使用 Android Studio 的 SDK Manager 安裝最新的 SDK 版本。

3. **創建 Android 模擬器**:
   使用 AVD Manager 創建新的虛擬設備。

4. **配置 ADB**:
   確保 Android Debug Bridge (ADB) 在系統路徑中。

5. **處理 HTTP 請求限制** (API 29+):
   對於 Android 10 及以上版本，在 `android/app/src/main/AndroidManifest.xml` 中添加:
   ```xml
   <application
       android:usesCleartextTraffic="true"
       ... >
   ```

### Web 開發配置

#### 必要條件

- 支持的瀏覽器 (Chrome 推薦)

#### 步驟

1. **啟用 Flutter Web 支持**:
   ```bash
   flutter config --enable-web
   ```

2. **處理 CORS 問題**:
   確認後端已啟用 CORS。在我們的實作中，Flask-CORS 已經配置好。

### macOS 桌面開發配置

#### 必要條件

- macOS 作業系統
- 已安裝 Xcode 命令列工具

#### 步驟

1. **啟用 Flutter macOS 桌面支持**:
   ```bash
   flutter config --enable-macos-desktop
   ```

2. **運行 macOS 應用程式**:
   ```bash
   flutter run -d macos --dart-define=API_BASE=http://127.0.0.1:5001/api/v1
   ```

---

## 常見問題排解

### 後端問題

#### 1. 端口已被佔用

**症狀**: 啟動後端時出現 "Address already in use" 錯誤。

**解決方案**:
```bash
# 查找佔用 5001 端口的進程
lsof -i :5001

# 終止該進程
kill <PID>

# 或者使用不同的端口
python src/main.py --port=5002
# 記得同時更新前端 API_BASE
```

#### 2. 資料庫問題

**症狀**: SQLAlchemy 相關錯誤。

**解決方案**:
```bash
# 重新初始化數據庫 (注意: 這將刪除所有數據)
rm src/booking.db
python src/main.py
```

#### 3. 依賴問題

**症狀**: 導入錯誤或缺少模組錯誤。

**解決方案**:
```bash
pip install -r requirements.txt --upgrade
```

### 前端問題

#### 1. Flutter SDK 問題

**症狀**: Flutter 命令未找到或版本錯誤。

**解決方案**:
```bash
# 安裝或更新 Flutter
flutter upgrade
```

#### 2. 依賴解析問題

**症狀**: 執行 `flutter pub get` 時出現依賴衝突。

**解決方案**:
```bash
flutter clean
flutter pub cache repair
flutter pub get
```

#### 3. iOS 構建問題

**症狀**: iOS 構建失敗，通常與 CocoaPods 相關。

**解決方案**:
```bash
cd ios
pod deintegrate
pod setup
pod install
cd ..
flutter run -d ios
```

#### 4. Android 構建問題

**症狀**: Android Gradle 構建失敗。

**解決方案**:
```bash
cd android
./gradlew clean
cd ..
flutter run -d android
```

#### 5. API 連接問題

**症狀**: 應用程式無法連接到後端 API。

**解決方案**:
- 確認後端伺服器正在運行
- 檢查 API_BASE 是否正確設置
- 對於 Android 模擬器，確保使用 `10.0.2.2` 而不是 `localhost`
- 檢查網絡權限 (特別是在 iOS 和 Android)

---

## 開發環境最佳實踐

### 1. 使用專用的虛擬環境

始終在專用的 Python 虛擬環境中運行後端，以避免依賴衝突:

```bash
python3 -m venv venv
source venv/bin/activate
```

### 2. 使用最新的 Flutter SDK

定期更新您的 Flutter SDK:

```bash
flutter upgrade
```

### 3. 正確管理環境變數

對於不同的環境 (開發、測試、生產)，使用適當的環境變數:

```bash
# 開發環境
export JWT_SECRET="dev-secret"

# 生產環境
export JWT_SECRET="secure-production-secret"
```

### 4. 保持依賴更新

定期更新依賴以獲取安全修復和新功能:

```bash
# 後端
pip install -r requirements.txt --upgrade

# 前端
flutter pub upgrade
```

### 5. 使用版本控制

使用 Git 進行版本控制，並創建有意義的提交消息:

```bash
git commit -m "功能: 添加用戶資料編輯功能"
git commit -m "修復: 解決登入表單驗證問題"
```

### 6. 在多設備上測試

在不同的設備和平台上定期測試應用程式，以確保跨平台相容性:

```bash
# 在所有連接的設備上運行
flutter run -d all
```

---

希望本指南能幫助您成功設置和配置 BnB Booking App 的開發環境。如果您遇到任何問題或需要進一步的協助，請參考專案文檔或聯繫開發團隊。