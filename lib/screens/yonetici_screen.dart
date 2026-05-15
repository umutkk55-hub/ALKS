import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geocoding/geocoding.dart';

// ════════════════════════════════════════════════════════════════
// ÖRNEK DEPOLAR VERİSİ
// ════════════════════════════════════════════════════════════════

final List<Map<String, dynamic>> ornekDepolar = [
  // ── HATAY ──────────────────────────────────────────────────────
  {'il': 'HATAY', 'ilce': 'İSKENDERUN', 'depoAdi': 'AFAD Lojistik Merkezi', 'depoTipi': 'Genel/Kuru Gıda', 'kapasite': 8000, 'lat': 36.5856, 'lng': 36.1654},
  {'il': 'HATAY', 'ilce': 'ANTAKYA', 'depoAdi': 'Kızılay Soğuk Zincir Deposu', 'depoTipi': 'Soğuk Hava Deposu', 'kapasite': 5000, 'lat': 36.2025, 'lng': 36.1600},
  {'il': 'HATAY', 'ilce': 'DEFNE', 'depoAdi': 'Çadır ve Barınma Deposu', 'depoTipi': 'Çadır/Barınma Deposu', 'kapasite': 8000, 'lat': 36.2300, 'lng': 36.1500},
  {'il': 'HATAY', 'ilce': 'SAMANDAĞ', 'depoAdi': 'Tıbbi Malzeme Deposu', 'depoTipi': 'Tıbbi Malzeme Deposu', 'kapasite': 3000, 'lat': 36.0900, 'lng': 35.9800},
  {'il': 'HATAY', 'ilce': 'KIRIKHAN', 'depoAdi': 'Giysi ve Eşya Dağıtım Merkezi', 'depoTipi': 'Giysi & Eşya', 'kapasite': 4000, 'lat': 36.4900, 'lng': 36.3500},

  // ── KAHRAMANMARAŞ ──────────────────────────────────────────────
  {'il': 'KAHRAMANMARAŞ', 'ilce': 'ONİKİŞUBAT', 'depoAdi': 'AFAD Afet Lojistik Deposu', 'depoTipi': 'Genel/Kuru Gıda', 'kapasite': 7000, 'lat': 37.5753, 'lng': 36.9228},
  {'il': 'KAHRAMANMARAŞ', 'ilce': 'DULKADİROĞLU', 'depoAdi': 'Kızılay Soğuk Hava Deposu', 'depoTipi': 'Soğuk Hava Deposu', 'kapasite': 4000, 'lat': 37.5950, 'lng': 36.9500},
  {'il': 'KAHRAMANMARAŞ', 'ilce': 'ELBİSTAN', 'depoAdi': 'Barınma Malzeme Deposu', 'depoTipi': 'Çadır/Barınma Deposu', 'kapasite': 6000, 'lat': 38.2000, 'lng': 37.2000},
  {'il': 'KAHRAMANMARAŞ', 'ilce': 'AFŞİN', 'depoAdi': 'Tıbbi Malzeme ve İlaç Deposu', 'depoTipi': 'Tıbbi Malzeme Deposu', 'kapasite': 2500, 'lat': 38.2500, 'lng': 36.9100},
  {'il': 'KAHRAMANMARAŞ', 'ilce': 'TÜRKOĞLU', 'depoAdi': 'Giysi Dağıtım Merkezi', 'depoTipi': 'Giysi & Eşya', 'kapasite': 3500, 'lat': 37.3800, 'lng': 36.8500},

  // ── ADIYAMAN ──────────────────────────────────────────────────
  {'il': 'ADIYAMAN', 'ilce': 'MERKEZ', 'depoAdi': 'AFAD İl Lojistik Deposu', 'depoTipi': 'Genel/Kuru Gıda', 'kapasite': 5000, 'lat': 37.7648, 'lng': 38.2786},
  {'il': 'ADIYAMAN', 'ilce': 'KAHTA', 'depoAdi': 'Soğuk Hava Deposu', 'depoTipi': 'Soğuk Hava Deposu', 'kapasite': 2500, 'lat': 37.7900, 'lng': 38.6200},
  {'il': 'ADIYAMAN', 'ilce': 'BESNİ', 'depoAdi': 'Çadır Depolama Merkezi', 'depoTipi': 'Çadır/Barınma Deposu', 'kapasite': 4000, 'lat': 37.6900, 'lng': 37.8500},
  {'il': 'ADIYAMAN', 'ilce': 'GÖLBAŞI', 'depoAdi': 'Tıbbi Malzeme Deposu', 'depoTipi': 'Tıbbi Malzeme Deposu', 'kapasite': 2000, 'lat': 37.7800, 'lng': 37.6400},

  // ── GAZİANTEP ──────────────────────────────────────────────────
  {'il': 'GAZİANTEP', 'ilce': 'ŞAHİNBEY', 'depoAdi': 'Güneydoğu Lojistik Merkezi', 'depoTipi': 'Genel/Kuru Gıda', 'kapasite': 8000, 'lat': 37.0662, 'lng': 37.3833},
  {'il': 'GAZİANTEP', 'ilce': 'ŞEHİTKAMİL', 'depoAdi': 'Soğuk Zincir Deposu', 'depoTipi': 'Soğuk Hava Deposu', 'kapasite': 4000, 'lat': 37.0800, 'lng': 37.3600},
  {'il': 'GAZİANTEP', 'ilce': 'NİZİP', 'depoAdi': 'Barınma Malzeme Deposu', 'depoTipi': 'Çadır/Barınma Deposu', 'kapasite': 5000, 'lat': 37.0100, 'lng': 37.7800},
  {'il': 'GAZİANTEP', 'ilce': 'İSLAHİYE', 'depoAdi': 'Tıbbi Malzeme Deposu', 'depoTipi': 'Tıbbi Malzeme Deposu', 'kapasite': 2500, 'lat': 37.0200, 'lng': 36.6300},
  {'il': 'GAZİANTEP', 'ilce': 'KARKAMIŞ', 'depoAdi': 'Giysi ve Eşya Merkezi', 'depoTipi': 'Giysi & Eşya', 'kapasite': 3000, 'lat': 36.8300, 'lng': 38.0100},

  // ── İSTANBUL ──────────────────────────────────────────────────
  {'il': 'İSTANBUL', 'ilce': 'KARTAL', 'depoAdi': 'Marmara Afet Deposu', 'depoTipi': 'Genel/Kuru Gıda', 'kapasite': 10000, 'lat': 40.8900, 'lng': 29.1900},
  {'il': 'İSTANBUL', 'ilce': 'BAKIRKÖY', 'depoAdi': 'İstanbul Soğuk Hava Deposu', 'depoTipi': 'Soğuk Hava Deposu', 'kapasite': 5000, 'lat': 40.9800, 'lng': 28.8700},
  {'il': 'İSTANBUL', 'ilce': 'PENDİK', 'depoAdi': 'Anadolu Yakası Barınma Deposu', 'depoTipi': 'Çadır/Barınma Deposu', 'kapasite': 8000, 'lat': 40.8700, 'lng': 29.2300},
  {'il': 'İSTANBUL', 'ilce': 'KÜÇÜKÇEKMECE', 'depoAdi': 'İlaç ve Tıbbi Malzeme Deposu', 'depoTipi': 'Tıbbi Malzeme Deposu', 'kapasite': 4000, 'lat': 41.0000, 'lng': 28.7800},
  {'il': 'İSTANBUL', 'ilce': 'MALTEPE', 'depoAdi': 'Kızılay Giysi Merkezi', 'depoTipi': 'Giysi & Eşya', 'kapasite': 5000, 'lat': 40.9300, 'lng': 29.1300},

  // ── ANKARA ──────────────────────────────────────────────────
  {'il': 'ANKARA', 'ilce': 'YENİMAHALLE', 'depoAdi': 'AFAD Merkez Koordinasyon', 'depoTipi': 'Genel/Kuru Gıda', 'kapasite': 9000, 'lat': 39.9700, 'lng': 32.8000},
  {'il': 'ANKARA', 'ilce': 'ETİMESGUT', 'depoAdi': 'Ankara Soğuk Hava Deposu', 'depoTipi': 'Soğuk Hava Deposu', 'kapasite': 5000, 'lat': 39.9500, 'lng': 32.6800},
  {'il': 'ANKARA', 'ilce': 'SİNCAN', 'depoAdi': 'Barınma Malzeme Deposu', 'depoTipi': 'Çadır/Barınma Deposu', 'kapasite': 10000, 'lat': 39.9700, 'lng': 32.5800},
  {'il': 'ANKARA', 'ilce': 'ÇANKAYA', 'depoAdi': 'Tıbbi Malzeme Koordinasyon', 'depoTipi': 'Tıbbi Malzeme Deposu', 'kapasite': 6000, 'lat': 39.9000, 'lng': 32.8600},
  {'il': 'ANKARA', 'ilce': 'MAMAK', 'depoAdi': 'Giysi ve İhtiyaç Deposu', 'depoTipi': 'Giysi & Eşya', 'kapasite': 5000, 'lat': 39.9300, 'lng': 32.9200},

  // ── İZMİR ──────────────────────────────────────────────────
  {'il': 'İZMİR', 'ilce': 'KONAK', 'depoAdi': 'Ege Bölge AFAD Deposu', 'depoTipi': 'Genel/Kuru Gıda', 'kapasite': 7000, 'lat': 38.4192, 'lng': 27.1287},
  {'il': 'İZMİR', 'ilce': 'BORNOVA', 'depoAdi': 'Ege Soğuk Hava Deposu', 'depoTipi': 'Soğuk Hava Deposu', 'kapasite': 4000, 'lat': 38.4600, 'lng': 27.2100},
  {'il': 'İZMİR', 'ilce': 'KARŞIYAKA', 'depoAdi': 'Barınma Malzeme Deposu', 'depoTipi': 'Çadır/Barınma Deposu', 'kapasite': 5000, 'lat': 38.4600, 'lng': 27.1100},
  {'il': 'İZMİR', 'ilce': 'BUCA', 'depoAdi': 'Tıbbi Malzeme Deposu', 'depoTipi': 'Tıbbi Malzeme Deposu', 'kapasite': 3000, 'lat': 38.3800, 'lng': 27.1800},
  {'il': 'İZMİR', 'ilce': 'TORBALІ', 'depoAdi': 'Kızılay Giysi Merkezi', 'depoTipi': 'Giysi & Eşya', 'kapasite': 4000, 'lat': 38.1600, 'lng': 27.3600},

  // ── BURSA ──────────────────────────────────────────────────
  {'il': 'BURSA', 'ilce': 'OSMANGAZİ', 'depoAdi': 'Marmara Bölge Deposu', 'depoTipi': 'Genel/Kuru Gıda', 'kapasite': 6000, 'lat': 40.1826, 'lng': 29.0665},
  {'il': 'BURSA', 'ilce': 'NİLÜFER', 'depoAdi': 'Bursa Soğuk Hava Deposu', 'depoTipi': 'Soğuk Hava Deposu', 'kapasite': 3500, 'lat': 40.2100, 'lng': 28.9600},
  {'il': 'BURSA', 'ilce': 'YILDIRIM', 'depoAdi': 'Barınma Malzeme Deposu', 'depoTipi': 'Çadır/Barınma Deposu', 'kapasite': 5000, 'lat': 40.1900, 'lng': 29.1000},
  {'il': 'BURSA', 'ilce': 'İNEGÖL', 'depoAdi': 'Tıbbi Malzeme Deposu', 'depoTipi': 'Tıbbi Malzeme Deposu', 'kapasite': 2500, 'lat': 40.0800, 'lng': 29.5100},

  // ── MERSİN ──────────────────────────────────────────────────
  {'il': 'MERSİN', 'ilce': 'YENİŞEHİR', 'depoAdi': 'Akdeniz AFAD Deposu', 'depoTipi': 'Genel/Kuru Gıda', 'kapasite': 6000, 'lat': 36.8000, 'lng': 34.6400},
  {'il': 'MERSİN', 'ilce': 'TARSUS', 'depoAdi': 'Akdeniz Soğuk Hava Deposu', 'depoTipi': 'Soğuk Hava Deposu', 'kapasite': 4500, 'lat': 36.9200, 'lng': 34.8900},
  {'il': 'MERSİN', 'ilce': 'TOROSLAR', 'depoAdi': 'Barınma Malzeme Deposu', 'depoTipi': 'Çadır/Barınma Deposu', 'kapasite': 5000, 'lat': 36.8300, 'lng': 34.5800},
  {'il': 'MERSİN', 'ilce': 'ERDEMLİ', 'depoAdi': 'Tıbbi Malzeme Deposu', 'depoTipi': 'Tıbbi Malzeme Deposu', 'kapasite': 2500, 'lat': 36.6100, 'lng': 34.3100},
  {'il': 'MERSİN', 'ilce': 'MUT', 'depoAdi': 'Giysi ve Eşya Merkezi', 'depoTipi': 'Giysi & Eşya', 'kapasite': 3000, 'lat': 36.6500, 'lng': 33.4400},

  // ── MALATYA ──────────────────────────────────────────────────
  {'il': 'MALATYA', 'ilce': 'BATTALGAZI', 'depoAdi': 'Doğu Anadolu AFAD Deposu', 'depoTipi': 'Genel/Kuru Gıda', 'kapasite': 6000, 'lat': 38.3600, 'lng': 38.3100},
  {'il': 'MALATYA', 'ilce': 'YEŞİLYURT', 'depoAdi': 'Malatya Soğuk Hava Deposu', 'depoTipi': 'Soğuk Hava Deposu', 'kapasite': 3500, 'lat': 38.3800, 'lng': 38.3200},
  {'il': 'MALATYA', 'ilce': 'DARENDE', 'depoAdi': 'Barınma Malzeme Deposu', 'depoTipi': 'Çadır/Barınma Deposu', 'kapasite': 4000, 'lat': 38.5500, 'lng': 37.5000},
  {'il': 'MALATYA', 'ilce': 'DOĞANŞEHİR', 'depoAdi': 'Tıbbi Malzeme Deposu', 'depoTipi': 'Tıbbi Malzeme Deposu', 'kapasite': 2000, 'lat': 37.8800, 'lng': 37.8800},
  {'il': 'MALATYA', 'ilce': 'ARGUVAN', 'depoAdi': 'Giysi ve Eşya Merkezi', 'depoTipi': 'Giysi & Eşya', 'kapasite': 2500, 'lat': 38.7500, 'lng': 38.6500},

  // ── ŞANLIURFA ──────────────────────────────────────────────────
  {'il': 'ŞANLIURFA', 'ilce': 'EYYÜBİYE', 'depoAdi': 'AFAD Güneydoğu Deposu', 'depoTipi': 'Genel/Kuru Gıda', 'kapasite': 6000, 'lat': 37.1591, 'lng': 38.7969},
  {'il': 'ŞANLIURFA', 'ilce': 'HALİLİYE', 'depoAdi': 'Soğuk Hava Deposu', 'depoTipi': 'Soğuk Hava Deposu', 'kapasite': 3000, 'lat': 37.1700, 'lng': 38.8100},
  {'il': 'ŞANLIURFA', 'ilce': 'SİVEREK', 'depoAdi': 'Barınma Malzeme Deposu', 'depoTipi': 'Çadır/Barınma Deposu', 'kapasite': 5000, 'lat': 37.7600, 'lng': 39.3200},
  {'il': 'ŞANLIURFA', 'ilce': 'VİRANŞEHİR', 'depoAdi': 'Tıbbi Malzeme Deposu', 'depoTipi': 'Tıbbi Malzeme Deposu', 'kapasite': 2500, 'lat': 37.2400, 'lng': 39.7700},
  {'il': 'ŞANLIURFA', 'ilce': 'BİRECİK', 'depoAdi': 'Giysi ve Eşya Merkezi', 'depoTipi': 'Giysi & Eşya', 'kapasite': 3000, 'lat': 37.0300, 'lng': 37.9900},

  // ── DİYARBAKIR ──────────────────────────────────────────────────
  {'il': 'DİYARBAKIR', 'ilce': 'BAĞLAR', 'depoAdi': 'AFAD Doğu Deposu', 'depoTipi': 'Genel/Kuru Gıda', 'kapasite': 6000, 'lat': 37.9144, 'lng': 40.2306},
  {'il': 'DİYARBAKIR', 'ilce': 'YENİŞEHİR', 'depoAdi': 'Soğuk Hava Deposu', 'depoTipi': 'Soğuk Hava Deposu', 'kapasite': 3000, 'lat': 37.9200, 'lng': 40.2400},
  {'il': 'DİYARBAKIR', 'ilce': 'SUR', 'depoAdi': 'Barınma Malzeme Deposu', 'depoTipi': 'Çadır/Barınma Deposu', 'kapasite': 5000, 'lat': 37.9000, 'lng': 40.2200},
  {'il': 'DİYARBAKIR', 'ilce': 'ERGANİ', 'depoAdi': 'Tıbbi Malzeme Deposu', 'depoTipi': 'Tıbbi Malzeme Deposu', 'kapasite': 2000, 'lat': 38.2700, 'lng': 39.7600},
  {'il': 'DİYARBAKIR', 'ilce': 'BİSMİL', 'depoAdi': 'Giysi ve Eşya Merkezi', 'depoTipi': 'Giysi & Eşya', 'kapasite': 2500, 'lat': 37.8500, 'lng': 40.6600},

  // ── ADANA ──────────────────────────────────────────────────
  {'il': 'ADANA', 'ilce': 'SEYHAN', 'depoAdi': 'Çukurova AFAD Deposu', 'depoTipi': 'Genel/Kuru Gıda', 'kapasite': 7000, 'lat': 37.0000, 'lng': 35.3213},
  {'il': 'ADANA', 'ilce': 'CEYHAN', 'depoAdi': 'Soğuk Hava Deposu', 'depoTipi': 'Soğuk Hava Deposu', 'kapasite': 4000, 'lat': 37.0300, 'lng': 35.8100},
  {'il': 'ADANA', 'ilce': 'KOZAN', 'depoAdi': 'Barınma Malzeme Deposu', 'depoTipi': 'Çadır/Barınma Deposu', 'kapasite': 5000, 'lat': 37.4500, 'lng': 35.8100},
  {'il': 'ADANA', 'ilce': 'ÇUKUROVA', 'depoAdi': 'Tıbbi Malzeme Deposu', 'depoTipi': 'Tıbbi Malzeme Deposu', 'kapasite': 3000, 'lat': 37.0500, 'lng': 35.2800},
  {'il': 'ADANA', 'ilce': 'YÜREĞİR', 'depoAdi': 'Giysi ve Eşya Merkezi', 'depoTipi': 'Giysi & Eşya', 'kapasite': 3500, 'lat': 36.9800, 'lng': 35.3700},

  // ── ERZURUM ──────────────────────────────────────────────────
  {'il': 'ERZURUM', 'ilce': 'PALANDÖKENi', 'depoAdi': 'Doğu Anadolu AFAD Deposu', 'depoTipi': 'Genel/Kuru Gıda', 'kapasite': 5000, 'lat': 39.9000, 'lng': 41.2700},
  {'il': 'ERZURUM', 'ilce': 'AZİZİYE', 'depoAdi': 'Soğuk Hava Deposu', 'depoTipi': 'Soğuk Hava Deposu', 'kapasite': 3000, 'lat': 39.9200, 'lng': 41.2500},
  {'il': 'ERZURUM', 'ilce': 'PASİNLER', 'depoAdi': 'Barınma Malzeme Deposu', 'depoTipi': 'Çadır/Barınma Deposu', 'kapasite': 4000, 'lat': 39.9800, 'lng': 41.6800},
  {'il': 'ERZURUM', 'ilce': 'OLTU', 'depoAdi': 'Tıbbi Malzeme Deposu', 'depoTipi': 'Tıbbi Malzeme Deposu', 'kapasite': 2000, 'lat': 40.5500, 'lng': 41.9900},

  // ── TRABZON ──────────────────────────────────────────────────
  {'il': 'TRABZON', 'ilce': 'ORTAHİSAR', 'depoAdi': 'Karadeniz AFAD Deposu', 'depoTipi': 'Genel/Kuru Gıda', 'kapasite': 5000, 'lat': 41.0015, 'lng': 39.7178},
  {'il': 'TRABZON', 'ilce': 'AKÇAABAT', 'depoAdi': 'Soğuk Hava Deposu', 'depoTipi': 'Soğuk Hava Deposu', 'kapasite': 3000, 'lat': 41.0200, 'lng': 39.5600},
  {'il': 'TRABZON', 'ilce': 'ARSİN', 'depoAdi': 'Barınma Malzeme Deposu', 'depoTipi': 'Çadır/Barınma Deposu', 'kapasite': 4000, 'lat': 40.9700, 'lng': 39.9200},
  {'il': 'TRABZON', 'ilce': 'OF', 'depoAdi': 'Tıbbi Malzeme Deposu', 'depoTipi': 'Tıbbi Malzeme Deposu', 'kapasite': 2000, 'lat': 40.9600, 'lng': 40.2600},

  // ── SAMSUN ──────────────────────────────────────────────────
  {'il': 'SAMSUN', 'ilce': 'İLKADIM', 'depoAdi': 'Karadeniz Lojistik Merkezi', 'depoTipi': 'Genel/Kuru Gıda', 'kapasite': 6000, 'lat': 41.2867, 'lng': 36.3300},
  {'il': 'SAMSUN', 'ilce': 'CANİK', 'depoAdi': 'Soğuk Hava Deposu', 'depoTipi': 'Soğuk Hava Deposu', 'kapasite': 3500, 'lat': 41.2700, 'lng': 36.3600},
  {'il': 'SAMSUN', 'ilce': 'BAFRA', 'depoAdi': 'Barınma Malzeme Deposu', 'depoTipi': 'Çadır/Barınma Deposu', 'kapasite': 4000, 'lat': 41.5700, 'lng': 35.9100},
  {'il': 'SAMSUN', 'ilce': 'ÇARŞAMBA', 'depoAdi': 'Tıbbi Malzeme Deposu', 'depoTipi': 'Tıbbi Malzeme Deposu', 'kapasite': 2500, 'lat': 41.2000, 'lng': 36.7300},

  // ── KAYSERİ ──────────────────────────────────────────────────
  {'il': 'KAYSERİ', 'ilce': 'MELİKGAZİ', 'depoAdi': 'İç Anadolu AFAD Deposu', 'depoTipi': 'Genel/Kuru Gıda', 'kapasite': 6000, 'lat': 38.7205, 'lng': 35.4826},
  {'il': 'KAYSERİ', 'ilce': 'KOCASİNAN', 'depoAdi': 'Soğuk Hava Deposu', 'depoTipi': 'Soğuk Hava Deposu', 'kapasite': 3500, 'lat': 38.7300, 'lng': 35.5000},
  {'il': 'KAYSERİ', 'ilce': 'TALAS', 'depoAdi': 'Barınma Malzeme Deposu', 'depoTipi': 'Çadır/Barınma Deposu', 'kapasite': 5000, 'lat': 38.6900, 'lng': 35.5500},
  {'il': 'KAYSERİ', 'ilce': 'DEVELİ', 'depoAdi': 'Tıbbi Malzeme Deposu', 'depoTipi': 'Tıbbi Malzeme Deposu', 'kapasite': 2000, 'lat': 38.3900, 'lng': 35.4900},
  {'il': 'KAYSERİ', 'ilce': 'YAHYALI', 'depoAdi': 'Giysi ve Eşya Merkezi', 'depoTipi': 'Giysi & Eşya', 'kapasite': 2500, 'lat': 38.1000, 'lng': 35.3600},

  // ── KONYA ──────────────────────────────────────────────────
  {'il': 'KONYA', 'ilce': 'SELÇUKLU', 'depoAdi': 'İç Anadolu Lojistik Deposu', 'depoTipi': 'Genel/Kuru Gıda', 'kapasite': 7000, 'lat': 37.8746, 'lng': 32.4932},
  {'il': 'KONYA', 'ilce': 'MERAM', 'depoAdi': 'Soğuk Hava Deposu', 'depoTipi': 'Soğuk Hava Deposu', 'kapasite': 4000, 'lat': 37.8600, 'lng': 32.4600},
  {'il': 'KONYA', 'ilce': 'KARATAY', 'depoAdi': 'Barınma Malzeme Deposu', 'depoTipi': 'Çadır/Barınma Deposu', 'kapasite': 6000, 'lat': 37.8900, 'lng': 32.5200},
  {'il': 'KONYA', 'ilce': 'EREĞLİ', 'depoAdi': 'Tıbbi Malzeme Deposu', 'depoTipi': 'Tıbbi Malzeme Deposu', 'kapasite': 3000, 'lat': 37.5100, 'lng': 34.0500},
  {'il': 'KONYA', 'ilce': 'AKŞEHİR', 'depoAdi': 'Giysi ve Eşya Merkezi', 'depoTipi': 'Giysi & Eşya', 'kapasite': 3000, 'lat': 38.3600, 'lng': 31.4100},

  // ── VAN ──────────────────────────────────────────────────
  {'il': 'VAN', 'ilce': 'İPEKYOLU', 'depoAdi': 'Doğu Anadolu AFAD Deposu', 'depoTipi': 'Genel/Kuru Gıda', 'kapasite': 5000, 'lat': 38.5010, 'lng': 43.4000},
  {'il': 'VAN', 'ilce': 'TUŞBA', 'depoAdi': 'Soğuk Hava Deposu', 'depoTipi': 'Soğuk Hava Deposu', 'kapasite': 2500, 'lat': 38.5200, 'lng': 43.4200},
  {'il': 'VAN', 'ilce': 'ERCİŞ', 'depoAdi': 'Barınma Malzeme Deposu', 'depoTipi': 'Çadır/Barınma Deposu', 'kapasite': 4000, 'lat': 39.0200, 'lng': 43.3500},
  {'il': 'VAN', 'ilce': 'BAŞKALE', 'depoAdi': 'Tıbbi Malzeme Deposu', 'depoTipi': 'Tıbbi Malzeme Deposu', 'kapasite': 2000, 'lat': 38.0500, 'lng': 44.0200},
];

