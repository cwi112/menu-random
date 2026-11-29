import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// 슬롯머신 릴: [items]가 위에서 아래로 굴러 내려오다가 점점 느려져 마지막 항목에서 멈춘다.
///
/// [items]의 마지막이 결과다. 새 [items]로 바뀌면(위젯 key를 바꾸면) 처음부터 다시 돈다.
class SlotReel extends StatefulWidget {
  const SlotReel({
    super.key,
    required this.items,
    required this.style,
    required this.onEnd,
    this.itemHeight = 48,
    this.duration = defaultDuration,
  });

  static const Duration defaultDuration = Duration(milliseconds: 1800);

  final List<String> items;
  final TextStyle? style;
  final VoidCallback onEnd;
  final double itemHeight;
  final Duration duration;

  @override
  State<SlotReel> createState() => _SlotReelState();
}

class _SlotReelState extends State<SlotReel> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );

  // 처음엔 빠르고 끝에서 천천히 멈춘다.
  late final Animation<double> _position = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutCubic,
  ).drive(Tween(begin: 0, end: (widget.items.length - 1).toDouble()));

  int _lastIndex = 0;

  @override
  void initState() {
    super.initState();
    _position.addListener(_tick);
    _controller.forward().whenComplete(() {
      if (mounted) widget.onEnd();
    });
  }

  /// 칸이 하나 지나갈 때마다 가볍게 진동 (톱니 넘어가는 느낌).
  void _tick() {
    final index = _position.value.round();
    if (index != _lastIndex) {
      _lastIndex = index;
      HapticFeedback.selectionClick();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final h = widget.itemHeight;
    return SizedBox(
      height: h,
      child: ClipRect(
        child: AnimatedBuilder(
          animation: _position,
          builder: (context, _) {
            final p = _position.value;
            final first = p.floor().clamp(0, widget.items.length - 1);
            final last = p.ceil().clamp(0, widget.items.length - 1);
            return Stack(
              children: [
                // k번째 항목의 위치: 다음 항목(k > p)은 위에 있다가 아래로 내려온다.
                for (var k = first; k <= last; k++)
                  Positioned(
                    left: 0,
                    right: 0,
                    top: (p - k) * h,
                    height: h,
                    // 가운데서 멀어질수록 옅고 작게 → 원통이 도는 느낌.
                    child: Opacity(
                      opacity: (1 - (p - k).abs() * 1.6).clamp(0.0, 1.0),
                      child: Transform.scale(
                        scaleY: 1 - (p - k).abs() * 0.3,
                        child: Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(widget.items[k], style: widget.style),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
