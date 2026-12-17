class CustomerScoreEntity {
  final String customerId;
  final String name;
  final String? phone;
  final double balance;
  final double creditLimit;
  final int? daysSincePurchase;
  final bool neverPurchased;
  final bool overCreditLimit;

  /// Invoices past their due date and not fully paid.
  final int overdueCount;

  /// What is overdue (amount, and days late of the oldest invoice).
  final double overdueAmount;
  final int daysLate;

  /// Only for sorting: it is never shown.
  final int score;

  /// Kept for compatibility; the reason is now phrased in the app from the
  /// fields above, in the selected language.
  final String reason;

  const CustomerScoreEntity({
    required this.customerId,
    required this.name,
    this.phone,
    required this.balance,
    this.creditLimit = 0,
    this.daysSincePurchase,
    this.neverPurchased = false,
    this.overCreditLimit = false,
    this.overdueCount = 0,
    this.overdueAmount = 0,
    this.daysLate = 0,
    required this.score,
    this.reason = '',
  });
}