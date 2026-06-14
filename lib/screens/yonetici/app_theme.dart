import 'package:flutter/material.dart';

class AppColors {
  static const Color navyDeep     = Color(0xFF0D1B2A);
  static const Color navyMid      = Color(0xFF1B3A5C);
  static const Color navyLight    = Color(0xFF2D5F8A);
  static const Color steelAccent  = Color(0xFF4A90D9);
  static const Color alertRed     = Color(0xFFE74C3C);
  static const Color warningAmber = Color(0xFFF39C12);
  static const Color safeGreen    = Color(0xFF27AE60);
  static const Color infoBlue     = Color(0xFF2980B9);
  static const Color coldChain    = Color(0xFF0097A7);
  static const Color medical      = Color(0xFFE53935);
  static const Color shelter      = Color(0xFFFF6F00);
  static const Color clothing     = Color(0xFF7B1FA2);
  static const Color general      = Color(0xFF1565C0);
  static const Color bgPrimary    = Color(0xFFF0F4F8);
  static const Color bgCard       = Color(0xFFFFFFFF);
  static const Color bgCardAlt    = Color(0xFFF8FAFC);
  static const Color textPrimary  = Color(0xFF0D1B2A);
  static const Color textSecondary= Color(0xFF5A7184);
  static const Color textMuted    = Color(0xFF94A8B8);
  static const Color textOnDark   = Color(0xFFFFFFFF);
}

class AppTextStyles {
  static const TextStyle appTitle = TextStyle(
    fontSize: 17, fontWeight: FontWeight.w800,
    color: AppColors.textOnDark, letterSpacing: 0.5,
  );
  static const TextStyle appSubtitle = TextStyle(
    fontSize: 11, fontWeight: FontWeight.w500,
    color: Color(0xFF9DB8D0), letterSpacing: 1.2,
  );
  static const TextStyle sectionHeader = TextStyle(
    fontSize: 13, fontWeight: FontWeight.w700,
    color: AppColors.textSecondary, letterSpacing: 1.0,
  );
  static const TextStyle cardTitle = TextStyle(
    fontSize: 14, fontWeight: FontWeight.w700,
    color: AppColors.textPrimary, letterSpacing: 0.2,
  );
  static const TextStyle cardSubtitle = TextStyle(
    fontSize: 12, fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
  );
  static const TextStyle dataLarge = TextStyle(
    fontSize: 22, fontWeight: FontWeight.w800,
    color: AppColors.safeGreen, letterSpacing: -0.5,
  );
  static const TextStyle dataSmall = TextStyle(
    fontSize: 11, fontWeight: FontWeight.w500,
    color: AppColors.textMuted,
  );
  static const TextStyle badge = TextStyle(
    fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.8,
  );
  static const TextStyle tabLabel = TextStyle(
    fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 0.3,
  );
}

