import 'package:shared_preferences/shared_preferences.dart';

import '../core/clock/clock.dart';
import '../features/auth/data/firebase_auth_repository.dart';
import '../features/auth/domain/auth_repository.dart';
import '../features/game/data/repositories/asset_question_repository.dart';
import '../features/game/data/repositories/local_report_repository.dart';
import '../features/game/domain/repositories/question_repository.dart';
import '../features/game/domain/repositories/report_repository.dart';
import '../features/profile/data/firestore_profile_repository.dart';
import '../features/profile/domain/profile_repository.dart';
import '../features/rooms/data/firebase_rooms_repository.dart';
import '../features/rooms/domain/rooms_repository.dart';

/// Data sources and services the app runs on. Production uses Firebase and
/// on-device storage; tests pass fakes.
class AppServices {
  const AppServices({
    required this.auth,
    required this.profiles,
    required this.questions,
    required this.bestScores,
    required this.reports,
    required this.clock,
    required this.rooms,
    this.appVersion = '',
  });

  /// Requires Firebase.initializeApp to have completed.
  factory AppServices.production(
    SharedPreferences prefs, {
    String appVersion = '',
  }) {
    // One synced clock: room calls keep it aligned with the server.
    final clock = ServerSyncedClock();
    return AppServices(
      auth: FirebaseAuthRepository(),
      profiles: FirestoreProfileRepository(),
      questions: AssetQuestionRepository(),
      bestScores: PrefsBestScoreRepository(prefs),
      reports: LocalReportRepository(),
      clock: clock,
      rooms: FirebaseRoomsRepository(sync: clock),
      appVersion: appVersion,
    );
  }

  final AuthRepository auth;
  final ProfileRepository profiles;
  final QuestionRepository questions;
  final BestScoreRepository bestScores;
  final ReportRepository reports;
  final Clock clock;
  final RoomsRepository rooms;
  final String appVersion;
}
