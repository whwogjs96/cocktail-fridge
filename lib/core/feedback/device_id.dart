import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

/// 문의 도배를 막기 위한 익명 기기 식별자.
///
/// 사람을 식별하지 않는다. 기기 고유값(광고 ID, IMEI 등)을 쓰지 않고 앱이
/// 직접 난수를 만들어 저장할 뿐이라, 앱을 지우면 사라지고 다시 설치하면
/// 새 값이 발급된다. 서버는 이 값으로 하루 전송 횟수만 센다.
const _deviceIdKey = 'feedback_device_id';

String _randomId() {
  // 난수원은 암호학적으로 안전한 것을 쓴다. 추측 가능한 값이면 남의 기기
  // 한도를 대신 채워 문의를 막아버릴 수 있다.
  final random = Random.secure();
  const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
  return List.generate(24, (_) => chars[random.nextInt(chars.length)]).join();
}

/// 저장된 기기 ID를 돌려주고, 없으면 새로 만들어 저장한다.
Future<String> loadOrCreateDeviceId({SharedPreferences? preferences}) async {
  final prefs = preferences ?? await SharedPreferences.getInstance();
  final stored = prefs.getString(_deviceIdKey);
  if (stored != null && stored.isNotEmpty) return stored;

  final created = _randomId();
  await prefs.setString(_deviceIdKey, created);
  return created;
}
