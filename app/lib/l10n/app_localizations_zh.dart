// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get tabHome => '首页';

  @override
  String get tabRecord => '记录';

  @override
  String get tabReview => '回顾';

  @override
  String get tabExplore => '探索';

  @override
  String get returnHome => '返回首页';

  @override
  String get arcIntro => '选一件在意的事，分四次慢慢看清。';

  @override
  String get arcStart => '开始新课题';

  @override
  String get arcNew => '新课题';

  @override
  String get arcTopic => '最近在意哪件事？';

  @override
  String get arcInput => '此刻的感受或现状';

  @override
  String get arcContext => '相关背景（选填）';

  @override
  String get arcSend => '提交记录';

  @override
  String get arcSending => '正在整理这次记录…';

  @override
  String get arcContinue => '继续下一步';

  @override
  String get arcView => '查看记录';

  @override
  String get arcJournal => '记一笔日常观察';

  @override
  String arcWait(String time) {
    return '可在$time后继续';
  }

  @override
  String get arcStepOne => '选定课题';

  @override
  String get arcStepTwo => '情境观察';

  @override
  String get arcStepThree => '尝试微行动';

  @override
  String get arcStepFour => '回看变化';

  @override
  String get arcPromptTwo => '最近哪一幕让你想起这件事？';

  @override
  String get arcPromptThree => '你想试着做一点什么改变？';

  @override
  String get arcPromptFour => '回看这几天，你留意到了什么？';

  @override
  String get arcPrevious => '上次留下的问题';

  @override
  String get arcArchive => '已归档课题';

  @override
  String get arcShelve => '暂时搁置';

  @override
  String get arcShelveAsk => '暂时搁置这个课题？';

  @override
  String get arcShelveNote => '可以在回顾里重读已有记录。';

  @override
  String get arcKeep => '保留课题';

  @override
  String get arcShelved => '已搁置';

  @override
  String get arcCompleted => '已结案';

  @override
  String get arcFeedback => '现在感觉如何？';

  @override
  String get arcClearer => '更清楚了';

  @override
  String get arcLighter => '轻松了一些';

  @override
  String get arcThinking => '还在思考';

  @override
  String get arcUnhelpful => '没帮到我';

  @override
  String get arcNote => '补充一句（选填）';

  @override
  String get arcSaveFeedback => '提交反馈';

  @override
  String get arcSkip => '先跳过';

  @override
  String get arcJournalSource => '日记原文';

  @override
  String get arcTurnSource => '此前的课题记录';

  @override
  String get arcProfileSource => '建档时的自述';

  @override
  String get arcOffline => '当前离线，可查看本机记录。';

  @override
  String get arcMissing => '暂时找不到这个课题。';

  @override
  String get arcSyncError => '课题同步失败，可重新加载。';

  @override
  String get arcCacheError => '暂时无法读取本机课题。';

  @override
  String get arcInvalid => '请检查输入后重试。';

  @override
  String get arcZoneError => '请检查设备时区后重试。';

  @override
  String get arcEntitlement => '当前账号暂无课题使用资格。';

  @override
  String get arcConflict => '课题已有更新，请重新打开。';

  @override
  String get arcBusy => '这一步正在处理，请稍后重试。';

  @override
  String get arcActiveExists => '请回首页继续当前课题。';

  @override
  String get arcLimit => '今天已达上限，明天再来。';

  @override
  String get arcGenerationError => '这次整理未完成，可以重试。';

  @override
  String get arcReminderTitle => '课题提醒';

  @override
  String get arcReminderBody => '有空时，可以继续下一步。';

  @override
  String get arcRequired => '请填写课题和此刻的感受。';

  @override
  String get arcResponse => '你的观察';

  @override
  String get arcCare => '先停一停，找一份支持。';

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
  String get enterHome => '进入首页';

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
  String get unknownBirthTime => '不确定出生时间';

  @override
  String get threePillars => '三柱干支';

  @override
  String get dateOnlyChart => '按出生当日排盘，未精确到时刻';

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

  @override
  String get manualAction => '写下自己的微行动';

  @override
  String get singleSpread => '单张牌';

  @override
  String get threeSpread => '三张牌';

  @override
  String get shuffleCards => '重新洗牌';

  @override
  String get tarotQuestion => '有什么让你犹豫？（选填）';

  @override
  String get revealAll => '全部揭开';

  @override
  String get revealCard => '轻触揭牌';

  @override
  String get tarotPresent => '① 当下';

  @override
  String get tarotKey => '② 关键';

  @override
  String get tarotNext => '③ 下一步';

  @override
  String get tarotUpright => '正位';

  @override
  String get tarotReversed => '逆位';

  @override
  String get readOne => '结合我的日记解读';

  @override
  String get readThree => '结合我的日记解读三张牌';

  @override
  String freeCount(int count) {
    return '还剩 $count 次免费';
  }

  @override
  String creditCount(int count) {
    return '剩余 $count 次';
  }

  @override
  String get subActive => '已订阅';

  @override
  String get unlockReading => '解锁解读';

  @override
  String get threeReading => '三张牌推演';

  @override
  String get journalCitations => '引用自你的日记';

  @override
  String get readingAction => '可选微行动';

  @override
  String get addTomorrow => '加入明日微行动';

  @override
  String get addedTomorrow => '✓ 已加入明日微行动';

  @override
  String get tomorrowActions => '明日微行动';

  @override
  String get cloudNeeded => '连接云端服务后即可结合日记解读。';

  @override
  String get dailyLimit => '今日解读次数已达上限，明天可以再试。';

  @override
  String get readingBusy => '正在结合你的日记解读…';

  @override
  String get readingInProgress => '这次解读仍在生成，稍后可重试。';

  @override
  String get modelFailure => '解读服务暂时未能生成完整结果，请重试。';

  @override
  String get syncFailure => '未能同步记录，请检查连接后重试。';

  @override
  String get freeExhausted => '3 次免费推演已用完。你仍可免费写日记、抽牌和阅读基础牌意。';

  @override
  String get monthlyOffer => 'Vela Pro 月订阅';

  @override
  String get monthlyDetail => '订阅期间可使用深度解读和追问。';

  @override
  String get packOffer => '次数包';

  @override
  String get packDetail => '次数包一次购买，长期有效。';

  @override
  String get rewardOffer => '用短广告兑换一次解读';

  @override
  String get rewardDetail => '每日限 1 次，尚未开放。日记与抽牌全程无横幅广告。';

  @override
  String get backToCards => '返回免费牌意';

  @override
  String get tarotMissing => '找不到这次抽牌记录。';

  @override
  String get readingSummary => '关于你的问题';

  @override
  String tarotName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'fool': '愚者',
      'magician': '魔术师',
      'high_priestess': '女祭司',
      'empress': '女皇',
      'emperor': '皇帝',
      'hierophant': '教皇',
      'lovers': '恋人',
      'chariot': '战车',
      'strength': '力量',
      'hermit': '隐士',
      'wheel_of_fortune': '命运之轮',
      'justice': '正义',
      'hanged_man': '倒吊人',
      'death': '死神',
      'temperance': '节制',
      'devil': '恶魔',
      'tower': '高塔',
      'star': '星星',
      'moon': '月亮',
      'sun': '太阳',
      'judgement': '审判',
      'world': '世界',
      'wands_1': '权杖一',
      'wands_2': '权杖二',
      'wands_3': '权杖三',
      'wands_4': '权杖四',
      'wands_5': '权杖五',
      'wands_6': '权杖六',
      'wands_7': '权杖七',
      'wands_8': '权杖八',
      'wands_9': '权杖九',
      'wands_10': '权杖十',
      'wands_11': '权杖侍从',
      'wands_12': '权杖骑士',
      'wands_13': '权杖王后',
      'wands_14': '权杖国王',
      'cups_1': '圣杯一',
      'cups_2': '圣杯二',
      'cups_3': '圣杯三',
      'cups_4': '圣杯四',
      'cups_5': '圣杯五',
      'cups_6': '圣杯六',
      'cups_7': '圣杯七',
      'cups_8': '圣杯八',
      'cups_9': '圣杯九',
      'cups_10': '圣杯十',
      'cups_11': '圣杯侍从',
      'cups_12': '圣杯骑士',
      'cups_13': '圣杯王后',
      'cups_14': '圣杯国王',
      'swords_1': '宝剑一',
      'swords_2': '宝剑二',
      'swords_3': '宝剑三',
      'swords_4': '宝剑四',
      'swords_5': '宝剑五',
      'swords_6': '宝剑六',
      'swords_7': '宝剑七',
      'swords_8': '宝剑八',
      'swords_9': '宝剑九',
      'swords_10': '宝剑十',
      'swords_11': '宝剑侍从',
      'swords_12': '宝剑骑士',
      'swords_13': '宝剑王后',
      'swords_14': '宝剑国王',
      'pentacles_1': '星币一',
      'pentacles_2': '星币二',
      'pentacles_3': '星币三',
      'pentacles_4': '星币四',
      'pentacles_5': '星币五',
      'pentacles_6': '星币六',
      'pentacles_7': '星币七',
      'pentacles_8': '星币八',
      'pentacles_9': '星币九',
      'pentacles_10': '星币十',
      'pentacles_11': '星币侍从',
      'pentacles_12': '星币骑士',
      'pentacles_13': '星币王后',
      'pentacles_14': '星币国王',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String tarotUp(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'fool': '给未知留一点空间，试一步就好。',
      'magician': '手边已有能派上用场的工具。',
      'high_priestess': '安静片刻，听听尚未说出口的想法。',
      'empress': '给正在生长的事一些照料。',
      'emperor': '一道清楚的边界能让合作更踏实。',
      'hierophant': '向信任的人请教一种成熟的做法。',
      'lovers': '把在意的价值说清楚，再做选择。',
      'chariot': '选准方向，再协调手上的力量。',
      'strength': '温和也能帮助你守住界限。',
      'hermit': '独处一会，找到自己愿意跟随的线索。',
      'wheel_of_fortune': '留意变化里出现的新选择。',
      'justice': '把事实和感受分别写下再衡量。',
      'hanged_man': '允许暂停，从另一面看同一件事。',
      'death': '辨认一个自然收尾的阶段。',
      'temperance': '试着把两种需要调到合适的比例。',
      'devil': '观察反复牵动你的习惯。',
      'tower': '改变发生时先找到可靠的支点。',
      'star': '留意一件让希望变得具体的小事。',
      'moon': '模糊处可以先留白，等更多线索。',
      'sun': '说出今天值得分享的一点喜悦。',
      'judgement': '回望过去，认出自己已经学到的事。',
      'world': '为完成的一段经历收个尾。',
      'wands_1': '抓住灵感，做一个小尝试。',
      'wands_2': '从两个方向里选一个探索。',
      'wands_3': '看看第一步带来了什么回应。',
      'wands_4': '与同行的人庆祝阶段性的完成。',
      'wands_5': '不同意见里可能藏着新思路。',
      'wands_6': '接受一句对付出的肯定。',
      'wands_7': '为珍惜的事守住一个位置。',
      'wands_8': '趁信息清楚时传达下一步。',
      'wands_9': '为最后一段路保留体力。',
      'wands_10': '清点肩上的任务，找出可分担的部分。',
      'wands_11': '让好奇心带你试一件新事。',
      'wands_12': '把热情用在一个明确方向上。',
      'wands_13': '用自然的热情邀请他人参与。',
      'wands_14': '说清愿景，让同行者也能出力。',
      'cups_1': '给刚浮现的感受一个名字。',
      'cups_2': '用一次真诚的倾听靠近彼此。',
      'cups_3': '和朋友分享值得庆祝的小事。',
      'cups_4': '在接受邀请前听听自己的意愿。',
      'cups_5': '给失落一点空间，也看看仍有的支持。',
      'cups_6': '回想一次让你安心的善意。',
      'cups_7': '把心动的选项列出来比较。',
      'cups_8': '离开消耗你的安排，留出空间。',
      'cups_9': '留意一份已经拥有的满足。',
      'cups_10': '和身边的人说说共同在意的生活。',
      'cups_11': '用开放的心接住一句新表达。',
      'cups_12': '把善意变成一次具体的邀约。',
      'cups_13': '倾听他人，也留意自己的感受。',
      'cups_14': '先安顿情绪，再回应对方。',
      'swords_1': '用一句清楚的话写下核心问题。',
      'swords_2': '给难选的决定补上一条信息。',
      'swords_3': '给受伤的感受一个诚实的名字。',
      'swords_4': '在回应前留一段安静休息。',
      'swords_5': '看看赢得争论需要付出什么代价。',
      'swords_6': '在过渡期带上真正需要的支持。',
      'swords_7': '为自己的计划留出思考空间。',
      'swords_8': '区分实际的限制和预设的限制。',
      'swords_9': '把反复担心的事写下来。',
      'swords_10': '承认一个耗力阶段已经结束。',
      'swords_11': '带着好奇心核对听到的消息。',
      'swords_12': '把明确的想法化为及时的行动。',
      'swords_13': '直接表达需要，同时保留善意。',
      'swords_14': '用一致的标准衡量眼前的选择。',
      'pentacles_1': '珍惜一个能实际动手的机会。',
      'pentacles_2': '给两项责任安排可持续的节奏。',
      'pentacles_3': '让不同专长的人一起完善作品。',
      'pentacles_4': '留心资源和安全感的关系。',
      'pentacles_5': '具体说出此刻需要哪种帮助。',
      'pentacles_6': '让给予和接受都保有选择。',
      'pentacles_7': '看看长期投入已经长出了什么。',
      'pentacles_8': '通过一次专注练习打磨细节。',
      'pentacles_9': '享受靠自己积累的一点从容。',
      'pentacles_10': '谈谈希望长期留下的支持。',
      'pentacles_11': '用初学者的眼光练一项实用技能。',
      'pentacles_12': '按稳定的步伐完成手边的事。',
      'pentacles_13': '用具体照料改善日常生活。',
      'pentacles_14': '用已有的资源支持长期目标。',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String tarotDown(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'fool': '先看清脚下，再决定要走多远。',
      'magician': '把精力从展示能力转向一个具体用途。',
      'high_priestess': '分清自己的感觉和别人的期待。',
      'empress': '留一份照顾给自己的身体和生活。',
      'emperor': '看看哪条旧规矩可以松动一点。',
      'hierophant': '看看沿用的做法是否仍适合你。',
      'lovers': '给彼此不同的需要留出谈话空间。',
      'chariot': '放慢脚步，确认方向是否仍合适。',
      'strength': '疲惫时可以换一种更轻的做法。',
      'hermit': '把独自反复思考的问题说给可信的人听。',
      'wheel_of_fortune': '先把注意力放回可调整的一件事。',
      'justice': '补听一个尚未考虑的角度。',
      'hanged_man': '为等待设一个重新查看的时间。',
      'death': '慢慢松开已经不合适的安排。',
      'temperance': '一次只调小一个让你失衡的负担。',
      'devil': '从一个小选择开始找回主动。',
      'tower': '给一直推迟的调整留一个入口。',
      'star': '把遥远的期望缩小成可触及的一步。',
      'moon': '把猜测和已经知道的事分开放。',
      'sun': '平常的小进展也值得被看见。',
      'judgement': '暂缓自责，给一次尝试新的解释。',
      'world': '找出完成之前还想照顾的一个细节。',
      'wands_1': '让想法歇一会，再挑一个开始。',
      'wands_2': '缩小规划的范围，让选择更轻松。',
      'wands_3': '给迟来的回应多留一点时间。',
      'wands_4': '为自己的节奏安排一次小庆祝。',
      'wands_5': '把争论带回一个共同的问题。',
      'wands_6': '用自己的标准辨认进步。',
      'wands_7': '辨认哪场争执可以放下。',
      'wands_8': '消息纷杂时先核对优先顺序。',
      'wands_9': '累的时候可以请人接一棒。',
      'wands_10': '放下一件并非必须亲自完成的事。',
      'wands_11': '先记下点子，暂缓承诺。',
      'wands_12': '先确认时机，再投入精力。',
      'wands_13': '给创作留一点私人空间。',
      'wands_14': '听听他人对方向的反馈。',
      'cups_1': '留意还没被自己接住的心情。',
      'cups_2': '说清楚一处彼此理解不同的地方。',
      'cups_3': '找到一种适合当下精力的相聚方式。',
      'cups_4': '重新看一眼被忽略的邀请。',
      'cups_5': '允许自己逐步回到日常。',
      'cups_6': '把旧经验放回今天的处境里衡量。',
      'cups_7': '挑一个可以查证的选项了解。',
      'cups_8': '问问自己还想留下什么。',
      'cups_9': '区分真正的满足和外界的认可。',
      'cups_10': '给不同的幸福想象留位置。',
      'cups_11': '用简单的话说出敏感的感受。',
      'cups_12': '确认期待是否与现实相符。',
      'cups_13': '把照料他人的一部分力气留给自己。',
      'cups_14': '找一个安全的地方说出压下的感受。',
      'swords_1': '再核对一项仍然模糊的事实。',
      'swords_2': '承认犹豫，再缩小选择范围。',
      'swords_3': '按自己的步调修复一处裂痕。',
      'swords_4': '留意身体是否在提醒你停一停。',
      'swords_5': '试着开启一次更平和的对话。',
      'swords_6': '找出让转变缓慢的一处牵挂。',
      'swords_7': '用坦诚替代一处不必要的绕行。',
      'swords_8': '试探一个比想象中宽松的边界。',
      'swords_9': '找一个可信的人分担忧虑。',
      'swords_10': '从一件能恢复体力的小事开始。',
      'swords_11': '开口前先整理想问的问题。',
      'swords_12': '在赶路前确认自己听清了对方。',
      'swords_13': '给明确的判断补上一点同理心。',
      'swords_14': '请别人指出你推理里的盲点。',
      'pentacles_1': '把投入需要的时间算清楚。',
      'pentacles_2': '先简化一项正在兼顾的任务。',
      'pentacles_3': '再确认一次合作中的分工。',
      'pentacles_4': '试着分享一份有余的资源。',
      'pentacles_5': '留意一处已经能接上的支持。',
      'pentacles_6': '检查一段交换是否令双方舒服。',
      'pentacles_7': '重新衡量等待的成本。',
      'pentacles_8': '从重复工作里找一个改进点。',
      'pentacles_9': '重新定义适合自己的充足。',
      'pentacles_10': '检查继承下来的期待是否合适。',
      'pentacles_11': '把学习目标拆成一次练习。',
      'pentacles_12': '给僵化的日程留一点弹性。',
      'pentacles_13': '给自己的生活也安排一点照料。',
      'pentacles_14': '重新检查安全感是否过于依赖积累。',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get followUp => '继续追问';

  @override
  String get followHeading => '追问';

  @override
  String get followNotice => '内容由 AI 生成，仅供自我反思。';

  @override
  String turnsLeft(int count) {
    return '还可追问 $count 轮';
  }

  @override
  String get threadEnded => '本次追问已结束。';

  @override
  String get followInput => '想继续问什么？';

  @override
  String get sendQuestion => '发送追问';

  @override
  String get yourMessage => '我';

  @override
  String get aiMessage => 'AI';

  @override
  String get cloudReflection => '请连接云端后继续。';

  @override
  String get weekOverview => '本周记录与变化';

  @override
  String weekCounts(int days, int draws) {
    return '记录 $days 天 · 抽牌 $draws 次';
  }

  @override
  String get weeklyTitle => '7 日周报';

  @override
  String get viewWeekly => '查看 7 日周报';

  @override
  String get weekEmpty => '写下这周记得的一件小事。';

  @override
  String get limitedWeek => '本周可用记录有限。';

  @override
  String get weekAction => '下周可尝试的微行动';

  @override
  String get updateWeek => '更新周报';

  @override
  String get previousWeeks => '其他周报';

  @override
  String get weekRefreshLimit => '这期周报已达更新上限。';

  @override
  String get reflectionInProgress => '正在处理，请稍后重试。';

  @override
  String get reflectionLimit => '今日已达上限，请明天再来。';

  @override
  String get accountSection => '账号与关于';

  @override
  String get aboutTitle => '隐私政策与关于';

  @override
  String get exportAccount => '导出我的数据';

  @override
  String get deleteAccount => '删除账号';

  @override
  String get deleteConfirmTitle => '永久删除账号？';

  @override
  String get deleteConfirmBody =>
      '本机和 Vela 云端账号中的档案、日记、抽牌、追问、周报和行动都将删除，无法恢复。想保留记录，可以先导出。如有订阅，请在商店设置里单独管理。';

  @override
  String get keepAccount => '保留账号';

  @override
  String get deletePermanently => '永久删除';

  @override
  String get appleDeleteRequiresIos => '已关联 Apple 登录，请在 iOS 设备上删除账号。';

  @override
  String get accountDeleteFailed => '删除失败，本机记录已保留。请检查网络后重试。';

  @override
  String get cleanupFailed => '云端账号已删除。请重试以清空本机记录。';

  @override
  String get exportFailed => '导出失败，请重新导出。';

  @override
  String get localExportNotice => '云端暂不可用，本次导出包含本机可用记录。';

  @override
  String get privacyDataHeading => '保存哪些数据';

  @override
  String get privacyDataBody =>
      'Vela 保存出生资料、现实处境回答和 90 天愿景，用来建立个人档案。你选择保存的日记、情绪标签、抽牌、问题、追问和行动构成个人记录。语音输入使用系统听写，提醒时间保存在本机。绑定的邮箱或手机号用于接收验证码和找回账号。';

  @override
  String get privacyServiceHeading => '服务如何使用数据';

  @override
  String get privacyServiceBody =>
      '启用云端功能后，Supabase 保存账号和同步记录。Vela 将相关文字和选取的记忆发送给 OpenAI 或 Google，用于生成反馈、推演和周报，并按账号记录模型用量和估算费用。RevenueCat 的购买通知用于更新次数和订阅。启用使用统计时，PostHog 会收到标识符及功能使用、次数、是否触发危机关怀等信息。统计不含日记正文、出生资料、处境回答和私人问题。';

  @override
  String get privacyProtectionHeading => '记录如何受到保护';

  @override
  String get privacyProtectionBody =>
      '正式云服务使用 TLS（传输加密），云端记录采用存储加密。数据库通过 RLS（行级安全）限制每个账号可读取的记录。获得授权的服务器功能会读取生成 AI 反馈所需的数据。';

  @override
  String get privacyControlHeading => '管理个人记录';

  @override
  String get privacyControlBody =>
      '你可以在“账号与关于”中导出 JSON 格式的副本，也可以永久删除 Vela 账号及其记录。删除云端账号需要联网。离线导出包含本机可用的记录。已另存或分享的副本由接收方保管。订阅请在对应商店管理。';

  @override
  String get disclaimerHeading => 'AI 反馈与紧急求助';

  @override
  String get disclaimerBody =>
      'Vela 用于记录与自我回顾。AI 建议和牌面解读可能出错，无法预测结果或提供专业的医疗、财务及法律意见。是否采取行动由你决定。Vela 无法监护人身安全或代为呼救。如有迫切危险，请联系当地紧急服务，或请身边可信的人陪伴你。';

  @override
  String get themeSection => '主题与外观';

  @override
  String get themeStyleLabel => '视觉风格';

  @override
  String get themeStyleCeladon => '静谧青玉';

  @override
  String get themeStylePineInk => '松烟宣纸';

  @override
  String get themeStyleMoonlight => '月光手稿';

  @override
  String get themeStyleGarden => '心愿花园';

  @override
  String get themeStyleLunarAir => '月镜清风';

  @override
  String get moonRhythmHeading => '我的节律';

  @override
  String moonRhythmPosition(int phase) {
    return '月相，第 $phase 阶段，共 7 个阶段';
  }

  @override
  String get themeStyleStarry => '星夜档案';

  @override
  String get themeModeLabel => '外观模式';

  @override
  String get themeModeSystem => '跟随系统';

  @override
  String get themeModeLight => '浅色';

  @override
  String get themeModeDark => '深色';

  @override
  String get guestAccount => '访客账号';

  @override
  String get appleSignIn => '使用 Apple 登录';

  @override
  String get googleSignIn => '使用 Google 登录';

  @override
  String get signOut => '退出登录';

  @override
  String get switchAccount => '切换账号';

  @override
  String get switchNotice =>
      '此登录方式已关联其他 Vela 账号。切换后将显示该账号的记录。当前记录不会合并，访客记录可能无法再次访问。';

  @override
  String get authFailed => '操作未完成。请检查网络和账号设置后重试。';

  @override
  String get hydrationNotice => '请完成同步，查看你的记录。';

  @override
  String get billingBenefit => '选择适合你的日记深度解读方式。';

  @override
  String get storeUnavailable => '暂时无法连接商店，请稍后重试。';

  @override
  String subscribePrice(String price) {
    return '订阅 · 每月 $price';
  }

  @override
  String buyReadings(String price, int count) {
    return '$count 次解读 · $price';
  }

  @override
  String get renewalNotice => '按月扣费，自动续订。你可随时在 Apple 账户设置中取消。';

  @override
  String get renewalNoticeAndroid => '按月扣费，自动续订。你可随时在 Google Play 订阅设置中取消。';

  @override
  String get trialPrice => '免费试用';

  @override
  String introOffer(String price, String period, int cycles) {
    return '符合条件可享：每 $period $price，共 $cycles 期，之后按月价续订。';
  }

  @override
  String get restorePurchases => '恢复购买';

  @override
  String get privacyPolicy => '隐私政策';

  @override
  String get termsOfUse => '使用条款';

  @override
  String get purchaseAwaitingApproval => '购买正在等待 App Store 批准。';

  @override
  String get purchaseAwaitingApprovalAndroid => '购买正在等待 Google Play 批准。';

  @override
  String get restoredNotice => '订阅已恢复。';

  @override
  String get purchaseNotice => '现在可以开始解读了。';

  @override
  String get pendingNotice => '商店已确认购买，权益正在同步。';

  @override
  String get noRestoreNotice => '没有可恢复的有效订阅。';

  @override
  String get transactionFailed => '暂时无法确认，请核对购买记录后再试。';

  @override
  String get linkFailed => '链接未能打开，请稍后再试。';

  @override
  String get purchaseDisclaimer => 'AI 解读仅供参考，行动由你决定。';

  @override
  String storeDays(int n) {
    return '$n 天';
  }

  @override
  String storeWeeks(int n) {
    return '$n 周';
  }

  @override
  String storeMonths(int n) {
    return '$n 个月';
  }

  @override
  String storeYears(int n) {
    return '$n 年';
  }

  @override
  String get otpBindEmail => '绑定邮箱';

  @override
  String get otpBindPhone => '绑定手机';

  @override
  String get otpEmailLogin => '用邮箱登录';

  @override
  String get otpPhoneLogin => '用手机登录';

  @override
  String get otpEmail => '邮箱地址';

  @override
  String get otpPhone => '手机号码';

  @override
  String get otpCode => '六位验证码';

  @override
  String get otpBack => '更改或重发';

  @override
  String get otpVerify => '验证';

  @override
  String get otpSend => '发送验证码';

  @override
  String get otpInvalid => '请检查格式后重试。';

  @override
  String get otpSendFailed => '暂未发送验证码，请核对邮箱或手机号后重试。';

  @override
  String get otpVerifyFailed => '验证码未通过，请核对或重新获取。';
}
