/// Timbre fiscal the server adds to every new invoice (Tunisia): 1.000 DT,
/// inside the total incl. VAT and the balance, outside revenue excl. VAT.
const saleStampDuty = 1.0;

class SaleEntity {
  final String id;
  final String customerName;
  final String? customerId;
  final String? warehouseId;
  final String? notes;
  final String? reference;
  final String? number;
  final double subtotalHt;
  final double totalVat;

  /// Timbre fiscal (1.000 DT on invoices since v1.4), already in [total].
  final double stampDuty;
  final double total;
  final double paid;
  final String status;
  final DateTime? dueDate;
  final DateTime createdAt;

  /// Set when the sale is cancelled: its credit note number and the reason.
  final String? creditNoteNumber;
  final String? cancelReason;

  const SaleEntity({
    required this.id,
    required this.customerName,
    this.customerId,
    this.warehouseId,
    this.notes,
    this.reference,
    this.number,
    this.subtotalHt = 0,
    this.totalVat = 0,
    this.stampDuty = 0,
    required this.total,
    this.paid = 0,
    required this.status,
    this.dueDate,
    required this.createdAt,
    this.creditNoteNumber,
    this.cancelReason,
  });

  /// A cancelled sale keeps its number but owes nothing and counts nowhere.
  bool get isCancelled => status == 'cancelled';

  /// Only a draft changes. A confirmed invoice is locked (its stock moved):
  /// it is fixed with Correct (cancel + new invoice); only its notes change.
  bool get isEditable => status == 'draft';
  bool get isConfirmed => status == 'confirmed';

  double get balance => isCancelled ? 0 : total - paid;
  bool get isFullyPaid => balance <= 0.009;

  /// Negative when overdue, positive when still in the future.
  int? get daysUntilDue {
    if (dueDate == null) return null;
    final today = DateTime.now();
    final due = dueDate!;
    return DateTime(
      due.year,
      due.month,
      due.day,
    ).difference(DateTime(today.year, today.month, today.day)).inDays;
  }

  bool get isOverdue =>
      !isCancelled && !isFullyPaid && daysUntilDue != null && daysUntilDue! < 0;

  /// The invoice / order number given by the backend (FAC-2026-0072,
  /// BC-2026-0012); the typed reference only for very old rows.
  String? get displayNumber => (number ?? '').isNotEmpty ? number : reference;
}
