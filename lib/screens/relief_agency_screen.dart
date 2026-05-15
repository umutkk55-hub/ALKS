import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AmbalajTipi {
  final String ad;
  final double birim;
  final IconData ikon;
  const AmbalajTipi({required this.ad, required this.birim, required this.ikon});
}

class ReliefAgencyScreen extends StatefulWidget {
  const ReliefAgencyScreen({super.key});
  @override
  State<ReliefAgencyScreen> createState() => _ReliefAgencyScreenState();
}

class _ReliefAgencyScreenState extends State<ReliefAgencyScreen> {
  final _formKey = GlobalKey<FormState>();
  final _plakaController = TextEditingController();
  final _soforAdiController = TextEditingController();
  final _soforTelController = TextEditingController();
  final _urunAdiController = TextEditingController();
  final _miktarController = TextEditingController();

  String _secilenKategori = 'Yiyecek';
  bool _bozulabilir = false;
  String _secilenAmbalaj = 'Orta Koli';
  String? _cikisIl;
  String? _cikisIlce;
  String _secilenAracTipi = 'Kamyon';

  final List<Map<String, dynamic>> _urunler = [];

  static const List<String> aracTipleri = ['Kamyon', 'TIR', 'Kamyonet', 'Minibüs', 'Diğer'];

  static const Map<String, List<String>> ilIlce = {
    'ADANA': ['Merkez', 'Ceyhan', 'Kozan', 'Seyhan', 'Çukurova'],
    'ADIYAMAN': ['Merkez', 'Kahta', 'Besni', 'Gölbaşı'],
    'ANKARA': ['Çankaya', 'Keçiören', 'Mamak', 'Yenimahalle', 'Etimesgut', 'Sincan'],
    'ANTALYA': ['Muratpaşa', 'Kepez', 'Konyaaltı', 'Alanya', 'Manavgat'],
    'BURSA': ['Osmangazi', 'Nilüfer', 'Yıldırım', 'İnegöl', 'Gemlik'],
    'DİYARBAKIR': ['Merkez', 'Bağlar', 'Kayapınar', 'Sur', 'Yenişehir'],
    'GAZİANTEP': ['Şahinbey', 'Şehitkamil', 'Nizip', 'İslahiye'],
    'HATAY': ['Antakya', 'İskenderun', 'Defne', 'Samandağ', 'Kırıkhan'],
    'İSTANBUL': ['Kadıköy', 'Beşiktaş', 'Fatih', 'Üsküdar', 'Pendik', 'Kartal', 'Maltepe', 'Bakırköy', 'Beyoğlu', 'Şişli'],
    'İZMİR': ['Konak', 'Bornova', 'Karşıyaka', 'Buca', 'Bayraklı', 'Torbalı'],
    'KAHRAMANMARAŞ': ['Onikişubat', 'Dulkadiroğlu', 'Elbistan', 'Afşin'],
    'KAYSERİ': ['Melikgazi', 'Kocasinan', 'Talas', 'Develi'],
    'KOCAELİ': ['İzmit', 'Gebze', 'Körfez', 'Derince', 'Gölcük'],
    'KONYA': ['Selçuklu', 'Meram', 'Karatay', 'Ereğli', 'Akşehir'],
    'MALATYA': ['Battalgazi', 'Yeşilyurt', 'Darende', 'Doğanşehir'],
    'MERSİN': ['Yenişehir', 'Toroslar', 'Mezitli', 'Akdeniz', 'Tarsus'],
    'SAKARYA': ['Adapazarı', 'Serdivan', 'Arifiye', 'Erenler'],
    'SAMSUN': ['İlkadım', 'Canik', 'Atakum', 'Bafra', 'Çarşamba'],
    'ŞANLIURFA': ['Eyyübiye', 'Haliliye', 'Karaköprü', 'Siverek'],
    'TRABZON': ['Ortahisar', 'Akçaabat', 'Arsin', 'Of'],
  };

  static const Map<String, AmbalajTipi> ambalajlar = {
    'Tekil Ürün': AmbalajTipi(ad: 'Tekil Ürün', birim: 0.2, ikon: Icons.medication),
    'Küçük Koli': AmbalajTipi(ad: 'Küçük Koli', birim: 1.0, ikon: Icons.inventory_2),
    'Orta Koli': AmbalajTipi(ad: 'Orta Koli', birim: 4.0, ikon: Icons.inventory),
    'Büyük Koli': AmbalajTipi(ad: 'Büyük Koli', birim: 12.0, ikon: Icons.warehouse),
    'Çuval': AmbalajTipi(ad: 'Çuval', birim: 3.0, ikon: Icons.shopping_bag),
    'Palet': AmbalajTipi(ad: 'Palet', birim: 40.0, ikon: Icons.local_shipping),
  };

