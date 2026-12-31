import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foreverone/core/theme/app_theme.dart';
import 'package:foreverone/features/auth/presentation/pages/login_page.dart';
import 'package:foreverone/features/auth/presentation/pages/signup_page.dart';
import 'package:foreverone/features/customers/presentation/pages/customer_form_page.dart';
import 'package:foreverone/features/purchases/presentation/pages/create_purchase_page.dart';
import 'package:foreverone/features/sales/presentation/pages/create_sale_page.dart';
import 'package:foreverone/features/stock/presentation/pages/category_form_page.dart';
import 'package:foreverone/features/stock/presentation/pages/product_form_page.dart';
import 'package:foreverone/features/stock/presentation/pages/stock_movement_page.dart';
import 'package:foreverone/features/stock/presentation/pages/warehouse_form_page.dart';
import 'package:foreverone/features/suppliers/presentation/pages/supplier_form_page.dart';
import 'package:foreverone/features/users/presentation/pages/user_form_page.dart';
import 'package:foreverone/l10n/app_localizations.dart';
import 'package:foreverone/shared/widgets/app_cancel_dialog.dart';
import 'package:foreverone/shared/widgets/app_notes_dialog.dart';

/// Owner's request (v1.5): the hint inside a field ("name@company.tn") was
/// smaller than the field's label. In every form the typed text and the hint
/// are the same size, 16, one step above the label (15).
void main() {
  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
      (call) async => null,
    );
  });

  Future<void> pump(WidgetTester tester, double width, Widget home) async {
    tester.view.physicalSize = Size(width, 3000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      child: MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: home,
      ),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(seconds: 1));
  }

  void check(WidgetTester tester) {
    final fields = tester.widgetList<EditableText>(find.byType(EditableText));
    expect(fields, isNotEmpty);
    for (final f in fields) {
      expect(f.style.fontSize, 16, reason: 'typed text: ${f.controller.text}');
    }
    final decorators =
        tester.elementList(find.byType(InputDecorator)).toList();
    for (final e in decorators) {
      final d = (e.widget as InputDecorator)
          .decoration
          .applyDefaults(Theme.of(e).inputDecorationTheme);
      expect(d.hintStyle?.fontSize, 16, reason: 'hint "${d.hintText}"');
      expect(d.labelStyle?.fontSize, 16, reason: 'label "${d.labelText}"');
    }
  }

  final forms = <String, Widget Function()>{
    'login': () => const LoginPage(),
    'sign up': () => const SignUpPage(),
    'product': () => const ProductFormPage(),
    'category': () => const CategoryFormPage(),
    'warehouse': () => const WarehouseFormPage(),
    'customer': () => const CustomerFormPage(),
    'supplier': () => const SupplierFormPage(),
    'user': () => const UserFormPage(),
    'sale': () => const CreateSalePage(),
    'purchase': () => const CreatePurchasePage(),
    'stock movement': () => const StockMovementPage(),
  };
  for (final width in [1280.0, 412.0]) {
    for (final entry in forms.entries) {
      testWidgets('${entry.key} at ${width.toInt()}px: text and hint are 16',
          (tester) async {
        await pump(tester, width, entry.value());
        check(tester);
      });
    }
  }

  testWidgets('the cancel dialog shows what its focused box is for',
      (tester) async {
    await pump(tester, 412, Builder(
      builder: (c) => Scaffold(
        body: TextButton(
          onPressed: () => showCancelDialog(c,
              title: 't', message: 'm', confirmLabel: 'c', keepLabel: 'k'),
          child: const Text('open'),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Reason (required)').hitTestable(), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(TextField),
        matching: find.text('Reason (required)'),
      ),
      findsNothing,
    );
  });

  for (final (name, open) in <(String, void Function(BuildContext))>[
    ('cancel', (c) => showCancelDialog(c, title: 't', message: 'm', confirmLabel: 'c', keepLabel: 'k')),
    ('notes', (c) => showNotesDialog(c, initial: 'Livrer le matin')),
  ]) {
    testWidgets('$name dialog: text and label are 16', (tester) async {
      await pump(tester, 412, Builder(
        builder: (c) => Scaffold(
          body: TextButton(onPressed: () => open(c), child: const Text('open')),
        ),
      ));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      check(tester);
    });
  }
}
