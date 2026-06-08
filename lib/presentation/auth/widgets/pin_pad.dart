import 'package:flutter/material.dart';

/// The 4x3 numeric keypad (Task 1). Built with zero external packages — each
/// key is an [AnimatedContainer] that animates its fill + scale on press.
class PinPad extends StatelessWidget {
  const PinPad({
    super.key,
    required this.onDigit,
    required this.onBackspace,
  });

  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;

  @override
  Widget build(BuildContext context) {
    // 12 cells: 1-9, blank, 0, backspace.
    const labels = <String>[
      '1', '2', '3', '4', '5', '6', '7', '8', '9', '', '0', '⌫',
    ];

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 320),
      child: GridView.count(
        crossAxisCount: 3,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        children: [
          for (final label in labels)
            if (label.isEmpty)
              const SizedBox.shrink()
            else
              _PinKey(
                label: label,
                isBackspace: label == '⌫',
                onTap: () => label == '⌫'
                    ? onBackspace()
                    : onDigit(label),
              ),
        ],
      ),
    );
  }
}

class _PinKey extends StatefulWidget {
  const _PinKey({
    required this.label,
    required this.onTap,
    required this.isBackspace,
  });

  final String label;
  final VoidCallback onTap;
  final bool isBackspace;

  @override
  State<_PinKey> createState() => _PinKeyState();
}

class _PinKeyState extends State<_PinKey> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTapDown: (_) => _setPressed(true),
      onTapUp: (_) => _setPressed(false),
      onTapCancel: () => _setPressed(false),
      onTap: widget.onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        transformAlignment: Alignment.center,
        transform: Matrix4.identity()
          ..scaleByDouble(
            _pressed ? 0.92 : 1.0,
            _pressed ? 0.92 : 1.0,
            1.0,
            1.0,
          ),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: _pressed
              ? scheme.primary.withValues(alpha: 0.18)
              : scheme.surfaceContainerHighest.withValues(alpha: 0.4),
          border: Border.all(
            color: _pressed ? scheme.primary : scheme.outlineVariant,
            width: _pressed ? 2 : 1,
          ),
        ),
        alignment: Alignment.center,
        child: widget.isBackspace
            ? Icon(Icons.backspace_outlined, color: scheme.onSurface, size: 24)
            : Text(
                widget.label,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w500,
                  color: scheme.onSurface,
                ),
              ),
      ),
    );
  }
}
