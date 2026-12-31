class StockMovementHistoryEntity {
  final String id;
  final String type;
  final int quantity;
  final String? note;

  /// 'transfer' or 'correction'; null for the rest.
  final String? kind;

  /// A transfer's other warehouse.
  final String? otherWarehouse;
  final String? warehouseName;
  final DateTime createdAt;

  const StockMovementHistoryEntity({
    required this.id,
    required this.type,
    required this.quantity,
    this.note,
    this.kind,
    this.otherWarehouse,
    this.warehouseName,
    required this.createdAt,
  });

  bool get isIncoming => type == 'in' || type == 'return';
}
