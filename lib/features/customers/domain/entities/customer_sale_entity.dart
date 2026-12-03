class CustomerSaleEntity {
  final String id;
  final double total;
  final double paid;
  final String status;
  final DateTime createdAt;
  final String? reference;
  final DateTime? dueDate;

  const CustomerSaleEntity({
    required this.id,
    required this.total,
    required this.paid,
    required this.status,
    required this.createdAt,
    this.reference,
    this.dueDate,
  });

  double get balance => total - paid;
  bool get isFullyPaid => balance <= 0.009;

  /// Same rule as the Sales list: not fully paid and past its due date.
  bool get isOverdue {
    if (isFullyPaid || dueDate == null) return false;
    final now = DateTime.now();
    final d = dueDate!;
    return DateTime(d.year, d.month, d.day)
        .isBefore(DateTime(now.year, now.month, now.day));
  }
}