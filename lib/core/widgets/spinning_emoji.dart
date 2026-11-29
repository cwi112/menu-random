import 'package:material_ui/material_ui.dart';

import 'emoji_image.dart';

/// [spinning]이 false → true로 바뀔 때마다 한 번 빙글빙글 돌다가 천천히 멈추는 이모지.
///
/// 너무 빠르면 화면에서 좌우로 흔들리는 것처럼 보이므로(마차 바퀴 효과) 2바퀴를 완만하게 감속하며 돈다.
/// 같은 [duration]의 다른 애니메이션(슬롯머신 릴 등)과 함께 쓰면 같이 멈춘다.
class SpinningEmoji extends StatefulWidget {
  const SpinningEmoji(
    this.emoji, {
    super.key,
    required this.spinning,
    required this.duration,
    this.size = 48,
    this.turns = 2,
  });

  final AppEmoji emoji;
  final bool spinning;
  final Duration duration;
  final double size;

  /// 한 번 돌 때 바퀴 수.
  final double turns;

  @override
  State<SpinningEmoji> createState() => _SpinningEmojiState();
}

class _SpinningEmojiState extends State<SpinningEmoji> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );

  late final Animation<double> _turns = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutQuad,
  ).drive(Tween(begin: 0, end: widget.turns));

  @override
  void initState() {
    super.initState();
    if (widget.spinning) _controller.forward();
  }

  @override
  void didUpdateWidget(SpinningEmoji old) {
    super.didUpdateWidget(old);
    if (widget.spinning && !old.spinning) _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RotationTransition(
      turns: _turns,
      child: EmojiImage(widget.emoji, size: widget.size),
    );
  }
}
