import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'app_theme.dart';
import 'shared_widgets.dart';

class YoneticiDepoOneriSayfasi extends StatefulWidget {
  final String talepId;
  final Map<String, dynamic> talepData;

  const YoneticiDepoOneriSayfasi({
    super.key,
    required this.talepId,
    required this.talepData,
  });

  @override
  State<YoneticiDepoOneriSayfasi> createState() =>
      _YoneticiDepoOneriSayfasiState();
}

class _YoneticiDepoOneriSayfasiState extends State<YoneticiDepoOneriSayfasi> {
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
    final snapshot =
        await FirebaseFirestore.instance.collection('warehouses').get();
    final bozulabilir =
        widget.talepData['bozulabilirGerekli'] as bool? ?? false;
    final kategori =
        widget.talepData['ihtiyacTuru'] as String? ?? 'Diğer';

    double refLat = 38.9637;
    double refLng = 35.2433;
    if (widget.talepData.containsKey('konum') &&
        widget.talepData['konum'] is GeoPoint) {
      final GeoPoint konum = widget.talepData['konum'];
      refLat = konum.latitude;
      refLng = konum.longitude;
    }

    List<Map<String, dynamic>> depoListesi = [];

    for (final doc in snapshot.docs) {
      final data = doc.data();
      final kapasite = (data['kapasite'] as num).toDouble();
      final doluluk = data.containsKey('doluluk')
          ? (data['doluluk'] as num).toDouble()
          : 0.0;
      final bosAlan = kapasite - doluluk;
      final dolulukOrani = kapasite > 0 ? (doluluk / kapasite) : 0.0;
      final depoTipi = data['depoTipi'] as String? ?? 'Genel/Kuru Gıda';
      final tamAd =
          "${data['il']} · ${data['ilce']} / ${data['depoAdi']}";

      if (bozulabilir && depoTipi != 'Soğuk Hava Deposu') continue;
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
        mesafe = _mesafeHesapla(
            refLat, refLng, konum.latitude, konum.longitude);
      }

      double tipSkoru = 0.7;
      if (kategori == 'İlaç' && depoTipi == 'Tıbbi Malzeme Deposu') {
        tipSkoru = 1.0;
      } else if (kategori == 'Çadır' && depoTipi == 'Çadır/Barınma Deposu') {
        tipSkoru = 1.0;
      } else if (kategori == 'Giysi' && depoTipi == 'Giysi & Eşya') {
        tipSkoru = 1.0;
      } else if (!bozulabilir && depoTipi == 'Genel/Kuru Gıda') {
        tipSkoru = 0.9;
      }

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

