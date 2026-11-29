import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../menu/menu_store.dart';

/// 메뉴 이름 입력칸. 안쪽 오른쪽의 "추가" 버튼(또는 키보드 완료)으로 넣는다.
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
    // 입력칸과 버튼 모두 모서리가 둥근 사각형. 버튼은 입력칸보다 조금 덜 둥글게 해 안쪽에 딱 맞게.
    const fieldRadius = 14.0, buttonRadius = 8.0;
    OutlineInputBorder outline(Color color, [double width = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(fieldRadius),
      borderSide: BorderSide(color: color, width: width),
    );
    return TextField(
      controller: _controller,
      focusNode: _focus,
      textInputAction: TextInputAction.done,
      inputFormatters: [LengthLimitingTextInputFormatter(MenuStore.maxNameLength)],
      decoration: InputDecoration(
        hintText: '먹고 싶은 메뉴를 추가해 보세요',
        contentPadding: const EdgeInsets.fromLTRB(16, 16, 8, 16),
        border: outline(scheme.outlineVariant),
        enabledBorder: outline(scheme.outlineVariant),
        focusedBorder: outline(scheme.primary, 1.5),
        suffixIcon: Padding(
          padding: const EdgeInsets.only(right: 10),
          // 추가 버튼은 입력칸의 일부로 쳐서, 눌러도 키보드가 내려갔다 올라오지 않게 한다.
          child: Center(
            widthFactor: 1,
            child: TextFieldTapRegion(
              // 글자가 있을 때만 켜진다. (꺼져 있으면 옅은 회색)
              child: ValueListenableBuilder(
                valueListenable: _controller,
                builder: (context, value, _) => FilledButton(
                  onPressed: value.text.trim().isEmpty ? null : _submit,
                  // 켜짐 · 꺼짐 색을 모두 적는다. (꺼짐만 적으면 켜짐 글자색이 기본값으로 빠짐)
                  style: FilledButton.styleFrom(
                    // 입력칸보다 확실히 낮은 작은 버튼 (높이 32)
                    minimumSize: const Size(52, 32),
                    maximumSize: const Size(double.infinity, 32),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(buttonRadius),
                    ),
                    backgroundColor: scheme.primary,
                    foregroundColor: scheme.onPrimary,
                    disabledBackgroundColor: scheme.surfaceContainerHigh,
                    disabledForegroundColor: scheme.outline,
                    textStyle: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                  ),
                  child: const Text('추가'),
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
