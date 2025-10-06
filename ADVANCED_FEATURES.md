# BnB Booking App 進階功能開發指南

本文件提供了擴展 BnB Booking App 功能的詳細指導，包括具體實施步驟、代碼示例和最佳實踐。無論您想增強現有功能還是添加全新特性，本指南都能為您提供清晰的方向。

## 目錄

1. [用戶體驗增強](#用戶體驗增強)
2. [功能擴展](#功能擴展)
3. [應用性能優化](#應用性能優化)
4. [安全性強化](#安全性強化)
5. [API 集成](#api-集成)
6. [進階部署策略](#進階部署策略)

---

## 用戶體驗增強

### 1. 實現主題切換 (淺色/深色模式)

#### 前端實現

1. **創建主題數據模型**:

```dart
// lib/models/app_theme.dart
import 'package:flutter/material.dart';

class AppTheme {
  final ThemeData lightTheme;
  final ThemeData darkTheme;

  const AppTheme({
    required this.lightTheme,
    required this.darkTheme,
  });

  factory AppTheme.defaultTheme() {
    return AppTheme(
      lightTheme: ThemeData(
        brightness: Brightness.light,
        primarySwatch: Colors.blue,
        // 其他主題設置
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.blue,
        // 深色主題設置
      ),
    );
  }
}
```

2. **創建主題提供者**:

```dart
// lib/providers/theme_provider.dart
import 'package:flutter/material.dart';
import '../models/app_theme.dart';

class ThemeProvider extends ChangeNotifier {
  bool _isDarkMode = false;
  AppTheme _appTheme = AppTheme.defaultTheme();

  bool get isDarkMode => _isDarkMode;
  ThemeData get currentTheme => _isDarkMode ? _appTheme.darkTheme : _appTheme.lightTheme;

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }
}
```

3. **在 main.dart 中集成**:

```dart
// lib/main.dart
// 在 providers 列表中添加
ChangeNotifierProvider<ThemeProvider>(create: (_) => ThemeProvider()),

// 修改 MaterialApp
Consumer<ThemeProvider>(
  builder: (context, themeProvider, child) {
    return MaterialApp(
      title: 'Bnb',
      theme: themeProvider.currentTheme,
      // ...其他設置
    );
  },
),
```

4. **添加主題切換按鈕**:

```dart
// 在適當的 UI 位置添加
IconButton(
  icon: Icon(themeProvider.isDarkMode ? Icons.light_mode : Icons.dark_mode),
  onPressed: () {
    Provider.of<ThemeProvider>(context, listen: false).toggleTheme();
  },
),
```

#### 持久化主題偏好

使用 `shared_preferences` 儲存用戶主題選擇:

1. **添加依賴**:

```yaml
# pubspec.yaml
dependencies:
  shared_preferences: ^2.1.0
```

2. **修改主題提供者**:

```dart
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  static const String _key = 'is_dark_mode';
  bool _isDarkMode = false;

  ThemeProvider() {
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    _isDarkMode = prefs.getBool(_key) ?? false;
    notifyListeners();
  }

  Future<void> toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, _isDarkMode);
    notifyListeners();
  }
}
```

### 2. 實現多語言支持

#### 前端實現

1. **添加依賴**:

```yaml
# pubspec.yaml
dependencies:
  flutter_localizations:
    sdk: flutter
  intl: ^0.18.0
```

2. **創建語言配置**:

```dart
// lib/l10n/app_localizations.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const _localizedValues = {
    'en': {
      'appTitle': 'BnB Booking',
      'home': 'Home',
      'bookings': 'My Bookings',
      // 其他翻譯
    },
    'zh': {
      'appTitle': 'BnB 訂房',
      'home': '首頁',
      'bookings': '我的訂單',
      // 其他翻譯
    },
  };

  String get appTitle => _localizedValues[locale.languageCode]?['appTitle'] ?? 'BnB Booking';
  String get home => _localizedValues[locale.languageCode]?['home'] ?? 'Home';
  String get bookings => _localizedValues[locale.languageCode]?['bookings'] ?? 'My Bookings';

  // 添加更多翻譯
}

class AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['en', 'zh'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) {
    return Future.value(AppLocalizations(locale));
  }

  @override
  bool shouldReload(covariant LocalizationsDelegate<AppLocalizations> old) => false;
}
```

3. **創建語言提供者**:

```dart
// lib/providers/locale_provider.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleProvider extends ChangeNotifier {
  static const String _key = 'language_code';
  Locale _locale = const Locale('en');

  Locale get locale => _locale;

  LocaleProvider() {
    _loadLocale();
  }

  Future<void> _loadLocale() async {
    final prefs = await SharedPreferences.getInstance();
    final languageCode = prefs.getString(_key) ?? 'en';
    _locale = Locale(languageCode);
    notifyListeners();
  }

  Future<void> setLocale(Locale locale) async {
    if (!['en', 'zh'].contains(locale.languageCode)) return;

    _locale = locale;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, locale.languageCode);
    notifyListeners();
  }
}
```

4. **在 main.dart 中集成**:

```dart
// lib/main.dart
// 在 providers 列表中添加
ChangeNotifierProvider<LocaleProvider>(create: (_) => LocaleProvider()),

// 修改 MaterialApp
Consumer<LocaleProvider>(
  builder: (context, localeProvider, child) {
    return MaterialApp(
      locale: localeProvider.locale,
      supportedLocales: const [
        Locale('en'),
        Locale('zh'),
      ],
      localizationsDelegates: const [
        AppLocalizationsDelegate(),
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      // ...其他設置
    );
  },
),
```

5. **添加語言切換選項**:

```dart
// 在設置頁面或其他適當位置
DropdownButton<Locale>(
  value: Provider.of<LocaleProvider>(context).locale,
  items: [
    DropdownMenuItem(
      value: const Locale('en'),
      child: Text('English'),
    ),
    DropdownMenuItem(
      value: const Locale('zh'),
      child: Text('中文'),
    ),
  ],
  onChanged: (locale) {
    if (locale != null) {
      Provider.of<LocaleProvider>(context, listen: false).setLocale(locale);
    }
  },
),
```

---

## 功能擴展

### 1. 實現評價和評分系統

#### 後端實現

1. **添加評價模型**:

```python
# 在 main.py 中添加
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

2. **添加 API 端點**:

```python
# 創建評價
@app.post("/api/v1/bnbs/<int:bnb_id>/reviews")
@auth_required
def add_review(bnb_id):
    data = request.get_json() or {}
    rating = data.get("rating")
    comment = data.get("comment", "")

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

# 獲取 BnB 的評價
@app.get("/api/v1/bnbs/<int:bnb_id>/reviews")
def get_reviews(bnb_id):
    with session_scope() as db:
        # 檢查 BnB 是否存在
        bnb = db.query(Bnb).get(bnb_id)
        if not bnb:
            return jsonify(error="bnb not found"), 404

        # 獲取評價列表
        reviews = db.query(Review).filter(Review.bnb_id == bnb_id).all()

        # 計算平均評分
        from sqlalchemy import func
        avg_rating = db.query(func.avg(Review.rating)).filter(
            Review.bnb_id == bnb_id
        ).scalar() or 0

        return jsonify({
            "average_rating": float(avg_rating),
            "reviews": [{
                "id": r.id,
                "user_id": r.user_id,
                "rating": r.rating,
                "comment": r.comment,
                "created_at": r.created_at.isoformat()
            } for r in reviews]
        })
```

#### 前端實現

1. **創建評價模型**:

```dart
// lib/models/review.dart
class Review {
  final int id;
  final int userId;
  final int rating;
  final String comment;
  final DateTime createdAt;

  Review({
    required this.id,
    required this.userId,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: json['id'] as int,
      userId: json['user_id'] as int,
      rating: json['rating'] as int,
      comment: json['comment'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}
```

2. **擴展 BnB 服務**:

```dart
// lib/services/bnb_service.dart
// 添加這些方法

Future<List<Review>> getReviews(int bnbId) async {
  final resp = await http.get(_u('/bnbs/$bnbId/reviews'), headers: _headers());
  if (resp.statusCode != 200) {
    throw Exception('Failed to get reviews: ${resp.statusCode} ${resp.body}');
  }
  final data = jsonDecode(resp.body);
  final reviews = (data['reviews'] as List)
      .map((reviewJson) => Review.fromJson(reviewJson))
      .toList();
  return reviews;
}

Future<bool> addReview(int bnbId, int rating, String comment) async {
  final resp = await http.post(
    _u('/bnbs/$bnbId/reviews'),
    headers: _headers(),
    body: jsonEncode({
      'rating': rating,
      'comment': comment,
    }),
  );
  return resp.statusCode == 201;
}
```

3. **創建評價 UI**:

```dart
// lib/widgets/review_list.dart
class ReviewList extends StatelessWidget {
  final int bnbId;

  const ReviewList({Key? key, required this.bnbId}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final bnbService = Provider.of<BnbService>(context, listen: false);

    return FutureBuilder<List<Review>>(
      future: bnbService.getReviews(bnbId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        final reviews = snapshot.data!;

        if (reviews.isEmpty) {
          return const Center(child: Text('No reviews yet'));
        }

        return ListView.builder(
          itemCount: reviews.length,
          itemBuilder: (context, index) {
            final review = reviews[index];
            return Card(
              margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        // 顯示星星評分
                        ...List.generate(5, (index) {
                          return Icon(
                            index < review.rating ? Icons.star : Icons.star_border,
                            color: Colors.amber,
                          );
                        }),
                        const Spacer(),
                        Text(
                          DateFormat('yyyy-MM-dd').format(review.createdAt),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(review.comment),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
```

4. **添加寫評價對話框**:

```dart
// 在適當的頁面添加
Future<void> _showReviewDialog(BuildContext context, int bnbId) async {
  int rating = 5;
  final commentController = TextEditingController();

  return showDialog<void>(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: const Text('Write a Review'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              StatefulBuilder(
                builder: (context, setState) {
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (index) {
                      return IconButton(
                        icon: Icon(
                          index < rating ? Icons.star : Icons.star_border,
                          color: Colors.amber,
                        ),
                        onPressed: () {
                          setState(() {
                            rating = index + 1;
                          });
                        },
                      );
                    }),
                  );
                },
              ),
              TextField(
                controller: commentController,
                decoration: const InputDecoration(
                  labelText: 'Your Review',
                  hintText: 'Tell us about your experience',
                ),
                maxLines: 3,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            child: const Text('Cancel'),
            onPressed: () {
              Navigator.of(context).pop();
            },
          ),
          TextButton(
            child: const Text('Submit'),
            onPressed: () async {
              final success = await Provider.of<BnbService>(context, listen: false)
                  .addReview(bnbId, rating, commentController.text);
              Navigator.of(context).pop();
              if (success) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Review submitted successfully')),
                );
                // 可能需要刷新評價列表
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Failed to submit review')),
                );
              }
            },
          ),
        ],
      );
    },
  );
}
```

### 2. 實現收藏功能

#### 後端實現

1. **添加收藏模型**:

```python
# 在 main.py 中添加
class Favorite(Base):
    __tablename__ = "favorites"
    id = Column(Integer, primary_key=True)
    user_id = Column(Integer, ForeignKey("users.id"))
    bnb_id = Column(Integer, ForeignKey("bnbs.id"))
    created_at = Column(DateTime, default=datetime.now(timezone.utc))

    user = relationship("User")
    bnb = relationship("Bnb")
```

2. **添加 API 端點**:

```python
# 添加/移除收藏
@app.post("/api/v1/bnbs/<int:bnb_id>/favorite")
@auth_required
def toggle_favorite(bnb_id):
    with session_scope() as db:
        # 檢查 BnB 是否存在
        bnb = db.query(Bnb).get(bnb_id)
        if not bnb:
            return jsonify(error="bnb not found"), 404

        # 查詢現有收藏
        favorite = db.query(Favorite).filter(
            Favorite.user_id == request.user_id,
            Favorite.bnb_id == bnb_id
        ).first()

        if favorite:
            # 如果已收藏，則移除
            db.delete(favorite)
            return jsonify({"is_favorite": False})
        else:
            # 如果未收藏，則添加
            favorite = Favorite(
                user_id=request.user_id,
                bnb_id=bnb_id
            )
            db.add(favorite)
            return jsonify({"is_favorite": True})

# 獲取收藏列表
@app.get("/api/v1/favorites")
@auth_required
def get_favorites():
    with session_scope() as db:
        favorites = db.query(Favorite).filter(
            Favorite.user_id == request.user_id
        ).all()

        # 獲取相應的 BnB 詳情
        bnbs = []
        for fav in favorites:
            b = db.query(Bnb).get(fav.bnb_id)
            if b:
                bnbs.append({
                    "id": b.id,
                    "name": b.name,
                    "location": b.location,
                    "price": b.price,
                    "capacity": b.capacity,
                    "image": b.image,
                    "favorite_id": fav.id,
                    "favorite_created_at": fav.created_at.isoformat(),
                })

        return jsonify(bnbs)

# 檢查 BnB 是否被收藏
@app.get("/api/v1/bnbs/<int:bnb_id>/favorite")
@auth_required
def check_favorite(bnb_id):
    with session_scope() as db:
        favorite = db.query(Favorite).filter(
            Favorite.user_id == request.user_id,
            Favorite.bnb_id == bnb_id
        ).first()

        return jsonify({"is_favorite": favorite is not None})
```

#### 前端實現

1. **擴展 BnB 模型**:

```dart
// lib/models/bnb.dart
class Bnb {
  // 現有屬性
  final int id;
  final String name;
  final String location;
  final int price;
  final int capacity;
  final String image;
  // 新增屬性
  bool isFavorite;

  Bnb({
    required this.id,
    required this.name,
    required this.location,
    required this.price,
    required this.capacity,
    required this.image,
    this.isFavorite = false,
  });

  // 更新 fromJson 方法
  factory Bnb.fromJson(Map<String, dynamic> json) {
    return Bnb(
      id: json['id'] as int,
      name: json['name'] as String,
      location: json['location'] as String,
      price: json['price'] as int,
      capacity: json['capacity'] as int,
      image: json['image'] as String,
      isFavorite: json['is_favorite'] as bool? ?? false,
    );
  }
}
```

2. **擴展 BnB 服務**:

```dart
// lib/services/bnb_service.dart
// 添加這些方法

Future<bool> toggleFavorite(int bnbId) async {
  final resp = await http.post(_u('/bnbs/$bnbId/favorite'), headers: _headers());
  if (resp.statusCode != 200) {
    throw Exception('Failed to toggle favorite: ${resp.statusCode} ${resp.body}');
  }
  final data = jsonDecode(resp.body);
  return data['is_favorite'] as bool;
}

Future<bool> checkFavorite(int bnbId) async {
  final resp = await http.get(_u('/bnbs/$bnbId/favorite'), headers: _headers());
  if (resp.statusCode != 200) {
    throw Exception('Failed to check favorite: ${resp.statusCode} ${resp.body}');
  }
  final data = jsonDecode(resp.body);
  return data['is_favorite'] as bool;
}

Future<List<Bnb>> getFavorites() async {
  final resp = await http.get(_u('/favorites'), headers: _headers());
  if (resp.statusCode != 200) {
    throw Exception('Failed to get favorites: ${resp.statusCode} ${resp.body}');
  }
  final data = jsonDecode(resp.body) as List;
  return data.map((bnbJson) => Bnb.fromJson(bnbJson)).toList();
}
```

3. **添加收藏功能 UI**:

```dart
// 在 BnB 卡片或詳情頁面中添加收藏按鈕
FutureBuilder<bool>(
  future: Provider.of<BnbService>(context, listen: false).checkFavorite(bnb.id),
  builder: (context, snapshot) {
    final isFavorite = snapshot.data ?? false;

    return IconButton(
      icon: Icon(
        isFavorite ? Icons.favorite : Icons.favorite_border,
        color: isFavorite ? Colors.red : null,
      ),
      onPressed: () async {
        final newStatus = await Provider.of<BnbService>(context, listen: false)
            .toggleFavorite(bnb.id);

        // 可選：顯示操作結果
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(newStatus ? 'Added to favorites' : 'Removed from favorites'),
            duration: const Duration(seconds: 1),
          ),
        );
      },
    );
  },
);
```

4. **添加收藏頁面**:

```dart
// lib/screens/favorites_screen.dart
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final bnbService = Provider.of<BnbService>(context, listen: false);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Favorites'),
      ),
      body: FutureBuilder<List<Bnb>>(
        future: bnbService.getFavorites(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final favorites = snapshot.data!;

          if (favorites.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.favorite_border, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text('No favorites yet'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pushReplacementNamed('/home');
                    },
                    child: const Text('Explore BnBs'),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            itemCount: favorites.length,
            itemBuilder: (context, index) {
              final bnb = favorites[index];
              return BnbCard(bnb: bnb); // 可重用的 BnB 卡片元件
            },
          );
        },
      ),
    );
  }
}
```

---

## 應用性能優化

### 1. 圖片加載和緩存優化

使用 `cached_network_image` 套件可顯著提升圖片加載性能:

```dart
// pubspec.yaml 依賴
dependencies:
  cached_network_image: ^3.3.0

// 使用方法
CachedNetworkImage(
  imageUrl: bnb.image,
  placeholder: (context, url) => const Center(
    child: CircularProgressIndicator(),
  ),
  errorWidget: (context, url, error) => const Icon(Icons.error),
  fit: BoxFit.cover,
)
```

### 2. 分頁加載

實現分頁加載可以優化大量數據的顯示:

#### 後端實現

```python
@app.get("/api/v1/bnbs")
def list_bnbs():
    location = request.args.get("location")
    max_price = request.args.get("max_price", type=int)
    min_guests = request.args.get("min_guests", type=int)

    # 分頁參數
    page = request.args.get("page", 1, type=int)
    per_page = request.args.get("per_page", 10, type=int)

    # 限制 per_page 最大值，防止過大的請求
    per_page = min(per_page, 50)

    with session_scope() as db:
        q = db.query(Bnb)
        if location: q = q.filter(Bnb.location.contains(location))
        if max_price is not None: q = q.filter(Bnb.price <= max_price)
        if min_guests is not None: q = q.filter(Bnb.capacity >= min_guests)

        # 計算總數
        total = q.count()

        # 分頁
        items = q.offset((page - 1) * per_page).limit(per_page).all()

        return jsonify({
            "items": [{"id":b.id,"name":b.name,"location":b.location,"price":b.price,
                      "capacity":b.capacity,"image":b.image} for b in items],
            "pagination": {
                "page": page,
                "per_page": per_page,
                "total": total,
                "pages": (total + per_page - 1) // per_page,
            }
        })
```

#### 前端實現

```dart
// lib/screens/home_screen.dart
class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Bnb> _bnbs = [];
  bool _isLoading = false;
  bool _hasMore = true;
  int _currentPage = 1;
  final int _perPage = 10;

  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _loadBnbs();

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200 &&
          !_isLoading &&
          _hasMore) {
        _loadMoreBnbs();
      }
    });
  }

  Future<void> _loadBnbs() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final result = await Provider.of<BnbService>(context, listen: false)
          .getBnbs(page: 1, perPage: _perPage);

      setState(() {
        _bnbs.clear();
        _bnbs.addAll(result.items);
        _currentPage = 1;
        _hasMore = _currentPage < result.pagination.pages;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      // 顯示錯誤
    }
  }

  Future<void> _loadMoreBnbs() async {
    if (_isLoading || !_hasMore) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final result = await Provider.of<BnbService>(context, listen: false)
          .getBnbs(page: _currentPage + 1, perPage: _perPage);

      setState(() {
        _bnbs.addAll(result.items);
        _currentPage++;
        _hasMore = _currentPage < result.pagination.pages;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      // 顯示錯誤
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // ... 其他 UI 元素
      body: RefreshIndicator(
        onRefresh: _loadBnbs,
        child: ListView.builder(
          controller: _scrollController,
          itemCount: _bnbs.length + (_hasMore ? 1 : 0),
          itemBuilder: (context, index) {
            if (index < _bnbs.length) {
              return BnbCard(bnb: _bnbs[index]);
            } else {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(8.0),
                  child: CircularProgressIndicator(),
                ),
              );
            }
          },
        ),
      ),
    );
  }
}
```

### 3. 本地數據緩存

使用 `hive` 或 `sqflite` 進行數據本地緩存，減少 API 請求:

```dart
// pubspec.yaml 依賴
dependencies:
  hive: ^2.2.3
  hive_flutter: ^1.1.0
  path_provider: ^2.0.15

