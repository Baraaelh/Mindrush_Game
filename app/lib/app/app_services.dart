import 'package:shared_preferences/shared_preferences.dart';

import '../core/audio/audio_backend.dart';
import '../core/audio/audioplayers_backend.dart';
import '../core/clock/clock.dart';
import '../features/auth/data/firebase_auth_repository.dart';
import '../features/auth/domain/auth_repository.dart';
import '../features/game/data/repositories/asset_question_repository.dart';
import '../features/game/data/repositories/local_report_repository.dart';
import '../features/game/domain/repositories/question_repository.dart';
import '../features/game/domain/repositories/report_repository.dart';
import '../features/leaderboard/data/firestore_leaderboard_repository.dart';
import '../features/leaderboard/domain/leaderboard.dart';
import '../features/profile/data/firestore_profile_repository.dart';
import '../features/profile/domain/profile_repository.dart';
import '../features/rewards/data/firestore_progression_repository.dart';
import '../features/rewards/domain/progression_repository.dart';
import '../features/rooms/data/firestore_rooms_repository.dart';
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
    required this.progression,
    required this.leaderboard,
    this.appVersion = '',
    this.audio,
  });

  /// Requires Firebase.initializeApp to have completed.
  factory AppServices.production(
    SharedPreferences prefs, {
    String appVersion = '',
  }) {
    // One synced clock: room calls keep it aligned with the server.
    final clock = ServerSyncedClock();
    final auth = FirebaseAuthRepository();
    final questions = AssetQuestionRepository();
    return AppServices(
      auth: auth,
      profiles: FirestoreProfileRepository(),
      questions: questions,
      bestScores: PrefsBestScoreRepository(prefs),
      reports: LocalReportRepository(),
      clock: clock,
      // Free-plan rooms (Firestore only). FirebaseRoomsRepository is the
      // Cloud Functions variant, for projects on the Blaze plan.
      rooms: FirestoreRoomsRepository(
        bank: questions,
        uid: () => auth.currentUser?.uid,
        sync: clock,
      ),
      progression: FirestoreProgressionRepository(
        uid: () => auth.currentUser?.uid,
        clock: clock,
      ),
      leaderboard: FirestoreLeaderboardRepository(
        uid: () => auth.currentUser?.uid,
        clock: clock,
      ),
      appVersion: appVersion,
      audio: AudioPlayersBackend(),
    );
  }

  final AuthRepository auth;
  final ProfileRepository profiles;
  final QuestionRepository questions;
  final BestScoreRepository bestScores;
  final ReportRepository reports;
  final Clock clock;
  final RoomsRepository rooms;
  final ProgressionRepository progression;
  final LeaderboardRepository leaderboard;
  final String appVersion;

  /// Plays sound and music; silent when null (tests).
  final AudioBackend? audio;
}
