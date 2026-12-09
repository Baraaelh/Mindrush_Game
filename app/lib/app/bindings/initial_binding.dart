import 'package:get/get.dart';

import '../../core/audio/audio_backend.dart';
import '../../core/audio/audio_controller.dart';
import '../../core/clock/clock.dart';
import '../../core/config/app_settings_controller.dart';
import '../../core/events/domain_event.dart';
import '../../features/auth/domain/auth_repository.dart';
import '../../features/auth/presentation/session_controller.dart';
import '../../features/game/domain/repositories/question_repository.dart';
import '../../features/game/domain/repositories/report_repository.dart';
import '../../features/game/presentation/game_feedback_service.dart';
import '../../features/leaderboard/domain/leaderboard.dart';
import '../../features/profile/domain/profile_repository.dart';
import '../../features/rewards/domain/progression_repository.dart';
import '../../features/rooms/domain/rooms_repository.dart';
import '../app_services.dart';

/// App-lifetime dependencies. This and the other Bindings are the only places
/// that register objects with GetX; everything else receives dependencies
/// through constructors (BRD 10.1).
class InitialBinding extends Bindings {
  InitialBinding({
    required this.settings,
    required this.services,
    this.navigate = true,
  });

  final AppSettingsController settings;
  final AppServices services;

  /// Tests can turn off session-driven navigation.
  final bool navigate;

  @override
  void dependencies() {
    final events = EventBus();
    final audio = AudioController(
      services.audio ?? SilentAudioBackend(),
      sound: settings.soundEnabled,
      music: settings.musicEnabled,
    );
    Get
      ..put<AppSettingsController>(settings, permanent: true)
      ..put<AppServices>(services, permanent: true)
      ..put<Clock>(services.clock, permanent: true)
      ..put<EventBus>(events, permanent: true)
      ..put<AudioController>(audio, permanent: true)
      ..put<AuthRepository>(services.auth, permanent: true)
      ..put<ProfileRepository>(services.profiles, permanent: true)
      ..put<QuestionRepository>(services.questions, permanent: true)
      ..put<BestScoreRepository>(services.bestScores, permanent: true)
      ..put<ReportRepository>(services.reports, permanent: true)
      ..put<RoomsRepository>(services.rooms, permanent: true)
      ..put<ProgressionRepository>(services.progression, permanent: true)
      ..put<LeaderboardRepository>(services.leaderboard, permanent: true)
      ..put<GameFeedbackService>(
        GameFeedbackService(
          events,
          hapticsEnabled: () => settings.hapticsEnabled.value,
          audio: audio,
        ),
        permanent: true,
      )
      ..put<SessionController>(
        SessionController(
          auth: services.auth,
          profiles: services.profiles,
          settings: settings,
          navigate: navigate,
          leaderboard: services.leaderboard,
        ),
        permanent: true,
      );
  }
}
