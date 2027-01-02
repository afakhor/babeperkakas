import 'package:drift/drift.dart';
import 'product_table.dart';
import 'supplier_table.dart';

/// [GRAFT-SEKAWAN] PO dokumen: dibuat tanpa menggerakkan stok,
/// posting saat barang diterima lewat jalur pembelian yang ada.
@DataClassName('PurchaseOrderData')
class PurchaseOrders extends Table {
  TextColumn get id => text()();
  TextColumn get supplierId => text().references(Suppliers, #id)();
  TextColumn get supplierName => text().withDefault(const Constant(''))();
  TextColumn get status => text().withDefault(const Constant('TERBUKA'))();
  RealColumn get totalAmount => real().withDefault(const Constant(0))();
  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('PurchaseOrderItemData')
class PurchaseOrderItems extends Table {
  TextColumn get id => text()();
  TextColumn get purchaseOrderId =>
      text().references(PurchaseOrders, #id, onDelete: KeyAction.cascade)();
  TextColumn get productId => text().references(Products, #id)();
  TextColumn get productName => text().withDefault(const Constant(''))();
  RealColumn get quantity => real()();
  RealColumn get buyPrice => real()();
  @override
  Set<Column> get primaryKey => {id};
}
