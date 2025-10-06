import 'dart:convert';
import 'package:http/http.dart' as http;

/// 只保留年月日
DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// 從後端抓取某間民宿已被預訂的日期區間，展開為每日的 Set。
/// 錯誤時回空集合，避免 UI 崩潰。
Future<Set<DateTime>> fetchDisabledDates({
  required int bnbId,
  required String apiBase,
}) async {
  try {
    final uri = Uri.parse('$apiBase/bnbs/$bnbId/booked_ranges');
    final resp = await http.get(uri);
    if (resp.statusCode != 200) return <DateTime>{};

    final List data = json.decode(resp.body);
    final disabled = <DateTime>{};
    for (final item in data) {
      final start = DateTime.parse(item['start']); // 含當天
      final end = DateTime.parse(item['end']);     // 不含當天（半開）
      for (DateTime d = DateTime(start.year, start.month, start.day);
          d.isBefore(end);
          d = d.add(const Duration(days: 1))) {
        disabled.add(dateOnly(d));
      }
    }
    return disabled;
  } catch (_) {
    return <DateTime>{};
  }
}
