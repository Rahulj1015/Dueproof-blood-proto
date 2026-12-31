import 'package:flutter_test/flutter_test.dart';
import 'package:dueproof_app/models/due.dart';
import 'package:dueproof_app/models/reminder.dart';
import 'package:dueproof_app/services/reminder_engine.dart';

void main() {
  test('adding a due generates the exact four future reminder stages', () {
    final now = DateTime.utc(2026, 12, 20, 8);
    final dueDate = DateTime.utc(2026, 12, 28, 12);
    final reminders = ReminderEngine.generate(
      dueId: 12,
      dueDate: dueDate,
      now: now,
    );

    expect(reminders.length, 4);
    expect(
      reminders.map((reminder) => reminder.stage).toList(),
      [
        ReminderStage.weekBefore,
        ReminderStage.dayBefore,
        ReminderStage.hourBefore,
        ReminderStage.dayZero,
      ],
    );
  });

  test('markPaid cancels all pending reminders and sets full payment', () {
    final now = DateTime.utc(2026, 12, 21, 9);
    final due = Due(
      id: 12,
      partyName: 'Ganesh Provision Store',
      phone: '9876543210',
      amount: 1200,
      paidAmount: 0,
      dueDate: DateTime.utc(2026, 12, 28, 12),
      status: DueStatus.due,
      createdAt: now,
    );
    final reminders = ReminderEngine.generate(
      dueId: 12,
      dueDate: due.dueDate,
      now: now,
    );

    final result = ReminderEngine.markPaid(due, reminders, now);

    expect(result.due.status, DueStatus.paid);
    expect(result.due.paidAmount, 1200);
    expect(result.reminders.every((reminder) => reminder.isCancelled), true);
  });

  test('undo restores the due and active reminders cleanly', () {
    final now = DateTime.utc(2026, 12, 21, 9);
    final due = Due(
      id: 12,
      partyName: 'Ganesh Provision Store',
      phone: '9876543210',
      amount: 1200,
      dueDate: DateTime.utc(2026, 12, 28, 12),
      status: DueStatus.due,
      createdAt: now,
    );
    final reminders = ReminderEngine.generate(
      dueId: 12,
      dueDate: due.dueDate,
      now: now,
    );
    final paid = ReminderEngine.markPaid(due, reminders, now);
    final restored = ReminderEngine.undoPaid(due, paid.reminders);

    expect(restored.due.status, DueStatus.due);
    expect(restored.reminders.every((reminder) => !reminder.isCancelled), true);
  });

  test('past reminder stages are skipped', () {
    final now = DateTime.utc(2026, 12, 28, 12);
    final reminders = ReminderEngine.generate(
      dueId: 1,
      dueDate: now,
      now: now,
    );

    expect(reminders, isEmpty);
  });
}
