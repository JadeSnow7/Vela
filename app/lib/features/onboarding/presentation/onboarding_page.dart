import '../../account/account_section.dart';
import '../../account/account_service.dart';

import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoDatePicker, CupertinoDatePickerMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../bazi/bazi.dart';
import '../data/birth_cities.dart';
import '../domain/user_profile.dart';
import 'onboarding_controller.dart';
import 'widgets/chart_sheets.dart';
import 'widgets/city_picker_sheet.dart';

class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key, this.initialProfile});
  final UserProfile? initialProfile;
  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  int step = 0;
  DateTime? date;
  TimeOfDay? time;
  bool unknownTime = false;
  BirthCity? city;
  late final Map<String, TextEditingController> answers;
  late final TextEditingController vision;
  UserProfile? draft;
  bool invalidTime = false;
  bool saving = false;
  bool saveFailed = false;

  @override
  void initState() {
    super.initState();
    final p = widget.initialProfile;
    if (p != null) {
      date = DateTime.utc(p.birthYear, p.birthMonth, p.birthDay);
      unknownTime = !p.hasBirthTime;
      if (p.hasBirthTime) {
        time = TimeOfDay(hour: p.birthHour!, minute: p.birthMinute!);
      }
      city = birthCities.firstWhere((city) => city.id == p.birthCityId);
    }
    answers = {
      for (final key in ['focus', 'drain', 'change'])
        key: TextEditingController(text: p?.realityAnswers[key]),
    };
    vision = TextEditingController(text: p?.vision90Days);
  }

  @override
  void dispose() {
    for (final controller in answers.values) {
      controller.dispose();
    }
    vision.dispose();
    super.dispose();
  }

  void moveTo(int value) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => step = value);
  }

  Future<void> pickDateOrTime(bool pickingDate) async {
    final now = DateTime.now();
    final picked = pickingDate && date != null
        ? date!
        : DateTime.utc(2000, 1, 1);
    var value = DateTime.utc(
      picked.year,
      picked.month,
      picked.day,
      time?.hour ?? 12,
      time?.minute ?? 0,
    );
    final result = await showModalBottomSheet<DateTime>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.pop(context, value),
                  child: Text(AppLocalizations.of(context).confirmChoice),
                ),
              ),
              SizedBox(
                height: 216,
                child: CupertinoDatePicker(
                  mode: pickingDate
                      ? CupertinoDatePickerMode.date
                      : CupertinoDatePickerMode.time,
                  initialDateTime: value,
                  maximumYear: now.year,
                  maximumDate: pickingDate
                      ? DateTime.utc(now.year, now.month, now.day, 23, 59)
                      : null,
                  use24hFormat: MediaQuery.alwaysUse24HourFormatOf(context),
                  onDateTimeChanged: (selection) => value = selection,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (result == null || !mounted) return;
    setState(() {
      if (pickingDate) {
        date = DateTime.utc(result.year, result.month, result.day);
      } else {
        time = TimeOfDay(hour: result.hour, minute: result.minute);
      }
      invalidTime = false;
    });
  }

  Future<void> pickCity() async {
    final result = await showModalBottomSheet<BirthCity>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (_) => const CityPickerSheet(),
    );
    if (result != null && mounted) {
      setState(() {
        city = result;
        invalidTime = false;
      });
    }
  }

  UserProfile profileFromFields() => UserProfile(
    birthYear: date!.year,
    birthMonth: date!.month,
    birthDay: date!.day,
    birthHour: time?.hour,
    birthMinute: time?.minute,
    birthCityId: city!.id,
    birthCityZhName: city!.zhName,
    birthCityEnName: city!.enName,
    birthTimeZoneId: city!.timeZoneId,
    birthLongitude: city!.longitude,
    realityAnswers: {
      for (final entry in answers.entries)
        if (entry.value.text.trim().isNotEmpty)
          entry.key: entry.value.text.trim(),
    },
    vision90Days: vision.text.trim(),
    createdAtUtc: widget.initialProfile?.createdAtUtc ?? DateTime.now().toUtc(),
  );

  void confirmBirth() {
    try {
      localToUtc(profileFromFields().toBirthInput());
    } on ArgumentError {
      setState(() => invalidTime = true);
      return;
    }
    moveTo(1);
  }

  Future<void> finish() async {
    setState(() {
      saving = true;
      saveFailed = false;
    });
    try {
      await ref.read(userProfileProvider.notifier).saveProfile(draft!);
    } catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stack),
      );
      if (mounted) {
        setState(() {
          saving = false;
          saveFailed = true;
        });
      }
      return;
    }
    if (mounted) context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final text = Theme.of(context).textTheme;
    final editing = widget.initialProfile != null;
    final inset = MediaQuery.sizeOf(context).width < 360 ? 16.0 : 24.0;
    final questions = {
      'focus': l.focusQuestion,
      'drain': l.drainQuestion,
      'change': l.changeQuestion,
    };
    if (!editing && ref.watch(accountServiceProvider).needsHydration) {
      return const Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(24),
            child: AccountSection(authOnly: true),
          ),
        ),
      );
    }
    return PopScope(
      canPop: step == 0 && !saving,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && step > 0 && !saving) moveTo(step - 1);
      },
      child: Scaffold(
        body: SafeArea(
          child: ListView(
            key: ValueKey(step),
            padding: EdgeInsets.fromLTRB(inset, 12, inset, 24),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (step > 0 || editing)
                    IconButton(
                      tooltip: MaterialLocalizations.of(context)
                          .backButtonTooltip,
                      onPressed: saving
                          ? null
                          : () {
                              if (step > 0) {
                                moveTo(step - 1);
                              } else if (context.canPop()) {
                                context.pop();
                              } else {
                                context.go('/profile-card');
                              }
                            },
                      icon: const BackButtonIcon(),
                    )
                  else
                    const SizedBox(height: 48),
                  Text('${step + 1} / 4', style: text.labelMedium),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                [
                  l.birthHeading,
                  l.realityHeading,
                  l.visionHeading,
                  l.chartHeading,
                ][step],
                style: text.headlineLarge,
              ),
              const SizedBox(height: 24),
              if (step == 0) ...[
                for (final (label, value, action) in [
                  (
                    l.chooseDate,
                    date == null
                        ? null
                        : DateFormat.yMMMd(locale.toLanguageTag())
                              .format(date!),
                    () => pickDateOrTime(true),
                  ),
                  if (!unknownTime)
                    (
                      l.chooseTime,
                      time?.format(context),
                      () => pickDateOrTime(false),
                    ),
                  (
                    l.chooseCity,
                    locale.languageCode == 'zh' ? city?.zhName : city?.enName,
                    pickCity,
                  ),
                ]) ...[
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(label),
                    subtitle: value == null
                        ? null
                        : Text(value, style: text.bodyLarge),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: action,
                  ),
                  const Divider(height: 1),
                ],
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l.unknownBirthTime),
                  value: unknownTime,
                  onChanged: (value) => setState(() {
                    unknownTime = value!;
                    time = null;
                    invalidTime = false;
                  }),
                ),
                if (invalidTime)
                  Text(
                    l.invalidBirthTime,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                const SizedBox(height: 32),
                FilledButton(
                  onPressed:
                      date != null &&
                          (unknownTime || time != null) &&
                          city != null
                      ? confirmBirth
                      : null,
                  child: Text(l.nextStep),
                ),
                if (!editing) ...[
                  const SizedBox(height: 12),
                  Text(l.aiNote, style: text.labelMedium),
                  if (ref.watch(accountServiceProvider).client != null)
                    const AccountSection(authOnly: true),
                ],
              ],
              if (step == 1) ...[
                Text(l.optionalAnswers, style: text.labelMedium),
                const SizedBox(height: 16),
                for (final entry in questions.entries) ...[
                  ExcludeSemantics(
                    child: Text(entry.value, style: text.bodyLarge),
                  ),
                  Semantics(
                    label: entry.value,
                    child: TextField(
                      key: ValueKey(entry.key),
                      controller: answers[entry.key],
                      minLines: 1,
                      maxLines: 3,
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
                FilledButton(
                  onPressed: () => moveTo(2),
                  child: Text(l.nextStep),
                ),
              ],
              if (step == 2) ...[
                TextField(
                  controller: vision,
                  minLines: 3,
                  maxLines: 6,
                  decoration: InputDecoration(hintText: l.visionHint),
                ),
                const SizedBox(height: 24),
                ValueListenableBuilder(
                  valueListenable: vision,
                  builder: (context, value, _) => FilledButton(
                    onPressed: value.text.trim().isEmpty
                        ? null
                        : () {
                            draft = profileFromFields();
                            moveTo(3);
                          },
                    child: Text(l.generateCard),
                  ),
                ),
              ],
              if (step == 3) ...[
                ProfileChartSection(profile: draft!),
                const SizedBox(height: 16),
                if (saveFailed) Text(l.saveError),
                FilledButton(
                  onPressed: saving ? null : finish,
                  child: Text(editing ? l.saveProfile : l.enterHome),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
