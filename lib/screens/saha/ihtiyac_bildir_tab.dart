import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geocoding/geocoding.dart';
import 'package:http/http.dart' as http;
import 'saha_colors.dart';
import 'saha_widgets.dart';
import 'ihtiyac_listesi.dart';
import 'harita_secim.dart';

class IhtiyacBildirTab extends StatefulWidget {
  final String currentUid;
  const IhtiyacBildirTab({super.key, required this.currentUid});

  @override
  State<IhtiyacBildirTab> createState() => _IhtiyacBildirTabState();
}

class _IhtiyacBildirTabState extends State<IhtiyacBildirTab> {
  final _formKey = GlobalKey<FormState>();
  final _miktarController        = TextEditingController();
  final _aciklamaController      = TextEditingController();
  final _etkilenenKisiController = TextEditingController();
  final _ozelUrunController      = TextEditingController();

  String? _secilenIl, _secilenIlce, _secilenMahalle;
  List<String> _mahalleler = [];
  bool _mahalleYukleniyor = false;

  String _secilenKategori = 'Yiyecek';
  String? _secilenUrun;
  String _urunArama = '';

  String _secilenAciliyet = 'Orta';
  bool _bozulabilirGerekli = false;
  LatLng? _secilenKonum;

  final List<Map<String, dynamic>> _aciliyetler = [
    {'ad': 'Düşük',  'renk': SAC.safeGreen,   'ikon': Icons.arrow_downward_rounded},
    {'ad': 'Orta',   'renk': SAC.infoBlue,     'ikon': Icons.remove_rounded},
    {'ad': 'Yüksek', 'renk': SAC.warningAmber, 'ikon': Icons.arrow_upward_rounded},
    {'ad': 'Kritik', 'renk': SAC.alertRed,     'ikon': Icons.priority_high_rounded},
  ];

  List<String> get _filtreliUrunler {
    final liste = IhtiyacListesi.kategoriler[_secilenKategori] ?? [];
    if (_urunArama.isEmpty) return liste;
    return liste
        .where((u) => u.toLowerCase().contains(_urunArama.toLowerCase()))
        .toList();
  }

  String get _ihtiyacTuruMetni {
    if (_secilenKategori == 'Diğer' || _secilenKategori == 'İlaç') {
      return _ozelUrunController.text.trim().isNotEmpty
          ? _ozelUrunController.text.trim()
          : _secilenKategori;
    }
    return _secilenUrun ?? '';
  }

  void _kategoriDegistir(String yeniKategori) {
    setState(() {
      _secilenKategori = yeniKategori;
      _secilenUrun = null;
      _urunArama = '';
      _bozulabilirGerekli = false;
    });
  }

  void _urunSec(String urunAdi) {
    setState(() {
      _secilenUrun = urunAdi;
      _bozulabilirGerekli =
          IhtiyacListesi.bozulabilirler.contains(urunAdi);
    });
  }

  Future<void> _mahalleleriCek(String ilce) async {
    setState(() {
      _mahalleYukleniyor = true;
      _mahalleler = [];
      _secilenMahalle = null;
    });
    try {
      final districtUrl =
          'https://api.turkiyeapi.dev/v1/districts?name=${Uri.encodeComponent(ilce)}';
      final districtResponse = await http
          .get(Uri.parse(districtUrl))
          .timeout(const Duration(seconds: 10));
      if (districtResponse.statusCode == 200) {
        final districtData = jsonDecode(districtResponse.body);
        final List districts = districtData['data'] ?? [];
        if (districts.isNotEmpty) {
          final districtId = districts.first['id'];
          final neighborhoodUrl =
              'https://api.turkiyeapi.dev/v1/neighborhoods?districtId=$districtId&limit=200';
          final neighborhoodResponse = await http
              .get(Uri.parse(neighborhoodUrl))
              .timeout(const Duration(seconds: 10));
          if (neighborhoodResponse.statusCode == 200) {
            final neighborhoodData = jsonDecode(neighborhoodResponse.body);
            final List neighborhoods = neighborhoodData['data'] ?? [];
            final isimler = neighborhoods
                .map((n) => n['name']
                    .toString()
                    .replaceAll(' Mah.', '')
                    .replaceAll(' mah.', '')
                    .replaceAll(' Mah', '')
                    .trim())
                .toList()
                .cast<String>();
            isimler.sort();
            setState(() {
              _mahalleler = isimler;
              _mahalleYukleniyor = false;
            });
          } else {
            setState(() => _mahalleYukleniyor = false);
          }
        } else {
          setState(() => _mahalleYukleniyor = false);
        }
      } else {
        setState(() => _mahalleYukleniyor = false);
      }
    } catch (e) {
      debugPrint("Mahalle çekme hatası: $e");
      setState(() => _mahalleYukleniyor = false);
    }
  }

