import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons_600.dart';

import '../../../menu/menu_store.dart';

/// 메뉴 이름 입력칸. 오른쪽 안쪽의 "추가" 버튼(또는 키보드 완료)으로 넣는다.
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
    return TextField(
      controller: _controller,
      focusNode: _focus,
      textInputAction: TextInputAction.done,
      inputFormatters: [LengthLimitingTextInputFormatter(MenuStore.maxNameLength)],
      decoration: InputDecoration(
        hintText: '메뉴 이름 (예: 김치찌개)',
        suffixIcon: Padding(
          padding: const EdgeInsets.all(6),
          // 추가 버튼은 입력칸의 일부로 쳐서, 눌러도 키보드가 내려갔다 올라오지 않게 한다.
          child: TextFieldTapRegion(
            // 글자가 있을 때만 누를 수 있다.
            child: ValueListenableBuilder(
              valueListenable: _controller,
              builder: (context, value, _) => FilledButton.icon(
                onPressed: value.text.trim().isEmpty ? null : _submit,
                icon: const Icon(LucideIcons600.plus, size: 16),
                label: const Text('추가'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 40),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  textStyle: const TextStyle(fontWeight: FontWeight.w700),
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
