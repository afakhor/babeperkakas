import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/utils/babe_brand.dart';
import '../../../core/utils/config.dart';
import '../../../core/database/local_database.dart';
import '../auth_provider.dart';
import '../login_main_page.dart';
import '../superuser/dashboard_owner_page.dart';
import '../superuser/manage_users_page.dart';
import '../superuser/audit_fraud_page.dart';
import '../superuser/master_data_page.dart';
import '../superuser/owner_settings_page.dart';
import '../superuser/shortcut_page.dart';
import '../superuser/form_satu_pintu_page.dart';

class SuperuserShell extends ConsumerStatefulWidget {
  const SuperuserShell({super.key});
  @override ConsumerState<SuperuserShell> createState() => _SuperuserShellState();
}

class _SuperuserShellState extends ConsumerState<SuperuserShell> {
  int _index = 0;
  // FIX: pakai final, bukan const, biar tidak error const widget
  static final List<Widget> _pages = [
    const DashboardOwnerPage(),
    const ManageUsersPage(),
    const AuditFraudPage(),
    const MasterDataPage(),
    const ShortcutPage(),
  ];

  Future<void> _doLogout() async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final confirm = await showDialog<bool>(
      context: context, barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Konfirmasi Logout', style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontWeight: FontWeight.bold, fontFamily: 'Poppins')),
        content: Text('Yakin keluar dari superuser?', style: TextStyle(color: isDark ? Colors.white70 : Colors.black87, fontFamily: 'Poppins', fontSize: 13)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text('Batal', style: TextStyle(color: isDark ? Colors.white60 : Colors.black54, fontFamily: 'Poppins'))),
          ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white), onPressed: () => Navigator.pop(ctx, true), child: const Text('Logout')),
        ],
      ),
    );
    if (confirm != true) return;
    await ref.read(authNotifierProvider.notifier).logout();
    if (mounted) Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const LoginMainPage()), (route) => false);
  }

  @override Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = isDark ? const Color(0xFF0F172A) : Colors.white;
    final iconColor = isDark ? Colors.white70 : Colors.black87;
    return Scaffold(
      backgroundColor: Colors.transparent, extendBody: true,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(64),
        child: ClipRRect(child: BackdropFilter(filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15), child: AppBar(
          backgroundColor: surfaceColor.withOpacity(isDark ? 0.65 : 0.78), elevation: 0, scrolledUnderElevation: 0,
          title: Row(children: [
            const LogoBabePerkakas(size: 40),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
              Text('SUPERUSER OWNER', style: TextStyle(color: isDark ? Colors.white54 : Colors.black54, fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 1.2, fontFamily: 'Poppins')),
              Text(user?.name ?? 'Owner', overflow: TextOverflow.ellipsis, style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontWeight: FontWeight.bold, fontSize: 15, fontFamily: 'Poppins')),
            ])),
          ]),
          actions: [
            IconButton(tooltip: 'Audit', icon: Icon(Icons.security_outlined, color: iconColor, size: 22), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AuditFraudPage()))),
            IconButton(icon: Icon(Icons.settings_outlined, color: iconColor, size: 22), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const OwnerSettingsPage()))),
            IconButton(icon: const Icon(Icons.logout_rounded, color: Colors.redAccent, size: 22), onPressed: _doLogout),
            const SizedBox(width: 8),
          ],
        ))),
      ),
      body: SafeArea(bottom: false, child: IndexedStack(index: _index, children: _pages)),
      bottomNavigationBar: _barBawah(context, surfaceColor, iconColor, isDark),
    );
  }

  // Bar bawah: Dashboard | Akses | icon cadangan | Master | Shortcut.
  // Icon cadangan rambu di tengah, lebih besar dari bar, ujung segitiga
  // bawahnya menembus keluar di bawah bar. Tap membuka Kasir Terpadu.
  // Audit pindah ke header supaya tidak ada tab yang hilang.
  Widget _barBawah(BuildContext context, Color surfaceColor, Color iconColor, bool isDark) {
    Widget tab(int i, IconData icon, IconData selectedIcon, String label) {
      final aktif = _index == i;
      return Expanded(
        child: InkWell(
          onTap: () => setState(() => _index = i),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
              decoration: BoxDecoration(
                color: aktif ? Theme.of(context).colorScheme.primaryContainer : Colors.transparent,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(aktif ? selectedIcon : icon, size: 22, color: iconColor),
            ),
            const SizedBox(height: 2),
            Text(label, style: TextStyle(fontSize: 11, color: iconColor, fontWeight: aktif ? FontWeight.bold : FontWeight.normal)),
          ]),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      child: SizedBox(
        height: 101,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.bottomCenter,
          children: [
            Positioned(
              left: 0, right: 0, bottom: 18,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                  child: Container(
                    height: 65,
                    decoration: BoxDecoration(color: surfaceColor.withOpacity(isDark ? 0.70 : 0.82), borderRadius: BorderRadius.circular(24)),
                    child: Row(children: [
                      tab(0, Icons.dashboard_outlined, Icons.dashboard_rounded, 'Dashboard'),
                      tab(1, Icons.people_outline_rounded, Icons.people_rounded, 'Akses'),
                      const SizedBox(width: 84),
                      tab(3, Icons.inventory_2_outlined, Icons.inventory_2_rounded, 'Master'),
                      tab(4, Icons.bolt_outlined, Icons.bolt_rounded, 'Shortcut'),
                    ]),
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: 2,
              child: GestureDetector(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FormSatuPintuPage())),
                child: Image.asset(kLogoBabePerkakasCadangan, width: 84, height: 84, fit: BoxFit.contain),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
