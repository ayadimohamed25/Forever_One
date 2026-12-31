import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Shape scale (Stitch "Precision Enterprise Mobile"): structured
/// rectangles, never capsule buttons.
class AppRadius {
  AppRadius._();

  /// Cards and data modules (rounded-lg).
  static const double card = 8;

  /// Inputs and buttons (rounded-md).
  static const double control = 6;

  /// Status pills and small counters (rounded DEFAULT).
  static const double chip = 4;

  /// Bottom sheets and dialogs, top corners (rounded-xl).
  static const double sheet = 12;

  /// Filter chips and the count badge: fully rounded.
  static const double pill = 999;
}

/// Spacing scale: 4 · 8 · 12 · 16 · 24.
class AppSpacing {
  AppSpacing._();
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;

  /// Page side margin on a phone.
  static const double page = 16;

  /// Gap between cards.
  static const double gap = 12;

  /// Minimum touch target.
  static const double touch = 44;

  /// Bottom gap under a list, so the floating add button never covers the
  /// last row (button 56 + margin 16 + air).
  static const double fabClearance = 88;
}

class AppTheme {
  AppTheme._();

  /// The one font of the app, bundled (assets/fonts), so it renders the same
  /// offline. Figures use it too, with tabular numerals.
  static const fontFamily = 'Inter';

  /// Money and KPI figures use tabular numerals so columns line up.
  static const List<FontFeature> tabular = [FontFeature.tabularFigures()];

