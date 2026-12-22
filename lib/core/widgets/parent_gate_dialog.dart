import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';

/// Child-safe parent gate dialog (math challenge) with an embedded touch keypad.
///
/// Avoids soft-keyboard IME race conditions and viewport resize overflows on
/// mobile devices while providing instant touch input for parents.
Future<bool> showParentGateDialog(BuildContext context) async {
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: true,
    builder: (_) => const _ParentGateDialog(),
  );
  return result ?? false;
}

class _ParentGateDialog extends StatefulWidget {
  const _ParentGateDialog();

  @override
  State<_ParentGateDialog> createState() => _ParentGateDialogState();
}

class _ParentGateDialogState extends State<_ParentGateDialog> {
  late final int _a;
  late final int _b;
  String _typed = '';
  bool _wrongShake = false;

  @override
  void initState() {
    super.initState();
    final rng = Random();
    _a = 11 + rng.nextInt(9);
    _b = 4 + rng.nextInt(7);
  }

  int get _answer => _a + _b;

  void _appendDigit(String digit) {
    if (_typed.length >= 3) return;
    setState(() {
      _wrongShake = false;
      _typed += digit;
    });
  }

  void _backspace() {
    if (_typed.isEmpty) return;
    setState(() {
      _wrongShake = false;
      _typed = _typed.substring(0, _typed.length - 1);
    });
  }

  void _submit() {
    final parsed = int.tryParse(_typed);
    if (parsed == _answer) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _wrongShake = true;
        _typed = '';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      title: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.lock_rounded, color: AppColors.lavender, size: 26),
          SizedBox(width: 10),
          Flexible(child: Text('Grown-Ups Only')),
        ],
      ),
      content: SizedBox(
        width: 280,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Solve this quick math question to open Settings:',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              decoration: BoxDecoration(
                color: _wrongShake
                    ? AppColors.error.withValues(alpha: 0.12)
                    : AppColors.surfaceSoft,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: _wrongShake ? AppColors.error : AppColors.outline,
                ),
              ),
              child: Text(
                '$_a + $_b = ${_typed.isEmpty ? "?" : _typed}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            if (_wrongShake)
              const Padding(
                padding: EdgeInsets.only(top: 6),
                child: Text(
                  'Try again!',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.error,
                  ),
                ),
              ),
            const SizedBox(height: 14),
            for (final row in const [
              ['1', '2', '3'],
              ['4', '5', '6'],
              ['7', '8', '9'],
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: row
                      .map(
                        (d) => _KeyButton(
                          label: d,
                          onTap: () => _appendDigit(d),
                        ),
                      )
                      .toList(),
                ),
              ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _KeyButton(
                  icon: Icons.backspace_outlined,
                  onTap: _backspace,
                ),
                _KeyButton(
                  label: '0',
                  onTap: () => _appendDigit('0'),
                ),
                _KeyButton(
                  icon: Icons.check_rounded,
                  accentColor: AppColors.success,
                  onTap: _submit,
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _submit,
          child: const Text('Unlock'),
        ),
      ],
    );
  }
}

class _KeyButton extends StatelessWidget {
  const _KeyButton({
    this.label,
    this.icon,
    this.accentColor,
    required this.onTap,
  });

  final String? label;
  final IconData? icon;
  final Color? accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bg = accentColor ?? AppColors.surfaceSoft;
    final fg = accentColor != null ? Colors.white : AppColors.textPrimary;
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: SizedBox(
          width: 72,
          height: 46,
          child: Center(
            child: icon != null
                ? Icon(icon, color: fg, size: 22)
                : Text(
                    label ?? '',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: fg,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
