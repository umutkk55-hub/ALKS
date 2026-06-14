import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'app_theme.dart';

class HaritaTab extends StatefulWidget {
  const HaritaTab({super.key});

  @override
  State<HaritaTab> createState() => _HaritaTabState();
}

class _HaritaTabState extends State<HaritaTab> {
  GoogleMapController? _mapController;
  final Set<Marker> _markers = {};
  bool _yuklendi = false;

  @override
  void initState() {
    super.initState();
    _depolariYukle();
  }

  Future<void> _depolariYukle() async {
    final snapshot = await FirebaseFirestore.instance.collection('warehouses').get();
    final Set<Marker> yeniMarkers = {};

    for (final doc in snapshot.docs) {
      final data = doc.data();
      if (!data.containsKey('konum')) continue;

      final GeoPoint konum = data['konum'];
      final kapasite = (data['kapasite'] as num).toDouble();
      final doluluk = data.containsKey('doluluk')
          ? (data['doluluk'] as num).toDouble()
          : 0.0;
      final oran = kapasite > 0 ? (doluluk / kapasite).clamp(0.0, 1.0) : 0.0;

      double hue;
      if (oran < 0.6) {
        hue = BitmapDescriptor.hueGreen;
      } else if (oran < 0.85) {
        hue = BitmapDescriptor.hueOrange;
      } else {
        hue = BitmapDescriptor.hueRed;
      }

      yeniMarkers.add(Marker(
        markerId: MarkerId(doc.id),
        position: LatLng(konum.latitude, konum.longitude),
        icon: BitmapDescriptor.defaultMarkerWithHue(hue),
        infoWindow: InfoWindow(
          title: '${data['il']} / ${data['ilce']}',
          snippet:
              '${data['depoAdi']} · %${(oran * 100).toStringAsFixed(0)} dolu',
        ),
      ));
    }

    if (mounted) {
      setState(() {
        _markers.clear();
        _markers.addAll(yeniMarkers);
        _yuklendi = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        GoogleMap(
          initialCameraPosition: const CameraPosition(
            target: LatLng(38.9637, 35.2433),
            zoom: 5.5,
          ),
          markers: _markers,
          onMapCreated: (controller) => _mapController = controller,
          myLocationButtonEnabled: false,
        ),
        // Yenile butonu
        Positioned(
          top: 12,
          right: 12,
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.navyDeep.withOpacity(0.9),
              borderRadius: BorderRadius.circular(8),
            ),
            child: IconButton(
              icon: const Icon(Icons.refresh_rounded, color: Colors.white, size: 18),
              onPressed: () {
                setState(() {
                  _markers.clear();
                  _yuklendi = false;
                });
                _depolariYukle();
              },
              padding: const EdgeInsets.all(8),
              constraints: const BoxConstraints(),
            ),
          ),
        ),
        Positioned(
          bottom: 20,
          left: 12,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.navyDeep.withOpacity(0.88),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0x33FFFFFF)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildLegendItem(AppColors.safeGreen, 'Müsait  < %60'),
                const SizedBox(height: 5),
                _buildLegendItem(AppColors.warningAmber, 'Dolmak üzere  %60–85'),
                const SizedBox(height: 5),
                _buildLegendItem(AppColors.alertRed, 'Dolu  > %85'),
                const SizedBox(height: 8),
                Container(height: 1, color: const Color(0x33FFFFFF)),
                const SizedBox(height: 6),
                Row(children: [
                  const Icon(Icons.warehouse_outlined,
                      size: 11, color: Color(0xFF9DB8D0)),
                  const SizedBox(width: 4),
                  Text('${_markers.length} depo izleniyor',
                      style: const TextStyle(
                          fontSize: 10, color: Color(0xFF9DB8D0))),
                ]),
              ],
            ),
          ),
        ),
        if (!_yuklendi)
          Container(
            color: Colors.black26,
            child: const Center(
                child: CircularProgressIndicator(color: Colors.white)),
          ),
      ],
    );
  }

  Widget _buildLegendItem(Color renk, String etiket) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8, height: 8,
          decoration: BoxDecoration(color: renk, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(etiket,
            style: const TextStyle(fontSize: 11, color: Colors.white70)),
      ],
    );
  }
}
