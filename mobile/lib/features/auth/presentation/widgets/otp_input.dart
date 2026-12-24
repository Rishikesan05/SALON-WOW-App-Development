import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';

/// Demo verification code. The backend has no SMS/OTP provider yet, so the
/// app checks codes locally until one is integrated.
const String kDemoOtpCode = '123456';

/// Six-box one-time-code input. A single invisible [TextField] captures the
/// digits (so paste / autofill keep working) while six boxes render them.
class OtpInput extends StatefulWidget {
  final TextEditingController controller;
  final bool hasError;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onCompleted;
  final int length;

  const OtpInput({
    super.key,
    required this.controller,
    this.hasError = false,
    this.onChanged,
    this.onCompleted,
    this.length = 6,
  });

  @override
  State<OtpInput> createState() => _OtpInputState();
}

class _OtpInputState extends State<OtpInput> {
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onTextChanged);
    _focusNode.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onTextChanged);
    _focusNode.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    setState(() {});
    final text = widget.controller.text;
    widget.onChanged?.call(text);
    if (text.length == widget.length) widget.onCompleted?.call(text);
  }

  @override
  Widget build(BuildContext context) {
    final text = widget.controller.text;
    return SizedBox(
      height: 56,
      child: Stack(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(widget.length, (i) {
              final hasDigit = i < text.length;
              final isActive = _focusNode.hasFocus &&
                  i == (text.length >= widget.length ? widget.length - 1 : text.length);
              return _OtpBox(
                digit: hasDigit ? text[i] : null,
                active: isActive,
                hasError: widget.hasError,
              );
            }),
          ),
          Positioned.fill(
            child: Opacity(
              opacity: 0,
              child: TextField(
                key: const Key('otp_hidden_field'),
                controller: widget.controller,
                focusNode: _focusNode,
                autofocus: true,
                keyboardType: TextInputType.number,
                maxLength: widget.length,
                showCursor: false,
                enableInteractiveSelection: false,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  counterText: '',
                  border: InputBorder.none,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OtpBox extends StatelessWidget {
  final String? digit;
  final bool active;
  final bool hasError;

  const _OtpBox({this.digit, required this.active, required this.hasError});

  @override
  Widget build(BuildContext context) {
    final Color borderColor = hasError
        ? AppColors.errorMaterial
        : active
            ? AppColors.pureBlack
            : AppColors.divider;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      width: 46,
      height: 56,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: hasError ? const Color(0xFFFFF4F4) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: active || hasError ? 1.5 : 1),
      ),
      child: Text(
        digit ?? '·',
        style: GoogleFonts.plusJakartaSans(
          fontSize: digit == null ? 20 : 22,
          fontWeight: FontWeight.w600,
          color: digit == null
              ? AppColors.dotGray
              : hasError
                  ? AppColors.errorMaterial
                  : AppColors.textPrimary,
        ),
      ),
    );
  }
}
