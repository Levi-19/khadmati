import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// Color Palette
class AppColors {
  // Light Theme Colors
  static const Color primaryLight = Color(0xFF0D5C63); // Admin gradient start
  static const Color secondaryLight = Color(0xFFD9E8EB); // Light admin tint
  static const Color accentLight = Color(0xFF1E6F78); // Admin gradient middle
  static const Color backgroundLight = Color(0xFFF5F5F5); // Light Gray
  static const Color surfaceLight = Color(0xFFFFFFFF); // White
  static const Color errorLight = Color(0xFFD32F2F); // Red
  static const Color onPrimaryLight = Color(0xFFFFFFFF); // White on primary
  static const Color onSecondaryLight = Color(0xFF000000); // Black on secondary
  static const Color onBackgroundLight = Color(
    0xFF000000,
  ); // Black on background
  static const Color onSurfaceLight = Color(0xFF000000); // Black on surface
  static const Color onErrorLight = Color(0xFFFFFFFF); // White on error

  // Dark Theme Colors
  static const Color primaryDark = Color(0xFF4D9AA2); // Lighter admin primary
  static const Color secondaryDark = Color(0xFF123A47); // Dark admin secondary
  static const Color accentDark = Color(0xFF2B7A84); // Dark admin accent
  static const Color backgroundDark = Color(0xFF121212); // Dark Gray
  static const Color surfaceDark = Color(0xFF1E1E1E); // Dark Surface
  static const Color errorDark = Color(0xFFCF6679); // Light Red for dark theme
  static const Color onPrimaryDark = Color(0xFF000000); // Black on primary
  static const Color onSecondaryDark = Color(0xFFFFFFFF); // White on secondary
  static const Color onBackgroundDark = Color(
    0xFFFFFFFF,
  ); // White on background
  static const Color onSurfaceDark = Color(0xFFFFFFFF); // White on surface
  static const Color onErrorDark = Color(0xFF000000); // Black on error

  // Pastel Colors for Categories (Light Theme)
  static const Color pastelBlueLight = Color(0xFFE3F2FD);
  static const Color pastelGreenLight = Color(0xFFE8F5E8);
  static const Color pastelYellowLight = Color(0xFFFFF8E1);
  static const Color pastelPinkLight = Color(0xFFFCE4EC);
  static const Color pastelPurpleLight = Color(0xFFF3E5F5);

  // Pastel Colors for Categories (Dark Theme)
  static const Color pastelBlueDark = Color(0xFF1A237E);
  static const Color pastelGreenDark = Color(0xFF1B5E20);
  static const Color pastelYellowDark = Color(0xFF3E2723);
  static const Color pastelPinkDark = Color(0xFF4A148C);
  static const Color pastelPurpleDark = Color(0xFF311B92);

  // Adaptive Colors (will be set based on theme)
  static Color primary = primaryLight;
  static Color secondary = secondaryLight;
  static Color accent = accentLight;
  static Color background = backgroundLight;
  static Color surface = surfaceLight;
  static Color error = errorLight;
  static Color onPrimary = onPrimaryLight;
  static Color onSecondary = onSecondaryLight;
  static Color onBackground = onBackgroundLight;
  static Color onSurface = onSurfaceLight;
  static Color onError = onErrorLight;

  // Adaptive Pastel Colors
  static Color pastelBlue = pastelBlueLight;
  static Color pastelGreen = pastelGreenLight;
  static Color pastelYellow = pastelYellowLight;
  static Color pastelPink = pastelPinkLight;
  static Color pastelPurple = pastelPurpleLight;

  // Keep a single visual mode (light) across the whole app.
  static void setTheme() {
    primary = primaryLight;
    secondary = secondaryLight;
    accent = accentLight;
    background = backgroundLight;
    surface = surfaceLight;
    error = errorLight;
    onPrimary = onPrimaryLight;
    onSecondary = onSecondaryLight;
    onBackground = onBackgroundLight;
    onSurface = onSurfaceLight;
    onError = onErrorLight;
    pastelBlue = pastelBlueLight;
    pastelGreen = pastelGreenLight;
    pastelYellow = pastelYellowLight;
    pastelPink = pastelPinkLight;
    pastelPurple = pastelPurpleLight;
  }
}

