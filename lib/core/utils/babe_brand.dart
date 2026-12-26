import 'package:flutter/material.dart';

/// Icon utama BABE.PERKAKAS: emblem empat kotak B-A-B-E.
/// Dipakai di launcher, header aplikasi, dan halaman login.
const String kLogoBabePerkakas = 'assets/images/logo_babe_perkakas.png';

/// Icon cadangan BABE.PERKAKAS: rambu kuning perkakas.
/// Dipakai di tengah bar bawah, ujung segitiga bawahnya menembus bar.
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
      child: Image.asset(kLogoBabePerkakas, fit: BoxFit.contain),
    );
  }
}
