import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'ui/colors_app.dart';
import 'app_paleta.dart';
import 'ui/text_styles.dart';

class Theme {
  Theme._();

  static final colors = ColorsApp.instance;
  static final textStyles = TextStyles.instance;

  static final _lightScheme = ColorScheme.fromSeed(
    seedColor: const Color(0xFF233D32),
    primary: const Color(0xFF233D32),
    onPrimary: Colors.white,
    primaryContainer: const Color(0xFFE7EDE4),
    onPrimaryContainer: const Color(0xFF233D32),
    secondary: const Color(0xFF7A9D8E),
    surface: const Color(0xFFF7F8F4),
    surfaceContainerLow: const Color(0xFFEFF2EC),
    onSurface: const Color(0xFF233D32),
    surfaceTint: Colors.transparent,
  );

  static final _fieldBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(16),
    borderSide: BorderSide.none,
  );

  static final _darkScheme = ColorScheme.fromSeed(
    brightness: Brightness.dark,
    seedColor: const Color(0xFF92B5A0),
    primary: const Color(0xFFA6CFB7),
    onPrimary: const Color(0xFF123426),
    primaryContainer: const Color(0xFF2B4B3C),
    onPrimaryContainer: const Color(0xFFD0EADA),
    secondary: const Color(0xFFB1CBBB),
    surface: const Color(0xFF111713),
    surfaceContainerLow: const Color(0xFF19211B),
    surfaceContainer: const Color(0xFF1E2821),
    surfaceContainerHigh: const Color(0xFF28332B),
    surfaceContainerHighest: const Color(0xFF323E35),
    onSurface: const Color(0xFFE3EBE3),
    onSurfaceVariant: const Color(0xFFBAC8BB),
    outline: const Color(0xFF869789),
    outlineVariant: const Color(0xFF3E4D41),
    surfaceTint: Colors.transparent,
  );
  static final light = _build(_lightScheme);
  static final dark = _build(_darkScheme);

  static final Map<AppPaleta, ThemeData> _claros = {};
  static final Map<AppPaleta, ThemeData> _escuros = {};
  static ThemeData claro(AppPaleta paleta) => paleta == AppPaleta.verde
      ? light
      : _claros.putIfAbsent(
          paleta,
          () => _build(
            ColorScheme.fromSeed(
              seedColor: paleta.cor,
              surfaceTint: Colors.transparent,
            ),
          ),
        );
  static ThemeData escuro(AppPaleta paleta) => paleta == AppPaleta.verde
      ? dark
      : _escuros.putIfAbsent(
          paleta,
          () => _build(
            ColorScheme.fromSeed(
              seedColor: paleta.cor,
              brightness: Brightness.dark,
              surfaceTint: Colors.transparent,
            ),
          ),
        );

  static ThemeData _build(ColorScheme scheme) {
    final inputs = InputDecorationTheme(
      filled: true,
      fillColor: scheme.brightness == Brightness.dark
          ? scheme.surfaceContainerHigh
          : Colors.white,
      contentPadding: const EdgeInsets.all(18),
      border: _fieldBorder,
      enabledBorder: _fieldBorder,
      focusedBorder: _fieldBorder.copyWith(
        borderSide: BorderSide(color: scheme.primary, width: 1.5),
      ),
      errorBorder: _fieldBorder.copyWith(
        borderSide: BorderSide(color: scheme.error),
      ),
      focusedErrorBorder: _fieldBorder.copyWith(
        borderSide: BorderSide(color: scheme.error, width: 1.5),
      ),
      labelStyle: TextStyle(color: scheme.onSurfaceVariant),
      errorMaxLines: 3,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: scheme.brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      fontFamily: 'Cabin',
      appBarTheme: AppBarTheme(
        systemOverlayStyle:
            (scheme.brightness == Brightness.dark
                    ? SystemUiOverlayStyle.light
                    : SystemUiOverlayStyle.dark)
                .copyWith(
                  statusBarColor: Colors.transparent,
                  systemNavigationBarColor: scheme.surface,
                  systemNavigationBarIconBrightness:
                      scheme.brightness == Brightness.dark
                      ? Brightness.light
                      : Brightness.dark,
                ),
        centerTitle: false,
        titleSpacing: 24,
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: TextStyle(
          fontFamily: 'Cabin',
          color: scheme.onSurface,
          fontSize: 17,
          fontWeight: FontWeight.w600,
        ),
      ),
      textTheme: TextTheme(
        headlineLarge: TextStyle(
          fontSize: 36,
          height: 1.08,
          letterSpacing: -1.2,
          fontWeight: FontWeight.w700,
          color: scheme.onSurface,
        ),
        titleLarge: TextStyle(
          fontSize: 24,
          letterSpacing: -.5,
          fontWeight: FontWeight.w700,
          color: scheme.onSurface,
        ),
        titleMedium: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        bodyLarge: const TextStyle(fontSize: 16, height: 1.45),
        bodyMedium: const TextStyle(fontSize: 15, height: 1.4),
        bodySmall: const TextStyle(fontSize: 13, height: 1.35),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
        constraints: const BoxConstraints(maxWidth: 480),
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        actionsPadding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
        titleTextStyle: TextStyle(
          fontFamily: 'Cabin',
          fontSize: 24,
          fontWeight: FontWeight.w700,
          letterSpacing: -.5,
          color: scheme.onSurface,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        showDragHandle: true,
        backgroundColor: scheme.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
      ),
      cardTheme: CardThemeData(
        color: scheme.surfaceContainerLow,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      ),
      listTileTheme: ListTileThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        tileColor: scheme.surfaceContainerLow,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
          shape: const StadiumBorder(),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
          shape: const StadiumBorder(),
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.primary,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
          shape: const StadiumBorder(),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(shape: const StadiumBorder()),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        elevation: 2,
        shape: const StadiumBorder(),
        extendedPadding: const EdgeInsets.symmetric(horizontal: 24),
      ),
      inputDecorationTheme: inputs,
      dropdownMenuTheme: DropdownMenuThemeData(inputDecorationTheme: inputs),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        strokeCap: StrokeCap.round,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: scheme.surfaceContainerHigh,
        actionTextColor: scheme.primary,
        contentTextStyle: TextStyle(
          fontFamily: 'Cabin',
          color: scheme.onSurface,
        ),
        behavior: SnackBarBehavior.floating,
      ),
      popupMenuTheme: PopupMenuThemeData(color: scheme.surfaceContainerHigh),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: .8,
      ),
      extensions: const [PhotoCardTheme()],
    );
  }

  static ThemeData entrada(
    ThemeData base, {
    AppPaleta paleta = AppPaleta.verde,
  }) {
    final escuro = base.brightness == Brightness.dark;
    final marca = paleta == AppPaleta.verde || paleta == AppPaleta.rosa;
    final cores = !marca
        ? base.colorScheme
        : ColorScheme.fromSeed(
            seedColor: const Color(0xFFA65F55),
            brightness: base.brightness,
          ).copyWith(
            primary: escuro ? const Color(0xFFEAB5A6) : const Color(0xFFA65F55),
            onPrimary: escuro ? const Color(0xFF442820) : Colors.white,
            surface: escuro ? const Color(0xFF211B18) : const Color(0xFFFFFCFA),
            onSurface: escuro
                ? const Color(0xFFF3E7DF)
                : const Color(0xFF573D35),
            onSurfaceVariant: escuro
                ? const Color(0xFFD0B9AD)
                : const Color(0xFF8A7167),
            primaryContainer: escuro
                ? const Color(0xFF52372F)
                : const Color(0xFFF3DED5),
            outline: escuro ? const Color(0xFF8D6D5E) : const Color(0xFFDCC7BD),
            outlineVariant: escuro
                ? const Color(0xFF493830)
                : const Color(0xFFEBDCD3),
            surfaceContainerLow: escuro
                ? const Color(0xFF2B221E)
                : const Color(0xFFF5E9E2),
            surfaceContainerHigh: escuro
                ? const Color(0xFF382A24)
                : Colors.white,
          );
    final borda = OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: cores.outlineVariant),
    );
    return base.copyWith(
      colorScheme: cores,
      scaffoldBackgroundColor: !marca
          ? base.scaffoldBackgroundColor
          : escuro
          ? const Color(0xFF171310)
          : const Color(0xFFFAF4EF),
      textTheme: base.textTheme.apply(
        bodyColor: cores.onSurface,
        displayColor: cores.onSurface,
      ),
      appBarTheme: base.appBarTheme.copyWith(
        backgroundColor: !marca
            ? base.scaffoldBackgroundColor
            : escuro
            ? const Color(0xFF171310)
            : const Color(0xFFFAF4EF),
        foregroundColor: cores.onSurface,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: !marca
            ? cores.surfaceContainerLow
            : escuro
            ? const Color(0xFF2A211D)
            : const Color(0xFFFFFAF7),
        border: borda,
        enabledBorder: borda,
        disabledBorder: borda,
        focusedBorder: borda.copyWith(
          borderSide: BorderSide(color: cores.primary, width: 1.5),
        ),
        errorBorder: borda.copyWith(borderSide: BorderSide(color: cores.error)),
        focusedErrorBorder: borda.copyWith(
          borderSide: BorderSide(color: cores.error, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 18,
        ),
        labelStyle: TextStyle(color: cores.onSurfaceVariant),
        prefixIconColor: cores.onSurfaceVariant,
        helperStyle: TextStyle(color: cores.onSurfaceVariant),
        errorMaxLines: 3,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: cores.primary,
          foregroundColor: cores.onPrimary,
          minimumSize: const Size.fromHeight(54),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Cabin',
            fontWeight: FontWeight.w700,
            fontSize: 16,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: cores.primary),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: cores.primary,
        selectionColor: cores.primaryContainer,
        selectionHandleColor: cores.primary,
      ),
    );
  }
}

