import 'package:material_ui/material_ui.dart';

/// 시트에 들어가는 항목 하나.
class SheetAction {
  const SheetAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.destructive = false,
    this.enabled = true,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  /// 지우기처럼 되돌리기 어려운 동작이면 빨간색으로.
  final bool destructive;
  final bool enabled;
}

/// 화면 아래에서 올라오는 메뉴(시트). 항목을 누르면 시트를 닫고 그 동작을 한다.
Future<void> showActionSheet(BuildContext context, {required List<SheetAction> actions}) {
  return showModalBottomSheet<void>(
    context: context,
    builder: (sheetContext) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final action in actions)
              _ActionTile(
                action: action,
                onTap: () {
                  Navigator.pop(sheetContext);
                  action.onTap();
                },
              ),
          ],
        ),
      ),
    ),
  );
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({required this.action, required this.onTap});

  final SheetAction action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = action.destructive ? scheme.error : scheme.onSurface;
    return ListTile(
      enabled: action.enabled,
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: action.destructive ? scheme.errorContainer : scheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(action.icon, size: 20, color: color),
      ),
      title: Text(
        action.label,
        style: TextStyle(color: color, fontWeight: FontWeight.w600),
      ),
    );
  }
}
