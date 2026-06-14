import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class _AC {
  static const navyDeep    = Color(0xFF0D1B2A);
  static const navyMid     = Color(0xFF1B3A5C);
  static const steel       = Color(0xFF4A90D9);
  static const safeGreen   = Color(0xFF27AE60);
  static const alertRed    = Color(0xFFE74C3C);
  static const warningAmber= Color(0xFFF39C12);
  static const coldChain   = Color(0xFF0097A7);
  static const bgPrimary   = Color(0xFFF0F4F8);
  static const bgCard      = Color(0xFFFFFFFF);
  static const bgField     = Color(0xFFF0F4F8);
  static const border      = Color(0xFFDDE4ED);
  static const txtPrimary  = Color(0xFF0D1B2A);
  static const txtSecond   = Color(0xFF5A7184);
  static const txtMuted    = Color(0xFF94A8B8);
}

class AmbalajTipi {
  final String ad;
  final double birim;
  final IconData ikon;
  const AmbalajTipi({required this.ad, required this.birim, required this.ikon});
}


class _IhtiyacListesi {
  static const Map<String, List<String>> kategoriler = {
    'Barınma': [
      'Çadır (Kışlık)',
      'Çadır (Yazlık)',
      'Battaniye',
      'Uyku Tulumu',
      'Katlanabilir Yatak / Mat',
      'Elektrikli Isıtıcı',
      'Odun Sobası',
      'Kömür Sobası',
      'Büyük Tüp',
      'Küçük Tüp',
      'Cep Isıtıcısı',
    ],
    'Yiyecek': [
      'Su (0.5L)',
      'Su (1.5L)',
      'Su (5L)',
      'Konserve Gıda (Kavurma)',
      'Konserve Gıda (Barbunya)',
      'Konserve Gıda (Ton Balığı)',
      'Bebek Maması',
      'Bisküvi ve Hazır Atıştırmalık',
      'Kuru Gıda (Pirinç)',
      'Kuru Gıda (Makarna)',
      'Kuru Gıda (Mercimek)',
      'Kuru Gıda (Nohut)',
      'Kuru Gıda (Kuru Fasulye)',
      'Salça',
      'Un',
      'Sıvı Yağ',
      'Kahvaltılık Paketi',
      'Domates',
      'Salatalık',
      'Çay',
      'Kahve',
      'Uzun Ömürlü Süt',
    ],
    'Giysi': [
      'Yetişkin Mont',
      'Yetişkin Kaban',
      'Çocuk Mont',
      'Bebek Mont',
      'Kışlık Bot',
      'Ayakkabı',
      'Kazak',
      'Sweatshirt',
      'Tişört',
      'Pantolon',
      'Eşofman',
      'Polar ve Termal İçlik',
      'Erkek İç Çamaşırı',
      'Kadın İç Çamaşırı',
      'Çorap',
      'Yağmurluk / Panço',
      'Atkı',
      'Bere',
      'Eldiven',
    ],
    'Hijyen': [
      'Çocuk Bezi (1 numara)',
      'Çocuk Bezi (2 numara)',
      'Çocuk Bezi (3 numara)',
      'Çocuk Bezi (4 numara)',
      'Çocuk Bezi (5 numara)',
      'Çocuk Bezi (6 numara)',
      'Çocuk Bezi (7 numara)',
      'Hijyenik Ped',
      'Islak Mendil',
      'Tuvalet Kağıdı',
      'Kağıt Havlu',
      'Kalıp Sabun',
      'Sıvı Sabun',
      'El Dezenfektanı',
      'Diş Fırçası ve Macunu',
      'İlk Yardım Seti',
    ],
    'İlaç': [],
    'Diğer': [],
  };

  // Bozulabilir ürünler (soğuk zincir)
  static const Set<String> bozulabilirler = {
    'Domates', 'Salatalık', 'Uzun Ömürlü Süt', 'Bebek Maması',
  };
}

