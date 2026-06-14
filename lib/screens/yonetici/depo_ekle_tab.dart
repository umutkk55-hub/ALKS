import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geocoding/geocoding.dart';
import 'package:http/http.dart' as http;
import 'app_theme.dart';
import 'shared_widgets.dart';
import 'harita_secim_ekrani.dart';

class DepoEkleTab extends StatefulWidget {
  const DepoEkleTab({super.key});

  @override
  State<DepoEkleTab> createState() => _DepoEkleTabState();
}

class _DepoEkleTabState extends State<DepoEkleTab> {
  final _formKey              = GlobalKey<FormState>();
  final _depoAdiController    = TextEditingController();
  final _kapasiteController   = TextEditingController();
  String? _secilenIl;
  String? _secilenIlce;
  String? _secilenMahalle;
  List<String> _ilceler       = [];
  List<String> _mahalleler    = [];
  bool _ilceYukleniyor        = false;
  bool _mahalleYukleniyor     = false;

  String _secilenDepoTipi = 'Genel/Kuru Gıda';
  final List<String> _depoTipleri = [
    'Genel/Kuru Gıda',
    'Giysi & Eşya',
    'Soğuk Hava Deposu',
    'Tıbbi Malzeme Deposu',
    'Çadır/Barınma Deposu',
  ];

  LatLng? _secilenKoordinat;
  bool _ornekYukleniyor    = false;
  bool _ornekDepolarGoster = false;
  static const List<String> _iller = [
    'Adana','Adıyaman','Afyonkarahisar','Ağrı','Aksaray','Amasya','Ankara',
    'Antalya','Ardahan','Artvin','Aydın','Balıkesir','Bartın','Batman',
    'Bayburt','Bilecik','Bingöl','Bitlis','Bolu','Burdur','Bursa',
    'Çanakkale','Çankırı','Çorum','Denizli','Diyarbakır','Düzce','Edirne',
    'Elazığ','Erzincan','Erzurum','Eskişehir','Gaziantep','Giresun',
    'Gümüşhane','Hakkari','Hatay','Iğdır','Isparta','İstanbul','İzmir',
    'Kahramanmaraş','Karabük','Karaman','Kars','Kastamonu','Kayseri',
    'Kilis','Kırıkkale','Kırklareli','Kırşehir','Kocaeli','Konya',
    'Kütahya','Malatya','Manisa','Mardin','Mersin','Muğla','Muş',
    'Nevşehir','Niğde','Ordu','Osmaniye','Rize','Sakarya','Samsun',
    'Siirt','Sinop','Sivas','Şanlıurfa','Şırnak','Tekirdağ','Tokat',
    'Trabzon','Tunceli','Uşak','Van','Yalova','Yozgat','Zonguldak',
  ];

  @override
  void initState() {
    super.initState();
    _ornekDepolarKontrol();
  }

  @override
  void dispose() {
    _depoAdiController.dispose();
    _kapasiteController.dispose();
    super.dispose();
  }

