import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// 앱 전체 색·글꼴. 화면에서는 여기 값만 쓴다.
abstract final class AppTheme {
  static const Color seed = Color(0xFF2E9D5B);
  static const String fontFamily = 'Pretendard';

  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(seedColor: seed, brightness: brightness);
    // 밝은 모드는 순수 흰색 배경 (어두운 모드는 테마의 어두운 바탕 그대로)
    final background = brightness == Brightness.light ? Colors.white : scheme.surface;
    return ThemeData(
      colorScheme: scheme,
      fontFamily: fontFamily,
      scaffoldBackgroundColor: background,
      appBarTheme: AppBarTheme(
        // 상태 표시줄(시간·배터리) 아이콘: 밝은 배경엔 어둡게, 어두운 배경엔 밝게
        systemOverlayStyle: brightness == Brightness.light
            ? SystemUiOverlayStyle.dark
            : SystemUiOverlayStyle.light,
        centerTitle: true,
        // 목록을 올려도 제목 줄이 회색으로 바뀌지 않고 배경과 같은 색을 유지
        backgroundColor: background,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: scheme.onSurface,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainer,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    );
  }
}
