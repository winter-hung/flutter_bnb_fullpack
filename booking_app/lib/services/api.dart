import 'package:http/http.dart' as http;
import '../app_config.dart';

class Api {
  static final http.Client client = http.Client();

  static Map<String, String> _headers(String? token) {
    final h = <String, String>{'Content-Type': 'application/json'};
    if (token != null && token.isNotEmpty) {
      h['Authorization'] = 'Bearer $token';
    }
    return h;
  }

  static Uri _resolve(String pathOrUrl) {
    if (pathOrUrl.startsWith('http://') || pathOrUrl.startsWith('https://')) {
      return Uri.parse(pathOrUrl);
    }
    final base = apiBase.endsWith('/') ? apiBase.substring(0, apiBase.length - 1) : apiBase;
    final path = pathOrUrl.startsWith('/') ? pathOrUrl : '/$pathOrUrl';
    return Uri.parse('$base$path');
  }

  static Future<http.Response> get(String pathOrUrl, {String? token}) {
    return client.get(_resolve(pathOrUrl), headers: _headers(token));
  }

  static Future<http.Response> post(String pathOrUrl, {String? token, Object? data}) {
    return client.post(_resolve(pathOrUrl), headers: _headers(token), body: data);
  }

  static Future<http.Response> delete(String pathOrUrl, {String? token}) {
    return client.delete(_resolve(pathOrUrl), headers: _headers(token));
  }
}
