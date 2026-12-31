import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/repositories/stock_movement_repository.dart';
import '../datasources/stock_movement_remote_datasource.dart';

class StockMovementRepositoryImpl implements StockMovementRepository {
  final StockMovementRemoteDatasource remote;
  StockMovementRepositoryImpl(this.remote);

  @override
  Future<Either<Failure, MovementResult>> recordMovement({
    required String productId,
    required String warehouseId,
    required String type,
    int? quantity,
    String? toWarehouseId,
    int? counted,
    int? change,
    String? note,
  }) async {
    try {
      final data = await remote.recordMovement({
        'product_id': productId,
        'warehouse_id': warehouseId,
        'type': type,
        'quantity': ?quantity,
        'to_warehouse_id': ?toWarehouseId,
        'counted': ?counted,
        'change': ?change,
        'note': note,
      });
      return Right((
        stock: data['current_stock'] as int,
        destination: data['destination_stock'] as int?,
      ));
    } on DioException catch (e) {
      final message = e.response?.data is Map
          ? (e.response?.data['error'] ?? 'SAVE_FAILED')
          : 'NETWORK_ERROR';
      return Left(ServerFailure(message));
    }
  }
}
