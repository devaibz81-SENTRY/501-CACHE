import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// ── 501 Cache palette ─────────────────────────────────────────────────────────
const kBg         = Color(0xFF080C12);   // near-black
const kSurface    = Color(0xFF0F1520);   // card background
const kSurface2   = Color(0xFF16202E);   // elevated surface
const kSurface3   = Color(0xFF1A2A3E);   // hover/pressed surface
const kTeal       = Color(0xFF00D4AA);   // Caribbean teal — primary accent
const kTealDim    = Color(0xFF00A888);   // teal pressed/dimmed
const kTealGlow   = Color(0x3300D4AA);   // teal glow
const kAmber      = Color(0xFFFFB020);   // Belize sun — secondary accent
const kAmberDim   = Color(0xFFCC8D1A);
const kAmberGlow  = Color(0x33FFB020);
const kError      = Color(0xFFFF5C5C);
const kErrorDim   = Color(0xFFCC4A4A);
const kSuccess    = Color(0xFF22C55E);
const kTextPrimary   = Color(0xFFE8EFF8);
const kTextSecondary = Color(0xFF9AA8B8);
const kTextTertiary  = Color(0xFF6B7D95);
const kTextMuted     = Color(0xFF4A5E78);
const kBorder     = Color(0xFF1E2D40);
const kBorderBright = Color(0xFF2A3D58);
const kFocusRing  = Color(0x4C00D4AA);

/// Shadows
const kShadowSm = BoxShadow(
  color: Color(0x42000000), blurRadius: 4, offset: Offset(0, 1), spreadRadius: 0,
);
const kShadowMd = BoxShadow(
  color: Color(0x5C000000), blurRadius: 12, offset: Offset(0, 4), spreadRadius: 0,
);
const kShadowLg = BoxShadow(
  color: Color(0x73000000), blurRadius: 24, offset: Offset(0, 8), spreadRadius: -4,
);
const kShadowTeal = BoxShadow(
  color: kTealGlow, blurRadius: 20, offset: Offset(0, 0), spreadRadius: 2,
);
const kShadowAmber = BoxShadow(
  color: kAmberGlow, blurRadius: 20, offset: Offset(0, 0), spreadRadius: 2,
);

/// Radius tokens
const kRadiusSm = 8.0;
const kRadiusMd = 12.0;
const kRadiusLg = 16.0;
const kRadiusXl = 24.0;
const kRadiusFull = 9999.0;

/// Spacing tokens
const kSpaceXs = 4.0;
const kSpaceSm = 8.0;
const kSpaceMd = 16.0;
const kSpaceLg = 24.0;
const kSpaceXl = 32.0;

/// Animation durations
const kDurFast = Duration(milliseconds: 150);
const kDurNormal = Duration(milliseconds: 250);
const kDurSlow = Duration(milliseconds: 400);
const kDurPage = Duration(milliseconds: 500);

/// Spring curves
const kSpringStandard = Cubic(0.34, 1.56, 0.64, 1.0);
const kSpringGentle = Cubic(0.25, 1.0, 0.5, 1.0);
const kEaseOutExpo = Cubic(0.19, 1.0, 0.22, 1.0);
const kEaseInOut = Cubic(0.87, 0.0, 0.13, 1.0);

/// Z-index layers
const kZDrawer = 1000.0;
const kZModal = 1100.0;
const kZToast = 1200.0;
const kZTooltip = 1300.0;

/// Breakpoints
const kBreakpointSm = 640.0;
const kBreakpointMd = 768.0;
const kBreakpointLg = 1024.0;
const kBreakpointXl = 1280.0;

/// Glass morphism helper
Decoration glassDecoration({
  double opacity = 0.75,
  double borderOpacity = 0.3,
  BorderRadius? borderRadius,
}) => BoxDecoration(
  color: kSurface.withOpacity(opacity),
  border: Border.all(color: kBorder.withOpacity(borderOpacity)),
  borderRadius: borderRadius ?? BorderRadius.circular(kRadiusLg),
);

