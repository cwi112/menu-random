import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/emoji_image.dart';
import 'slot_reel.dart';

/// 뽑힌 메뉴를 크게 보여 주는 카드. 뽑는 동안에는 슬롯머신 릴이 돈다.
class PickCard extends StatelessWidget {
  const PickCard({
    super.key,
    required this.name,
    required this.hasMenus,
    this.reel,
    this.onReelEnd,
  });

  /// 보여 줄 메뉴 이름. 아직 안 뽑았으면 null.
  final String? name;
  final bool hasMenus;

  /// 도는 중이면 릴에 지나갈 이름들 (마지막이 결과). 멈춰 있으면 null.
  final List<String>? reel;
  final VoidCallback? onReelEnd;

  static const double _nameHeight = 48;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final nameStyle = text.headlineMedium?.copyWith(
      color: scheme.onPrimaryContainer,
      fontWeight: FontWeight.w700,
    );
    final reel = this.reel;
    final name = this.name;
    final caption = switch ((name, reel)) {
      (_, List()) => '두구두구…',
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
            height: _nameHeight,
            child: reel != null
                ? SlotReel(
                    // 뽑을 때마다 새 목록 → 새 릴로 처음부터 돈다.
                    key: ObjectKey(reel),
                    items: reel,
                    style: nameStyle,
                    itemHeight: _nameHeight,
                    onEnd: onReelEnd ?? () {},
                  )
                : Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(name == null ? '' : '$name!', style: nameStyle),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
