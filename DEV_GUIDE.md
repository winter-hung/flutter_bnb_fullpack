# Booking App 開發指南

本文件提供 Flutter + Flask BnB 預訂應用程式的詳細開發教學和指引。無論您是初學者還是有經驗的開發者，本指南都將幫助您了解、使用和擴展這個項目。

## 目錄

1. [專案概述](#專案概述)
2. [環境設定與安裝](#環境設定與安裝)
3. [前端開發指南](#前端開發指南)
4. [後端開發指南](#後端開發指南)
5. [專案擴展指南](#專案擴展指南)
6. [常見問題排解](#常見問題排解)

---

## 專案概述

Booking App 是一個完整的住宿預訂應用程式，包含：

- **Flutter 前端**：適用於 iOS、Android、macOS 和 Web
- **Flask 後端**：提供 RESTful API 服務
- **SQLite/MySQL 資料庫**：儲存使用者、住宿和預訂資料

這個應用程式允許使用者瀏覽可用的 BnB 列表，查看詳細資訊，進行預訂並管理已有的預訂。系統使用 JWT 進行身份驗證，支持過濾和搜尋功能。

---

## 環境設定與安裝

### 必要條件

1. **Flutter 開發環境**
   - Flutter SDK (3.3.0 或更高)
   - Dart SDK (2.18.0 或更高)
   - 適合的 IDE (如 VS Code、Android Studio 或 IntelliJ IDEA)
   - iOS 開發需要 macOS 和 Xcode
   - Android 開發需要 Android Studio 和 Android SDK

2. **Python 開發環境**
   - Python 3.6+
   - 虛擬環境工具 (venv 或 conda)
   - Flask 和相關依賴

### 後端設定

1. **建立和啟用虛擬環境**:
   ```bash
   cd backend/booking_api
   python3 -m venv venv
   source venv/bin/activate  # 在 Windows 上使用 venv\Scripts\activate
   ```

2. **安裝依賴**:
   ```bash
   pip install -r requirements.txt
   ```

3. **啟動後端伺服器**:
   ```bash
   python src/main.py
   ```

   伺服器將在 http://127.0.0.1:5001 啟動，API 端點位於 /api/v1

### 前端設定

1. **安裝 Flutter 依賴**:
   ```bash
   cd booking_app
   flutter pub get
   ```

2. **在不同平台上執行**:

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

---

## 前端開發指南

### 專案結構

Flutter 應用程式遵循標準的目錄結構，代碼位於 `lib` 目錄下：

```
booking_app/lib/
├── app_config.dart      // 環境配置（API 基礎路徑）
├── main.dart            // 應用程式入口點
├── providers/           // 狀態管理
│   └── auth_provider.dart
├── screens/             // UI 畫面
│   ├── bnb_detail_screen.dart
│   ├── home_screen.dart
│   └── my_bookings_screen.dart
├── services/            // API 服務層
│   ├── api.dart
│   └── bnb_service.dart
└── utils/              // 通用工具函數
    └── date_utils.dart
```

### 關鍵組件說明

#### 1. 狀態管理

應用程式使用 Provider 架構進行狀態管理。主要的狀態提供者是：

- **AuthProvider**：管理使用者身份驗證狀態，包括登入、登出和 JWT 令牌。

```dart
// providers/auth_provider.dart 的核心功能
class AuthProvider extends ChangeNotifier {
  String? _token;
  String? get token => _token;

  Future<bool> login({String? username, String? email, required String password}) async {
    // 處理登入邏輯並存儲令牌
    notifyListeners(); // 通知監聽者狀態更新
  }

  void logout() {
    _token = null;
    notifyListeners();
  }
}
```

#### 2. API 服務層

API 服務層負責與後端 API 通信，主要包括：

- **Api 類**：基礎 HTTP 客戶端，處理通用的 API 請求。
- **BnbService 類**：專門處理與 BnB 和預訂相關的 API 請求。

```dart
// services/api.dart 的核心功能
class Api {
  static Future<http.Response> get(String pathOrUrl, {String? token}) {
    return client.get(_resolve(pathOrUrl), headers: _headers(token));
  }

  static Future<http.Response> post(String pathOrUrl, {String? token, Object? data}) {
    return client.post(_resolve(pathOrUrl), headers: _headers(token), body: data);
  }
}
```

#### 3. 畫面組件

應用程式包含三個主要畫面：

- **HomeScreen**：顯示可用的 BnB 列表，支持搜尋和過濾。
- **BnbDetailScreen**：顯示特定 BnB 的詳細信息，包括圖片、價格、可用性等。
- **MyBookingsScreen**：顯示用戶的預訂歷史。

每個畫面都遵循標準的 Flutter 構建模式，使用 StatelessWidget 或 StatefulWidget。

#### 4. 配置

環境特定配置在 `app_config.dart` 中管理：

```dart
// app_config.dart
const String _kEnvApiBase = String.fromEnvironment('API_BASE');

String get apiBase {
  if (_kEnvApiBase.isNotEmpty) return _kEnvApiBase;
  return Platform.isAndroid ? _kFallbackAndroid : _kFallbackIOS;
}
```

### 新增功能的步驟

1. **添加新的模型**：
   - 在適當的位置創建新的模型類
   - 包含 `fromJson` 和 `toJson` 方法用於序列化

2. **擴展服務層**：
   - 在 `services` 目錄中添加或修改服務類
   - 實現與後端 API 的通信邏輯

3. **添加新的畫面**：
   - 在 `screens` 目錄中創建新的畫面文件
   - 使用適當的 Widget 構建用戶界面
   - 通過 Provider 或參數傳遞獲取數據

4. **更新狀態管理**：
   - 如果需要，在 `providers` 目錄中添加新的狀態提供者
   - 在 `main.dart` 中註冊狀態提供者

### 最佳實踐

1. **保持組件專注**：每個組件只負責一個特定功能。
2. **狀態管理**：使用 Provider 進行跨組件狀態共享。
3. **錯誤處理**：適當處理 API 錯誤並向用戶顯示反饋。
4. **代碼格式**：遵循 Dart 風格指南和最佳實踐。
5. **測試**：為關鍵功能編寫單元測試和 Widget 測試。

---

## 後端開發指南

### 專案結構

Flask 後端使用一個精簡的結構，主要代碼在 `main.py` 中：

```
backend/booking_api/
├── requirements.txt    // Python 依賴
├── src/
│   ├── booking.db      // SQLite 資料庫
│   └── main.py         // Flask 應用程式
└── venv/               // Python 虛擬環境
```

### 關鍵組件說明

#### 1. 數據模型

後端使用 SQLAlchemy ORM 來定義數據模型：

```python
# 三個主要模型
class User(Base):
    __tablename__ = "users"
    id = Column(Integer, primary_key=True)
    username = Column(String, unique=True, index=True)
    email = Column(String, unique=True)
    password_hash = Column(String)

class Bnb(Base):
    __tablename__ = "bnbs"
    id = Column(Integer, primary_key=True)
    name = Column(String)
    location = Column(String)
    price = Column(Integer)
    capacity = Column(Integer)
    image = Column(String)

class Booking(Base):
    __tablename__ = "bookings"
    id = Column(Integer, primary_key=True)
    user_id = Column(Integer, ForeignKey("users.id"))
    bnb_id = Column(Integer, ForeignKey("bnbs.id"))
    check_in_date = Column(Date)
    check_out_date = Column(Date)
    guests_count = Column(Integer)
    special_requests = Column(String, default="")
    status = Column(String, default="active")
    created_at = Column(DateTime, default=datetime.now(timezone.utc))

    user = relationship("User")
    bnb = relationship("Bnb")
```

#### 2. API 端點

後端提供多個 RESTful API 端點：

1. **認證 API**：
   - `POST /api/v1/auth/register`：註冊新用戶
   - `POST /api/v1/auth/login`：登入並獲取令牌
   - `GET /api/v1/auth/profile`：獲取用戶資料
   - `POST /api/v1/auth/dev_one_tap`：開發快速登入

2. **BnB API**：
   - `GET /api/v1/bnbs`：獲取 BnB 列表（支持過濾）
   - `GET /api/v1/bnbs/<id>`：獲取特定 BnB 詳情
   - `GET /api/v1/bnbs/<id>/booked_ranges`：獲取已預訂日期

3. **預訂 API**：
   - `POST /api/v1/bookings`：創建新預訂
   - `GET /api/v1/bookings`：獲取當前用戶的預訂
   - `POST /api/v1/bookings/<id>/cancel`：取消預訂

#### 3. 身份驗證

系統使用 JWT（JSON Web Tokens）進行身份驗證：

```python
def token_for(user_id: int) -> str:
    return jwt.encode(
        {"sub": str(user_id), "exp": datetime.utcnow() + timedelta(minutes=ACCESS_MIN)},
        SECRET, algorithm="HS256"
    )

def decode_token(auth_header: str):
    if not auth_header or not auth_header.startswith("Bearer "):
        return None
    token = auth_header.split(" ", 1)[1]
    try:
        payload = jwt.decode(token, SECRET, algorithms=["HS256"])
        return int(payload["sub"])
    except Exception:
        return None
```

`@auth_required` 裝飾器用於保護需要認證的端點。

#### 4. 數據庫操作

使用 SQLAlchemy 和上下文管理器進行安全的數據庫操作：

```python
@contextmanager
def session_scope():
    """確保每次請求都會 commit/rollback 並 close。"""
    db = SessionLocal()
    try:
        yield db
        db.commit()
    except Exception:
        db.rollback()
        raise
    finally:
        db.close()
```

### 添加新功能的步驟

1. **添加新的模型**：
   - 在 `main.py` 中定義新的 SQLAlchemy 模型類
   - 確保運行 `ensure_schema()` 創建新表

2. **添加新的 API 端點**：
   - 創建新的 Flask 路由函數
   - 考慮是否需要身份驗證
   - 使用 `session_scope()` 上下文管理器處理數據庫操作

3. **更新現有功能**：
   - 修改現有模型或端點功能
   - 遵循相同的錯誤處理和響應格式

### 最佳實踐

1. **保持功能模組化**：每個路由處理特定的 API 端點。
2. **使用上下文管理器**：確保數據庫連接正確關閉。
3. **輸入驗證**：始終驗證用戶輸入以防止安全問題。
4. **明確的錯誤處理**：提供清晰的錯誤消息和適當的 HTTP 狀態碼。
5. **適當的身份驗證**：保護需要認證的端點。

---

## 專案擴展指南

以下是擴展專案功能的一些建議和指導：

### 前端擴展

1. **添加更多篩選選項**：
   - 增強 BnB 搜尋功能，添加更多過濾條件
   - 實現高級搜索功能

2. **用戶資料管理**：
   - 添加用戶資料頁面
   - 實現資料編輯功能

3. **收藏功能**：
   - 允許用戶收藏喜愛的 BnB
   - 添加收藏列表頁面

4. **評價系統**：
   - 實現用戶評價功能
   - 顯示 BnB 的評價和評分

5. **推送通知**：
   - 整合 Firebase Cloud Messaging
   - 發送預訂確認、提醒等通知

### 後端擴展

1. **添加更多模型**：
   - 評價模型
   - 收藏模型
   - 用戶偏好設置

2. **增強身份驗證**：
   - 實現刷新令牌
   - 添加社交媒體登入

3. **添加管理員功能**：
   - BnB 管理端點
   - 用戶管理功能
   - 系統報告

4. **搜尋優化**：
   - 實現全文搜索
   - 地理位置搜尋

5. **支付整合**：
   - 添加支付網關整合
   - 實現實際支付流程

### 部署指南

1. **前端部署**：
   - 使用 Flutter 構建發布版本
   - iOS App Store 和 Google Play Store 發布步驟
   - Web 版本部署到靜態託管服務

2. **後端部署**：
   - 設置生產數據庫
   - 使用 Gunicorn 或 uWSGI 作為 WSGI 服務器
   - Nginx 反向代理配置
   - Docker 容器化部署選項

---

## 常見問題排解

### 後端問題

1. **數據庫連接問題**：
   - 確認 SQLite 文件路徑正確
   - 如使用 MySQL，驗證連接字串和權限

2. **API 端點 404**：
   - 檢查路由定義和 URL 格式
   - 確認 Flask 應用正確運行

3. **身份驗證問題**：
   - 檢查 JWT 令牌格式和過期時間
   - 驗證 SECRET 環境變量設置

### 前端問題

1. **API 連接失敗**：
   - 確認後端伺服器正在運行
   - 驗證 API_BASE 設置正確
   - 檢查網絡權限（特別是在 iOS 和 Android）

2. **UI 渲染問題**：
   - 使用 Flutter Inspector 檢查 Widget 層級
   - 確認數據模型和 UI 正確綁定

3. **狀態管理問題**：
   - 確保 Provider 正確註冊
   - 檢查 notifyListeners() 調用時機

4. **平台特定問題**：
   - iOS: 檢查 Info.plist 配置和權限
   - Android: 檢查 AndroidManifest.xml 和網絡安全配置

---

希望本指南能幫助您理解、使用和擴展 Booking App 專案。如有任何問題，請參考代碼中的註釋或聯繫項目維護者。

祝您開發愉快！