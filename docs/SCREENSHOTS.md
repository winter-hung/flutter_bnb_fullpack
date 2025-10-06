# 螢幕截圖指南

本文件提供如何為 BnB Booking App 應用程式生成螢幕截圖的詳細指導。這些截圖可用於文檔、展示或開發參考。

## 截圖目錄結構

截圖文件應保存在以下目錄中：

```
docs/screenshots/
├── home_screen.png       # 首頁截圖
├── detail_screen.png     # 住宿詳情頁面
├── booking_form.png      # 預訂表單
├── my_bookings.png       # 我的預訂列表
└── ...                   # 其他功能截圖
```

## 生成截圖的方法

### iOS 截圖

#### 使用模擬器內建功能

1. 啟動 iOS 模擬器並運行應用程式
2. 按下 `Command (⌘) + S` 截取當前畫面
3. 截圖將保存到桌面

#### 使用 macOS 內建截圖功能

1. 按下 `Command (⌘) + Shift + 5`
2. 選擇「錄製所選部分」
3. 調整選擇框以匹配模擬器窗口
4. 點擊「截取」
5. 截圖將保存到桌面或您指定的位置

#### 使用 Xcode

1. 在 Xcode 中運行應用程式
2. 導航到想要截圖的畫面
3. 使用 Debug 菜單中的「Take Screenshot」選項
4. 或使用鍵盤快捷鍵 `Command (⌘) + S`

### Android 截圖

#### 使用模擬器內建功能

1. 啟動 Android 模擬器並運行應用程式
2. 點擊模擬器側邊的「...」按鈕
3. 選擇「Take screenshot」選項
4. 截圖將保存到指定位置

#### 使用 Android Studio

1. 在 Android Studio 中運行應用程式
2. 點擊「Device File Explorer」標籤
3. 點擊模擬器控制面板上的相機圖標
4. 截圖將保存在項目目錄中

#### 使用 Flutter 命令

```bash
flutter screenshot --type=png --out=my_screenshot.png
```

### 使用 Flutter 內建截圖功能

Flutter 提供了在任何平台上截取當前畫面的功能：

```dart
// 添加這段代碼到應用程式中
import 'dart:ui' as ui;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

// 假設您有一個 GlobalKey 引用到想要截圖的 Widget
final GlobalKey key = GlobalKey();

Future<void> captureAndSaveScreenshot() async {
  try {
    RenderRepaintBoundary boundary = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
    ui.Image image = await boundary.toImage(pixelRatio: 3.0);
    ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    if (byteData != null) {
      // 處理圖像數據...
      print('成功捕獲截圖，大小: ${byteData.lengthInBytes} bytes');
    }
  } catch (e) {
    print('截圖失敗: $e');
  }
}

// 在 Widget 中使用
RepaintBoundary(
  key: key,
  child: YourWidget(),
)
```

## 截圖要點

為確保截圖質量和一致性，請遵循以下建議：

1. **使用標準設備尺寸**：
   - iOS: iPhone 13/14 或最新標準尺寸
   - Android: Pixel 6 或同等大小設備

2. **內容準備**：
   - 確保顯示真實的測試數據
   - 展示所有關鍵功能
   - 避免顯示任何敏感或假資訊

3. **格式與命名**：
   - 使用 PNG 格式確保清晰度
   - 採用描述性命名，如 `feature_screen_state.png`
   - 例如：`home_screen_logged_in.png` 或 `booking_form_error.png`

4. **截圖分辨率**：
   - 建議使用 1080p 或更高分辨率
   - 保持截圖寬高比一致

## 自動截圖工具

對於頻繁或自動化截圖需求，可以考慮以下工具：

### Fastlane Screenshot

[Fastlane](https://fastlane.tools/) 提供了自動截圖功能，可以在多個設備上生成一致的截圖：

```bash
# 安裝 Fastlane
gem install fastlane

# 設置 Fastlane 截圖
fastlane init

# 編寫截圖腳本並執行
fastlane screenshots
```

### Integration Test Screenshots

使用 Flutter 集成測試自動截取截圖：

```dart
// 在集成測試中
testWidgets('Generate screenshot of home screen', (WidgetTester tester) async {
  await tester.pumpWidget(MyApp());
  await tester.pumpAndSettle();

  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('home_screen.png'),
  );
});
```

## 將截圖添加到文檔中

建議在以下文件中使用截圖：

1. **README.md**：展示主要功能和用戶界面
2. **開發指南**：說明特定組件和實現
3. **用戶指南**：提供視覺化的使用說明

在 Markdown 文件中添加截圖的示例：

```markdown
## 首頁

![首頁截圖](docs/screenshots/home_screen.png)

首頁顯示可用的住宿列表，用戶可以滾動瀏覽並使用頂部的過濾選項進行搜尋。
```