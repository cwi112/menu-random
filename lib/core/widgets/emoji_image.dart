import 'package:material_ui/material_ui.dart';

/// 앱에서 쓰는 이모지 그림 (Microsoft Fluent Emoji 3D, MIT).
enum AppEmoji {
  plate('assets/images/plate.png'),
  bento('assets/images/bento.png'),
  dice('assets/images/dice.png');

  const AppEmoji(this.asset);

  final String asset;
}

class EmojiImage extends StatelessWidget {
  const EmojiImage(this.emoji, {super.key, this.size = 48});

  final AppEmoji emoji;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      emoji.asset,
      width: size,
      height: size,
      filterQuality: FilterQuality.medium,
      excludeFromSemantics: true,
    );
  }
}
