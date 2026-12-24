import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/presentation/providers/auth_provider.dart';

/// The company (the seller) as printed on invoices and credit notes.
class CompanyDetails {
  final String name;
  final String address;
  final String phone;

  /// Matricule fiscal.
  final String taxId;

  /// Registre de commerce.
  final String tradeRegister;

  const CompanyDetails({
    required this.name,
    this.address = '',
    this.phone = '',
    this.taxId = '',
    this.tradeRegister = '',
  });

  factory CompanyDetails.fromJson(Map<String, dynamic> j) => CompanyDetails(
    name: '${j['name'] ?? ''}',
    address: '${j['address'] ?? ''}',
    phone: '${j['phone'] ?? ''}',
    taxId: '${j['tax_id'] ?? ''}',
    tradeRegister: '${j['trade_register'] ?? ''}',
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'address': address,
    'phone': phone,
    'tax_id': taxId,
    'trade_register': tradeRegister,
  };
}

/// GET / POST /company (admin only).
class CompanyRemoteDatasource {
  final Dio dio;
  CompanyRemoteDatasource(this.dio);

  Future<CompanyDetails> fetch() async {
    final r = await dio.get('/company');
    return CompanyDetails.fromJson(Map<String, dynamic>.from(r.data as Map));
  }

  Future<CompanyDetails> save(CompanyDetails c) async {
    final r = await dio.post('/company', data: c.toJson());
    return CompanyDetails.fromJson(Map<String, dynamic>.from(r.data as Map));
  }
}

final companyDatasourceProvider = Provider(
  (ref) => CompanyRemoteDatasource(ref.read(apiClientProvider).dio),
);