class YoneticiScreen extends StatefulWidget {
  const YoneticiScreen({super.key});

  @override
  State<YoneticiScreen> createState() => _YoneticiScreenState();
}

class _YoneticiScreenState extends State<YoneticiScreen> {
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          flexibleSpace: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF4a148c), Color(0xFF6a1b9a), Color(0xFF7b1fa2)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          title: const Row(
            children: [
              Icon(Icons.admin_panel_settings, color: Colors.white, size: 22),
              SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Lojistik Ağı Yönetimi",
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                  Text("Yönetici Paneli",
                      style: TextStyle(fontSize: 11, color: Colors.white70)),
                ],
              ),
            ],
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white54,
            indicatorColor: Colors.white,
            indicatorWeight: 3,
            tabs: [
              Tab(icon: Icon(Icons.add_business), text: "Depo Ekle"),
              Tab(icon: Icon(Icons.map), text: "Harita"),
              Tab(icon: Icon(Icons.warehouse), text: "Depolar"),
              Tab(icon: Icon(Icons.notifications_active), text: "Talepler"),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout, color: Colors.white),
              onPressed: () async => await FirebaseAuth.instance.signOut(),
            )
          ],
        ),
        body: const TabBarView(
          children: [
            _DepoEkleTab(),
            _HaritaTab(),
            _DepoListesiTab(),
            _IhtiyacTalepleriTab(),
          ],
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════
// TAB 1: DEPO EKLE
// ════════════════════════════════════════════════════════════════

class _DepoEkleTab extends StatefulWidget {
  const _DepoEkleTab();

  @override
  State<_DepoEkleTab> createState() => _DepoEkleTabState();
}

class _DepoEkleTabState extends State<_DepoEkleTab> {
  final _formKey = GlobalKey<FormState>();
  final _ilController = TextEditingController();
  final _ilceController = TextEditingController();
  final _depoAdiController = TextEditingController();
  final _kapasiteController = TextEditingController();

  String _secilenDepoTipi = 'Genel/Kuru Gıda';
  final List<String> _depoTipleri = [
    'Genel/Kuru Gıda',
    'Giysi & Eşya',
    'Soğuk Hava Deposu',
    'Tıbbi Malzeme Deposu',
    'Çadır/Barınma Deposu',
  ];

  LatLng? _secilenKoordinat;
  bool _ornekYukleniyor = false;
  bool _ornekDepolarGoster = false;

  @override
  void initState() {
    super.initState();
    _ornekDepolarKontrol();
  }

  Future<void> _ornekDepolarKontrol() async {
    final doc = await FirebaseFirestore.instance
        .collection('ayarlar')
        .doc('ornekDepolar')
        .get();
    if (!doc.exists || doc.data()?['yuklendi'] != true) {
      if (mounted) setState(() => _ornekDepolarGoster = true);
    }
  }

  Future<void> _haritadanKonumSec() async {
    final LatLng? secilen = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const HaritaSecimEkrani()),
    );
    if (secilen != null) {
      setState(() => _secilenKoordinat = secilen);
      try {
        List<Placemark> placemarks = await placemarkFromCoordinates(secilen.latitude, secilen.longitude);
        if (placemarks.isNotEmpty) {
          Placemark place = placemarks.first;
          setState(() {
            _ilController.text = place.administrativeArea ?? '';
            _ilceController.text = place.subAdministrativeArea ?? place.locality ?? '';
          });
        }
      } catch (e) {
        debugPrint("Adres çeviri hatası: $e");
      }
    }
  }

  Future<void> _depoEkle() async {
    if (!_formKey.currentState!.validate()) return;
    if (_secilenKoordinat == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lütfen önce haritadan konum seçin!')),
      );
      return;
    }

    final kapasite = int.tryParse(_kapasiteController.text.trim());
    if (kapasite == null || kapasite <= 0) return;

    try {
      await FirebaseFirestore.instance.collection('warehouses').add({
        'il': _ilController.text.trim().toUpperCase(),
        'ilce': _ilceController.text.trim().toUpperCase(),
        'depoAdi': _depoAdiController.text.trim(),
        'depoTipi': _secilenDepoTipi,
        'kapasite': kapasite,
        'doluluk': 0.0,
        'konum': GeoPoint(_secilenKoordinat!.latitude, _secilenKoordinat!.longitude),
        'ekleyenAdmin': FirebaseAuth.instance.currentUser!.uid,
        'eklenmeTarihi': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Depo başarıyla eklendi!'), backgroundColor: Colors.green),
        );
      }

      _ilController.clear();
      _ilceController.clear();
      _depoAdiController.clear();
      _kapasiteController.clear();
      setState(() => _secilenKoordinat = null);
    } catch (e) {
      debugPrint("Depo ekleme hatası: $e");
    }
  }

  Future<void> _ornekDepolariYukle() async {
    setState(() => _ornekYukleniyor = true);

    try {
      final batch = FirebaseFirestore.instance.batch();
      for (final depo in ornekDepolar) {
        final ref = FirebaseFirestore.instance.collection('warehouses').doc();
        batch.set(ref, {
          'il': depo['il'],
          'ilce': depo['ilce'],
          'depoAdi': depo['depoAdi'],
          'depoTipi': depo['depoTipi'],
          'kapasite': depo['kapasite'],
          'doluluk': 0.0,
          'konum': GeoPoint(depo['lat'], depo['lng']),
          'ekleyenAdmin': FirebaseAuth.instance.currentUser!.uid,
          'eklenmeTarihi': FieldValue.serverTimestamp(),
        });
      }
      await batch.commit();

      // Bir daha gösterme
      await FirebaseFirestore.instance
          .collection('ayarlar')
          .doc('ornekDepolar')
          .set({'yuklendi': true});

      if (mounted) {
        setState(() => _ornekDepolarGoster = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${ornekDepolar.length} örnek depo başarıyla sisteme eklendi!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      debugPrint("Örnek depo yükleme hatası: $e");
    }

    setState(() => _ornekYukleniyor = false);
  }

  @override
  void dispose() {
    _ilController.dispose();
    _ilceController.dispose();
    _depoAdiController.dispose();
    _kapasiteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF4a148c),
      child: Column(
        children: [
          const SizedBox(height: 8),
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                color: Color(0xFFF5F5F5),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(28),
                  topRight: Radius.circular(28),
                ),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),

                    if (_ornekDepolarGoster) ...[
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Colors.purple.shade700, Colors.purple.shade900],
                          ),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [BoxShadow(color: Colors.purple.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.auto_fix_high, color: Colors.white, size: 20),
                                SizedBox(width: 8),
                                Text("Hızlı Başlangıç",
                                    style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 15)),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              "${ornekDepolar.length} adet gerçekçi depo verisi (Hatay, Kahramanmaraş, İzmir, İstanbul...) tek tıkla eklensin.",
                              style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.85)),
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: Colors.purple.shade800,
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                ),
                                icon: _ornekYukleniyor
                                    ? SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.purple.shade800, strokeWidth: 2))
                                    : const Icon(Icons.download),
                                label: Text(_ornekYukleniyor ? "Yükleniyor..." : "Örnek Depoları Sisteme Ekle",
                                    style: const TextStyle(fontWeight: FontWeight.bold)),
                                onPressed: _ornekYukleniyor ? null : _ornekDepolariYukle,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],

                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.purple.shade100,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(Icons.add_business, color: Colors.purple.shade800, size: 20),
                        ),
                        const SizedBox(width: 10),
                        Text("Yeni Depo Tanımla",
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.purple.shade900)),
                      ],
                    ),
                    const SizedBox(height: 12),

                    Form(
                      key: _formKey,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 10, offset: const Offset(0, 4))],
                        ),
                        child: Column(
                          children: [
                            SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: _secilenKoordinat != null ? Colors.green.shade50 : Colors.purple.shade50,
                                  foregroundColor: _secilenKoordinat != null ? Colors.green.shade800 : Colors.purple.shade800,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    side: BorderSide(color: _secilenKoordinat != null ? Colors.green.shade300 : Colors.purple.shade300),
                                  ),
                                ),
                                icon: Icon(_secilenKoordinat != null ? Icons.check_circle : Icons.map),
                                label: Text(_secilenKoordinat == null ? "Haritadan Konum Seç" : "Konum Seçildi ✓ (Değiştir)",
                                    style: const TextStyle(fontWeight: FontWeight.bold)),
                                onPressed: _haritadanKonumSec,
                              ),
                            ),
                            const SizedBox(height: 14),

                            Row(
                              children: [
                                Expanded(
                                  child: TextFormField(
                                    controller: _ilController,
                                    decoration: InputDecoration(
                                      labelText: "İl",
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                      filled: true, fillColor: Colors.grey.shade50,
                                    ),
                                    validator: (v) => v!.isEmpty ? "İl giriniz" : null,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: TextFormField(
                                    controller: _ilceController,
                                    decoration: InputDecoration(
                                      labelText: "İlçe",
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                      filled: true, fillColor: Colors.grey.shade50,
                                    ),
                                    validator: (v) => v!.isEmpty ? "İlçe giriniz" : null,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),

                            TextFormField(
                              controller: _depoAdiController,
                              decoration: InputDecoration(
                                labelText: "Depo Adı",
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                prefixIcon: const Icon(Icons.warehouse),
                                filled: true, fillColor: Colors.grey.shade50,
                              ),
                              validator: (v) => v!.isEmpty ? "Depo adı giriniz" : null,
                            ),
                            const SizedBox(height: 12),

                            Row(
                              children: [
                                Expanded(
                                  flex: 3,
                                  child: DropdownButtonFormField<String>(
                                    value: _secilenDepoTipi,
                                    decoration: InputDecoration(
                                      labelText: "Depo Tipi",
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                      filled: true, fillColor: Colors.grey.shade50,
                                    ),
                                    items: _depoTipleri
                                        .map((e) => DropdownMenuItem(value: e, child: Text(e, style: const TextStyle(fontSize: 12))))
                                        .toList(),
                                    onChanged: (v) => setState(() => _secilenDepoTipi = v!),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  flex: 2,
                                  child: TextFormField(
                                    controller: _kapasiteController,
                                    keyboardType: TextInputType.number,
                                    decoration: InputDecoration(
                                      labelText: "Kapasite",
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                      filled: true, fillColor: Colors.grey.shade50,
                                    ),
                                    validator: (v) => v!.isEmpty ? "Gerekli" : null,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              "1 palet ≈ 40 birim · 1 büyük koli ≈ 12 birim · 1 orta koli ≈ 4 birim",
                              style: TextStyle(fontSize: 10, color: Colors.grey.shade500),
                            ),
                            const SizedBox(height: 16),

                            Container(
                              width: double.infinity,
                              height: 50,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(colors: [Colors.purple.shade700, Colors.purple.shade900]),
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [BoxShadow(color: Colors.purple.withOpacity(0.3), blurRadius: 6, offset: const Offset(0, 3))],
                              ),
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  shadowColor: Colors.transparent,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                                icon: const Icon(Icons.save, color: Colors.white),
                                label: const Text("DEPOYU SİSTEME EKLE",
                                    style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                                onPressed: _depoEkle,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════
// TAB 2: HARİTA
// ════════════════════════════════════════════════════════════════

class _HaritaTab extends StatefulWidget {
  const _HaritaTab();

  @override
  State<_HaritaTab> createState() => _HaritaTabState();
}

class _HaritaTabState extends State<_HaritaTab> {
  GoogleMapController? _mapController;
  final Set<Marker> _markers = {};
  bool _yuklendi = false;

  @override
  void initState() {
    super.initState();
    _depolariYukle();
  }

  Future<void> _depolariYukle() async {
    final snapshot = await FirebaseFirestore.instance.collection('warehouses').get();
    final Set<Marker> yeniMarkers = {};

    for (final doc in snapshot.docs) {
      final data = doc.data();
      if (!data.containsKey('konum')) continue;

      final GeoPoint konum = data['konum'];
      final kapasite = (data['kapasite'] as num).toDouble();
      final doluluk = data.containsKey('doluluk') ? (data['doluluk'] as num).toDouble() : 0.0;
      final oran = kapasite > 0 ? (doluluk / kapasite).clamp(0.0, 1.0) : 0.0;

      // Doluluk oranına göre marker rengi
      double hue;
      if (oran < 0.6) {
        hue = BitmapDescriptor.hueGreen;
      } else if (oran < 0.85) {
        hue = BitmapDescriptor.hueOrange;
      } else {
        hue = BitmapDescriptor.hueRed;
      }

      yeniMarkers.add(
        Marker(
          markerId: MarkerId(doc.id),
          position: LatLng(konum.latitude, konum.longitude),
          icon: BitmapDescriptor.defaultMarkerWithHue(hue),
          infoWindow: InfoWindow(
            title: '${data['il']} - ${data['ilce']}',
            snippet: '${data['depoAdi']} | ${data['depoTipi']} | %${(oran * 100).toStringAsFixed(0)} dolu',
          ),
        ),
      );
    }

    if (mounted) {
      setState(() {
        _markers.clear();
        _markers.addAll(yeniMarkers);
        _yuklendi = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        GoogleMap(
          initialCameraPosition: const CameraPosition(
            target: LatLng(38.9637, 35.2433), // Türkiye merkezi
            zoom: 5.5,
          ),
          markers: _markers,
          onMapCreated: (controller) => _mapController = controller,
          myLocationButtonEnabled: false,
        ),

        // Yenile butonu
        Positioned(
          top: 12,
          right: 12,
          child: FloatingActionButton.small(
            backgroundColor: Colors.white,
            foregroundColor: Colors.purple.shade800,
            onPressed: () {
              setState(() {
                _markers.clear();
                _yuklendi = false;
              });
              _depolariYukle();
            },
            child: const Icon(Icons.refresh),
          ),
        ),

        // Renk açıklaması
        Positioned(
          bottom: 20,
          left: 12,
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              boxShadow: const [BoxShadow(blurRadius: 4, color: Colors.black26)],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildLegendItem(Colors.green, 'Müsait (<%60)'),
                const SizedBox(height: 4),
                _buildLegendItem(Colors.orange, 'Dolmak üzere (%60-85)'),
                const SizedBox(height: 4),
                _buildLegendItem(Colors.red, 'Dolu (>%85)'),
                const SizedBox(height: 6),
                Text('${_markers.length} depo gösteriliyor',
                    style: TextStyle(fontSize: 10, color: Colors.grey.shade600)),
              ],
            ),
          ),
        ),

        if (!_yuklendi)
          const Center(child: CircularProgressIndicator()),
      ],
    );
  }

  Widget _buildLegendItem(Color renk, String etiket) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 12, height: 12, decoration: BoxDecoration(color: renk, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(etiket, style: const TextStyle(fontSize: 11)),
      ],
    );
  }
}

// ════════════════════════════════════════════════════════════════
// TAB 3: DEPO LİSTESİ
// ════════════════════════════════════════════════════════════════

class _DepoListesiTab extends StatelessWidget {
  const _DepoListesiTab();

  IconData _depoIkonu(String tip) {
    switch (tip) {
      case 'Soğuk Hava Deposu': return Icons.ac_unit;
      case 'Tıbbi Malzeme Deposu': return Icons.medical_services;
      case 'Çadır/Barınma Deposu': return Icons.house;
      case 'Giysi & Eşya': return Icons.checkroom;
      default: return Icons.warehouse;
    }
  }

  Color _depoRengi(String tip) {
    switch (tip) {
      case 'Soğuk Hava Deposu': return Colors.cyan;
      case 'Tıbbi Malzeme Deposu': return Colors.red;
      case 'Çadır/Barınma Deposu': return Colors.orange;
      case 'Giysi & Eşya': return Colors.purple;
      default: return Colors.blue;
    }
  }

  Color _dolulukRengi(double oran) {
    if (oran < 0.6) return Colors.green;
    if (oran < 0.85) return Colors.orange;
    return Colors.red;
  }

  Future<void> _depoSil(BuildContext context, String depoId, String depoAdi) async {
    final onay = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Depoyu Sil'),
        content: Text('"$depoAdi" deposunu silmek istediğinize emin misiniz?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('İptal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sil', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (onay == true) {
      await FirebaseFirestore.instance.collection('warehouses').doc(depoId).delete();
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('warehouses').orderBy('il').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.warehouse_outlined, size: 64, color: Colors.grey.shade300),
                const SizedBox(height: 12),
                Text("Henüz depo eklenmemiş.", style: TextStyle(color: Colors.grey.shade500)),
                const SizedBox(height: 8),
                Text("\"Depo Ekle\" sekmesinden depo ekleyebilirsiniz.",
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade400)),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: snapshot.data!.docs.length,
          itemBuilder: (context, index) {
            final depo = snapshot.data!.docs[index];
            final data = depo.data() as Map<String, dynamic>;
            final tip = data['depoTipi'] as String? ?? 'Genel/Kuru Gıda';
            final kapasite = (data['kapasite'] as num).toDouble();
            final doluluk = data.containsKey('doluluk') ? (data['doluluk'] as num).toDouble() : 0.0;
            final dolulukOrani = kapasite > 0 ? (doluluk / kapasite).clamp(0.0, 1.0) : 0.0;
            final renk = _depoRengi(tip);

            return Card(
              elevation: 2,
              margin: const EdgeInsets.only(bottom: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: renk.withOpacity(0.15),
                          child: Icon(_depoIkonu(tip), color: renk, size: 20),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("${data['il']} - ${data['ilce']}",
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                              Text("${data['depoAdi']} · $tip",
                                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.red),
                          onPressed: () => _depoSil(context, depo.id, data['depoAdi']),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Doluluk', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                        Text(
                          '${doluluk.toStringAsFixed(0)} / ${kapasite.toStringAsFixed(0)} birim  (%${(dolulukOrani * 100).toStringAsFixed(0)})',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: _dolulukRengi(dolulukOrani)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: dolulukOrani,
                        minHeight: 8,
                        backgroundColor: Colors.grey.shade200,
                        valueColor: AlwaysStoppedAnimation<Color>(_dolulukRengi(dolulukOrani)),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: _dolulukRengi(dolulukOrani).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          dolulukOrani < 0.6 ? '✓ Müsait' : dolulukOrani < 0.85 ? '⚠ Dolmak üzere' : '✗ Dolu',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: _dolulukRengi(dolulukOrani)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.purple.shade700,
                          side: BorderSide(color: Colors.purple.shade300),
                        ),
                        icon: const Icon(Icons.inventory_2, size: 16),
                        label: const Text("Stokları Gör"),
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => _DepoStokSayfasi(
                              warehouseId: depo.id,
                              depoAdi: "${data['il']} - ${data['ilce']} / ${data['depoAdi']}",
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

// ════════════════════════════════════════════════════════════════
// DEPO STOK SAYFASI
// ════════════════════════════════════════════════════════════════

class _DepoStokSayfasi extends StatelessWidget {
  final String warehouseId;
  final String depoAdi;

  const _DepoStokSayfasi({
    required this.warehouseId,
    required this.depoAdi,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Depo Stokları", style: TextStyle(fontSize: 16)),
            Text(depoAdi,
                style: const TextStyle(fontSize: 11, color: Colors.white70),
                overflow: TextOverflow.ellipsis),
          ],
        ),
        backgroundColor: Colors.purple.shade800,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('warehouses')
            .doc(warehouseId)
            .collection('stoklar')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inventory_2_outlined,
                      size: 64, color: Colors.grey.shade300),
                  const SizedBox(height: 12),
                  Text("Bu depoda stok bulunmuyor.",
                      style: TextStyle(color: Colors.grey.shade500)),
                ],
              ),
            );
          }

          final stoklar = snapshot.data!.docs;
          final toplamHacim = stoklar.fold<double>(
            0.0,
            (sum, s) {
              final data = s.data() as Map<String, dynamic>;
              return sum + (data.containsKey('hacim')
                  ? (data['hacim'] as num).toDouble()
                  : 0.0);
            },
          );

          return Column(
            children: [
              // Özet banner
              Container(
                padding: const EdgeInsets.all(14),
                color: Colors.purple.shade50,
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("${stoklar.length} farklı ürün",
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.purple.shade800)),
                          Text("Toplam hacim: ${toplamHacim.toStringAsFixed(1)} birim",
                              style: TextStyle(
                                  fontSize: 12, color: Colors.purple.shade600)),
                        ],
                      ),
                    ),
                    Icon(Icons.warehouse, color: Colors.purple.shade300, size: 32),
                  ],
                ),
              ),

              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: stoklar.length,
                  itemBuilder: (context, i) {
                    final stok = stoklar[i];
                    final data = stok.data() as Map<String, dynamic>;
                    final bozulabilir = data['bozulabilir'] as bool? ?? false;
                    final hacim = data.containsKey('hacim')
                        ? (data['hacim'] as num).toDouble()
                        : 0.0;

                    return Card(
                      elevation: 2,
                      margin: const EdgeInsets.only(bottom: 8),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: bozulabilir
                              ? Colors.cyan.shade100
                              : Colors.blue.shade100,
                          child: Icon(
                            bozulabilir ? Icons.ac_unit : Icons.category,
                            color: bozulabilir
                                ? Colors.cyan.shade800
                                : Colors.blue.shade800,
                            size: 20,
                          ),
                        ),
                        title: Text(
                          data['urunAdi'] ?? '',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "${data['kategori'] ?? ''}"
                              "${data.containsKey('ambalaj') ? ' · ${data['ambalaj']}' : ''}",
                              style: TextStyle(
                                  fontSize: 12, color: Colors.grey.shade600),
                            ),
                            if (hacim > 0)
                              Text(
                                "Hacim: ${hacim.toStringAsFixed(1)} birim",
                                style: TextStyle(
                                    fontSize: 11, color: Colors.blue.shade600),
                              ),
                          ],
                        ),
                        isThreeLine: hacim > 0,
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              "${data['miktar']}",
                              style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green),
                            ),
                            Text("adet",
                                style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey.shade500)),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════
