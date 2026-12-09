import 'dart:convert';
import 'state.dart';

/// Offline export of the data stored on this device. Works without internet.
extension DataExport on AppState {
  /// Everything stored locally, as pretty-printed JSON (a full backup).
  String backupJson() => JsonEncoder.withIndent('  ', (o) => o is DateTime ? o.toIso8601String() : o.toString()).convert({
        'app': 'POS Retail Pro',
        'exportedAt': DateTime.now().toUtc().toIso8601String(),
        'business': {'name': businessName, 'type': businessType},
        'products': products.map((e) => e.toMap()).toList(),
        'customers': customers.map((e) => e.toMap()).toList(),
        'sales': sales.map((e) => e.toJson()).toList(),
        'promotions': promotions.map((e) => e.toJson()).toList(),
        'staff': staff.map((e) => e.toJson()).toList(),
      });

  String _csv(List<List<Object?>> rows) {
    String cell(Object? v) {
      final s = '${v ?? ''}';
      return RegExp(r'[",\n\r]').hasMatch(s) ? '"${s.replaceAll('"', '""')}"' : s;
    }

    return rows.map((r) => r.map(cell).join(',')).join('\n');
  }

  /// One row per sale, ready to paste into a spreadsheet.
  String salesCsv() => _csv([
        ['Receipt', 'Date', 'Cashier', 'Customer', 'Payment method', 'Discount', 'Tax', 'Total'],
        for (final x in sales)
          [x.receipt, x.created.toIso8601String(), x.cashier, x.customer, x.method, x.discount, x.tax, x.total],
      ]);

  /// One row per product, ready to paste into a spreadsheet.
  String inventoryCsv() => _csv([
        ['Name', 'Category', 'Price', 'Stock', 'Reorder level', 'Barcode'],
        for (final p in products) [p.name, p.category, p.price, p.stock, p.reorder, p.barcode],
      ]);
}