class ReliefAgencyScreen extends StatefulWidget {
  const ReliefAgencyScreen({super.key});
  @override
  State<ReliefAgencyScreen> createState() => _ReliefAgencyScreenState();
}

class _ReliefAgencyScreenState extends State<ReliefAgencyScreen> {
  final _formKey            = GlobalKey<FormState>();
  final _plakaController    = TextEditingController();
  final _soforAdiController = TextEditingController();
  final _soforTelController = TextEditingController();
  final _miktarController   = TextEditingController();
  final _ozelUrunController = TextEditingController(); // "Diğer" için serbest giriş

  String  _secilenKategori = 'Yiyecek';
  String? _secilenUrun;         // listeden seçilen ürün
  bool    _bozulabilir      = false;
  String  _secilenAmbalaj   = 'Orta Koli';
  String? _cikisIl;
  String? _cikisIlce;
  String  _secilenAracTipi  = 'Kamyon';
  String  _urunArama        = ''; // ürün arama filtresi

  final List<Map<String, dynamic>> _urunler = [];

  static const List<String> aracTipleri = ['Kamyon','TIR','Kamyonet','Minibüs','Diğer'];

  static const Map<String, List<String>> ilIlce = {
    'ADANA': ['Merkez','Ceyhan','Kozan','Seyhan','Çukurova'],
    'ADIYAMAN': ['Merkez','Kahta','Besni','Gölbaşı'],
    'ANKARA': ['Çankaya','Keçiören','Mamak','Yenimahalle','Etimesgut','Sincan'],
    'ANTALYA': ['Muratpaşa','Kepez','Konyaaltı','Alanya','Manavgat'],
    'BURSA': ['Osmangazi','Nilüfer','Yıldırım','İnegöl','Gemlik'],
    'DİYARBAKIR': ['Merkez','Bağlar','Kayapınar','Sur','Yenişehir'],
    'GAZİANTEP': ['Şahinbey','Şehitkamil','Nizip','İslahiye'],
    'HATAY': ['Antakya','İskenderun','Defne','Samandağ','Kırıkhan'],
    'İSTANBUL': ['Kadıköy','Beşiktaş','Fatih','Üsküdar','Pendik','Kartal','Maltepe','Bakırköy','Beyoğlu','Şişli'],
    'İZMİR': ['Konak','Bornova','Karşıyaka','Buca','Bayraklı','Torbalı'],
    'KAHRAMANMARAŞ': ['Onikişubat','Dulkadiroğlu','Elbistan','Afşin'],
    'KAYSERİ': ['Melikgazi','Kocasinan','Talas','Develi'],
    'KOCAELİ': ['İzmit','Gebze','Körfez','Derince','Gölcük'],
    'KONYA': ['Selçuklu','Meram','Karatay','Ereğli','Akşehir'],
    'MALATYA': ['Battalgazi','Yeşilyurt','Darende','Doğanşehir'],
    'MERSİN': ['Yenişehir','Toroslar','Mezitli','Akdeniz','Tarsus'],
    'SAKARYA': ['Adapazarı','Serdivan','Arifiye','Erenler'],
    'SAMSUN': ['İlkadım','Canik','Atakum','Bafra','Çarşamba'],
    'ŞANLIURFA': ['Eyyübiye','Haliliye','Karaköprü','Siverek'],
    'TRABZON': ['Ortahisar','Akçaabat','Arsin','Of'],
  };

  static const Map<String, AmbalajTipi> ambalajlar = {
    'Tekil Ürün': AmbalajTipi(ad:'Tekil Ürün', birim:0.2,  ikon:Icons.medication),
    'Küçük Koli': AmbalajTipi(ad:'Küçük Koli', birim:1.0,  ikon:Icons.inventory_2),
    'Orta Koli':  AmbalajTipi(ad:'Orta Koli',  birim:4.0,  ikon:Icons.inventory),
    'Büyük Koli': AmbalajTipi(ad:'Büyük Koli', birim:12.0, ikon:Icons.warehouse),
    'Çuval':      AmbalajTipi(ad:'Çuval',      birim:3.0,  ikon:Icons.shopping_bag),
    'Palet':      AmbalajTipi(ad:'Palet',      birim:40.0, ikon:Icons.local_shipping),
  };

