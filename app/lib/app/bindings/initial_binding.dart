import 'package:get/get.dart';

import '../../core/clock/clock.dart';
import '../../core/config/app_settings_controller.dart';
import '../../core/events/domain_event.dart';
import '../../features/game/data/repositories/asset_question_repository.dart';
import '../../features/game/data/repositories/local_report_repository.dart';
import '../../features/game/domain/repositories/question_repository.dart';
import '../../features/game/domain/repositories/report_repository.dart';
import '../../features/game/presentation/game_feedback_service.dart';

/// App-lifetime dependencies. This and the other Bindings are the only places
/// that register objects with GetX; everything else receives dependencies
/// through constructors (BRD 10.1).
///
/// Optional overrides let tests swap the clock and data sources.
class InitialBinding extends Bindings {
  InitialBinding({required this.settings, this.clock, this.questions});

  final AppSettingsController settings;
  final Clock? clock;
  final QuestionRepository? questions;

  @override
  void dependencies() {
    final events = EventBus();
    Get
      ..put<AppSettingsController>(settings, permanent: true)
      ..put<Clock>(clock ?? ServerSyncedClock(), permanent: true)
      ..put<EventBus>(events, permanent: true)
      ..put<QuestionRepository>(
        questions ?? AssetQuestionRepository(),
        permanent: true,
      )
      ..put<BestScoreRepository>(InMemoryBestScoreRepository(), permanent: true)
      ..put<ReportRepository>(LocalReportRepository(), permanent: true)
      ..put<GameFeedbackService>(GameFeedbackService(events), permanent: true);
  }
}
