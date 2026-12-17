import 'package:flutter_test/flutter_test.dart';
import 'package:foreverone/features/notifications/presentation/providers/notification_provider.dart';

void main() {
  test('an overdue alert is one customer with several invoices', () {
    final n = NotificationItem.fromJson({
      'type': 'overdue_payment',
      'severity': 'critical',
      'entity': 'customer',
      'entity_id': 'c1',
      'title': 'Supérette Ennour',
      'value': 251.44,
      'days': 14,
      'invoices': 6,
    })!;
    expect(n.invoices, 6);
    expect(n.value, 251.44);
    expect(n.entity, 'customer');
  });

  test('older payloads without a count mean one invoice', () {
    final n = NotificationItem.fromJson({
      'type': 'low_stock',
      'entity': 'product',
      'entity_id': 'p1',
      'title': 'x',
      'value': 3,
    })!;
    expect(n.invoices, 1);
  });
}