// Typography Scale
class AppTypography {
  static TextStyle get headline1 => GoogleFonts.notoSansArabic(
    fontSize: 32,
    fontWeight: FontWeight.bold,
    color: AppColors.onBackground,
  );

  static TextStyle get headline2 => GoogleFonts.notoSansArabic(
    fontSize: 24,
    fontWeight: FontWeight.w600,
    color: AppColors.onBackground,
  );

  static TextStyle get headline3 => GoogleFonts.notoSansArabic(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: AppColors.onBackground,
  );

  static TextStyle get bodyText1 => GoogleFonts.notoSansArabic(
    fontSize: 16,
    fontWeight: FontWeight.normal,
    color: AppColors.onBackground,
  );

  static TextStyle get bodyText2 => GoogleFonts.notoSansArabic(
    fontSize: 14,
    fontWeight: FontWeight.normal,
    color: AppColors.onBackground,
  );

  static TextStyle get button => GoogleFonts.notoSansArabic(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors.onPrimary,
  );

  static TextStyle get caption => GoogleFonts.notoSansArabic(
    fontSize: 12,
    fontWeight: FontWeight.normal,
    color: AppColors.onBackground.withValues(alpha: 0.6),
  );
}

// Buttons
class AppButtons {
  static ButtonStyle get primaryButton => ElevatedButton.styleFrom(
    backgroundColor: AppColors.primary,
    foregroundColor: AppColors.onPrimary,
    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    elevation: 4,
    shadowColor: AppColors.primary.withValues(alpha: 0.3),
  );

  static ButtonStyle get secondaryButton => OutlinedButton.styleFrom(
    foregroundColor: AppColors.primary,
    side: BorderSide(color: AppColors.primary, width: 2),
    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
  );

  static ButtonStyle get iconButton => IconButton.styleFrom(
    backgroundColor: AppColors.surface,
    foregroundColor: AppColors.primary,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    elevation: 2,
  );
}

// Inputs
class AppInputs {
  static InputDecoration get textField => InputDecoration(
    filled: true,
    fillColor: AppColors.surface,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: AppColors.primary, width: 2),
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
  );
}

// Cards
class AppCards {
  static BoxDecoration get cardDecoration => BoxDecoration(
    color: AppColors.surface,
    borderRadius: BorderRadius.circular(16),
    boxShadow: [
      BoxShadow(
        // ignore: deprecated_member_use
        color: Colors.black.withValues(alpha: 0.1),
        blurRadius: 8,
        offset: const Offset(0, 4),
      ),
    ],
  );

  static BoxDecoration get categoryCardDecoration => BoxDecoration(
    borderRadius: BorderRadius.circular(12),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.05),
        blurRadius: 4,
        offset: const Offset(0, 2),
      ),
    ],
  );
}

class AppGradients {
  static const Color adminStart = Color(0xFF0D5C63);
  static const Color adminMiddle = Color(0xFF1E6F78);
  static const Color adminEnd = Color(0xFF174357);

  static const LinearGradient admin = LinearGradient(
    colors: [adminStart, adminMiddle, adminEnd],
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
  );
}

// Spacing & Grid
class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
}

// Icons (using Material Icons for minimal outline)
class AppIcons {
  static const IconData home = Icons.home_outlined;
  static const IconData tasks = Icons.task_outlined;
  static const IconData chat = Icons.chat_outlined;
  static const IconData profile = Icons.person_outlined;
  static const IconData search = Icons.search;
  static const IconData location = Icons.location_on_outlined;
  static const IconData star = Icons.star_outline;
  static const IconData calendar = Icons.calendar_today_outlined;
  static const IconData time = Icons.access_time_outlined;
  static const IconData check = Icons.check_circle_outline;
  static const IconData close = Icons.close;
  static const IconData arrowBack = Icons.arrow_back;
  static const IconData arrowForward = Icons.arrow_forward;
  static const IconData send = Icons.send;
  static const IconData attach = Icons.attach_file;
  static const IconData settings = Icons.settings_outlined;
  static const IconData logout = Icons.logout;
  static const IconData edit = Icons.edit_outlined;
  static const IconData notification = Icons.notifications_outlined;
  static const IconData privacy = Icons.privacy_tip_outlined;
  static const IconData terms = Icons.description_outlined;
}
