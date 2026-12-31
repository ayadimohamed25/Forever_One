import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';

/// The stock of the movement's warehouse after it, and for a transfer the
/// stock where the units arrived.
typedef MovementResult = ({int stock, int? destination});

abstract class StockMovementRepository {
  /// in, out: [quantity]. transfer: [quantity] and [toWarehouseId].
  /// correction: [counted], or [change] (+/−), and a [note].
  Future<Either<Failure, MovementResult>> recordMovement({
    required String productId,
    required String warehouseId,
    required String type,
    int? quantity,
    String? toWarehouseId,
    int? counted,
    int? change,
    String? note,
  });
}
