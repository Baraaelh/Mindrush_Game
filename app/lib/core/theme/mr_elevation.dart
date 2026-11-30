import '../ui/material.dart';

/// Shadow tokens. CSS inset highlights from the design are omitted because
/// Flutter's BoxShadow has no inset variant; the outer shadows match.
@immutable
class MrElevation extends ThemeExtension<MrElevation> {
  const MrElevation({
    required this.e1,
    required this.e2,
    required this.e3,
    required this.glowPrimary,
    required this.glowSuccess,
  });

  final List<BoxShadow> e1;
  final List<BoxShadow> e2;
  final List<BoxShadow> e3;
  final List<BoxShadow> glowPrimary;
  final List<BoxShadow> glowSuccess;

  static const dark = MrElevation(
    e1: [
      BoxShadow(color: Color(0x59040510), offset: Offset(0, 2), blurRadius: 6),
    ],
    e2: [
      BoxShadow(color: Color(0x73040510), offset: Offset(0, 8), blurRadius: 20),
    ],
    e3: [
      BoxShadow(
        color: Color(0x99040510),
        offset: Offset(0, 16),
        blurRadius: 40,
      ),
    ],
    glowPrimary: [
      BoxShadow(color: Color(0x8C8D7FFF), spreadRadius: 1),
      BoxShadow(color: Color(0x597565F6), offset: Offset(0, 8), blurRadius: 24),
    ],
    glowSuccess: [
      BoxShadow(color: Color(0x803DDC97), spreadRadius: 1),
      BoxShadow(color: Color(0x403DDC97), offset: Offset(0, 6), blurRadius: 20),
    ],
  );

  static const light = MrElevation(
    e1: [
      BoxShadow(color: Color(0x0F14162B), offset: Offset(0, 1), blurRadius: 2),
      BoxShadow(color: Color(0x0F14162B), offset: Offset(0, 2), blurRadius: 6),
    ],
    e2: [
      BoxShadow(color: Color(0x0F14162B), offset: Offset(0, 2), blurRadius: 4),
      BoxShadow(color: Color(0x1414162B), offset: Offset(0, 8), blurRadius: 20),
    ],
    e3: [
      BoxShadow(
        color: Color(0x2914162B),
        offset: Offset(0, 16),
        blurRadius: 40,
      ),
    ],
    glowPrimary: [
      BoxShadow(color: Color(0x595B4BE0), spreadRadius: 1),
      BoxShadow(color: Color(0x385B4BE0), offset: Offset(0, 6), blurRadius: 18),
    ],
    glowSuccess: [
      BoxShadow(color: Color(0x4D0B7049), spreadRadius: 1),
      BoxShadow(color: Color(0x2E0B7049), offset: Offset(0, 6), blurRadius: 16),
    ],
  );

  @override
  MrElevation copyWith({
    List<BoxShadow>? e1,
    List<BoxShadow>? e2,
    List<BoxShadow>? e3,
    List<BoxShadow>? glowPrimary,
    List<BoxShadow>? glowSuccess,
  }) {
    return MrElevation(
      e1: e1 ?? this.e1,
      e2: e2 ?? this.e2,
      e3: e3 ?? this.e3,
      glowPrimary: glowPrimary ?? this.glowPrimary,
      glowSuccess: glowSuccess ?? this.glowSuccess,
    );
  }

  @override
  MrElevation lerp(MrElevation? other, double t) {
    if (other == null) return this;
    List<BoxShadow> l(List<BoxShadow> a, List<BoxShadow> b) =>
        BoxShadow.lerpList(a, b, t) ?? b;
    return MrElevation(
      e1: l(e1, other.e1),
      e2: l(e2, other.e2),
      e3: l(e3, other.e3),
      glowPrimary: l(glowPrimary, other.glowPrimary),
      glowSuccess: l(glowSuccess, other.glowSuccess),
    );
  }
}
