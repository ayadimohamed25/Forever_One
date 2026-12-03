class SupplierPurchaseEntity {
  final String id;
  final String? reference;
  final String? number;
  final double total;
  final double paid;
  final String status;
  final DateTime createdAt;
  final DateTime? expectedDate;
  final DateTime? receivedDate;

  const SupplierPurchaseEntity({
    required this.id,
    this.reference,
    this.number,
    required this.total,
    required this.paid,
    required this.status,
    required this.createdAt,
    this.expectedDate,
    this.receivedDate,
  });

  double get balance => total - paid;
  bool get isFullyPaid => balance <= 0.009;

  bool? get wasOnTime {
    if (expectedDate == null || receivedDate == null) return null;
    return !receivedDate!.isAfter(expectedDate!);
  }

  /// The invoice / order number given by the backend (FAC-2026-0072,
  /// BC-2026-0012); the typed reference only for very old rows.
  String? get displayNumber =>
      (number ?? '').isNotEmpty ? number : reference;
}
