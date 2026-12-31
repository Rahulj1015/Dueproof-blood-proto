import 'package:flutter/foundation.dart';

import 'db/app_database.dart';
import 'models/due.dart';
import 'services/reminder_engine.dart';
import 'services/notification_service.dart';

class DueProofState extends ChangeNotifier {
  DueProofState();

  final _db = AppDatabase.instance;
  String language = 'hi';
  String shopName = '';
  String upiId = '';
  String? qrImagePath;
  bool isPro = false;
  List<Due> dues = [];
  bool isLoading = true;
  bool hasChosenLanguage = false;

  Future<void> initialize() async {
    isLoading = true;
    notifyListeners();
    final savedLanguage = await _db.getSetting('language');
    hasChosenLanguage = savedLanguage != null;
    language = savedLanguage ?? 'hi';
    shopName = await _db.getSetting('shop_name') ?? '';
    upiId = await _db.getSetting('upi_id') ?? '';
    qrImagePath = await _db.getSetting('upi_qr_image_path');
    isPro = (await _db.getSetting('pro_status')) == 'active';
    await refresh();
  }

  Future<void> refresh() async {
    dues = await _db.getDues();
    isLoading = false;
    notifyListeners();
  }

  Future<void> setLanguage(String value) async {
    language = value;
    hasChosenLanguage = true;
    await _db.setSetting('language', value);
    notifyListeners();
  }

  Future<void> saveOwner({
    required String shopName,
    required String upiId,
    String? qrImagePath,
  }) async {
    this.shopName = shopName;
    this.upiId = upiId;
    if (qrImagePath != null) this.qrImagePath = qrImagePath;
    await _db.setSetting('shop_name', shopName);
    await _db.setSetting('upi_id', upiId);
    if (qrImagePath != null) {
      await _db.setSetting('upi_qr_image_path', qrImagePath);
    }
    notifyListeners();
  }

  Future<bool> canAddDue() async {
    if (isPro) return true;
    return await _db.activeDueCount() < 5;
  }

  Future<int> addDue(Due due) async {
    final id = await _db.addDue(
      due,
      ReminderEngine.generate(
        dueId: 0,
        dueDate: due.dueDate,
        now: DateTime.now(),
      ),
    );
    final reminders = await _db.getReminders(id);
    for (final reminder in reminders) {
      await NotificationService.instance.schedule(
        reminder,
        due.partyName,
        language,
      );
    }
    await refresh();
    return id;
  }

  Future<Due?> markPaid(int dueId) async {
    final previous = await _db.getDue(dueId);
    if (previous == null) return null;
    await _db.markPaid(dueId);
    await refresh();
    return previous;
  }

  Future<void> undoPaid(int dueId, Due previousDue) async {
    await _db.undoPaid(dueId, previousDue);
    await refresh();
  }

  Future<void> partialPayment(int dueId, double amount) async {
    await _db.recordPartialPayment(dueId, amount);
    await refresh();
  }

  Future<void> setPro(bool value) async {
    isPro = value;
    await _db.setSetting('pro_status', value ? 'active' : 'inactive');
    notifyListeners();
  }
}