/// Button style helpers
ButtonStyle elevatedStyle({
  Color? bg,
  Color? fg,
  double radius = kRadiusMd,
  EdgeInsetsGeometry? padding,
}) => ElevatedButton.styleFrom(
  backgroundColor: bg ?? kTeal,
  foregroundColor: fg ?? kBg,
  elevation: 0,
  shadowColor: Colors.transparent,
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius)),
  padding: padding ?? const EdgeInsets.symmetric(horizontal: kSpaceLg, vertical: kSpaceMd),
  textStyle: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w700, fontSize: 14),
);

ButtonStyle elevatedTonalStyle({
  Color? bg,
  Color? fg,
  double radius = kRadiusMd,
}) => ElevatedButton.styleFrom(
  backgroundColor: bg ?? kSurface2,
  foregroundColor: fg ?? kTextPrimary,
  elevation: 0,
  shadowColor: Colors.transparent,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(radius),
    side: BorderSide(color: kBorderBright),
  ),
  padding: const EdgeInsets.symmetric(horizontal: kSpaceLg, vertical: kSpaceMd),
  textStyle: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w600, fontSize: 14),
);

ButtonStyle outlinedStyle({
  Color? fg,
  Color? border,
  double radius = kRadiusMd,
}) => OutlinedButton.styleFrom(
  foregroundColor: fg ?? kTextSecondary,
  side: BorderSide(color: border ?? kBorderBright, width: 1.5),
  elevation: 0,
  shadowColor: Colors.transparent,
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius)),
  padding: const EdgeInsets.symmetric(horizontal: kSpaceLg, vertical: kSpaceMd),
  textStyle: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w600, fontSize: 13),
);

ButtonStyle ghostStyle({
  Color? fg,
  double radius = kRadiusMd,
}) => OutlinedButton.styleFrom(
  foregroundColor: fg ?? kTextSecondary,
  side: BorderSide.none,
  elevation: 0,
  shadowColor: Colors.transparent,
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius)),
  padding: const EdgeInsets.symmetric(horizontal: kSpaceMd, vertical: kSpaceSm),
  textStyle: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w600, fontSize: 13),
);

/// Input decoration theme
InputDecorationTheme inputTheme() => InputDecorationTheme(
  filled: true,
  fillColor: kSurface2,
  isDense: true,
  contentPadding: const EdgeInsets.symmetric(horizontal: kSpaceLg, vertical: kSpaceMd),
  hintStyle: GoogleFonts.spaceGrotesk(color: kTextTertiary, fontSize: 14),
  labelStyle: GoogleFonts.spaceGrotesk(color: kTextSecondary, fontSize: 13),
  floatingLabelStyle: GoogleFonts.spaceGrotesk(color: kTeal, fontSize: 12, fontWeight: FontWeight.w600),
  border: OutlineInputBorder(
    borderRadius: BorderRadius.circular(kRadiusMd),
    borderSide: const BorderSide(color: kBorder),
  ),
  enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(kRadiusMd),
    borderSide: const BorderSide(color: kBorder),
  ),
  focusedBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(kRadiusMd),
    borderSide: const BorderSide(color: kTeal, width: 2),
  ),
  errorBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(kRadiusMd),
    borderSide: const BorderSide(color: kError, width: 1.5),
  ),
  focusedErrorBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(kRadiusMd),
    borderSide: const BorderSide(color: kError, width: 2),
  ),
  disabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(kRadiusMd),
    borderSide: BorderSide(color: kBorder.withOpacity(0.5)),
  ),
);

/// Card theme
CardThemeData cardTheme() => CardThemeData(
  color: kSurface,
  elevation: 0,
  shadowColor: Colors.transparent,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(kRadiusLg),
    side: const BorderSide(color: kBorder),
  ),
  margin: EdgeInsets.zero,
  surfaceTintColor: Colors.transparent,
);