  Future<void> _ornekDepolarKontrol() async {
    final doc = await FirebaseFirestore.instance
        .collection('ayarlar').doc('ornekDepolar').get();
    if (!doc.exists || doc.data()?['yuklendi'] != true) {
      if (mounted) setState(() => _ornekDepolarGoster = true);
    }
  }
  Future<void> _ilcelerCek(String il) async {
    setState(() {
      _ilceYukleniyor = true;
      _ilceler = [];
      _secilenIlce = null;
      _mahalleler = [];
      _secilenMahalle = null;
    });
    try {
      final url = 'https://api.turkiyeapi.dev/v1/provinces?name=${Uri.encodeComponent(il)}';
      final resp = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 10));
      if (resp.statusCode == 200) {
        final data = jsonDecode(resp.body);
        final List provinces = data['data'] ?? [];
        if (provinces.isNotEmpty) {
          final provinceId = provinces.first['id'];
          final distUrl = 'https://api.turkiyeapi.dev/v1/districts?provinceId=$provinceId&limit=200';
          final distResp = await http.get(Uri.parse(distUrl)).timeout(const Duration(seconds: 10));
          if (distResp.statusCode == 200) {
            final distData = jsonDecode(distResp.body);
            final List districts = distData['data'] ?? [];
            final isimler = districts.map((d) => d['name'].toString()).toList().cast<String>();
            isimler.sort();
            setState(() { _ilceler = isimler; });
          }
        }
      }
    } catch (e) {
      debugPrint('İlçe çekme hatası: $e');
    }
    setState(() => _ilceYukleniyor = false);
  }
  Future<void> _mahallelerCek(String ilce) async {
    setState(() {
      _mahalleYukleniyor = true;
      _mahalleler = [];
      _secilenMahalle = null;
    });
    try {
      final url = 'https://api.turkiyeapi.dev/v1/districts?name=${Uri.encodeComponent(ilce)}';
      final resp = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 10));
      if (resp.statusCode == 200) {
        final data = jsonDecode(resp.body);
        final List districts = data['data'] ?? [];
        if (districts.isNotEmpty) {
          final districtId = districts.first['id'];
          final nbUrl = 'https://api.turkiyeapi.dev/v1/neighborhoods?districtId=$districtId&limit=200';
          final nbResp = await http.get(Uri.parse(nbUrl)).timeout(const Duration(seconds: 10));
          if (nbResp.statusCode == 200) {
            final nbData = jsonDecode(nbResp.body);
            final List neighborhoods = nbData['data'] ?? [];
            final isimler = neighborhoods
                .map((n) => n['name'].toString()
                    .replaceAll(' Mah.', '').replaceAll(' mah.', '').replaceAll(' Mah', '').trim())
                .toList().cast<String>();
            isimler.sort();
            setState(() { _mahalleler = isimler; });
          }
        }
      }
    } catch (e) {
      debugPrint('Mahalle çekme hatası: $e');
    }
    setState(() => _mahalleYukleniyor = false);
  }

  Future<void> _haritadanKonumSec() async {
    final LatLng? secilen = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const HaritaSecimEkrani()),
    );
    if (secilen != null) {
      setState(() => _secilenKoordinat = secilen);
      try {
        List<Placemark> placemarks =
            await placemarkFromCoordinates(secilen.latitude, secilen.longitude);
        if (placemarks.isNotEmpty) {
          final place = placemarks.first;
          final ilAdi = place.administrativeArea ?? '';
          final ilceAdi = place.subAdministrativeArea ?? place.locality ?? '';
          if (ilAdi.isNotEmpty) {
            setState(() => _secilenIl = ilAdi);
            await _ilcelerCek(ilAdi);
            if (ilceAdi.isNotEmpty) {
              setState(() => _secilenIlce = ilceAdi);
              await _mahallelerCek(ilceAdi);
            }
          }
        }
      } catch (e) {
        debugPrint('Adres çeviri hatası: $e');
      }
    }
  }

  Future<void> _depoEkle() async {
    if (!_formKey.currentState!.validate()) return;
    if (_secilenIl == null || _secilenIlce == null) {
      _snack('Lütfen il ve ilçe seçin!', AppColors.warningAmber);
      return;
    }
    if (_secilenKoordinat == null) {
      _snack('Lütfen önce haritadan konum seçin!', AppColors.warningAmber);
      return;
    }
    final kapasite = int.tryParse(_kapasiteController.text.trim());
    if (kapasite == null || kapasite <= 0) return;

    try {
      await FirebaseFirestore.instance.collection('warehouses').add({
        'il':            _secilenIl!.toUpperCase(),
        'ilce':          _secilenIlce!.toUpperCase(),
        'mahalle':       _secilenMahalle ?? '',
        'depoAdi':       _depoAdiController.text.trim(),
        'depoTipi':      _secilenDepoTipi,
        'kapasite':      kapasite,
        'doluluk':       0.0,
        'konum':         GeoPoint(_secilenKoordinat!.latitude, _secilenKoordinat!.longitude),
        'ekleyenAdmin':  FirebaseAuth.instance.currentUser!.uid,
        'eklenmeTarihi': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        _snack('Depo başarıyla sisteme eklendi!', AppColors.safeGreen);
        _depoAdiController.clear();
        _kapasiteController.clear();
        setState(() {
          _secilenIl = null; _secilenIlce = null; _secilenMahalle = null;
          _ilceler = []; _mahalleler = []; _secilenKoordinat = null;
        });
      }
    } catch (e) {
      debugPrint('Depo ekleme hatası: $e');
    }
  }

  Future<void> _ornekDepolariYukle() async {
    setState(() => _ornekYukleniyor = true);
    try {
      final batch = FirebaseFirestore.instance.batch();
      for (final depo in ornekDepolar) {
        final ref = FirebaseFirestore.instance.collection('warehouses').doc();
        batch.set(ref, {
          'il':            depo['il'],
          'ilce':          depo['ilce'],
          'depoAdi':       depo['depoAdi'],
          'depoTipi':      depo['depoTipi'],
          'kapasite':      depo['kapasite'],
          'doluluk':       0.0,
          'konum':         GeoPoint(depo['lat'], depo['lng']),
          'ekleyenAdmin':  FirebaseAuth.instance.currentUser!.uid,
          'eklenmeTarihi': FieldValue.serverTimestamp(),
        });
      }
      await batch.commit();
      await FirebaseFirestore.instance.collection('ayarlar').doc('ornekDepolar').set({'yuklendi': true});
      if (mounted) {
        setState(() => _ornekDepolarGoster = false);
        _snack('${ornekDepolar.length} örnek depo sisteme eklendi!', AppColors.safeGreen);
      }
    } catch (e) {
      debugPrint('Örnek depo yükleme hatası: $e');
    }
    setState(() => _ornekYukleniyor = false);
  }

  void _snack(String mesaj, Color renk) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Row(children: [
        Icon(renk == AppColors.safeGreen ? Icons.check_circle : Icons.warning_amber,
            color: Colors.white, size: 16),
        const SizedBox(width: 8),
        Text(mesaj),
      ]),
      backgroundColor: renk,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    ));
  }

  InputDecoration _fieldDecoration(String label, {IconData? icon}) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
      prefixIcon: icon != null ? Icon(icon, size: 18, color: AppColors.textMuted) : null,
      filled: true,
      fillColor: AppColors.bgCard,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFDDE4ED))),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFDDE4ED))),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.steelAccent, width: 1.5)),
      errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.alertRed)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Hızlı başlangıç banner
          if (_ornekDepolarGoster) ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1B3A5C), Color(0xFF0D1B2A)],
                  begin: Alignment.topLeft, end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.steelAccent.withOpacity(0.3)),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppColors.steelAccent.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Icon(Icons.rocket_launch_outlined, color: AppColors.steelAccent, size: 16),
                  ),
                  const SizedBox(width: 10),
                  const Text("HIZLI BAŞLANGIÇ",
                      style: TextStyle(fontWeight: FontWeight.w800, color: Colors.white, fontSize: 13, letterSpacing: 0.8)),
                  const Spacer(),
                  StatusBadge(label: "${ornekDepolar.length} Depo", color: AppColors.steelAccent),
                ]),
                const SizedBox(height: 8),
                Text("Türkiye genelinde gerçekçi depo verileri tek işlemle sisteme eklensin.",
                    style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.7))),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.steelAccent, foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)), elevation: 0,
                    ),
                    icon: _ornekYukleniyor
                        ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : const Icon(Icons.download_rounded, size: 16),
                    label: Text(_ornekYukleniyor ? "Sisteme yükleniyor..." : "Örnek Depoları Sisteme Ekle",
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                    onPressed: _ornekYukleniyor ? null : _ornekDepolariYukle,
                  ),
                ),
              ]),
            ),
            const SizedBox(height: 20),
          ],

          const SectionLabel(text: "Yeni Depo Tanımla", icon: Icons.add_business_outlined),

          Form(
            key: _formKey,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.bgCard,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFDDE4ED)),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 12, offset: const Offset(0, 4))],
              ),
              child: Column(children: [
                // Haritadan konum seç
                GestureDetector(
                  onTap: _haritadanKonumSec,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: _secilenKoordinat != null ? AppColors.safeGreen.withOpacity(0.08) : AppColors.bgPrimary,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: _secilenKoordinat != null ? AppColors.safeGreen.withOpacity(0.4) : const Color(0xFFDDE4ED),
                        width: 1.5,
                      ),
                    ),
                    child: Row(children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: _secilenKoordinat != null
                              ? AppColors.safeGreen.withOpacity(0.15)
                              : AppColors.steelAccent.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Icon(
                          _secilenKoordinat != null ? Icons.location_on : Icons.map_outlined,
                          size: 16,
                          color: _secilenKoordinat != null ? AppColors.safeGreen : AppColors.steelAccent,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(
                          _secilenKoordinat == null ? "Haritadan Konum Seç" : "Konum Seçildi",
                          style: TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w700,
                            color: _secilenKoordinat != null ? AppColors.safeGreen : AppColors.textPrimary,
                          ),
                        ),
                        if (_secilenKoordinat != null)
                          Text(
                            "${_secilenKoordinat!.latitude.toStringAsFixed(4)}, ${_secilenKoordinat!.longitude.toStringAsFixed(4)}",
                            style: AppTextStyles.dataSmall,
                          )
                        else
                          const Text("Konum seçildiğinde il/ilçe otomatik dolar", style: AppTextStyles.dataSmall),
                      ])),
                      Icon(Icons.chevron_right, size: 18,
                          color: _secilenKoordinat != null ? AppColors.safeGreen : AppColors.textMuted),
                    ]),
                  ),
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  value: _secilenIl,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                  decoration: _fieldDecoration("İl Seçin", icon: Icons.location_city_outlined),
                  dropdownColor: AppColors.bgCard,
                  isExpanded: true,
                  items: _iller.map((il) => DropdownMenuItem(value: il, child: Text(il, style: const TextStyle(fontSize: 13)))).toList(),
                  onChanged: (v) {
                    setState(() { _secilenIl = v; _secilenIlce = null; _secilenMahalle = null; _ilceler = []; _mahalleler = []; });
                    if (v != null) _ilcelerCek(v);
                  },
                  validator: (v) => v == null ? 'İl seçiniz' : null,
                ),
                const SizedBox(height: 10),
                if (_ilceYukleniyor)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: AppColors.bgPrimary, borderRadius: BorderRadius.circular(10), border: Border.all(color: const Color(0xFFDDE4ED))),
                    child: const Row(children: [
                      SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.steelAccent)),
                      SizedBox(width: 10),
                      Text("İlçeler yükleniyor...", style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                    ]),
                  )
                else
                  DropdownButtonFormField<String>(
                    value: _secilenIlce,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                    decoration: _fieldDecoration("İlçe Seçin", icon: Icons.place_outlined),
                    dropdownColor: AppColors.bgCard,
                    isExpanded: true,
                    items: _ilceler.map((ilce) => DropdownMenuItem(value: ilce, child: Text(ilce, style: const TextStyle(fontSize: 13)))).toList(),
                    onChanged: _secilenIl == null ? null : (v) {
                      setState(() { _secilenIlce = v; _secilenMahalle = null; _mahalleler = []; });
                      if (v != null) _mahallelerCek(v);
                    },
                    validator: (v) => v == null ? 'İlçe seçiniz' : null,
                  ),
                const SizedBox(height: 10),

                // MAHALLE dropdown
                if (_secilenIlce != null) ...[
                  if (_mahalleYukleniyor)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: AppColors.bgPrimary, borderRadius: BorderRadius.circular(10), border: Border.all(color: const Color(0xFFDDE4ED))),
                      child: const Row(children: [
                        SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.steelAccent)),
                        SizedBox(width: 10),
                        Text("Mahalleler yükleniyor...", style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                      ]),
                    )
                  else if (_mahalleler.isNotEmpty)
                    DropdownButtonFormField<String>(
                      value: _secilenMahalle,
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                      decoration: _fieldDecoration("Mahalle Seçin (opsiyonel)", icon: Icons.home_outlined),
                      dropdownColor: AppColors.bgCard,
                      isExpanded: true,
                      items: _mahalleler.map((m) => DropdownMenuItem(value: m, child: Text(m, style: const TextStyle(fontSize: 13)))).toList(),
                      onChanged: (v) => setState(() => _secilenMahalle = v),
                    )
                  else
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Color.fromRGBO(243, 156, 18, 0.07),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Color.fromRGBO(243, 156, 18, 0.3)),
                      ),
                      child: const Row(children: [
                        Icon(Icons.info_outline, color: AppColors.warningAmber, size: 15),
                        SizedBox(width: 7),
                        Text("Mahalle verisi bulunamadı", style: TextStyle(color: AppColors.warningAmber, fontSize: 12)),
                      ]),
                    ),
                  const SizedBox(height: 10),
                ],
                TextFormField(
                  controller: _depoAdiController,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  decoration: _fieldDecoration("Depo Adı", icon: Icons.warehouse_outlined),
                  validator: (v) => v!.isEmpty ? "Depo adı giriniz" : null,
                ),
                const SizedBox(height: 10),

                // Depo Tipi + Kapasite
                Row(children: [
                  Expanded(
                    flex: 3,
                    child: DropdownButtonFormField<String>(
                      value: _secilenDepoTipi,
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                      decoration: _fieldDecoration("Depo Tipi"),
                      dropdownColor: AppColors.bgCard,
                      items: _depoTipleri.map((e) => DropdownMenuItem(value: e, child: Text(e, style: const TextStyle(fontSize: 12)))).toList(),
                      onChanged: (v) => setState(() => _secilenDepoTipi = v!),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: _kapasiteController,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                      decoration: _fieldDecoration("Kapasite"),
                      validator: (v) => v!.isEmpty ? "Gerekli" : null,
                    ),
                  ),
                ]),
                const SizedBox(height: 6),
                Row(children: [
                  Icon(Icons.info_outline, size: 11, color: AppColors.textMuted),
                  const SizedBox(width: 4),
                  const Text("1 palet ≈ 40 birim · 1 büyük koli ≈ 12 birim · 1 orta koli ≈ 4 birim",
                      style: TextStyle(fontSize: 10, color: AppColors.textMuted)),
                ]),
                const SizedBox(height: 16),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.navyMid, foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), elevation: 0,
                    ),
                    icon: const Icon(Icons.save_outlined, size: 17),
                    label: const Text("DEPOYU SİSTEME EKLE",
                        style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, letterSpacing: 0.5)),
                    onPressed: _depoEkle,
                  ),
                ),
              ]),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}