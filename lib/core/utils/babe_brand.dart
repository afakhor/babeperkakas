import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'babe_logo_data.dart';

final Uint8List kLogoBabeUtamaBytes = base64Decode(kLogoBabeUtamaB64);
final Uint8List kLogoBabeCadanganBytes = base64Decode(kLogoBabeCadanganB64);

/// Icon utama BABE.PERKAKAS: emblem empat kotak B-A-B-E.
/// Dipakai di launcher, header Owner/Salesman, login, splash,
/// kop struk/faktur, dan halaman terkunci.
const String kLogoBabePerkakas = 'assets/images/logo_babe_perkakas.png';

/// Icon cadangan BABE.PERKAKAS: rambu kuning perkakas.
/// Dipakai di tengah bar bawah (ujung segitiga bawah menembus bar),
/// watermark dashboard, stempel footer struk, header Kasir Terpadu.
const String kLogoBabePerkakasCadangan =
    'assets/images/logo_babe_perkakas_cadangan.png';

/// Logo utama dalam kotak putih membulat, untuk header dan login.
class LogoBabePerkakas extends StatelessWidget {
  final double size;
  const LogoBabePerkakas({super.key, this.size = 40});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.08),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(size * 0.24),
      ),
      child: Image.memory(kLogoBabeUtamaBytes, fit: BoxFit.contain),
    );
  }
}


/// Icon cadangan rambu kuning, tanpa kotak pembungkus.
class LogoBabePerkakasCadangan extends StatelessWidget {
  final double size;
  const LogoBabePerkakasCadangan({super.key, this.size = 40});

  @override
  Widget build(BuildContext context) {
    return Image.memory(kLogoBabeCadanganBytes,
        width: size, height: size, fit: BoxFit.contain);
  }
}

/// Watermark icon cadangan sangat tipis di belakang isi halaman.
/// Tidak menerima sentuhan dan tidak menutupi angka.
class WatermarkBabePerkakas extends StatelessWidget {
  final Widget child;
  const WatermarkBabePerkakas({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: Center(
              child: Opacity(
                opacity: 0.07,
                child: Image.memory(kLogoBabeCadanganBytes,
                    width: 280, height: 280, fit: BoxFit.contain),
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

/// Kop struk/faktur: icon utama kecil rapi di atas nama toko.
class KopStrukBabePerkakas extends StatelessWidget {
  const KopStrukBabePerkakas({super.key});

  @override
  Widget build(BuildContext context) {
    return const LogoBabePerkakas(size: 54);
  }
}

/// Stempel footer struk: icon cadangan kecil di bawah ucapan terima kasih.
class StempelStrukBabePerkakas extends StatelessWidget {
  const StempelStrukBabePerkakas({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(top: 6),
      child: LogoBabePerkakasCadangan(size: 46),
    );
  }
}
