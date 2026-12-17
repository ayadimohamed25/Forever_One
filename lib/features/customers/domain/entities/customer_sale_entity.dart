class CustomerSaleEntity {
  final String id;
  final double total;
  final double paid;
  final String status;
  final DateTime createdAt;
  final String? reference;
  final String? number;
  final DateTime? dueDate;

  const CustomerSaleEntity({
    required this.id,
    required this.total,
    required this.paid,
    required this.status,
    required this.createdAt,
    this.reference,
    this.number,
    this.dueDate,
  });

  bool get isCancelled => status == 'cancelled';
  double get balance => isCancelled ? 0 : total - paid;
  bool get isFullyPaid => balance <= 0.009;

  /// Same rule as the Sales list: not fully paid and past its due date.
  bool get isOverdue {
    if (isCancelled || isFullyPaid || dueDate == null) return false;
    final now = DateTime.now();
    final d = dueDate!;
    return DateTime(d.year, d.month, d.day)
        .isBefore(DateTime(now.year, now.month, now.day));
  }

  /// The invoice / order number given by the backend (FAC-2026-0072,
  /// BC-2026-0012); the typed reference only for very old rows.
  String? get displayNumber =>
      (number ?? '').isNotEmpty ? number : reference;
}
