import 'package:flutter/material.dart';

/// "Precision Enterprise" palette (approved Stitch design, Forever One
/// Mobile): neutral slate canvas, white cards, one deep navy for action and
/// the drawer, status colours only for status. No gradients.
///
/// Older token names (accent, black, sales, stock…) are kept so every screen
/// picks up the new look without edits; they resolve to the values below.
class AppColors {
  AppColors._();

  // ── Canvas & surfaces ──
  static const canvas = Color(0xFFF8FAFC);
  static const surface = Color(0xFFFFFFFF);

  /// Table header rows, subtle zebra, hover.
  static const surfaceAlt = Color(0xFFF8FAFC);

  /// Neutral fills: input fills, selected segment, neutral chip, skeleton.
  static const fill = Color(0xFFF1F5F9);

  /// Card and divider border.
  static const border = Color(0xFFE2E8F0);

  /// Input border and the hairline above sticky bars.
  static const fieldBorder = Color(0xFFCBD5E1);

  /// Empty progress tracks, empty chart days.
  static const track = Color(0xFFE2E8F0);

  // ── Text ──
  static const textPrimary = Color(0xFF0F172A);

  /// Secondary text and captions (at least 4.5:1 on white and on the page).
  static const textSecondary = Color(0xFF64748B);

  /// Field labels.
  static const textLabel = Color(0xFF334155);

  /// Placeholders and disabled text only, never information.
  static const textMuted = Color(0xFF94A3B8);

  /// Secondary text on dark surfaces such as chart tooltips.
  static const textOnInkMuted = Color(0xFFCBD5E1);

  // ── Icons ──
  static const icon = Color(0xFF334155);
  static const iconMuted = Color(0xFF64748B);

  // ── Primary: deep navy ──
  static const primary = Color(0xFF0F294A);

  /// Pressed / hover state of primary, and the drawer.
  static const primaryHover = Color(0xFF0B192C);

  /// Light navy tint: selected chip, avatar, icon tiles.
  static const primarySoft = Color(0xFFEFF4FF);
  static const primaryBorder = Color(0xFFB0C8F1);

  /// Text on a primarySoft fill (selected chip, active tab label).
  static const primaryText = Color(0xFF0F294A);

  /// Background of the selected table row (its panel is open).
  static const rowSelected = Color(0xFFEFF4FF);

  /// Light navy for secondary chart bars.
  static const primaryLight = Color(0xFFB0C8F1);

  // ── Drawer: midnight navy ──
  static const sidebar = Color(0xFF0B192C);
  static const sidebarHover = Color(0xFF13253F);
  static const sidebarActive = Color(0xFF16304F);
  static const sidebarText = Color(0xFFCBD5E1);
  static const sidebarTextMuted = Color(0xFF94A3B8);
  static const sidebarRule = Color(0xFF1E2F47);

  /// Outline of the current drawer item and the user's initials tile.
  static const sidebarActiveBorder = Color(0xFF2A4A75);

  /// Logout on the navy drawer: light red text on a faint red fill.
  static const dangerOnInk = Color(0xFFF87171);
  static const dangerOnInkSoft = Color(0x1ADC2626);
  static const dangerOnInkBorder = Color(0x66DC2626);

  /// Dimmed veil behind the drawer and sheets.
  static const scrim = Color(0x990B192C);

  // Former accent names now point at the primary navy.
  static const accent = primary;
  static const accentSoft = primarySoft;
  static const accentText = primary;
  static const accentStrong = primary;

  /// Dark ink: tooltips, snackbars, neutral strong text.
  static const black = Color(0xFF0F172A);
  static const primaryDark = primaryHover;

