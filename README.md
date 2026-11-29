# 메뉴 뽑기 (Flutter)

내가 등록한 메뉴 중에서 오늘 점심을 무작위로 골라 주는 안드로이드·iOS 앱입니다.

<img src="docs/screenshot.png" width="280" alt="메뉴 뽑기 화면">

## 기능

- 메뉴 추가 (앞뒤 공백 제거, 빈 이름·중복 거절, 최대 20자)
- 메뉴 이름 수정: 줄이나 연필 버튼을 누르면 그 자리가 입력칸으로 바뀜 (✓·완료로 저장, ✕로 취소, 다른 메뉴와 같은 이름이면 바꾸지 않고 닫힘, 빈 이름은 칸 아래에 이유 표시)
- 메뉴 삭제: 왼쪽으로 밀기, 삭제 직후 되돌리기
- 메뉴 뽑기: 슬롯머신처럼 이름이 위에서 아래로 굴러 내려오다 점점 느려져 결과에서 멈추고(버튼의 3D 주사위도 함께 데굴데굴 굴러 멈춤), 뽑힌 메뉴는 목록에서 강조된다
- 바로 전에 뽑힌 메뉴는 연달아 나오지 않는다 (메뉴가 둘 이상일 때)
- 목록은 기기 안에 저장되어 앱을 다시 열어도 남아 있다
- 빈 목록일 때 기본 메뉴 10개 채우기, 전체 삭제(확인 창)
- 입력칸 밖을 누르거나 목록을 스크롤하면 키보드가 내려간다
- 다크 모드

## 기술

| 구분 | 내용 |
|---|---|
| 언어·프레임워크 | Dart 3.14, Flutter 3.50 (FVM으로 버전 고정) |
| 플랫폼 | 안드로이드 (Kotlin 빌드 스크립트), iOS |
| 화면 | Material 3 (`material_ui` 패키지), Pretendard 글꼴, Lucide 아이콘, 다크 모드 |
| 상태 관리 | `ChangeNotifier` + `ListenableBuilder` (외부 상태 관리 패키지 없음) |
| 저장 | `shared_preferences` (기기 안에만 저장, 외부 전송 없음) |
| 테스트 | `flutter_test` — 추가·삭제·저장, 뽑기 규칙, 화면 흐름, 라이선스 등록 |

## 구조

```
lib/
├─ main.dart, app.dart        앱 시작, 저장소 준비, 테마 연결
├─ core/                      화면과 무관하게 재사용하는 것
│  ├─ theme/                  색·글꼴, 입력칸 모양
│  ├─ utils/                  글꼴·그림 라이선스 등록
│  └─ widgets/                AppCard · EmojiImage · RollingDice · EmptyView · InlineTextEditor · ActionSheet
├─ menu/
│  └─ menu_store.dart         메뉴 목록·저장·뽑기 규칙 (화면 코드 없음)
└─ ui/home/
   ├─ home_page.dart          메인 화면
   └─ widgets/                뽑기 카드 · 슬롯머신 릴 · 입력칸 · 메뉴 한 줄
```

## 설계 포인트

**1. 규칙과 화면 분리**
목록 관리와 뽑기 규칙은 `MenuStore`에 두고 화면은 상태를 그리기만 합니다.
`Random`을 주입받기 때문에 "연달아 같은 메뉴가 나오지 않는다" 같은 규칙을 화면 없이 테스트할 수 있습니다.

**2. 결과를 먼저 정하는 슬롯머신 릴**
뽑기 버튼을 누르면 `MenuStore`가 결과를 먼저 정하고, `SlotReel`은 무작위 이름들을 지나 그 결과에서 멈추는 연출만 맡습니다.
그래서 애니메이션이 규칙에 영향을 주지 않습니다. 릴은 `AnimationController` 하나와 감속 곡선(`easeOutCubic`)으로 움직이고, 가운데서 멀어진 이름일수록 옅고 납작하게 그려 원통이 도는 것처럼 보이게 합니다.

**3. 입력 흐름**
추가한 뒤에도 입력칸에 커서가 남아 여러 메뉴를 이어서 넣을 수 있고, 거절된 입력(빈 이름·중복)은 지우지 않고 이유를 알려 줍니다.
입력칸 밖을 누르면 키보드가 내려가지만, 추가 버튼은 입력칸의 일부(`TextFieldTapRegion`)로 묶어 눌러도 키보드가 유지됩니다.

**4. 공통 컴포넌트**
카드(`AppCard`), 이모지 그림(`EmojiImage`), 3D로 굴러가는 주사위(`RollingDice`), 빈 화면 안내(`EmptyView`), 제자리 입력칸(`InlineTextEditor`), 아래에서 올라오는 메뉴(`ActionSheet`)를 공통 위젯으로 두어 화면마다 같은 모양을 씁니다.
색은 테마의 기준색 하나에서 만들어 모든 화면이 같이 바뀝니다.

**5. 한 화면 스크롤**
뽑기 카드·입력칸·목록을 하나의 `CustomScrollView`에 두고 뽑기 버튼만 아래에 고정해, 목록이 길어도 버튼이 항상 보입니다.

## 실행

```
fvm flutter pub get
fvm flutter run
fvm flutter test
fvm dart run flutter_launcher_icons   # 앱 아이콘을 바꿨을 때만
```

iOS 배포(Codemagic → TestFlight): [docs/DEPLOY.md](docs/DEPLOY.md)

## 출처

- 그림·앱 아이콘: [Microsoft Fluent Emoji](https://github.com/microsoft/fluentui-emoji) — MIT 라이선스
- UI 아이콘: [Lucide](https://lucide.dev) (`lucide_icons_flutter`) — ISC 라이선스 (일부 Feather 유래 아이콘은 MIT)
- 글꼴: [Pretendard](https://github.com/orioncactus/pretendard) — SIL 오픈 폰트 라이선스

라이선스 원문은 모두 앱 안 "오픈소스 라이선스" 화면에서 볼 수 있습니다.
