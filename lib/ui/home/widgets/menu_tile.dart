import 'package:material_ui/material_ui.dart';

/// 메뉴 한 줄. 줄이나 연필을 누르면 고치고, 옆으로 밀거나 휴지통을 눌러 지운다. 방금 뽑힌 메뉴는 강조한다.
class MenuTile extends StatelessWidget {
  const MenuTile({
    super.key,
    required this.index,
    required this.name,
    required this.picked,
    required this.onEdit,
    required this.onDelete,
  });

  final int index;
  final String name;
  final bool picked;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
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
        child: Icon(Icons.delete_outline_rounded, color: scheme.onErrorContainer),
      ),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        tileColor: picked ? scheme.primaryContainer : null,
        leading: CircleAvatar(
          radius: 16,
          backgroundColor: picked ? scheme.primary : scheme.surfaceContainerHighest,
          foregroundColor: picked ? scheme.onPrimary : scheme.onSurfaceVariant,
          child: Text('${index + 1}', style: const TextStyle(fontSize: 13)),
        ),
        title: Text(name, style: TextStyle(fontWeight: picked ? FontWeight.w700 : null)),
        // 줄을 눌러도 고치기 창이 열린다.
        onTap: onEdit,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: '수정',
              onPressed: onEdit,
              icon: Icon(Icons.edit_outlined, color: scheme.onSurfaceVariant),
            ),
            IconButton(
              tooltip: '삭제',
              onPressed: onDelete,
              icon: Icon(Icons.delete_outline_rounded, color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
