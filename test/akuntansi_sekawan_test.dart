import 'package:flutter_test/flutter_test.dart';
import 'package:ud_putra_kasir/core/utils/akuntansi_sekawan.dart';

void main() {
  test('jurnal seimbang, buku besar, neraca, modal kerja', () {
    final t = DateTime(2027, 1, 2);
    final j = [
      ...jurnalPembelian(t, 'Beli', 5000000, 0),
      ...jurnalPenjualan(t, 'Jual', 600000, 0, 500000),
      ...jurnalBiaya(t, 'Listrik', 100000),
    ];
    final debit = j.fold<double>(0, (a, e) => a + e.debit);
    final kredit = j.fold<double>(0, (a, e) => a + e.kredit);
    expect(debit, kredit);
    expect(bukuBesar(j)['Piutang Dagang'], 600000);
    final n = neraca(kas: 100, piutang: 600, persediaan: 4500, hutang: 5000);
    expect(n['aset'], n['hutang']! + n['modalLaba']!);
    expect(modalKerja(nilaiStok: 4500, piutang: 600, hutang: 5000), 100);
    const m = RingkasMargin(600000, 500000, 100000, 5000000, 0, 100000);
    expect(m.margin, closeTo(16.67, 0.01));
  });
}
