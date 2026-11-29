import 'package:flutter/widgets.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

/// Every icon used by the app, so the icon language stays consistent.
///
/// In `iconsax_flutter` the plain names are the bold (filled) glyphs and the
/// `_copy` names are the linear (outline) glyphs. The app uses linear icons
/// everywhere and bold ones only for selected/emphasis states (`*Bold`).
class AppIcons {
  AppIcons._();

  // --- GENERAL ---
  static const IconData user = Iconsax.user_octagon_copy;
  static const IconData userAdd = Iconsax.user_add_copy;
  static const IconData lock = Iconsax.lock_1_copy;
  static const IconData lockBold = Iconsax.lock_1;
  static const IconData unlock = Iconsax.unlock_copy;
  static const IconData eyeSlash = Iconsax.eye_slash_copy;
  static const IconData shield = Iconsax.shield_tick_copy;
  static const IconData shieldBold = Iconsax.shield_tick;
  static const IconData shieldSecurity = Iconsax.security_safe_copy;
  static const IconData category = Iconsax.category_copy;
  static const IconData folder = Iconsax.folder_2_copy;
  static const IconData service = Iconsax.global_copy;
  static const IconData createFolder = Iconsax.folder_add_copy;
  static const IconData edit = Iconsax.edit_2_copy;
  static const IconData delete = Iconsax.trash_copy;
  static const IconData copy = Iconsax.copy_copy;
  static const IconData copied = Iconsax.copy_success_copy;
  static const IconData back = Iconsax.arrow_left_2_copy;
  static const IconData chevronEnd = Iconsax.arrow_right_3_copy;
  static const IconData chevronDown = Iconsax.arrow_down_1_copy;
  static const IconData close = Iconsax.close_circle_copy;
  static const IconData more = Iconsax.more_copy;
  static const IconData check = Iconsax.tick_circle_copy;
  static const IconData info = Iconsax.info_circle_copy;
  static const IconData warning = Iconsax.warning_2_copy;
  static const IconData danger = Iconsax.danger_copy;
  static const IconData refresh = Iconsax.refresh_copy;
  static const IconData reorder = Iconsax.sort_copy;
  static const IconData note = Iconsax.note_text_copy;
  static const IconData customField = Iconsax.note_1_copy;
  static const IconData tag = Iconsax.tag_copy;
  static const IconData keyboard = Iconsax.keyboard_copy;
  static const IconData magic = Iconsax.magicpen_copy;
  static const IconData filter = Iconsax.filter_copy;
  static const IconData drag = Iconsax.menu_1_copy;

  // --- AUTH ---
  static const IconData email = Iconsax.sms_copy;
  static const IconData phone = Iconsax.call_copy;
  static const IconData fingerprint = Iconsax.finger_scan_copy;

  // --- HOME ---
  static const IconData search = Iconsax.search_normal_1_copy;
  static const IconData add = Iconsax.add_copy;
  static const IconData key = Iconsax.key_copy;
  static const IconData vault = Iconsax.home_2_copy;
  static const IconData vaultBold = Iconsax.home_2;
  static const IconData generator = Iconsax.flash_1_copy;
  static const IconData weak = Iconsax.shield_cross_copy;
  static const IconData reused = Iconsax.repeat_copy;

  // --- SETTINGS ---
  static const IconData settings = Iconsax.setting_2_copy;
  static const IconData settingsBold = Iconsax.setting_2;
  static const IconData logout = Iconsax.logout_copy;
  static const IconData password = Iconsax.key_square_copy;
  static const IconData sun = Iconsax.sun_1_copy;
  static const IconData moon = Iconsax.moon_copy;
  static const IconData auto = Iconsax.monitor_copy;
  static const IconData language = Iconsax.language_square_copy;
  static const IconData palette = Iconsax.brush_2_copy;
  static const IconData import = Iconsax.document_download_copy;
  static const IconData export = Iconsax.document_upload_copy;
  static const IconData timer = Iconsax.timer_1_copy;
  static const IconData reminder = Iconsax.lock_copy;
  static const IconData deleteProfile = Iconsax.profile_delete_copy;
  static const IconData decoy = Iconsax.lock_slash_copy;
  static const IconData about = Iconsax.message_question_copy;
  static const IconData facebook = Iconsax.facebook_copy;
  static const IconData whatsapp = Iconsax.whatsapp_copy;

  // --- PASSWORD --- //
  static const IconData eyeClosed = Iconsax.eye_slash_copy;
  static const IconData eye = Iconsax.eye_copy;
}