  // ── Status ──
  // The base colours are for icons, dots and bars (3:1 non-text). Text on a
  // status pill uses the *Text shade, which reaches 4.5:1.
  // Green: Paid, In stock, Active, Settled.
  static const success = Color(0xFF059669);
  static const successText = Color(0xFF065F46);
  static const successSoft = Color(0xFFECFDF5);
  static const successBorder = Color(0xFFA7F3D0);
  // Amber: Unpaid, To pay, Low stock.
  static const warning = Color(0xFFD97706);
  static const warningText = Color(0xFF92400E);
  static const warningSoft = Color(0xFFFFFBEB);
  static const warningBorder = Color(0xFFFDE68A);
  // Red: Overdue, Out of stock, Late delivery.
  static const danger = Color(0xFFDC2626);
  static const dangerText = Color(0xFF991B1B);
  static const dangerSoft = Color(0xFFFEF2F2);
  static const dangerBorder = Color(0xFFFECACA);
  // Blue: Partially paid, Pending delivery.
  static const info = Color(0xFF1D4ED8);
  static const infoText = Color(0xFF1E40AF);
  static const infoSoft = Color(0xFFEFF6FF);
  static const infoBorder = Color(0xFFBFDBFE);
  // Grey: neutral information (Delivered, Received).
  static const neutralText = Color(0xFF475569);

  /// Background for neutral badges (counts, information without status).
  static const neutralSoft = Color(0xFFF1F5F9);
  static const neutralBorder = Color(0xFFE2E8F0);

  /// The colours a stock category can be given, stored as hex on the
  /// category. Distinct in lightness as well as hue.
  static const categorySwatches = [
    '#0F294A', // navy
    '#0E9384', // teal
    '#D97706', // amber
    '#DD2590', // pink
    '#16A34A', // green
    '#DC2626', // red
    '#7C3AED', // violet (was ink, too close to navy)
    '#667085', // grey
  ];

  // ── Compatibility aliases (neutral on purpose: colour is never a category) ──
  static const sales = textPrimary;
  static const salesSoft = fill;
  static const purchases = icon;
  static const purchasesSoft = fill;
  static const stock = icon;
  static const stockSoft = fill;
  static const finance = icon;
  static const financeSoft = fill;
  static const ai = primary;
  static const surfaceTint = fill;

  /// Kept for API compatibility — always flat, never a gradient.
  static const brandGradient = LinearGradient(colors: [primary, primary]);

  /// The soft background that pairs with a status colour; neutral otherwise.
  static Color soft(Color color) {
    if (color == primary) return primarySoft;
    if (color == info || color == infoText) return infoSoft;
    if (color == success || color == successText) return successSoft;
    if (color == warning || color == warningText) return warningSoft;
    if (color == danger || color == dangerText) return dangerSoft;
    return fill;
  }

  /// The readable text shade for a status colour (chips, amounts).
  static Color textOn(Color color) {
    if (color == success) return successText;
    if (color == warning) return warningText;
    if (color == danger) return dangerText;
    if (color == info) return infoText;
    return color;
  }

  /// Kept for compatibility — returns a flat fill, not a gradient.
  static LinearGradient tintGradient(Color color) {
    final c = soft(color);
    return LinearGradient(colors: [c, c]);
  }

  /// Level 1, cards: separated by their 1px border; this shadow is barely
  /// there.
  static List<BoxShadow> get cardShadow => const [
        BoxShadow(
          color: Color(0x0A0F172A),
          blurRadius: 3,
          offset: Offset(0, 1),
        ),
      ];

  /// Level 3, sticky bars (bottom bar, fixed action button): a hairline on
  /// top and a low ambient shadow upwards.
  static List<BoxShadow> get barShadow => const [
        BoxShadow(
          color: Color(0x0D0F172A),
          blurRadius: 8,
          offset: Offset(0, -2),
        ),
      ];

  /// Floating add button.
  static List<BoxShadow> get floatingShadow => const [
        BoxShadow(
          color: Color(0x290F172A),
          blurRadius: 12,
          offset: Offset(0, 4),
        ),
      ];

  /// Kept for compatibility — same light shadow regardless of colour.
  static List<BoxShadow> softShadow(Color color) => cardShadow;
}