/// Chip theme
ChipThemeData chipTheme() => ChipThemeData(
  backgroundColor: kSurface2,
  disabledColor: kSurface2.withOpacity(0.5),
  selectedColor: kTeal.withOpacity(0.15),
  secondarySelectedColor: kAmber.withOpacity(0.15),
  padding: const EdgeInsets.symmetric(horizontal: kSpaceMd, vertical: kSpaceSm),
  labelStyle: GoogleFonts.spaceGrotesk(fontSize: 12, color: kTextPrimary, fontWeight: FontWeight.w500),
  secondaryLabelStyle: GoogleFonts.spaceGrotesk(fontSize: 12, color: kTextSecondary),
  brightness: Brightness.dark,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(kRadiusFull),
    side: const BorderSide(color: kBorder),
  ),
  side: const BorderSide(color: kBorder),
);

/// Divider theme
DividerThemeData dividerTheme() => DividerThemeData(
  color: kBorder,
  thickness: 1,
  space: 1,
  indent: 0,
  endIndent: 0,
);

/// Bottom sheet theme
BottomSheetThemeData bottomSheetTheme() => BottomSheetThemeData(
  backgroundColor: kSurface,
  elevation: 0,
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(kRadiusXl)),
  ),
  modalBackgroundColor: kSurface,
  dragHandleColor: kBorder,
  dragHandleSize: const Size(36, 4),
  showDragHandle: true,
);

/// Dialog theme
DialogThemeData dialogTheme() => DialogThemeData(
  backgroundColor: kSurface,
  elevation: 0,
  shadowColor: Colors.transparent,
  surfaceTintColor: Colors.transparent,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(kRadiusLg),
    side: const BorderSide(color: kBorder),
  ),
  titleTextStyle: GoogleFonts.syne(fontSize: 20, fontWeight: FontWeight.w700, color: kTextPrimary),
  contentTextStyle: GoogleFonts.spaceGrotesk(fontSize: 14, color: kTextSecondary),
);

/// SnackBar theme
SnackBarThemeData snackBarTheme() => SnackBarThemeData(
  backgroundColor: kSurface2,
  contentTextStyle: GoogleFonts.spaceGrotesk(fontSize: 14, color: kTextPrimary),
  actionTextColor: kTeal,
  behavior: SnackBarBehavior.floating,
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadiusMd)),
  elevation: 0,
  showCloseIcon: true,
  closeIconColor: kTextTertiary,
);

