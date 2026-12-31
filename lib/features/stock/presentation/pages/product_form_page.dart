import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/di/locale_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_layout.dart';
import '../../../../shared/widgets/app_pressable.dart';
import '../../../suppliers/presentation/providers/supplier_provider.dart';
import '../../domain/entities/product_entity.dart';
import '../../domain/repositories/product_repository.dart';
import '../providers/product_provider.dart';
import '../../../../shared/widgets/app_widgets.dart';
import '../../../../shared/widgets/app_shell.dart';
import '../../../../shared/widgets/web/web_layout.dart';
import '../../../../shared/widgets/unsaved_changes.dart';

/// Tunisian VAT rates.
const _vatRates = [0.0, 7.0, 13.0, 19.0];

/// Full-page product form. Pops with a [ProductInput] on save, or null when
/// the user backs out. One field per row so no label is ever truncated.
class ProductFormPage extends ConsumerStatefulWidget {
  final ProductEntity? existing;

  const ProductFormPage({super.key, this.existing});

  @override
  ConsumerState<ProductFormPage> createState() => _ProductFormPageState();
}

class _ProductFormPageState extends ConsumerState<ProductFormPage>
    with UnsavedChanges<ProductFormPage> {
  late final TextEditingController skuController;
  late final TextEditingController barcodeController;
  late final TextEditingController nameController;
  late final TextEditingController descriptionController;
  late final TextEditingController priceController;
  late final TextEditingController costController;
  late final TextEditingController minController;
  late final TextEditingController maxController;
  late final TextEditingController shelfController;
  late final TextEditingController unitController;
  late final TextEditingController purchaseUnitController;
  late final TextEditingController unitsPerPurchaseController;
  late final TextEditingController notesController;

  String? categoryId;
  String? supplierId;
  double vatRate = 19;
  bool isActive = true;

  bool get isEdit => widget.existing != null;
  bool get canSave => nameController.text.trim().isNotEmpty;

  @override
  List<Object?> get formValues => [
    categoryId,
    supplierId,
    vatRate,
    isActive,
    skuController.text,
    barcodeController.text,
    nameController.text,
    descriptionController.text,
    priceController.text,
    costController.text,
    minController.text,
    maxController.text,
    shelfController.text,
    unitController.text,
    purchaseUnitController.text,
    unitsPerPurchaseController.text,
    notesController.text,
  ];

  @override
  void initState() {
    super.initState();
    final e = widget.existing;

    skuController = TextEditingController(text: e?.sku ?? '');
    barcodeController = TextEditingController(text: e?.barcode ?? '');
    nameController = TextEditingController(text: e?.name ?? '')
      ..addListener(() => setState(() {}));
    descriptionController = TextEditingController(text: e?.description ?? '');
    priceController = TextEditingController(
      text: e != null ? e.price.toStringAsFixed(2) : '',
    );
    costController = TextEditingController(
      text: e != null ? e.cost.toStringAsFixed(2) : '',
    );
    minController = TextEditingController(
      text: (e?.minThreshold ?? 0).toString(),
    );
    maxController = TextEditingController(
      text: e?.maxThreshold?.toString() ?? '',
    );
    shelfController = TextEditingController(text: e?.shelfLocation ?? '');
    unitController = TextEditingController(
      text:
          e?.unit ??
          (ref.read(localeProvider).languageCode == 'fr' ? 'unité' : 'unit'),
    );
    purchaseUnitController = TextEditingController(text: e?.purchaseUnit ?? '');
    unitsPerPurchaseController = TextEditingController(
      text: (e?.unitsPerPurchase ?? 1).toString(),
    );
    notesController = TextEditingController(text: e?.notes ?? '');

    categoryId = e?.categoryId;
    supplierId = e?.defaultSupplierId;
    vatRate = e?.vatRate ?? 19;
    isActive = e?.isActive ?? true;

    Future.microtask(() {
      ref.read(categoryListProvider.notifier).load();
      ref.read(supplierListProvider.notifier).load();
    });
    markClean();
  }

  @override
  void dispose() {
    for (final c in [
      skuController,
      barcodeController,
      nameController,
      descriptionController,
      priceController,
      costController,
      minController,
      maxController,
      shelfController,
      unitController,
      purchaseUnitController,
      unitsPerPurchaseController,
      notesController,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _orNull(TextEditingController c) =>
      c.text.trim().isEmpty ? null : c.text.trim();

  /// Accepts both "12.5" and "12,5" — French keyboards use a comma.
  double? _decimal(TextEditingController c) =>
      double.tryParse(c.text.trim().replaceAll(',', '.'));

  void _save() {
    if (!canSave) return;

    Navigator.of(context).pop(
      ProductInput(
        sku: _orNull(skuController),
        name: nameController.text.trim(),
        description: _orNull(descriptionController),
        categoryId: categoryId,
        defaultSupplierId: supplierId,
        barcode: _orNull(barcodeController),
        price: _decimal(priceController) ?? 0,
        cost: _decimal(costController) ?? 0,
        vatRate: vatRate,
        minThreshold: int.tryParse(minController.text.trim()) ?? 0,
        maxThreshold: int.tryParse(maxController.text.trim()),
        shelfLocation: _orNull(shelfController),
        isActive: isActive,
        notes: _orNull(notesController),
        unit: unitController.text.trim().isEmpty
            ? 'unit'
            : unitController.text.trim(),
        purchaseUnit: _orNull(purchaseUnitController),
        unitsPerPurchase:
            int.tryParse(unitsPerPurchaseController.text.trim()) ?? 1,
      ),
    );
  }

  // ── Building blocks ──

  Widget _section(String title, List<Widget> fields) =>
      AppFormSection(title: title, children: fields);

  /// Two short fields side by side (stacked on very narrow phones).
  Widget _pair(Widget left, Widget right) => LayoutBuilder(
    builder: (context, box) => box.maxWidth >= 280
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: left),
              const SizedBox(width: 12),
              Expanded(child: right),
            ],
          )
        : Column(children: [left, const SizedBox(height: 14), right]),
  );

  Widget _field(
    TextEditingController controller,
    String label, {
    TextInputType? keyboard,
    int maxLines = 1,
    String? suffix,
    bool required = false,
    String? hint,
  }) {
    return AppLabeledField(
      label: label,
      required: required,
      child: TextField(
        controller: controller,
        keyboardType: keyboard,
        maxLines: maxLines,
        style: AppTheme.font(size: 16),
        decoration: appFieldDecoration(hint: hint, suffix: suffix),
      ),
    );
  }

  Widget _dropdown<T>({
    required Key key,
    required String label,
    required IconData icon,
    required T? value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    return AppLabeledField(
      label: label,
      child: DropdownButtonFormField<T>(
        key: key,
        initialValue: value,
        isExpanded: true,
        items: items,
        onChanged: onChanged,
        style: AppTheme.font(size: 16, color: AppColors.textPrimary),
        dropdownColor: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        icon: const Icon(Icons.expand_more, color: AppColors.icon),
        decoration: appFieldDecoration(),
      ),
    );
  }

  /// Stitch: one tile per VAT rate, the chosen one navy.
  Widget _vatTiles(List<double> rates) => Row(
    children: [
      for (var i = 0; i < rates.length; i++) ...[
        if (i > 0) const SizedBox(width: 10),
        Expanded(
          child: AppPressable(
            onTap: () => setState(() => vatRate = rates[i]),
            selected: vatRate == rates[i],
            semanticLabel: '${rates[i].toStringAsFixed(0)} %',
            color: vatRate == rates[i]
                ? AppColors.primary
                : AppColors.primarySoft,
            borderRadius: BorderRadius.circular(AppRadius.card),
            child: SizedBox(
              height: 52,
              child: Center(
                child: Text(
                  '${rates[i].toStringAsFixed(0)} %',
                  style: AppTheme.font(
                    size: 16,
                    weight: FontWeight.w600,
                    tabularFigures: true,
                    color: vatRate == rates[i]
                        ? Colors.white
                        : AppColors.textPrimary,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    ],
  );

  @override
  Widget build(BuildContext context) =>
      guardLeave(context, _buildForm(context));

  Widget _buildForm(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final categories = ref.watch(categoryListProvider).categories;
    final suppliers = ref.watch(supplierListProvider).suppliers;

    // The dropdowns only accept a value that is in their item list. Until the
    // lists load, show "none"; the key forces a rebuild once they arrive.
    final safeCategory = categories.any((c) => c.id == categoryId)
        ? categoryId
        : null;
    final safeSupplier = suppliers.any((s) => s.id == supplierId)
        ? supplierId
        : null;
    final vatOptions = {..._vatRates, vatRate}.toList()..sort();

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppDetailTopBar(
        title: isEdit ? l10n.editProduct : l10n.newProduct,
        subtitle: isEdit ? widget.existing!.name : null,
        close: true,
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: isDesktopLayout(context) ? 800 : 720,
          ),
          child: ListView(
            padding: EdgeInsets.all(
              isDesktopLayout(context) ? 24 : AppSpacing.page,
            ),
            children: [
              _section(l10n.generalInfo, [
                _field(
                  nameController,
                  l10n.name,
                  required: true,
                  hint: l10n.hintProductName,
                ),
                ...webFieldRow(context, [
                  _field(
                    skuController,
                    l10n.sku,
                    hint: l10n.productCodeAutoHint,
                  ),
                  _field(barcodeController, l10n.barcode, hint: 'EAN-13'),
                ]),
                ...webFieldRow(context, [
                  _dropdown<String?>(
                    key: ValueKey('category-${categories.length}'),
                    label: l10n.category,
                    icon: Icons.category_outlined,
                    value: safeCategory,
                    items: [
                      DropdownMenuItem<String?>(
                        value: null,
                        child: Text(l10n.noCategory),
                      ),
                      ...categories.map(
                        (c) => DropdownMenuItem<String?>(
                          value: c.id,
                          child: Text(c.name, maxLines: 1),
                        ),
                      ),
                    ],
                    onChanged: (v) => setState(() => categoryId = v),
                  ),
                  _dropdown<String?>(
                    key: ValueKey('supplier-${suppliers.length}'),
                    label: l10n.defaultSupplier,
                    icon: Icons.local_shipping_outlined,
                    value: safeSupplier,
                    items: [
                      DropdownMenuItem<String?>(
                        value: null,
                        child: Text(l10n.noSupplier),
                      ),
                      ...suppliers.map(
                        (s) => DropdownMenuItem<String?>(
                          value: s.id,
                          child: Text(s.name, maxLines: 1),
                        ),
                      ),
                    ],
                    onChanged: (v) => setState(() => supplierId = v),
                  ),
                ]),
                _field(
                  descriptionController,
                  l10n.description,
                  maxLines: 3,
                  hint: l10n.hintDescription,
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: isActive,
                  title: Text(
                    l10n.productActive,
                    style: AppTheme.font(size: 16, weight: FontWeight.w500),
                  ),
                  onChanged: (v) => setState(() => isActive = v),
                ),
              ]),
              _section(l10n.pricingAndVat, [
                ...webFieldRow(context, [
                  _field(
                    priceController,
                    l10n.priceHt,
                    keyboard: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    suffix: 'DT',
                    hint: '0.00',
                  ),
                  _field(
                    costController,
                    l10n.cost,
                    keyboard: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    suffix: 'DT',
                    hint: '0.00',
                  ),
                  AppLabeledField(
                    label: l10n.vatRate,
                    child: _vatTiles(vatOptions),
                  ),
                ]),
              ]),
              _section(l10n.unitsAndPackaging, [
                ...webFieldRow(context, [
                  _field(
                    unitController,
                    l10n.saleUnit,
                    hint: l10n.hintSaleUnit,
                  ),
                  _field(
                    purchaseUnitController,
                    l10n.purchaseUnit,
                    hint: l10n.hintPurchaseUnit,
                  ),
                  _field(
                    unitsPerPurchaseController,
                    l10n.unitsPerPurchase,
                    keyboard: TextInputType.number,
                    hint: l10n.hintUnitsPer,
                  ),
                ]),
              ]),
              _section(l10n.stockSettings, [
                if (isDesktopLayout(context))
                  ...webFieldRow(context, [
                    _field(
                      minController,
                      l10n.minThreshold,
                      keyboard: TextInputType.number,
                    ),
                    _field(
                      maxController,
                      l10n.maxThreshold,
                      keyboard: TextInputType.number,
                    ),
                    _field(
                      shelfController,
                      l10n.shelfLocation,
                      hint: l10n.hintShelf,
                    ),
                  ])
                else ...[
                  _pair(
                    _field(
                      minController,
                      l10n.minThreshold,
                      keyboard: TextInputType.number,
                    ),
                    _field(
                      maxController,
                      l10n.maxThreshold,
                      keyboard: TextInputType.number,
                    ),
                  ),
                  _field(
                    shelfController,
                    l10n.shelfLocation,
                    hint: l10n.hintShelf,
                  ),
                ],
              ]),
              _section(l10n.notes, [
                _field(
                  notesController,
                  l10n.notes,
                  maxLines: 3,
                  hint: l10n.hintNotes,
                ),
              ]),
              const SizedBox(height: 4),
              Text(
                '* ${l10n.requiredField}',
                style: AppTheme.font(size: 12, color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: AppFixedActionButton(
        label: l10n.save,
        onPressed: canSave ? _save : null,
      ),
    );
  }
}
