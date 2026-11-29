import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../menu/menu_store.dart';

/// 메뉴 이름 입력칸과 옆의 "추가" 버튼. 키보드 완료로도 넣을 수 있다.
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
    const radius = 14.0;
    // 입력칸(테마의 흰 배경 + 테두리)과 버튼을 나란히, 같은 높이 · 같은 둥근 모서리로.
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              focusNode: _focus,
              textInputAction: TextInputAction.done,
              inputFormatters: [LengthLimitingTextInputFormatter(MenuStore.maxNameLength)],
              decoration: const InputDecoration(hintText: '먹고 싶은 메뉴를 입력해 주세요'),
              onSubmitted: (_) => _submit(),
              // 입력칸 밖(빈 공간 등)을 누르면 키보드를 내린다.
              onTapOutside: (_) => _focus.unfocus(),
            ),
          ),
          // 추가 버튼은 입력칸의 일부로 쳐서, 눌러도 키보드가 내려갔다 올라오지 않게 한다.
          TextFieldTapRegion(
            // 글자가 있을 때만 켜진다. (꺼져 있으면 옅은 회색)
            child: ValueListenableBuilder(
              valueListenable: _controller,
              builder: (context, value, _) => FilledButton(
                onPressed: value.text.trim().isEmpty ? null : _submit,
                // 켜짐 · 꺼짐 색을 모두 적는다. (꺼짐만 적으면 켜짐 글자색이 기본값으로 빠짐)
                style: FilledButton.styleFrom(
                  minimumSize: const Size(72, 0),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius)),
                  backgroundColor: scheme.primary,
                  foregroundColor: scheme.onPrimary,
                  disabledBackgroundColor: scheme.surfaceContainerHigh,
                  disabledForegroundColor: scheme.outline,
                  textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                child: const Text('추가'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
