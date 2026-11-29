import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// 글 한 줄을 입력받는 창.
///
/// [onSubmit]이 오류 문구를 돌려주면 창을 닫지 않고 입력칸 아래에 보여 주고,
/// null을 돌려주면(성공) 창을 닫는다. 엔터로도 저장된다.
Future<void> showTextInputDialog(
  BuildContext context, {
  required String title,
  required String? Function(String text) onSubmit,
  String initial = '',
  String? hint,
  int? maxLength,
  String confirmLabel = '저장',
}) {
  return showDialog<void>(
    context: context,
    builder: (_) => _TextInputDialog(
      title: title,
      onSubmit: onSubmit,
      initial: initial,
      hint: hint,
      maxLength: maxLength,
      confirmLabel: confirmLabel,
    ),
  );
}

class _TextInputDialog extends StatefulWidget {
  const _TextInputDialog({
    required this.title,
    required this.onSubmit,
    required this.initial,
    required this.hint,
    required this.maxLength,
    required this.confirmLabel,
  });

  final String title;
  final String? Function(String text) onSubmit;
  final String initial;
  final String? hint;
  final int? maxLength;
  final String confirmLabel;

  @override
  State<_TextInputDialog> createState() => _TextInputDialogState();
}

class _TextInputDialogState extends State<_TextInputDialog> {
  // 처음 열 때 글 전체를 선택해 두어 바로 새로 칠 수도, 끝만 고칠 수도 있게 한다.
  late final _controller = TextEditingController(text: widget.initial)
    ..selection = TextSelection(baseOffset: 0, extentOffset: widget.initial.length);
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final error = widget.onSubmit(_controller.text);
    if (error == null) {
      Navigator.pop(context);
    } else {
      setState(() => _error = error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textInputAction: TextInputAction.done,
        inputFormatters: [
          if (widget.maxLength != null) LengthLimitingTextInputFormatter(widget.maxLength),
        ],
        decoration: InputDecoration(hintText: widget.hint, errorText: _error),
        // 다시 입력하면 오류 문구를 지운다.
        onChanged: (_) {
          if (_error != null) setState(() => _error = null);
        },
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('취소')),
        FilledButton(onPressed: _submit, child: Text(widget.confirmLabel)),
      ],
    );
  }
}
