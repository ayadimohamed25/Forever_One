/// The pages opened on top of a section (a detail, a form, a payment) and
/// their URLs.
///
/// On the web layout each is a real route, so it has its own address, the
/// sidebar highlights its section, and refresh and Back work. Phones push the
/// page over everything, as before.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/customers/presentation/pages/customer_detail_page.dart';
import '../../features/customers/presentation/pages/customer_form_page.dart';
import '../../features/customers/presentation/providers/customer_provider.dart';
import '../../features/customers/domain/repositories/customer_repository.dart';
import '../../features/finance/presentation/pages/payment_page.dart';
import '../../features/notifications/presentation/pages/notifications_page.dart';
import '../../features/purchases/presentation/pages/create_purchase_page.dart';
import '../../features/purchases/presentation/pages/purchases_page.dart';
import '../../features/purchases/presentation/providers/purchase_provider.dart';
import '../../features/sales/presentation/pages/create_sale_page.dart';
import '../../features/sales/presentation/pages/sales_page.dart';
import '../../features/sales/presentation/providers/sale_provider.dart';
import '../../features/stock/presentation/pages/category_form_page.dart';
import '../../features/stock/presentation/pages/product_detail_page.dart';
import '../../features/stock/presentation/pages/product_form_page.dart';
import '../../features/stock/presentation/pages/products_page.dart';
import '../../features/stock/presentation/pages/stock_movement_page.dart';
import '../../features/stock/presentation/pages/warehouse_form_page.dart';
import '../../features/stock/presentation/providers/product_provider.dart';
import '../../features/stock/domain/repositories/product_repository.dart';
import '../../features/stock/presentation/providers/warehouse_provider.dart';
import '../../features/stock/domain/repositories/warehouse_repository.dart';
import '../../features/suppliers/presentation/pages/supplier_detail_page.dart';
import '../../features/suppliers/presentation/pages/supplier_form_page.dart';
import '../../features/suppliers/presentation/providers/supplier_provider.dart';
import '../../features/suppliers/domain/repositories/supplier_repository.dart';
import '../../features/users/presentation/pages/profile_edit_page.dart';
import '../../features/users/presentation/pages/user_form_page.dart';
import '../../features/users/presentation/providers/user_provider.dart';
import '../../features/users/domain/repositories/user_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/app_shell.dart';
import '../../shared/widgets/app_snack.dart';
import '../errors/error_text.dart';
import 'app_destinations.dart';

/// The page the opener built, carried with the navigation. It is not kept
/// across a refresh or Back, where the route rebuilds the page from its URL.
class ScreenExtra {
  const ScreenExtra(this.builder, {this.fullscreen = false});
  final WidgetBuilder builder;
  final bool fullscreen;
}

/// Opens a page on top of the current screen; completes with what it pops.
Future<T?> openScreen<T>(
  BuildContext context,
  String location,
  WidgetBuilder builder, {
  bool fullscreen = false,
}) {
  if (!isDesktopLayout(context)) {
    return Navigator.of(context, rootNavigator: true).push<T>(
      MaterialPageRoute<T>(fullscreenDialog: fullscreen, builder: builder),
    );
  }
  return context.push<T>(
    location,
    extra: ScreenExtra(builder, fullscreen: fullscreen),
  );
}

/// The URL of the page on top: a pushed page's own, not the one under it.
String topLocation(GoRouter router) {
  final config = router.routerDelegate.currentConfiguration;
  RouteMatchBase? match = config.matches.lastOrNull;
  while (match is ShellRouteMatch) {
    match = match.matches.lastOrNull;
  }
  return (match is ImperativeRouteMatch ? match.matches.uri : config.uri)
      .toString();
}

