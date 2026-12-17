import 'package:flutter_test/flutter_test.dart';
import 'package:foreverone/features/purchases/data/models/purchase_model.dart';
import 'package:foreverone/features/sales/data/models/sale_model.dart';

void main() {
  test('a sale is titled by its invoice number, not by the typed reference', () {
    final s = SaleModel.fromJson({
      'id': '1',
      'customer_name': 'Mongi Sassi',
      'number': 'FAC-2026-0072',
      'reference': 'BL 455',
      'total': '21.03',
      'status': 'confirmed',
      'created_at': '2026-12-03 10:00:00',
    });
    expect(s.displayNumber, 'FAC-2026-0072');
    expect(s.reference, 'BL 455');
  });

  test('an old purchase without a number falls back to its reference', () {
    final p = PurchaseModel.fromJson({
      'id': '1',
      'supplier_name': 'SOTUPRODIS Sfax',
      'reference': 'BC-2025-0003',
      'total': '10',
      'status': 'received',
      'created_at': '2025-05-01 10:00:00',
    });
    expect(p.displayNumber, 'BC-2025-0003');
  });
}
