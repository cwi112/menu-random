import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/emoji_image.dart';
import '../../core/widgets/empty_view.dart';
import '../../menu/menu_store.dart';
import 'widgets/menu_input.dart';
import 'widgets/menu_tile.dart';
import 'widgets/pick_card.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.store});

  final MenuStore store;

  static const Duration rollDuration = Duration(milliseconds: 900);
  static const Duration rollTick = Duration(milliseconds: 75);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  MenuStore get _store => widget.store;

  Timer? _rollTimer;
  String? _rollingName;

  bool get _rolling => _rollTimer != null;

  @override
  void dispose() {
    _rollTimer?.cancel();
    super.dispose();
  }

  void _pick() {
    HapticFeedback.selectionClick();
    final ticks = HomePage.rollDuration.inMilliseconds ~/ HomePage.rollTick.inMilliseconds;
    setState(() {
      _rollingName = _store.randomItem();
      // 메뉴 이름을 잠깐 섞어 보여 준 뒤 결과를 낸다.
      _rollTimer = Timer.periodic(HomePage.rollTick, (timer) {
        if (_store.isEmpty) {
          timer.cancel();
          setState(() => _rollTimer = null);
          return;
        }
        if (timer.tick < ticks) {
          setState(() => _rollingName = _store.randomItem());
          return;
        }
        timer.cancel();
        setState(() => _rollTimer = null);
        _store.pick();
        HapticFeedback.mediumImpact();
      });
    });
  }

  AddResult _add(String name) {
    final result = _store.add(name);
    switch (result) {
      case AddResult.duplicate:
        _toast('이미 있는 메뉴예요');
      case AddResult.empty:
        _toast('메뉴 이름을 입력해 주세요');
      case AddResult.added:
        break;
    }
    return result;
  }

  void _delete(int index) {
    final name = _store.removeAt(index);
    _toast(
      '‘$name’을(를) 지웠어요',
      action: SnackBarAction(label: '되돌리기', onPressed: () => _store.insertAt(index, name)),
    );
  }

  Future<void> _confirmClear() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('메뉴를 모두 지울까요?'),
        content: const Text('목록에 있는 메뉴가 전부 사라져요.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('취소')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('모두 지우기')),
        ],
      ),
    );
    if (ok == true) _store.clear();
  }

  void _toast(String message, {SnackBarAction? action}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message), action: action));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _store,
      builder: (context, _) {
        final items = _store.items;
        return Scaffold(
          appBar: AppBar(
            title: const Text('오늘 뭐 먹지?'),
            actions: [
              PopupMenuButton<void>(
                itemBuilder: (context) => [
                  PopupMenuItem(onTap: _store.fillSamples, child: const Text('기본 메뉴 채우기')),
                  PopupMenuItem(
                    enabled: items.isNotEmpty,
                    onTap: _confirmClear,
                    child: const Text('메뉴 모두 지우기'),
                  ),
                  PopupMenuItem(
                    onTap: () => showLicensePage(context: context, applicationName: '오늘 뭐 먹지'),
                    child: const Text('오픈소스 라이선스'),
                  ),
                ],
              ),
            ],
          ),
          body: CustomScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                sliver: SliverList.list(
                  children: [
                    PickCard(
                      name: _rolling ? _rollingName : _store.lastPick,
                      rolling: _rolling,
                      hasMenus: items.isNotEmpty,
                    ),
                    const SizedBox(height: 20),
                    MenuInput(onSubmit: _add),
                    const SizedBox(height: 16),
                    Text('메뉴 목록 ${items.length}개', style: Theme.of(context).textTheme.titleSmall),
                    const SizedBox(height: 4),
                  ],
                ),
              ),
              if (items.isEmpty)
                SliverToBoxAdapter(
                  child: EmptyView(
                    emoji: AppEmoji.bento,
                    title: '아직 메뉴가 없어요',
                    message: '먹고 싶은 메뉴를 위에서 추가하거나\n자주 먹는 메뉴로 채워 보세요',
                    action: OutlinedButton(
                      onPressed: _store.fillSamples,
                      child: const Text('기본 메뉴 채우기'),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                  sliver: SliverList.builder(
                    itemCount: items.length,
                    itemBuilder: (context, i) => MenuTile(
                      index: i,
                      name: items[i],
                      picked: !_rolling && items[i] == _store.lastPick,
                      onDelete: () => _delete(i),
                    ),
                  ),
                ),
            ],
          ),
          bottomNavigationBar: SafeArea(
            minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: FilledButton.icon(
              onPressed: items.isEmpty || _rolling ? null : _pick,
              icon: const EmojiImage(AppEmoji.dice, size: 28),
              label: const Text('메뉴 뽑기'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
                textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              ),
            ),
          ),
        );
      },
    );
  }
}
