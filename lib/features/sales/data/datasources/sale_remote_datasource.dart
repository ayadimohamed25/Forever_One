import 'dart:typed_data';
import 'package:dio/dio.dart';

class SaleRemoteDatasource {
  final Dio dio;
  SaleRemoteDatasource(this.dio);

  Future<List<dynamic>> getSales({String? search}) async {
    final response = await dio.get(
      '/sales',
      queryParameters: search != null && search.isNotEmpty
          ? {'search': search}
          : null,
    );
    return response.data;
  }

  Future<Map<String, dynamic>> getSaleDetail(String id) async {
    final response = await dio.get('/sales/show', queryParameters: {'id': id});
    return response.data;
  }

  Future<Map<String, dynamic>> createSale(Map<String, dynamic> data) async {
    final response = await dio.post('/sales', data: data);
    return response.data;
  }

  Future<void> updateSale(Map<String, dynamic> data) async {
    await dio.post('/sales/update', data: data);
  }

  /// The only change a confirmed sale accepts.
  Future<void> updateNotes(String id, String? notes) async {
    await dio.post('/sales/notes', data: {'id': id, 'notes': notes ?? ''});
  }

  /// The credit note PDF of a cancelled sale, in the app's language.
  Future<Uint8List> downloadCreditNote(
    String id, {
    required String lang,
  }) async {
    final r = await dio.get<List<int>>(
      '/sales/credit-note',
      queryParameters: {'id': id, 'lang': lang},
      options: Options(responseType: ResponseType.bytes),
    );
    return Uint8List.fromList(r.data ?? const []);
  }

  /// The invoice (FAC-…) as a PDF, in the app's language.
  Future<Uint8List> downloadInvoice(String id, {required String lang}) async {
    final r = await dio.get<List<int>>(
      '/sales/invoice',
      queryParameters: {'id': id, 'lang': lang},
      options: Options(responseType: ResponseType.bytes),
    );
    return Uint8List.fromList(r.data ?? const []);
  }

  /// Cancels the sale; returns its credit note number.
  Future<String> cancelSale(String id, String reason) async {
    final r = await dio.post(
      '/sales/cancel',
      data: {'id': id, 'reason': reason},
    );
    return '${r.data['credit_note_number'] ?? ''}';
  }
}
