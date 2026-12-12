import 'package:url_launcher/url_launcher.dart';

/// Support address already used by the app (orders, invoice, help).
const supportEmail = 'support@rizqmart.com';

/// Opens the mail app addressed to support; false when none is available.
Future<bool> emailSupport({String? subject}) async {
  final uri = Uri(
    scheme: 'mailto',
    path: supportEmail,
    query: subject == null ? null : 'subject=${Uri.encodeComponent(subject)}',
  );
  try {
    return await launchUrl(uri);
  } catch (_) {
    return false;
  }
}
