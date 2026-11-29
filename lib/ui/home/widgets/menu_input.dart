import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../menu/menu_store.dart';

/// 메뉴 이름 입력칸 + 추가 버튼. 추가한 뒤에도 입력칸에 머물러 여러 개를 이어서 넣을 수 있다.
class MenuInput extends StatefulWidget {
  const MenuInput({super.key, required this.onSubmit});

  /// 넣은 결과를 돌려주면, 추가됐을 때만 입력칸을 비운다.
  final AddResult Function(String name) onSubmit;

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
    if (widget.onSubmit(_controller.text) == AddResult.added) _controller.clear();
    _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 8,
      children: [
        Expanded(
          child: TextField(
            controller: _controller,
            focusNode: _focus,
            textInputAction: TextInputAction.done,
            inputFormatters: [LengthLimitingTextInputFormatter(MenuStore.maxNameLength)],
            decoration: const InputDecoration(hintText: '메뉴 이름 (예: 김치찌개)'),
            onSubmitted: (_) => _submit(),
            // 입력칸 밖(빈 공간 등)을 누르면 키보드를 내린다.
            onTapOutside: (_) => _focus.unfocus(),
          ),
        ),
        // 추가 버튼은 입력칸의 일부로 쳐서, 눌러도 키보드가 내려갔다 올라오지 않게 한다.
        TextFieldTapRegion(
          child: IconButton.filled(
            tooltip: '추가',
            onPressed: _submit,
            icon: const Icon(Icons.add_rounded),
            style: IconButton.styleFrom(minimumSize: const Size(52, 52)),
          ),
        ),
      ],
    );
  }
}