    depoListesi.sort(
        (a, b) => (b['skor'] as double).compareTo(a['skor'] as double));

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
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Row(children: [
          const Icon(Icons.local_shipping_outlined,
              color: Colors.white, size: 16),
          const SizedBox(width: 8),
          Expanded(
              child: Text('Talep "$_secilenDepoAd" deposuna yönlendirildi!')),
        ]),
        backgroundColor: AppColors.safeGreen,
        behavior: SnackBarBehavior.floating,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ));
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      appBar: AppBar(
        title: const Text("En Uygun Depo Önerisi",
            style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: Colors.white)),
        backgroundColor: AppColors.navyDeep,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Talep özeti
          Container(
            color: AppColors.navyDeep,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.navyMid.withOpacity(0.5),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0x33FFFFFF)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.talepData['ihtiyacTuru'] ?? '',
                    style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 17,
                        color: Colors.white),
                  ),
                  const SizedBox(height: 8),
                  Row(children: [
                    const Icon(Icons.place_outlined,
                        size: 13, color: Color(0xFF9DB8D0)),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(widget.talepData['bolge'] ?? '',
                          style: const TextStyle(
                              fontSize: 12, color: Color(0xFF9DB8D0))),
                    ),
                  ]),
                  const SizedBox(height: 4),
                  Row(children: [
                    const Icon(Icons.inventory_2_outlined,
                        size: 13, color: Color(0xFF9DB8D0)),
                    const SizedBox(width: 5),
                    Text("${widget.talepData['miktar']} adet",
                        style: const TextStyle(
                            fontSize: 12, color: Color(0xFF9DB8D0))),
                    if (widget.talepData['bozulabilirGerekli'] == true) ...[
                      const SizedBox(width: 10),
                      const Icon(Icons.ac_unit_rounded,
                          size: 12, color: AppColors.coldChain),
                      const SizedBox(width: 4),
                      const Text("Soğuk muhafaza gerekli",
                          style: TextStyle(
                              fontSize: 11,
                              color: AppColors.coldChain,
                              fontWeight: FontWeight.w600)),
                    ],
                  ]),
                ],
              ),
            ),
          ),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: const SectionLabel(
                text: "En yakın & Uygun Depolar",
                icon: Icons.auto_awesome_outlined),
          ),

          Expanded(
            child: _yukleniyor
                ? const Center(
                    child: CircularProgressIndicator(
                        color: AppColors.steelAccent))
                : _siraliDepolar.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.search_off,
                                size: 40, color: AppColors.textMuted),
                            const SizedBox(height: 12),
                            const Text("Uygun depo bulunamadı.",
                                style:
                                    TextStyle(color: AppColors.textSecondary)),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        itemCount: _siraliDepolar.length,
                        itemBuilder: (context, i) {
                          final depo = _siraliDepolar[i];
                          final isSelected = _secilenDepoId == depo['id'];
                          final isOneri = i == 0;
                          final dolulukOrani = depo['dolulukOrani'] as double;
                          final dolulukRenk = dolulukOrani < 0.6
                              ? AppColors.safeGreen
                              : dolulukOrani < 0.85
                                  ? AppColors.warningAmber
                                  : AppColors.alertRed;

                          return GestureDetector(
                            onTap: () => setState(() {
                              _secilenDepoId = depo['id'];
                              _secilenDepoAd = depo['tamAd'];
                            }),
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.navyMid.withOpacity(0.06)
                                    : AppColors.bgCard,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.navyMid
                                      : isOneri
                                          ? AppColors.safeGreen.withOpacity(0.4)
                                          : const Color(0xFFDDE4ED),
                                  width: isSelected ? 2 : 1,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(children: [
                                    Icon(
                                      isSelected
                                          ? Icons.check_circle_rounded
                                          : Icons.radio_button_unchecked_rounded,
                                      size: 16,
                                      color: isSelected
                                          ? AppColors.navyMid
                                          : AppColors.textMuted,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(depo['tamAd'],
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                            color: isSelected
                                                ? AppColors.navyMid
                                                : AppColors.textPrimary,
                                          )),
                                    ),
                                    if (isOneri)
                                      const StatusBadge(
                                          label: "En Yakın",
                                          color: AppColors.safeGreen,
                                          icon: Icons.star_rounded),
                                  ]),
                                  const SizedBox(height: 4),
                                  Padding(
                                    padding: const EdgeInsets.only(left: 24),
                                    child: Text(depo['depoTipi'],
                                        style: AppTextStyles.cardSubtitle),
                                  ),
                                  const SizedBox(height: 8),
                                  Padding(
                                    padding: const EdgeInsets.only(left: 24),
                                    child: Row(children: [
                                      Icon(Icons.inventory_outlined,
                                          size: 12, color: dolulukRenk),
                                      const SizedBox(width: 4),
                                      Text(
                                        "Boş: ${(depo['bosAlan'] as double).toStringAsFixed(0)} birim",
                                        style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: dolulukRenk),
                                      ),
                                      const SizedBox(width: 14),
                                      const Icon(Icons.location_on_outlined,
                                          size: 12, color: AppColors.textMuted),
                                      const SizedBox(width: 4),
                                      Text(
                                        "${(depo['mesafe'] as double).toStringAsFixed(0)} km",
                                        style: AppTextStyles.cardSubtitle,
                                      ),
                                      const Spacer(),
                                      Text(
                                        "Uygunluk: ${(depo['skor'] as double).toStringAsFixed(0)}/100",
                                        style: const TextStyle(
                                            fontSize: 10,
                                            color: AppColors.textMuted),
                                      ),
                                    ]),
                                  ),
                                  const SizedBox(height: 8),
                                  Padding(
                                    padding: const EdgeInsets.only(left: 24),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(3),
                                      child: LinearProgressIndicator(
                                        value: dolulukOrani,
                                        minHeight: 4,
                                        backgroundColor:
                                            const Color(0xFFEEF2F7),
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                                dolulukRenk),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
            decoration: const BoxDecoration(
              color: AppColors.bgCard,
              border: Border(top: BorderSide(color: Color(0xFFDDE4ED))),
            ),
            child: Row(children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                    side: const BorderSide(color: Color(0xFFDDE4ED)),
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: const Text("İptal",
                      style: TextStyle(color: AppColors.textSecondary)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _secilenDepoId == null
                        ? AppColors.textMuted
                        : AppColors.navyMid,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                    elevation: 0,
                  ),
                  icon: const Icon(Icons.local_shipping_outlined, size: 16),
                  label: const Text("Karşılanıyor Olarak İşaretle",
                      style: TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 12)),
                  onPressed:
                      _secilenDepoId == null ? null : _talebiKarsilaniyor,
                ),
              ),
            ]),
          ),
        ],
      ),
    );
  }
}
