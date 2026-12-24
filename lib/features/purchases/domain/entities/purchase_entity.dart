class PurchaseEntity {
  final String id;
  final String supplierName;
  final String? supplierId;
  final String? warehouseId;
  final String? notes;
  final String? reference;
  final String? number;
  final double subtotalHt;
  final double totalVat;
  final double total;
  final double paid;
  final String status;
  final DateTime? expectedDate;
  final DateTime? receivedDate;
  final DateTime createdAt;

  const PurchaseEntity({
    required this.id,
    required this.supplierName,
    this.supplierId,
    this.warehouseId,
    this.notes,
    this.reference,
    this.number,
    this.subtotalHt = 0,
    this.totalVat = 0,
    required this.total,
    this.paid = 0,
    required this.status,
    this.expectedDate,
    this.receivedDate,
    required this.createdAt,
  });

  double get balance => total - paid;
  bool get isFullyPaid => balance <= 0.009;
  bool get isReceived => status == 'received';
  bool get isPending => status == 'draft';
  bool get isCancelled => status == 'cancelled';

  /// Only a purchase still waiting for delivery changes. A received one is
  /// locked (its stock came in): it is fixed with Correct; only its notes
  /// change.
  bool get isEditable => isPending;

  /// True when the goods arrived after the date the supplier promised.
  bool? get wasLate {
    if (expectedDate == null || receivedDate == null) return null;
    return receivedDate!.isAfter(expectedDate!);
  }

  /// Negative when the expected date has already passed.
  int? get daysUntilExpected {
    if (expectedDate == null || isReceived) return null;
    final today = DateTime.now();
    final e = expectedDate!;
    return DateTime(
      e.year,
      e.month,
      e.day,
    ).difference(DateTime(today.year, today.month, today.day)).inDays;
  }

  /// The invoice / order number given by the backend (FAC-2026-0072,
  /// BC-2026-0012); the typed reference only for very old rows.
  String? get displayNumber => (number ?? '').isNotEmpty ? number : reference;
}
