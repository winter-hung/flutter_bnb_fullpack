# BnB Booking App (Flutter + Flask)

一個功能完整的住宿預訂應用程式，前端使用Flutter實現（支援iOS、Android、macOS和Web），後端使用Flask API與SQLite/MySQL資料庫。本專案提供了住宿瀏覽、搜尋、預訂和管理等功能，可作為跨平台應用開發的參考範例。

![應用程式首頁](docs/screenshots/home_screen.png)

## 目錄

- [功能概述](#功能概述)
- [系統需求](#系統需求)
- [快速開始](#快速開始)
- [專案結構](#專案結構)
- [畫面預覽](#畫面預覽)
- [開發指南](#開發指南)
- [常見問題](#常見問題)
- [進階功能](#進階功能)

## 功能概述

- **使用者管理**：註冊、登入、個人資料管理
- **住宿列表**：瀏覽和搜尋可用的BnB列表
- **過濾功能**：依位置、價格和容納人數進行篩選
- **住宿詳情**：查看詳細資訊、圖片和可用日期
- **預訂管理**：創建、查看和取消預訂
- **多平台支持**：iOS、Android、macOS和Web
- **開發模式**：快速登入和測試功能

## 系統需求

### 前端（Flutter）

- **Flutter SDK**: 3.3.0 或更高版本
- **Dart SDK**: 2.18.0 或更高版本
- **平台需求**:
  - **iOS**: Xcode 13+、CocoaPods
  - **Android**: Android Studio、Android SDK
  - **macOS**: macOS系統、Xcode命令行工具
  - **Web**: Chrome瀏覽器

### 後端（Flask）

- **Python**: 3.6 或更高版本（推薦 3.9+）
- **依賴套件**: Flask、SQLAlchemy、PyJWT、passlib等
- **資料庫**: SQLite（預設）或 MySQL

## 快速開始

### 後端設置

1. **建立和啟用Python虛擬環境**:

```bash
cd backend/booking_api
python3 -m venv venv
source venv/bin/activate  # 在Windows上使用 venv\Scripts\activate
```

2. **安裝依賴**:

```bash
pip install -r requirements.txt
```

3. **啟動伺服器**:

```bash
python src/main.py
```

後端將在 http://127.0.0.1:5001 啟動，API端點位於 /api/v1

### 前端設置

1. **安裝Flutter依賴**:

```bash
cd booking_app
flutter pub get
```

2. **運行應用程式**:

根據您的目標平台選擇適當的命令:

- **iOS**:
  ```bash
  flutter run -d ios --dart-define=API_BASE=http://127.0.0.1:5001/api/v1
  ```

- **Android**:
  ```bash
  flutter run -d android --dart-define=API_BASE=http://10.0.2.2:5001/api/v1
  ```

- **macOS**:
  ```bash
  flutter run -d macos --dart-define=API_BASE=http://127.0.0.1:5001/api/v1
  ```

- **Web**:
  ```bash
  flutter run -d chrome --dart-define=API_BASE=http://localhost:5001/api/v1
  ```

## 專案結構

### 前端 (Flutter)

```
booking_app/
├── lib/
│   ├── app_config.dart           # 環境配置
│   ├── main.dart                 # 應用入口
│   ├── providers/                # 狀態管理
│   │   └── auth_provider.dart    # 認證狀態
│   ├── screens/                  # 畫面元件
│   │   ├── bnb_detail_screen.dart    # 住宿詳情
│   │   ├── home_screen.dart          # 首頁
│   │   └── my_bookings_screen.dart   # 我的預訂
│   ├── services/                 # API服務
│   │   ├── api.dart              # 基本HTTP客戶端
│   │   └── bnb_service.dart      # 住宿和預訂服務
│   └── utils/                    # 工具函數
│       └── date_utils.dart       # 日期處理
├── test/                         # 測試檔案
└── pubspec.yaml                  # 依賴管理
```

### 後端 (Flask)

```
backend/booking_api/
├── requirements.txt      # Python依賴
├── src/
│   ├── booking.db        # SQLite資料庫
│   └── main.py           # Flask應用和API端點
└── venv/                 # Python虛擬環境
```

## 畫面預覽

### 首頁
![首頁](docs/screenshots/home_screen.png)
首頁顯示可用的住宿列表，支持滾動瀏覽和基本的過濾。

### 住宿詳情
![詳情頁](docs/screenshots/detail_screen.png)
顯示住宿的詳細資訊，包括圖片、價格、位置、容量和可用性。

### 預訂表單
![預訂表單](docs/screenshots/booking_form.png)
用戶可以選擇入住和退房日期，指定客人數量，並提交特殊要求。

### 我的預訂
![我的預訂](docs/screenshots/my_bookings.png)
顯示用戶的所有預訂記錄，包括即將到來和過去的預訂。

## 開發指南

### 認證流程

應用使用JWT（JSON Web Token）進行身份驗證：

1. 用戶註冊或登入
2. 後端生成JWT令牌並返回
3. 前端儲存令牌並在後續請求中使用
4. 受保護的API端點驗證令牌有效性

開發者可以使用 `/api/v1/auth/dev_one_tap` 端點快速獲取測試令牌。

### 數據模型

系統使用三個主要模型：

1. **User（用戶）**：存儲用戶帳戶資訊
2. **Bnb（住宿）**：存儲住宿信息，如名稱、位置、價格
3. **Booking（預訂）**：記錄預訂信息，連接用戶和住宿

### 添加新功能

如何擴展應用程式：

1. **前端**：
   - 在`screens/`目錄添加新畫面
   - 在`services/`目錄擴展API服務
   - 如果需要，在`providers/`目錄添加新的狀態提供者

2. **後端**：
   - 在`main.py`中添加新模型
   - 添加新的API端點
   - 實現所需的業務邏輯

詳細步驟請參考[進階功能指南](ADVANCED_FEATURES.md)。

## 常見問題

### iOS/Android平台設置

首次運行可能需要額外設置：

- **iOS**: 需要安裝CocoaPods並處理App Transport Security設置
- **Android**: 需要配置網絡安全設置以允許HTTP連接（開發環境）

### 端口衝突

如果端口5001已被佔用，可以修改後端啟動命令：

```bash
python src/main.py --port=5002
```

同時需要更新前端API基地址。

### 資料庫重置

如需重置資料庫：

```bash
# 刪除現有資料庫
rm backend/booking_api/src/booking.db
# 重新啟動後端，將自動創建新資料庫
python src/main.py
```

## 進階功能

參考以下檔案獲取更多開發資訊：

- **[DEV_GUIDE.md](DEV_GUIDE.md)**: 完整開發指南
- **[BACKEND_GUIDE.md](BACKEND_GUIDE.md)**: 後端架構與API詳解
- **[SETUP_GUIDE.md](SETUP_GUIDE.md)**: 詳細環境配置步驟
- **[ADVANCED_FEATURES.md](ADVANCED_FEATURES.md)**: 進階功能實作教學

## 截圖說明

本README中的應用程式截圖位於`docs/screenshots/`目錄下。若要生成您自己的截圖：

### iOS截圖
使用macOS內建的截圖功能：按下`Command (⌘) + Shift + 5`，選擇「錄製所選部分」，選擇iOS模擬器窗口區域。

### Android截圖
使用Android Studio的設備螢幕截圖按鈕，或在命令行使用：
```bash
flutter screenshot --type=png --out=my_screenshot.png
```

## 參考資源

- [Flutter官方文檔](https://flutter.dev/docs)
- [Flask官方文檔](https://flask.palletsprojects.com/)
- [SQLAlchemy文檔](https://www.sqlalchemy.org/)

## 授權協議

本專案為教學和學習目的，不建議用於生產環境。