  double get _toplamHacim =>
      _urunler.fold(0.0, (t, u) => t + (u['hacim'] as double));

  double get _onizlemeHacim {
    final miktar = int.tryParse(_miktarController.text) ?? 0;
    return miktar * (ambalajlar[_secilenAmbalaj]?.birim ?? 1.0);
  }

  // Seçili kategorinin ürünleri 
  List<String> get _filtreliUrunler {
    final liste = _IhtiyacListesi.kategoriler[_secilenKategori] ?? [];
    if (_urunArama.isEmpty) return liste;
    return liste
        .where((u) => u.toLowerCase().contains(_urunArama.toLowerCase()))
        .toList();
  }

  // Kategori değişince seçimi ve aramayı sıfırla
  void _kategoriDegistir(String yeniKategori) {
    setState(() {
      _secilenKategori = yeniKategori;
      _secilenUrun = null;
      _urunArama = '';
      _bozulabilir = false;
    });
  }

  // Ürün seçilince bozulabilir otomatik set edilsin
  void _urunSec(String urunAdi) {
    setState(() {
      _secilenUrun = urunAdi;
      _bozulabilir = _IhtiyacListesi.bozulabilirler.contains(urunAdi);
    });
  }

  void _urunEkle() {
    // Gerçek ürün adını belirle
    final String urunAdi;
    if (_secilenKategori == 'Diğer' || _secilenKategori == 'İlaç') {
      urunAdi = _ozelUrunController.text.trim();
      if (urunAdi.isEmpty) {
        _snack('Lütfen ürün adı girin!', _AC.warningAmber);
        return;
      }
    } else {
      if (_secilenUrun == null) {
        _snack('Lütfen listeden bir ürün seçin!', _AC.warningAmber);
        return;
      }
      urunAdi = _secilenUrun!;
    }

    if (_miktarController.text.isEmpty) {
      _snack('Lütfen miktarı girin!', _AC.warningAmber);
      return;
    }
    final miktar = int.tryParse(_miktarController.text);
    if (miktar == null || miktar <= 0) {
      _snack('Geçerli bir miktar girin!', _AC.warningAmber);
      return;
    }

    final ambalaj = ambalajlar[_secilenAmbalaj]!;
    setState(() {
      _urunler.add({
        'urunAdi'    : urunAdi,
        'kategori'   : _secilenKategori,
        'ambalaj'    : _secilenAmbalaj,
        'miktar'     : miktar,
        'bozulabilir': _bozulabilir,
        'hacim'      : miktar * ambalaj.birim,
      });
      // Formu sıfırla
      _secilenUrun = null;
      _miktarController.clear();
      _ozelUrunController.clear();
      _bozulabilir = false;
      _urunArama = '';
    });
    _snack('$urunAdi listeye eklendi!', _AC.safeGreen);
  }

  Future<void> _sevkiyatKaydet() async {
    if (!_formKey.currentState!.validate()) return;
    if (_urunler.isEmpty) {
      _snack('Lütfen en az bir ürün ekleyin!', _AC.warningAmber);
      return;
    }
    if (_cikisIl == null) {
      _snack('Lütfen çıkış ili seçin!', _AC.warningAmber);
      return;
    }
    try {
      await FirebaseFirestore.instance.collection('vehicles_shipments').add({
        'kurulusId'   : FirebaseAuth.instance.currentUser!.uid,
        'plaka'       : _plakaController.text.trim().toUpperCase(),
        'aracTipi'    : _secilenAracTipi,
        'soforAdi'    : _soforAdiController.text.trim(),
        'soforTelefon': _soforTelController.text.trim(),
        'cikisIl'     : _cikisIl,
        'cikisIlce'   : _cikisIlce ?? '',
        'urunler'     : _urunler,
        'toplamHacim' : _toplamHacim,
        'durum'       : 'Yolda',
        'kayitTarihi' : FieldValue.serverTimestamp(),
        'hedefDepoId' : '',
      });
      if (mounted) {
        _snack('Araç kaydı oluşturuldu ve yola çıkarıldı!', _AC.safeGreen);
        setState(() {
          _urunler.clear();
          _plakaController.clear();
          _soforAdiController.clear();
          _soforTelController.clear();
          _cikisIl = null;
          _cikisIlce = null;
          _secilenUrun = null;
        });
      }
    } catch (e) {
      debugPrint("Kayıt hatası: $e");
    }
  }

