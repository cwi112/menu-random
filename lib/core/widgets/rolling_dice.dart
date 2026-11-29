import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// 정육면체 주사위. [rolling]이 false → true로 바뀔 때마다 앞뒤·옆으로 데굴데굴 굴러
/// [duration] 동안 점점 느려지다가 무작위 면에서 멈춘다.
///
/// 그림 한 장을 돌리면 평면 회전만 되므로, 여섯 면을 각각 3D로 배치해 그린다.
class RollingDice extends StatefulWidget {
  const RollingDice({
    super.key,
    required this.rolling,
    required this.duration,
    this.size = 28,
    this.turns = 3,
  });

  final bool rolling;
  final Duration duration;
  final double size;

  /// 한 번 굴 때 가로축 기준 바퀴 수 (세로축은 그보다 조금 적게 돈다).
  final double turns;

  @override
  State<RollingDice> createState() => _RollingDiceState();
}

class _RollingDiceState extends State<RollingDice> with SingleTickerProviderStateMixin {
  // 멈춰 있을 때는 한 면이 정면을 보게 한다. (굴러서 멈출 때도 90° 단위로 끝나 늘 정면)
  static const double _restX = 0;
  static const double _restY = 0;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  late final Animation<double> _t = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutCubic,
  );
  final _random = Random();

  double _fromX = _restX, _fromY = _restY;
  double _toX = _restX, _toY = _restY;

  @override
  void didUpdateWidget(RollingDice old) {
    super.didUpdateWidget(old);
    if (widget.rolling && !old.rolling) _roll();
  }

  void _roll() {
    const quarter = pi / 2;
    _fromX = _toX % (2 * pi);
    _fromY = _toY % (2 * pi);
    // 여러 바퀴 + 무작위 90° 몇 번 → 멈추는 면이 매번 달라진다.
    _toX = _fromX + widget.turns * 2 * pi + quarter * _random.nextInt(4);
    _toY = _fromY + (widget.turns - 1) * 2 * pi + quarter * _random.nextInt(4);
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _t,
      builder: (context, _) {
        final rx = _fromX + (_toX - _fromX) * _t.value;
        final ry = _fromY + (_toY - _fromY) * _t.value;
        return SizedBox.square(
          dimension: widget.size,
          child: _Cube(size: widget.size * 0.78, rx: rx, ry: ry),
        );
      },
    );
  }
}

/// 여섯 면 중 보는 쪽을 향한 면만 그린다. (볼록한 정육면체라 겹치는 순서 걱정이 없다)
class _Cube extends StatelessWidget {
  const _Cube({required this.size, required this.rx, required this.ry});

  final double size;
  final double rx, ry;

  @override
  Widget build(BuildContext context) {
    final h = size / 2;
    final cube = Matrix4.identity()
      ..setEntry(3, 2, 0.002) // 원근감
      ..rotateX(rx)
      ..rotateY(ry);

    // (점 개수, 면을 제자리로 옮기는 변환, 바깥쪽 방향)
    final faces = <(int, Matrix4, (double, double, double))>[
      (1, Matrix4.translationValues(0, 0, -h), (0, 0, -1)),
      (6, Matrix4.translationValues(0, 0, h)..rotateY(pi), (0, 0, 1)),
      (3, Matrix4.translationValues(h, 0, 0)..rotateY(-pi / 2), (1, 0, 0)),
      (4, Matrix4.translationValues(-h, 0, 0)..rotateY(pi / 2), (-1, 0, 0)),
      (2, Matrix4.translationValues(0, -h, 0)..rotateX(-pi / 2), (0, -1, 0)),
      (5, Matrix4.translationValues(0, h, 0)..rotateX(pi / 2), (0, 1, 0)),
    ];

    return Stack(
      alignment: Alignment.center,
      children: [
        for (final (pips, place, normal) in faces)
          if (_facing(normal) case final light when light > 0.01) // 옆면이 선처럼 비치지 않게 거의 안 보이는 면은 뺀다
            Transform(
              alignment: Alignment.center,
              transform: cube.multiplied(place),
              child: _Face(size: size, pips: pips, light: light),
            ),
      ],
    );
  }

  /// 면이 보는 사람 쪽을 얼마나 향하는지 (0 이하면 안 보임). 세로축 → 가로축 순으로 돌린다.
  double _facing((double, double, double) n) {
    final (x, y, z) = n;
    final z1 = -x * sin(ry) + z * cos(ry); // rotateY 뒤의 z
    final z2 = y * sin(rx) + z1 * cos(rx); // rotateX 뒤의 z
    return -z2; // 보는 사람은 -z 쪽에 있다
  }
}

class _Face extends StatelessWidget {
  const _Face({required this.size, required this.pips, required this.light});

  final double size;
  final int pips;

  /// 1이면 정면, 0에 가까울수록 비스듬해 어둡게.
  final double light;

  // 3x3 칸 중 점이 찍히는 자리 (0~8, 왼쪽 위부터)
  static const _layout = {
    1: [4],
    2: [2, 6],
    3: [2, 4, 6],
    4: [0, 2, 6, 8],
    5: [0, 2, 4, 6, 8],
    6: [0, 2, 3, 5, 6, 8],
  };

  @override
  Widget build(BuildContext context) {
    final pip = size * 0.2;
    final shade = Color.lerp(const Color(0xFFB9B4C9), Colors.white, light)!;
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.12),
      decoration: BoxDecoration(
        color: shade,
        borderRadius: BorderRadius.circular(size * 0.22),
        border: Border.all(color: const Color(0x33000000), width: size * 0.03),
      ),
      child: GridView.count(
        crossAxisCount: 3,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        children: [
          for (var i = 0; i < 9; i++)
            Center(
              child: _layout[pips]!.contains(i)
                  ? Container(
                      width: pip,
                      height: pip,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: pips == 1 ? const Color(0xFFE53950) : const Color(0xFF3D2C5A),
                      ),
                    )
                  : null,
            ),
        ],
      ),
    );
  }
}
