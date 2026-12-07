import 'package:get/get.dart';

import '../../../core/errors/failure.dart';
import '../../../core/errors/result.dart';
import '../../../shared/widgets/mr_avatar.dart';
import '../../auth/presentation/session_controller.dart';
import '../../profile/domain/player_profile.dart';
import '../../profile/domain/profile_repository.dart';
import '../domain/cosmetics.dart';

/// Shop and customization: preview, buy with coins, equip.
class ShopController extends GetxController {
  ShopController({required this.session, required this._profiles});

  final SessionController session;
  final ProfileRepository _profiles;

  final tab = CosmeticKind.avatar.obs;

  /// The item being previewed; null shows what is equipped.
  final selected = Rxn<ShopItem>();
  final busy = false.obs;

  PlayerProfile? get profile => session.profile.value;

  List<ShopItem> get items => tab.value == CosmeticKind.avatar
      ? Cosmetics.avatarTab
      : Cosmetics.frameTab;

  AvatarKey get previewAvatar =>
      selected.value?.avatar ?? profile?.avatar ?? AvatarKey.slash;

  FrameKey get previewFrame =>
      selected.value?.frame ?? profile?.frame ?? FrameKey.none;

  bool owns(ShopItem i) => profile != null && Cosmetics.owns(profile!, i);
  bool isEquipped(ShopItem i) =>
      profile != null && Cosmetics.isEquipped(profile!, i);
  bool canAfford(ShopItem i) => (profile?.coins ?? 0) >= i.price;

  void selectTab(CosmeticKind kind) {
    tab.value = kind;
    selected.value = null;
  }

  void select(ShopItem i) => selected.value = i;

  /// Buys [item] and equips it.
  Future<Result<void>> buy(ShopItem item) async {
    final uid = session.user.value?.uid;
    if (uid == null || busy.value) {
      return const Err(RejectedFailure('busy'));
    }
    busy.value = true;
    try {
      final bought = await _profiles.unlock(uid, item);
      if (bought is Err) return bought;
      return await _equip(item);
    } finally {
      busy.value = false;
    }
  }

  Future<Result<void>> equip(ShopItem item) async {
    if (busy.value) return const Err(RejectedFailure('busy'));
    busy.value = true;
    try {
      return await _equip(item);
    } finally {
      busy.value = false;
    }
  }

  Future<Result<void>> _equip(ShopItem item) =>
      session.updateProfile(avatar: item.avatar, frame: item.frame);
}
