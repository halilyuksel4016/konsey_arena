class Validators {
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Lütfen email adresinizi girin';
    }
    final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
    if (!emailRegex.hasMatch(value)) {
      return 'Geçerli bir email adresi girin';
    }
    return null;
  }

  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Lütfen şifrenizi girin';
    }
    if (value.length < 6) {
      return 'Şifre en az 6 karakter olmalı';
    }
    return null;
  }

  static String? validateUsername(String? value) {
    if (value == null || value.isEmpty) {
      return 'Lütfen kullanıcı adınızı girin';
    }
    if (value.length < 3) {
      return 'Kullanıcı adı en az 3 karakter olmalı';
    }
    if (value.length > 20) {
      return 'Kullanıcı adı en fazla 20 karakter olmalı';
    }
    return null;
  }

  static String? validateTeamName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Lütfen takım adını girin';
    }
    if (value.length < 2) {
      return 'Takım adı en az 2 karakter olmalı';
    }
    return null;
  }

  static String? validateScore(String? value) {
    if (value == null || value.isEmpty) {
      return 'Lütfen skoru girin';
    }
    final score = int.tryParse(value);
    if (score == null) {
      return 'Lütfen geçerli bir sayı girin';
    }
    if (score < 0) {
      return 'Skor negatif olamaz';
    }
    return null;
  }
}
