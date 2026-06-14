import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'app_theme.dart';

class HaritaSecimEkrani extends StatefulWidget {
  const HaritaSecimEkrani({super.key});

  @override
  State<HaritaSecimEkrani> createState() => _HaritaSecimEkraniState();
}

class _HaritaSecimEkraniState extends State<HaritaSecimEkrani> {
  LatLng? _seciliNokta;

  final CameraPosition _baslangicKonumu = const CameraPosition(
    target: LatLng(39.92077, 32.85411),
    zoom: 5.5,
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Depo Konumunu İşaretle",
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
        backgroundColor: AppColors.navyDeep,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: _baslangicKonumu,
            onTap: (LatLng konum) => setState(() => _seciliNokta = konum),
            markers: _seciliNokta == null
                ? {}
                : {
                    Marker(
                      markerId: const MarkerId('depo_konumu'),
                      position: _seciliNokta!,
                      infoWindow: const InfoWindow(title: 'Yeni Depo Konumu'),
                    ),
                  },
          ),
          if (_seciliNokta == null)
            Positioned(
              top: 16,
              left: 16,
              right: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.navyDeep.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.touch_app_outlined, color: Colors.white70, size: 16),
                    SizedBox(width: 10),
                    Text(
                      "Harita üzerinde depo konumuna dokunun.",
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 13),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: _seciliNokta != null
          ? FloatingActionButton.extended(
              backgroundColor: AppColors.safeGreen,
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
