import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../repositories/stock_movement_repository.dart';

class RecordStockMovementUseCase {
  final StockMovementRepository repository;
  RecordStockMovementUseCase(this.repository);

  Future<Either<Failure, MovementResult>> call({
    required String productId,
    required String warehouseId,
    required String type,
    int? quantity,
    String? toWarehouseId,
    int? counted,
    int? change,
    String? note,
  }) {
    return repository.recordMovement(
      productId: productId,
      warehouseId: warehouseId,
      type: type,
      quantity: quantity,
      toWarehouseId: toWarehouseId,
      counted: counted,
      change: change,
      note: note,
    );
  }
}
