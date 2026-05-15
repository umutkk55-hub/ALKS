import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DepoSorumlusuScreen extends StatefulWidget {
  const DepoSorumlusuScreen({super.key});

  @override
  State<DepoSorumlusuScreen> createState() => _DepoSorumlusuScreenState();
}

class _DepoSorumlusuScreenState extends State<DepoSorumlusuScreen> {
  final String currentUid = FirebaseAuth.instance.currentUser!.uid;
  String? _gorevIl;
  bool _ilYuklendi = false;

  // Türkiye il koordinatları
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

  Future<void> _gorevIliniYukle() async {
    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(currentUid)
        .get();
    if (doc.exists && doc.data()!.containsKey('gorevIl')) {
      setState(() {
        _gorevIl = doc['gorevIl'];
        _ilYuklendi = true;
      });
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
        builder: (context, setStateDialog) => AlertDialog(
          title: const Text("Görev İlinizi Seçin"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("Size en yakın depoları önerebilmemiz için görev ilinizi seçin."),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: seciliIl,
                decoration: const InputDecoration(
                  labelText: 'İl Seçin',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.location_city),
                ),
                isExpanded: true,
                items: ilKoordinatlari.keys
                    .map((il) => DropdownMenuItem(value: il, child: Text(il)))
                    .toList(),
                onChanged: (v) => setStateDialog(() => seciliIl = v),
              ),
            ],
          ),
          actions: [
            if (_gorevIl != null)
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("İptal"),
              ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.shade700,
                foregroundColor: Colors.white,
              ),
              onPressed: seciliIl == null
                  ? null
                  : () async {
                      await FirebaseFirestore.instance
                          .collection('users')
                          .doc(currentUid)
                          .update({'gorevIl': seciliIl});
                      setState(() => _gorevIl = seciliIl);
                      if (mounted) Navigator.pop(context);
                    },
              child: const Text("Kaydet"),
            ),
          ],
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

      final query = await FirebaseFirestore.instance
          .collection('warehouses')
          .where('il', isEqualTo: il)
          .where('ilce', isEqualTo: ilce)
          .where('depoAdi', isEqualTo: depoAdi)
          .limit(1)
          .get();

      if (query.docs.isNotEmpty) {
        final depoDoc = query.docs.first;
        final kapasite = (depoDoc['kapasite'] as num).toDouble();
        final mevcutDoluluk = depoDoc.data().containsKey('doluluk')
            ? (depoDoc['doluluk'] as num).toDouble()
            : 0.0;
        final yeniDoluluk = (mevcutDoluluk + hacim).clamp(0.0, kapasite);

        await FirebaseFirestore.instance
            .collection('warehouses')
            .doc(depoDoc.id)
            .update({'doluluk': yeniDoluluk});
      }
    } catch (e) {
      debugPrint("Doluluk güncelleme hatası: $e");
    }
  }

  Future<void> _urunuDepoyaYonlendir(
    String aracId,
    Map<String, dynamic> urun,
    List<dynamic> tumUrunler,
    String secilenDepoTamAd,
  ) async {
    try {
      String urunAdi = urun['urunAdi'].toString().trim().toUpperCase();
      final double urunHacim = urun.containsKey('hacim')
          ? (urun['hacim'] as num).toDouble()
          : 0.0;

      // Depo ID'sini bul
      final parts = secilenDepoTamAd.split(' / ');
      final ilIlce = parts.isNotEmpty ? parts[0].trim() : '';
      final depoAdi = parts.length > 1 ? parts[1].trim() : '';
      final ilParts = ilIlce.split(' - ');
      final il = ilParts.isNotEmpty ? ilParts[0].trim() : '';
      final ilce = ilParts.length > 1 ? ilParts[1].trim() : '';

      String warehouseId = 'bilinmiyor';
      final warehouseQuery = await FirebaseFirestore.instance
          .collection('warehouses')
          .where('il', isEqualTo: il)
          .where('ilce', isEqualTo: ilce)
          .where('depoAdi', isEqualTo: depoAdi)
          .limit(1)
          .get();
      if (warehouseQuery.docs.isNotEmpty) {
        warehouseId = warehouseQuery.docs.first.id;
      }

      // Stoku warehouses altına yaz
      final stokDocId = urunAdi.replaceAll(' ', '_');
      await FirebaseFirestore.instance
          .collection('warehouses')
          .doc(warehouseId)
          .collection('stoklar')
          .doc(stokDocId)
          .set({
        'urunAdi': urun['urunAdi'],
        'kategori': urun['kategori'],
        'bozulabilir': urun['bozulabilir'],
        'ambalaj': urun.containsKey('ambalaj') ? urun['ambalaj'] : 'Belirtilmemiş',
        'hacim': urunHacim,
        'bulunduguDepo': secilenDepoTamAd,
        'warehouseId': warehouseId,
        'miktar': FieldValue.increment(urun['miktar']),
      }, SetOptions(merge: true));

      await _doluluguGuncelle(secilenDepoTamAd, urunHacim);

      List<dynamic> guncelUrunler = List.from(tumUrunler);
      guncelUrunler.removeWhere(
        (u) =>
            u['urunAdi'] == urun['urunAdi'] && u['miktar'] == urun['miktar'],
      );

      if (guncelUrunler.isEmpty) {
        await FirebaseFirestore.instance
            .collection('vehicles_shipments')
            .doc(aracId)
            .update({
          'durum': 'Teslim Alındı',
          'urunler': [],
          'teslimAlanDepoId': currentUid,
          'teslimTarihi': FieldValue.serverTimestamp(),
        });
      } else {
        await FirebaseFirestore.instance
            .collection('vehicles_shipments')
            .doc(aracId)
            .update({'urunler': guncelUrunler});
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "${urun['urunAdi']} → $secilenDepoTamAd deposuna aktarıldı.",
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      debugPrint("Yönlendirme hatası: $e");
    }
  }

  Future<void> _depoSecimEkraniAc(
    String aracId,
    Map<String, dynamic> urun,
    List<dynamic> tumUrunler,
  ) async {
    final secilenDepo = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (context) => DepoSecimSayfasi(
          urun: urun,
          gorevIl: _gorevIl,
          ilKoordinatlari: _DepoSorumlusuScreenState.ilKoordinatlari,
        ),
      ),
    );

    if (secilenDepo != null) {
      await _urunuDepoyaYonlendir(aracId, urun, tumUrunler, secilenDepo);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_ilYuklendi) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Depo Yönetimi", style: TextStyle(fontSize: 16)),
              if (_gorevIl != null)
                Text(
                  "Görev ili: $_gorevIl",
                  style: const TextStyle(fontSize: 11, color: Colors.white70),
                ),
            ],
          ),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.local_shipping), text: "Gelen Araçlar"),
              Tab(icon: Icon(Icons.inventory), text: "Güncel Stoklar"),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.location_city),
              tooltip: "Görev ilini değiştir",
              onPressed: _ilSecimDialogGoster,
            ),
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () async => await FirebaseAuth.instance.signOut(),
            )
          ],
        ),
        body: TabBarView(
          children: [
            _buildGelenAraclar(),
            _buildGuncelStoklar(),
          ],
        ),
      ),
    );
  }

  Widget _buildGelenAraclar() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('vehicles_shipments')
          .where('durum', isEqualTo: 'Yolda')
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
                Icon(Icons.local_shipping_outlined,
                    size: 64, color: Colors.grey.shade300),
                const SizedBox(height: 12),
                Text(
                  "Şu an yolda olan araç yok.",
                  style: TextStyle(color: Colors.grey.shade500),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(10),
          itemCount: snapshot.data!.docs.length,
          itemBuilder: (context, index) {
            var arac = snapshot.data!.docs[index];
            final aracData = arac.data() as Map<String, dynamic>;
            List<dynamic> urunler = arac['urunler'];
            final toplamHacim = aracData.containsKey('toplamHacim')
                ? (aracData['toplamHacim'] as num).toDouble()
                : 0.0;

            return Card(
              elevation: 3,
              margin: const EdgeInsets.only(bottom: 15),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: ExpansionTile(
                initiallyExpanded: true,
                leading: CircleAvatar(
                  backgroundColor: Colors.blue.shade100,
                  child: Icon(Icons.airport_shuttle, color: Colors.blue.shade700, size: 22),
                ),
                title: Row(
                  children: [
                    Text(aracData['plaka'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    const SizedBox(width: 8),
                    if (aracData.containsKey('aracTipi'))
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade700,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(aracData['aracTipi'],
                            style: const TextStyle(fontSize: 11, color: Colors.white, fontWeight: FontWeight.w500)),
                      ),
                  ],
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),
                    // Çıkış konumu
                    if (aracData.containsKey('cikisIl') && aracData['cikisIl'] != null)
                      Row(
                        children: [
                          Icon(Icons.pin_drop, size: 13, color: Colors.green.shade600),
                          const SizedBox(width: 4),
                          Text(
                            "${aracData['cikisIl']}${aracData.containsKey('cikisIlce') && aracData['cikisIlce'].toString().isNotEmpty ? ' / ${aracData['cikisIlce']}' : ''}",
                            style: TextStyle(fontSize: 12, color: Colors.green.shade700, fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    // Şoför bilgisi
                    Row(
                      children: [
                        Icon(Icons.person_outline, size: 13, color: Colors.grey.shade500),
                        const SizedBox(width: 4),
                        Text(
                          aracData.containsKey('soforAdi') ? aracData['soforAdi'] : aracData['soforBilgi'] ?? '',
                          style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                        ),
                      ],
                    ),
                    // Şoför telefon
                    if (aracData.containsKey('soforTelefon') && aracData['soforTelefon'].toString().isNotEmpty)
                      Row(
                        children: [
                          Icon(Icons.phone_outlined, size: 13, color: Colors.grey.shade500),
                          const SizedBox(width: 4),
                          Text(aracData['soforTelefon'],
                              style: TextStyle(fontSize: 12, color: Colors.grey.shade700)),
                        ],
                      ),
                    // Toplam yük
                    if (toplamHacim > 0)
                      Row(
                        children: [
                          Icon(Icons.inventory_2_outlined, size: 13, color: Colors.blue.shade500),
                          const SizedBox(width: 4),
                          Text(
                            "${urunler.length} ürün · ${toplamHacim.toStringAsFixed(1)} birim toplam yük",
                            style: TextStyle(fontSize: 12, color: Colors.blue.shade700, fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                  ],
                ),
                children: [
                  Container(
                    color: Colors.grey.shade50,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: urunler
                          .map((u) => ListTile(
                                leading: Icon(
                                  u['bozulabilir'] ? Icons.ac_unit : Icons.inventory_2,
                                  color: u['bozulabilir'] ? Colors.cyan : Colors.brown,
                                ),
                                title: Text(u['urunAdi'],
                                    style: const TextStyle(fontWeight: FontWeight.bold)),
                                subtitle: Text(
                                  "${u['kategori']} · ${u['miktar']} adet"
                                  "${u.containsKey('ambalaj') ? ' · ${u['ambalaj']}' : ''}"
                                  "${u.containsKey('hacim') ? '\n${(u['hacim'] as num).toStringAsFixed(1)} birim' : ''}",
                                ),
                                isThreeLine: u.containsKey('hacim'),
                                trailing: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green.shade600,
                                    foregroundColor: Colors.white,
                                  ),
                                  onPressed: () => _depoSecimEkraniAc(
                                    arac.id,
                                    u as Map<String, dynamic>,
                                    urunler,
                                  ),
                                  child: const Text("Yönlendir"),
                                ),
                              ))
                          .toList(),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildGuncelStoklar() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collectionGroup('stoklar')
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
                Text(
                  "Henüz stok kaydı yok.",
                  style: TextStyle(color: Colors.grey.shade500),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(10),
          itemCount: snapshot.data!.docs.length,
          itemBuilder: (context, index) {
            var urun = snapshot.data!.docs[index];
            final urunData = urun.data() as Map<String, dynamic>;
            final bozulabilir = urunData['bozulabilir'] as bool? ?? false;
            final hacim = urunData.containsKey('hacim')
                ? (urunData['hacim'] as num).toDouble()
                : 0.0;

            return Card(
              elevation: 2,
              margin: const EdgeInsets.only(bottom: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: bozulabilir
                      ? Colors.cyan.shade100
                      : Colors.blue.shade100,
                  child: Icon(
                    bozulabilir ? Icons.ac_unit : Icons.category,
                    color: bozulabilir
                        ? Colors.cyan.shade900
                        : Colors.blue.shade900,
                  ),
                ),
                title: Text(
                  urun['urunAdi'],
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Konum: ${urun['bulunduguDepo']}"),
                    if (hacim > 0)
                      Text(
                        "Hacim: ${hacim.toStringAsFixed(1)} birim",
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.blue.shade700,
                        ),
                      ),
                  ],
                ),
                isThreeLine: hacim > 0,
                trailing: Text(
                  "${urun['miktar']} Adet",
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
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
// DEPO SEÇİM SAYFASI - Akıllı öneri algoritması ile
// ════════════════════════════════════════════════════════════════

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

  // ── MESAFE FORMÜLÜ ─────────────────────────────────
  double _mesafeHesapla(double lat1, double lng1, double lat2, double lng2) {
    final dLat2 = (lat2 - lat1).abs();
    final dLng2 = (lng2 - lng1).abs();
    return (dLat2 * 111) + (dLng2 * 111 * 0.7);
  }

  double _radyan(double derece) => derece * 3.14159 / 180;

  // ── DEPO TİPİ UYUM SKORU ────────────────────────────────────
  double _tipUyumSkoru(String kategori, bool bozulabilir, String depoTipi) {
    // Bozulabilir ürün → Soğuk Hava Deposu zorunlu
    if (bozulabilir && depoTipi != 'Soğuk Hava Deposu') return 0.0;
    if (bozulabilir && depoTipi == 'Soğuk Hava Deposu') return 1.0;

    // Kategori-depo tipi uyumu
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

  // ── ANA SIRALAMA FONKSİYONU ──────────────────────────────────
  Future<void> _depolariSirala() async {
    final snapshot = await FirebaseFirestore.instance
        .collection('warehouses')
        .get();

    final urun = widget.urun;
    final bozulabilir = urun['bozulabilir'] as bool? ?? false;
    final kategori = urun['kategori'] as String? ?? 'Diğer';
    final urunHacim = urun.containsKey('hacim')
        ? (urun['hacim'] as num).toDouble()
        : 0.0;

    // Görev iline göre referans koordinat
    double refLat = 38.9637;
    double refLng = 35.2433;
    if (widget.gorevIl != null && widget.ilKoordinatlari.containsKey(widget.gorevIl)) {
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

      // Bozulabilir ürün soğuk depo gerektiriyorsa diğerlerini tamamen eler
      if (bozulabilir && depoTipi != 'Soğuk Hava Deposu') continue;

      // Kategori bazlı kesin filtre
      if (kategori == 'İlaç' || kategori == 'Tıbbi Malzeme') {
        if (depoTipi != 'Tıbbi Malzeme Deposu') continue;
      } else if (kategori == 'Barınma' || kategori == 'Çadır') {
        if (depoTipi != 'Çadır/Barınma Deposu') continue;
      } else if (kategori == 'Giysi') {
        if (depoTipi != 'Giysi & Eşya') continue;
      }

      // Kapasite yeterliliği kontrolü
      if (urunHacim > 0 && bosAlan < urunHacim) continue;

      // Mesafe hesabı
      double mesafe = 999.0;
      if (data.containsKey('konum') && data['konum'] is GeoPoint) {
        final GeoPoint konum = data['konum'];
        mesafe = _mesafeHesapla(refLat, refLng, konum.latitude, konum.longitude);
      }

      // Skorlama (0-100)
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

    // Skora göre sırala (yüksekten düşüğe)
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

  @override
  Widget build(BuildContext context) {
    final urun = widget.urun;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Hedef Depo Seçimi"),
        backgroundColor: Colors.blue.shade800,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Ürün bilgi kartı
          Container(
            margin: const EdgeInsets.all(12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.blue.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  urun['urunAdi'],
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  "${urun['miktar']} adet"
                  "${urun.containsKey('ambalaj') ? ' · ${urun['ambalaj']}' : ''}"
                  "${urun.containsKey('hacim') ? ' · ${(urun['hacim'] as num).toStringAsFixed(1)} birim' : ''}",
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.blue.shade700,
                  ),
                ),
                if (urun['bozulabilir'] == true)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.cyan.shade100,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.ac_unit, size: 13, color: Colors.cyan.shade800),
                          const SizedBox(width: 4),
                          Text("Soğuk hava deposu gerektirir",
                              style: TextStyle(fontSize: 11, color: Colors.cyan.shade800, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Icon(Icons.auto_awesome, size: 16, color: Colors.purple.shade700),
                const SizedBox(width: 6),
                Text(
                  "Akıllı Depo Önerileri",
                  style: TextStyle(fontWeight: FontWeight.bold, color: Colors.purple.shade700),
                ),
                const SizedBox(width: 6),
                Text("(uyum + kapasite + mesafeye göre)",
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Depo listesi
          Expanded(
            child: _yukleniyor
                ? const Center(child: CircularProgressIndicator())
                : _siraliDepolar.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.warehouse_outlined, size: 48, color: Colors.grey.shade300),
                            const SizedBox(height: 8),
                            Text(
                              urun['bozulabilir'] == true
                                  ? "Uygun soğuk hava deposu bulunamadı!"
                                  : "Uygun depo bulunamadı!",
                              style: TextStyle(color: Colors.grey.shade500),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        itemCount: _siraliDepolar.length,
                        itemBuilder: (context, i) {
                          final depo = _siraliDepolar[i];
                          final isSelected = _secilenDepo == depo['tamAd'];
                          final isOneri = i == 0;
                          final bosAlan = depo['bosAlan'] as double;
                          final kapasite = depo['kapasite'] as double;
                          final dolulukOrani = depo['dolulukOrani'] as double;
                          final mesafe = depo['mesafe'] as double;
                          final skor = depo['skor'] as double;

                          return GestureDetector(
                            onTap: () => setState(() => _secilenDepo = depo['tamAd']),
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? Colors.blue.shade50
                                    : isOneri
                                        ? Colors.purple.shade50
                                        : Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: isSelected
                                      ? Colors.blue.shade600
                                      : isOneri
                                          ? Colors.purple.shade300
                                          : Colors.grey.shade300,
                                  width: isSelected || isOneri ? 2 : 1,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
                                        color: isSelected ? Colors.blue : Colors.grey,
                                        size: 18,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          depo['tamAd'],
                                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                      if (isOneri)
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: Colors.purple.shade700,
                                            borderRadius: BorderRadius.circular(20),
                                          ),
                                          child: const Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(Icons.star, size: 11, color: Colors.white),
                                              SizedBox(width: 3),
                                              Text("ÖNERİLEN",
                                                  style: TextStyle(
                                                      fontSize: 10,
                                                      fontWeight: FontWeight.bold,
                                                      color: Colors.white)),
                                            ],
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    depo['depoTipi'],
                                    style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      Icon(Icons.inventory, size: 13, color: Colors.grey.shade500),
                                      const SizedBox(width: 4),
                                      Text(
                                        "Boş: ${bosAlan.toStringAsFixed(0)} / ${kapasite.toStringAsFixed(0)} birim",
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                          color: dolulukOrani < 0.85
                                              ? Colors.green.shade700
                                              : Colors.red.shade700,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Icon(Icons.location_on, size: 13, color: Colors.grey.shade500),
                                      const SizedBox(width: 4),
                                      Text(
                                        "${mesafe.toStringAsFixed(0)} km",
                                        style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(3),
                                    child: LinearProgressIndicator(
                                      value: dolulukOrani,
                                      minHeight: 4,
                                      backgroundColor: Colors.grey.shade200,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        dolulukOrani < 0.6
                                            ? Colors.green
                                            : dolulukOrani < 0.85
                                                ? Colors.orange
                                                : Colors.red,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: Text(
                                      "Uygunluk skoru: ${skor.toStringAsFixed(0)}/100",
                                      style: TextStyle(
                                          fontSize: 10,
                                          color: Colors.grey.shade500,
                                          fontStyle: FontStyle.italic),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),

          // Alt aksiyon barı
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, -2))
              ],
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
                      backgroundColor: _secilenDepo == null ? Colors.grey : Colors.blue.shade700,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    icon: const Icon(Icons.check_circle),
                    label: const Text("Depoya Aktar", style: TextStyle(fontWeight: FontWeight.bold)),
                    onPressed: _secilenDepo == null ? null : () => Navigator.pop(context, _secilenDepo),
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