// 初始化 Hive
Future<void> initHive() async {
  final appDocumentDir = await getApplicationDocumentsDirectory();
  Hive.init(appDocumentDir.path);
  Hive.registerAdapter(BnbAdapter()); // 自定義 adapter
}

// 緩存 BnB 列表
Future<void> cacheBnbs(List<Bnb> bnbs) async {
  final box = await Hive.openBox<Bnb>('bnbs');
  await box.clear();
  await box.addAll(bnbs);
}

// 從緩存讀取 BnB 列表
Future<List<Bnb>> getCachedBnbs() async {
  final box = await Hive.openBox<Bnb>('bnbs');
  return box.values.toList();
}
```

---

## 安全性強化

### 1. 實現 JWT 刷新機制

#### 後端實現

```python
# 添加刷新令牌模型
class RefreshToken(Base):
    __tablename__ = "refresh_tokens"
    id = Column(Integer, primary_key=True)
    user_id = Column(Integer, ForeignKey("users.id"))
    token = Column(String, unique=True)
    expires_at = Column(DateTime)
    created_at = Column(DateTime, default=datetime.now(timezone.utc))

    user = relationship("User")

# 生成刷新令牌
def create_refresh_token(user_id: int) -> str:
    token = secrets.token_urlsafe(40)
    expires_at = datetime.utcnow() + timedelta(days=30)

    with session_scope() as db:
        refresh_token = RefreshToken(
            user_id=user_id,
            token=token,
            expires_at=expires_at
        )
        db.add(refresh_token)

    return token

