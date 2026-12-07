import '../../../shared/widgets/mr_avatar.dart';
import '../../profile/domain/player_profile.dart';

enum CosmeticKind { avatar, frame }

/// Something the shop sells. [id] is what `users/{uid}.unlocked` stores.
class ShopItem {
  const ShopItem.avatar(AvatarKey this.avatar, this.price)
    : kind = CosmeticKind.avatar,
      frame = null;
  const ShopItem.frame(FrameKey this.frame, this.price)
    : kind = CosmeticKind.frame,
      avatar = null;

  final CosmeticKind kind;
  final AvatarKey? avatar;
  final FrameKey? frame;
  final int price;

  /// The avatar or frame name, as Firestore stores it.
  String get key => avatar?.name ?? frame!.name;

  String get id => '${kind.name}:$key';

  @override
  bool operator ==(Object other) => other is ShopItem && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

/// The shop catalog. Prices are mirrored in firestore.rules (shopPrices).
abstract final class Cosmetics {
  static const freeAvatars = [
    AvatarKey.slash,
    AvatarKey.wave,
    AvatarKey.peak,
    AvatarKey.orbit,
    AvatarKey.grid,
    AvatarKey.hex,
  ];

  static const avatars = [
    ShopItem.avatar(AvatarKey.nova, 300),
    ShopItem.avatar(AvatarKey.pulse, 300),
    ShopItem.avatar(AvatarKey.comet, 500),
    ShopItem.avatar(AvatarKey.prism, 500),
    ShopItem.avatar(AvatarKey.atom, 800),
    ShopItem.avatar(AvatarKey.crown, 1200),
  ];

  static const frames = [
    ShopItem.frame(FrameKey.violet, 200),
    ShopItem.frame(FrameKey.cyan, 200),
    ShopItem.frame(FrameKey.ember, 400),
    ShopItem.frame(FrameKey.gold, 600),
    ShopItem.frame(FrameKey.aurora, 900),
    ShopItem.frame(FrameKey.spectrum, 1500),
  ];

  static final all = [...avatars, ...frames];

  /// What each shop tab lists: free items (price 0) first.
  static final avatarTab = [
    for (final a in freeAvatars) ShopItem.avatar(a, 0),
    ...avatars,
  ];
  static final frameTab = [const ShopItem.frame(FrameKey.none, 0), ...frames];

  static ShopItem? byId(String id) {
    for (final i in all) {
      if (i.id == id) return i;
    }
    return null;
  }

  static ShopItem? forAvatar(AvatarKey a) => byId('avatar:${a.name}');
  static ShopItem? forFrame(FrameKey f) => byId('frame:${f.name}');

  static bool ownsAvatar(PlayerProfile p, AvatarKey a) =>
      freeAvatars.contains(a) || p.unlocked.contains('avatar:${a.name}');

  static bool ownsFrame(PlayerProfile p, FrameKey f) =>
      f == FrameKey.none || p.unlocked.contains('frame:${f.name}');

  static bool owns(PlayerProfile p, ShopItem i) =>
      i.price == 0 || p.unlocked.contains(i.id);

  static bool isEquipped(PlayerProfile p, ShopItem i) => switch (i.kind) {
    CosmeticKind.avatar => i.avatar == p.avatar,
    CosmeticKind.frame => i.frame == p.frame,
  };
}
