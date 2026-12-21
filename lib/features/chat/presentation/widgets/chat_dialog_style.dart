import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

/// Light dialog styling used by chat dialogs and sheets.
///
/// The app-level [AppTheme.light] has a dark brightness; chat dialogs use white
/// surfaces, so they need an explicit light theme to keep labels, hints and
/// buttons readable.
ThemeData chatDialogTheme(BuildContext context) {
  const ink = AppColors.ink;
  const mutedInk = Color(0xFF526176);
  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: const BorderSide(color: Color(0xFFCFC8BC)),
  );
  final focusedBorder = border.copyWith(
    borderSide: const BorderSide(color: Color(0xFF8C672C), width: 1.6),
  );
  final errorBorder = border.copyWith(
    borderSide: const BorderSide(color: Color(0xFFB3261E)),
  );

  return Theme.of(context).copyWith(
    brightness: Brightness.light,
    colorScheme: const ColorScheme.light(
      primary: Color(0xFF8C672C),
      onPrimary: Colors.white,
      secondary: Color(0xFFD8C3A6),
      onSecondary: ink,
      surface: Colors.white,
      onSurface: ink,
      onSurfaceVariant: mutedInk,
      outline: Color(0xFFCFC8BC),
      error: Color(0xFFB3261E),
      onError: Colors.white,
    ),
    textTheme: Theme.of(
      context,
    ).textTheme.apply(bodyColor: ink, displayColor: ink),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: mutedInk),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: ink,
        foregroundColor: Colors.white,
        disabledBackgroundColor: const Color(0xFFBAC4D2),
        disabledForegroundColor: Colors.white,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: ink,
        side: const BorderSide(color: Color(0xFFD8C3A6)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFFF9F8F6),
      labelStyle: const TextStyle(color: mutedInk, fontSize: 14),
      floatingLabelStyle: const TextStyle(
        color: Color(0xFF8C672C),
        fontSize: 13,
        fontWeight: FontWeight.w700,
      ),
      hintStyle: const TextStyle(color: Color(0xFF8A94A3)),
      helperStyle: const TextStyle(color: mutedInk),
      errorStyle: const TextStyle(color: Color(0xFFB3261E)),
      prefixIconColor: mutedInk,
      suffixIconColor: mutedInk,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: border,
      enabledBorder: border,
      focusedBorder: focusedBorder,
      disabledBorder: border,
      errorBorder: errorBorder,
      focusedErrorBorder: errorBorder.copyWith(
        borderSide: const BorderSide(color: Color(0xFFB3261E), width: 1.6),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.all(Colors.white),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? const Color(0xFF8C672C)
            : const Color(0xFFCFC8BC),
      ),
      trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
    ),
    dialogTheme: const DialogThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 8,
    ),
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: Color(0xFF8C672C),
      selectionColor: Color(0x55E9C89F),
      selectionHandleColor: Color(0xFF8C672C),
    ),
  );
}

/// Wraps a chat dialog so all Material text, labels, and actions use readable
/// light-surface colors instead of the app's global dark brightness.
Widget chatDialogThemeChild(BuildContext context, Widget child) {
  return Theme(data: chatDialogTheme(context), child: child);
}