# 驗證刷新令牌
def verify_refresh_token(token: str):
    with session_scope() as db:
        refresh_token = db.query(RefreshToken).filter(
            RefreshToken.token == token,
            RefreshToken.expires_at > datetime.utcnow()
        ).first()

        if not refresh_token:
            return None

        return refresh_token.user_id

# 添加刷新令牌端點
@app.post("/api/v1/auth/refresh")
def refresh_token():
    data = request.get_json() or {}
    token = data.get("refresh_token")

    if not token:
        return jsonify(error="missing refresh token"), 400

    user_id = verify_refresh_token(token)
    if not user_id:
        return jsonify(error="invalid or expired refresh token"), 401

    # 生成新的訪問令牌
    access_token = token_for(user_id)

    return jsonify(access_token=access_token)

# 修改登入端點，返回刷新令牌
@app.post("/api/v1/auth/login")
def login():
    data = request.get_json() or {}
    username, password = data.get("username"), data.get("password")
    with session_scope() as db:
        user = db.query(User).filter(User.username == username).first()
        if not user or not pbkdf2_sha256.verify(password, user.password_hash):
            return jsonify(error="invalid credentials"), 401

        # 生成訪問令牌和刷新令牌
        access_token = token_for(user.id)
        refresh_token = create_refresh_token(user.id)

        return jsonify(access_token=access_token, refresh_token=refresh_token)
