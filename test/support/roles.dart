import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:foreverone/features/auth/domain/entities/user_entity.dart';
import 'package:foreverone/features/auth/domain/repositories/auth_repository.dart';
import 'package:foreverone/features/auth/domain/usecases/login_usecase.dart';
import 'package:foreverone/features/auth/presentation/providers/auth_provider.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepo extends Mock implements AuthRepository {}

/// The permissions the backend (src/Core/Permissions.php) gives each role the
/// tests look at. Keep in step with that file.
const stockManagerPermissions = [
  'view_dashboard',
  'view_products', 'manage_products',
  'view_warehouses', 'view_warehouse_stock', 'manage_warehouses',
  'view_stock', 'manage_stock',
  'view_suppliers',
  'view_purchases', 'manage_purchases',
  'scan_documents',
  'use_ai', 'view_insights',
];

const salesRepPermissions = [
  'view_dashboard',
  'view_customers', 'manage_customers',
  'view_sales', 'manage_sales',
  'view_products', 'view_stock',
  'view_warehouses', // names only, to pick where a sale leaves from
  'view_payments', 'manage_payments',
  'use_ai', 'view_insights',
];

/// Everything the admin wildcard expands to.
const allPermissions = [
  'view_dashboard', 'view_reports', 'view_audit', 'manage_users', 'manage_company',
  'view_customers', 'manage_customers', 'view_suppliers', 'manage_suppliers',
  'view_sales', 'manage_sales', 'cancel_sales', 'view_purchases',
  'manage_purchases', 'cancel_purchases',
  'view_payments', 'manage_payments', 'view_products', 'manage_products',
  'view_warehouses', 'view_warehouse_stock', 'manage_warehouses',
  'view_stock', 'manage_stock',
  'scan_documents', 'use_ai', 'view_insights',
];

UserEntity userWith(String role, List<String> permissions) => UserEntity(
      id: 'u-$role',
      email: '$role@elbaraka.tn',
      fullName: 'Test $role',
      role: role,
      tenantId: 't1',
      companyName: 'Épicerie Test',
      permissions: permissions,
    );

final stockManager = userWith('stock', stockManagerPermissions);
final salesRep = userWith('commercial', salesRepPermissions);

/// An already signed-in session for widget tests.
class SignedInAs extends AuthNotifier {
  SignedInAs(UserEntity user) : this._(user, _MockRepo());
  SignedInAs._(UserEntity user, AuthRepository repo)
      : super(LoginUsecase(repo), repo) {
    state = AuthState(status: AuthStatus.authenticated, user: user);
  }

  @override
  Future<void> restore() async {}
}

Override signedInAs(UserEntity user) =>
    authNotifierProvider.overrideWith((ref) => SignedInAs(user));
