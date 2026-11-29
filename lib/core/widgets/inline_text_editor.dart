import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons_600.dart';

/// 글자를 그 자리에서 고치는 입력칸. (별도 창 없이 목록 줄이 그대로 입력칸으로 바뀔 때 쓴다)
///
/// - 열리면 기존 글이 전체 선택된 채로 키보드가 올라온다
/// - 저장: 키보드 완료 · ✓ 버튼 · 입력칸 밖 누르기
/// - 취소: ✕ 버튼 (입력칸 밖을 눌렀는데 저장이 거절되면 취소로 본다)
/// - [onSubmit]이 오류 문구를 돌려주면 닫지 않고 입력칸 아래에 보여 준다. null이면 저장 성공.
class InlineTextEditor extends StatefulWidget {
  const InlineTextEditor({
    super.key,
    required this.initial,
    required this.onSubmit,
    required this.onCancel,
    this.maxLength,
  });

  final String initial;
  final String? Function(String text) onSubmit;
  final VoidCallback onCancel;
  final int? maxLength;

  @override
  State<InlineTextEditor> createState() => _InlineTextEditorState();
}

class _InlineTextEditorState extends State<InlineTextEditor> {
  late final _controller = TextEditingController(text: widget.initial)
    ..selection = TextSelection(baseOffset: 0, extentOffset: widget.initial.length);
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final error = widget.onSubmit(_controller.text);
    if (error != null && mounted) setState(() => _error = error);
  }

  void _saveOrCancel() {
    if (widget.onSubmit(_controller.text) != null) widget.onCancel();
  }

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return TextField(
      controller: _controller,
      autofocus: true,
      textInputAction: TextInputAction.done,
      inputFormatters: [
        if (widget.maxLength != null) LengthLimitingTextInputFormatter(widget.maxLength),
      ],
      decoration: InputDecoration(
        isDense: true,
        errorText: _error,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        // ✓ · ✕ 버튼은 입력칸의 일부로 쳐서 "밖을 누름"으로 처리되지 않게 한다.
        suffixIcon: TextFieldTapRegion(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: '저장',
                visualDensity: VisualDensity.compact,
                onPressed: _save,
                icon: Icon(
                  LucideIcons600.check,
                  size: 18,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              IconButton(
                tooltip: '취소',
                visualDensity: VisualDensity.compact,
                onPressed: widget.onCancel,
                icon: Icon(LucideIcons600.x, size: 18, color: muted),
              ),
            ],
          ),
        ),
      ),
      onChanged: (_) {
        if (_error != null) setState(() => _error = null);
      },
      onSubmitted: (_) => _save(),
      onTapOutside: (_) => _saveOrCancel(),
    );
  }
}
