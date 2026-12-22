import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../canvas/application/canvas_controller.dart';
import '../../application/studio_ui_controller.dart';

Future<void> showTextEditorDialog(BuildContext context, WidgetRef ref) async {
  final color = ref.read(studioUiProvider).selectedColor;
  final result = await showDialog<Map<String, dynamic>>(
    context: context,
    builder: (_) => _TextEditorDialog(initialColor: color),
  );

  if (result != null) {
    ref.read(canvasControllerProvider.notifier).addText(
          text: result['text'] as String,
          color: color,
          fontSize: result['size'] as double,
          isBold: result['bold'] as bool,
          isItalic: result['italic'] as bool,
        );
  }
}

class _TextEditorDialog extends StatefulWidget {
  const _TextEditorDialog({required this.initialColor});

  final Color initialColor;

  @override
  State<_TextEditorDialog> createState() => _TextEditorDialogState();
}

class _TextEditorDialogState extends State<_TextEditorDialog> {
  late final TextEditingController _controller = TextEditingController();
  bool _isBold = true;
  bool _isItalic = false;
  double _fontSize = 72;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      Navigator.of(context).pop();
      return;
    }
    Navigator.of(context).pop({
      'text': text,
      'bold': _isBold,
      'italic': _isItalic,
      'size': _fontSize,
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      title: const Text('Add Playful Text'),
      content: SizedBox(
        width: 280,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _controller,
              autofocus: true,
              textAlign: TextAlign.center,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              style: TextStyle(
                fontSize: 22,
                fontWeight: _isBold ? FontWeight.w900 : FontWeight.w500,
                fontStyle: _isItalic ? FontStyle.italic : FontStyle.normal,
                color: widget.initialColor,
              ),
              decoration: InputDecoration(
                hintText: 'Write something fun!',
                filled: true,
                fillColor: AppColors.surfaceSoft,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              alignment: WrapAlignment.center,
              children: [
                FilterChip(
                  label: const Text('Bold'),
                  selected: _isBold,
                  onSelected: (v) => setState(() => _isBold = v),
                ),
                FilterChip(
                  label: const Text('Italic'),
                  selected: _isItalic,
                  onSelected: (v) => setState(() => _isItalic = v),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Text('Size'),
                Expanded(
                  child: Slider(
                    value: _fontSize,
                    min: 36,
                    max: 128,
                    onChanged: (v) => setState(() => _fontSize = v),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _submit,
          child: const Text('Add'),
        ),
      ],
    );
  }
}
