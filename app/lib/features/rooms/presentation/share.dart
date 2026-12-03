import 'package:share_plus/share_plus.dart';

/// System share sheet (web: navigator.share or copy fallback).
Future<void> sharePlus(String text) =>
    SharePlus.instance.share(ShareParams(text: text));
