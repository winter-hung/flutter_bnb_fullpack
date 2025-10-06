import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

import '../app_config.dart';
import '../providers/auth_provider.dart';

class BnbService {
  final AuthProvider auth;
  BnbService(this.auth);

  Map<String, String> _headers() {
    final h = <String, String>{'Content-Type': 'application/json'};
    final t = auth.token;
    if (t != null && t.isNotEmpty) {
      h['Authorization'] = 'Bearer $t';
    }
    return h;
  }

  Uri _u(String pathOrFullUrl) {
    if (pathOrFullUrl.startsWith('http')) return Uri.parse(pathOrFullUrl);
    final base = apiBase.endsWith('/') ? apiBase.substring(0, apiBase.length - 1) : apiBase;
    final p = pathOrFullUrl.startsWith('/') ? pathOrFullUrl : '/$pathOrFullUrl';
    return Uri.parse('$base$p');
  }

  // -------- Bookings --------

  Future<List<dynamic>> getBookings() async {
    final resp = await http.get(_u('/bookings'), headers: _headers());
    if (resp.statusCode != 200) {
      throw Exception('getBookings failed: ${resp.statusCode} ${resp.body}');
    }
    return jsonDecode(resp.body) as List<dynamic>;
  }

  Future<bool> cancelBooking(int id) async {
    final resp = await http.post(_u('/bookings/$id/cancel'), headers: _headers());
    return resp.statusCode == 200;
  }

  /// 供需要時在 Service 層建單（若你在畫面直接呼叫 API，可不使用）
  Future<bool> createBooking({
    required int bnbId,
    required DateTime checkIn,
    required DateTime checkOut,
    required int guests,
    String specialRequests = '',
  }) async {
    final body = {
      'bnb_id': bnbId,
      'check_in_date': DateFormat('yyyy-MM-dd').format(checkIn),
      'check_out_date': DateFormat('yyyy-MM-dd').format(checkOut),
      'guests_count': guests,
      'special_requests': specialRequests,
    };
    final resp = await http.post(_u('/bookings'), headers: _headers(), body: jsonEncode(body));
    return resp.statusCode == 200 || resp.statusCode == 201;
  }
}
