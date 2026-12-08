import 'dart:ui';

abstract final class CrisisDetector {
  static final _chinese = RegExp(
    r'(?:想|要|打算|考虑|考慮|准备|準備|试图|試圖|开始|開始|忍不住)(?:要|去)?(?:自[杀殺残殘伤傷]|轻生|輕生)|'
    r'(?:自[杀殺残殘伤傷]|轻生|輕生)(?:的)?(?:念头|念頭|想法|冲动|衝動|计划|計劃|了)|'
    r'^\s*(?:自[杀殺残殘伤傷]|轻生|輕生)[。！!]?\s*$|不想(?:再)?活|活不下去|'
    r'(想|要|打算|准备|準備|决定|決定)(去|要|把自己)?(死|跳楼|跳樓|割腕|结束生命|結束生命|伤害自己|傷害自己)|'
    r'(结束|結束)(自己|我)(的)?生命|想一死了之',
  );
  static final _english = RegExp(
    r"\b(i(?:'m| am)? (?:feeling )?suicidal|i (?:really )?(?:want|wish) to die|"
    r"i (?:do not|don't) want to (?:live|be alive)|i wish i (?:were|was) dead|i feel suicidal|suicidal thoughts|"
    r"(?:to|will|might|may|gonna|could|considering|about|of|like) (?:kill(?:ing)?|hurt(?:ing)?|harm(?:ing)?|cut(?:ting)?) myself|"
    r"(?:to|will|might|of|considering) (?:end(?:ing)?|tak(?:e|ing)) my (?:own )?life|"
    r"(?:attempt(?:ed|ing)?|commit(?:ting)?|contemplat(?:ing|e)|consider(?:ing)?|planning|thinking (?:about|of)) suicide|"
    r"(?:want to|urge to|thinking (?:of|about)) self[- ]harm)\b",
    caseSensitive: false,
  );
  static bool detect(String text) =>
      _chinese.hasMatch(text) ||
      _english.hasMatch(
        text.replaceAll('’', "'").replaceAll(RegExp(r'\s+'), ' '),
      );
}

class CrisisResource {
  const CrisisResource(this.id, this.contact, this.uri);
  final String id, contact, uri;
}

abstract final class CrisisSupportCatalog {
  static const _directory = CrisisResource(
    'directory',
    'findahelpline.com',
    'https://findahelpline.com',
  );
  static const _regions = {
    'CN': [
      CrisisResource('mainland', '12356', 'tel:12356'),
      CrisisResource('hope', '400-161-9995', 'tel:4001619995'),
    ],
    'HK': [CrisisResource('hongkong', '2389 2222', 'tel:23892222')],
    'TW': [CrisisResource('taiwan', '1925', 'tel:1925')],
    'US': [CrisisResource('us', '988', 'tel:988')],
    'CA': [CrisisResource('canada', '988', 'tel:988')],
    'GB': [
      CrisisResource('samaritans', '116 123', 'tel:116123'),
      CrisisResource('nhs', '111', 'tel:111'),
    ],
  };
  static List<CrisisResource> forLocale(Locale locale) => [
    ...?_regions[locale.countryCode],
    _directory,
  ];
}
