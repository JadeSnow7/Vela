// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get tabPast => '往日';

  @override
  String get tabToday => '今日';

  @override
  String get tabTomorrow => '明日';

  @override
  String get pastEmpty => '你写下的日记会出现在这里。';

  @override
  String get tomorrowEmpty => '有事拿不定主意时，来这里抽一张牌。';

  @override
  String get birthHeading => '出生资料';

  @override
  String get chooseDate => '选择出生日期';

  @override
  String get chooseTime => '选择出生时间';

  @override
  String get chooseCity => '选择出生城市';

  @override
  String get searchCity => '搜索城市或地区';

  @override
  String get noCities => '试试其他城市或地区';

  @override
  String get confirmChoice => '确认';

  @override
  String get nextStep => '继续';

  @override
  String get aiNote => 'AI 辅助内容，仅供自我反思。';

  @override
  String get invalidBirthTime => '当地跳过了这个时刻，请重选时间。';

  @override
  String get realityHeading => '最近的生活';

  @override
  String get optionalAnswers => '挑想回答的写，也可以跳过。';

  @override
  String get focusQuestion => '你最想推进哪件事？';

  @override
  String get drainQuestion => '最近什么事反复消耗你？';

  @override
  String get changeQuestion => '你希望看到什么改变？';

  @override
  String get visionHeading => '90 天愿景';

  @override
  String get visionHint => '我想画完第一本速写本。';

  @override
  String get generateCard => '生成底盘卡';

  @override
  String get chartHeading => '你的底盘卡';

  @override
  String get chartDetails => '查看详情';

  @override
  String get shareCard => '分享底盘卡';

  @override
  String get startJournal => '开始记录';

  @override
  String get editProfile => '修改资料';

  @override
  String get saveProfile => '保存修改';

  @override
  String get openProfile => '查看我的底盘卡';

  @override
  String get chartMonth => '这个月';

  @override
  String get sharePreview => '分享预览';

  @override
  String get birthHidden => '已隐藏精确出生资料';

  @override
  String get shareImage => '分享图片';

  @override
  String get detailsHeading => '底盘详情';

  @override
  String get pillars => '四柱干支';

  @override
  String get yearPillar => '年柱';

  @override
  String get monthPillar => '月柱';

  @override
  String get dayPillar => '日柱';

  @override
  String get hourPillar => '时柱';

  @override
  String get distribution => '五行分布';

  @override
  String get birthLocal => '出生地钟面时间';

  @override
  String get solarTime => '真太阳时';

  @override
  String get solarShift => '跨日校正';

  @override
  String get sameDay => '当天';

  @override
  String get previousDay => '前一天';

  @override
  String get nextDay => '后一天';

  @override
  String get longitudeOffset => '经度校正（相对 UTC）';

  @override
  String get equationOffset => '均时差';

  @override
  String get saveError => '保存失败，请再试一次。';

  @override
  String get shareError => '分享失败，请再试一次。';

  @override
  String chartKeyword(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'direct': '坦率',
      'persistent': '执着',
      'gentle': '温和',
      'adaptable': '灵活',
      'warm': '热忱',
      'expressive': '善表达',
      'attentive': '细心',
      'thoughtful': '体贴',
      'steady': '沉稳',
      'patient': '耐心',
      'caring': '关怀',
      'practical': '务实',
      'decisive': '果断',
      'frank': '直爽',
      'precise': '细致',
      'discerning': '善辨',
      'curious': '好奇',
      'open': '开朗',
      'observant': '敏锐',
      'reflective': '善思',
      'inventive': '有创意',
      'enthusiastic': '有热情',
      'dependable': '可靠',
      'organized': '有条理',
      'receptive': '善倾听',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String monthTone(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'same': '可以重拾一种让你自在的节奏。',
      'express': '可以挑一个念头，把它做成小作品。',
      'shape': '可以选一件小事，按自己的步调推进。',
      'pressure': '面对新要求，可以给自己一点回应的时间。',
      'support': '可以留意，哪些人或事让你恢复精神。',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String elementName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'wood': '木',
      'fire': '火',
      'earth': '土',
      'metal': '金',
      'water': '水',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String minutesValue(String minutes) {
    return '$minutes 分钟';
  }
}