/// The routes behind [openScreen], for the router's shell.
List<RouteBase> screenRoutes(Ref ref) {
  String home() => homeFor(ref.read(authNotifierProvider).user);

  GoRoute screen(
    String path,
    Widget Function(GoRouterState state) fromUrl, {
    bool fullscreen = false,
    // The list the page sits on when its URL is opened directly. Null: the
    // page is itself a list with something selected.
    bool standalone = false,
  }) => GoRoute(
    path: path,
    pageBuilder: (context, state) {
      final extra = state.extra is ScreenExtra
          ? state.extra! as ScreenExtra
          : null;
      final section = '/${state.uri.pathSegments.first}';
      final parent = section == '/notifications' ? home() : section;
      if (extra != null) {
        return MaterialPage<Object?>(
          key: state.pageKey,
          fullscreenDialog: extra.fullscreen,
          child: Builder(builder: extra.builder),
        );
      }
      // No transition from a URL: the section left behind must be gone
      // before _OverParent builds it again underneath.
      return NoTransitionPage<Object?>(
        key: state.pageKey,
        child: standalone
            ? fromUrl(state)
            : _OverParent(
                location: state.uri.toString(),
                parent: parent,
                fullscreen: fullscreen,
                child: fromUrl(state),
              ),
      );
    },
  );

  String id(GoRouterState s) => s.pathParameters['id']!;

  // A form opened from its URL has nobody waiting for what it pops, so the
  // route saves it.
  Widget customerForm(String? customerId) => _Load(
    parent: '/customers',
    find: (ref) async {
      if (customerId == null) return (null,);
      await ref.read(customerListProvider.notifier).load();
      final e = ref
          .read(customerListProvider)
          .customers
          .where((c) => c.id == customerId)
          .firstOrNull;
      return e == null ? null : (e,);
    },
    builder: (found) => _Saves<CustomerInput>(
      save: (ref, _, input) async {
        final list = ref.read(customerListProvider.notifier);
        customerId == null
            ? await list.add(input)
            : await list.update(customerId, input);
      },
      child: CustomerFormPage(existing: found.$1),
    ),
  );

  Widget supplierForm(String? supplierId) => _Load(
    parent: '/suppliers',
    find: (ref) async {
      if (supplierId == null) return (null,);
      await ref.read(supplierListProvider.notifier).load();
      final e = ref
          .read(supplierListProvider)
          .suppliers
          .where((s) => s.id == supplierId)
          .firstOrNull;
      return e == null ? null : (e,);
    },
    builder: (found) => _Saves<SupplierInput>(
      save: (ref, _, input) async {
        final list = ref.read(supplierListProvider.notifier);
        supplierId == null
            ? await list.add(input)
            : await list.update(supplierId, input);
      },
      child: SupplierFormPage(existing: found.$1),
    ),
  );

  Widget productForm(String? productId) => _Load(
    parent: '/products',
    find: (ref) async {
      if (productId == null) return (null,);
      await ref.read(productListProvider.notifier).load();
      final e = ref
          .read(productListProvider)
          .products
          .where((p) => p.id == productId)
          .firstOrNull;
      return e == null ? null : (e,);
    },
    builder: (found) => _Saves<ProductInput>(
      save: (ref, context, input) async {
        final list = ref.read(productListProvider.notifier);
        if (productId != null) {
          await list.update(productId, input);
          return;
        }
        final l10n = AppLocalizations.of(context)!;
        final saved = await list.add(input);
        if (context.mounted && (saved?.sku ?? '').isNotEmpty) {
          AppSnack.show(context, l10n.productSavedWithCode(saved!.sku!));
        }
      },
      child: ProductFormPage(existing: found.$1),
    ),
  );

  Widget categoryForm(String? categoryId) => _Load(
    parent: '/categories',
    find: (ref) async {
      if (categoryId == null) return (null,);
      await ref.read(categoryListProvider.notifier).load();
      final e = ref
          .read(categoryListProvider)
          .categories
          .where((c) => c.id == categoryId)
          .firstOrNull;
      return e == null ? null : (e,);
    },
    builder: (found) => _Saves<CategoryFormResult>(
      save: (ref, _, r) async {
        final list = ref.read(categoryListProvider.notifier);
        categoryId == null
            ? await list.add(
                name: r.name,
                description: r.description,
                colorHex: r.colorHex,
              )
            : await list.update(
                id: categoryId,
                name: r.name,
                description: r.description,
                colorHex: r.colorHex,
              );
      },
      child: CategoryFormPage(existing: found.$1),
    ),
  );

  Widget warehouseForm(String? warehouseId) => _Load(
    parent: '/warehouses',
    find: (ref) async {
      if (warehouseId == null) return (null,);
      await ref.read(warehouseListProvider.notifier).load();
      final e = ref
          .read(warehouseListProvider)
          .warehouses
          .where((w) => w.id == warehouseId)
          .firstOrNull;
      return e == null ? null : (e,);
    },
    builder: (found) => _Saves<WarehouseInput>(
      save: (ref, _, input) async {
        final list = ref.read(warehouseListProvider.notifier);
        warehouseId == null
            ? await list.add(input)
            : await list.update(warehouseId, input);
      },
      child: WarehouseFormPage(existing: found.$1),
    ),
  );

  Widget userForm(String? userId) => _Load(
    parent: '/users',
    find: (ref) async {
      if (userId == null) return (null,);
      await ref.read(userListProvider.notifier).load();
      final e = ref
          .read(userListProvider)
          .users
          .where((u) => u.id == userId)
          .firstOrNull;
      return e == null ? null : (e,);
    },
    builder: (found) => _Saves<UserInput>(
      save: (ref, context, input) async {
        final list = ref.read(userListProvider.notifier);
        final l10n = AppLocalizations.of(context)!;
        final error = userId == null
            ? await list.add(input)
            : await list.update(userId, input);
        if (!context.mounted) return;
        error == null
            ? AppSnack.show(
                context,
                userId == null ? l10n.userCreated : l10n.userUpdated,
              )
            : AppSnack.error(context, errorText(error, l10n));
      },
      child: UserFormPage(existing: found.$1),
    ),
  );

  Widget salePayment(String saleId) => _Load(
    parent: '/sales',
    find: (ref) async {
      await ref.read(saleListProvider.notifier).load();
      return ref
          .read(saleListProvider)
          .sales
          .where((s) => s.id == saleId)
          .firstOrNull;
    },
    builder: (s) => PaymentPage(
      saleId: s.id,
      party: s.customerName,
      reference: s.displayNumber,
      dueDate: s.dueDate,
    ),
  );

  Widget purchasePayment(String purchaseId) => _Load(
    parent: '/purchases',
    find: (ref) async {
      await ref.read(purchaseListProvider.notifier).load();
      return ref
          .read(purchaseListProvider)
          .purchases
          .where((p) => p.id == purchaseId)
          .firstOrNull;
    },
    builder: (p) => PaymentPage(
      purchaseId: p.id,
      party: p.supplierName,
      reference: p.displayNumber,
    ),
  );

  return [
    screen('/notifications', (_) => const NotificationsPage()),

    screen(
      '/sales/new',
      (_) => const CreateSalePage(),
      fullscreen: true,
    ),
    screen(
      '/sales/:id',
      (s) => SalesPage(initialSelectedId: id(s)),
      standalone: true,
    ),
    screen('/sales/:id/edit', (s) => CreateSalePage(existingSaleId: id(s))),
    screen('/sales/:id/payment', (s) => salePayment(id(s))),

    screen(
      '/purchases/new',
      (_) => const CreatePurchasePage(),
      fullscreen: true,
    ),
    screen(
      '/purchases/:id',
      (s) => PurchasesPage(initialSelectedId: id(s)),
      standalone: true,
    ),
    screen(
      '/purchases/:id/edit',
      (s) => CreatePurchasePage(existingPurchaseId: id(s)),
    ),
    screen('/purchases/:id/payment', (s) => purchasePayment(id(s))),

    screen('/customers/new', (_) => customerForm(null)),
    screen('/customers/:id', (s) => CustomerDetailPage(customerId: id(s))),
    screen('/customers/:id/edit', (s) => customerForm(id(s))),

    screen('/suppliers/new', (_) => supplierForm(null)),
    screen('/suppliers/:id', (s) => SupplierDetailPage(supplierId: id(s))),
    screen('/suppliers/:id/edit', (s) => supplierForm(id(s))),

    screen('/products/new', (_) => productForm(null)),
    // The camera only makes sense when the Stock page is waiting for a code.
    screen(
      '/products/barcode',
      (_) => const ProductsPage(),
      standalone: true,
    ),
    screen('/products/:id', (s) => ProductDetailPage(productId: id(s))),
    screen('/products/:id/edit', (s) => productForm(id(s))),
    screen(
      '/products/:id/movement',
      (s) => StockMovementPage(initialProductId: id(s)),
    ),

    screen('/categories/new', (_) => categoryForm(null)),
    screen('/categories/:id/edit', (s) => categoryForm(id(s))),
    screen('/warehouses/new', (_) => warehouseForm(null)),
    screen('/warehouses/:id/edit', (s) => warehouseForm(id(s))),
    screen('/users/new', (_) => userForm(null)),
    screen('/users/:id/edit', (s) => userForm(id(s))),

    screen(
      '/profile/edit',
      (_) => _Load(
        parent: '/profile',
        find: (ref) async {
          await ref.read(profileProvider.notifier).load();
          return ref.read(profileProvider).user;
        },
        builder: (user) => ProfileEditPage(user: user),
      ),
    ),
  ];
}