```

#### 前端實現

```dart
// lib/providers/auth_provider.dart
class AuthProvider extends ChangeNotifier {
  String? _token;
  String? _refreshToken;
  Timer? _refreshTimer;

  String? get token => _token;

  AuthProvider() {
    _loadTokens();
  }

  Future<void> _loadTokens() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('access_token');
    _refreshToken = prefs.getString('refresh_token');

    if (_token != null && _refreshToken != null) {
      _startRefreshTimer();
      notifyListeners();
    }
  }

  Future<void> _saveTokens() async {
    final prefs = await SharedPreferences.getInstance();
    if (_token != null) {
      await prefs.setString('access_token', _token!);
    } else {
      await prefs.remove('access_token');
    }

    if (_refreshToken != null) {
      await prefs.setString('refresh_token', _refreshToken!);
    } else {
      await prefs.remove('refresh_token');
    }
  }

  void _startRefreshTimer() {
    _refreshTimer?.cancel();

    // 設置定時器，在令牌過期前 5 分鐘刷新
    _refreshTimer = Timer.periodic(const Duration(minutes: 55), (_) {
      refreshToken();
    });
  }

  Future<bool> login({String? username, required String password}) async {
    final uri = Uri.parse('$apiBase/auth/login');
    final resp = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'username': username, 'password': password}),
    );

    if (resp.statusCode == 200) {
      final data = jsonDecode(resp.body);
      _token = data['access_token'] as String?;
      _refreshToken = data['refresh_token'] as String?;

      await _saveTokens();
      _startRefreshTimer();

      notifyListeners();
      return _token != null;
    }
    return false;
  }

  Future<bool> refreshToken() async {
    if (_refreshToken == null) return false;

    try {
      final uri = Uri.parse('$apiBase/auth/refresh');
      final resp = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'refresh_token': _refreshToken}),
      );

      if (resp.statusCode == 200) {
        final data = jsonDecode(resp.body);
        _token = data['access_token'] as String?;

        await _saveTokens();
        notifyListeners();
        return true;
      } else if (resp.statusCode == 401) {
        // 刷新令牌無效，需要重新登入
        logout();
      }
    } catch (e) {
      // 處理錯誤
    }

    return false;
  }

  void logout() {
    _token = null;
    _refreshToken = null;
    _refreshTimer?.cancel();
    _saveTokens();
    notifyListeners();
  }
}
```

### 2. 添加應用鎖定/生物識別身份驗證

使用 `local_auth` 套件實現生物識別:

```dart
// pubspec.yaml 依賴
dependencies:
  local_auth: ^2.1.6

