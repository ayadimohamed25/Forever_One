import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_layout.dart';
import '../../../../shared/widgets/app_shell.dart';
import '../../../../shared/widgets/app_snack.dart';
import '../providers/product_provider.dart';
import '../widgets/product_detail_body.dart';
import '../widgets/product_form_route.dart';
import 'stock_movement_page.dart';

/// One product on its own page (phones, deep links), Stitch "Product
/// details": the cards of [ProductDetailBody], then Edit and Record
/// movement fixed at the bottom.
class ProductDetailPage extends ConsumerWidget {
  final String productId;

  const ProductDetailPage({super.key, required this.productId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final p = ref.watch(productDetailProvider).product;
    final loaded = p != null && p.id == productId;

    Future<void> reload() =>
        ref.read(productDetailProvider.notifier).load(productId);

    Future<void> edit() async {
      if (!loaded) return;
      final input = await openProductForm(context, ref, existing: p);
      if (input == null) return;
      await ref.read(productListProvider.notifier).update(p.id, input);
      if (!context.mounted) return;
      AppSnack.show(context, l10n.productUpdated);
      reload();
    }

    Future<void> movement() async {
      await Navigator.of(context, rootNavigator: true).push(
        MaterialPageRoute(
          builder: (_) => StockMovementPage(initialProductId: productId),
        ),
      );
      reload();
    }

    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.card),
    );
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppDetailTopBar(title: l10n.productDetails),
      body: RefreshIndicator(
        onRefresh: reload,
        child: AppContentFrame(
          maxWidth: 760,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.page,
              AppSpacing.sm,
              AppSpacing.page,
              24,
            ),
            children: [ProductDetailBody(productId: productId)],
          ),
        ),
      ),
      bottomNavigationBar: !loaded
          ? null
          : Container(
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.page,
                    12,
                    AppSpacing.page,
                    12,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 56,
                          child: OutlinedButton(
                            onPressed: edit,
                            style: OutlinedButton.styleFrom(shape: shape),
                            child: Text(l10n.edit),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.gap),
                      Expanded(
                        child: SizedBox(
                          height: 56,
                          child: FilledButton(
                            onPressed: movement,
                            style: FilledButton.styleFrom(shape: shape),
                            child: FittedBox(child: Text(l10n.recordMovement)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