// HARİTA SEÇİM EKRANI
// ════════════════════════════════════════════════════════════════

class HaritaSecimEkrani extends StatefulWidget {
  const HaritaSecimEkrani({super.key});

  @override
  State<HaritaSecimEkrani> createState() => _HaritaSecimEkraniState();
}

class _HaritaSecimEkraniState extends State<HaritaSecimEkrani> {
  LatLng? _seciliNokta;

  final CameraPosition _baslangicKonumu = const CameraPosition(
    target: LatLng(39.92077, 32.85411),
    zoom: 5.5,
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Depo Konumunu İşaretle"),
        backgroundColor: Colors.purple.shade800,
        foregroundColor: Colors.white,
      ),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: _baslangicKonumu,
            onTap: (LatLng konum) => setState(() => _seciliNokta = konum),
            markers: _seciliNokta == null
                ? {}
                : {
                    Marker(
                      markerId: const MarkerId('depo_konumu'),
                      position: _seciliNokta!,
                      infoWindow: const InfoWindow(title: 'Yeni Depo Konumu'),
                    )
                  },
          ),
          if (_seciliNokta == null)
            Positioned(
              top: 16,
              left: 16,
              right: 16,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: const [BoxShadow(blurRadius: 5, color: Colors.black26)],
                ),
                child: const Text(
                  "Harita üzerinde deponun bulunduğu noktaya dokunun.",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: _seciliNokta != null
          ? FloatingActionButton.extended(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
              onPressed: () => Navigator.pop(context, _seciliNokta),
              icon: const Icon(Icons.check),
              label: const Text("Konumu Onayla"),
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}

// ════════════════════════════════════════════════════════════════
// TAB 4: İHTİYAÇ TALEPLERİ
// ════════════════════════════════════════════════════════════════

class _IhtiyacTalepleriTab extends StatelessWidget {
  const _IhtiyacTalepleriTab();

  Color _aciliyetRengi(String aciliyet) {
    switch (aciliyet) {
      case 'Kritik': return Colors.red;
      case 'Yüksek': return Colors.orange;
      case 'Orta': return Colors.blue;
      default: return Colors.green;
    }
  }

  Color _durumRengi(String durum) {
    switch (durum) {
      case 'Tamamlandı': return Colors.green;
      case 'Karşılanıyor': return Colors.blue;
      default: return Colors.orange;
    }
  }

  IconData _durumIkonu(String durum) {
    switch (durum) {
      case 'Tamamlandı': return Icons.check_circle;
      case 'Karşılanıyor': return Icons.local_shipping;
      default: return Icons.hourglass_empty;
    }
  }

  Future<void> _durumGuncelle(String talepId, String yeniDurum) async {
    await FirebaseFirestore.instance
        .collection('ihtiyac_talepleri')
        .doc(talepId)
        .update({'durum': yeniDurum});
  }

  void _depoOneriSayfasiAc(BuildContext context, String talepId, Map<String, dynamic> talepData) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => _YoneticiDepoOneriSayfasi(
          talepId: talepId,
          talepData: talepData,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('ihtiyac_talepleri')
          .orderBy('bildirimTarihi', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.notifications_none, size: 64, color: Colors.grey.shade300),
                const SizedBox(height: 12),
                Text("Henüz ihtiyaç talebi yok.",
                    style: TextStyle(color: Colors.grey.shade500)),
              ],
            ),
          );
        }

        final talepler = snapshot.data!.docs;
        final bekleyen = talepler.where((t) => t['durum'] == 'Beklemede').length;

        return Column(
          children: [
            if (bekleyen > 0)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                color: Colors.orange.shade50,
                child: Row(
                  children: [
                    Icon(Icons.warning_amber, color: Colors.orange.shade700, size: 18),
                    const SizedBox(width: 8),
                    Text('$bekleyen bekleyen talep var',
                        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.orange.shade800)),
                  ],
                ),
              ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: talepler.length,
                itemBuilder: (context, i) {
                  final talep = talepler[i];
                  final data = talep.data() as Map<String, dynamic>;
                  final durum = data['durum'] as String? ?? 'Beklemede';
                  final aciliyet = data['aciliyetSeviyesi'] as String? ?? 'Orta';

                  return Card(
                    elevation: 2,
                    margin: const EdgeInsets.only(bottom: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(data['ihtiyacTuru'] ?? '',
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: _aciliyetRengi(aciliyet).withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: _aciliyetRengi(aciliyet).withOpacity(0.5)),
                                ),
                                child: Text(aciliyet,
                                    style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: _aciliyetRengi(aciliyet))),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Icon(Icons.place, size: 14, color: Colors.grey.shade500),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(data['bolge'] ?? '',
                                    style: TextStyle(fontSize: 13, color: Colors.grey.shade700)),
                              ),
                            ],
                          ),
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Row(
                              children: [
                                Icon(Icons.inventory_2, size: 14, color: Colors.grey.shade500),
                                const SizedBox(width: 4),
                                Text("${data['miktar']} adet",
                                    style: TextStyle(fontSize: 13, color: Colors.grey.shade700)),
                                if (data['etkilenenKisiSayisi'] != null &&
                                    (data['etkilenenKisiSayisi'] as int) > 0) ...[
                                  const SizedBox(width: 12),
                                  Icon(Icons.people, size: 14, color: Colors.grey.shade500),
                                  const SizedBox(width: 4),
                                  Text("${data['etkilenenKisiSayisi']} kişi",
                                      style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                                ],
                                if (data['bozulabilirGerekli'] == true) ...[
                                  const SizedBox(width: 12),
                                  Icon(Icons.ac_unit, size: 14, color: Colors.cyan.shade600),
                                  const SizedBox(width: 4),
                                  Text("Soğuk muhafaza",
                                      style: TextStyle(fontSize: 11, color: Colors.cyan.shade600)),
                                ],
                              ],
                            ),
                          ),
                          if (data.containsKey('atananDepoAd') && data['atananDepoAd'] != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Row(
                                children: [
                                  Icon(Icons.warehouse, size: 14, color: Colors.purple.shade500),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      "Atanan depo: ${data['atananDepoAd']}",
                                      style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.purple.shade700,
                                          fontWeight: FontWeight.w500),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          const SizedBox(height: 10),
                          const Divider(height: 1),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: _durumRengi(durum).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(_durumIkonu(durum), size: 14, color: _durumRengi(durum)),
                                    const SizedBox(width: 4),
                                    Text(durum,
                                        style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                            color: _durumRengi(durum))),
                                  ],
                                ),
                              ),
                              const Spacer(),
                              if (durum == 'Beklemede')
                                ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.purple.shade700,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  ),
                                  icon: const Icon(Icons.auto_awesome, size: 16),
                                  label: const Text("Depo Öner", style: TextStyle(fontSize: 12)),
                                  onPressed: () => _depoOneriSayfasiAc(context, talep.id, data),
                                ),
                              if (durum == 'Karşılanıyor')
                                ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  ),
                                  icon: const Icon(Icons.check_circle, size: 16),
                                  label: const Text("Tamamlandı", style: TextStyle(fontSize: 12)),
                                  onPressed: () => _durumGuncelle(talep.id, 'Tamamlandı'),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

