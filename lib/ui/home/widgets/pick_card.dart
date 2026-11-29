import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/emoji_image.dart';

/// 뽑힌 메뉴를 크게 보여 주는 카드.
class PickCard extends StatelessWidget {
  const PickCard({super.key, required this.name, required this.rolling, required this.hasMenus});

  /// 보여 줄 메뉴 이름. 아직 안 뽑았으면 null.
  final String? name;
  final bool rolling;
  final bool hasMenus;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final name = this.name;
    final caption = switch ((name, rolling)) {
      (_, true) => '두구두구…',
      (null, _) => hasMenus ? '아래 버튼을 눌러 메뉴를 뽑아 보세요' : '먼저 메뉴를 추가해 주세요',
      _ => '오늘 점심은',
    };
    return AppCard(
      color: scheme.primaryContainer,
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      child: Column(
        children: [
          const EmojiImage(AppEmoji.plate, size: 72),
          const SizedBox(height: 12),
          Text(caption, style: text.bodyLarge?.copyWith(color: scheme.onPrimaryContainer)),
          // 이름 자리는 늘 같은 높이로 두어 카드가 들썩이지 않게 한다.
          SizedBox(
            height: 48,
            child: AnimatedSwitcher(
              duration: Duration(milliseconds: rolling ? 60 : 250),
              transitionBuilder: (child, animation) =>
                  ScaleTransition(scale: animation, child: child),
              child: FittedBox(
                key: ValueKey(name),
                fit: BoxFit.scaleDown,
                child: Text(
                  name == null
                      ? ''
                      : rolling
                      ? name
                      : '$name!',
                  style: text.headlineMedium?.copyWith(
                    color: scheme.onPrimaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
