import '../../domain/entities/sale_entity.dart';

class SaleModel {
  static double _d(dynamic v) => double.tryParse('${v ?? 0}') ?? 0;

  static SaleEntity fromJson(Map<String, dynamic> json) {
    return SaleEntity(
      id: '${json['id']}',
      customerName: '${json['customer_name'] ?? ''}',
      customerId: json['customer_id']?.toString(),
      warehouseId: json['warehouse_id']?.toString(),
      notes: json['notes']?.toString(),
      reference: json['reference']?.toString(),
      number: json['number']?.toString(),
      subtotalHt: _d(json['subtotal_ht']),
      totalVat: _d(json['total_vat']),
      stampDuty: _d(json['stamp_duty']),
      total: _d(json['total']),
      paid: _d(json['paid']),
      status: '${json['status'] ?? ''}',
      dueDate: json['due_date'] != null
          ? DateTime.tryParse('${json['due_date']}')
          : null,
      createdAt: DateTime.tryParse('${json['created_at']}') ?? DateTime.now(),
      creditNoteNumber: json['credit_note_number']?.toString(),
      cancelReason: json['cancel_reason']?.toString(),
    );
  }
}
