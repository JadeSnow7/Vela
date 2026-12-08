import 'dart:math';

import 'package:uuid/uuid.dart';

import 'tarot_deck.dart';

const tarotSlots = ['present', 'key', 'next'];

class DrawnCard {
  const DrawnCard(this.card, this.slot, this.reversed);
  final TarotCard card;
  final String slot;
  final bool reversed;
  Map<String, dynamic> toJson() => {
    'cardId': card.id,
    'slot': slot,
    'reversed': reversed,
  };
  factory DrawnCard.fromJson(Map<String, dynamic> v) =>
      DrawnCard(cardsById[v['cardId']]!, v['slot'], v['reversed']);
}

class JournalCitation {
  JournalCitation.fromJson(Map<String, dynamic> v)
    : journalId = v['journalId'],
      localDateKey = v['localDateKey'],
      excerpt = v['excerpt'];
  final String journalId, localDateKey, excerpt;
  Map<String, dynamic> toJson() => {
    'journalId': journalId,
    'localDateKey': localDateKey,
    'excerpt': excerpt,
  };
}

class DeepReading {
  DeepReading.fromJson(Map<String, dynamic> v)
    : summary = v['summary'],
      monthPerspective = v['monthPerspective'],
      optionalAction = v['optionalAction'],
      noMemoryNote = v['noMemoryNote'],
      citations = (v['citations'] as List)
          .cast<Map<String, dynamic>>()
          .map(JournalCitation.fromJson)
          .toList();
  final String summary, monthPerspective, optionalAction;
  final String? noMemoryNote;
  final List<JournalCitation> citations;
  Map<String, dynamic> toJson() => {
    'summary': summary,
    'monthPerspective': monthPerspective,
    'optionalAction': optionalAction,
    'noMemoryNote': noMemoryNote,
    'citations': citations.map((c) => c.toJson()).toList(),
  };
}

class TarotReading {
  TarotReading(
    this.id,
    this.created,
    this.question,
    this.cards, {
    this.deep,
    this.crisis = false,
  });
  final String id, question;
  final DateTime created;
  final List<DrawnCard> cards;
  final DeepReading? deep;
  final bool crisis;
  String get spread => cards.length == 1 ? 'single' : 'three';
  factory TarotReading.draw(bool three, String question) {
    final random = Random.secure();
    final deck = tarotDeck.toList()..shuffle(random);
    return TarotReading(
      const Uuid().v4(),
      DateTime.now().toUtc(),
      question,
      List.generate(
        three ? 3 : 1,
        (i) => DrawnCard(deck[i], tarotSlots[i], random.nextBool()),
      ),
    );
  }
  factory TarotReading.fromJson(Map<String, dynamic> v) => TarotReading(
    v['id'],
    DateTime.parse(v['created_at']),
    v['question'],
    (v['cards'] as List)
        .cast<Map<String, dynamic>>()
        .map(DrawnCard.fromJson)
        .toList(),
    deep: v['deep_reading'] == null
        ? null
        : DeepReading.fromJson(v['deep_reading']),
    crisis: v['crisis_triggered'] ?? false,
  );
  Map<String, dynamic> draft() => {
    'id': id,
    'created_at': created.toIso8601String(),
    'spread_type': spread,
    'question': question,
    'cards': cards.map((c) => c.toJson()).toList(),
  };
  Map<String, dynamic> toJson() => {
    ...draft(),
    'deep_reading': deep?.toJson(),
    'crisis_triggered': crisis,
  };
}

class TomorrowAction {
  TomorrowAction(
    this.id,
    this.sourceId,
    this.text,
    this.done,
    this.created, {
    String? sourceType,
  }) : sourceType = sourceType ?? (sourceId == null ? 'manual' : 'tarot');
  final String id, text, sourceType;
  final String? sourceId;
  final bool done;
  final DateTime created;
  Map<String, dynamic> toJson() => {
    'id': id,
    'source_type': sourceType,
    'source_id': sourceId,
    'text': text,
    'done': done,
    'created_at': created.toIso8601String(),
  };
  factory TomorrowAction.fromJson(Map<String, dynamic> v) => TomorrowAction(
    v['id'],
    v['source_id'],
    v['text'],
    v['done'],
    DateTime.parse(v['created_at']),
    sourceType: v['source_type'],
  );
}

class ReadingEntitlements {
  ReadingEntitlements.fromJson(Map<String, dynamic> v)
    : free = v['free_deep_readings_remaining'],
      credits = v['paid_credits'],
      expires = v['subscription_expires_at'] == null
          ? null
          : DateTime.parse(v['subscription_expires_at']);
  final int free, credits;
  final DateTime? expires;
  bool get subscribed => expires?.isAfter(DateTime.now()) ?? false;
  bool get available => free > 0 || credits > 0 || subscribed;
}