  String get _tamAdres {
    return [_secilenIl, _secilenIlce, _secilenMahalle]
        .where((s) => s != null && s!.isNotEmpty)
        .join(', ');
  }

  Future<void> _haritadanKonumSec() async {
    if (_secilenIl == null) {
      _snack('Lütfen önce il seçin!', SAC.warningAmber);
      return;
    }
    LatLng baslangic =
        ilKoordinatlari[_secilenIl] ?? const LatLng(39.0, 35.0);
    double zoom = 10.0;
    if (_secilenIlce != null) {
      try {
        final locations = await locationFromAddress(
            "$_secilenIlce, $_secilenIl, Türkiye");
        if (locations.isNotEmpty) {
          baslangic = LatLng(
              locations.first.latitude, locations.first.longitude);
          zoom = 13.0;
        }
      } catch (e) {
        debugPrint("İlçe koordinat hatası: $e");
      }
    }
    if (_secilenMahalle != null) {
      try {
        final locations = await locationFromAddress(
            "$_secilenMahalle, $_secilenIlce, $_secilenIl, Türkiye");
        if (locations.isNotEmpty) {
          baslangic = LatLng(
              locations.first.latitude, locations.first.longitude);
          zoom = 15.0;
        }
      } catch (e) {
        debugPrint("Mahalle koordinat hatası: $e");
      }
    }
    if (!mounted) return;
    final LatLng? secilen = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => IhtiyacHaritaSecimi(
            baslangicKonum: baslangic, baslangicZoom: zoom),
      ),
    );
    if (secilen != null) setState(() => _secilenKonum = secilen);
  }

  Future<void> _ihtiyaciBildir() async {
    if (!_formKey.currentState!.validate()) return;
    if (_secilenIl == null || _secilenIlce == null) {
      _snack('Lütfen il ve ilçe seçin!', SAC.alertRed);
      return;
    }
    if (_secilenKonum == null) {
      _snack('Lütfen haritadan konum seçin!', SAC.alertRed);
      return;
    }
    if (_ihtiyacTuruMetni.isEmpty) {
      _snack('Lütfen ihtiyaç türünü seçin!', SAC.alertRed);
      return;
    }
    try {
      await FirebaseFirestore.instance
          .collection('ihtiyac_talepleri')
          .add({
        'sahaUid':            widget.currentUid,
        'bolge':              _tamAdres,
        'il':                 _secilenIl,
        'ilce':               _secilenIlce,
        'mahalle':            _secilenMahalle ?? '',
        'ihtiyacTuru':        _ihtiyacTuruMetni,
        'kategori':           _secilenKategori,
        'miktar':             int.parse(_miktarController.text.trim()),
        'aciliyetSeviyesi':   _secilenAciliyet,
        'bozulabilirGerekli': _bozulabilirGerekli,
        'etkilenenKisiSayisi':
            int.tryParse(_etkilenenKisiController.text) ?? 0,
        'aciklama':           _aciklamaController.text.trim(),
        'konum':              GeoPoint(_secilenKonum!.latitude,
            _secilenKonum!.longitude),
        'durum':              'Beklemede',
        'bildirimTarihi':     FieldValue.serverTimestamp(),
      });
      if (mounted) {
        _snack('İhtiyaç talebi bildirildi!', SAC.safeGreen);
        setState(() {
          _secilenIl = null;
          _secilenIlce = null;
          _secilenMahalle = null;
          _mahalleler = [];
          _secilenKonum = null;
          _bozulabilirGerekli = false;
          _secilenAciliyet = 'Orta';
          _secilenKategori = 'Yiyecek';
          _secilenUrun = null;
          _urunArama = '';
        });
        _miktarController.clear();
        _aciklamaController.clear();
        _etkilenenKisiController.clear();
        _ozelUrunController.clear();
      }
    } catch (e) {
      debugPrint("Hata: $e");
    }
  }

  void _snack(String mesaj, Color renk) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Row(children: [
        Icon(
            renk == SAC.safeGreen
                ? Icons.check_circle_outline
                : Icons.warning_amber_rounded,
            color: Colors.white,
            size: 16),
        const SizedBox(width: 8),
        Expanded(child: Text(mesaj)),
      ]),
      backgroundColor: renk,
      behavior: SnackBarBehavior.floating,
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    ));
  }

  @override
  void dispose() {
    _miktarController.dispose();
    _aciklamaController.dispose();
    _etkilenenKisiController.dispose();
    _ozelUrunController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ilceler = _secilenIl != null
        ? (turkiyeIlIlce[_secilenIl] ?? [])
        : <String>[];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 32),
      child: Form(
        key: _formKey,
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Konum ──────────────────────────────────────────
              sahaSectionLabel("Konum Seçimi",
                  Icons.location_on_outlined, SAC.safeGreen),
              sahaCard(children: [
                DropdownButtonFormField<String>(
                  value: _secilenIl,
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: SAC.txtPrimary),
                  decoration:
                      sahaFieldDeco('İl Seçin', Icons.location_city_outlined),
                  dropdownColor: SAC.bgCard,
                  items: turkiyeIlIlce.keys
                      .map((il) => DropdownMenuItem(
                          value: il,
                          child: Text(il,
                              style: const TextStyle(fontSize: 13))))
                      .toList(),
                  onChanged: (v) => setState(() {
                    _secilenIl = v;
                    _secilenIlce = null;
                    _secilenMahalle = null;
                    _mahalleler = [];
                    _secilenKonum = null;
                  }),
                  validator: (v) => v == null ? 'İl seçiniz' : null,
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: _secilenIlce,
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: SAC.txtPrimary),
                  decoration:
                      sahaFieldDeco('İlçe Seçin', Icons.place_outlined),
                  dropdownColor: SAC.bgCard,
                  items: ilceler
                      .map((ilce) => DropdownMenuItem(
                          value: ilce,
                          child: Text(ilce,
                              style: const TextStyle(fontSize: 13))))
                      .toList(),
                  onChanged: _secilenIl == null
                      ? null
                      : (v) {
                          setState(() {
                            _secilenIlce = v;
                            _secilenMahalle = null;
                            _mahalleler = [];
                            _secilenKonum = null;
                          });
                          if (v != null) _mahalleleriCek(v);
                        },
                  validator: (v) => v == null ? 'İlçe seçiniz' : null,
                ),
                if (_secilenIlce != null) ...[
                  const SizedBox(height: 10),
                  if (_mahalleYukleniyor)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                          color: SAC.bgField,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: SAC.border)),
                      child: const Row(children: [
                        SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: SAC.steel)),
                        SizedBox(width: 10),
                        Text("Mahalleler yükleniyor...",
                            style: TextStyle(
                                fontSize: 12, color: SAC.txtSecond)),
                      ]),
                    )
                  else if (_mahalleler.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Color.fromRGBO(243, 156, 18, 0.07),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                            color: Color.fromRGBO(243, 156, 18, 0.3)),
                      ),
                      child: const Row(children: [
                        Icon(Icons.info_outline,
                            color: SAC.warningAmber, size: 15),
                        SizedBox(width: 7),
                        Text("Mahalle verisi bulunamadı",
                            style: TextStyle(
                                color: SAC.warningAmber, fontSize: 12)),
                      ]),
                    )
                  else
                    DropdownButtonFormField<String>(
                      value: _secilenMahalle,
                      style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: SAC.txtPrimary),
                      decoration: sahaFieldDeco(
                          'Mahalle Seçin', Icons.home_outlined),
                      dropdownColor: SAC.bgCard,
                      items: _mahalleler
                          .map((m) => DropdownMenuItem(
                              value: m,
                              child: Text(m,
                                  style: const TextStyle(fontSize: 13))))
                          .toList(),
                      onChanged: (v) =>
                          setState(() => _secilenMahalle = v),
                    ),
                ],
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _secilenKonum != null
                          ? SAC.safeGreen
                          : SAC.steel,
                      foregroundColor: Colors.white,
                      padding:
                          const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                      elevation: 0,
                    ),
                    icon: Icon(
                        _secilenKonum != null
                            ? Icons.check_circle_outline
                            : Icons.map_outlined,
                        size: 17),
                    label: Text(
                      _secilenKonum != null
                          ? "Konum Seçildi  ✓  (Değiştir)"
                          : "Haritada Tam Konumu İşaretle",
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 13),
                    ),
                    onPressed: _haritadanKonumSec,
                  ),
                ),
                if (_secilenKonum != null) ...[
                  const SizedBox(height: 6),
                  Row(children: [
                    const Icon(Icons.location_on,
                        color: SAC.safeGreen, size: 12),
                    const SizedBox(width: 4),
                    Text(
                      "${_secilenKonum!.latitude.toStringAsFixed(4)}, ${_secilenKonum!.longitude.toStringAsFixed(4)}",
                      style: const TextStyle(
                          fontSize: 11,
                          color: SAC.safeGreen,
                          fontWeight: FontWeight.w600),
                    ),
                  ]),
                ],
              ]),

              const SizedBox(height: 14),

              // ── İhtiyaç Detayları ───────────────────────────────
              sahaSectionLabel("İhtiyaç Detayları",
                  Icons.inventory_2_outlined, SAC.steel),
              sahaCard(children: [
                _adimBasligi("1", "Kategori Seçin"),
                const SizedBox(height: 8),
                _buildKategoriSecici(),
                const SizedBox(height: 14),
                _adimBasligi("2", "İhtiyaç Türü Seçin"),
                const SizedBox(height: 8),
                _buildUrunSecici(),
                const SizedBox(height: 14),
                _adimBasligi("3", "Miktar Bilgileri"),
                const SizedBox(height: 8),
                Row(children: [
                  Expanded(
                    child: TextFormField(
                      controller: _miktarController,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: SAC.txtPrimary),
                      decoration: sahaFieldDeco(
                          'Miktar (adet)', Icons.numbers_outlined),
                      validator: (v) =>
                          v!.isEmpty ? 'Miktar giriniz' : null,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: _etkilenenKisiController,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: SAC.txtPrimary),
                      decoration: sahaFieldDeco(
                          'Etkilenen kişi',
                          Icons.people_outline_rounded),
                    ),
                  ),
                ]),
              ]),

              const SizedBox(height: 14),

              // ── Aciliyet ────────────────────────────────────────
              sahaSectionLabel("Aciliyet Seviyesi",
                  Icons.priority_high_rounded, SAC.alertRed),
              Row(
                children: _aciliyetler.map((a) {
                  final sel = _secilenAciliyet == a['ad'];
                  final renk = a['renk'] as Color;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () =>
                          setState(() => _secilenAciliyet = a['ad']),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        margin: const EdgeInsets.only(right: 6),
                        padding:
                            const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: sel ? renk : SAC.bgCard,
                          borderRadius: BorderRadius.circular(9),
                          border: Border.all(
                              color: sel ? renk : SAC.border,
                              width: sel ? 1.5 : 1),
                        ),
                        child: Column(children: [
                          Icon(a['ikon'] as IconData,
                              color: sel
                                  ? Colors.white
                                  : SAC.txtMuted,
                              size: 16),
                          const SizedBox(height: 3),
                          Text(a['ad'],
                              style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: sel
                                      ? Colors.white
                                      : SAC.txtSecond)),
                        ]),
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 12),

              // ── Soğuk muhafaza ──────────────────────────────────
              Container(
                decoration: BoxDecoration(
                  color: _bozulabilirGerekli
                      ? Color.fromRGBO(0, 151, 167, 0.07)
                      : SAC.bgCard,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                      color: _bozulabilirGerekli
                          ? Color.fromRGBO(0, 151, 167, 0.35)
                          : SAC.border),
                ),
                child: SwitchListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 12),
                  secondary: Icon(Icons.ac_unit_rounded,
                      color: _bozulabilirGerekli
                          ? SAC.coldChain
                          : SAC.txtMuted,
                      size: 20),
                  title: Text("Soğuk Muhafaza Gerekli",
                      style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                          color: _bozulabilirGerekli
                              ? SAC.coldChain
                              : SAC.txtPrimary)),
                  subtitle: Text(
                    _bozulabilirGerekli
                        ? "Soğuk hava deposundan gönderilmeli"
                        : "Normal depolama yeterli",
                    style: TextStyle(
                        fontSize: 11,
                        color: _bozulabilirGerekli
                            ? SAC.coldChain
                            : SAC.txtMuted),
                  ),
                  value: _bozulabilirGerekli,
                  activeColor: SAC.coldChain,
                  onChanged: (v) =>
                      setState(() => _bozulabilirGerekli = v),
                ),
              ),

              const SizedBox(height: 10),
              TextFormField(
                controller: _aciklamaController,
                maxLines: 3,
                style: const TextStyle(
                    fontSize: 13, color: SAC.txtPrimary),
                decoration: sahaFieldDeco(
                    'Açıklama (opsiyonel)', Icons.notes_outlined),
              ),
              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: SAC.warningAmber,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  icon: const Icon(Icons.send_rounded, size: 17),
                  label: const Text("İHTİYACI BİLDİR",
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.3)),
                  onPressed: _ihtiyaciBildir,
                ),
              ),
            ]),
      ),
    );
  }

  Widget _adimBasligi(String no, String baslik) {
    return Row(children: [
      Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(
            color: SAC.navyMid,
            borderRadius: BorderRadius.circular(11)),
        child: Center(
            child: Text(no,
                style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: Colors.white))),
      ),
      const SizedBox(width: 8),
      Text(baslik,
          style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: SAC.txtPrimary)),
    ]);
  }

  Widget _buildKategoriSecici() {
    final Map<String, IconData> kategoriIkon = {
      'Barınma': Icons.home_outlined,
      'Yiyecek': Icons.restaurant_outlined,
      'Giysi':   Icons.checkroom_outlined,
      'Hijyen':  Icons.clean_hands_outlined,
      'İlaç':    Icons.medical_services_outlined,
      'Diğer':   Icons.more_horiz_outlined,
    };
    final Map<String, Color> kategoriRenk = {
      'Barınma': const Color(0xFF7B1FA2),
      'Yiyecek': SAC.warningAmber,
      'Giysi':   const Color(0xFF1565C0),
      'Hijyen':  SAC.safeGreen,
      'İlaç':    SAC.alertRed,
      'Diğer':   SAC.txtSecond,
    };
    return Wrap(
      spacing: 7,
      runSpacing: 7,
      children: IhtiyacListesi.kategoriler.keys.map((kat) {
        final sel = _secilenKategori == kat;
        final renk = kategoriRenk[kat] ?? SAC.steel;
        return GestureDetector(
          onTap: () => _kategoriDegistir(kat),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: sel ? renk : SAC.bgPrimary,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                  color: sel ? renk : SAC.border,
                  width: sel ? 0 : 1),
              boxShadow: sel
                  ? [
                      BoxShadow(
                        color: Color.fromRGBO(
                            renk.red, renk.green, renk.blue, 0.3),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      )
                    ]
                  : [],
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(
                  kategoriIkon[kat] ?? Icons.category_outlined,
                  size: 14,
                  color: sel ? Colors.white : SAC.txtMuted),
              const SizedBox(width: 5),
              Text(kat,
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: sel ? Colors.white : SAC.txtPrimary)),
            ]),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildUrunSecici() {
    if (_secilenKategori == 'Diğer' || _secilenKategori == 'İlaç') {
      return TextField(
        controller: _ozelUrunController,
        style: const TextStyle(fontSize: 13, color: SAC.txtPrimary),
        decoration:
            sahaFieldDeco('İhtiyaç türü yazın', Icons.edit_outlined),
        onChanged: (_) => setState(() {}),
      );
    }

    final urunler = _filtreliUrunler;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      TextField(
        style: const TextStyle(fontSize: 13, color: SAC.txtPrimary),
        decoration: InputDecoration(
          hintText: 'İhtiyaç ara...',
          hintStyle:
              const TextStyle(fontSize: 13, color: SAC.txtMuted),
          prefixIcon: const Icon(Icons.search,
              size: 18, color: SAC.txtMuted),
          suffixIcon: _urunArama.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear,
                      size: 16, color: SAC.txtMuted),
                  onPressed: () => setState(() => _urunArama = ''),
                )
              : null,
          filled: true,
          fillColor: SAC.bgPrimary,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: SAC.border)),
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: SAC.border)),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide:
                  const BorderSide(color: SAC.steel, width: 1.5)),
        ),
        onChanged: (v) => setState(() => _urunArama = v),
      ),
      const SizedBox(height: 8),
      if (_secilenUrun != null) ...[
        Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Color.fromRGBO(39, 174, 96, 0.08),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
                color: Color.fromRGBO(39, 174, 96, 0.3)),
          ),
          child: Row(children: [
            const Icon(Icons.check_circle_rounded,
                size: 14, color: SAC.safeGreen),
            const SizedBox(width: 8),
            Expanded(
                child: Text(_secilenUrun!,
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: SAC.safeGreen))),
            GestureDetector(
              onTap: () => setState(() => _secilenUrun = null),
              child: const Icon(Icons.close,
                  size: 14, color: SAC.safeGreen),
            ),
          ]),
        ),
        const SizedBox(height: 8),
      ],
      Container(
        decoration: BoxDecoration(
          border: Border.all(color: SAC.border),
          borderRadius: BorderRadius.circular(10),
          color: SAC.bgCard,
        ),
        constraints: const BoxConstraints(maxHeight: 200),
        child: urunler.isEmpty
            ? Padding(
                padding: const EdgeInsets.all(16),
                child: Center(
                    child: Text(
                        '"$_urunArama" için ürün bulunamadı.',
                        style: const TextStyle(
                            fontSize: 12,
                            color: SAC.txtMuted))),
              )
            : ListView.separated(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                itemCount: urunler.length,
                separatorBuilder: (_, __) =>
                    const Divider(height: 1, color: SAC.border),
                itemBuilder: (context, i) {
                  final urun = urunler[i];
                  final sel = _secilenUrun == urun;
                  final bozulabilir =
                      IhtiyacListesi.bozulabilirler.contains(urun);
                  return GestureDetector(
                    onTap: () => _urunSec(urun),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      color: sel
                          ? Color.fromRGBO(27, 58, 92, 0.06)
                          : Colors.transparent,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 11),
                      child: Row(children: [
                        Icon(
                          sel
                              ? Icons.check_circle_rounded
                              : Icons.radio_button_unchecked_rounded,
                          size: 16,
                          color: sel ? SAC.navyMid : SAC.txtMuted,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                            child: Text(urun,
                                style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: sel
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: sel
                                        ? SAC.navyMid
                                        : SAC.txtPrimary))),
                        if (bozulabilir)
                          const Icon(Icons.ac_unit_rounded,
                              size: 14, color: SAC.coldChain),
                      ]),
                    ),
                  );
                },
              ),
      ),
      const SizedBox(height: 4),
      Row(children: [
        const Icon(Icons.info_outline,
            size: 11, color: SAC.txtMuted),
        const SizedBox(width: 4),
        Text('${urunler.length} seçenek',
            style:
                const TextStyle(fontSize: 11, color: SAC.txtMuted)),
        if (IhtiyacListesi.bozulabilirler.any((b) =>
            (IhtiyacListesi.kategoriler[_secilenKategori] ?? [])
                .contains(b))) ...[
          const SizedBox(width: 10),
          const Icon(Icons.ac_unit_rounded,
              size: 11, color: SAC.coldChain),
          const SizedBox(width: 3),
          const Text('soğuk zincir gerektirir',
              style: TextStyle(
                  fontSize: 11, color: SAC.coldChain)),
        ],
      ]),
    ]);
  }
}
