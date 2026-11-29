import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// 앱에 직접 넣은 글꼴·그림의 라이선스를 "오픈소스 라이선스" 화면에 더한다.
///
/// 패키지 라이선스는 Flutter가 자동으로 모으지만, 글꼴·그림 파일은 직접 등록해야 한다.
/// 여기 넣은 라이선스는 모두 배포할 때 라이선스 전문을 함께 넣는 것이 조건이다.
abstract final class AssetLicenses {
  /// (이름, 라이선스 파일) — 파일은 pubspec.yaml assets에도 있어야 한다.
  static const List<(String, String)> entries = [
    ('Pretendard', 'assets/fonts/OFL-Pretendard.txt'),
    ('Fluent Emoji (Microsoft)', 'assets/licenses/LICENSE-FluentEmoji.txt'),
    // 아이콘 패키지(lucide_icons_flutter)의 LICENSE에는 아이콘 디자인 원저작권 문구가 없어서 직접 넣는다.
    ('Lucide Icons', 'assets/licenses/LICENSE-Lucide.txt'),
  ];

  static void register() {
    LicenseRegistry.addLicense(() async* {
      for (final (name, path) in entries) {
        yield LicenseEntryWithLineBreaks([name], await rootBundle.loadString(path));
      }
    });
  }
}