ThemeData get appTheme => ThemeData(
  useMaterial3: true,
  brightness: Brightness.dark,
  scaffoldBackgroundColor: kBg,
  colorScheme: const ColorScheme.dark(
    primary: kTeal,
    secondary: kAmber,
    surface: kSurface,
    error: kError,
    onPrimary: kBg,
    onSecondary: kBg,
    onSurface: kTextPrimary,
    onError: kBg,
    outline: kBorder,
    outlineVariant: kBorderBright,
  ),
  textTheme: GoogleFonts.spaceGroteskTextTheme(ThemeData.dark().textTheme).copyWith(
    displayLarge: GoogleFonts.syne(fontSize: 40, fontWeight: FontWeight.w800, color: kTextPrimary, letterSpacing: -1.5),
    displayMedium: GoogleFonts.syne(fontSize: 32, fontWeight: FontWeight.w700, color: kTextPrimary, letterSpacing: -1),
    displaySmall: GoogleFonts.syne(fontSize: 28, fontWeight: FontWeight.w700, color: kTextPrimary, letterSpacing: -0.5),
    headlineLarge: GoogleFonts.syne(fontSize: 24, fontWeight: FontWeight.w700, color: kTextPrimary),
    headlineMedium: GoogleFonts.syne(fontSize: 20, fontWeight: FontWeight.w600, color: kTextPrimary),
    headlineSmall: GoogleFonts.syne(fontSize: 18, fontWeight: FontWeight.w600, color: kTextPrimary),
    titleLarge: GoogleFonts.spaceGrotesk(fontSize: 16, fontWeight: FontWeight.w600, color: kTextPrimary, letterSpacing: 0.1),
    titleMedium: GoogleFonts.spaceGrotesk(fontSize: 14, fontWeight: FontWeight.w600, color: kTextPrimary, letterSpacing: 0.1),
    titleSmall: GoogleFonts.spaceGrotesk(fontSize: 12, fontWeight: FontWeight.w600, color: kTextPrimary, letterSpacing: 0.2),
    bodyLarge: GoogleFonts.spaceGrotesk(fontSize: 16, color: kTextPrimary, height: 1.5),
    bodyMedium: GoogleFonts.spaceGrotesk(fontSize: 14, color: kTextSecondary, height: 1.5),
    bodySmall: GoogleFonts.spaceGrotesk(fontSize: 12, color: kTextTertiary, height: 1.4),
    labelLarge: GoogleFonts.spaceGrotesk(fontSize: 14, fontWeight: FontWeight.w600, letterSpacing: 0.5),
    labelMedium: GoogleFonts.spaceGrotesk(fontSize: 12, fontWeight: FontWeight.w500, letterSpacing: 0.5),
    labelSmall: GoogleFonts.spaceGrotesk(fontSize: 11, fontWeight: FontWeight.w500, letterSpacing: 0.5),
  ),
  inputDecorationTheme: inputTheme(),
  elevatedButtonTheme: ElevatedButtonThemeData(style: elevatedStyle()),
  outlinedButtonTheme: OutlinedButtonThemeData(style: outlinedStyle()),
  textButtonTheme: TextButtonThemeData(style: ghostStyle()),
  floatingActionButtonTheme: FloatingActionButtonThemeData(
    backgroundColor: kTeal,
    foregroundColor: kBg,
    elevation: 0,
    focusElevation: 0,
    hoverElevation: 0,
    highlightElevation: 0,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadiusLg)),
    extendedPadding: const EdgeInsets.symmetric(horizontal: kSpaceLg, vertical: kSpaceMd),
    extendedTextStyle: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w700, fontSize: 14),
    extendedIconLabelSpacing: kSpaceSm,
  ),
  filledButtonTheme: FilledButtonThemeData(style: elevatedStyle()),
  cardTheme: cardTheme(),
  chipTheme: chipTheme(),
  dividerTheme: dividerTheme(),
  bottomSheetTheme: bottomSheetTheme(),
  dialogTheme: dialogTheme(),
  snackBarTheme: snackBarTheme(),
  appBarTheme: AppBarTheme(
    backgroundColor: Colors.transparent,
    elevation: 0,
    scrolledUnderElevation: 0,
    surfaceTintColor: Colors.transparent,
    centerTitle: false,
    titleTextStyle: GoogleFonts.syne(fontSize: 20, fontWeight: FontWeight.w700, color: kTextPrimary),
    iconTheme: const IconThemeData(color: kTextPrimary, size: 24),
    actionsIconTheme: const IconThemeData(color: kTextSecondary, size: 22),
  ),
  tabBarTheme: TabBarThemeData(
    labelColor: kTextPrimary,
    unselectedLabelColor: kTextTertiary,
    indicatorColor: kTeal,
    indicatorSize: TabBarIndicatorSize.label,
    labelStyle: GoogleFonts.spaceGrotesk(fontSize: 13, fontWeight: FontWeight.w600),
    unselectedLabelStyle: GoogleFonts.spaceGrotesk(fontSize: 13, fontWeight: FontWeight.w500),
    dividerColor: Colors.transparent,
    overlayColor: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.hovered)) return kSurface3;
      if (states.contains(WidgetState.pressed)) return kSurface3;
      return Colors.transparent;
    }),
  ),
  navigationBarTheme: NavigationBarThemeData(
    backgroundColor: kSurface.withOpacity(0.95),
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    height: 72,
    indicatorColor: kTeal.withOpacity(0.12),
    indicatorShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadiusMd)),
    labelTextStyle: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.selected)) {
        return GoogleFonts.spaceGrotesk(fontSize: 12, fontWeight: FontWeight.w600, color: kTeal);
      }
      return GoogleFonts.spaceGrotesk(fontSize: 12, fontWeight: FontWeight.w500, color: kTextTertiary);
    }),
    iconTheme: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.selected)) {
        return const IconThemeData(color: kTeal, size: 24);
      }
      return const IconThemeData(color: kTextTertiary, size: 24);
    }),
  ),
  listTileTheme: ListTileThemeData(
    contentPadding: const EdgeInsets.symmetric(horizontal: kSpaceLg, vertical: kSpaceSm),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadiusMd)),
    tileColor: Colors.transparent,
    selectedTileColor: kTeal.withOpacity(0.08),
    iconColor: kTextSecondary,
    textColor: kTextPrimary,
    titleTextStyle: GoogleFonts.spaceGrotesk(fontSize: 15, fontWeight: FontWeight.w600, color: kTextPrimary),
    subtitleTextStyle: GoogleFonts.spaceGrotesk(fontSize: 12, color: kTextTertiary),
    leadingAndTrailingTextStyle: GoogleFonts.spaceGrotesk(fontSize: 12, color: kTextSecondary),
    minLeadingWidth: 40,
    horizontalTitleGap: kSpaceMd,
    dense: true,
  ),
  tooltipTheme: TooltipThemeData(
    decoration: BoxDecoration(
      color: kSurface2,
      borderRadius: BorderRadius.circular(kRadiusSm),
      border: Border.all(color: kBorder),
      boxShadow: [kShadowMd],
    ),
    textStyle: GoogleFonts.spaceGrotesk(fontSize: 12, color: kTextPrimary),
    padding: const EdgeInsets.symmetric(horizontal: kSpaceMd, vertical: kSpaceSm),
    preferBelow: true,
    verticalOffset: kSpaceSm,
    waitDuration: const Duration(milliseconds: 500),
  ),
  progressIndicatorTheme: const ProgressIndicatorThemeData(
    color: kTeal,
    linearTrackColor: kBorder,
    circularTrackColor: kBorder,
  ),
  switchTheme: SwitchThemeData(
    thumbColor: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.selected)) return kTeal;
      return kTextTertiary;
    }),
    trackColor: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.selected)) return kTeal.withOpacity(0.4);
      return kBorderBright;
    }),
    trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
    overlayColor: WidgetStateProperty.all(kTealGlow),
    splashRadius: 24,
  ),
  checkboxTheme: CheckboxThemeData(
    fillColor: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.selected)) return kTeal;
      return Colors.transparent;
    }),
    checkColor: WidgetStateProperty.all(kBg),
    side: const BorderSide(color: kBorderBright, width: 2),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
    overlayColor: WidgetStateProperty.all(kTealGlow),
    splashRadius: 24,
    visualDensity: VisualDensity.compact,
  ),
  radioTheme: RadioThemeData(
    fillColor: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.selected)) return kTeal;
      return kTextTertiary;
    }),
    overlayColor: WidgetStateProperty.all(kTealGlow),
    splashRadius: 24,
    visualDensity: VisualDensity.compact,
  ),
  sliderTheme: SliderThemeData(
    activeTrackColor: kTeal,
    inactiveTrackColor: kBorder,
    thumbColor: kTeal,
    overlayColor: kTealGlow,
    valueIndicatorColor: kTeal,
    valueIndicatorTextStyle: GoogleFonts.spaceGrotesk(fontSize: 12, color: kBg, fontWeight: FontWeight.w600),
    trackHeight: 4,
    thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
    overlayShape: const RoundSliderOverlayShape(overlayRadius: 20),
    trackShape: const RoundedRectSliderTrackShape(),
  ),
  iconTheme: const IconThemeData(color: kTextSecondary, size: 24),
  primaryIconTheme: const IconThemeData(color: kTeal, size: 24),
  applyElevationOverlayColor: true,
);

extension WidgetStateColor on Color {
  Color resolve(Set<WidgetState> states) {
    if (states.contains(WidgetState.pressed)) return withOpacity(0.8);
    if (states.contains(WidgetState.hovered)) return withOpacity(0.9);
    if (states.contains(WidgetState.focused)) return withOpacity(0.95);
    if (states.contains(WidgetState.disabled)) return withOpacity(0.4);
    return this;
  }
}