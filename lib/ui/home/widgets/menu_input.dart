import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons_600.dart';

import '../../../menu/menu_store.dart';

/// 알약 모양 메뉴 이름 입력칸. 안쪽 오른쪽의 동그란 + 버튼(또는 키보드 완료)으로 넣는다.
/// 추가한 뒤에도 입력칸에 머물러 여러 개를 이어서 넣을 수 있다.
class MenuInput extends StatefulWidget {
  const MenuInput({super.key, required this.onSubmit});

  /// 넣은 결과를 돌려주면, 추가됐을 때만 입력칸을 비운다.
  final NameResult Function(String name) onSubmit;

  @override
  State<MenuInput> createState() => _MenuInputState();
}

class _MenuInputState extends State<MenuInput> {
  final _controller = TextEditingController();
  final _focus = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _submit() {
    if (widget.onSubmit(_controller.text) == NameResult.ok) _controller.clear();
    _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // 양끝이 둥근 알약 모양 입력칸 (테마의 기본 입력칸보다 더 둥글게)
    OutlineInputBorder pill(Color color, [double width = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(999),
      borderSide: BorderSide(color: color, width: width),
    );
    return TextField(
      controller: _controller,
      focusNode: _focus,
      textInputAction: TextInputAction.done,
      inputFormatters: [LengthLimitingTextInputFormatter(MenuStore.maxNameLength)],
      decoration: InputDecoration(
        hintText: '먹고 싶은 메뉴를 추가해 보세요',
        contentPadding: const EdgeInsets.fromLTRB(22, 16, 8, 16),
        border: pill(scheme.outlineVariant),
        enabledBorder: pill(scheme.outlineVariant),
        focusedBorder: pill(scheme.primary, 1.5),
        // 버튼이 입력칸 높이에 맞춰 늘어나지 않고 동그란 모양을 유지하게
        suffixIconConstraints: const BoxConstraints.tightFor(width: 52, height: 48),
        suffixIcon: Padding(
          padding: const EdgeInsets.only(right: 6),
          // 추가 버튼은 입력칸의 일부로 쳐서, 눌러도 키보드가 내려갔다 올라오지 않게 한다.
          child: Center(
            // 가운데에 두어 버튼이 40×40 원을 유지 (부모 칸에 맞춰 늘어나지 않게)
            child: TextFieldTapRegion(
              // 글자가 있을 때만 켜진다. (꺼져 있으면 옅은 회색 원)
              child: ValueListenableBuilder(
                valueListenable: _controller,
                builder: (context, value, _) => IconButton.filled(
                  tooltip: '추가',
                  onPressed: value.text.trim().isEmpty ? null : _submit,
                  icon: const Icon(LucideIcons600.plus, size: 20),
                  // 켜짐 · 꺼짐 색을 모두 적는다. (꺼짐만 적으면 켜짐 글자색이 기본값(어두운색)으로 빠짐)
                  style: IconButton.styleFrom(
                    fixedSize: const Size.square(40),
                    minimumSize: const Size.square(40),
                    maximumSize: const Size.square(40),
                    padding: EdgeInsets.zero,
                    backgroundColor: scheme.primary,
                    foregroundColor: scheme.onPrimary,
                    disabledBackgroundColor: scheme.surfaceContainerHigh,
                    disabledForegroundColor: scheme.outline,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      onSubmitted: (_) => _submit(),
      // 입력칸 밖(빈 공간 등)을 누르면 키보드를 내린다.
      onTapOutside: (_) => _focus.unfocus(),
    );
  }
}
