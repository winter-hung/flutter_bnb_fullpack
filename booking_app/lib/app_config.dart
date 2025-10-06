import 'dart:io';

const String _kEnvApiBase = String.fromEnvironment('API_BASE');
const String _kFallbackIOS = 'http://127.0.0.1:5001/api/v1';
const String _kFallbackAndroid = 'http://10.0.2.2:5001/api/v1';

String get apiBase {
  if (_kEnvApiBase.isNotEmpty) return _kEnvApiBase;
  return Platform.isAndroid ? _kFallbackAndroid : _kFallbackIOS;
}
