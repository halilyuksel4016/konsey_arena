class AppConstants {
  // Firebase koleksiyon isimleri
  static const String usersCollection = 'users';
  static const String matchesCollection = 'matches';
  static const String predictionsCollection = 'predictions';
  static const String pollsCollection = 'polls';
  static const String weeksCollection = 'weeks';
  static const String seasonsCollection = 'seasons';

  // Storage klasörleri
  static const String profileImagesFolder = 'profile_images';
  static const String teamLogosFolder = 'team_logos';

  // Uygulama ayarları
  static const String appName = 'Konsey Arena';
  static const String appVersion = '1.0.0';
  static const int maxMatchCountPerWeek = 7;
  static const int maxPollCountPerWeek = 1;

  // Puanlama sistemi
  static const int exactScorePoints = 10;
  static const int correctResultPoints = 5;
  static const int correctPollPoints = 3;

  // Bildirim kanalları
  static const String notificationsChannelId = 'konsey_arena_channel';
  static const String notificationsChannelName = 'Konsey Arena Bildirimleri';

  // Hata mesajları
  static const String networkError = 'İnternet bağlantınızı kontrol edin';
  static const String unexpectedError = 'Beklenmeyen bir hata oluştu';
  static const String authError = 'Yetkilendirme hatası';

  // Başarı mesajları
  static const String predictionSuccess = 'Tahmininiz kaydedildi';
  static const String voteSuccess = 'Oyunuz kaydedildi';
  static const String updateSuccess = 'Güncelleme başarılı';

  // Renkler
  static const int primaryColorValue = 0xFF6C63FF;
  static const int secondaryColorValue = 0xFF4A44C6;
  static const int accentColorValue = 0xFFFF6584;
  static const int backgroundColorValue = 0xFFF5F5F5;
  static const int textColorValue = 0xFF333333;

  // Animasyon süreleri
  static const Duration animationDuration = Duration(milliseconds: 300);
  static const Duration pageTransitionDuration = Duration(milliseconds: 500);

  // Diğer sabitler
  static const int maxUsernameLength = 20;
  static const int minPasswordLength = 6;
  static const int maxImageSizeMB = 5;
  static const int cacheDurationHours = 24;
}

class FirestorePaths {
  // Kullanıcı yolları
  static String user(String userId) => 'users/$userId';

  // Maç yolları
  static String match(String matchId) => 'matches/$matchId';
  static String matchesByWeek(String weekId) => 'matches?weekId=$weekId';

  // Tahmin yolları
  static String prediction(String predictionId) => 'predictions/$predictionId';
  static String userPredictions(String userId) => 'predictions?userId=$userId';

  // Anket yolları
  static String poll(String pollId) => 'polls/$pollId';
  static String pollsByWeek(String weekId) => 'polls?weekId=$weekId';

  // Hafta yolları
  static String week(String weekId) => 'weeks/$weekId';
  static String activeWeek(String seasonId) =>
      'weeks?seasonId=$seasonId&isActive=true';

  // Sezon yolları
  static String season(String seasonId) => 'seasons/$seasonId';
  static String activeSeason() => 'seasons?isActive=true';
}

class SharedPrefsKeys {
  static const String isFirstLaunch = 'is_first_launch';
  static const String darkModeEnabled = 'dark_mode_enabled';
  static const String notificationsEnabled = 'notifications_enabled';
  static const String vibrationEnabled = 'vibration_enabled';
  static const String soundEnabled = 'sound_enabled';
  static const String currentSeasonId = 'current_season_id';
  static const String currentWeekId = 'current_week_id';
  static const String lastUpdateCheck = 'last_update_check';
  static const String appLanguage = 'app_language';
}
