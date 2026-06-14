import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'depo/depo_colors.dart';
import 'depo/depo_widgets.dart';
import 'depo/depo_secim_sayfasi.dart';
import 'depo/stok_karsilama_sayfasi.dart';

class DepoSorumlusuScreen extends StatefulWidget {
  const DepoSorumlusuScreen({super.key});

  @override
  State<DepoSorumlusuScreen> createState() => _DepoSorumlusuScreenState();
}

class _DepoSorumlusuScreenState extends State<DepoSorumlusuScreen> {
  final String currentUid = FirebaseAuth.instance.currentUser!.uid;
  String? _gorevIl;
  bool _ilYuklendi = false;

  String _stokArama = '';
  String _stokDepoFiltresi = 'Tümü';
  final TextEditingController _aramaController = TextEditingController();

  static const Map<String, Map<String, double>> ilKoordinatlari = {
    'ADANA': {'lat': 37.0000, 'lng': 35.3213},
    'ADIYAMAN': {'lat': 37.7648, 'lng': 38.2786},
    'AFYONKARAHİSAR': {'lat': 38.7507, 'lng': 30.5567},
    'AĞRI': {'lat': 39.7191, 'lng': 43.0503},
    'ANKARA': {'lat': 39.9334, 'lng': 32.8597},
    'ANTALYA': {'lat': 36.8969, 'lng': 30.7133},
    'BURSA': {'lat': 40.1826, 'lng': 29.0665},
    'DENİZLİ': {'lat': 37.7765, 'lng': 29.0864},
    'DİYARBAKIR': {'lat': 37.9144, 'lng': 40.2306},
    'EDİRNE': {'lat': 41.6818, 'lng': 26.5623},
    'ELAZIĞ': {'lat': 38.6810, 'lng': 39.2264},
    'ERZİNCAN': {'lat': 39.7500, 'lng': 39.5000},
    'ERZURUM': {'lat': 39.9000, 'lng': 41.2700},
    'ESKİŞEHİR': {'lat': 39.7767, 'lng': 30.5206},
    'GAZİANTEP': {'lat': 37.0662, 'lng': 37.3833},
    'GİRESUN': {'lat': 40.9128, 'lng': 38.3895},
    'HATAY': {'lat': 36.4018, 'lng': 36.3498},
    'ISPARTA': {'lat': 37.7648, 'lng': 30.5566},
    'İSTANBUL': {'lat': 41.0082, 'lng': 28.9784},
    'İZMİR': {'lat': 38.4192, 'lng': 27.1287},
    'KAHRAMANMARAŞ': {'lat': 37.5858, 'lng': 36.9371},
    'KARAMAN': {'lat': 37.1759, 'lng': 33.2287},
    'KARS': {'lat': 40.6013, 'lng': 43.0975},
    'KAYSERİ': {'lat': 38.7205, 'lng': 35.4826},
    'KOCAELİ': {'lat': 40.8533, 'lng': 29.8815},
    'KONYA': {'lat': 37.8746, 'lng': 32.4932},
    'MALATYA': {'lat': 38.3552, 'lng': 38.3095},
    'MANİSA': {'lat': 38.6191, 'lng': 27.4289},
    'MARDİN': {'lat': 37.3212, 'lng': 40.7245},
    'MERSİN': {'lat': 36.8000, 'lng': 34.6333},
    'MUĞLA': {'lat': 37.2153, 'lng': 28.3636},
    'MUŞ': {'lat': 38.7432, 'lng': 41.4934},
    'NEVŞEHİR': {'lat': 38.6939, 'lng': 34.6857},
    'ORDU': {'lat': 40.9862, 'lng': 37.8797},
    'RİZE': {'lat': 41.0201, 'lng': 40.5234},
    'SAKARYA': {'lat': 40.7569, 'lng': 30.3781},
    'SAMSUN': {'lat': 41.2867, 'lng': 36.3300},
    'SİVAS': {'lat': 39.7477, 'lng': 37.0179},
    'ŞANLIURFA': {'lat': 37.1591, 'lng': 38.7969},
    'ŞIRNAK': {'lat': 37.5164, 'lng': 42.4611},
    'TEKİRDAĞ': {'lat': 40.9781, 'lng': 27.5115},
    'TRABZON': {'lat': 41.0015, 'lng': 39.7178},
    'TUNCELİ': {'lat': 39.1079, 'lng': 39.5481},
    'VAN': {'lat': 38.5010, 'lng': 43.4000},
    'YOZGAT': {'lat': 39.8181, 'lng': 34.8147},
    'ZONGULDAK': {'lat': 41.4564, 'lng': 31.7987},
  };

