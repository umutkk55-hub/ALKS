import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'depo_colors.dart';
import 'depo_widgets.dart';

class StokKarsilamaSayfasi extends StatefulWidget {
  final String talepId;
  final Map<String, dynamic> talepData;
  final String currentUid;

  const StokKarsilamaSayfasi({
    super.key,
    required this.talepId,
    required this.talepData,
    required this.currentUid,
  });

  @override
  State<StokKarsilamaSayfasi> createState() => _StokKarsilamaSayfasiState();
}

class _StokKarsilamaSayfasiState extends State<StokKarsilamaSayfasi> {
  List<Map<String, dynamic>> _stoklar = [];
  bool _yukleniyor = true;
  Map<String, dynamic>? _secilenStok;
  int _secilenMiktar = 0;
  final TextEditingController _miktarController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _stoklariYukle();
  }

  @override
  void dispose() {
    _miktarController.dispose();
    super.dispose();
  }

  Future<void> _stoklariYukle() async {
    final atananDepoId = widget.talepData['atananDepoId'] as String?;
    if (atananDepoId == null || atananDepoId.isEmpty) {
      setState(() => _yukleniyor = false);
      return;
    }

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('warehouses')
          .doc(atananDepoId)
          .collection('stoklar')
          .get();

      final stoklar = snapshot.docs
          .map((doc) => {'docId': doc.id, 'warehouseDocId': atananDepoId, ...doc.data()})
          .where((s) => (s['miktar'] as num? ?? 0) > 0)
          .toList();

      final ihtiyacTuru = (widget.talepData['ihtiyacTuru'] as String? ?? '').toUpperCase();
      Map<String, dynamic>? otomatikSecim;
      for (final stok in stoklar) {
        final urunAdi = (stok['urunAdi'] as String? ?? '').toUpperCase();
        if (urunAdi.contains(ihtiyacTuru) || ihtiyacTuru.contains(urunAdi)) {
          otomatikSecim = stok;
          break;
        }
      }

      final talepMiktar = (widget.talepData['miktar'] is int)
          ? widget.talepData['miktar'] as int
          : int.tryParse(widget.talepData['miktar']?.toString() ?? '0') ?? 0;

      setState(() {
        _stoklar = stoklar;
        _yukleniyor = false;
        if (otomatikSecim != null) {
          _secilenStok = otomatikSecim;
          final stokMiktar = (otomatikSecim['miktar'] as num).toInt();
          _secilenMiktar = talepMiktar.clamp(0, stokMiktar);
          _miktarController.text = _secilenMiktar.toString();
        }
      });
    } catch (e) {
      debugPrint("Stok yükleme hatası: $e");
      setState(() => _yukleniyor = false);
    }
  }

  Future<void> _karsilamaOnayla() async {
    if (_secilenStok == null || _secilenMiktar <= 0) return;

    final stokMiktar = (_secilenStok!['miktar'] as num).toInt();
    if (_secilenMiktar > stokMiktar) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text("Stokta yalnızca $stokMiktar adet mevcut."),
        backgroundColor: AppColors.alertRed,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ));
      return;
    }

    final onay = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        backgroundColor: AppColors.bgCard,
        title: const Text("Karşılamayı Onayla",
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
        content: Text(
          "${_secilenStok!['urunAdi']} — $_secilenMiktar adet stoktan düşülecek ve talep tamamlandı olarak işaretlenecek.",
          style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text("İptal", style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.safeGreen,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              elevation: 0,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text("Onayla", style: TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );

    if (onay != true) return;

    try {
      final warehouseDocId = _secilenStok!['warehouseDocId'] as String;
      final stokDocId = _secilenStok!['docId'] as String;
      final yeniMiktar = stokMiktar - _secilenMiktar;

      if (yeniMiktar <= 0) {
        await FirebaseFirestore.instance
            .collection('warehouses')
            .doc(warehouseDocId)
            .collection('stoklar')
            .doc(stokDocId)
            .delete();
      } else {
        await FirebaseFirestore.instance
            .collection('warehouses')
            .doc(warehouseDocId)
            .collection('stoklar')
            .doc(stokDocId)
            .update({'miktar': yeniMiktar});
      }

      await FirebaseFirestore.instance
          .collection('ihtiyac_talepleri')
          .doc(widget.talepId)
          .update({
        'durum': 'Tamamlandı',
        'tamamlanmaTarihi': FieldValue.serverTimestamp(),
        'tamamlayanDepoSorumlusuId': widget.currentUid,
        'karsilananUrun': _secilenStok!['urunAdi'],
        'karsilananMiktar': _secilenMiktar,
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Row(children: [
            const Icon(Icons.check_circle_outline, color: Colors.white, size: 16),
            const SizedBox(width: 8),
            Expanded(child: Text("${_secilenStok!['urunAdi']} — $_secilenMiktar adet karşılandı.")),
          ]),
          backgroundColor: AppColors.safeGreen,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ));
        Navigator.pop(context);
      }
    } catch (e) {
      debugPrint("Karşılama hatası: $e");
    }
  }

  Color _dolulukRengi(int mevcut, int talepMiktar) {
    if (mevcut >= talepMiktar) return AppColors.safeGreen;
    if (mevcut > 0) return AppColors.warningAmber;
    return AppColors.alertRed;
  }

  @override
  Widget build(BuildContext context) {
    final ihtiyacTuru = widget.talepData['ihtiyacTuru'] ?? 'Belirtilmemiş';
    final talepMiktar = (widget.talepData['miktar'] is int)
        ? widget.talepData['miktar'] as int
        : int.tryParse(widget.talepData['miktar']?.toString() ?? '0') ?? 0;
    final atananDepoAd = widget.talepData['atananDepoAd'] as String? ?? 'Depo';
    final aciliyet = widget.talepData['aciliyetSeviyesi'] ?? 'Orta';
    final Color aciliyetRenk = aciliyet == 'Kritik'
        ? AppColors.alertRed
        : aciliyet == 'Yüksek'
            ? AppColors.warningAmber
            : aciliyet == 'Orta'
                ? AppColors.steelAccent
                : AppColors.safeGreen;

    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      appBar: AppBar(
        title: const Text("Stoktan Karşıla",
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
              Row(children: [
                Expanded(
                  child: Text(ihtiyacTuru,
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17, color: Colors.white)),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: aciliyetRenk.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: aciliyetRenk.withOpacity(0.5)),
                  ),
                  child: Text(aciliyet.toUpperCase(),
                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: aciliyetRenk)),
                ),
              ]),
              const SizedBox(height: 8),
              Row(children: [
                const Icon(Icons.inventory_2_outlined, size: 13, color: Color(0xFF9DB8D0)),
                const SizedBox(width: 5),
                Text("İstenen miktar: $talepMiktar adet",
                    style: const TextStyle(fontSize: 12, color: Color(0xFF9DB8D0))),
              ]),
              const SizedBox(height: 4),
              Row(children: [
                const Icon(Icons.warehouse_outlined, size: 13, color: Color(0xFF9DB8D0)),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(atananDepoAd,
                      style: const TextStyle(fontSize: 12, color: Color(0xFF9DB8D0)),
                      overflow: TextOverflow.ellipsis),
                ),
              ]),
              Row(children: [
                const Icon(Icons.location_on_outlined, size: 13, color: Color(0xFF9DB8D0)),
                const SizedBox(width: 5),
                Text(
                  "${widget.talepData['il'] ?? ''} / ${widget.talepData['ilce'] ?? ''} / ${widget.talepData['mahalle'] ?? ''}",
                  style: const TextStyle(fontSize: 12, color: Color(0xFF9DB8D0)),
                ),
              ]),
            ]),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Row(children: [
            const Icon(Icons.warehouse_outlined, size: 14, color: AppColors.steelAccent),
            const SizedBox(width: 8),
            Text("DEPODAKI STOKLAR".toUpperCase(), style: AppText.sectionHeader),
            const SizedBox(width: 12),
            Expanded(child: Container(height: 1, color: AppColors.border)),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 16, bottom: 8),
          child: Row(children: const [
            Icon(Icons.info_outline, size: 11, color: AppColors.textMuted),
            SizedBox(width: 4),
            Text("Karşılamak istediğiniz ürünü seçin", style: AppText.dataSmall),
          ]),
        ),
        Expanded(
          child: _yukleniyor
              ? const Center(child: CircularProgressIndicator(color: AppColors.steelAccent))
              : _stoklar.isEmpty
                  ? Center(
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: const [
                        Icon(Icons.inventory_2_outlined, size: 40, color: AppColors.textMuted),
                        SizedBox(height: 12),
                        Text("Bu depoda stok bulunamadı.",
                            style: TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.w600)),
                      ]),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      itemCount: _stoklar.length,
                      itemBuilder: (context, i) {
                        final stok = _stoklar[i];
                        final isSelected = _secilenStok?['docId'] == stok['docId'];
                        final stokMiktar = (stok['miktar'] as num).toInt();
                        final bozulabilir = stok['bozulabilir'] as bool? ?? false;
                        final renk = bozulabilir ? AppColors.coldChain : AppColors.general;
                        final durumRenk = _dolulukRengi(stokMiktar, talepMiktar);

                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _secilenStok = stok;
                              _secilenMiktar = talepMiktar.clamp(0, stokMiktar);
                              _miktarController.text = _secilenMiktar.toString();
                            });
                          },
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isSelected ? AppColors.navyMid.withOpacity(0.06) : AppColors.bgCard,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected ? AppColors.navyMid : AppColors.border,
                                width: isSelected ? 2 : 1,
                              ),
                              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 2))],
                            ),
                            child: Row(children: [
                              Icon(
                                isSelected ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                                size: 18,
                                color: isSelected ? AppColors.navyMid : AppColors.textMuted,
                              ),
                              const SizedBox(width: 10),
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: renk.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(bozulabilir ? Icons.ac_unit_rounded : Icons.category_outlined, size: 16, color: renk),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Text(stok['urunAdi'] ?? '',
                                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700,
                                          color: isSelected ? AppColors.navyMid : AppColors.textPrimary)),
                                  if (stok['kategori'] != null)
                                    Text(stok['kategori'], style: AppText.cardSubtitle),
                                ]),
                              ),
                              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                                Text('$stokMiktar',
                                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: durumRenk)),
                                const Text("adet mevcut", style: AppText.dataSmall),
                                if (stokMiktar < talepMiktar)
                                  const Text("Yetersiz!",
                                      style: TextStyle(fontSize: 10, color: AppColors.warningAmber, fontWeight: FontWeight.w700)),
                              ]),
                            ]),
                          ),
                        );
                      },
                    ),
        ),
        if (_secilenStok != null)
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            decoration: const BoxDecoration(
              color: AppColors.bgCard,
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.bgPrimary,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(children: [
                  const Icon(Icons.check_circle_rounded, size: 14, color: AppColors.navyMid),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(_secilenStok!['urunAdi'] ?? '',
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.navyMid)),
                  ),
                  Text("Mevcut: ${(_secilenStok!['miktar'] as num).toInt()} adet",
                      style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
                ]),
              ),
              const SizedBox(height: 10),
              Row(children: [
                const Text("Karşılanacak miktar:",
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                const Spacer(),
                MiktarButon(
                  icon: Icons.remove,
                  onTap: () {
                    if (_secilenMiktar > 1) {
                      setState(() { _secilenMiktar--; _miktarController.text = _secilenMiktar.toString(); });
                    }
                  },
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 64,
                  child: TextField(
                    controller: _miktarController,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.symmetric(vertical: 8),
                      filled: true,
                      fillColor: AppColors.bgPrimary,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.border)),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.border)),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.steelAccent, width: 1.5)),
                    ),
                    onChanged: (v) {
                      final parsed = int.tryParse(v) ?? 0;
                      final max = (_secilenStok!['miktar'] as num).toInt();
                      setState(() { _secilenMiktar = parsed.clamp(0, max); });
                    },
                  ),
                ),
                const SizedBox(width: 8),
                MiktarButon(
                  icon: Icons.add,
                  onTap: () {
                    final max = (_secilenStok!['miktar'] as num).toInt();
                    if (_secilenMiktar < max) {
                      setState(() { _secilenMiktar++; _miktarController.text = _secilenMiktar.toString(); });
                    }
                  },
                ),
              ]),
              const SizedBox(height: 10),
              if (talepMiktar > 0)
                Text(
                  _secilenMiktar >= talepMiktar
                      ? "✓ Talebin tamamı karşılanıyor ($talepMiktar adet)"
                      : "⚠ Talep miktarı $talepMiktar adet — kısmi karşılama",
                  style: TextStyle(
                    fontSize: 11, fontWeight: FontWeight.w600,
                    color: _secilenMiktar >= talepMiktar ? AppColors.safeGreen : AppColors.warningAmber,
                  ),
                ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _secilenMiktar > 0 ? AppColors.safeGreen : AppColors.textMuted,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    elevation: 0,
                  ),
                  icon: const Icon(Icons.check_circle_outline, size: 16),
                  label: Text(
                    _secilenMiktar > 0 ? "$_secilenMiktar Adet Karşıla — Tamamlandı" : "Miktar seçin",
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                  ),
                  onPressed: _secilenMiktar > 0 ? _karsilamaOnayla : null,
                ),
              ),
            ]),
          ),
      ]),
    );
  }
}
