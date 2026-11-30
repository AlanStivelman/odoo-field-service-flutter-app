import 'package:flutter/material.dart';

import '../../features/orders/models/order_state.dart';
import '../constants/app_config.dart';

/// Material 3 theme generated from [AppConfig.seedColor]. Buttons and tap targets are large because technicians
/// often wear gloves.
class AppTheme {
  AppTheme._();

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(seedColor: AppConfig.seedColor, brightness: brightness);
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(14));
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      brightness: brightness,
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: scheme.surface,
        surfaceTintColor: scheme.surfaceTint,
        scrolledUnderElevation: 1,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.6)),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(minimumSize: const Size(64, 56), shape: shape, textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(minimumSize: const Size(64, 52), shape: shape, textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(minimumSize: const Size(48, 48), shape: shape),
      ),
      iconButtonTheme: IconButtonThemeData(style: IconButton.styleFrom(minimumSize: const Size(48, 48))),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: scheme.outlineVariant)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: scheme.primary, width: 2)),
      ),
      listTileTheme: const ListTileThemeData(minTileHeight: 56),
      chipTheme: ChipThemeData(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), side: BorderSide.none),
      snackBarTheme: SnackBarThemeData(behavior: SnackBarBehavior.floating, shape: shape),
      bottomSheetTheme: const BottomSheetThemeData(showDragHandle: true),
      dialogTheme: DialogThemeData(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
      tabBarTheme: const TabBarThemeData(tabAlignment: TabAlignment.start),
    );
  }
}

/// Colours of the order states, readable in light and dark mode.
class StateColors {
  StateColors._();

  static Color of(OrderState state) => switch (state) {
        OrderState.draft => const Color(0xFF64748B),
        OrderState.assigned => const Color(0xFF2563EB),
        OrderState.enRoute => const Color(0xFF7C3AED),
        OrderState.arrived => const Color(0xFFD97706),
        OrderState.inProgress => const Color(0xFF16A34A),
        OrderState.onHold => const Color(0xFFEA580C),
        OrderState.completed => const Color(0xFF0F766E),
        OrderState.cancelled => const Color(0xFFDC2626),
      };

  /// Parses `#rrggbb` (service type colour); returns [fallback] when invalid.
  static Color parse(String hex, {Color fallback = const Color(0xFF64748B)}) {
    final h = hex.replaceFirst('#', '').trim();
    if (h.length != 6 && h.length != 8) return fallback;
    final value = int.tryParse(h.length == 6 ? 'FF$h' : h, radix: 16);
    return value == null ? fallback : Color(value);
  }
}