// 實現生物識別
import 'package:local_auth/local_auth.dart';

class BiometricAuth {
  final LocalAuthentication _localAuth = LocalAuthentication();

  Future<bool> isBiometricAvailable() async {
    final bool canAuthenticateWithBiometrics = await _localAuth.canCheckBiometrics;
    return canAuthenticateWithBiometrics || await _localAuth.isDeviceSupported();
  }

  Future<List<BiometricType>> getAvailableBiometrics() async {
    return await _localAuth.getAvailableBiometrics();
  }

  Future<bool> authenticate() async {
    try {
      return await _localAuth.authenticate(
        localizedReason: 'Please authenticate to access the app',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: false,
        ),
      );
    } catch (e) {
      return false;
    }
  }
}

// 使用方法
final biometricAuth = BiometricAuth();

if (await biometricAuth.isBiometricAvailable()) {
  final authenticated = await biometricAuth.authenticate();
  if (authenticated) {
    // 身份驗證成功，繼續應用
  } else {
    // 身份驗證失敗，退出或限制訪問
  }
} else {
  // 設備不支持生物識別，使用替代方法
}
```

---

## API 集成

### 1. 集成支付網關

使用 Stripe 支付網關進行預訂付款:

#### 後端實現

```python
# 安裝 stripe
# pip install stripe

