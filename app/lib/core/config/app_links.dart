import 'package:url_launcher/url_launcher.dart';

/// Public pages and contact details. The pages live in web/ and are served
/// by Firebase Hosting with the web build (see docs/play-release.md).
abstract final class AppLinks {
  /// Firebase Hosting default domain of the project.
  static const site = 'https://mindrush-dev.web.app';

  static const privacy = '$site/privacy.html';
  static const terms = '$site/terms.html';
  static const deleteAccount = '$site/delete-account.html';

  /// Shown in the policies and used by "Contact support". Replace before
  /// publishing (also in web/*.html).
  static const supportEmail = 'CONTACT_EMAIL@example.com';

  /// Opens [url] in the browser; false if nothing could open it.
  static Future<bool> open(String url) async {
    try {
      return await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
    } on Object {
      return false;
    }
  }

  static Future<bool> emailSupport(String subject) => open(
    Uri(
      scheme: 'mailto',
      path: supportEmail,
      query: 'subject=${Uri.encodeComponent(subject)}',
    ).toString(),
  );
}
