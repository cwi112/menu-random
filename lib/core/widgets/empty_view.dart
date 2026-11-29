import 'package:material_ui/material_ui.dart';

import 'emoji_image.dart';

/// 내용이 없을 때 보여 주는 안내 (그림 + 제목 + 설명 + 버튼).
class EmptyView extends StatelessWidget {
  const EmptyView({super.key, required this.emoji, required this.title, this.message, this.action});

  final AppEmoji emoji;
  final String title;
  final String? message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
      child: Column(
        children: [
          EmojiImage(emoji, size: 72),
          const SizedBox(height: 12),
          Text(title, style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          if (message != null) ...[
            const SizedBox(height: 4),
            Text(
              message!,
              style: text.bodyMedium?.copyWith(color: muted),
              textAlign: TextAlign.center,
            ),
          ],
          if (action != null) ...[const SizedBox(height: 16), action!],
        ],
      ),
    );
  }
}
