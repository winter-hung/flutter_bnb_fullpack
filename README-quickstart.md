
# BnB Booking (Flutter + Flask) — 完整包

## 後端啟動
```bash
cd backend/booking_api
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
python src/main.py
```
後端會在 http://127.0.0.1:5001

## 前端啟動
```bash
cd booking_app
flutter pub get
# iOS
flutter run -d ios --dart-define=API_BASE=http://127.0.0.1:5001/api/v1
# Android
flutter run -d android --dart-define=API_BASE=http://10.0.2.2:5001/api/v1
# macOS
flutter run -d macos --dart-define=API_BASE=http://127.0.0.1:5001/api/v1
# Web
flutter run -d chrome --dart-define=API_BASE=http://localhost:5001/api/v1
```

## 備註
- 第一次跑 iOS/Android 可能需要安裝 CocoaPods / Android SDK。
- 如遇到 iOS ATS 或 Android 明文 HTTP 限制，請依我在聊天中提供的設定開放（開發期）。
