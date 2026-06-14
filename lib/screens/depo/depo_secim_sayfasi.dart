import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'depo_colors.dart';
import 'depo_widgets.dart';

class DepoSecimSayfasi extends StatefulWidget {
  final Map<String, dynamic> urun;
  final String? gorevIl;
  final Map<String, Map<String, double>> ilKoordinatlari;

  const DepoSecimSayfasi({
    super.key,
    required this.urun,
    this.gorevIl,
    required this.ilKoordinatlari,
  });

  @override
  State<DepoSecimSayfasi> createState() => _DepoSecimSayfasiState();
}

class _DepoSecimSayfasiState extends State<DepoSecimSayfasi> {
  String? _secilenDepo;
  List<Map<String, dynamic>> _siraliDepolar = [];
  bool _yukleniyor = true;

  @override
  void initState() {
    super.initState();
    _depolariSirala();
  }

  double _mesafeHesapla(double lat1, double lng1, double lat2, double lng2) {
    final dLat2 = (lat2 - lat1).abs();
    final dLng2 = (lng2 - lng1).abs();
    return (dLat2 * 111) + (dLng2 * 111 * 0.7);
  }

  double _tipUyumSkoru(String kategori, bool bozulabilir, String depoTipi) {
    if (bozulabilir && depoTipi != 'Soğuk Hava Deposu') return 0.0;
    if (bozulabilir && depoTipi == 'Soğuk Hava Deposu') return 1.0;
    switch (kategori) {
      case 'İlaç':
        return depoTipi == 'Tıbbi Malzeme Deposu' ? 1.0 : 0.6;
      case 'Barınma':
        return depoTipi == 'Çadır/Barınma Deposu' ? 1.0 : 0.6;
      case 'Giysi':
        return depoTipi == 'Giysi & Eşya' ? 1.0 : 0.6;
      default:
        return depoTipi == 'Genel/Kuru Gıda' ? 1.0 : 0.7;
    }
  }

  Future<void> _depolariSirala() async {
    final snapshot =
        await FirebaseFirestore.instance.collection('warehouses').get();

    final urun = widget.urun;
    final bozulabilir = urun['bozulabilir'] as bool? ?? false;
    final kategori = urun['kategori'] as String? ?? 'Diğer';
    final urunHacim =
        urun.containsKey('hacim') ? (urun['hacim'] as num).toDouble() : 0.0;

    double refLat = 38.9637;
    double refLng = 35.2433;
    if (widget.gorevIl != null &&
        widget.ilKoordinatlari.containsKey(widget.gorevIl)) {
      refLat = widget.ilKoordinatlari[widget.gorevIl]!['lat']!;
      refLng = widget.ilKoordinatlari[widget.gorevIl]!['lng']!;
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
      final tamAd = "${data['il']} - ${data['ilce']} / ${data['depoAdi']}";

      if (bozulabilir && depoTipi != 'Soğuk Hava Deposu') continue;
      if (kategori == 'İlaç' || kategori == 'Tıbbi Malzeme') {
        if (depoTipi != 'Tıbbi Malzeme Deposu') continue;
      } else if (kategori == 'Barınma' || kategori == 'Çadır') {
        if (depoTipi != 'Çadır/Barınma Deposu') continue;
      } else if (kategori == 'Giysi') {
        if (depoTipi != 'Giysi & Eşya') continue;
      }
      if (urunHacim > 0 && bosAlan < urunHacim) continue;

      double mesafe = 999.0;
      if (data.containsKey('konum') && data['konum'] is GeoPoint) {
        final GeoPoint konum = data['konum'];
        mesafe = _mesafeHesapla(refLat, refLng, konum.latitude, konum.longitude);
      }

      final tipSkoru = _tipUyumSkoru(kategori, bozulabilir, depoTipi) * 40;
      final kapasiteSkoru = (1.0 - dolulukOrani).clamp(0.0, 1.0) * 30;
      final mesafeSkoru = (1.0 - (mesafe / 2000.0).clamp(0.0, 1.0)) * 30;
      final toplamSkor = tipSkoru + kapasiteSkoru + mesafeSkoru;

      depoListesi.add({
        'id': doc.id,
        'tamAd': tamAd,
        'depoTipi': depoTipi,
        'kapasite': kapasite,
        'doluluk': doluluk,
        'bosAlan': bosAlan,
        'dolulukOrani': dolulukOrani,
        'mesafe': mesafe,
        'skor': toplamSkor,
        'data': data,
      });
    }

    depoListesi.sort((a, b) => (b['skor'] as double).compareTo(a['skor'] as double));

    if (mounted) {
      setState(() {
        _siraliDepolar = depoListesi;
        _yukleniyor = false;
        if (depoListesi.isNotEmpty) {
          _secilenDepo = depoListesi.first['tamAd'];
        }
      });
    }
  }

  Color _dolulukRengi(double oran) {
    if (oran < 0.6) return AppColors.safeGreen;
    if (oran < 0.85) return AppColors.warningAmber;
    return AppColors.alertRed;
  }