  void _snack(String mesaj, Color renk) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(children: [
          Icon(
            renk == _AC.safeGreen
                ? Icons.check_circle_outline
                : Icons.warning_amber_rounded,
            color: Colors.white, size: 16,
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(mesaj)),
        ]),
        backgroundColor: renk,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  @override
  void dispose() {
    _plakaController.dispose();
    _soforAdiController.dispose();
    _soforTelController.dispose();
    _miktarController.dispose();
    _ozelUrunController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _AC.bgPrimary,
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [_AC.navyDeep, _AC.navyMid, Color(0xFF1F4E79)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        title: Row(children: [
          Container(
            width: 8, height: 8,
            decoration: BoxDecoration(
              color: _AC.safeGreen,
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(
                color: Color.fromRGBO(39, 174, 96, 0.6),
                blurRadius: 6, spreadRadius: 2,
              )],
            ),
          ),
          const SizedBox(width: 10),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("ARAÇ & SEVKİYAT KAYDI",
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800,
                      color: Colors.white, letterSpacing: 0.4)),
              Text("YARDIM KURULUŞU PANELİ",
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.w500,
                      color: Color(0xFF9DB8D0), letterSpacing: 1.0)),
            ],
          ),
        ]),
        backgroundColor: Colors.transparent,
        elevation: 0,
        toolbarHeight: 56,
        actions: [
          Center(
            child: Container(
              width: 34, height: 34,
              margin: const EdgeInsets.only(right: 10),
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0x33FFFFFF)),
                borderRadius: BorderRadius.circular(8),
              ),
              child: IconButton(
                icon: const Icon(Icons.logout_outlined, color: Colors.white, size: 17),
                onPressed: () async => await FirebaseAuth.instance.signOut(),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 32),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [           
              _sectionLabel("Araç Bilgileri", Icons.airport_shuttle_outlined, _AC.steel),
              _card(children: [
                Row(children: [
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: _plakaController,
                      textCapitalization: TextCapitalization.characters,
                      style: _fieldTextStyle,
                      decoration: _fieldDeco('Plaka', Icons.directions_car_outlined),
                      validator: (v) => v!.isEmpty ? 'Gerekli' : null,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 3,
                    child: DropdownButtonFormField<String>(
                      value: _secilenAracTipi,
                      style: _fieldTextStyle,
                      decoration: _fieldDeco('Araç Tipi', Icons.local_shipping_outlined),
                      dropdownColor: _AC.bgCard,
                      items: aracTipleri
                          .map((e) => DropdownMenuItem(value: e, child: Text(e, style: _fieldTextStyle)))
                          .toList(),
                      onChanged: (v) => setState(() => _secilenAracTipi = v!),
                    ),
                  ),
                ]),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _soforAdiController,
                  style: _fieldTextStyle,
                  decoration: _fieldDeco('Şoför Adı Soyadı', Icons.person_outline_rounded),
                  validator: (v) => v!.isEmpty ? 'Şoför adı gerekli' : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _soforTelController,
                  keyboardType: TextInputType.phone,
                  style: _fieldTextStyle,
                  decoration: _fieldDeco('Şoför Telefonu', Icons.phone_outlined),
                  validator: (v) => v!.isEmpty ? 'Telefon gerekli' : null,
                ),
              ]),

              const SizedBox(height: 14),
              _sectionLabel("Çıkış Konumu", Icons.pin_drop_outlined, _AC.safeGreen),
              _card(children: [
                DropdownButtonFormField<String>(
                  value: _cikisIl,
                  style: _fieldTextStyle,
                  decoration: _fieldDeco('Çıkış İli', Icons.location_city_outlined),
                  isExpanded: true,
                  dropdownColor: _AC.bgCard,
                  items: ilIlce.keys
                      .map((il) => DropdownMenuItem(value: il, child: Text(il, style: _fieldTextStyle)))
                      .toList(),
                  onChanged: (v) => setState(() { _cikisIl = v; _cikisIlce = null; }),
                ),
                if (_cikisIl != null) ...[
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: _cikisIlce,
                    style: _fieldTextStyle,
                    decoration: _fieldDeco('Çıkış İlçesi', Icons.place_outlined),
                    isExpanded: true,
                    dropdownColor: _AC.bgCard,
                    items: (ilIlce[_cikisIl] ?? [])
                        .map((ilce) => DropdownMenuItem(value: ilce, child: Text(ilce, style: _fieldTextStyle)))
                        .toList(),
                    onChanged: (v) => setState(() => _cikisIlce = v),
                  ),
                ],
              ]),

              const SizedBox(height: 14),
              _sectionLabel("Ürün Ekle", Icons.add_box_outlined, _AC.warningAmber),
              _card(children: [
                _adimBasligi("1", "Kategori Seçin"),
                const SizedBox(height: 8),
                _buildKategoriSecici(),

                const SizedBox(height: 14),
                _adimBasligi("2", "Ürün Seçin"),
                const SizedBox(height: 8),
                _buildUrunSecici(),

                const SizedBox(height: 14),
                _adimBasligi("3", "Miktar & Ambalaj"),
                const SizedBox(height: 8),
                Row(children: [
                  Expanded(
                    flex: 2,
                    child: TextField(
                      controller: _miktarController,
                      style: _fieldTextStyle,
                      decoration: _fieldDeco('Adet', Icons.numbers_outlined),
                      keyboardType: TextInputType.number,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                ]),
                const SizedBox(height: 12),
                Row(children: [
                  Icon(Icons.inventory_2_outlined, size: 13, color: _AC.txtMuted),
                  const SizedBox(width: 6),
                  Text("AMBALAJ TİPİ",
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700,
                          color: _AC.txtSecond, letterSpacing: 0.8)),
                  const SizedBox(width: 8),
                  Expanded(child: Container(height: 0.5, color: _AC.border)),
                ]),
                const SizedBox(height: 8),
                _buildAmbalajSecici(),

                if (_miktarController.text.isNotEmpty &&
                    int.tryParse(_miktarController.text) != null) ...[
                  const SizedBox(height: 10),
                  _buildHacimOnizleme(),
                ],

                const SizedBox(height: 10),
                Container(
                  decoration: BoxDecoration(
                    color: _bozulabilir
                        ? Color.fromRGBO(0, 151, 167, 0.07)
                        : _AC.bgPrimary,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: _bozulabilir
                          ? Color.fromRGBO(0, 151, 167, 0.35)
                          : _AC.border,
                    ),
                  ),
                  child: SwitchListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                    secondary: Icon(Icons.ac_unit_rounded,
                        color: _bozulabilir ? _AC.coldChain : _AC.txtMuted, size: 20),
                    title: Text("Bozulabilir Ürün",
                        style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                            color: _bozulabilir ? _AC.coldChain : _AC.txtPrimary)),
                    subtitle: Text(
                      _bozulabilir
                          ? "Soğuk hava deposu gerektirir"
                          : "Normal depolama yeterli",
                      style: TextStyle(
                          fontSize: 11,
                          color: _bozulabilir ? _AC.coldChain : _AC.txtMuted),
                    ),
                    value: _bozulabilir,
                    activeColor: _AC.coldChain,
                    onChanged: (v) => setState(() => _bozulabilir = v),
                  ),
                ),

                const SizedBox(height: 12),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _AC.warningAmber,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      elevation: 0,
                    ),
                    onPressed: _urunEkle,
                    icon: const Icon(Icons.add_shopping_cart_outlined, size: 17),
                    label: const Text("Ürünü Listeye Ekle",
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                  ),
                ),
              ]),
              if (_urunler.isNotEmpty) ...[
                const SizedBox(height: 14),
                _sectionLabel("Yüklü Ürünler (${_urunler.length})",
                    Icons.inventory_2_outlined, const Color(0xFF7B1FA2)),
                _buildToplamHacimKarti(),
                const SizedBox(height: 8),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _urunler.length,
                  itemBuilder: (context, i) => _buildUrunKarti(_urunler[i], i),
                ),
              ],

              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _AC.safeGreen,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  onPressed: _sevkiyatKaydet,
                  icon: const Icon(Icons.send_rounded, size: 18),
                  label: const Text("KAYDET VE ARACI YOLA ÇIKAR",
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800,
                          letterSpacing: 0.3)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  Widget _buildKategoriSecici() {
    final kategoriler = _IhtiyacListesi.kategoriler.keys.toList();
    final Map<String, IconData> kategoriIkon = {
      'Barınma' : Icons.home_outlined,
      'Yiyecek' : Icons.restaurant_outlined,
      'Giysi'   : Icons.checkroom_outlined,
      'Hijyen'  : Icons.clean_hands_outlined,
      'İlaç'    : Icons.medical_services_outlined,
      'Diğer'   : Icons.more_horiz_outlined,
    };
    final Map<String, Color> kategoriRenk = {
      'Barınma' : const Color(0xFF7B1FA2),
      'Yiyecek' : _AC.warningAmber,
      'Giysi'   : const Color(0xFF1565C0),
      'Hijyen'  : _AC.safeGreen,
      'İlaç'    : _AC.alertRed,
      'Diğer'   : _AC.txtSecond,
    };

    return Wrap(
      spacing: 7,
      runSpacing: 7,
      children: kategoriler.map((kat) {
        final sel = _secilenKategori == kat;
        final renk = kategoriRenk[kat] ?? _AC.steel;
        return GestureDetector(
          onTap: () => _kategoriDegistir(kat),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: sel ? renk : _AC.bgPrimary,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                  color: sel ? renk : _AC.border,
                  width: sel ? 0 : 1),
              boxShadow: sel ? [
                BoxShadow(
                  color: Color.fromRGBO(renk.red, renk.green, renk.blue, 0.3),
                  blurRadius: 6, offset: const Offset(0, 2),
                )
              ] : [],
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(kategoriIkon[kat] ?? Icons.category_outlined,
                  size: 14,
                  color: sel ? Colors.white : _AC.txtMuted),
              const SizedBox(width: 5),
              Text(kat,
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: sel ? Colors.white : _AC.txtPrimary)),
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
        style: _fieldTextStyle,
        decoration: _fieldDeco('Ürün Adı Yazın', Icons.edit_outlined),
        onChanged: (_) => setState(() {}),
      );
    }

    final urunler = _filtreliUrunler;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          style: const TextStyle(fontSize: 13, color: _AC.txtPrimary),
          decoration: InputDecoration(
            hintText: 'Ürün ara...',
            hintStyle: const TextStyle(fontSize: 13, color: _AC.txtMuted),
            prefixIcon: const Icon(Icons.search, size: 18, color: _AC.txtMuted),
            suffixIcon: _urunArama.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear, size: 16, color: _AC.txtMuted),
                    onPressed: () => setState(() => _urunArama = ''),
                  )
                : null,
            filled: true,
            fillColor: _AC.bgPrimary,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: _AC.border)),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: _AC.border)),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: _AC.steel, width: 1.5)),
          ),
          onChanged: (v) => setState(() => _urunArama = v),
        ),
        const SizedBox(height: 8),

        if (_secilenUrun != null) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Color.fromRGBO(39, 174, 96, 0.08),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Color.fromRGBO(39, 174, 96, 0.3)),
            ),
            child: Row(children: [
              const Icon(Icons.check_circle_rounded,
                  size: 14, color: _AC.safeGreen),
              const SizedBox(width: 8),
              Expanded(
                child: Text(_secilenUrun!,
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: _AC.safeGreen)),
              ),
              GestureDetector(
                onTap: () => setState(() => _secilenUrun = null),
                child: const Icon(Icons.close, size: 14, color: _AC.safeGreen),
              ),
            ]),
          ),
          const SizedBox(height: 8),
        ],

        // Ürün listesi (sabit yükseklik, scroll'lanabilir)
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: _AC.border),
            borderRadius: BorderRadius.circular(10),
            color: _AC.bgCard,
          ),
          constraints: const BoxConstraints(maxHeight: 220),
          child: urunler.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(16),
                  child: Center(
                    child: Text(
                      '"$_urunArama" için ürün bulunamadı.',
                      style: const TextStyle(
                          fontSize: 12, color: _AC.txtMuted),
                    ),
                  ),
                )
              : ListView.separated(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  itemCount: urunler.length,
                  separatorBuilder: (_, __) =>
                      const Divider(height: 1, color: _AC.border),
                  itemBuilder: (context, i) {
                    final urun = urunler[i];
                    final sel = _secilenUrun == urun;
                    final bozulabilir =
                        _IhtiyacListesi.bozulabilirler.contains(urun);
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
                            color: sel ? _AC.navyMid : _AC.txtMuted,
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
                                        ? _AC.navyMid
                                        : _AC.txtPrimary)),
                          ),
                          if (bozulabilir)
                            const Icon(Icons.ac_unit_rounded,
                                size: 14, color: _AC.coldChain),
                        ]),
                      ),
                    );
                  },
                ),
        ),
        const SizedBox(height: 4),
        Row(children: [
          const Icon(Icons.info_outline, size: 11, color: _AC.txtMuted),
          const SizedBox(width: 4),
          Text(
            '${urunler.length} ürün listeleniyor',
            style: const TextStyle(fontSize: 11, color: _AC.txtMuted),
          ),
          if (_IhtiyacListesi.bozulabilirler
              .any((b) => (_IhtiyacListesi.kategoriler[_secilenKategori] ?? []).contains(b))) ...[
            const SizedBox(width: 12),
            const Icon(Icons.ac_unit_rounded, size: 11, color: _AC.coldChain),
            const SizedBox(width: 3),
            const Text('soğuk zincir gerektirir',
                style: TextStyle(fontSize: 11, color: _AC.coldChain)),
          ],
        ]),
      ],
    );
  }

  // ── Adım başlığı ──────────────────────────────────────────────
  Widget _adimBasligi(String no, String baslik) {
    return Row(children: [
      Container(
        width: 22, height: 22,
        decoration: BoxDecoration(
          color: _AC.navyMid,
          borderRadius: BorderRadius.circular(11),
        ),
        child: Center(
          child: Text(no,
              style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: Colors.white)),
        ),
      ),
      const SizedBox(width: 8),
      Text(baslik,
          style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: _AC.txtPrimary)),
    ]);
  }

  static const TextStyle _fieldTextStyle = TextStyle(
      fontSize: 13, fontWeight: FontWeight.w600, color: _AC.txtPrimary);

  InputDecoration _fieldDeco(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(fontSize: 12, color: _AC.txtSecond),
      prefixIcon: Icon(icon, size: 17, color: _AC.txtMuted),
      filled: true,
      fillColor: _AC.bgField,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: _AC.border)),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: _AC.border)),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: _AC.steel, width: 1.5)),
      errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: _AC.alertRed)),
    );
  }

  Widget _sectionLabel(String text, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: Color.fromRGBO(color.red, color.green, color.blue, 0.1),
            borderRadius: BorderRadius.circular(7),
          ),
          child: Icon(icon, size: 15, color: color),
        ),
        const SizedBox(width: 8),
        Text(text,
            style: TextStyle(
                fontSize: 13, fontWeight: FontWeight.w700,
                color: color, letterSpacing: 0.2)),
        const SizedBox(width: 10),
        Expanded(child: Container(height: 0.5, color: _AC.border)),
      ]),
    );
  }

  Widget _card({required List<Widget> children}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _AC.bgCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _AC.border),
        boxShadow: [
          BoxShadow(color: Color.fromRGBO(0, 0, 0, 0.03),
              blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
    );
  }

  Widget _buildAmbalajSecici() {
    return Wrap(
      spacing: 7,
      runSpacing: 7,
      children: ambalajlar.entries.map((entry) {
        final sel = _secilenAmbalaj == entry.key;
        return GestureDetector(
          onTap: () => setState(() => _secilenAmbalaj = entry.key),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: sel ? _AC.steel : _AC.bgPrimary,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                  color: sel ? _AC.steel : _AC.border,
                  width: sel ? 1.5 : 1),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(entry.value.ikon, size: 14,
                  color: sel ? Colors.white : _AC.txtMuted),
              const SizedBox(width: 5),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(entry.key,
                    style: TextStyle(
                        fontSize: 11, fontWeight: FontWeight.w700,
                        color: sel ? Colors.white : _AC.txtPrimary)),
                Text('${entry.value.birim} birim',
                    style: TextStyle(
                        fontSize: 9,
                        color: sel ? Colors.white70 : _AC.txtMuted)),
              ]),
            ]),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildHacimOnizleme() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: Color.fromRGBO(74, 144, 217, 0.07),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Color.fromRGBO(74, 144, 217, 0.25)),
      ),
      child: Row(children: [
        const Icon(Icons.calculate_outlined, size: 16, color: _AC.steel),
        const SizedBox(width: 8),
        Text(
          '${_miktarController.text} × ${ambalajlar[_secilenAmbalaj]!.birim} = ',
          style: const TextStyle(fontSize: 12, color: _AC.txtSecond),
        ),
        Text(
          '${_onizlemeHacim.toStringAsFixed(1)} birim',
          style: const TextStyle(
              fontSize: 13, fontWeight: FontWeight.w800, color: _AC.steel),
        ),
      ]),
    );
  }

  Widget _buildToplamHacimKarti() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: _AC.navyMid,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Row(children: [
            Icon(Icons.assessment_outlined, color: Colors.white, size: 18),
            SizedBox(width: 8),
            Text('Toplam Yük',
                style: TextStyle(fontWeight: FontWeight.w700,
                    color: Colors.white, fontSize: 13)),
          ]),
          Text('${_toplamHacim.toStringAsFixed(1)} birim',
              style: const TextStyle(
                  fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white)),
        ],
      ),
    );
  }

  Widget _buildUrunKarti(Map<String, dynamic> urun, int index) {
    final boz = urun['bozulabilir'] as bool? ?? false;
    final renk = boz ? _AC.coldChain : _AC.steel;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: _AC.bgCard,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _AC.border),
        boxShadow: [
          BoxShadow(color: Color.fromRGBO(0, 0, 0, 0.03),
              blurRadius: 6, offset: const Offset(0, 2)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Container(width: 4, color: renk),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 10, 8, 10),
                child: Row(children: [
                  Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: Color.fromRGBO(renk.red, renk.green, renk.blue, 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      boz ? Icons.ac_unit_rounded : Icons.inventory_2_outlined,
                      color: renk, size: 17,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(urun['urunAdi'],
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 13, color: _AC.txtPrimary)),
                      Text('${urun['kategori']} · ${urun['miktar']} adet · ${urun['ambalaj']}',
                          style: const TextStyle(fontSize: 11, color: _AC.txtSecond)),
                      Text('Hacim: ${(urun['hacim'] as double).toStringAsFixed(1)} birim',
                          style: const TextStyle(
                              fontSize: 11, color: _AC.steel, fontWeight: FontWeight.w600)),
                    ]),
                  ),
                  IconButton(
                    icon: const Icon(Icons.remove_circle_outline,
                        color: _AC.alertRed, size: 20),
                    onPressed: () => setState(() => _urunler.removeAt(index)),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ]),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}















