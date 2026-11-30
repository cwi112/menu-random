import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// 앱 전체 색·글꼴. 화면에서는 여기 값만 쓴다.
abstract final class AppTheme {
  /// 기준색: 파스텔 핑크. (앱 아이콘 배경도 같은 색)
  static const Color seed = Color(0xFFF6A5C0);
  static const String fontFamily = 'Pretendard';

  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final generated = ColorScheme.fromSeed(seedColor: seed, brightness: brightness);
    // 자동 생성은 주색을 진한 장미색으로 만들기 때문에, 밝은 모드에서는 파스텔 핑크를 그대로 주색으로 쓴다.
    // 파스텔 위 흰 글씨는 잘 안 보이므로 버튼 글씨 등은 진한 베리색.
    final scheme = brightness == Brightness.light
        ? generated.copyWith(
            primary: seed,
            onPrimary: const Color(0xFF5B1A33),
            primaryContainer: const Color(0xFFFDE4EC),
            onPrimaryContainer: const Color(0xFF5B1A33),
          )
        : generated;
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
      // 입력칸: 배경색 없이(화면 배경과 같게) 얇은 테두리만. 누르면 테두리가 기준색으로.
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: background,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: _outline(scheme.outlineVariant),
        enabledBorder: _outline(scheme.outlineVariant),
        focusedBorder: _outline(scheme.primary, width: 1.5),
        errorBorder: _outline(scheme.error),
        focusedErrorBorder: _outline(scheme.error, width: 1.5),
      ),
      // 아래에서 올라오는 시트(메뉴 등)
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: background,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
      ),
      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    );
  }

  static OutlineInputBorder _outline(Color color, {double width = 1}) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: BorderSide(color: color, width: width),
  );
}
