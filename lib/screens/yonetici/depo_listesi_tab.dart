import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'app_theme.dart';
import 'shared_widgets.dart';

class DepoListesiTab extends StatelessWidget {
  const DepoListesiTab({super.key});

  IconData _depoIkonu(String tip) {
    switch (tip) {
      case 'Soğuk Hava Deposu':      return Icons.ac_unit_rounded;
      case 'Tıbbi Malzeme Deposu':   return Icons.medical_services_rounded;
      case 'Çadır/Barınma Deposu':  return Icons.home_rounded;
      case 'Giysi & Eşya':           return Icons.checkroom_rounded;
      default:                        return Icons.warehouse_rounded;
    }
  }

  Color _depoRengi(String tip) {
    switch (tip) {
      case 'Soğuk Hava Deposu':      return AppColors.coldChain;
      case 'Tıbbi Malzeme Deposu':   return AppColors.medical;
      case 'Çadır/Barınma Deposu':  return AppColors.shelter;
      case 'Giysi & Eşya':           return AppColors.clothing;
      default:                        return AppColors.general;
    }
  }

  Color _dolulukRengi(double oran) {
    if (oran < 0.6) return AppColors.safeGreen;
    if (oran < 0.85) return AppColors.warningAmber;
    return AppColors.alertRed;
  }

  Future<void> _depoSil(
      BuildContext context, String depoId, String depoAdi) async {
    final onay = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Row(children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.alertRed.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Icon(Icons.delete_outline,
                color: AppColors.alertRed, size: 16),
          ),
          const SizedBox(width: 10),
          const Text('Depoyu Sil',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
        ]),
        content: Text(
            '"$depoAdi" deposunu kalıcı olarak silmek istediğinize emin misiniz?',
            style: const TextStyle(fontSize: 13)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('İptal',
                style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.alertRed,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
              elevation: 0,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sil', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (onay == true) {
      await FirebaseFirestore.instance
          .collection('warehouses')
          .doc(depoId)
          .delete();
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('warehouses')
          .orderBy('il')
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
              child: CircularProgressIndicator(color: AppColors.steelAccent));
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.bgCard,
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFFDDE4ED)),
                  ),
                  child: const Icon(Icons.warehouse_outlined,
                      size: 40, color: AppColors.textMuted),
                ),
                const SizedBox(height: 16),
                const Text("Henüz depo eklenmemiş.",
                    style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary)),
                const SizedBox(height: 6),
                const Text('"Depo Ekle" sekmesinden yeni depo tanımlayabilirsiniz.',
                    style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
          itemCount: snapshot.data!.docs.length,
          itemBuilder: (context, index) {
            final depo = snapshot.data!.docs[index];
            final data = depo.data() as Map<String, dynamic>;
            final tip = data['depoTipi'] as String? ?? 'Genel/Kuru Gıda';
            final kapasite = (data['kapasite'] as num).toDouble();
            final doluluk = data.containsKey('doluluk')
                ? (data['doluluk'] as num).toDouble()
                : 0.0;
            final dolulukOrani =
                kapasite > 0 ? (doluluk / kapasite).clamp(0.0, 1.0) : 0.0;
            final renk = _depoRengi(tip);
            final durumRenk = _dolulukRengi(dolulukOrani);

            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: AppColors.bgCard,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFDDE4ED)),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 8,
                      offset: const Offset(0, 2)),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(width: 4, color: renk),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(children: [
                                Container(
                                  padding: const EdgeInsets.all(7),
                                  decoration: BoxDecoration(
                                    color: renk.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(_depoIkonu(tip), color: renk, size: 16),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text("${data['il']} · ${data['ilce']}",
                                          style: AppTextStyles.cardTitle),
                                      const SizedBox(height: 2),
                                      Text("${data['depoAdi']}",
                                          style: AppTextStyles.cardSubtitle),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    StatusBadge(
                                      label: dolulukOrani < 0.6
                                          ? "Müsait"
                                          : dolulukOrani < 0.85
                                              ? "Dolmak üzere"
                                              : "Dolu",
                                      color: durumRenk,
                                    ),
                                    const SizedBox(height: 6),
                                    GestureDetector(
                                      onTap: () => _depoSil(
                                          context, depo.id, data['depoAdi']),
                                      child: Container(
                                        padding: const EdgeInsets.all(4),
                                        child: const Icon(Icons.delete_outline,
                                            size: 17,
                                            color: AppColors.textMuted),
                                      ),
                                    ),
                                  ],
                                ),
                              ]),
                              const SizedBox(height: 12),
                              Row(children: [
                                Text(
                                  "${doluluk.toStringAsFixed(0)}",
                                  style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                      color: durumRenk),
                                ),
                                Text(" / ${kapasite.toStringAsFixed(0)} birim",
                                    style: AppTextStyles.cardSubtitle),
                                const Spacer(),
                                Text(
                                  "%${(dolulukOrani * 100).toStringAsFixed(0)}",
                                  style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: durumRenk),
                                ),
                              ]),
                              const SizedBox(height: 6),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(3),
                                child: LinearProgressIndicator(
                                  value: dolulukOrani,
                                  minHeight: 5,
                                  backgroundColor: const Color(0xFFEEF2F7),
                                  valueColor:
                                      AlwaysStoppedAnimation<Color>(durumRenk),
                                ),
                              ),
                              const SizedBox(height: 10),
                              GestureDetector(
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => DepoStokSayfasi(
                                      warehouseId: depo.id,
                                      depoAdi:
                                          "${data['il']} · ${data['ilce']} / ${data['depoAdi']}",
                                    ),
                                  ),
                                ),
                                child: Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 9, horizontal: 14),
                                  decoration: BoxDecoration(
                                    color: AppColors.bgPrimary,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                        color: const Color(0xFFDDE4ED)),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.inventory_2_outlined,
                                          size: 14, color: AppColors.navyMid),
                                      const SizedBox(width: 6),
                                      Text("Stok Listesini Görüntüle",
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.navyMid,
                                          )),
                                    ],
                                  ),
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
            );
          },
        );
      },
    );
  }
}
class DepoStokSayfasi extends StatelessWidget {
  final String warehouseId;
  final String depoAdi;

