import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:menu_random/core/theme/app_theme.dart';
import 'package:menu_random/core/utils/asset_licenses.dart';
import 'package:menu_random/core/widgets/inline_text_editor.dart';
import 'package:menu_random/core/widgets/rolling_dice.dart';
import 'package:menu_random/menu/menu_store.dart';
import 'package:menu_random/ui/home/home_page.dart';
import 'package:menu_random/ui/home/widgets/slot_reel.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<MenuStore> newStore([Map<String, Object> saved = const {}]) async {
  SharedPreferences.setMockInitialValues(saved);
  return MenuStore(await SharedPreferences.getInstance(), random: Random(1));
}

void main() {
  group('메뉴 목록', () {
    test('추가: 앞뒤 공백 제거, 빈 이름·중복 거절', () async {
      final store = await newStore();
      expect(store.add('  김밥 '), NameResult.ok);
      expect(store.add('김밥'), NameResult.duplicate);
      expect(store.add('   '), NameResult.empty);
      expect(store.items, ['김밥']);
    });

    test('저장한 목록을 다시 불러온다', () async {
      final store = await newStore({
        'menus': ['라면', '우동'],
      });
      expect(store.items, ['라면', '우동']);
      store.add('카레');
      final again = MenuStore(await SharedPreferences.getInstance());
      expect(again.items, ['라면', '우동', '카레']);
    });

    test('지우기와 되돌리기', () async {
      final store = await newStore({
        'menus': ['a', 'b', 'c'],
      });
      final removed = store.removeAt(1);
      expect(store.items, ['a', 'c']);
      store.insertAt(1, removed);
      expect(store.items, ['a', 'b', 'c']);
    });

    test('기본 메뉴 채우기는 겹치지 않게 더한다', () async {
      final store = await newStore({
        'menus': ['김치찌개'],
      });
      store.fillSamples();
      expect(store.items.length, MenuStore.samples.length);
    });

    test('이름 고치기: 자리 유지, 빈 이름·중복 거절, 뽑힌 결과도 따라 바뀜', () async {
      final store = await newStore({
        'menus': ['라면', '우동', '카레'],
      });
      store.lastPick = '우동';
      expect(store.rename(1, ' 냉모밀 '), NameResult.ok);
      expect(store.items, ['라면', '냉모밀', '카레']);
      expect(store.lastPick, '냉모밀');

      expect(store.rename(1, '라면'), NameResult.duplicate);
      expect(store.rename(1, '  '), NameResult.empty);
      expect(store.rename(1, '냉모밀'), NameResult.ok, reason: '그대로 저장은 괜찮음');
      expect(store.items, ['라면', '냉모밀', '카레']);

      final again = MenuStore(await SharedPreferences.getInstance());
      expect(again.items, ['라면', '냉모밀', '카레'], reason: '고친 이름도 저장됨');
    });
  });

  group('뽑기', () {
    test('빈 목록이면 null', () async {
      expect((await newStore()).pick(), isNull);
    });

    test('바로 전에 뽑힌 메뉴는 연달아 나오지 않는다', () async {
      final store = await newStore({
        'menus': ['a', 'b'],
      });
      var prev = store.pick();
      for (var i = 0; i < 20; i++) {
        final next = store.pick();
        expect(next, isNot(prev));
        prev = next;
      }
    });

    test('메뉴가 하나면 그것만 나온다', () async {
      final store = await newStore({
        'menus': ['a'],
      });
      expect([store.pick(), store.pick()], ['a', 'a']);
    });
  });

  test('글꼴·그림 라이선스 등록', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    AssetLicenses.register();
    final packages = await LicenseRegistry.licenses.expand((e) => e.packages).toSet();
    for (final (name, _) in AssetLicenses.entries) {
      expect(packages, contains(name));
    }
  });

  testWidgets('메뉴를 채우고 뽑으면 결과가 보인다', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final store = await newStore();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: HomePage(store: store),
      ),
    );
    expect(find.text('아직 메뉴가 없어요'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '마라탕');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(find.text('메뉴 목록 1개'), findsOneWidget);

    // 주사위 면들의 3D 변환 (굴러가면 바뀐다)
    List<Matrix4> diceFaces() => tester
        .widgetList<Transform>(
          find.descendant(of: find.byType(RollingDice), matching: find.byType(Transform)),
        )
        .map((t) => t.transform)
        .toList();
    final before = diceFaces();
    expect(before, isNotEmpty);

    await tester.tap(find.text('메뉴 뽑기'));
    await tester.pump();
    expect(find.text('두구두구…'), findsOneWidget);

    // 도는 중: 주사위가 굴러가고, 버튼을 또 눌러도 새로 뽑지 않는다.
    await tester.pump(const Duration(milliseconds: 300));
    expect(diceFaces(), isNot(equals(before)));
    await tester.tap(find.text('메뉴 뽑기'));
    await tester.pump();
    expect(find.text('두구두구…'), findsOneWidget);

    await tester.pump(SlotReel.defaultDuration);
    await tester.pumpAndSettle();
    expect(find.text('오늘 점심은'), findsOneWidget);
    expect(find.text('마라탕!'), findsOneWidget);
  });

  testWidgets('빈 공간을 누르면 키보드가 내려가고, 추가 버튼은 키보드를 유지한다', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final store = await newStore();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: HomePage(store: store),
      ),
    );
    bool inputFocused() => tester.widget<TextField>(find.byType(TextField)).focusNode!.hasFocus;

    await tester.showKeyboard(find.byType(TextField));
    await tester.enterText(find.byType(TextField), '김밥');
    await tester.pump(); // 글자가 들어가면 추가 버튼이 켜진다
    await tester.tap(find.text('추가'));
    await tester.pump();
    expect(store.items, ['김밥']);
    expect(inputFocused(), isTrue);

    await tester.tap(find.text('메뉴 목록 1개'));
    await tester.pump();
    expect(inputFocused(), isFalse);
  });

  testWidgets('삭제 안내는 되돌릴 수 있고, 3초 뒤 저절로 사라진다', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final store = await newStore({
      'menus': ['라면', '우동'],
    });
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: HomePage(store: store),
      ),
    );

    // 왼쪽으로 밀어 지우고 되돌리기 (휴지통 버튼은 없음)
    expect(find.byTooltip('삭제'), findsNothing);
    await tester.drag(find.text('라면'), const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(store.items, ['우동']);
    await tester.tap(find.text('되돌리기'));
    await tester.pumpAndSettle();
    expect(store.items, ['라면', '우동']);

    // 다시 지우고 가만히 두면 3초 뒤 사라진다
    await tester.drag(find.text('라면'), const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(find.text('되돌리기'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('되돌리기'), findsNothing);
  });

  testWidgets('수정 버튼을 누르면 그 자리가 입력칸으로 바뀌고, 중복이면 그냥 닫히고 빈 이름이면 이유를 보여 준다', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final store = await newStore({
      'menus': ['라면', '우동'],
    });
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: HomePage(store: store),
      ),
    );

    // 두 번째 메뉴의 수정 버튼 → 별도 창 없이 그 줄이 입력칸으로
    await tester.tap(find.byTooltip('수정').at(1));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    final field = find.descendant(
      of: find.byType(InlineTextEditor),
      matching: find.byType(TextField),
    );
    expect(field, findsOneWidget);
    expect(tester.widget<TextField>(field).controller!.text, '우동');

    // 다른 메뉴와 같은 이름 → 바꾸지 않고 그냥 닫힘
    await tester.enterText(field, '라면');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.byType(InlineTextEditor), findsNothing);
    expect(find.text('이미 있는 메뉴예요'), findsNothing);
    expect(store.items, ['라면', '우동']);

    // 빈 이름 → 입력칸 그대로, 이유 표시
    await tester.tap(find.byTooltip('수정').at(1));
    await tester.pumpAndSettle();
    await tester.enterText(field, '  ');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.text('메뉴 이름을 입력해 주세요'), findsOneWidget);
    expect(store.items, ['라면', '우동']);

    // 고쳐서 저장(✓) → 입력칸이 닫히고 목록 반영
    await tester.enterText(field, '냉모밀');
    await tester.tap(find.byTooltip('저장'));
    await tester.pumpAndSettle();
    expect(find.byType(InlineTextEditor), findsNothing);
    expect(store.items, ['라면', '냉모밀']);

    // 다시 열고 취소(✕) → 바뀌지 않음
    await tester.tap(find.byTooltip('수정').first);
    await tester.pumpAndSettle();
    await tester.enterText(field, '짬뽕');
    await tester.tap(find.byTooltip('취소'));
    await tester.pumpAndSettle();
    expect(find.byType(InlineTextEditor), findsNothing);
    expect(store.items, ['라면', '냉모밀']);
  });

  testWidgets('오른쪽 위 더 보기 → 시트에서 기본 메뉴 채우기', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final store = await newStore();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: HomePage(store: store),
      ),
    );

    await tester.tap(find.byTooltip('더 보기'));
    await tester.pumpAndSettle();
    expect(find.text('오픈소스 라이선스'), findsOneWidget);
    await tester.tap(find.text('기본 메뉴 채우기').last);
    await tester.pumpAndSettle();
    expect(store.items.length, MenuStore.samples.length);
    expect(find.text('오픈소스 라이선스'), findsNothing, reason: '누르면 시트가 닫힘');
  });
}
