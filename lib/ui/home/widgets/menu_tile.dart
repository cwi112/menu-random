import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';

import '../../../core/widgets/inline_text_editor.dart';
import '../../../menu/menu_store.dart';

/// 메뉴 한 줄.
/// - 줄이나 연필을 누르면 그 자리에서 입력칸으로 바뀌어 이름을 고친다
/// - 왼쪽으로 밀어 지운다
/// - 방금 뽑힌 메뉴는 강조한다
class MenuTile extends StatelessWidget {
  const MenuTile({
    super.key,
    required this.index,
    required this.name,
    required this.picked,
    required this.editing,
    required this.onEditStart,
    required this.onEditSubmit,
    required this.onEditCancel,
    required this.onDelete,
  });

  final int index;
  final String name;
  final bool picked;
  final bool editing;
  final VoidCallback onEditStart;

  /// 고친 이름. 거절되면 이유(문구)를, 저장되면 null을 돌려준다.
  final String? Function(String name) onEditSubmit;
  final VoidCallback onEditCancel;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final number = CircleAvatar(
      radius: 15,
      backgroundColor: picked ? scheme.primary : scheme.surfaceContainerHigh,
      foregroundColor: picked ? scheme.onPrimary : scheme.onSurfaceVariant,
      child: Text(
        '${index + 1}',
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
      ),
    );

    if (editing) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Row(
          spacing: 16,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(padding: const EdgeInsets.only(top: 6), child: number),
            Expanded(
              child: InlineTextEditor(
                initial: name,
                maxLength: MenuStore.maxNameLength,
                onSubmit: onEditSubmit,
                onCancel: onEditCancel,
              ),
            ),
          ],
        ),
      );
    }

    return Dismissible(
      key: ValueKey(name),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        decoration: BoxDecoration(
          color: scheme.errorContainer,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(LucideIcons.trash2, color: scheme.onErrorContainer),
      ),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        tileColor: picked ? scheme.primaryContainer : null,
        leading: number,
        title: Text(name, style: TextStyle(fontWeight: picked ? FontWeight.w700 : null)),
        onTap: onEditStart,
        // 삭제는 옆으로 밀기로만. 오른쪽에는 수정 버튼 하나만 작게 둔다.
        trailing: _EditButton(onTap: onEditStart),
      ),
    );
  }
}

/// 옅은 회색 원 안의 가는 펜 아이콘. 메뉴 이름보다 눈에 덜 띄게 작게 둔다.
class _EditButton extends StatelessWidget {
  const _EditButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return IconButton(
      tooltip: '수정',
      onPressed: onTap,
      icon: Icon(LucideIcons300.penLine, size: 16, color: scheme.onSurfaceVariant),
      style: IconButton.styleFrom(
        backgroundColor: scheme.surfaceContainer,
        fixedSize: const Size.square(32),
        minimumSize: const Size.square(32),
        padding: EdgeInsets.zero,
        tapTargetSize: MaterialTapTargetSize.padded,
      ),
    );
  }
}