final List<Map<String, dynamic>> ornekDepolar = [
  {'il': 'HATAY',         'ilce': 'İSKENDERUN',    'depoAdi': 'AFAD Lojistik Merkezi',              'depoTipi': 'Genel/Kuru Gıda',         'kapasite': 8000,  'lat': 36.5856, 'lng': 36.1654},
  {'il': 'HATAY',         'ilce': 'ANTAKYA',        'depoAdi': 'Kızılay Soğuk Zincir Deposu',        'depoTipi': 'Soğuk Hava Deposu',       'kapasite': 5000,  'lat': 36.2025, 'lng': 36.1600},
  {'il': 'HATAY',         'ilce': 'DEFNE',          'depoAdi': 'Çadır ve Barınma Deposu',            'depoTipi': 'Çadır/Barınma Deposu',   'kapasite': 8000,  'lat': 36.2300, 'lng': 36.1500},
  {'il': 'HATAY',         'ilce': 'SAMANDAĞ',       'depoAdi': 'Tıbbi Malzeme Deposu',               'depoTipi': 'Tıbbi Malzeme Deposu',   'kapasite': 3000,  'lat': 36.0900, 'lng': 35.9800},
  {'il': 'HATAY',         'ilce': 'KIRIKHAN',       'depoAdi': 'Giysi ve Eşya Dağıtım Merkezi',     'depoTipi': 'Giysi & Eşya',            'kapasite': 4000,  'lat': 36.4900, 'lng': 36.3500},
  {'il': 'KAHRAMANMARAŞ', 'ilce': 'ONİKİŞUBAT',    'depoAdi': 'AFAD Afet Lojistik Deposu',          'depoTipi': 'Genel/Kuru Gıda',         'kapasite': 7000,  'lat': 37.5753, 'lng': 36.9228},
  {'il': 'KAHRAMANMARAŞ', 'ilce': 'DULKADİROĞLU',  'depoAdi': 'Kızılay Soğuk Hava Deposu',         'depoTipi': 'Soğuk Hava Deposu',       'kapasite': 4000,  'lat': 37.5950, 'lng': 36.9500},
  {'il': 'KAHRAMANMARAŞ', 'ilce': 'ELBİSTAN',      'depoAdi': 'Barınma Malzeme Deposu',             'depoTipi': 'Çadır/Barınma Deposu',   'kapasite': 6000,  'lat': 38.2000, 'lng': 37.2000},
  {'il': 'KAHRAMANMARAŞ', 'ilce': 'AFŞİN',         'depoAdi': 'Tıbbi Malzeme ve İlaç Deposu',       'depoTipi': 'Tıbbi Malzeme Deposu',   'kapasite': 2500,  'lat': 38.2500, 'lng': 36.9100},
  {'il': 'ADIYAMAN',      'ilce': 'MERKEZ',         'depoAdi': 'AFAD İl Lojistik Deposu',            'depoTipi': 'Genel/Kuru Gıda',         'kapasite': 5000,  'lat': 37.7648, 'lng': 38.2786},
  {'il': 'GAZİANTEP',     'ilce': 'ŞAHİNBEY',      'depoAdi': 'Güneydoğu Lojistik Merkezi',         'depoTipi': 'Genel/Kuru Gıda',         'kapasite': 8000,  'lat': 37.0662, 'lng': 37.3833},
  {'il': 'İSTANBUL',      'ilce': 'KARTAL',         'depoAdi': 'Marmara Afet Deposu',                'depoTipi': 'Genel/Kuru Gıda',         'kapasite': 10000, 'lat': 40.8900, 'lng': 29.1900},
  {'il': 'İSTANBUL',      'ilce': 'BAKIRKÖY',       'depoAdi': 'İstanbul Soğuk Hava Deposu',         'depoTipi': 'Soğuk Hava Deposu',       'kapasite': 5000,  'lat': 40.9800, 'lng': 28.8700},
  {'il': 'İSTANBUL',      'ilce': 'PENDİK',         'depoAdi': 'Anadolu Yakası Barınma Deposu',      'depoTipi': 'Çadır/Barınma Deposu',   'kapasite': 8000,  'lat': 40.8700, 'lng': 29.2300},
  {'il': 'ANKARA',        'ilce': 'YENİMAHALLE',    'depoAdi': 'AFAD Merkez Koordinasyon',           'depoTipi': 'Genel/Kuru Gıda',         'kapasite': 9000,  'lat': 39.9700, 'lng': 32.8000},
  {'il': 'ANKARA',        'ilce': 'ETİMESGUT',      'depoAdi': 'Ankara Soğuk Hava Deposu',           'depoTipi': 'Soğuk Hava Deposu',       'kapasite': 5000,  'lat': 39.9500, 'lng': 32.6800},
  {'il': 'ANKARA',        'ilce': 'SİNCAN',         'depoAdi': 'Barınma Malzeme Deposu',             'depoTipi': 'Çadır/Barınma Deposu',   'kapasite': 10000, 'lat': 39.9700, 'lng': 32.5800},
  {'il': 'İZMİR',         'ilce': 'KONAK',          'depoAdi': 'Ege Bölge AFAD Deposu',              'depoTipi': 'Genel/Kuru Gıda',         'kapasite': 7000,  'lat': 38.4192, 'lng': 27.1287},
  {'il': 'BURSA',         'ilce': 'OSMANGAZİ',      'depoAdi': 'Marmara Bölge Deposu',               'depoTipi': 'Genel/Kuru Gıda',         'kapasite': 6000,  'lat': 40.1826, 'lng': 29.0665},
  {'il': 'MERSİN',        'ilce': 'YENİŞEHİR',      'depoAdi': 'Akdeniz AFAD Deposu',                'depoTipi': 'Genel/Kuru Gıda',         'kapasite': 6000,  'lat': 36.8000, 'lng': 34.6400},
  {'il': 'MALATYA',       'ilce': 'BATTALGAZI',     'depoAdi': 'Doğu Anadolu AFAD Deposu',           'depoTipi': 'Genel/Kuru Gıda',         'kapasite': 6000,  'lat': 38.3600, 'lng': 38.3100},
  {'il': 'ŞANLIURFA',     'ilce': 'EYYÜBİYE',      'depoAdi': 'AFAD Güneydoğu Deposu',              'depoTipi': 'Genel/Kuru Gıda',         'kapasite': 6000,  'lat': 37.1591, 'lng': 38.7969},
  {'il': 'DİYARBAKIR',    'ilce': 'BAĞLAR',         'depoAdi': 'AFAD Doğu Deposu',                   'depoTipi': 'Genel/Kuru Gıda',         'kapasite': 6000,  'lat': 37.9144, 'lng': 40.2306},
  {'il': 'ADANA',         'ilce': 'SEYHAN',         'depoAdi': 'Çukurova AFAD Deposu',               'depoTipi': 'Genel/Kuru Gıda',         'kapasite': 7000,  'lat': 37.0000, 'lng': 35.3213},
  {'il': 'KONYA',         'ilce': 'SELÇUKLU',       'depoAdi': 'İç Anadolu Lojistik Deposu',         'depoTipi': 'Genel/Kuru Gıda',         'kapasite': 7000,  'lat': 37.8746, 'lng': 32.4932},
  {'il': 'KAYSERİ',       'ilce': 'MELİKGAZİ',     'depoAdi': 'İç Anadolu AFAD Deposu',             'depoTipi': 'Genel/Kuru Gıda',         'kapasite': 6000,  'lat': 38.7205, 'lng': 35.4826},
  {'il': 'VAN',           'ilce': 'İPEKYOLU',      'depoAdi': 'Doğu Anadolu AFAD Deposu',            'depoTipi': 'Genel/Kuru Gıda',         'kapasite': 5000,  'lat': 38.5010, 'lng': 43.4000},
  {'il': 'TRABZON',       'ilce': 'ORTAHİSAR',     'depoAdi': 'Karadeniz AFAD Deposu',               'depoTipi': 'Genel/Kuru Gıda',         'kapasite': 5000,  'lat': 41.0015, 'lng': 39.7178},
  {'il': 'SAMSUN',        'ilce': 'İLKADIM',       'depoAdi': 'Karadeniz Lojistik Merkezi',           'depoTipi': 'Genel/Kuru Gıda',         'kapasite': 6000,  'lat': 41.2867, 'lng': 36.3300},
  {'il': 'ERZURUM',       'ilce': 'PALANDÖKENi',   'depoAdi': 'Doğu Anadolu AFAD Deposu',            'depoTipi': 'Genel/Kuru Gıda',         'kapasite': 5000,  'lat': 39.9000, 'lng': 41.2700},
];
