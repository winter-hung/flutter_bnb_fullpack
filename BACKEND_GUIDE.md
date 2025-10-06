# Flask 後端開發詳細指南

本文件提供 BnB Booking App 後端的詳細架構說明和開發指南，適合想要理解或擴展後端功能的開發人員。

## 目錄

1. [後端架構概述](#後端架構概述)
2. [資料庫設計](#資料庫設計)
3. [API 端點詳解](#api-端點詳解)
4. [身份驗證系統](#身份驗證系統)
5. [資料庫操作最佳實踐](#資料庫操作最佳實踐)
6. [擴展功能步驟指南](#擴展功能步驟指南)
7. [測試策略](#測試策略)
8. [部署指南](#部署指南)

---

## 後端架構概述

BnB Booking App 的後端是一個基於 Flask 框架的 RESTful API 服務，使用 SQLAlchemy ORM 進行資料庫操作，JWT 進行身份驗證。整個後端採用單文件結構，所有功能集中在 `main.py` 中。

### 技術棧

- **Web 框架**: Flask
- **ORM**: SQLAlchemy
- **資料庫**: SQLite (開發), MySQL (可選用於生產)
- **身份驗證**: JWT (PyJWT)
- **密碼處理**: passlib (pbkdf2_sha256)
- **跨域資源共享**: Flask-CORS

### 主要功能

1. **使用者管理**: 註冊、登入、查看個人資料
2. **BnB 管理**: 列出、過濾和查看詳細資訊
3. **預訂管理**: 創建、查詢和取消預訂

### 程式碼結構

後端使用單文件結構 (`main.py`)，包含:

- 配置設置
- 資料庫模型
- 上下文管理器
- 輔助函數
- API 路由處理器
- 主程式進入點

---

## 資料庫設計

### 資料庫模型

系統使用三個主要模型:

#### 1. User (使用者)

```python
class User(Base):
    __tablename__ = "users"
    id = Column(Integer, primary_key=True)
    username = Column(String, unique=True, index=True)
    email = Column(String, unique=True)
    password_hash = Column(String)
```

負責存儲使用者帳號資訊，包括唯一的使用者名、電子郵件和密碼雜湊。

#### 2. Bnb (住宿)

```python
class Bnb(Base):
    __tablename__ = "bnbs"
    id = Column(Integer, primary_key=True)
    name = Column(String)
    location = Column(String)
    price = Column(Integer)
    capacity = Column(Integer)
    image = Column(String)
```

儲存住宿資訊，包括名稱、位置、價格、容量和圖片URL。

#### 3. Booking (預訂)

```python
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

記錄預訂資訊，包括關聯的使用者和住宿、入住和退房日期、客人數量、特殊要求和狀態。

### 關聯關係

- 一個 User 可以有多個 Booking (一對多)
- 一個 Bnb 可以有多個 Booking (一對多)
- Booking 同時關聯 User 和 Bnb (多對一)

### 資料庫初始化和遷移

系統使用自動初始化函數 `ensure_schema()` 來確保資料庫結構正確:

```python
def ensure_schema():
    """建立資料表、種子資料、補 created_at 欄位（SQLite 相容寫法）。"""
    Base.metadata.create_all(engine)

    # SQLite 相容性處理
    if DATABASE_URL.startswith("sqlite"):
        from sqlalchemy import text as sql_text
        with engine.connect() as conn:
            cols = [row[1] for row in conn.execute(sql_text("PRAGMA table_info(bookings)")).fetchall()]
            if "created_at" not in cols:
                conn.execute(sql_text("ALTER TABLE bookings ADD COLUMN created_at DATETIME"))
            conn.commit()

    # 種子資料
    with session_scope() as db:
        if db.query(Bnb).count() == 0:
            demo = [
                ("溫馨海景民宿","台東縣成功鎮",2800,2,"https://picsum.photos/seed/a/800/600"),
                # ... 更多示例資料
            ]
            for n,l,p,c,img in demo:
                db.add(Bnb(name=n, location=l, price=p, capacity=c, image=img))
```

此函數:
1. 創建所有必要的資料表
2. 處理 SQLite 特定的相容性問題
3. 添加預設的示例資料

---

## API 端點詳解

### 健康檢查

```python
@app.get("/api/health")
def health():
    return jsonify(status="ok")
```

用於檢查 API 服務是否正常運行。

### 身份驗證 API

#### 1. 註冊

```python
@app.post("/api/v1/auth/register")
def register():
    data = request.get_json() or {}
    username, email, password = data.get("username"), data.get("email"), data.get("password")
    # ... 驗證和處理邏輯
```

- **功能**: 註冊新用戶
- **參數**: username, email, password
- **返回**: 成功訊息或錯誤
- **狀態碼**: 201 (成功), 400 (缺少欄位), 409 (用戶已存在)

#### 2. 登入

```python
@app.post("/api/v1/auth/login")
def login():
    data = request.get_json() or {}
    username, password = data.get("username"), data.get("password")
    # ... 驗證和處理邏輯
```

- **功能**: 驗證用戶並返回 JWT 令牌
- **參數**: username, password
- **返回**: access_token 或錯誤
- **狀態碼**: 200 (成功), 401 (認證失敗)

#### 3. 用戶資料

```python
@app.get("/api/v1/auth/profile")
@auth_required
def profile():
    # ... 獲取和返回用戶資料
```

- **功能**: 獲取當前已認證用戶的資料
- **參數**: 無 (使用 JWT 令牌認證)
- **返回**: 用戶資料
- **狀態碼**: 200 (成功), 401 (未認證)

#### 4. 開發便捷登入

```python
@app.post("/api/v1/auth/dev_one_tap")
def dev_one_tap():
    # ... 創建或獲取 demo 用戶並返回令牌
```

- **功能**: 快速創建/獲取示例用戶並返回令牌 (僅用於開發)
- **參數**: 無
- **返回**: access_token 和用戶資料
- **狀態碼**: 200 (成功)

### BnB API

#### 1. 列出 BnBs

```python
@app.get("/api/v1/bnbs")
def list_bnbs():
    location = request.args.get("location")
    max_price = request.args.get("max_price", type=int)
    min_guests = request.args.get("min_guests", type=int)
    # ... 查詢和過濾邏輯
```

- **功能**: 獲取並過濾 BnB 列表
- **參數**: location (可選), max_price (可選), min_guests (可選)
- **返回**: BnB 列表
- **狀態碼**: 200 (成功)

#### 2. 獲取特定 BnB

```python
@app.get("/api/v1/bnbs/<int:bnb_id>")
def get_bnb(bnb_id):
    # ... 獲取特定 BnB 的資料
```

- **功能**: 獲取特定 BnB 的詳細資料
- **參數**: bnb_id (路徑參數)
- **返回**: BnB 詳情
- **狀態碼**: 200 (成功), 404 (未找到)

#### 3. 已預訂日期範圍

```python
@app.get("/api/v1/bnbs/<int:bnb_id>/booked_ranges")
def booked_ranges(bnb_id):
    # ... 獲取已預訂日期的邏輯
```

- **功能**: 獲取特定 BnB 已被預訂的日期範圍
- **參數**: bnb_id (路徑參數)
- **返回**: 日期範圍列表 (每個包含 start 和 end)
- **狀態碼**: 200 (成功)

### 預訂 API

#### 1. 創建預訂

```python
@app.post("/api/v1/bookings")
@auth_required
def create_booking():
    data = request.get_json() or {}
    # ... 驗證和處理邏輯
    # ... 檢查日期重疊
```

- **功能**: 創建新預訂
- **參數**: bnb_id, check_in_date, check_out_date, guests_count, special_requests (可選)
- **返回**: 新創建的預訂資料
- **狀態碼**: 201 (成功), 400 (無效參數), 409 (日期不可用)

#### 2. 獲取我的預訂

```python
@app.get("/api/v1/bookings")
@auth_required
def my_bookings():
    # ... 獲取當前用戶的預訂
```

- **功能**: 獲取當前用戶的所有預訂
- **參數**: 無 (使用 JWT 令牌認證)
- **返回**: 預訂列表
- **狀態碼**: 200 (成功)

#### 3. 取消預訂

```python
@app.post("/api/v1/bookings/<int:bid>/cancel")
@auth_required
def cancel_booking(bid):
    # ... 驗證和取消邏輯
```

- **功能**: 取消特定預訂
- **參數**: bid (路徑參數)
- **返回**: 更新後的預訂狀態
- **狀態碼**: 200 (成功), 404 (未找到或不屬於當前用戶)

### 調試 API

```python
@app.get("/api/debug/routes")
def debug_routes():
    # ... 列出所有路由
```

- **功能**: 返回所有可用的 API 路由
- **參數**: 無
- **返回**: 路由列表
- **狀態碼**: 200 (成功)

---

## 身份驗證系統

### JWT 處理

系統使用 JWT 進行身份驗證，主要包含以下幾個關鍵組件:

#### 1. 生成令牌

```python
def token_for(user_id: int) -> str:
    return jwt.encode(
        {"sub": str(user_id), "exp": datetime.utcnow() + timedelta(minutes=ACCESS_MIN)},
        SECRET, algorithm="HS256"
    )
```

此函數創建一個包含用戶 ID 和過期時間的 JWT 令牌。

#### 2. 解碼令牌

```python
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

此函數從授權標頭中提取並驗證 JWT 令牌，返回用戶 ID 或無效時返回 None。

#### 3. 身份驗證裝飾器

```python
def auth_required(f):
    def wrapper(*args, **kwargs):
        uid = decode_token(request.headers.get("Authorization", ""))
        if not uid:
            return jsonify(error="missing token"), 401
        request.user_id = uid  # type: ignore
        return f(*args, **kwargs)
    wrapper.__name__ = f.__name__
    return wrapper
```

此裝飾器用於保護需要身份驗證的路由，檢查令牌的有效性並將用戶 ID 存儲在請求對象中。

### 密碼處理

使用 passlib 的 pbkdf2_sha256 進行安全的密碼雜湊:

```python
from passlib.hash import pbkdf2_sha256

# 創建密碼雜湊
password_hash = pbkdf2_sha256.hash(password)

# 驗證密碼
is_valid = pbkdf2_sha256.verify(password, user.password_hash)
```

---

## 資料庫操作最佳實踐

### 會話管理

系統使用上下文管理器確保資料庫會話正確處理:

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

使用方式:

```python
with session_scope() as db:
    # 執行資料庫操作
    user = db.query(User).filter(User.username == username).first()
    # 不需要手動提交或回滾
```

### 資料庫連接配置

系統支援兩種資料庫:

1. **SQLite** (預設開發用):
   ```python
   create_engine(
       DATABASE_URL,
       future=True,
       echo=False,
       poolclass=NullPool,
       connect_args={"check_same_thread": False},
   )
   ```

2. **MySQL** (生產環境選項):
   ```python
   create_engine(
       DATABASE_URL,
       future=True,
       echo=False,
       pool_pre_ping=True,
       pool_size=10,
       max_overflow=20,
       pool_recycle=1800,
   )
   ```

可以通過環境變數 `DATABASE_URL` 切換資料庫:
```bash
# MySQL 範例
export DATABASE_URL="mysql+pymysql://user:pass@host:3306/dbname?charset=utf8mb4"
```

---

## 擴展功能步驟指南

### 1. 添加新模型

步驟:
1. 在 `main.py` 中定義新的 SQLAlchemy 模型類
2. 添加適當的關聯關係
3. 重新運行應用，系統會自動創建新的資料表

範例 (添加評價功能):

```python
class Review(Base):
    __tablename__ = "reviews"
    id = Column(Integer, primary_key=True)
    user_id = Column(Integer, ForeignKey("users.id"))
    bnb_id = Column(Integer, ForeignKey("bnbs.id"))
    rating = Column(Integer)  # 1-5 星評分
    comment = Column(String)
    created_at = Column(DateTime, default=datetime.now(timezone.utc))

    user = relationship("User")
    bnb = relationship("Bnb")
```

### 2. 添加新 API 端點

步驟:
1. 創建新的路由函數
2. 添加適當的 HTTP 方法和 URL
3. 實現業務邏輯
4. 使用 `session_scope()` 處理資料庫操作

範例 (添加評價 API):

```python
@app.post("/api/v1/bnbs/<int:bnb_id>/reviews")
@auth_required
def add_review(bnb_id):
    data = request.get_json() or {}
    rating = data.get("rating")
    comment = data.get("comment", "")

    # 驗證輸入
    if not rating or not isinstance(rating, int) or rating < 1 or rating > 5:
        return jsonify(error="rating must be between 1-5"), 400

    with session_scope() as db:
        # 檢查 BnB 是否存在
        bnb = db.query(Bnb).get(bnb_id)
        if not bnb:
            return jsonify(error="bnb not found"), 404

        # 檢查用戶是否已評價過此 BnB
        existing = db.query(Review).filter(
            Review.user_id == request.user_id,
            Review.bnb_id == bnb_id
        ).first()

        if existing:
            return jsonify(error="you have already reviewed this bnb"), 409

        # 創建新評價
        review = Review(
            user_id=request.user_id,
            bnb_id=bnb_id,
            rating=rating,
            comment=comment
        )
        db.add(review)
        db.flush()

        return jsonify({
            "id": review.id,
            "rating": review.rating,
            "comment": review.comment,
            "created_at": review.created_at.isoformat()
        }), 201
```

### 3. 擴展現有功能

範例 (在 BnB 詳情中添加評價):

```python
@app.get("/api/v1/bnbs/<int:bnb_id>")
def get_bnb(bnb_id):
    with session_scope() as db:
        b = db.query(Bnb).get(bnb_id)
        if not b: return jsonify(error="not found"), 404

        # 獲取評價
        reviews = db.query(Review).filter(Review.bnb_id == bnb_id).all()
        avg_rating = db.query(func.avg(Review.rating)).filter(Review.bnb_id == bnb_id).scalar() or 0

        # 返回帶評價的 BnB 詳情
        return jsonify(
            id=b.id,
            name=b.name,
            location=b.location,
            price=b.price,
            capacity=b.capacity,
            image=b.image,
            average_rating=float(avg_rating),
            reviews=[{
                "id": r.id,
                "user_id": r.user_id,
                "rating": r.rating,
                "comment": r.comment,
                "created_at": r.created_at.isoformat()
            } for r in reviews]
        )
```

---

## 測試策略

### 單元測試

推薦使用 pytest 進行單元測試:

```python
# test_api.py
import pytest
from main import app, Base, engine
from datetime import datetime, timedelta

@pytest.fixture
def client():
    app.config["TESTING"] = True
    with app.test_client() as client:
        # 創建測試資料庫
        Base.metadata.create_all(engine)
        yield client
        # 清理資料庫

def test_health(client):
    response = client.get("/api/health")
    assert response.status_code == 200
    assert response.json == {"status": "ok"}

def test_register(client):
    response = client.post(
        "/api/v1/auth/register",
        json={"username": "testuser", "email": "test@example.com", "password": "testpass"}
    )
    assert response.status_code == 201

def test_login(client):
    # 先註冊
    client.post(
        "/api/v1/auth/register",
        json={"username": "testuser", "email": "test@example.com", "password": "testpass"}
    )

    # 測試登入
    response = client.post(
        "/api/v1/auth/login",
        json={"username": "testuser", "password": "testpass"}
    )
    assert response.status_code == 200
    assert "access_token" in response.json
```

### API 測試

可以使用 Postman 或編寫專用的測試腳本:

```bash
# 使用 curl 測試 API
curl -X GET http://127.0.0.1:5001/api/health

# 註冊
curl -X POST http://127.0.0.1:5001/api/v1/auth/register \
  -H "Content-Type: application/json" \
  -d '{"username":"testuser","email":"test@example.com","password":"testpass"}'

# 登入
curl -X POST http://127.0.0.1:5001/api/v1/auth/login \
  -H "Content-Type: application/json" \
  -d '{"username":"testuser","password":"testpass"}'
```

---

## 部署指南

### 生產環境準備

1. **設定環境變數**:
   ```bash
   export JWT_SECRET="your-secure-secret"
   export ACCESS_MIN=60  # JWT 有效期 (分鐘)
   export DATABASE_URL="your-database-connection-string"
   ```

2. **準備資料庫**:
   - 如使用 MySQL:
     ```bash
     mysql -u root -p
     CREATE DATABASE bnb_booking;
     CREATE USER 'bnb_user'@'localhost' IDENTIFIED BY 'password';
     GRANT ALL PRIVILEGES ON bnb_booking.* TO 'bnb_user'@'localhost';
     FLUSH PRIVILEGES;
     ```

3. **安裝生產依賴**:
   ```bash
   pip install gunicorn
   ```

### 使用 Gunicorn 部署

1. **創建 WSGI 入口點** (`wsgi.py`):
   ```python
   from src.main import app

   if __name__ == "__main__":
       app.run()
   ```

2. **啟動 Gunicorn**:
   ```bash
   gunicorn -w 4 -b 0.0.0.0:5001 wsgi:app
   ```

### Nginx 配置

建立反向代理:

```nginx
server {
    listen 80;
    server_name your-domain.com;

    location / {
        proxy_pass http://127.0.0.1:5001;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
```

### Docker 部署

創建 Dockerfile:

```dockerfile
FROM python:3.9-slim

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
RUN pip install gunicorn

COPY . .

ENV JWT_SECRET="change-this-in-production"
ENV ACCESS_MIN=60
ENV DATABASE_URL="sqlite:///src/booking.db"

EXPOSE 5001

CMD ["gunicorn", "-w", "4", "-b", "0.0.0.0:5001", "wsgi:app"]
```

構建和運行:

```bash
docker build -t bnb-backend .
docker run -p 5001:5001 bnb-backend
```

---

希望本指南能幫助您了解和擴展 BnB Booking App 的後端。如有任何問題，請參考代碼中的註釋或聯繫項目維護者。