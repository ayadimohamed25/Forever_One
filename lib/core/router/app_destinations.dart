import 'package:flutter/material.dart';
import '../../features/auth/domain/entities/user_entity.dart';
import '../../l10n/app_localizations.dart';

/// Which sidebar group a destination belongs to, in sidebar order.
/// [overview] items sit at the top level; [account] lives in the account
/// block at the foot of the sidebar instead of the list.
enum NavGroup { overview, sales, purchasing, inventory, intelligence, admin, account }

/// One top-level screen: its route, the permission that opens it, and how it
/// appears in the navigation.
///
/// This list is the single source of truth for both the sidebar/drawer
/// (what a user sees) and the router guard (what a user may open), so the two
/// can never disagree. To add a screen: add its GoRoute inside the ShellRoute
/// in app_router.dart, then add one entry here.
class AppDestination {
  final String route;
  final IconData icon;
  final String Function(AppLocalizations l10n) label;

  /// Null means every signed-in user may open it.
  final String? permission;
  final NavGroup group;

  /// Position inside its group in the sidebar. The list order itself stays
  /// the home-screen priority used by [homeFor].
  final int navOrder;

  /// Sidebar label when it differs from the page title: the bottom bar's
  /// words ("Home" for the dashboard, "Stock" for products), so one place
  /// has one name everywhere.
  final String Function(AppLocalizations l10n)? navLabel;

  const AppDestination({
    required this.route,
    required this.icon,
    required this.label,
    required this.group,
    this.navOrder = 0,
    this.navLabel,
    this.permission,
  });

  String sidebarLabel(AppLocalizations l10n) => (navLabel ?? label)(l10n);

  bool allows(UserEntity? user) =>
      permission == null || (user?.can(permission!) ?? false);
}

final List<AppDestination> appDestinations = [
  AppDestination(
    route: '/dashboard',
    icon: Icons.space_dashboard_outlined,
    label: (l) => l.dashboard,
    permission: 'view_dashboard',
    group: NavGroup.overview,
    navOrder: 0,
    navLabel: (l) => l.tabHome,
  ),
  AppDestination(
    route: '/products',
    icon: Icons.inventory_2_outlined,
    label: (l) => l.products,
    permission: 'view_products',
    group: NavGroup.inventory,
    navOrder: 0,
    navLabel: (l) => l.stock,
  ),
  AppDestination(
    route: '/categories',
    icon: Icons.category_outlined,
    label: (l) => l.categories,
    permission: 'view_products',
    group: NavGroup.inventory,
    navOrder: 1,
  ),
  AppDestination(
    route: '/warehouses',
    icon: Icons.warehouse_outlined,
    label: (l) => l.warehouses,
    // The warehouse pages show contents and value: a role that only picks a
    // warehouse in New sale (view_warehouses) does not get them.
    permission: 'view_warehouse_stock',
    group: NavGroup.inventory,
    navOrder: 2,
  ),
  AppDestination(
    route: '/stock-movement',
    icon: Icons.swap_horiz,
    label: (l) => l.movements,
    permission: 'manage_stock',
    group: NavGroup.inventory,
    navOrder: 3,
  ),
  AppDestination(
    route: '/customers',
    icon: Icons.people_outline,
    label: (l) => l.customers,
    permission: 'view_customers',
    group: NavGroup.sales,
    navOrder: 1,
  ),
  AppDestination(
    route: '/suppliers',
    icon: Icons.local_shipping_outlined,
    label: (l) => l.suppliers,
    permission: 'view_suppliers',
    group: NavGroup.purchasing,
    navOrder: 1,
  ),
  AppDestination(
    route: '/sales',
    icon: Icons.receipt_long_outlined,
    label: (l) => l.sales,
    permission: 'view_sales',
    group: NavGroup.sales,
    navOrder: 0,
  ),
  AppDestination(
    route: '/purchases',
    icon: Icons.shopping_bag_outlined,
    label: (l) => l.purchases,
    permission: 'view_purchases',
    group: NavGroup.purchasing,
    navOrder: 0,
  ),
  AppDestination(
    route: '/ai',
    icon: Icons.auto_awesome_outlined,
    label: (l) => l.aiCopilot,
    permission: 'use_ai',
    group: NavGroup.intelligence,
    navOrder: 1,
  ),
  AppDestination(
    route: '/insights',
    icon: Icons.trending_up,
    label: (l) => l.insights,
    permission: 'view_insights',
    group: NavGroup.intelligence,
    navOrder: 0,
  ),
  AppDestination(
    route: '/scan',
    icon: Icons.qr_code_scanner,
    label: (l) => l.scanner,
    permission: 'scan_documents',
    group: NavGroup.intelligence,
    navOrder: 2,
  ),
  AppDestination(
    route: '/users',
    icon: Icons.group_outlined,
    label: (l) => l.users,
    permission: 'manage_users',
    group: NavGroup.admin,
    navOrder: 0,
  ),
  AppDestination(
    route: '/audit',
    icon: Icons.manage_history_outlined,
    label: (l) => l.auditLog,
    permission: 'view_audit',
    group: NavGroup.admin,
    navOrder: 1,
  ),
  // The seller printed on invoices and credit notes (admin only).
  AppDestination(
    route: '/company',
    icon: Icons.storefront_outlined,
    label: (l) => l.companySettings,
    permission: 'manage_company',
    group: NavGroup.admin,
    navOrder: 2,
  ),
  AppDestination(
    route: '/profile',
    icon: Icons.person_outline,
    label: (l) => l.myProfile,
    group: NavGroup.account,
    navOrder: 0,
  ),
];

