import '../models/due.dart';
import '../models/reminder.dart';

class ReminderEngine {
  static const stages = [
    ReminderStage.weekBefore,
    ReminderStage.dayBefore,
    ReminderStage.hourBefore,
    ReminderStage.dayZero,
  ];

  static List<DueReminder> generate({
    required int dueId,
    required DateTime dueDate,
    required DateTime now,
  }) {
    final offsets = <ReminderStage, Duration>{
      ReminderStage.weekBefore: const Duration(days: -7),
      ReminderStage.dayBefore: const Duration(days: -1),
      ReminderStage.hourBefore: const Duration(hours: -1),
      ReminderStage.dayZero: Duration.zero,
    };
    return stages
        .map(
          (stage) => DueReminder(
            dueId: dueId,
            stage: stage,
            scheduledAt: dueDate.add(offsets[stage]!),
          ),
        )
        .where((reminder) => reminder.scheduledAt.isAfter(now))
        .toList();
  }

  static Due withStatus(Due due, DueStatus status, DateTime? paidAt) {
    return due.copyWith(
      status: status,
      paidAmount: status == DueStatus.paid ? due.amount : due.paidAmount,
      paidAt: paidAt,
    );
  }

  static ({Due due, List<DueReminder> reminders}) markPaid(
    Due due,
    List<DueReminder> reminders,
    DateTime now,
  ) {
    final paidDue = due.copyWith(
      status: DueStatus.paid,
      paidAmount: due.amount,
      paidAt: now,
    );
    final cancelled = reminders
        .map(
          (reminder) => DueReminder(
            id: reminder.id,
            dueId: reminder.dueId,
            stage: reminder.stage,
            scheduledAt: reminder.scheduledAt,
            isSent: reminder.isSent,
            isCancelled: true,
          ),
        )
        .toList();
    return (due: paidDue, reminders: cancelled);
  }

  static ({Due due, List<DueReminder> reminders}) undoPaid(
    Due previousDue,
    List<DueReminder> previousReminders,
  ) {
    final restored = previousReminders
        .map(
          (reminder) => DueReminder(
            id: reminder.id,
            dueId: reminder.dueId,
            stage: reminder.stage,
            scheduledAt: reminder.scheduledAt,
            isSent: reminder.isSent,
            isCancelled: false,
          ),
        )
        .toList();
    return (due: previousDue, reminders: restored);
  }
}