/// A page opened by its URL (typed, refreshed): puts its list under it first,
/// so Back has somewhere to go.
class _OverParent extends StatefulWidget {
  const _OverParent({
    required this.location,
    required this.parent,
    required this.fullscreen,
    required this.child,
  });

  final String location;
  final String parent;
  final bool fullscreen;
  final Widget child;

  @override
  State<_OverParent> createState() => _OverParentState();
}

class _OverParentState extends State<_OverParent> {
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final router = GoRouter.of(context);
      if (router.canPop()) {
        setState(() => _ready = true);
        return;
      }
      final child = widget.child;
      final extra = ScreenExtra((_) => child, fullscreen: widget.fullscreen);
      final location = widget.location;
      router.go(widget.parent);
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => router.push(location, extra: extra),
      );
    });
  }

  @override
  Widget build(BuildContext context) =>
      _ready ? widget.child : const Scaffold();
}

/// Loads the record a URL names, then builds its page. Unknown record: the
/// section's list.
class _Load<T> extends ConsumerStatefulWidget {
  const _Load({
    required this.parent,
    required this.find,
    required this.builder,
  });

  final String parent;
  final Future<T?> Function(WidgetRef ref) find;
  final Widget Function(T found) builder;

  @override
  ConsumerState<_Load<T>> createState() => _LoadState<T>();
}

class _LoadState<T> extends ConsumerState<_Load<T>> {
  T? _found;

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      final found = await widget.find(ref);
      if (!mounted) return;
      if (found == null) {
        context.go(widget.parent);
      } else {
        setState(() => _found = found);
      }
    });
  }

  @override
  Widget build(BuildContext context) => _found == null
      ? const Scaffold(body: Center(child: CircularProgressIndicator()))
      : widget.builder(_found as T);
}

/// Saves what a form pops.
class _Saves<T> extends ConsumerWidget {
  const _Saves({required this.save, required this.child});

  final Future<void> Function(WidgetRef ref, BuildContext context, T input) save;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Still standing once the form is gone, for the message after saving.
    final root = Navigator.of(context, rootNavigator: true).context;
    return PopScope<Object?>(
      onPopInvokedWithResult: (didPop, result) {
        if (didPop && result is T) save(ref, root, result);
      },
      child: child,
    );
  }
}