  @override
  void initState() {
    super.initState();
    _gorevIliniYukle();
  }

  @override
  void dispose() {
    _aramaController.dispose();
    super.dispose();
  }

  Future<void> _gorevIliniYukle() async {
    final doc = await FirebaseFirestore.instance.collection('users').doc(currentUid).get();
    if (doc.exists && doc.data()!.containsKey('gorevIl')) {
      setState(() { _gorevIl = doc['gorevIl']; _ilYuklendi = true; });
    } else {
      setState(() => _ilYuklendi = true);
      if (mounted) _ilSecimDialogGoster();
    }
  }

  void _ilSecimDialogGoster() {
    String? seciliIl = _gorevIl;
    showDialog(
      context: context,
      barrierDismissible: _gorevIl != null,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) => Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          backgroundColor: AppColors.bgCard,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: AppColors.steelAccent.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                  child: const Icon(Icons.location_city_outlined, color: AppColors.steelAccent, size: 18),
                ),
                const SizedBox(width: 10),
                const Text("Görev İlini Seç",
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
              ]),
              const SizedBox(height: 10),
              const Text("En yakın depoları önerebilmemiz için görev ilinizi seçin.",
                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: seciliIl,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                decoration: InputDecoration(
                  labelText: 'İl Seçin',
                  labelStyle: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                  prefixIcon: const Icon(Icons.location_on_outlined, color: AppColors.textMuted, size: 18),
                  filled: true, fillColor: AppColors.bgPrimary,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border)),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border)),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.steelAccent, width: 1.5)),
                ),
                dropdownColor: AppColors.bgCard,
                isExpanded: true,
                items: ilKoordinatlari.keys
                    .map((il) => DropdownMenuItem(value: il, child: Text(il, style: const TextStyle(fontSize: 13))))
                    .toList(),
                onChanged: (v) => setStateDialog(() => seciliIl = v),
              ),
              const SizedBox(height: 16),
              Row(children: [
                if (_gorevIl != null) ...[
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        side: const BorderSide(color: AppColors.border),
                      ),
                      onPressed: () => Navigator.pop(context),
                      child: const Text("İptal", style: TextStyle(color: AppColors.textSecondary)),
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: seciliIl == null ? AppColors.textMuted : AppColors.navyMid,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      elevation: 0,
                    ),
                    onPressed: seciliIl == null ? null : () async {
                      await FirebaseFirestore.instance.collection('users').doc(currentUid).update({'gorevIl': seciliIl});
                      setState(() {
                        _gorevIl = seciliIl;
                        _stokDepoFiltresi = 'Tümü';
                        _stokArama = '';
                        _aramaController.clear();
                      });
                      if (mounted) Navigator.pop(context);
                    },
                    child: const Text("Kaydet", style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                  ),
                ),
              ]),
            ]),
          ),
        ),
      ),
    );
  }

  Future<void> _doluluguGuncelle(String secilenDepoTamAd, double hacim) async {
    try {
      final parts = secilenDepoTamAd.split(' / ');
      if (parts.length < 2) return;
      final ilIlce = parts[0].trim();
      final depoAdi = parts[1].trim();
      final ilParts = ilIlce.split(' - ');
      if (ilParts.length < 2) return;
      final il = ilParts[0].trim();
      final ilce = ilParts[1].trim();
      final query = await FirebaseFirestore.instance.collection('warehouses')
          .where('il', isEqualTo: il).where('ilce', isEqualTo: ilce).where('depoAdi', isEqualTo: depoAdi).limit(1).get();
      if (query.docs.isNotEmpty) {
        final depoDoc = query.docs.first;
        final kapasite = (depoDoc['kapasite'] as num).toDouble();
        final mevcutDoluluk = depoDoc.data().containsKey('doluluk') ? (depoDoc['doluluk'] as num).toDouble() : 0.0;
        final yeniDoluluk = (mevcutDoluluk + hacim).clamp(0.0, kapasite);
        await FirebaseFirestore.instance.collection('warehouses').doc(depoDoc.id).update({'doluluk': yeniDoluluk});
      }
    } catch (e) { debugPrint("Doluluk güncelleme hatası: $e"); }
  }

  Future<void> _urunuDepoyaYonlendir(
    String aracId, Map<String, dynamic> urun, List<dynamic> tumUrunler, String secilenDepoTamAd,
  ) async {
    try {
      String urunAdi = urun['urunAdi'].toString().trim().toUpperCase();
      final double urunHacim = urun.containsKey('hacim') ? (urun['hacim'] as num).toDouble() : 0.0;
      final parts = secilenDepoTamAd.split(' / ');
      final ilIlce = parts.isNotEmpty ? parts[0].trim() : '';
      final depoAdi = parts.length > 1 ? parts[1].trim() : '';
      final ilParts = ilIlce.split(' - ');
      final il = ilParts.isNotEmpty ? ilParts[0].trim() : '';
      final ilce = ilParts.length > 1 ? ilParts[1].trim() : '';
      String warehouseId = 'bilinmiyor';
      final warehouseQuery = await FirebaseFirestore.instance.collection('warehouses')
          .where('il', isEqualTo: il).where('ilce', isEqualTo: ilce).where('depoAdi', isEqualTo: depoAdi).limit(1).get();
      if (warehouseQuery.docs.isNotEmpty) { warehouseId = warehouseQuery.docs.first.id; }
      final stokDocId = urunAdi.replaceAll(' ', '_').replaceAll(RegExp(r'[^\w\u00C0-\u017F]'), '');
      await FirebaseFirestore.instance.collection('warehouses').doc(warehouseId).collection('stoklar').doc(stokDocId).set({
        'urunAdi': urun['urunAdi'], 'kategori': urun['kategori'], 'bozulabilir': urun['bozulabilir'],
        'ambalaj': urun.containsKey('ambalaj') ? urun['ambalaj'] : 'Belirtilmemiş',
        'hacim': urunHacim, 'bulunduguDepo': secilenDepoTamAd, 'warehouseId': warehouseId,
        'miktar': FieldValue.increment(urun['miktar']),
      }, SetOptions(merge: true));
      await _doluluguGuncelle(secilenDepoTamAd, urunHacim);
      List<dynamic> guncelUrunler = List.from(tumUrunler);
      guncelUrunler.removeWhere((u) => u['urunAdi'] == urun['urunAdi'] && u['miktar'] == urun['miktar']);
      if (guncelUrunler.isEmpty) {
        await FirebaseFirestore.instance.collection('vehicles_shipments').doc(aracId).update({
          'durum': 'Teslim Alındı', 'urunler': [], 'teslimAlanDepoId': currentUid, 'teslimTarihi': FieldValue.serverTimestamp(),
        });
      } else {
        await FirebaseFirestore.instance.collection('vehicles_shipments').doc(aracId).update({'urunler': guncelUrunler});
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Row(children: [
            const Icon(Icons.check_circle_outline, color: Colors.white, size: 16),
            const SizedBox(width: 8),
            Expanded(child: Text("${urun['urunAdi']} → $secilenDepoTamAd deposuna aktarıldı.")),
          ]),
          backgroundColor: AppColors.safeGreen,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ));
      }
    } catch (e) { debugPrint("Yönlendirme hatası: $e"); }
  }

  Future<void> _depoSecimEkraniAc(String aracId, Map<String, dynamic> urun, List<dynamic> tumUrunler) async {
    final secilenDepo = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (context) => DepoSecimSayfasi(
        urun: urun, gorevIl: _gorevIl, ilKoordinatlari: _DepoSorumlusuScreenState.ilKoordinatlari,
      )),
    );
    if (secilenDepo != null) { await _urunuDepoyaYonlendir(aracId, urun, tumUrunler, secilenDepo); }
  }

  Future<List<String>> _gorevIlDepoIdleriniGetir() async {
    if (_gorevIl == null) return [];
    final query = await FirebaseFirestore.instance.collection('warehouses').where('il', isEqualTo: _gorevIl).get();
    return query.docs.map((doc) => doc.id).toList();
  }

  Future<void> _stokKarsilamaAc(String talepId, Map<String, dynamic> talepData) async {
    await Navigator.push(context, MaterialPageRoute(
      builder: (context) => StokKarsilamaSayfasi(talepId: talepId, talepData: talepData, currentUid: currentUid),
    ));
  }

  Future<void> _talepTamamla(String talepId, Map<String, dynamic> talepData) async {
    try {
      await FirebaseFirestore.instance.collection('ihtiyac_talepleri').doc(talepId).update({
        'durum': 'Tamamlandı',
        'tamamlanmaTarihi': FieldValue.serverTimestamp(),
        'tamamlayanDepoSorumlusuId': currentUid,
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: const Row(children: [
            Icon(Icons.check_circle_outline, color: Colors.white, size: 16),
            SizedBox(width: 8),
            Text("Talep başarıyla tamamlandı."),
          ]),
          backgroundColor: AppColors.safeGreen,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ));
      }
    } catch (e) { debugPrint("Talep tamamlama hatası: $e"); }
  }

  @override
  Widget build(BuildContext context) {
    if (!_ilYuklendi) {
      return const Scaffold(
        backgroundColor: AppColors.bgPrimary,
        body: Center(child: CircularProgressIndicator(color: AppColors.steelAccent)),
      );
    }
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: AppColors.bgPrimary,
        appBar: AppBar(
          flexibleSpace: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.navyDeep, AppColors.navyMid, Color(0xFF1F4E79)],
                begin: Alignment.topLeft, end: Alignment.bottomRight,
              ),
            ),
          ),
          title: Row(children: [
            Container(
              width: 8, height: 8,
              decoration: BoxDecoration(
                color: AppColors.safeGreen, shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: AppColors.safeGreen.withOpacity(0.6), blurRadius: 6, spreadRadius: 2)],
              ),
            ),
            const SizedBox(width: 10),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text("DEPO YÖNETİMİ", style: AppText.appTitle),
              Text(
                _gorevIl != null ? "GÖREV İLİ: $_gorevIl" : "DEPO SORUMLUSU PANELİ",
                style: AppText.appSubtitle,
              ),
            ]),
          ]),
          backgroundColor: Colors.transparent,
          elevation: 0,
          toolbarHeight: 56,
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(52),
            child: Container(
              decoration: const BoxDecoration(border: Border(top: BorderSide(color: Color(0x22FFFFFF), width: 1))),
              child: TabBar(
                labelColor: Colors.white,
                unselectedLabelColor: const Color(0xFF6A8FAD),
                indicatorColor: AppColors.steelAccent,
                indicatorWeight: 2.5,
                indicatorSize: TabBarIndicatorSize.label,
                labelStyle: AppText.tabLabel,
                unselectedLabelStyle: AppText.tabLabel,
                tabs: const [
                  Tab(icon: Icon(Icons.local_shipping_outlined, size: 18), text: "Gelen Araçlar"),
                  Tab(icon: Icon(Icons.inventory_2_outlined, size: 18), text: "Güncel Stoklar"),
                  Tab(icon: Icon(Icons.pending_actions_outlined, size: 18), text: "Bekleyen Talepler"),
                ],
              ),
            ),
          ),
          actions: [
            Center(
              child: Container(
                width: 34, height: 34,
                decoration: BoxDecoration(border: Border.all(color: const Color(0x33FFFFFF)), borderRadius: BorderRadius.circular(8)),
                child: IconButton(
                  icon: const Icon(Icons.location_city_outlined, color: Colors.white, size: 17),
                  tooltip: "Görev ilini değiştir",
                  onPressed: _ilSecimDialogGoster,
                  padding: EdgeInsets.zero, constraints: const BoxConstraints(),
                ),
              ),
            ),
            const SizedBox(width: 6),
            Center(
              child: Container(
                width: 34, height: 34,
                margin: const EdgeInsets.only(right: 10),
                decoration: BoxDecoration(border: Border.all(color: const Color(0x33FFFFFF)), borderRadius: BorderRadius.circular(8)),
                child: IconButton(
                  icon: const Icon(Icons.logout_outlined, color: Colors.white, size: 17),
                  onPressed: () async => await FirebaseAuth.instance.signOut(),
                  padding: EdgeInsets.zero, constraints: const BoxConstraints(),
                ),
              ),
            ),
          ],
        ),
        body: TabBarView(children: [
          _buildGelenAraclar(),
          _buildGuncelStoklar(),
          _buildBekleyenTalepler(),
        ]),
      ),
    );
  }

  Widget _buildGelenAraclar() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('vehicles_shipments').where('durum', isEqualTo: 'Yolda').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: AppColors.steelAccent));
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: AppColors.bgCard, shape: BoxShape.circle, border: Border.all(color: AppColors.border)),
              child: const Icon(Icons.local_shipping_outlined, size: 40, color: AppColors.textMuted),
            ),
            const SizedBox(height: 16),
            const Text("Şu an yolda araç yok.", style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
            const SizedBox(height: 6),
            const Text("Gelen araçlar burada görünecek.", style: AppText.dataSmall),
          ]));
        }
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
          itemCount: snapshot.data!.docs.length,
          itemBuilder: (context, index) {
            final arac = snapshot.data!.docs[index];
            final aracData = arac.data() as Map<String, dynamic>;
            final List<dynamic> urunler = arac['urunler'];
            final toplamHacim = aracData.containsKey('toplamHacim') ? (aracData['toplamHacim'] as num).toDouble() : 0.0;
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: AppColors.bgCard, borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 2))],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Theme(
                  data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    initiallyExpanded: true,
                    tilePadding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
                    childrenPadding: EdgeInsets.zero,
                    leading: Container(
                      width: 42, height: 42,
                      decoration: BoxDecoration(color: AppColors.steelAccent.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                      child: const Icon(Icons.airport_shuttle_outlined, color: AppColors.steelAccent, size: 20),
                    ),
                    title: Row(children: [
                      Text(aracData['plaka'] ?? '', style: AppText.cardTitle.copyWith(fontSize: 15)),
                      const SizedBox(width: 8),
                      if (aracData.containsKey('aracTipi'))
                        AppBadge(label: aracData['aracTipi'], color: AppColors.steelAccent),
                    ]),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4, bottom: 8),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        if (aracData.containsKey('cikisIl') && aracData['cikisIl'] != null)
                          Row(children: [
                            const Icon(Icons.pin_drop_outlined, size: 12, color: AppColors.safeGreen),
                            const SizedBox(width: 4),
                            Text(
                              "${aracData['cikisIl']}${aracData.containsKey('cikisIlce') && aracData['cikisIlce'].toString().isNotEmpty ? ' / ${aracData['cikisIlce']}' : ''}",
                              style: const TextStyle(fontSize: 12, color: AppColors.safeGreen, fontWeight: FontWeight.w600),
                            ),
                          ]),
                        const SizedBox(height: 2),
                        Row(children: [
                          const Icon(Icons.person_outline, size: 12, color: AppColors.textMuted),
                          const SizedBox(width: 4),
                          Text(aracData.containsKey('soforAdi') ? aracData['soforAdi'] : aracData['soforBilgi'] ?? '', style: AppText.cardSubtitle),
                        ]),
                        if (aracData.containsKey('soforTelefon') && aracData['soforTelefon'].toString().isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Row(children: [
                            const Icon(Icons.phone_outlined, size: 12, color: AppColors.textMuted),
                            const SizedBox(width: 4),
                            Text(aracData['soforTelefon'], style: AppText.cardSubtitle),
                          ]),
                        ],
                        if (toplamHacim > 0) ...[
                          const SizedBox(height: 5),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(color: AppColors.steelAccent.withOpacity(0.08), borderRadius: BorderRadius.circular(6)),
                            child: Row(mainAxisSize: MainAxisSize.min, children: [
                              const Icon(Icons.inventory_2_outlined, size: 12, color: AppColors.steelAccent),
                              const SizedBox(width: 5),
                              Text(
                                "${urunler.length} ürün · ${toplamHacim.toStringAsFixed(1)} birim toplam yük",
                                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.steelAccent),
                              ),
                            ]),
                          ),
                        ],
                      ]),
                    ),
                    children: [
                      const Divider(height: 1, color: Color(0xFFEEF2F7)),
                      ...urunler.map((u) {
                        final urunMap = u as Map<String, dynamic>;
                        final bozulabilir = urunMap['bozulabilir'] as bool? ?? false;
                        final hacim = urunMap.containsKey('hacim') ? (urunMap['hacim'] as num).toDouble() : 0.0;
                        final urunRenk = bozulabilir ? AppColors.coldChain : AppColors.general;
                        return Container(
                          color: AppColors.bgPrimary,
                          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                          child: Row(children: [
                            Container(
                              width: 38, height: 38,
                              decoration: BoxDecoration(color: urunRenk.withOpacity(0.1), borderRadius: BorderRadius.circular(9)),
                              child: Icon(bozulabilir ? Icons.ac_unit_rounded : Icons.inventory_2_outlined, size: 18, color: urunRenk),
                            ),
                            const SizedBox(width: 10),
                            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(urunMap['urunAdi'], style: AppText.cardTitle.copyWith(fontSize: 13)),
                              Text(
                                "${urunMap['kategori']} · ${urunMap['miktar']} adet${urunMap.containsKey('ambalaj') ? ' · ${urunMap['ambalaj']}' : ''}",
                                style: AppText.cardSubtitle,
                              ),
                              if (hacim > 0)
                                Text("${hacim.toStringAsFixed(1)} birim",
                                    style: const TextStyle(fontSize: 11, color: AppColors.steelAccent)),
                            ])),
                            const SizedBox(width: 8),
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.safeGreen, foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)), elevation: 0,
                              ),
                              icon: const Icon(Icons.arrow_forward_rounded, size: 14),
                              label: const Text("Yönlendir", style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                              onPressed: () => _depoSecimEkraniAc(arac.id, urunMap, urunler),
                            ),
                          ]),
                        );
                      }).toList(),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildGuncelStoklar() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collectionGroup('stoklar').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: AppColors.steelAccent));
        }
        final ilPrefix = (_gorevIl ?? '').toUpperCase();
        final ilFiltreli = (snapshot.hasData ? snapshot.data!.docs : <QueryDocumentSnapshot>[]).where((doc) {
          final data = doc.data() as Map<String, dynamic>;
          final bulunduguDepo = (data['bulunduguDepo'] as String? ?? '').toUpperCase();
          return ilPrefix.isEmpty || bulunduguDepo.contains(ilPrefix);
        }).toList();

        if (ilFiltreli.isEmpty) {
          return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: AppColors.bgCard, shape: BoxShape.circle, border: Border.all(color: AppColors.border)),
              child: const Icon(Icons.inventory_2_outlined, size: 40, color: AppColors.textMuted),
            ),
            const SizedBox(height: 16),
            const Text("Bu ilde henüz stok kaydı yok.", style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
            const SizedBox(height: 6),
            if (_gorevIl != null) Text("Görev ili: $_gorevIl", style: AppText.dataSmall),
          ]));
        }

        final Map<String, Map<String, dynamic>> birlestirilmis = {};
        for (final doc in ilFiltreli) {
          final data = doc.data() as Map<String, dynamic>;
          final bulunduguDepoNorm = (data['bulunduguDepo'] as String? ?? '').trim().toUpperCase().replaceAll(RegExp(r'\s+'), ' ');
          final urunAdiNorm = (data['urunAdi'] as String? ?? '').trim().toUpperCase().replaceAll(RegExp(r'\s+'), ' ');
          final key = '$bulunduguDepoNorm|||$urunAdiNorm';
          if (birlestirilmis.containsKey(key)) {
            final mevcutMiktar = (birlestirilmis[key]!['miktar'] as num).toInt();
            final yeniMiktar = (data['miktar'] as num).toInt();
            birlestirilmis[key]!['miktar'] = mevcutMiktar + yeniMiktar;
          } else {
            birlestirilmis[key] = Map<String, dynamic>.from(data);
          }
        }

        final tumUrunler = birlestirilmis.values.toList();
        final filtrelenmis = tumUrunler.where((u) {
          final ad = (u['urunAdi'] as String? ?? '').toLowerCase();
          final depo = (u['bulunduguDepo'] as String? ?? '').toLowerCase();
          final aramaEslesiyor = _stokArama.isEmpty || ad.contains(_stokArama.toLowerCase()) || depo.contains(_stokArama.toLowerCase());
          final depoEslesiyor = _stokDepoFiltresi == 'Tümü' || (u['bulunduguDepo'] as String? ?? '').contains(_stokDepoFiltresi);
          return aramaEslesiyor && depoEslesiyor;
        }).toList();

        final Set<String> benzersizDepolar = {};
        for (final u in tumUrunler) {
          final depo = u['bulunduguDepo'] as String? ?? '';
          if (depo.isNotEmpty) {
            final parts = depo.split(' / ');
            if (parts.length > 1) benzersizDepolar.add(parts.last.trim());
          }
        }

        final toplamAdet = filtrelenmis.fold<int>(0, (sum, u) => sum + (u['miktar'] as num).toInt());

        return Column(children: [
          Container(
            color: AppColors.bgCard,
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                AppBadge(label: '${filtrelenmis.length} ürün çeşidi', color: AppColors.steelAccent, icon: Icons.inventory_2_outlined),
                const SizedBox(width: 8),
                AppBadge(label: '${benzersizDepolar.length} depo', color: AppColors.safeGreen, icon: Icons.warehouse_outlined),
                const Spacer(),
                Text('Toplam: $toplamAdet adet', style: AppText.dataSmall),
              ]),
              const SizedBox(height: 8),
              TextField(
                controller: _aramaController,
                onChanged: (v) => setState(() => _stokArama = v),
                style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
                decoration: InputDecoration(
                  hintText: 'Ürün veya depo ara...',
                  hintStyle: const TextStyle(fontSize: 13, color: AppColors.textMuted),
                  prefixIcon: const Icon(Icons.search, size: 18, color: AppColors.textMuted),
                  suffixIcon: _stokArama.isNotEmpty ? IconButton(
                    icon: const Icon(Icons.clear, size: 16, color: AppColors.textMuted),
                    onPressed: () { _aramaController.clear(); setState(() => _stokArama = ''); },
                  ) : null,
                  filled: true, fillColor: AppColors.bgPrimary,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.border)),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.border)),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.steelAccent, width: 1.5)),
                ),
              ),
              const SizedBox(height: 8),
              if (benzersizDepolar.isNotEmpty)
                SizedBox(
                  height: 30,
                  child: ListView(scrollDirection: Axis.horizontal, children: [
                    _buildDepoChip('Tümü'),
                    ...benzersizDepolar.map((d) => _buildDepoChip(d)),
                  ]),
                ),
              const SizedBox(height: 10),
            ]),
          ),
          const Divider(height: 1, color: AppColors.border),
          Expanded(
            child: filtrelenmis.isEmpty
                ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    const Icon(Icons.search_off, size: 36, color: AppColors.textMuted),
                    const SizedBox(height: 10),
                    Text(
                      _stokArama.isNotEmpty ? '"$_stokArama" için sonuç bulunamadı.' : 'Seçili depoda ürün bulunamadı.',
                      style: const TextStyle(color: AppColors.textSecondary),
                      textAlign: TextAlign.center,
                    ),
                  ]))
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 24),
                    itemCount: filtrelenmis.length,
                    itemBuilder: (context, index) {
                      final urunData = filtrelenmis[index];
                      final bozulabilir = urunData['bozulabilir'] as bool? ?? false;
                      final hacim = urunData.containsKey('hacim') ? (urunData['hacim'] as num).toDouble() : 0.0;
                      final renk = bozulabilir ? AppColors.coldChain : AppColors.general;
                      final miktar = (urunData['miktar'] as num).toInt();
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          color: AppColors.bgCard, borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border),
                          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 2))],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: IntrinsicHeight(
                            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                              Container(width: 4, color: renk),
                              Expanded(child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Row(children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(color: renk.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                                    child: Icon(bozulabilir ? Icons.ac_unit_rounded : Icons.category_outlined, size: 18, color: renk),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                    Text(urunData['urunAdi'], style: AppText.cardTitle),
                                    const SizedBox(height: 2),
                                    Row(children: [
                                      const Icon(Icons.warehouse_outlined, size: 11, color: AppColors.textMuted),
                                      const SizedBox(width: 3),
                                      Expanded(child: Text(urunData['bulunduguDepo'], style: AppText.cardSubtitle, overflow: TextOverflow.ellipsis)),
                                    ]),
                                    if (hacim > 0)
                                      Text("Hacim: ${hacim.toStringAsFixed(1)} birim", style: const TextStyle(fontSize: 11, color: AppColors.steelAccent)),
                                    if (urunData.containsKey('kategori') && urunData['kategori'] != null)
                                      Text(urunData['kategori'], style: AppText.dataSmall),
                                  ])),
                                  const SizedBox(width: 8),
                                  Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [
                                    Text('$miktar', style: TextStyle(fontSize: miktar >= 1000 ? 18 : 22, fontWeight: FontWeight.w800, color: AppColors.safeGreen)),
                                    const Text("adet", style: AppText.dataSmall),
                                  ]),
                                ]),
                              )),
                            ]),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ]);
      },
    );
  }

  Widget _buildDepoChip(String label) {
    final isSelected = _stokDepoFiltresi == label;
    return GestureDetector(
      onTap: () => setState(() => _stokDepoFiltresi = label),
      child: Container(
        margin: const EdgeInsets.only(right: 6),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.navyMid : AppColors.bgPrimary,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? AppColors.navyMid : AppColors.border),
        ),
        child: Text(label,
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : AppColors.textSecondary)),
      ),
    );
  }

  Widget _buildBekleyenTalepler() {
    if (_gorevIl == null) {
      return const Center(
        child: Text("Bekleyen talepleri görmek için\ngörev ili seçmeniz gerekiyor.",
            textAlign: TextAlign.center, style: TextStyle(color: AppColors.textSecondary)),
      );
    }
    return FutureBuilder<List<String>>(
      future: _gorevIlDepoIdleriniGetir(),
      builder: (context, depoSnapshot) {
        if (depoSnapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: AppColors.steelAccent));
        }
        final depoIdleri = depoSnapshot.data ?? [];
        if (depoIdleri.isEmpty) {
          return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: AppColors.bgCard, shape: BoxShape.circle, border: Border.all(color: AppColors.border)),
              child: const Icon(Icons.warehouse_outlined, size: 40, color: AppColors.textMuted),
            ),
            const SizedBox(height: 16),
            const Text("Bu ilde kayıtlı depo bulunamadı.", style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
            const SizedBox(height: 6),
            Text("Görev ili: $_gorevIl", style: AppText.dataSmall),
          ]));
        }
        return StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('ihtiyac_talepleri')
              .where('durum', isEqualTo: 'Karşılanıyor').where('atananDepoId', whereIn: depoIdleri).snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator(color: AppColors.steelAccent));
            }
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(color: AppColors.bgCard, shape: BoxShape.circle, border: Border.all(color: AppColors.border)),
                  child: const Icon(Icons.pending_actions_outlined, size: 40, color: AppColors.textMuted),
                ),
                const SizedBox(height: 16),
                const Text("Bekleyen talep yok.", style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                const SizedBox(height: 6),
                const Text("Yönetici atama yaptığında talepler burada görünür.", style: AppText.dataSmall, textAlign: TextAlign.center),
              ]));
            }
            return ListView.builder(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
              itemCount: snapshot.data!.docs.length,
              itemBuilder: (context, index) {
                final talep = snapshot.data!.docs[index];
                final talepData = talep.data() as Map<String, dynamic>;
                final aciliyet = talepData['aciliyetSeviyesi'] ?? 'Orta';
                final Color aciliyetRenk = aciliyet == 'Kritik' ? AppColors.alertRed
                    : aciliyet == 'Yüksek' ? AppColors.warningAmber
                    : aciliyet == 'Orta' ? AppColors.steelAccent : AppColors.safeGreen;
                final bozulabilir = talepData['bozulabilirGerekli'] as bool? ?? false;
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: AppColors.bgCard, borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 2))],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: IntrinsicHeight(
                      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        Container(width: 4, color: aciliyetRenk),
                        Expanded(child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Row(children: [
                              Expanded(child: Text(talepData['ihtiyacTuru'] ?? 'Belirtilmemiş', style: AppText.cardTitle.copyWith(fontSize: 15))),
                              AppBadge(label: aciliyet, color: aciliyetRenk),
                            ]),
                            const SizedBox(height: 8),
                            Row(children: [
                              const Icon(Icons.location_on_outlined, size: 13, color: AppColors.textMuted),
                              const SizedBox(width: 4),
                              Text("${talepData['il'] ?? ''} / ${talepData['ilce'] ?? ''} / ${talepData['mahalle'] ?? ''}", style: AppText.cardSubtitle),
                            ]),
                            const SizedBox(height: 4),
                            Row(children: [
                              const Icon(Icons.inventory_2_outlined, size: 13, color: AppColors.textMuted),
                              const SizedBox(width: 4),
                              Text("Miktar: ${talepData['miktar'] ?? '-'}", style: AppText.cardSubtitle),
                            ]),
                            if (bozulabilir) ...[
                              const SizedBox(height: 6),
                              Row(children: [
                                const Icon(Icons.ac_unit_rounded, size: 13, color: AppColors.coldChain),
                                const SizedBox(width: 4),
                                const Text("Soğuk zincir gerektirir",
                                    style: TextStyle(fontSize: 12, color: AppColors.coldChain, fontWeight: FontWeight.w600)),
                              ]),
                            ],
                            if (talepData['atananDepoAd'] != null) ...[
                              const SizedBox(height: 6),
                              Row(children: [
                                const Icon(Icons.warehouse_outlined, size: 13, color: AppColors.steelAccent),
                                const SizedBox(width: 4),
                                Expanded(child: Text("Atanan Depo: ${talepData['atananDepoAd']}",
                                    style: const TextStyle(fontSize: 12, color: AppColors.steelAccent, fontWeight: FontWeight.w600),
                                    overflow: TextOverflow.ellipsis)),
                              ]),
                            ],
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.navyMid, foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 11),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)), elevation: 0,
                                ),
                                icon: const Icon(Icons.inventory_2_outlined, size: 16),
                                label: const Text("Stoktan Karşıla", style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                                onPressed: () => _stokKarsilamaAc(talep.id, talepData),
                              ),
                            ),
                          ]),
                        )),
                      ]),
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}
