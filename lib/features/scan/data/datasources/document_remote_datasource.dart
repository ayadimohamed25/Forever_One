import 'package:image_picker/image_picker.dart';
import 'package:dio/dio.dart';

class DocumentRemoteDatasource {
  final Dio dio;
  DocumentRemoteDatasource(this.dio);

  Future<Map<String, dynamic>> scanDocument(XFile image) async {
    final formData = FormData.fromMap({
      // Bytes, not a path: a browser has no files to open.
      'image': MultipartFile.fromBytes(
        await image.readAsBytes(),
        filename: 'scan.jpg',
      ),
    });
    final response = await dio.post('/documents/scan', data: formData);
    return response.data;
  }

  Future<void> confirmDocument(Map<String, dynamic> data) async {
    await dio.post('/documents/confirm', data: data);
  }
}