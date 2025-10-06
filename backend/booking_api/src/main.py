
# main.py  (覆蓋你現有的後端檔案)
from flask import Flask, request, jsonify
from flask_cors import CORS
from datetime import datetime, timedelta, timezone
from contextlib import contextmanager
import os, jwt

from passlib.hash import pbkdf2_sha256
from sqlalchemy import (
    create_engine, Column, Integer, String, Date, DateTime,
    ForeignKey, and_
)
from sqlalchemy.orm import sessionmaker, declarative_base, relationship
from sqlalchemy.pool import NullPool

# -----------------------------
# Config
# -----------------------------
SECRET = os.getenv("JWT_SECRET", "dev-secret")
ACCESS_MIN = int(os.getenv("ACCESS_MIN", "60"))

# 預設用 SQLite；若要 MySQL 請設環境變數：
# DATABASE_URL="mysql+pymysql://user:pass@host:3306/dbname?charset=utf8mb4"
DATABASE_URL = os.getenv("DATABASE_URL", "sqlite:///booking.db")

# -----------------------------
# SQLAlchemy Base / Engine / Session
# -----------------------------
Base = declarative_base()

def build_engine():
    if DATABASE_URL.startswith("sqlite"):
        # 開發最穩：不用連線池，避免 QueuePool 堆積
        return create_engine(
            DATABASE_URL,
            future=True,
            echo=False,
            poolclass=NullPool,
            connect_args={"check_same_thread": False},
        )
    else:
        # 連到 MySQL 時建議的連線池設定
        return create_engine(
            DATABASE_URL,
            future=True,
            echo=False,
            pool_pre_ping=True,
            pool_size=10,
            max_overflow=20,
            pool_recycle=1800,
        )

engine = build_engine()
SessionLocal = sessionmaker(bind=engine, expire_on_commit=False, future=True)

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

# -----------------------------
# Models
# -----------------------------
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

# -----------------------------
# App
# -----------------------------
app = Flask(__name__)
CORS(app, resources={r"/api/*": {"origins": ["http://localhost:*", "http://127.0.0.1:*"]}})

# -----------------------------
# Helpers
# -----------------------------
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

def auth_required(f):
    def wrapper(*args, **kwargs):
        uid = decode_token(request.headers.get("Authorization", ""))
        if not uid:
            return jsonify(error="missing token"), 401
        request.user_id = uid  # type: ignore
        return f(*args, **kwargs)
    wrapper.__name__ = f.__name__
    return wrapper

def ensure_schema():
    """建立資料表、種子資料、補 created_at 欄位（SQLite 相容寫法）。"""
    Base.metadata.create_all(engine)

    # ---- SQLite：用 PRAGMA 檢查欄位是否存在，再決定是否 ALTER ----
    if DATABASE_URL.startswith("sqlite"):
        from sqlalchemy import text as sql_text
        with engine.connect() as conn:
            cols = [row[1] for row in conn.execute(sql_text("PRAGMA table_info(bookings)")).fetchall()]
            if "created_at" not in cols:
                conn.execute(sql_text("ALTER TABLE bookings ADD COLUMN created_at DATETIME"))
            conn.commit()

    # ---- Demo 種子 ----
    with session_scope() as db:
        if db.query(Bnb).count() == 0:
            demo = [
                ("溫馨海景民宿","台東縣成功鎮",2800,2,"https://picsum.photos/seed/a/800/600"),
                ("山中小木屋","南投縣仁愛鄉",3200,4,"https://picsum.photos/seed/b/800/600"),
                ("現代風格公寓","台北市信義區",2200,2,"https://picsum.photos/seed/c/800/600"),
                ("豪華度假別墅","墾丁國家公園",8800,6,"https://picsum.photos/seed/d/800/600"),
                ("湖畔小屋","花蓮縣壽豐鄉",2600,3,"https://picsum.photos/seed/e/800/600"),
            ]
            for n,l,p,c,img in demo:
                db.add(Bnb(name=n, location=l, price=p, capacity=c, image=img))

# -----------------------------
# Routes
# -----------------------------
@app.get("/api/health")
def health():
    return jsonify(status="ok")

# --- Auth ---
@app.post("/api/v1/auth/register")
def register():
    data = request.get_json() or {}
    username, email, password = data.get("username"), data.get("email"), data.get("password")
    if not all([username, email, password]):
        return jsonify(error="missing fields"), 400
    with session_scope() as db:
        if db.query(User).filter((User.username == username) | (User.email == email)).first():
            return jsonify(error="user exists"), 409
        user = User(username=username, email=email, password_hash=pbkdf2_sha256.hash(password))
        db.add(user)
    return jsonify(message="ok"), 201

@app.post("/api/v1/auth/login")
def login():
    data = request.get_json() or {}
    username, password = data.get("username"), data.get("password")
    with session_scope() as db:
        user = db.query(User).filter(User.username == username).first()
        if not user or not pbkdf2_sha256.verify(password, user.password_hash):
            return jsonify(error="invalid credentials"), 401
        return jsonify(access_token=token_for(user.id))

@app.get("/api/v1/auth/profile")
@auth_required
def profile():
    with session_scope() as db:
        u = db.query(User).get(request.user_id)
        return jsonify(id=u.id, username=u.username, email=u.email)

