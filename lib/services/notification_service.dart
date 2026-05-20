/// Notification service stub.
/// Replace with flutter_local_notifications implementation when ready.
class NotificationService {
  static final NotificationService _instance = NotificationService._();
  factory NotificationService() => _instance;
  NotificationService._();

  bool _initialised = false;

  Future<void> init() async {
    if (_initialised) return;
    // TODO: initialise flutter_local_notifications
    _initialised = true;
  }

  /// Schedule a daily reminder at [hour]:[minute].
  Future<void> scheduleDailyReminder({
    required int hour,
    required int minute,
    required String title,
    required String body,
  }) async {
    // TODO: implement with flutter_local_notifications
  }

  /// Cancel all scheduled notifications.
  Future<void> cancelAll() async {
    // TODO: implement
  }

  /// Show an immediate notification (e.g. habit completion celebration).
  Future<void> showInstant({
    required String title,
    required String body,
  }) async {
    // TODO: implement
  }
}
