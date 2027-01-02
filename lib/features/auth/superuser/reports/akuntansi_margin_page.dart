import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:ud_putra_kasir/core/database/local_database.dart';
import 'package:ud_putra_kasir/core/utils/akuntansi_sekawan.dart';

/// [GRAFT-SEKAWAN] Akuntansi jurnal-neraca, modal-margin versus,
/// PO dokumen, peringatan otomatis, aturan validasi.
class AkuntansiMarginPage extends ConsumerStatefulWidget {
  const AkuntansiMarginPage({super.key});
  @override
  ConsumerState<AkuntansiMarginPage> createState() =>
      _AkuntansiMarginPageState();
}

class _AkuntansiMarginPageState extends ConsumerState<AkuntansiMarginPage> {
  final _fmt =
      NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
  int _segar = 0;

  String _rp(double v) => _fmt.format(v);

  Future<void> _buatPo(LocalDatabase db) async {
    final suppliers = await db.select(db.suppliers).get();
    final products = await db.productDao.watchActiveProducts().first;
    if (!mounted || suppliers.isEmpty || products.isEmpty) return;
    var supplier = suppliers.first;
    var product = products.first;
    final qtyC = TextEditingController();
    final hargaC = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          title: const Text('PO Baru'),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            DropdownButton<SupplierData>(
              isExpanded: true,
              value: supplier,
              items: suppliers
                  .map((e) => DropdownMenuItem(value: e, child: Text(e.name)))
                  .toList(),
              onChanged: (v) => setDlg(() => supplier = v!),
            ),
            DropdownButton<ProductData>(
              isExpanded: true,
              value: product,
              items: products
                  .map((e) => DropdownMenuItem(value: e, child: Text(e.name)))
                  .toList(),
              onChanged: (v) => setDlg(() => product = v!),
            ),
            TextField(
                controller: qtyC,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Qty')),
            TextField(
                controller: hargaC,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Harga Beli')),
          ]),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Batal')),
            FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Simpan PO')),
          ],
        ),
      ),
    );
    if (ok != true) return;
    final qty = double.tryParse(qtyC.text) ?? 0;
    final harga = double.tryParse(hargaC.text) ?? 0;
    if (qty <= 0 || harga <= 0) return;
    final id = 'PO-${DateTime.now().millisecondsSinceEpoch}';
    await db.into(db.purchaseOrders).insert(PurchaseOrdersCompanion.insert(
        id: id,
        supplierId: supplier.id,
        supplierName: Value(supplier.name),
        totalAmount: Value(qty * harga)));
    await db.into(db.purchaseOrderItems).insert(
        PurchaseOrderItemsCompanion.insert(
            id: '$id-1',
            purchaseOrderId: id,
            productId: product.id,
            productName: Value(product.name),
            quantity: qty,
            buyPrice: harga));
    setState(() => _segar++);
  }

  Future<void> _postingPo(LocalDatabase db, PurchaseOrderData po) async {
    final items = await (db.select(db.purchaseOrderItems)
          ..where((t) => t.purchaseOrderId.equals(po.id)))
        .get();
    final invoice = 'KULAK-${po.id}';
    await db.prosesPembelianPenyimpanan(
      dataPembelian: PurchasesCompanion.insert(
        id: invoice,
        invoiceNo: invoice,
        supplierId: po.supplierId,
        userId: 'owner-01',
        totalAmount: po.totalAmount,
        paidAmount: const Value(0),
        debtAmount: Value(po.totalAmount),
        paymentMethod: const Value('tempo'),
        dueDate: Value(DateTime.now().add(const Duration(days: 30))),
        status: const Value('belum_lunas'),
      ),
      itemPembelian: items
          .map((e) => PurchaseItemsCompanion.insert(
              id: '$invoice-${e.id}',
              purchaseId: invoice,
              productId: e.productId,
              quantity: e.quantity,
              buyPrice: e.buyPrice,
              subtotal: e.quantity * e.buyPrice))
          .toList(),
    );
    await (db.update(db.purchaseOrders)..where((t) => t.id.equals(po.id)))
        .write(const PurchaseOrdersCompanion(status: Value('SELESAI')));
    setState(() => _segar++);
  }

  @override
  Widget build(BuildContext context) {
    final db = ref.watch(localDatabaseProvider);
    final dao = db.reportDao;
    final n = DateTime.now();
    final hari = DateTime(n.year, n.month, n.day);
    return Scaffold(
      appBar: AppBar(title: const Text('Akuntansi & Margin')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _buatPo(db),
        icon: const Icon(Icons.shopping_bag),
        label: const Text('PO Baru'),
      ),
      body: FutureBuilder(
        key: ValueKey(_segar),
        future: Future.wait([
          dao.getModalKerjaNeraca(),
          dao.getMarginPeriode(hari, hari.add(const Duration(days: 1))),
          dao.getMarginPeriode(
              hari.subtract(const Duration(days: 1)), hari),
          dao.getMarginPeriode(
              DateTime(n.year, n.month, 1), DateTime(n.year, n.month + 1, 1)),
          dao.getMarginPeriode(
              DateTime(n.year, n.month - 1, 1), DateTime(n.year, n.month, 1)),
          dao.getMarginPeriode(
              DateTime(n.year, 1, 1), DateTime(n.year + 1, 1, 1)),
          dao.getMarginPeriode(
              DateTime(n.year - 1, 1, 1), DateTime(n.year, 1, 1)),
          dao.getJurnal(),
          dao.getPeringatan(),
          (db.select(db.purchaseOrders)
                ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
              .get(),
        ]),
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final d = snap.data!;
          final neracaMap = d[0] as Map<String, double>;
          final jurnal = d[7] as List<BarisJurnal>;
          final besar = bukuBesar(jurnal);
          final peringatan = d[8] as List<String>;
          final pos = d[9] as List<PurchaseOrderData>;
          Widget baris(String label, RingkasMargin a, RingkasMargin b) {
            final delta = b.labaKotor == 0
                ? 0.0
                : (a.labaKotor - b.labaKotor) / b.labaKotor.abs() * 100;
            return ListTile(
              title: Text(label),
              subtitle: Text(
                  'omset ${_rp(a.omset)} • modal/HPP ${_rp(a.hpp)} • laba ${_rp(a.labaKotor)} • margin ${a.margin.toStringAsFixed(1)}% • laba operasi ${_rp(a.labaOperasi)} • vs lalu ${delta >= 0 ? '+' : ''}${delta.toStringAsFixed(1)}%'),
            );
          }

          return ListView(padding: const EdgeInsets.all(12), children: [
            Text('Modal Kerja ${_rp(neracaMap['modalKerja']!)}',
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            baris('Hari Ini vs Kemarin', d[1] as RingkasMargin,
                d[2] as RingkasMargin),
            baris('Bulan Ini vs Bulan Lalu', d[3] as RingkasMargin,
                d[4] as RingkasMargin),
            baris('Tahun Ini vs Tahun Lalu', d[5] as RingkasMargin,
                d[6] as RingkasMargin),
            const Divider(),
            const Text('Neraca',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ListTile(
                title: const Text('Aset'),
                subtitle: Text(
                    'kas ${_rp(neracaMap['kas']!)} + piutang ${_rp(neracaMap['piutang']!)} + persediaan ${_rp(neracaMap['persediaan']!)} = ${_rp(neracaMap['aset']!)}')),
            ListTile(
                title: const Text('Kewajiban + Modal/Laba'),
                subtitle: Text(
                    'hutang ${_rp(neracaMap['hutang']!)} + modal/laba ${_rp(neracaMap['modalLaba']!)} = ${_rp(neracaMap['aset']!)}')),
            const Divider(),
            const Text('Buku Besar',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            for (final e in besar.entries)
              ListTile(
                  title: Text(e.key),
                  trailing: Text(e.value >= 0
                      ? 'Debit ${_rp(e.value)}'
                      : 'Kredit ${_rp(-e.value)}')),
            const Divider(),
            const Text('PO Dokumen',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            if (pos.isEmpty) const ListTile(title: Text('Belum ada PO')),
            for (final po in pos)
              ListTile(
                title: Text('${po.id} • ${po.supplierName}'),
                subtitle: Text('${po.status} • ${_rp(po.totalAmount)}'),
                trailing: po.status == 'TERBUKA'
                    ? FilledButton(
                        onPressed: () => _postingPo(db, po),
                        child: const Text('Terima'))
                    : null,
              ),
            const Divider(),
            const Text('Peringatan Otomatis',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            if (peringatan.isEmpty) const ListTile(title: Text('Aman')),
            for (final w in peringatan) ListTile(title: Text(w)),
            const Divider(),
            const Text('Aturan Validasi',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            for (final a in aturanValidasiSekawan) ListTile(title: Text(a)),
            const Divider(),
            const Text('Jurnal Terakhir',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            for (final b in jurnal.take(20))
              ListTile(
                title: Text('${b.akun} • ${b.keterangan}'),
                trailing: Text(b.debit > 0
                    ? 'Debit ${_rp(b.debit)}'
                    : 'Kredit ${_rp(b.kredit)}'),
              ),
            const SizedBox(height: 80),
          ]);
        },
      ),
    );
  }
}
