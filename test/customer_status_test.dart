import 'package:flutter_test/flutter_test.dart';
import 'package:foreverone/features/customers/data/models/customer_model.dart';

void main() {
  Map<String, dynamic> json(String overdueCount) => {
        'id': '1',
        'name': 'Supérette Ennour',
        'credit_limit': '0',
        'total_purchases': '511.86',
        'total_paid': '260.38',
        'order_count': '12',
        'overdue_balance': '251.48',
        'overdue_count': overdueCount,
      };

  test('a customer with an invoice past due is overdue', () {
    final c = CustomerModel.fromJson(json('5')).toEntity();
    expect(c.isOverdue, isTrue);
    expect(c.overdueBalance, 251.48);
  });

  test('a customer who owes money but nothing past due is only unpaid', () {
    final c = CustomerModel.fromJson(json('0')).toEntity();
    expect(c.isOverdue, isFalse);
    expect(c.owesMoney, isTrue);
  });
}
