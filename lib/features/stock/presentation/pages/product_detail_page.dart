import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/errors/error_text.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_layout.dart';
import '../../../../shared/widgets/app_shell.dart';
import '../../../../shared/widgets/app_snack.dart';
import '../../../../shared/widgets/app_widgets.dart';
import '../providers/product_provider.dart';
import '../widgets/product_detail_body.dart';
import '../widgets/product_form_route.dart';
import 'stock_movement_page.dart';
import '../../../../shared/widgets/web/web_layout.dart';
import '../../../../core/router/screen_routes.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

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

    // Same confirmation and rules as the list's row menu.
    Future<void> remove() async {
      if (!loaded) return;
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l10n.deleteConfirmTitle(p.name)),
          content: Text(l10n.deleteConfirmMessage),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(l10n.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              style: TextButton.styleFrom(foregroundColor: AppColors.danger),
              child: Text(l10n.delete),
            ),
          ],
        ),
      );
      if (confirmed != true || !context.mounted) return;
      final error = await ref.read(productListProvider.notifier).remove(p.id);
      if (!context.mounted) return;
      if (error == null) {
        AppSnack.show(context, l10n.productDeleted);
        Navigator.of(context).pop();
      } else {
        AppSnack.show(
          context,
          error == 'PRODUCT_IN_USE'
              ? l10n.productInUse
              : errorText(error, l10n),
          error: true,
        );
      }
    }

    Future<void> movement() async {
      await openScreen(
        context,
        '/products/$productId/movement',
        (_) => StockMovementPage(initialProductId: productId),
      );
      reload();
    }

    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.card),
    );
    final canEdit = ref.can('manage_products');
    final canMove = ref.can('manage_stock');
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppDetailTopBar(
        title: l10n.productDetails,
        actions: !loaded || !canEdit
            ? const []
            : [
                AppRowMenu(
                  actions: [
                    AppMenuAction(
                      label: l10n.edit,
                      icon: Icons.edit_outlined,
                      onTap: edit,
                    ),
                    AppMenuAction(
                      label: l10n.delete,
                      icon: Icons.delete_outline,
                      destructive: true,
                      onTap: remove,
                    ),
                  ],
                ),
              ],
      ),
      body: isDesktopLayout(context)
          ? WebPage(main: [ProductDetailBody(productId: productId)])
          : RefreshIndicator(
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
      // The web header card has the two buttons.
      bottomNavigationBar:
          !loaded || isDesktopLayout(context) || (!canEdit && !canMove)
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
                      if (canEdit)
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
                      if (canEdit && canMove)
                        const SizedBox(width: AppSpacing.gap),
                      if (canMove)
                        Expanded(
                          child: SizedBox(
                            height: 56,
                            child: FilledButton(
                              onPressed: movement,
                              style: FilledButton.styleFrom(shape: shape),
                              child: FittedBox(
                                child: Text(l10n.recordMovement),
                              ),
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