import stripe

# 設置 Stripe API 金鑰
stripe.api_key = os.getenv("STRIPE_SECRET_KEY")

# 創建支付 intent
@app.post("/api/v1/payments/create-intent")
@auth_required
def create_payment_intent():
    data = request.get_json() or {}
    booking_id = data.get("booking_id")

    if not booking_id:
        return jsonify(error="booking_id is required"), 400

    with session_scope() as db:
        booking = db.query(Booking).filter(
            Booking.id == booking_id,
            Booking.user_id == request.user_id
        ).first()

        if not booking:
            return jsonify(error="booking not found"), 404

        bnb = db.query(Bnb).get(booking.bnb_id)
        if not bnb:
            return jsonify(error="bnb not found"), 404

        # 計算總價
        check_in = booking.check_in_date
        check_out = booking.check_out_date
        days = (check_out - check_in).days
        amount = bnb.price * days * 100  # Stripe 使用分為單位

        try:
            # 創建 PaymentIntent
            intent = stripe.PaymentIntent.create(
                amount=amount,
                currency="twd",
                metadata={
                    "booking_id": booking_id,
                    "user_id": request.user_id
                }
            )

            return jsonify(client_secret=intent.client_secret)

        except stripe.error.StripeError as e:
            return jsonify(error=str(e)), 400