// ════════════════════════════════════════════════════════════════
// YÖNETİCİ DEPO ÖNERİ SAYFASI
// ════════════════════════════════════════════════════════════════

class _YoneticiDepoOneriSayfasi extends StatefulWidget {
  final String talepId;
  final Map<String, dynamic> talepData;
  const _YoneticiDepoOneriSayfasi({required this.talepId, required this.talepData});

  @override
  State<_YoneticiDepoOneriSayfasi> createState() => _YoneticiDepoOneriSayfasiState();
}

class _YoneticiDepoOneriSayfasiState extends State<_YoneticiDepoOneriSayfasi> {
  String? _secilenDepoId;
  String? _secilenDepoAd;
  List<Map<String, dynamic>> _siraliDepolar = [];
  bool _yukleniyor = true;

  @override
  void initState() {
    super.initState();
    _depolariSirala();
  }

  double _mesafeHesapla(double lat1, double lng1, double lat2, double lng2) {
    final dLat = (lat2 - lat1).abs();
    final dLng = (lng2 - lng1).abs();
    return (dLat * 111) + (dLng * 111 * 0.7);
  }

  Future<void> _depolariSirala() async {
    final snapshot = await FirebaseFirestore.instance.collection('warehouses').get();
    final bozulabilir = widget.talepData['bozulabilirGerekli'] as bool? ?? false;
    final kategori = widget.talepData['ihtiyacTuru'] as String? ?? 'Diğer';

    double refLat = 38.9637;
    double refLng = 35.2433;
    if (widget.talepData.containsKey('konum') && widget.talepData['konum'] is GeoPoint) {
      final GeoPoint konum = widget.talepData['konum'];
      refLat = konum.latitude;
      refLng = konum.longitude;
    }

    List<Map<String, dynamic>> depoListesi = [];

    for (final doc in snapshot.docs) {
      final data = doc.data();
      final kapasite = (data['kapasite'] as num).toDouble();
      final doluluk = data.containsKey('doluluk') ? (data['doluluk'] as num).toDouble() : 0.0;
      final bosAlan = kapasite - doluluk;
      final dolulukOrani = kapasite > 0 ? (doluluk / kapasite) : 0.0;
      final depoTipi = data['depoTipi'] as String? ?? 'Genel/Kuru Gıda';
      final tamAd = "${data['il']} - ${data['ilce']} / ${data['depoAdi']}";

      if (bozulabilir && depoTipi != 'Soğuk Hava Deposu') continue;

      // Kategori bazlı kesin filtre
      if (kategori == 'İlaç' || kategori == 'Tıbbi Malzeme') {
        if (depoTipi != 'Tıbbi Malzeme Deposu') continue;
      } else if (kategori == 'Çadır') {
        if (depoTipi != 'Çadır/Barınma Deposu') continue;
      } else if (kategori == 'Giysi') {
        if (depoTipi != 'Giysi & Eşya') continue;
      }

      double mesafe = 999.0;
      if (data.containsKey('konum') && data['konum'] is GeoPoint) {
        final GeoPoint konum = data['konum'];
        mesafe = _mesafeHesapla(refLat, refLng, konum.latitude, konum.longitude);
      }

      double tipSkoru = 0.7;
      if (kategori == 'İlaç' && depoTipi == 'Tıbbi Malzeme Deposu') tipSkoru = 1.0;
      else if (kategori == 'Çadır' && depoTipi == 'Çadır/Barınma Deposu') tipSkoru = 1.0;
      else if (kategori == 'Giysi' && depoTipi == 'Giysi & Eşya') tipSkoru = 1.0;
      else if (!bozulabilir && depoTipi == 'Genel/Kuru Gıda') tipSkoru = 0.9;

      final toplamSkor = (tipSkoru * 40) +
          ((1.0 - dolulukOrani).clamp(0.0, 1.0) * 30) +
          ((1.0 - (mesafe / 1000.0).clamp(0.0, 1.0)) * 30);

      depoListesi.add({
        'id': doc.id,
        'tamAd': tamAd,
        'depoTipi': depoTipi,
        'kapasite': kapasite,
        'bosAlan': bosAlan,
        'dolulukOrani': dolulukOrani,
        'mesafe': mesafe,
        'skor': toplamSkor,
      });
    }

    depoListesi.sort((a, b) => (b['skor'] as double).compareTo(a['skor'] as double));

    if (mounted) {
      setState(() {
        _siraliDepolar = depoListesi;
        _yukleniyor = false;
        if (depoListesi.isNotEmpty) {
          _secilenDepoId = depoListesi.first['id'];
          _secilenDepoAd = depoListesi.first['tamAd'];
        }
      });
    }
  }

