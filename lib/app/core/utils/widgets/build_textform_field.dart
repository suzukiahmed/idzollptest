import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:idzo_lite/app/core/utils/app_colors.dart';

class BuildTextFormField extends StatelessWidget {
  final TextEditingController? controller;
  final String hintText;
  final Function(String) onChanged;
  final Color color;
  final double width;
  final double? height;
  final EdgeInsetsGeometry? padding;
  final Decoration? customDecoration;
  final TextInputType keyboardType;
  final Widget? suffixIcon;
  final Widget? prefixIcon;
  final bool obscureText;
  final FocusNode? focusNode;
  final TextCapitalization textCapitalization;
  final String? labelText;
  final bool autofocus;
  final String? errorText;
  final int? maxLines;
  final String? Function(String?)? validator;
  final bool readOnly;
  final List<TextInputFormatter>? inputFormatters;

  const BuildTextFormField({
    super.key,
    this.inputFormatters,
    this.readOnly = false,
    this.controller,
    required this.hintText,
    required this.onChanged,
    this.color = Colors.transparent,
    this.width = 200,
    this.height,
    this.padding,
    this.customDecoration,
    this.keyboardType = TextInputType.text,
    this.suffixIcon,
    this.prefixIcon,
    this.obscureText = false,
    this.focusNode,
    this.textCapitalization = TextCapitalization.none,
    this.labelText,
    this.autofocus = false,
    this.errorText,
    this.maxLines = 1,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: customDecoration ??
          BoxDecoration(
            color: const Color(0xFFF5F5F5),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color:
                  errorText != null ? AppColors.red100 : AppColors.borderGrey,
              width: errorText != null ? 1.5 : 1.0,
            ),
          ),
      child: TextFormField(
        inputFormatters: inputFormatters,
        controller: controller,
        validator: validator,
        keyboardType: keyboardType,
        obscureText: obscureText,
        readOnly: readOnly,
        focusNode: focusNode,
        maxLines: maxLines,
        textCapitalization: textCapitalization,
        autofocus: autofocus,
        onChanged: onChanged,
        textAlignVertical: TextAlignVertical.center,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w400,
          color: AppColors.blackText,
        ),
        decoration: InputDecoration(
          labelText: labelText,
          labelStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: AppColors.grey40,
          ),
          hintText: hintText,
          prefixIcon: prefixIcon,
          suffixIcon: suffixIcon,
          errorText: errorText,
          errorStyle: const TextStyle(
            fontSize: 12,
            color: AppColors.red100,
          ),
          hintStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w400,
            color: AppColors.grey40,
          ),
          border: InputBorder.none,
          isDense: true,
          // contentPadding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }
}