```

#### 前端實現

```dart
// pubspec.yaml 依賴
dependencies:
  flutter_stripe: ^9.0.0+1

// 初始化 Stripe
void initStripe() {
  Stripe.publishableKey = 'your_publishable_key';
}

// 支付服務
class PaymentService {
  final AuthProvider _authProvider;

  PaymentService(this._authProvider);

  Future<String> createPaymentIntent(int bookingId) async {
    final resp = await http.post(
      Uri.parse('$apiBase/payments/create-intent'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${_authProvider.token}'
      },
      body: jsonEncode({'booking_id': bookingId}),
    );

    if (resp.statusCode != 200) {
      throw Exception('Failed to create payment intent: ${resp.body}');
    }

    final data = jsonDecode(resp.body);
    return data['client_secret'] as String;
  }

  Future<bool> processPayment(String clientSecret) async {
    try {
      // 顯示付款表單
      final paymentResult = await Stripe.instance.confirmPayment(
        paymentIntentClientSecret: clientSecret,
        data: const PaymentMethodParams.card(
          paymentMethodData: PaymentMethodData(),
        ),
      );

      // 如果返回了 paymentId，則付款成功
      return paymentResult.status == PaymentIntentsStatus.Succeeded;

    } catch (e) {
      // 處理錯誤
      return false;
    }
  }
}

// 使用方法
final paymentService = PaymentService(authProvider);

try {
  final clientSecret = await paymentService.createPaymentIntent(bookingId);
  final success = await paymentService.processPayment(clientSecret);

  if (success) {
    // 支付成功，更新 UI
  } else {
    // 支付失敗或被取消
  }
} catch (e) {
  // 處理錯誤
}
```

### 2. 集成地圖服務

使用 Google Maps 顯示 BnB 位置:

```dart
// pubspec.yaml 依賴
dependencies:
  google_maps_flutter: ^2.3.0
  geocoding: ^2.1.0

// 在 Android 和 iOS 配置文件中添加 API 密鑰

// 地圖元件
class BnbLocationMap extends StatefulWidget {
  final String location;

  const BnbLocationMap({Key? key, required this.location}) : super(key: key);

  @override
  _BnbLocationMapState createState() => _BnbLocationMapState();
}

class _BnbLocationMapState extends State<BnbLocationMap> {
  GoogleMapController? _mapController;
  LatLng? _center;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _getLocationCoordinates();
  }

  Future<void> _getLocationCoordinates() async {
    try {
      final locations = await Geocoding.locationFromAddress(widget.location);
      if (locations.isNotEmpty) {
        setState(() {
          _center = LatLng(locations.first.latitude, locations.first.longitude);
          _isLoading = false;
        });
      }
    } catch (e) {
      // 處理錯誤
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_center == null) {
      return Center(
        child: Text('Could not load location for: ${widget.location}'),
      );
    }

    return SizedBox(
      height: 200,
      child: GoogleMap(
        initialCameraPosition: CameraPosition(
          target: _center!,
          zoom: 14,
        ),
        onMapCreated: (controller) {
          _mapController = controller;
        },
        markers: {
          Marker(
            markerId: const MarkerId('bnb_location'),
            position: _center!,
            infoWindow: InfoWindow(
              title: 'BnB Location',
              snippet: widget.location,
            ),
          ),
        },
      ),
    );
  }
}
```

---

## 進階部署策略

### 1. 使用 Docker 容器化前後端

#### 後端 Dockerfile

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

#### 前端 Dockerfile

```dockerfile
# Build stage
FROM ubuntu:20.04 AS build

