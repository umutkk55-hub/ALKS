import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'saha_colors.dart';

class IhtiyacHaritaSecimi extends StatefulWidget {
  final LatLng baslangicKonum;
  final double baslangicZoom;
  const IhtiyacHaritaSecimi({
    super.key,
    required this.baslangicKonum,
    required this.baslangicZoom,
  });

  @override
  State<IhtiyacHaritaSecimi> createState() => _IhtiyacHaritaSecimiState();
}

class _IhtiyacHaritaSecimiState extends State<IhtiyacHaritaSecimi> {
  LatLng? _seciliNokta;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("İhtiyaç Konumunu İşaretle",
            style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: Colors.white)),
        backgroundColor: SAC.navyDeep,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Stack(children: [
        GoogleMap(
          initialCameraPosition: CameraPosition(
              target: widget.baslangicKonum, zoom: widget.baslangicZoom),
          onTap: (konum) => setState(() => _seciliNokta = konum),
          markers: _seciliNokta == null
              ? {}
              : {
                  Marker(
                    markerId: const MarkerId('ihtiyac_konum'),
                    position: _seciliNokta!,
                    icon: BitmapDescriptor.defaultMarkerWithHue(
                        BitmapDescriptor.hueAzure),
                    infoWindow:
                        const InfoWindow(title: 'İhtiyaç Konumu'),
                  ),
                },
        ),
        Positioned(
          top: 14, left: 14, right: 14,
          child: Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: BoxDecoration(
              color: SAC.navyDeep.withOpacity(0.88),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(children: [
              Icon(
                _seciliNokta == null
                    ? Icons.touch_app_outlined
                    : Icons.check_circle_outline,
                color: _seciliNokta == null ? Colors.white70 : SAC.safeGreen,
                size: 16,
              ),
              const SizedBox(width: 9),
              Text(
                _seciliNokta == null
                    ? "Tam konuma dokunun"
                    : "Konum seçildi — onaylamak için butona basın",
                style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.white),
              ),
            ]),
          ),
        ),
      ]),
      floatingActionButton: _seciliNokta != null
          ? FloatingActionButton.extended(
              backgroundColor: SAC.safeGreen,
              foregroundColor: Colors.white,
              onPressed: () => Navigator.pop(context, _seciliNokta),
              icon: const Icon(Icons.check_circle_outline, size: 18),
              label: const Text("Konumu Onayla",
                  style: TextStyle(fontWeight: FontWeight.w700)),
              elevation: 2,
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}
