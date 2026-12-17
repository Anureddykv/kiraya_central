import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';

class OtpInputField extends StatefulWidget {
  const OtpInputField({
    super.key,
    required this.onChanged,
    this.hasError = false,
    this.code,
    this.enabled = true,
  });

  final ValueChanged<String> onChanged;
  final bool hasError;
  final String? code;
  final bool enabled;

  @override
  State<OtpInputField> createState() => _OtpInputFieldState();
}

class _OtpInputFieldState extends State<OtpInputField> {
  final _controllers = List.generate(6, (_) => TextEditingController());
  final _nodes = List.generate(6, (_) => FocusNode());

  @override
  void initState() {
    super.initState();
    if (widget.code != null && widget.code!.isNotEmpty) {
      _syncCodeWithControllers(widget.code!);
    }
  }

  @override
  void didUpdateWidget(covariant OtpInputField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.code != oldWidget.code) {
      final currentText = _controllers.map((c) => c.text).join();
      if (widget.code != currentText) {
        _syncCodeWithControllers(widget.code ?? '');
      }
    }
  }

  void _syncCodeWithControllers(String code) {
    final digits = code.replaceAll(RegExp(r'\D'), '');
    for (int i = 0; i < 6; i++) {
      final char = i < digits.length ? digits[i] : '';
      if (_controllers[i].text != char) {
        _controllers[i].text = char;
      }
    }
    if (digits.isEmpty && mounted) {
      _nodes[0].requestFocus();
    }
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    for (final n in _nodes) {
      n.dispose();
    }
    super.dispose();
  }

  void _emit() {
    widget.onChanged(_controllers.map((c) => c.text).join());
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const count = 6;
        const preferredBoxWidth = 48.0;
        const preferredGap = 12.0;
        final availableWidth = constraints.maxWidth;
        final preferredTotalWidth =
            count * preferredBoxWidth + (count - 1) * preferredGap;
        final gap = availableWidth >= preferredTotalWidth
            ? preferredGap
            : (availableWidth * 0.028).clamp(4.0, preferredGap);
        final boxWidth =
            ((availableWidth - gap * (count - 1)) / count).clamp(28.0, preferredBoxWidth);

        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(count, (i) {
            return Padding(
              padding: EdgeInsets.only(right: i == count - 1 ? 0 : gap),
              child: SizedBox(
                width: boxWidth,
                height: 56,
                child: KeyboardListener(
                  focusNode: FocusNode(),
                  onKeyEvent: (event) {
                    if (event is KeyDownEvent &&
                        event.logicalKey == LogicalKeyboardKey.backspace &&
                        _controllers[i].text.isEmpty &&
                        i > 0) {
                      _nodes[i - 1].requestFocus();
                    }
                  },
                  child: TextField(
                    controller: _controllers[i],
                    focusNode: _nodes[i],
                    enabled: widget.enabled,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.h1.copyWith(fontSize: 20, height: 1),
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      LengthLimitingTextInputFormatter(1),
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    onChanged: (value) {
                      if (value.isNotEmpty && i < count - 1) {
                        _nodes[i + 1].requestFocus();
                      }
                      _emit();
                    },
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: AppColors.surface,
                      contentPadding: EdgeInsets.zero,
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        borderSide: BorderSide(
                          color: widget.hasError
                              ? AppColors.error
                              : AppColors.focusBorder,
                          width: 2,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        borderSide: BorderSide(
                          color: widget.hasError
                              ? AppColors.error
                              : AppColors.focusBorder,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}
