import '../../domain/models.dart';

class GymBroMessage {
  const GymBroMessage(this.id, this.category, this.personality, this.text);
  final String id;
  final String category;
  final BroPersonality personality;
  final String text;
}

class GymBroMessageService {
  const GymBroMessageService();

  static const _messages = [
    GymBroMessage(
      'chest-chill',
      'chest',
      BroPersonality.chill,
      'Strong presses. You have this.',
    ),
    GymBroMessage(
      'chest-funny',
      'chest',
      BroPersonality.funny,
      'Chest day. Let’s give the bench something to remember.',
    ),
    GymBroMessage(
      'chest-savage',
      'chest',
      BroPersonality.savage,
      'Press with purpose. Your T-shirts are counting on you.',
    ),
    GymBroMessage(
      'back-chill',
      'back',
      BroPersonality.chill,
      'Steady pulls. Build strength one rep at a time.',
    ),
    GymBroMessage(
      'back-funny',
      'back',
      BroPersonality.funny,
      'Back day. Build something worthy of carrying your responsibilities.',
    ),
    GymBroMessage(
      'back-savage',
      'back',
      BroPersonality.savage,
      'Pull strong. Your posture has been waiting for this meeting.',
    ),
    GymBroMessage(
      'complete-chill',
      'complete',
      BroPersonality.chill,
      'Nice work. Another session completed.',
    ),
    GymBroMessage(
      'complete-funny',
      'complete',
      BroPersonality.funny,
      'Workout complete. Your couch will be hearing about this.',
    ),
    GymBroMessage(
      'complete-savage',
      'complete',
      BroPersonality.savage,
      'Workout complete. Civilization has been restored.',
    ),
    GymBroMessage(
      'pr-chill',
      'pr',
      BroPersonality.chill,
      'New personal record. Brilliant work.',
    ),
    GymBroMessage(
      'pr-funny',
      'pr',
      BroPersonality.funny,
      'New PR. Apparently last week’s you was not strong enough.',
    ),
    GymBroMessage(
      'pr-savage',
      'pr',
      BroPersonality.savage,
      'New PR. Gravity has requested a meeting.',
    ),
  ];

  GymBroMessage choose({
    required String category,
    required BroPersonality personality,
    required List<String> recentlyDisplayed,
  }) {
    final matches = _messages
        .where((m) => m.category == category && m.personality == personality)
        .toList();
    final fresh = matches
        .where((m) => !recentlyDisplayed.contains(m.id))
        .toList();
    final selected = (fresh.isNotEmpty ? fresh : matches).first;
    return selected;
  }
}
