enum ReportReason { wrongAnswer, unclear, typo, offensive, other }

/// Receives "Report question" submissions (BRD 4.1, 4.5 review queue).
abstract interface class ReportRepository {
  Future<void> submit({
    required String questionId,
    required ReportReason reason,
    String? note,
  });
}
