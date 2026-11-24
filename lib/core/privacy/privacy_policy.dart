import 'package:url_launcher/url_launcher.dart';

import '../sync/api_config.dart';

Future<bool> openPrivacyPolicy() async {
  try {
    return await launchUrl(
      ApiConfig.privacyPolicyUri,
      mode: LaunchMode.externalApplication,
    );
  } catch (_) {
    return false;
  }
}
