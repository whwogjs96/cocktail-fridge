import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../feedback/device_id.dart';

/// 두 접수 API가 공통으로 사용하는 전송 환경 정보.
class SubmissionMetadata {
  const SubmissionMetadata({
    required this.deviceId,
    required this.platform,
    this.appVersion,
  });

  final String deviceId;
  final String platform;
  final String? appVersion;
}

Future<String?> _readAppVersion() async {
  final info = await PackageInfo.fromPlatform();
  return info.version;
}

String _platformName() {
  if (kIsWeb) return 'web';
  return switch (defaultTargetPlatform) {
    TargetPlatform.android => 'android',
    TargetPlatform.iOS => 'ios',
    TargetPlatform.macOS => 'macos',
    _ => 'other',
  };
}

/// 문의·훈수의 전송 준비와 예상 가능한 실패를 한곳에서 처리한다.
/// API별 결과 타입과 전송 내용은 호출자가 유지한다.
class SubmissionService {
  SubmissionService({
    Future<String> Function()? readDeviceId,
    Future<String?> Function()? readAppVersion,
    this.preparationTimeout = const Duration(seconds: 3),
  }) : _readDeviceId = readDeviceId ?? loadOrCreateDeviceId,
       _readVersion = readAppVersion ?? _readAppVersion;

  final Future<String> Function() _readDeviceId;
  final Future<String?> Function() _readVersion;
  final Duration preparationTimeout;

  Future<T> send<T>({
    required Future<T> Function(SubmissionMetadata metadata) submit,
    required T failureResult,
  }) async {
    try {
      // 필수 정보 조회가 실패하거나 늦으면 API를 호출하지 않는다.
      final deviceId = await _readDeviceId().timeout(preparationTimeout);
      String? appVersion;
      try {
        appVersion = await _readVersion().timeout(preparationTimeout);
      } on Exception {
        // 앱 버전은 선택 정보이므로 읽지 못해도 전송한다.
        appVersion = null;
      }
      return await submit(
        SubmissionMetadata(
          deviceId: deviceId,
          platform: _platformName(),
          appVersion: appVersion,
        ),
      );
    } on Exception {
      // 저장소·플러그인·전송 실패는 결과로 돌려준다. 작성 내용은 기록하지 않는다.
      return failureResult;
    }
  }
}
