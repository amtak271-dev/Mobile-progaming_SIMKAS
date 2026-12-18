import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

class LocationPage extends StatefulWidget {
  final Widget Function() onContinue;

  const LocationPage({super.key, required this.onContinue});

  @override
  State<LocationPage> createState() => _LocationPageState();
}

class _LocationPageState extends State<LocationPage> {
  bool isLoading = false;
  Position? position;
  String? errorMessage;

  static const Color green = Color(0xFF4E6544);
  static const Color cream = Color(0xFFF7F4ED);
  static const Color sage = Color(0xFF8FA882);

  Future<void> getCurrentLocation() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
      position = null;
    });

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw Exception('GPS perangkat belum aktif. Aktifkan lokasi/GPS terlebih dahulu.');
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        throw Exception('Izin lokasi ditolak. Izinkan akses lokasi untuk melanjutkan.');
      }

      if (permission == LocationPermission.deniedForever) {
        throw Exception('Izin lokasi ditolak permanen. Buka Pengaturan aplikasi dan aktifkan izin Lokasi.');
      }

      final result = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 25),
        ),
      );

      if (!mounted) return;
      setState(() => position = result);
    } catch (e) {
      if (!mounted) return;
      setState(() => errorMessage = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  void continueToDashboard() {
    if (position == null) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => widget.onContinue()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 88,
                    height: 88,
                    decoration: BoxDecoration(
                      color: const Color(0xFFC7D3C0),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: const Icon(Icons.location_on_rounded, size: 48, color: green),
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'Aktifkan Lokasi',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: green),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'SIMKAS membutuhkan akses lokasi perangkat untuk mendapatkan titik koordinat GPS kamu sebelum masuk ke dashboard.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14, height: 1.5, color: Colors.black54),
                  ),
                  const SizedBox(height: 25),
                  if (position != null)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(17),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: sage),
                      ),
                      child: Column(
                        children: [
                          const Icon(Icons.check_circle, color: green, size: 30),
                          const SizedBox(height: 8),
                          const Text('Lokasi berhasil ditemukan', style: TextStyle(fontWeight: FontWeight.bold, color: green)),
                          const SizedBox(height: 13),
                          _coordinateRow('Latitude', position!.latitude.toStringAsFixed(6)),
                          const SizedBox(height: 8),
                          _coordinateRow('Longitude', position!.longitude.toStringAsFixed(6)),
                          const SizedBox(height: 8),
                          _coordinateRow('Akurasi', '${position!.accuracy.toStringAsFixed(1)} meter'),
                        ],
                      ),
                    ),
                  if (errorMessage != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(12)),
                      child: Text(errorMessage!, style: TextStyle(color: Colors.red.shade800, fontSize: 12), textAlign: TextAlign.center),
                    ),
                  ],
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: isLoading ? null : getCurrentLocation,
                      icon: isLoading
                          ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : const Icon(Icons.my_location),
                      label: Text(isLoading ? 'Mencari lokasi...' : position == null ? 'Izinkan & Ambil Lokasi' : 'Perbarui Lokasi'),
                      style: ElevatedButton.styleFrom(backgroundColor: green, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13))),
                    ),
                  ),
                  if (position != null) ...[
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: OutlinedButton(
                        onPressed: continueToDashboard,
                        style: OutlinedButton.styleFrom(foregroundColor: green, side: const BorderSide(color: green), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13))),
                        child: const Text('Lanjut ke Dashboard', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                  const SizedBox(height: 15),
                  const Text('Koordinat digunakan untuk fitur lokasi SIMKAS.', style: TextStyle(fontSize: 11, color: Colors.black45)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _coordinateRow(String label, String value) {
    return Row(
      children: [
        Expanded(child: Text(label, style: const TextStyle(color: Colors.black54, fontSize: 12))),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12, color: green)),
      ],
    );
  }
}