/// The five screens in the phone's bottom bar, in tab order (mobile board:
/// Home · Sales · Stock · Customers · More). Each is a branch of the router's
/// StatefulShellRoute, so switching tabs keeps each tab's scroll position and
/// state. `/more` lists everything else, grouped like the web sidebar.
const tabRoutes = [
  '/dashboard',
  '/sales',
  '/products',
  '/customers',
  '/stock-movement',
  moreRoute,
];

/// The bottom-bar tabs [user] gets, in order: the tabs their role may open,
/// at most four, then More. A stock manager (no sales, no customers) gets
/// Home · Stock · Movements · More; the admin keeps Home · Sales · Stock ·
/// Customers · More, and Movements stays in More.
List<String> visibleTabs(UserEntity? user) {
  final allowed = [
    for (final r in tabRoutes)
      if (r != moreRoute && (destinationFor(r)?.allows(user) ?? false)) r,
  ];
  return [...allowed.take(4), moreRoute];
}

/// The phone's More tab. Not in [appDestinations]: every signed-in user may
/// open it, and the sidebar never shows it.
const moreRoute = '/more';

/// The shell's navigator and one per bottom-bar tab. The web sidebar closes
/// the pages pushed on them before it switches section.
final sectionNavigatorKeys =
    List.generate(7, (_) => GlobalKey<NavigatorState>());

/// The destination a location belongs to, matched on its first segment so
/// `/products/42` still selects Products.
AppDestination? destinationFor(String location) {
  final path = Uri.parse(location).path;
  final first = path.split('/').where((s) => s.isNotEmpty).firstOrNull;
  if (first == null) return null;
  for (final d in appDestinations) {
    if (d.route == '/$first') return d;
  }
  return null;
}

/// The permission a location needs: its section's, or for the pages that
/// change something (new, edit, payment, movement, barcode) the matching
/// "manage" permission, so a role that may only look cannot open a form by
/// typing its address.
String? permissionFor(String location) {
  final segments = Uri.parse(location).pathSegments;
  final destination = destinationFor(location);
  if (destination == null || segments.isEmpty) return null;
  final changes = segments.skip(1).any(
      {'new', 'edit', 'payment', 'movement', 'barcode'}.contains);
  if (!changes) return destination.permission;
  if (segments.last == 'payment') return 'manage_payments';
  if (segments.last == 'movement') return 'manage_stock';
  return switch (segments.first) {
    'sales' => 'manage_sales',
    'purchases' => 'manage_purchases',
    'customers' => 'manage_customers',
    'suppliers' => 'manage_suppliers',
    'products' || 'categories' => 'manage_products',
    'warehouses' => 'manage_warehouses',
    'users' => 'manage_users',
    // /profile/edit: everyone edits their own profile.
    _ => destination.permission,
  };
}

/// The sidebar items of [group] that [user] may open, in sidebar order.
List<AppDestination> navItems(NavGroup group, UserEntity? user) =>
    appDestinations.where((d) => d.group == group && d.allows(user)).toList()
      ..sort((a, b) => a.navOrder.compareTo(b.navOrder));

/// Where to send a signed-in user who has nowhere better to go: the first
/// screen they are allowed to open (Dashboard for most roles), else Profile,
/// which everyone may open. Never a route they would be bounced from.
String homeFor(UserEntity? user) {
  for (final d in appDestinations) {
    if (d.allows(user)) return d.route;
  }
  return '/profile';
}