  /// An Inter style.
  static TextStyle font({
    double size = 14,
    FontWeight weight = FontWeight.w400,
    Color color = AppColors.textPrimary,
    double? letterSpacing,
    double? height,
    bool tabularFigures = false,
  }) {
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: size,
      fontWeight: weight,
      color: color,
      letterSpacing: letterSpacing,
      height: height,
      fontFeatures: tabularFigures ? tabular : null,
    );
  }

  /// A heading style. Same family as the body (Inter), bolder and slightly
  /// tighter; kept as its own entry point for the titles.
  static TextStyle heading({
    double size = 20,
    FontWeight weight = FontWeight.w700,
    Color color = AppColors.textPrimary,
    double? height,
    bool tabularFigures = false,
  }) {
    return font(
      size: size,
      weight: weight,
      color: color,
      letterSpacing: -0.01 * size,
      height: height,
      tabularFigures: tabularFigures,
    );
  }

  // ── Stitch type scale ──
  // headline-lg-mobile 24/32 700 · headline-md 20/28 600 · headline-sm 18/24
  // 600 · title-md 16/22 600 · title-sm 14/20 600 · body-lg 16/24 ·
  // body-md 14/20 · body-sm 12/16 · label-lg 14/20 500 · label-md 12/16 500
  // · label-sm 11/14 600 +0.04em · currency-display 24/30 700 ·
  // currency-row 15/20 600.

  static TextStyle get headlineLg => heading(size: 24, height: 32 / 24);
  static TextStyle get headlineMd =>
      heading(size: 20, weight: FontWeight.w600, height: 28 / 20);
  static TextStyle get headlineSm =>
      heading(size: 18, weight: FontWeight.w600, height: 24 / 18);
  static TextStyle get titleMd =>
      font(size: 16, weight: FontWeight.w600, height: 22 / 16);
  static TextStyle get titleSm =>
      font(size: 14, weight: FontWeight.w600, height: 20 / 14);
  static TextStyle get bodyLg => font(size: 16, height: 24 / 16);
  static TextStyle get bodyMd => font(size: 14, height: 20 / 14);
  static TextStyle get bodySm =>
      font(size: 12, height: 16 / 12, color: AppColors.textSecondary);
  static TextStyle get labelLg =>
      font(size: 14, weight: FontWeight.w500, height: 20 / 14);
  static TextStyle get labelMd =>
      font(size: 12, weight: FontWeight.w500, height: 16 / 12);

  /// Small caps-style labels (summary card titles, drawer sections).
  static TextStyle get labelSm => font(
        size: 11,
        weight: FontWeight.w600,
        height: 14 / 11,
        letterSpacing: 0.44,
        color: AppColors.textSecondary,
      );

  /// A large money figure (summary cards, totals).
  static TextStyle get currencyDisplay =>
      font(size: 24, weight: FontWeight.w700, height: 30 / 24, tabularFigures: true);

  /// A money figure in a list row.
  static TextStyle get currencyRow =>
      font(size: 15, weight: FontWeight.w600, height: 20 / 15, tabularFigures: true);

  // ── Type scale: page title 20 (28 on wide), section 16, body 14, caption 12 ──

  static TextStyle get pageTitle => heading(size: 20, height: 1.2);

  /// Page title on wide screens, above the content.
  static TextStyle get pageTitleWide => heading(size: 28, height: 1.2);

  /// The big money figure of a hero card.
  static TextStyle get hero =>
      heading(size: 32, height: 1.15, tabularFigures: true);

  /// Kept name: the dashboard greeting is now a page-title-sized line.
  static TextStyle get greeting => pageTitle;

  /// Large KPI figure on a card.
  static TextStyle get kpi => currencyDisplay;

  static TextStyle get sectionTitle =>
      heading(size: 16, weight: FontWeight.w600, height: 1.3);

  /// Caption / secondary line.
  static TextStyle get label =>
      font(size: 12, color: AppColors.textSecondary, height: 1.35);

  static TextStyle get caption => label;

  /// What is typed in a form field, and its placeholder: the same size in
  /// every form, one step above the field's label (15).
  static TextStyle get fieldText => font(size: 16);
  static TextStyle get fieldHint =>
      font(size: 16, color: AppColors.textMuted);

  static TextStyle get body => font(size: 14, height: 1.45);

  static TextStyle get rowTitle =>
      font(size: 14, weight: FontWeight.w500, height: 1.3);

  static TextStyle get money =>
      font(size: 14, weight: FontWeight.w600, tabularFigures: true);

  static OutlineInputBorder _border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.control),
        borderSide: BorderSide(color: color, width: width),
      );

  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.light,
    ).copyWith(
      primary: AppColors.primary,
      onPrimary: Colors.white,
      secondary: AppColors.primary,
      surface: AppColors.surface,
      onSurface: AppColors.textPrimary,
      onSurfaceVariant: AppColors.textSecondary,
      outline: AppColors.fieldBorder,
      outlineVariant: AppColors.border,
      error: AppColors.danger,
    );

    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.control),
    );
    final buttonText = font(size: 14, weight: FontWeight.w600);

    final textTheme = TextTheme(
      displaySmall: font(size: 28, weight: FontWeight.w600),
      headlineLarge: kpi,
      headlineMedium: pageTitle,
      headlineSmall: font(size: 18, weight: FontWeight.w600),
      titleLarge: pageTitle,
      titleMedium: rowTitle,
      titleSmall: font(size: 13, weight: FontWeight.w600),
      bodyLarge: body,
      bodyMedium: font(size: 14),
      bodySmall: label,
      labelLarge: buttonText,
      labelMedium: label,
      labelSmall: font(size: 12, color: AppColors.textSecondary),
    );

    return ThemeData(
      useMaterial3: true,
      fontFamily: fontFamily,
      colorScheme: scheme,
      textTheme: textTheme,
      scaffoldBackgroundColor: AppColors.canvas,
      splashFactory: InkRipple.splashFactory,
      highlightColor: Colors.transparent,
      // Keyboard focus is drawn by AppPressable / AppIconButton as a 2px
      // ring; a theme focus fill on top would double it.
      focusColor: Colors.transparent,
      hoverColor: AppColors.surfaceAlt,
      dividerColor: AppColors.border,

      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: pageTitle,
        iconTheme: const IconThemeData(color: AppColors.icon, size: 22),
        shape: const Border(bottom: BorderSide(color: AppColors.border)),
      ),

      cardTheme: CardThemeData(
        elevation: 0,
        color: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
          side: const BorderSide(color: AppColors.border),
        ),
      ),

      iconTheme: const IconThemeData(color: AppColors.icon, size: 22),

      // Primary: filled blue, white text, 48 high. Disabled is clearly
      // disabled: light grey with grey text.
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.border,
          disabledForegroundColor: AppColors.textMuted,
          minimumSize: const Size(88, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          elevation: 0,
          shape: buttonShape,
          textStyle: buttonText,
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.border,
          disabledForegroundColor: AppColors.textMuted,
          minimumSize: const Size(88, 48),
          elevation: 0,
          shape: buttonShape,
          textStyle: buttonText,
        ),
      ),

      // Secondary: white with a border.
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textLabel,
          backgroundColor: AppColors.surface,
          disabledForegroundColor: AppColors.textMuted,
          minimumSize: const Size(88, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          side: const BorderSide(color: AppColors.fieldBorder),
          shape: buttonShape,
          textStyle: buttonText,
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
          minimumSize: const Size(48, 44),
          shape: buttonShape,
          textStyle: font(size: 14, weight: FontWeight.w600),
        ),
      ),

      // Fields: white, 1px grey border, 48 high, primary border on focus,
      // red border + message on error. Labels sit ABOVE the field (see
      // AppTextField / AppLabeledField), never floating on the border.
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        isDense: true,
        constraints: const BoxConstraints(minHeight: 48),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        floatingLabelBehavior: FloatingLabelBehavior.never,
        border: _border(AppColors.fieldBorder),
        enabledBorder: _border(AppColors.fieldBorder),
        disabledBorder: _border(AppColors.border),
        focusedBorder: _border(AppColors.primary, 2),
        errorBorder: _border(AppColors.danger),
        focusedErrorBorder: _border(AppColors.danger, 2),
        labelStyle: font(size: 16, color: AppColors.textSecondary),
        hintStyle: fieldHint,
        errorStyle: font(size: 12, color: AppColors.dangerText),
        prefixIconColor: AppColors.iconMuted,
        suffixIconColor: AppColors.iconMuted,
      ),

      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 3,
        focusElevation: 3,
        hoverElevation: 4,
        highlightElevation: 3,
        extendedTextStyle: font(size: 15, weight: FontWeight.w600, color: Colors.white),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
      ),

      chipTheme: ChipThemeData(
        // Inactive: white, grey text, 1px border. Active: navy, white text.
        backgroundColor: AppColors.surface,
        selectedColor: AppColors.primary,
        disabledColor: AppColors.fill,
        side: const BorderSide(color: AppColors.border),
        showCheckmark: false,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        shape: const StadiumBorder(),
        labelStyle: font(size: 14, weight: FontWeight.w500, color: AppColors.textSecondary),
        secondaryLabelStyle:
            font(size: 14, weight: FontWeight.w600, color: Colors.white),
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.sheet),
        ),
        titleTextStyle: font(size: 18, weight: FontWeight.w600),
        contentTextStyle:
            font(size: 14, height: 1.45, color: AppColors.textSecondary),
      ),

      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        modalBarrierColor: AppColors.scrim,
        shape: RoundedRectangleBorder(
          borderRadius:
              BorderRadius.vertical(top: Radius.circular(AppRadius.sheet)),
        ),
      ),

      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.black,
        contentTextStyle:
            font(size: 14, weight: FontWeight.w500, color: Colors.white),
        behavior: SnackBarBehavior.floating,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.control),
        ),
      ),

      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 1,
        space: 1,
      ),

      popupMenuTheme: PopupMenuThemeData(
        color: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.control),
          side: const BorderSide(color: AppColors.border),
        ),
        textStyle: font(size: 14),
      ),

      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: AppColors.black,
          borderRadius: BorderRadius.circular(AppRadius.chip),
        ),
        textStyle: font(size: 12, color: Colors.white),
      ),

      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.primary,
        linearTrackColor: AppColors.track,
        circularTrackColor: AppColors.track,
        linearMinHeight: 6,
      ),

      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.all(Colors.white),
        trackColor: WidgetStateProperty.resolveWith((s) =>
            s.contains(WidgetState.selected)
                ? AppColors.primary
                : AppColors.fieldBorder),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),

      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        side: const BorderSide(color: AppColors.fieldBorder, width: 1.5),
      ),

      tabBarTheme: TabBarThemeData(
        labelColor: AppColors.primary,
        unselectedLabelColor: AppColors.textSecondary,
        indicatorColor: AppColors.primary,
        indicatorSize: TabBarIndicatorSize.label,
        dividerColor: AppColors.border,
        labelStyle: font(size: 14, weight: FontWeight.w600),
        unselectedLabelStyle: font(size: 14, weight: FontWeight.w500),
      ),

      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        height: 68,
        // The active tab is told by its navy icon and bold label, no pill.
        indicatorColor: Colors.transparent,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        labelTextStyle: WidgetStateProperty.resolveWith((s) => font(
              size: 12,
              weight: s.contains(WidgetState.selected)
                  ? FontWeight.w600
                  : FontWeight.w500,
              color: s.contains(WidgetState.selected)
                  ? AppColors.primary
                  : AppColors.textSecondary,
            )),
        iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(
              size: 24,
              color: s.contains(WidgetState.selected)
                  ? AppColors.primary
                  : AppColors.iconMuted,
            )),
      ),

      drawerTheme: const DrawerThemeData(
        backgroundColor: AppColors.sidebar,
        surfaceTintColor: Colors.transparent,
        scrimColor: AppColors.scrim,
        shape: RoundedRectangleBorder(),
      ),

      listTileTheme: const ListTileThemeData(
        iconColor: AppColors.icon,
        textColor: AppColors.textPrimary,
        contentPadding: EdgeInsets.zero,
      ),
    );
  }
}
