import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/sale_entity.dart';
import '../entities/sale_line_entity.dart';

typedef SaleTotals = ({
  double subtotalHt,
  double totalVat,
  double total,
  String? number,
});
typedef SaleDetail = ({SaleEntity sale, List<SaleLineEntity> lines});

abstract class SaleRepository {
  Future<Either<Failure, List<SaleEntity>>> getSales({String? search});
  Future<Either<Failure, SaleDetail>> getSaleDetail(String id);
  /// [stampDuty]: whether the invoice carries the timbre fiscal (1.000 DT);
  /// null lets the backend decide from the customer's type.
  Future<Either<Failure, SaleTotals>> createSale({
    required String customerId,
    required String warehouseId,
    String? reference,
    String? notes,
    required List<SaleLineEntity> lines,
    bool? stampDuty,
  });
  Future<Either<Failure, void>> updateSale({
    required String id,
    required String customerId,
    required String warehouseId,
    String? reference,
    String? notes,
    required List<SaleLineEntity> lines,
  });

  /// The only change a confirmed sale accepts: its notes.
  Future<Either<Failure, void>> updateSaleNotes(String id, String? notes);

  /// Cancels a confirmed sale; the value is its credit note number.
  Future<Either<Failure, String>> cancelSale(String id, String reason);
}
