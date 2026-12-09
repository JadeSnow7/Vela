/// Typed asset paths for the Vela PNG Asset Pack.
///
/// All raster assets include Flutter resolution-aware `1x`, `2.0x`, and `3.0x`
/// variants under `app/assets/` and follow `DESIGN.md` contrast and dual-mood
/// rules (Warm Paper `#F4F0E8` / Night Paper `#1A1C19` / Deep Space `#0C0E14`).
abstract final class VelaAssets {
  // MARK: - Icons (24x24pt logical, 1x/2x/3x)
  static String iconJournal({bool night = false}) =>
      'assets/icons/ic_journal_${night ? 'night' : 'light'}.png';
  static String iconQuill({bool night = false}) =>
      'assets/icons/ic_quill_${night ? 'night' : 'light'}.png';
  static String iconCompass({bool night = false}) =>
      'assets/icons/ic_compass_${night ? 'night' : 'light'}.png';
  static String iconProfile({bool night = false}) =>
      'assets/icons/ic_profile_${night ? 'night' : 'light'}.png';
  static String iconBell({bool night = false}) =>
      'assets/icons/ic_bell_${night ? 'night' : 'light'}.png';
  static String iconSettings({bool night = false}) =>
      'assets/icons/ic_settings_${night ? 'night' : 'light'}.png';
  static String iconStarburst({bool night = false}) =>
      'assets/icons/ic_starburst_${night ? 'night' : 'light'}.png';
  static String iconMoon({bool night = false}) =>
      'assets/icons/ic_moon_${night ? 'night' : 'light'}.png';
  static String iconMic({bool night = false}) =>
      'assets/icons/ic_mic_${night ? 'night' : 'light'}.png';
  static String iconLeaf({bool night = false}) =>
      'assets/icons/ic_leaf_${night ? 'night' : 'light'}.png';

  /// Moon phase strip index from 1 (thin waxing) through 4 (full) to 7 (thin waning).
  static String moonPhase(int index, {bool night = false}) {
    assert(
      index >= 1 && index <= 7,
      'Moon phase index must be between 1 and 7',
    );
    return 'assets/icons/moon_phases/moon_phase_${index}_${night ? 'night' : 'light'}.png';
  }

  // MARK: - Buttons & Pills (52pt height / 12pt radius primary, 1x/2x/3x)
  static const btnPrimaryPaper = 'assets/buttons/btn_primary_paper.png';
  static const btnPrimaryPaperPressed =
      'assets/buttons/btn_primary_paper_pressed.png';
  static const btnPrimaryNight = 'assets/buttons/btn_primary_night.png';
  static const btnPrimaryNightPressed =
      'assets/buttons/btn_primary_night_pressed.png';
  static const btnSecondaryPaper = 'assets/buttons/btn_secondary_paper.png';
  static const btnSecondaryNight = 'assets/buttons/btn_secondary_night.png';
  static const pillTagPaperDefault =
      'assets/buttons/pill_tag_paper_default.png';
  static const pillTagPaperSelected =
      'assets/buttons/pill_tag_paper_selected.png';
  static const pillTagNightAccent = 'assets/buttons/pill_tag_night_accent.png';
  static const btnVoiceOrbIdle = 'assets/buttons/btn_voice_orb_idle.png';
  static const btnVoiceOrbActive = 'assets/buttons/btn_voice_orb_active.png';

  // MARK: - Backgrounds & Card Surfaces (1x/2x/3x)
  static const bgPaperWarm = 'assets/backgrounds/bg_paper_warm.png';
  static const bgPaperNight = 'assets/backgrounds/bg_paper_night.png';
  static const bgPaperMountainHeader =
      'assets/backgrounds/bg_paper_mountain_header.png';
  static const bgTarotDeepSpace = 'assets/backgrounds/bg_tarot_deep_space.png';
  static const bgTarotMountainMist =
      'assets/backgrounds/bg_tarot_mountain_mist.png';
  static const bgCardQuotePaper = 'assets/backgrounds/bg_card_quote_paper.png';
  static const bgCardTarotBack = 'assets/backgrounds/bg_card_tarot_back.png';
  static const bgCardTarotFrame = 'assets/backgrounds/bg_card_tarot_frame.png';

  // MARK: - Decorations (1x/2x/3x)
  static const dividerPaperOrnate =
      'assets/decorations/divider_paper_ornate.png';
  static const dividerNightGold = 'assets/decorations/divider_night_gold.png';
  static const cornerFloralPaper = 'assets/decorations/corner_floral_paper.png';
  static const constellationAccentGold =
      'assets/decorations/constellation_accent_gold.png';
  static const waxSealVermilion = 'assets/decorations/wax_seal_vermilion.png';

  // MARK: - Illustrations
  static const tarotMoonFront = 'assets/illustrations/tarot_moon_front.png';

  static const gardenDividerVine = 'assets/themes/garden/divider_vine.png';
  static const gardenGreenhouseHeader =
      'assets/themes/garden/greenhouse_header.png';
  static const gardenIcCompass = 'assets/themes/garden/ic_compass.png';
  static const gardenIcJournal = 'assets/themes/garden/ic_journal.png';
  static const gardenIcProfile = 'assets/themes/garden/ic_profile.png';
  static const gardenIcQuill = 'assets/themes/garden/ic_quill.png';
  static const gardenMiniCard = 'assets/themes/garden/mini_card.png';
  static const gardenWishCloud = 'assets/themes/garden/wish_cloud.png';
  static const lunarAirLunarOrb3D = 'assets/themes/lunar_air/lunar_orb_3d.png';
  static const lunarAirMiniCard = 'assets/themes/lunar_air/mini_card.png';
  static const moonlightBotanicalBranch =
      'assets/themes/moonlight/botanical_branch.png';
  static const moonlightMiniCard = 'assets/themes/moonlight/mini_card.png';
  static const starryArchMoonHeader =
      'assets/themes/starry/arch_moon_header.png';
  static const starryIcCompass = 'assets/themes/starry/ic_compass.png';
  static const starryIcJournal = 'assets/themes/starry/ic_journal.png';
  static const starryIcProfile = 'assets/themes/starry/ic_profile.png';
  static const starryIcQuill = 'assets/themes/starry/ic_quill.png';
  static const starryMiniCard = 'assets/themes/starry/mini_card.png';
}
