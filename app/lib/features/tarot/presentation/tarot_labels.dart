import '../../../l10n/app_localizations.dart';
import '../domain/tarot_reading.dart';

String slotLabel(AppLocalizations l, int index) =>
    [l.tarotPresent, l.tarotKey, l.tarotNext][index];
String cardLabel(AppLocalizations l, DrawnCard c) =>
    '${c.card.name(l)} · ${c.reversed ? l.tarotReversed : l.tarotUpright}';
String entitlementLabel(AppLocalizations l, ReadingEntitlements e) =>
    e.subscribed
    ? l.subActive
    : e.free > 0
    ? l.freeCount(e.free)
    : e.credits > 0
    ? l.creditCount(e.credits)
    : l.unlockReading;
