import 'package:flutter_test/flutter_test.dart';
import 'package:foreverone/core/router/app_destinations.dart';
import 'package:foreverone/l10n/app_localizations_en.dart';
import 'package:foreverone/l10n/app_localizations_fr.dart';

void main() {
  // The drawer uses the same names as the bottom bar and the screen titles.
  test('Sales is "Sales" in the drawer, not "Invoices"', () {
    final sales = destinationFor('/sales')!;
    expect(sales.sidebarLabel(AppLocalizationsEn()), 'Sales');
    expect(sales.sidebarLabel(AppLocalizationsFr()), 'Ventes');
    expect(sales.sidebarLabel(AppLocalizationsEn()),
        AppLocalizationsEn().sales, reason: 'same as the bottom bar');
  });

  test('stock movements are "Stock movements" in the drawer', () {
    final moves = destinationFor('/stock-movement')!;
    expect(moves.sidebarLabel(AppLocalizationsEn()), 'Stock movements');
    expect(moves.sidebarLabel(AppLocalizationsFr()), 'Mouvements de stock');
  });
}
