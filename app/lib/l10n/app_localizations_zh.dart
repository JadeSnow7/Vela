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

  @override
  String get writeEntry => '写日记';

  @override
  String get writeAnother => '再记一笔';

  @override
  String get viewEntry => '查看原文';

  @override
  String get journalPrompt => '今天哪件事让你印象最深？';

  @override
  String get journalHint => '写下今天发生的事…';

  @override
  String get journalMoodHeading => '今天的心情';

  @override
  String get journalOptional => '可多选，也可以跳过';

  @override
  String get startDictation => '开始听写';

  @override
  String get stopDictation => '停止';

  @override
  String get listening => '正在聆听';

  @override
  String get speechPermission => '请在设置中允许麦克风与语音识别';

  @override
  String get speechUnavailable => '听写暂不可用，可以继续打字';

  @override
  String get speechLanguage => '系统不支持此语言的听写';

  @override
  String get saveEntry => '保存日记';

  @override
  String get savingEntry => '正在保存日记';

  @override
  String get retryJournal => '重试';

  @override
  String get emptyJournal => '先写下几个字';

  @override
  String get journalStorageError => '无法写入日记，请检查存储空间';

  @override
  String get journalReadError => '无法读取本地日记文件';

  @override
  String get journalFeedbackError => '暂时无法生成回馈';

  @override
  String get missingEntry => '找不到这篇日记';

  @override
  String get affirmationHeading => '今日肯定语';

  @override
  String get actionHeading => '微行动';

  @override
  String get crisisHeading => '此刻有人可以帮你';

  @override
  String get crisisCare => '你值得被支持，可以联系一个信任的人。';

  @override
  String get crisisImmediate => '如有紧迫危险，请立即联系当地急救。';

  @override
  String get openSupport => '查看求助资源';

  @override
  String get returnToday => '返回今日';

  @override
  String get contactError => '无法打开，请复制下方联系方式';

  @override
  String get reminderHeading => '晨间提醒';

  @override
  String get reminderTime => '设置提醒时间';

  @override
  String get reminderDenied => '请在系统设置中允许通知';

  @override
  String get reminderError => '提醒设置失败，请重试';

  @override
  String get reminderNoticeTitle => '晨间日记';

  @override
  String get reminderNoticeBody => '写下此刻心里的一件事。';

  @override
  String journalMood(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'calm': '平静',
      'hopeful': '期待',
      'tense': '紧张',
      'tired': '疲惫',
      'relieved': '释然',
      'low': '低落',
      'scattered': '分心',
      'grateful': '感激',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String journalAffirmation(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'calm': '我可以把这份平静留给自己。',
      'hopeful': '今天我可以给期待留一点空间。',
      'tense': '我可以先停一停，再决定下一步。',
      'tired': '我可以给自己片刻休息。',
      'relieved': '我能留意此刻轻松了一点的地方。',
      'low': '我可以按自己的节奏度过今天。',
      'scattered': '我可以一次只关注一件事。',
      'grateful': '我可以记住一件值得感谢的事。',
      'balanced': '我可以给今天的感受留一点空间。',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String journalAction(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'wood': '写下一件今天想试的事',
      'fire': '发一句简短的感谢',
      'earth': '收好桌面上的一件物品',
      'metal': '划掉今天一件可省略的事',
      'water': '倒杯水，慢慢喝一口',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String crisisService(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'mainland': '中国大陆 · 心理援助热线',
      'hope': '中国大陆 · 希望24热线',
      'hongkong': '香港 · 撒玛利亚防止自杀会',
      'taiwan': '台湾 · 安心专线',
      'us': '美国 · 自杀与危机援助',
      'canada': '加拿大 · 自杀危机援助',
      'samaritans': '英国 · 撒玛利亚倾听服务',
      'nhs': '英格兰、苏格兰及威尔士 · NHS 紧急咨询',
      'directory': '按所在地区查找求助热线',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String get startingDictation => '正在准备听写';

  @override
  String get finishingDictation => '正在结束听写';

  @override
  String get selectedMood => '已选中';
}