/// Presentation for text and actions displayed over photographs.
@immutable
class PhotoCardTheme extends ThemeExtension<PhotoCardTheme> {
  final Color foreground;
  final Color secondaryForeground;
  final Color actionBackground;
  final LinearGradient gradient;
  const PhotoCardTheme({
    this.foreground = Colors.white,
    this.secondaryForeground = const Color(0xE6FFFFFF),
    this.actionBackground = const Color(0xA633423C),
    this.gradient = const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      stops: [0, .35, 1],
      colors: [Color(0x15000000), Color(0x10000000), Color(0xEB10251E)],
    ),
  });
  TextStyle get title => TextStyle(
    color: foreground,
    fontSize: 23,
    height: 1.1,
    fontWeight: FontWeight.w700,
    letterSpacing: -.5,
  );
  TextStyle get description =>
      TextStyle(color: secondaryForeground, fontSize: 13, height: 1.35);
  TextStyle get action =>
      TextStyle(color: foreground, fontSize: 12, fontWeight: FontWeight.w600);

  @override
  PhotoCardTheme copyWith({
    Color? foreground,
    Color? secondaryForeground,
    Color? actionBackground,
    LinearGradient? gradient,
  }) => PhotoCardTheme(
    foreground: foreground ?? this.foreground,
    secondaryForeground: secondaryForeground ?? this.secondaryForeground,
    actionBackground: actionBackground ?? this.actionBackground,
    gradient: gradient ?? this.gradient,
  );

  @override
  PhotoCardTheme lerp(covariant PhotoCardTheme? other, double t) {
    if (other == null) return this;
    return PhotoCardTheme(
      foreground: Color.lerp(foreground, other.foreground, t)!,
      secondaryForeground: Color.lerp(
        secondaryForeground,
        other.secondaryForeground,
        t,
      )!,
      actionBackground: Color.lerp(
        actionBackground,
        other.actionBackground,
        t,
      )!,
      gradient: LinearGradient.lerp(gradient, other.gradient, t)!,
    );
  }
}