  double get _toplamHacim => _urunler.fold(0.0, (t, u) => t + (u['hacim'] as double));
  double get _onizlemeHacim {
    final miktar = int.tryParse(_miktarController.text) ?? 0;
    return miktar * (ambalajlar[_secilenAmbalaj]?.birim ?? 1.0);
  }

  void _urunEkle() {
    if (_urunAdiController.text.isEmpty || _miktarController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lütfen ürün adı ve miktarını girin!')),
      );
      return;
    }
    final miktar = int.tryParse(_miktarController.text);
    if (miktar == null || miktar <= 0) return;
    final ambalaj = ambalajlar[_secilenAmbalaj]!;
    setState(() {
      _urunler.add({
        'urunAdi': _urunAdiController.text.trim(),
        'kategori': _secilenKategori,
        'ambalaj': _secilenAmbalaj,
        'miktar': miktar,
        'bozulabilir': _bozulabilir,
        'hacim': miktar * ambalaj.birim,
      });
      _urunAdiController.clear();
      _miktarController.clear();
      _bozulabilir = false;
    });
  }

  Future<void> _sevkiyatKaydet() async {
    if (!_formKey.currentState!.validate()) return;
    if (_urunler.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lütfen en az bir ürün ekleyin!')),
      );
      return;
    }
    if (_cikisIl == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lütfen çıkış ili seçin!'), backgroundColor: Colors.orange),
      );
      return;
    }
    try {
      await FirebaseFirestore.instance.collection('vehicles_shipments').add({
        'kurulusId': FirebaseAuth.instance.currentUser!.uid,
        'plaka': _plakaController.text.trim().toUpperCase(),
        'aracTipi': _secilenAracTipi,
        'soforAdi': _soforAdiController.text.trim(),
        'soforTelefon': _soforTelController.text.trim(),
        'cikisIl': _cikisIl,
        'cikisIlce': _cikisIlce ?? '',
        'urunler': _urunler,
        'toplamHacim': _toplamHacim,
        'durum': 'Yolda',
        'kayitTarihi': FieldValue.serverTimestamp(),
        'hedefDepoId': '',
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Araç kaydı oluşturuldu ve yola çıkarıldı!'), backgroundColor: Colors.green),
        );
        setState(() {
          _urunler.clear();
          _plakaController.clear();
          _soforAdiController.clear();
          _soforTelController.clear();
          _cikisIl = null;
          _cikisIlce = null;
        });
      }
    } catch (e) {
      debugPrint("Kayıt hatası: $e");
    }
  }

  @override
  void dispose() {
    _plakaController.dispose();
    _soforAdiController.dispose();
    _soforTelController.dispose();
    _urunAdiController.dispose();
    _miktarController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1a237e),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Row(
          children: [
            Icon(Icons.local_shipping, color: Colors.white, size: 22),
            SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Araç & Sevkiyat Kaydı",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                Text("Yardım malzemesi gönder",
                    style: TextStyle(fontSize: 11, color: Colors.white70)),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () async => await FirebaseAuth.instance.signOut(),
          )
        ],
      ),
      body: Column(
        children: [
          // Üst dekoratif alan
          const SizedBox(height: 8),
          // Alt beyaz yuvarlak panel
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                color: Color(0xFFF5F5F5),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(32),
                  topRight: Radius.circular(32),
                ),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 8),

                      // ARAÇ BİLGİLERİ
                      _buildKartBaslik(Icons.directions_car, "Araç Bilgileri", const Color(0xFF1a237e)),
                      _buildCard(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                flex: 2,
                                child: TextFormField(
                                  controller: _plakaController,
                                  textCapitalization: TextCapitalization.characters,
                                  decoration: _inputDeco('Plaka', '34 ABC 123', Icons.directions_car_outlined),
                                  validator: (v) => v!.isEmpty ? 'Plaka gerekli' : null,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                flex: 3,
                                child: DropdownButtonFormField<String>(
                                  value: _secilenAracTipi,
                                  decoration: _inputDeco('Araç Tipi', null, Icons.local_shipping_outlined),
                                  items: aracTipleri.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                                  onChanged: (v) => setState(() => _secilenAracTipi = v!),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _soforAdiController,
                            decoration: _inputDeco('Şoför Adı Soyadı', null, Icons.person_outline),
                            validator: (v) => v!.isEmpty ? 'Şoför adı gerekli' : null,
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _soforTelController,
                            keyboardType: TextInputType.phone,
                            decoration: _inputDeco('Şoför Telefonu', '05XX XXX XX XX', Icons.phone_outlined),
                            validator: (v) => v!.isEmpty ? 'Telefon gerekli' : null,
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // ÇIKIŞ KONUMU
                      _buildKartBaslik(Icons.pin_drop, "Çıkış Konumu", Colors.green.shade700),
                      _buildCard(
                        children: [
                          DropdownButtonFormField<String>(
                            value: _cikisIl,
                            decoration: _inputDeco('Çıkış İli', null, Icons.location_city_outlined),
                            isExpanded: true,
                            items: ilIlce.keys.map((il) => DropdownMenuItem(value: il, child: Text(il))).toList(),
                            onChanged: (v) => setState(() { _cikisIl = v; _cikisIlce = null; }),
                          ),
                          if (_cikisIl != null) ...[
                            const SizedBox(height: 12),
                            DropdownButtonFormField<String>(
                              value: _cikisIlce,
                              decoration: _inputDeco('Çıkış İlçesi', null, Icons.place_outlined),
                              isExpanded: true,
                              items: (ilIlce[_cikisIl] ?? []).map((ilce) => DropdownMenuItem(value: ilce, child: Text(ilce))).toList(),
                              onChanged: (v) => setState(() => _cikisIlce = v),
                            ),
                          ],
                        ],
                      ),

                      const SizedBox(height: 16),

                      // ÜRÜN EKLEME
                      _buildKartBaslik(Icons.add_box, "Ürün Ekle", Colors.orange.shade700),
                      _buildCard(
                        children: [
                          TextField(
                            controller: _urunAdiController,
                            decoration: _inputDeco('Ürün Adı', 'Örn: Konserve fasulye, Battaniye', Icons.label_outline),
                            onChanged: (_) => setState(() {}),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                flex: 3,
                                child: DropdownButtonFormField<String>(
                                  value: _secilenKategori,
                                  decoration: _inputDeco('Kategori', null, null),
                                  items: ['Yiyecek', 'Giysi', 'Hijyen', 'İlaç', 'Barınma', 'Diğer']
                                      .map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                                  onChanged: (v) => setState(() => _secilenKategori = v!),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                flex: 2,
                                child: TextField(
                                  controller: _miktarController,
                                  decoration: _inputDeco('Adet', null, null),
                                  keyboardType: TextInputType.number,
                                  onChanged: (_) => setState(() {}),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text('Ambalaj Tipi',
                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Colors.grey.shade700)),
                          const SizedBox(height: 8),
                          _buildAmbalajSecici(),
                          if (_miktarController.text.isNotEmpty && int.tryParse(_miktarController.text) != null) ...[
                            const SizedBox(height: 10),
                            _buildHacimOnizleme(),
                          ],
                          const SizedBox(height: 8),
                          Container(
                            decoration: BoxDecoration(
                              color: _bozulabilir ? Colors.cyan.shade50 : Colors.grey.shade50,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: _bozulabilir ? Colors.cyan.shade200 : Colors.grey.shade200),
                            ),
                            child: SwitchListTile(
                              secondary: Icon(Icons.ac_unit, color: _bozulabilir ? Colors.cyan.shade700 : Colors.grey),
                              title: const Text("Bozulabilir Ürün", style: TextStyle(fontWeight: FontWeight.w500)),
                              subtitle: Text(
                                _bozulabilir ? "Soğuk hava deposu gerektirir" : "Normal depolama yeterli",
                                style: TextStyle(fontSize: 12, color: _bozulabilir ? Colors.cyan.shade700 : Colors.grey),
                              ),
                              value: _bozulabilir,
                              activeColor: Colors.cyan.shade700,
                              onChanged: (v) => setState(() => _bozulabilir = v),
                            ),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: _urunEkle,
                              icon: const Icon(Icons.add_shopping_cart),
                              label: const Text("Ürünü Listeye Ekle", style: TextStyle(fontWeight: FontWeight.bold)),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.orange.shade700,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                            ),
                          ),
                        ],
                      ),

                      // ÜRÜN LİSTESİ
                      if (_urunler.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        _buildKartBaslik(Icons.inventory, "Yüklü Ürünler (${_urunler.length})", Colors.purple.shade700),
                        _buildToplamHacimKarti(),
                        const SizedBox(height: 8),
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _urunler.length,
                          itemBuilder: (context, index) => _buildUrunKarti(_urunler[index], index),
                        ),
                      ],

                      const SizedBox(height: 24),

                      // KAYDET BUTONU
                      Container(
                        width: double.infinity,
                        height: 56,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(colors: [Color(0xFF2e7d32), Color(0xFF1b5e20)]),
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [BoxShadow(color: Colors.green.withOpacity(0.4), blurRadius: 8, offset: const Offset(0, 4))],
                        ),
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                          onPressed: _sevkiyatKaydet,
                          icon: const Icon(Icons.send, color: Colors.white),
                          label: const Text("KAYDET VE ARACI YOLA ÇIKAR",
                              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white)),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDeco(String label, String? hint, IconData? icon) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: icon != null ? Icon(icon) : null,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      filled: true,
      fillColor: Colors.white,
    );
  }

  Widget _buildCard({required List<Widget> children}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
    );
  }

  Widget _buildKartBaslik(IconData ikon, String baslik, Color renk) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(color: renk.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
            child: Icon(ikon, size: 18, color: renk),
          ),
          const SizedBox(width: 8),
          Text(baslik, style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: renk)),
        ],
      ),
    );
  }

  Widget _buildAmbalajSecici() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: ambalajlar.entries.map((entry) {
        final isSelected = _secilenAmbalaj == entry.key;
        return GestureDetector(
          onTap: () => setState(() => _secilenAmbalaj = entry.key),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected ? Colors.blue.shade700 : Colors.grey.shade100,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: isSelected ? Colors.blue.shade700 : Colors.grey.shade300, width: isSelected ? 2 : 1),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(entry.value.ikon, size: 16, color: isSelected ? Colors.white : Colors.grey.shade600),
                const SizedBox(width: 6),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(entry.key, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold,
                        color: isSelected ? Colors.white : Colors.black87)),
                    Text('${entry.value.birim} birim',
                        style: TextStyle(fontSize: 10, color: isSelected ? Colors.white70 : Colors.grey)),
                  ],
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildHacimOnizleme() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Row(
        children: [
          Icon(Icons.calculate, size: 18, color: Colors.blue.shade700),
          const SizedBox(width: 8),
          Text('${_miktarController.text} × ${ambalajlar[_secilenAmbalaj]!.birim} birim = ',
              style: TextStyle(fontSize: 13, color: Colors.blue.shade800)),
          Text('${_onizlemeHacim.toStringAsFixed(1)} birim',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.blue.shade900)),
        ],
      ),
    );
  }

  Widget _buildToplamHacimKarti() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [Colors.green.shade600, Colors.green.shade800]),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Row(children: [
            Icon(Icons.assessment, color: Colors.white),
            SizedBox(width: 8),
            Text('Toplam Yük', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
          ]),
          Text('${_toplamHacim.toStringAsFixed(1)} birim',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
        ],
      ),
    );
  }

  Widget _buildUrunKarti(Map<String, dynamic> urun, int index) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: urun['bozulabilir'] ? Colors.cyan.shade100 : Colors.blue.shade100,
          child: Icon(urun['bozulabilir'] ? Icons.ac_unit : Icons.inventory_2,
              color: urun['bozulabilir'] ? Colors.cyan.shade700 : Colors.blue.shade700, size: 20),
        ),
        title: Text(urun['urunAdi'], style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${urun['kategori']} · ${urun['miktar']} adet · ${urun['ambalaj']}'),
            Text('Hacim: ${(urun['hacim'] as double).toStringAsFixed(1)} birim',
                style: TextStyle(color: Colors.blue.shade700, fontWeight: FontWeight.w500, fontSize: 12)),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.remove_circle_outline, color: Colors.red),
          onPressed: () => setState(() => _urunler.removeAt(index)),
        ),
        isThreeLine: true,
      ),
    );
  }
}