  @override
  Widget build(BuildContext context) {
    final urun = widget.urun;
    final bozulabilir = urun['bozulabilir'] as bool? ?? false;

    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      appBar: AppBar(
        title: const Text("Hedef Depo Seçimi",
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Colors.white)),
        backgroundColor: AppColors.navyDeep,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(children: [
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
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(urun['urunAdi'],
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17, color: Colors.white)),
              const SizedBox(height: 8),
              Row(children: [
                const Icon(Icons.inventory_2_outlined, size: 13, color: Color(0xFF9DB8D0)),
                const SizedBox(width: 5),
                Text(
                  "${urun['miktar']} adet"
                  "${urun.containsKey('ambalaj') ? ' · ${urun['ambalaj']}' : ''}"
                  "${urun.containsKey('hacim') ? ' · ${(urun['hacim'] as num).toStringAsFixed(1)} birim' : ''}",
                  style: const TextStyle(fontSize: 12, color: Color(0xFF9DB8D0)),
                ),
              ]),
              if (bozulabilir) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.coldChain.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AppColors.coldChain.withOpacity(0.4)),
                  ),
                  child: const Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.ac_unit_rounded, size: 12, color: AppColors.coldChain),
                    SizedBox(width: 5),
                    Text("Soğuk hava deposu gerektirir",
                        style: TextStyle(fontSize: 11, color: AppColors.coldChain, fontWeight: FontWeight.w600)),
                  ]),
                ),
              ],
            ]),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: AppSectionLabel(text: "Akıllı Depo Önerileri", icon: Icons.auto_awesome_outlined),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 16, bottom: 8),
          child: Row(children: const [
            Icon(Icons.info_outline, size: 11, color: AppColors.textMuted),
            SizedBox(width: 4),
            Text("Uyum · Kapasite · Mesafeye göre sıralandı", style: AppText.dataSmall),
          ]),
        ),
        Expanded(
          child: _yukleniyor
              ? const Center(child: CircularProgressIndicator(color: AppColors.steelAccent))
              : _siraliDepolar.isEmpty
                  ? Center(
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        const Icon(Icons.search_off, size: 40, color: AppColors.textMuted),
                        const SizedBox(height: 12),
                        Text(
                          bozulabilir ? "Uygun soğuk hava deposu bulunamadı." : "Uygun depo bulunamadı.",
                          style: const TextStyle(color: AppColors.textSecondary),
                        ),
                      ]),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      itemCount: _siraliDepolar.length,
                      itemBuilder: (context, i) {
                        final depo = _siraliDepolar[i];
                        final isSelected = _secilenDepo == depo['tamAd'];
                        final isOneri = i == 0;
                        final dolulukOrani = depo['dolulukOrani'] as double;
                        final bosAlan = depo['bosAlan'] as double;
                        final kapasite = depo['kapasite'] as double;
                        final mesafe = depo['mesafe'] as double;
                        final skor = depo['skor'] as double;
                        final dolulukRenk = _dolulukRengi(dolulukOrani);

                        return GestureDetector(
                          onTap: () => setState(() => _secilenDepo = depo['tamAd']),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isSelected ? AppColors.navyMid.withOpacity(0.06) : AppColors.bgCard,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isSelected ? AppColors.navyMid : isOneri ? AppColors.safeGreen.withOpacity(0.4) : AppColors.border,
                                width: isSelected ? 2 : 1,
                              ),
                            ),
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Row(children: [
                                Icon(
                                  isSelected ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                                  size: 16,
                                  color: isSelected ? AppColors.navyMid : AppColors.textMuted,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(depo['tamAd'],
                                      style: TextStyle(
                                        fontSize: 13, fontWeight: FontWeight.w700,
                                        color: isSelected ? AppColors.navyMid : AppColors.textPrimary,
                                      )),
                                ),
                                if (isOneri)
                                  const AppBadge(label: "Önerilen", color: AppColors.safeGreen, icon: Icons.star_rounded),
                              ]),
                              const SizedBox(height: 4),
                              Padding(
                                padding: const EdgeInsets.only(left: 24),
                                child: Text(depo['depoTipi'], style: AppText.cardSubtitle),
                              ),
                              const SizedBox(height: 8),
                              Padding(
                                padding: const EdgeInsets.only(left: 24),
                                child: Row(children: [
                                  Icon(Icons.inventory_outlined, size: 12, color: dolulukRenk),
                                  const SizedBox(width: 4),
                                  Text(
                                    "Boş: ${bosAlan.toStringAsFixed(0)} / ${kapasite.toStringAsFixed(0)} birim",
                                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: dolulukRenk),
                                  ),
                                  const SizedBox(width: 14),
                                  const Icon(Icons.location_on_outlined, size: 12, color: AppColors.textMuted),
                                  const SizedBox(width: 4),
                                  Text("${mesafe.toStringAsFixed(0)} km", style: AppText.cardSubtitle),
                                  const Spacer(),
                                  Text("${skor.toStringAsFixed(0)}/100",
                                      style: const TextStyle(fontSize: 10, color: AppColors.textMuted)),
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
                                    backgroundColor: const Color(0xFFEEF2F7),
                                    valueColor: AlwaysStoppedAnimation<Color>(dolulukRenk),
                                  ),
                                ),
                              ),
                            ]),
                          ),
                        );
                      },
                    ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
          decoration: const BoxDecoration(
            color: AppColors.bgCard,
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: Row(children: [
            Expanded(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  side: const BorderSide(color: AppColors.border),
                ),
                onPressed: () => Navigator.pop(context),
                child: const Text("İptal", style: TextStyle(color: AppColors.textSecondary)),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _secilenDepo == null ? AppColors.textMuted : AppColors.navyMid,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  elevation: 0,
                ),
                icon: const Icon(Icons.check_circle_outline, size: 16),
                label: const Text("Depoya Aktar",
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                onPressed: _secilenDepo == null ? null : () => Navigator.pop(context, _secilenDepo),
              ),
            ),
          ]),
        ),
      ]),
    );
  }
}
