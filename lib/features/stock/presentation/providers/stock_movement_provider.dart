import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/datasources/stock_movement_remote_datasource.dart';
import '../../data/repositories/stock_movement_repository_impl.dart';
import '../../domain/usecases/record_stock_movement_usecase.dart';

final stockMovementRepositoryProvider = Provider((ref) {
  final dio = ref.read(apiClientProvider).dio;
  return StockMovementRepositoryImpl(StockMovementRemoteDatasource(dio));
});

final recordStockMovementUseCaseProvider = Provider((ref) {
  return RecordStockMovementUseCase(ref.read(stockMovementRepositoryProvider));
});

/// Latest movements of every product, for the Stock movement screen.
final recentMovementsProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
      final dio = ref.read(apiClientProvider).dio;
      final r = await dio.get('/stock/movements');
      return List<Map<String, dynamic>>.from(r.data['movements'] as List);
    });

/// What each warehouse holds of a product: warehouse id → units.
final stockLevelsProvider = FutureProvider.autoDispose
    .family<Map<String, int>, String>((ref, productId) async {
      final dio = ref.read(apiClientProvider).dio;
      final r = await dio.get(
        '/stock/levels',
        queryParameters: {'product_id': productId},
      );
      return {
        for (final l in r.data['levels'] as List)
          '${l['warehouse_id']}': l['stock'] as int,
      };
    });

/// What one warehouse holds of every product: product id → units. Products
/// it never held are not in the map.
final warehouseStockProvider = FutureProvider.autoDispose
    .family<Map<String, int>, String>((ref, warehouseId) async {
      final dio = ref.read(apiClientProvider).dio;
      final r = await dio.get(
        '/stock/warehouse',
        queryParameters: {'warehouse_id': warehouseId},
      );
      return Map<String, int>.from(r.data['stock'] as Map);
    });

class StockMovementState {
  final bool isLoading;
  final int? lastCurrentStock;

  /// After a transfer: the stock where the units arrived.
  final int? lastDestinationStock;
  final String? error;
  const StockMovementState({
    this.isLoading = false,
    this.lastCurrentStock,
    this.lastDestinationStock,
    this.error,
  });
}

class StockMovementNotifier extends StateNotifier<StockMovementState> {
  final RecordStockMovementUseCase recordMovement;
  StockMovementNotifier(this.recordMovement)
    : super(const StockMovementState());

  Future<void> record({
    required String productId,
    required String warehouseId,
    required String type,
    int? quantity,
    String? toWarehouseId,
    int? counted,
    int? change,
    String? note,
  }) async {
    state = const StockMovementState(isLoading: true);
    final result = await recordMovement(
      productId: productId,
      warehouseId: warehouseId,
      type: type,
      quantity: quantity,
      toWarehouseId: toWarehouseId,
      counted: counted,
      change: change,
      note: note,
    );
    result.fold(
      (failure) => state = StockMovementState(error: failure.message),
      (r) => state = StockMovementState(
        lastCurrentStock: r.stock,
        lastDestinationStock: r.destination,
      ),
    );
  }
}

final stockMovementProvider =
    StateNotifierProvider<StockMovementNotifier, StockMovementState>((ref) {
      return StockMovementNotifier(
        ref.read(recordStockMovementUseCaseProvider),
      );
    });