# Install Flutter dependencies
RUN apt-get update && \
    apt-get install -y curl git unzip xz-utils libglu1-mesa wget && \
    apt-get clean

# Clone the Flutter repo
RUN git clone https://github.com/flutter/flutter.git /usr/local/flutter

# Set Flutter path
ENV PATH="/usr/local/flutter/bin:/usr/local/flutter/bin/cache/dart-sdk/bin:${PATH}"

# Run basic Flutter commands to set up
RUN flutter channel stable
RUN flutter upgrade
RUN flutter doctor

# Copy app files
WORKDIR /app
COPY . .

# Get app dependencies
RUN flutter pub get

# Build the web app
RUN flutter build web

# Deploy stage
FROM nginx:1.21

# Copy the build output to the nginx html directory
COPY --from=build /app/build/web /usr/share/nginx/html

# Copy custom nginx configuration if needed
# COPY nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
```

#### docker-compose.yml

```yaml
version: '3'

services:
  backend:
    build:
      context: ./backend/booking_api
    ports:
      - "5001:5001"
    environment:
      - JWT_SECRET=your-secure-secret-key
      - DATABASE_URL=mysql+pymysql://user:password@db:3306/bnb_booking
    depends_on:
      - db
    restart: always

  frontend:
    build:
      context: ./booking_app
    ports:
      - "80:80"
    depends_on:
      - backend
    restart: always

  db:
    image: mysql:8.0
    ports:
      - "3306:3306"
    environment:
      - MYSQL_ROOT_PASSWORD=root
      - MYSQL_DATABASE=bnb_booking
      - MYSQL_USER=user
      - MYSQL_PASSWORD=password
    volumes:
      - mysql_data:/var/lib/mysql
    restart: always

volumes:
  mysql_data:
```

### 2. 使用 CI/CD 自動化部署

GitHub Actions 配置文件 (.github/workflows/deploy.yml):

```yaml
name: Deploy BnB Booking App

on:
  push:
    branches: [ main ]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v2

      # 後端測試
      - name: Set up Python
        uses: actions/setup-python@v2
        with:
          python-version: '3.9'

      - name: Install backend dependencies
        run: |
          cd backend/booking_api
          python -m pip install --upgrade pip
          pip install pytest
          pip install -r requirements.txt

      - name: Run backend tests
        run: |
          cd backend/booking_api
          pytest

      # 前端測試
      - name: Set up Flutter
        uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.3.0'

      - name: Install frontend dependencies
        run: |
          cd booking_app
          flutter pub get

      - name: Run frontend tests
        run: |
          cd booking_app
          flutter test

  build-and-deploy:
    needs: test
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v2

      - name: Set up Docker Buildx
        uses: docker/setup-buildx-action@v1

      - name: Login to Docker Hub
        uses: docker/login-action@v1
        with:
          username: ${{ secrets.DOCKER_HUB_USERNAME }}
          password: ${{ secrets.DOCKER_HUB_TOKEN }}

      # 構建並推送後端 Docker 鏡像
      - name: Build and push backend
        uses: docker/build-push-action@v2
        with:
          context: ./backend/booking_api
          push: true
          tags: yourusername/bnb-booking-backend:latest

      # 構建並推送前端 Docker 鏡像
      - name: Build and push frontend
        uses: docker/build-push-action@v2
        with:
          context: ./booking_app
          push: true
          tags: yourusername/bnb-booking-frontend:latest

      # 部署到伺服器 (使用 SSH)
      - name: Deploy to server
        uses: appleboy/ssh-action@master
        with:
          host: ${{ secrets.SERVER_HOST }}
          username: ${{ secrets.SERVER_USERNAME }}
          key: ${{ secrets.SERVER_PRIVATE_KEY }}
          script: |
            cd /path/to/deployment
            docker-compose pull
            docker-compose up -d
```

這些進階功能的實現將大大提升 BnB Booking App 的功能性、用戶體驗和安全性。請根據您的具體需求和技術能力選擇適合的功能進行實現。

---

希望本指南能幫助您成功擴展和增強 BnB Booking App。如有任何問題，請參考相關文檔或聯繫開發團隊。