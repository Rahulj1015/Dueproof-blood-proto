enum ReminderStage {
  weekBefore,
  dayBefore,
  hourBefore,
  dayZero,
}

class DueReminder {
  DueReminder({
    this.id,
    required this.dueId,
    required this.stage,
    required this.scheduledAt,
    this.isSent = false,
    this.isCancelled = false,
  });

  final int? id;
  final int dueId;
  final ReminderStage stage;
  final DateTime scheduledAt;
  final bool isSent;
  final bool isCancelled;

  String get stageName {
    switch (stage) {
      case ReminderStage.weekBefore:
        return 'WEEK_BEFORE';
      case ReminderStage.dayBefore:
        return 'DAY_BEFORE';
      case ReminderStage.hourBefore:
        return 'HOUR_BEFORE';
      case ReminderStage.dayZero:
        return 'DAY_ZERO';
    }
  }

  Map<String, Object?> toMap() => {
    'id': id,
    'due_id': dueId,
    'stage': stageName,
    'scheduled_at': scheduledAt.toUtc().toIso8601String(),
    'is_sent': isSent ? 1 : 0,
    'is_cancelled': isCancelled ? 1 : 0,
  };

  static ReminderStage stageFromName(String name) {
    switch (name) {
      case 'WEEK_BEFORE':
        return ReminderStage.weekBefore;
      case 'DAY_BEFORE':
        return ReminderStage.dayBefore;
      case 'HOUR_BEFORE':
        return ReminderStage.hourBefore;
      default:
        return ReminderStage.dayZero;
    }
  }

  factory DueReminder.fromMap(Map<String, Object?> map) => DueReminder(
    id: map['id'] as int?,
    dueId: map['due_id'] as int,
    stage: stageFromName(map['stage'] as String),
    scheduledAt: DateTime.parse(map['scheduled_at'] as String),
    isSent: (map['is_sent'] as int) == 1,
    isCancelled: (map['is_cancelled'] as int) == 1,
  );
}
