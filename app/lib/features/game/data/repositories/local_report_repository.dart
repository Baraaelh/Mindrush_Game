import 'package:flutter/foundation.dart';

import '../../domain/repositories/report_repository.dart';

/// Keeps reports in memory and logs them in debug builds. Replaced by a
/// Firestore-backed implementation when the backend arrives (M3+).
class LocalReportRepository implements ReportRepository {
  final List<({String questionId, ReportReason reason, String? note})> sent =
      [];

  @override
  Future<void> submit({
    required String questionId,
    required ReportReason reason,
    String? note,
  }) async {
    sent.add((questionId: questionId, reason: reason, note: note));
    debugPrint('Question report: $questionId ${reason.name} ${note ?? ''}');
  }
}
