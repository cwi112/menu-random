import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:lucide_icons_flutter/lucide_icons_600.dart';

import '../../core/widgets/emoji_image.dart';
import '../../core/widgets/empty_view.dart';
import '../../core/widgets/rolling_dice.dart';
import '../../core/widgets/action_sheet.dart';
import '../../menu/menu_store.dart';
import 'widgets/menu_input.dart';
import 'widgets/menu_tile.dart';
import 'widgets/pick_card.dart';
import 'widgets/slot_reel.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.store});

  final MenuStore store;

  /// 슬롯머신 릴에 지나가는 이름 수 (결과 포함).
  static const int reelLength = 24;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  MenuStore get _store => widget.store;

  /// 도는 중인 릴. 멈춰 있으면 null.
  List<String>? _reel;

  bool get _rolling => _reel != null;

  void _pick() {
    // 결과를 먼저 정하고, 릴은 무작위 이름들을 지나 그 결과에서 멈춘다.
    final result = _store.pick();
    if (result == null) return;
    setState(() {
      _reel = [for (var i = 0; i < HomePage.reelLength - 1; i++) _store.randomItem(), result];
    });
  }

  void _onReelEnd() {
    setState(() => _reel = null);
    HapticFeedback.mediumImpact();
  }

  /// 이름이 거절된 이유. 괜찮으면 null. (추가 안내와 고치기 창이 같은 문구를 쓴다)
  static String? _nameError(NameResult result) => switch (result) {
    NameResult.duplicate => '이미 있는 메뉴예요',
    NameResult.empty => '메뉴 이름을 입력해 주세요',
    NameResult.ok => null,
  };

  NameResult _add(String name) {
    final result = _store.add(name);
    if (_nameError(result) case final error?) _toast(error);
    return result;
  }

  /// 그 자리에서 고치는 중인 메뉴의 순번. 아니면 null. (한 번에 한 줄만)
  int? _editingIndex;

  void _startEdit(int index) => setState(() => _editingIndex = index);

  void _endEdit() => setState(() => _editingIndex = null);

  String? _submitEdit(int index, String text) {
    final result = _store.rename(index, text);
    // 저장됐거나(그대로 저장 포함), 다른 메뉴와 이름이 같으면 → 바꾸지 않고 그냥 닫는다.
    if (result == NameResult.ok || result == NameResult.duplicate) {
      _endEdit();
      return null;
    }
    return _nameError(result); // 빈 이름만 칸 아래에 이유 표시
  }

  void _openMenu(bool hasMenus) {
    showActionSheet(
      context,
      actions: [
        SheetAction(icon: LucideIcons.sparkles, label: '기본 메뉴 채우기', onTap: _store.fillSamples),
        SheetAction(
          icon: LucideIcons.trash2,
          label: '메뉴 모두 지우기',
          destructive: true,
          enabled: hasMenus,
          onTap: _confirmClear,
        ),
        SheetAction(
          icon: LucideIcons.info,
          label: '오픈소스 라이선스',
          onTap: () => showLicensePage(context: context, applicationName: '메뉴 뽑기'),
        ),
      ],
    );
  }

  void _delete(int index) {
    _editingIndex = null;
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
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          action: action,
          // 버튼(되돌리기)이 있으면 기본으로 계속 떠 있으므로, 3초 뒤 닫히게 한다.
          persist: false,
          duration: const Duration(seconds: 3),
        ),
      );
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
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: IconButton(
                  tooltip: '더 보기',
                  onPressed: () => _openMenu(items.isNotEmpty),
                  icon: const Icon(LucideIcons600.ellipsis, size: 22),
                  style: IconButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.surfaceContainerHigh,
                  ),
                ),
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
                      name: _store.lastPick,
                      hasMenus: items.isNotEmpty,
                      reel: _reel,
                      onReelEnd: _onReelEnd,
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
                      editing: _editingIndex == i,
                      onEditStart: () => _startEdit(i),
                      onEditSubmit: (text) => _submitEdit(i, text),
                      onEditCancel: _endEdit,
                      onDelete: () => _delete(i),
                    ),
                  ),
                ),
            ],
          ),
          bottomNavigationBar: SafeArea(
            minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: FilledButton.icon(
              // 도는 동안에는 색은 그대로 두고 누름만 무시한다. (회색이 되면 주사위가 안 보임)
              onPressed: items.isEmpty
                  ? null
                  : _rolling
                  ? () {}
                  : _pick,
              // 굴러갈 때 모서리가 글자에 닿지 않게 오른쪽을 띄운다.
              icon: Padding(
                padding: const EdgeInsets.only(right: 8),
                child: RollingDice(size: 24, rolling: _rolling, duration: SlotReel.defaultDuration),
              ),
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
