import 'package:get/get.dart';

import '../../../app/app_services.dart';
import '../../../core/config/app_settings_controller.dart';
import '../../../core/errors/result.dart';
import '../../auth/presentation/session_controller.dart';

enum DeleteOutcome { deleted, failed }

class SettingsController extends GetxController {
  SettingsController({
    required this.settings,
    required this.session,
    required this.services,
  });

  final AppSettingsController settings;
  final SessionController session;
  final AppServices services;

  final busy = false.obs;

  String get version => services.appVersion;

  Future<bool> signOut() async {
    busy.value = true;
    final r = await session.signOut();
    busy.value = false;
    return r is Ok;
  }

  Future<DeleteOutcome> deleteAccount() async {
    busy.value = true;
    final r = await session.deleteAccount();
    busy.value = false;
    return r is Ok ? DeleteOutcome.deleted : DeleteOutcome.failed;
  }
}
