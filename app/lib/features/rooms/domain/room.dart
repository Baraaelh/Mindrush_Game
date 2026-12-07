import '../../game/domain/entities/category.dart';
import '../../game/domain/entities/match_standing.dart';
import '../../game/domain/entities/question.dart';

enum RoomPhase { lobby, countdown, question, reveal, finished }

class RoomSettings {
  const RoomSettings({
    this.questionCount = 10,
    this.category,
    this.maxPlayers = 6,
    this.questionDuration = const Duration(seconds: 15),
    this.revealDuration = const Duration(seconds: 3),
    this.countdownDuration = const Duration(seconds: 3),
  });

  static const questionCounts = [5, 10, 15, 20];
  static const minPlayers = 2;
  static const maxPlayersLimit = 8;

  final int questionCount;

  /// `null` means mixed.
  final Category? category;
  final int maxPlayers;
  final Duration questionDuration;
  final Duration revealDuration;
  final Duration countdownDuration;

  RoomSettings copyWith({
    int? questionCount,
    Category? Function()? category,
    int? maxPlayers,
  }) => RoomSettings(
    questionCount: questionCount ?? this.questionCount,
    category: category != null ? category() : this.category,
    maxPlayers: maxPlayers ?? this.maxPlayers,
    questionDuration: questionDuration,
    revealDuration: revealDuration,
    countdownDuration: countdownDuration,
  );
}

class RoundResult {
  const RoundResult({
    required this.optionIndex,
    required this.correct,
    required this.points,
  });

  final int? optionIndex;
  final bool correct;
  final int points;
}

class RoomReveal {
  const RoomReveal({
    required this.correctIndex,
    required this.explanation,
    required this.correctCount,
    required this.results,
  });

  final int correctIndex;
  final String explanation;
  final int correctCount;
  final Map<String, RoundResult> results;
}

/// Snapshot of `rooms/{roomId}`. Times are server-clock instants.
class Room {
  const Room({
    required this.id,
    required this.code,
    required this.hostUid,
    required this.phase,
    required this.stateVersion,
    required this.languageCode,
    required this.settings,
    required this.memberCount,
    required this.round,
    required this.roundCount,
    this.question,
    this.questionStartedAt,
    this.deadline,
    this.phaseEndsAt,
    this.answeredCount = 0,
    this.reveal,
    this.standings,
    this.matchNo = 0,
  });

  final String id;
  final String code;
  final String hostUid;
  final RoomPhase phase;
  final int stateVersion;
  final String languageCode;
  final RoomSettings settings;
  final int memberCount;
  final int round;
  final int roundCount;
  final PublicQuestion? question;
  final DateTime? questionStartedAt;
  final DateTime? deadline;
  final DateTime? phaseEndsAt;
  final int answeredCount;
  final RoomReveal? reveal;
  final List<MatchStanding>? standings;

  /// Counts matches played in this room (rematches add one).
  final int matchNo;

  bool get inMatch =>
      phase == RoomPhase.countdown ||
      phase == RoomPhase.question ||
      phase == RoomPhase.reveal;
}

/// Snapshot of `rooms/{roomId}/members/{uid}`.
class RoomMember {
  const RoomMember({
    required this.uid,
    required this.displayName,
    required this.avatarKey,
    required this.joinedAt,
    required this.ready,
    this.score = 0,
    this.correctCount = 0,
    this.answeredRound = -1,
  });

  final String uid;
  final String displayName;
  final String avatarKey;
  final DateTime joinedAt;
  final bool ready;
  final int score;
  final int correctCount;
  final int answeredRound;
}
