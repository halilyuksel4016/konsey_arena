// lib/services/notification_service.dart

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  Future<void> initialize() async {
    // Basit başlatma - bildirimler şu an için devre dışı
    print('Bildirim servisi başlatıldı (basit mod)');
  }

  Future<void> showNotification({
    required String title,
    required String body,
    required String payload,
    int id = 0,
  }) async {
    // Basit bildirim - konsola yaz
    print('Bildirim: $title - $body');
  }

  void _onNotificationClicked(dynamic details) {
    // Bildirime tıklanınca yapılacak işlemler
  }

  Future<void> scheduleMatchNotification({
    required String matchId,
    required String homeTeam,
    required String awayTeam,
    required DateTime matchTime,
  }) async {
    // Planlı bildirim - konsola yaz
    print('Planlı bildirim: $homeTeam - $awayTeam maçı $matchTime');
  }

  Future<void> cancelAllScheduledNotifications() async {
    // Tüm bildirimleri iptal et
    print('Tüm planlı bildirimler iptal edildi');
  }

  Future<void> createNotificationChannel() async {
    // Bildirim kanalı oluştur
    print('Bildirim kanalı oluşturuldu');
  }
}