@app.post("/api/v1/auth/dev_one_tap")
def dev_one_tap():
    """開發用一鍵登入：沒有 demo 使用者就新建，有就直接發 token。"""
    with session_scope() as db:
        u = db.query(User).filter(User.username == "demo").first()
        if not u:
            u = User(username="demo", email="demo@example.com", password_hash=pbkdf2_sha256.hash("demo"))
            db.add(u); db.flush()
        return jsonify(access_token=token_for(u.id), user={"id": u.id, "username": u.username})

# --- Bnbs ---
@app.get("/api/v1/bnbs")
def list_bnbs():
    location = request.args.get("location")
    max_price = request.args.get("max_price", type=int)
    min_guests = request.args.get("min_guests", type=int)
    with session_scope() as db:
        q = db.query(Bnb)
        if location: q = q.filter(Bnb.location.contains(location))
        if max_price is not None: q = q.filter(Bnb.price <= max_price)
        if min_guests is not None: q = q.filter(Bnb.capacity >= min_guests)
        items = q.all()
        return jsonify([{"id":b.id,"name":b.name,"location":b.location,"price":b.price,"capacity":b.capacity,"image":b.image} for b in items])

@app.get("/api/v1/bnbs/<int:bnb_id>")
def get_bnb(bnb_id):
    with session_scope() as db:
        b = db.query(Bnb).get(bnb_id)
        if not b: return jsonify(error="not found"), 404
        return jsonify(id=b.id, name=b.name, location=b.location, price=b.price, capacity=b.capacity, image=b.image)

@app.get("/api/v1/bnbs/<int:bnb_id>/booked_ranges")
def booked_ranges(bnb_id):
    """回傳已被預訂的日期區間（半開：start 含當天、end 不含當天）。"""
    with session_scope() as db:
        arr = db.query(Booking).filter(
            Booking.bnb_id==bnb_id,
            Booking.status=="active"
        ).all()
        out = []
        for x in arr:
            out.append({
                "start": x.check_in_date.isoformat(),
                "end": x.check_out_date.isoformat()
            })
        return jsonify(out)

# --- Bookings ---
def booking_to_json(x: Booking):
    # 讓舊資料（沒有 tz 的 naive datetime）也視為 UTC
    if x.created_at is not None:
        if x.created_at.tzinfo is None:
            ca = x.created_at.replace(tzinfo=timezone.utc)
        else:
            ca = x.created_at.astimezone(timezone.utc)
        created_iso = ca.isoformat().replace("+00:00", "Z")
    else:
        created_iso = None

    return {
        "id": x.id,
        "bnb_id": x.bnb_id,
        "check_in_date": x.check_in_date.isoformat(),
        "check_out_date": x.check_out_date.isoformat(),
        "guests_count": x.guests_count,
        "special_requests": x.special_requests or "",
        "status": x.status,
        "created_at": created_iso,
    }

@app.post("/api/v1/bookings")
@auth_required
def create_booking():
    data = request.get_json() or {}
    try:
        bnb_id = int(data["bnb_id"])
        ci = datetime.strptime(data["check_in_date"], "%Y-%m-%d").date()
        co = datetime.strptime(data["check_out_date"], "%Y-%m-%d").date()
        guests = int(data["guests_count"])
    except Exception:
        return jsonify(error="invalid payload"), 400
    if not (ci < co and guests >= 1):
        return jsonify(error="invalid date/guests"), 400

    with session_scope() as db:
        # 日期重疊檢查（半開）
        overlap = db.query(Booking).filter(
            Booking.bnb_id==bnb_id,
            Booking.status=="active",
            and_(Booking.check_in_date < co, Booking.check_out_date > ci)
        ).first()
        if overlap:
            return jsonify(error="date not available"), 409
        bk = Booking(
            user_id=request.user_id, bnb_id=bnb_id,
            check_in_date=ci, check_out_date=co,
            guests_count=guests,
            special_requests=(data.get("special_requests") or "").strip(),
            status="active", created_at=datetime.utcnow()
        )
        db.add(bk); db.flush()
        return jsonify(booking_to_json(bk)), 201

@app.get("/api/v1/bookings")
@auth_required
def my_bookings():
    with session_scope() as db:
        arr = db.query(Booking).filter(Booking.user_id==request.user_id).order_by(Booking.id.desc()).all()
        return jsonify([booking_to_json(x) for x in arr])

@app.post("/api/v1/bookings/<int:bid>/cancel")
@auth_required
def cancel_booking(bid):
    with session_scope() as db:
        bk = db.query(Booking).get(bid)
        if not bk or bk.user_id != request.user_id:
            return jsonify(error="not found"), 404
        bk.status = "cancelled"
        return jsonify(id=bk.id, status=bk.status)

# --- Debug ---
@app.get("/api/debug/routes")
def debug_routes():
    routes = []
    for r in app.url_map.iter_rules():
        methods = sorted([m for m in r.methods if m in {"GET","POST","PUT","DELETE"}])
        routes.append({"rule": r.rule, "methods": methods})
    return jsonify(routes)

# -----------------------------
# Main
# -----------------------------
if __name__ == "__main__":
    ensure_schema()
    app.run(host="0.0.0.0", port=5001, debug=True)