  const DepoStokSayfasi({
    super.key,
    required this.warehouseId,
    required this.depoAdi,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Stok Listesi",
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: Colors.white)),
            Text(depoAdi,
                style: const TextStyle(
                    fontSize: 11, color: Color(0xFF9DB8D0)),
                overflow: TextOverflow.ellipsis),
          ],
        ),
        backgroundColor: AppColors.navyDeep,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('warehouses')
            .doc(warehouseId)
            .collection('stoklar')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
                child: CircularProgressIndicator(color: AppColors.steelAccent));
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.bgCard,
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFFDDE4ED)),
                    ),
                    child: const Icon(Icons.inventory_2_outlined,
                        size: 40, color: AppColors.textMuted),
                  ),
                  const SizedBox(height: 16),
                  const Text("Bu depoda kayıtlı stok bulunmuyor.",
                      style: TextStyle(color: AppColors.textSecondary)),
                ],
              ),
            );
          }

          final stoklar = snapshot.data!.docs;
          final toplamHacim = stoklar.fold<double>(0.0, (sum, s) {
            final data = s.data() as Map<String, dynamic>;
            return sum + (data.containsKey('hacim')
                ? (data['hacim'] as num).toDouble()
                : 0.0);
          });

          return Column(
            children: [
              Container(
                margin: const EdgeInsets.all(12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.navyDeep,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("${stoklar.length} ürün çeşidi",
                            style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                fontSize: 15)),
                        const SizedBox(height: 2),
                        Text(
                            "Toplam hacim: ${toplamHacim.toStringAsFixed(1)} birim",
                            style: const TextStyle(
                                fontSize: 12, color: Color(0xFF9DB8D0))),
                      ],
                    ),
                  ),
                  const Icon(Icons.warehouse_outlined,
                      color: Color(0xFF4A6F8A), size: 28),
                ]),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
                  itemCount: stoklar.length,
                  itemBuilder: (context, i) {
                    final stok = stoklar[i];
                    final data = stok.data() as Map<String, dynamic>;
                    final bozulabilir = data['bozulabilir'] as bool? ?? false;
                    final hacim = data.containsKey('hacim')
                        ? (data['hacim'] as num).toDouble()
                        : 0.0;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.bgCard,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFDDE4ED)),
                      ),
                      child: Row(children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: bozulabilir
                                ? AppColors.coldChain.withOpacity(0.1)
                                : AppColors.general.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            bozulabilir
                                ? Icons.ac_unit_rounded
                                : Icons.category_outlined,
                            size: 18,
                            color: bozulabilir
                                ? AppColors.coldChain
                                : AppColors.general,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(data['urunAdi'] ?? '',
                                  style: AppTextStyles.cardTitle),
                              Text(
                                "${data['kategori'] ?? ''}${data.containsKey('ambalaj') ? ' · ${data['ambalaj']}' : ''}",
                                style: AppTextStyles.cardSubtitle,
                              ),
                              if (hacim > 0)
                                Text("Hacim: ${hacim.toStringAsFixed(1)} birim",
                                    style: const TextStyle(
                                        fontSize: 11,
                                        color: AppColors.steelAccent)),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text("${data['miktar']}",
                                style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.safeGreen)),
                            const Text("adet", style: AppTextStyles.dataSmall),
                          ],
                        ),
                      ]),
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