  Future<void> _talebiKarsilaniyor() async {
    if (_secilenDepoId == null) return;
    await FirebaseFirestore.instance
        .collection('ihtiyac_talepleri')
        .doc(widget.talepId)
        .update({
      'durum': 'Karşılanıyor',
      'atananDepoId': _secilenDepoId,
      'atananDepoAd': _secilenDepoAd,
      'atamaTarihi': FieldValue.serverTimestamp(),
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Talep "$_secilenDepoAd" deposuna yönlendirildi!'), backgroundColor: Colors.green),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("En Yakın Depo Önerisi"),
        backgroundColor: Colors.purple.shade800,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Talep özeti
          Container(
            margin: const EdgeInsets.all(12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.purple.shade50,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.purple.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.talepData['ihtiyacTuru'] ?? '',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
                const SizedBox(height: 6),
                Row(children: [
                  Icon(Icons.place, size: 14, color: Colors.grey.shade500),
                  const SizedBox(width: 4),
                  Text(widget.talepData['bolge'] ?? '',
                      style: TextStyle(fontSize: 13, color: Colors.grey.shade700)),
                ]),
                const SizedBox(height: 4),
                Row(children: [
                  Icon(Icons.inventory_2, size: 14, color: Colors.grey.shade500),
                  const SizedBox(width: 4),
                  Text("${widget.talepData['miktar']} adet",
                      style: TextStyle(fontSize: 13, color: Colors.grey.shade700)),
                  if (widget.talepData['bozulabilirGerekli'] == true) ...[
                    const SizedBox(width: 12),
                    Icon(Icons.ac_unit, size: 14, color: Colors.cyan.shade600),
                    const SizedBox(width: 4),
                    Text("Soğuk muhafaza gerekli",
                        style: TextStyle(fontSize: 11, color: Colors.cyan.shade600)),
                  ],
                ]),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Icon(Icons.auto_awesome, size: 16, color: Colors.purple.shade700),
                const SizedBox(width: 6),
                Text("En Yakın & Uygun Depolar",
                    style: TextStyle(fontWeight: FontWeight.bold, color: Colors.purple.shade700)),
              ],
            ),
          ),
          const SizedBox(height: 8),

          Expanded(
            child: _yukleniyor
                ? const Center(child: CircularProgressIndicator())
                : _siraliDepolar.isEmpty
                    ? Center(child: Text("Uygun depo bulunamadı!", style: TextStyle(color: Colors.grey.shade500)))
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        itemCount: _siraliDepolar.length,
                        itemBuilder: (context, i) {
                          final depo = _siraliDepolar[i];
                          final isSelected = _secilenDepoId == depo['id'];
                          final isOneri = i == 0;
                          final dolulukOrani = depo['dolulukOrani'] as double;

                          return GestureDetector(
                            onTap: () => setState(() {
                              _secilenDepoId = depo['id'];
                              _secilenDepoAd = depo['tamAd'];
                            }),
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: isSelected ? Colors.purple.shade50 : isOneri ? Colors.green.shade50 : Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: isSelected ? Colors.purple.shade400 : isOneri ? Colors.green.shade300 : Colors.grey.shade300,
                                  width: isSelected || isOneri ? 2 : 1,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
                                          color: isSelected ? Colors.purple : Colors.grey, size: 18),
                                      const SizedBox(width: 8),
                                      Expanded(child: Text(depo['tamAd'],
                                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold))),
                                      if (isOneri)
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                          decoration: BoxDecoration(color: Colors.green.shade700, borderRadius: BorderRadius.circular(20)),
                                          child: const Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(Icons.star, size: 11, color: Colors.white),
                                              SizedBox(width: 3),
                                              Text("EN YAKIN", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white)),
                                            ],
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(depo['depoTipi'], style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      Icon(Icons.inventory, size: 13, color: Colors.grey.shade500),
                                      const SizedBox(width: 4),
                                      Text("Boş: ${(depo['bosAlan'] as double).toStringAsFixed(0)} birim",
                                          style: TextStyle(fontSize: 12, color: dolulukOrani < 0.85 ? Colors.green.shade700 : Colors.red.shade700)),
                                      const SizedBox(width: 12),
                                      Icon(Icons.location_on, size: 13, color: Colors.grey.shade500),
                                      const SizedBox(width: 4),
                                      Text("${(depo['mesafe'] as double).toStringAsFixed(0)} km",
                                          style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(3),
                                    child: LinearProgressIndicator(
                                      value: dolulukOrani, minHeight: 4,
                                      backgroundColor: Colors.grey.shade200,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        dolulukOrani < 0.6 ? Colors.green : dolulukOrani < 0.85 ? Colors.orange : Colors.red),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: Text("Uygunluk: ${(depo['skor'] as double).toStringAsFixed(0)}/100",
                                        style: TextStyle(fontSize: 10, color: Colors.grey.shade500, fontStyle: FontStyle.italic)),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),

          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, -2))],
            ),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                    onPressed: () => Navigator.pop(context),
                    child: const Text("İptal"),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _secilenDepoId == null ? Colors.grey : Colors.purple.shade700,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    icon: const Icon(Icons.local_shipping),
                    label: const Text("Karşılanıyor Olarak İşaretle",
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                    onPressed: _secilenDepoId == null ? null : _talebiKarsilaniyor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}