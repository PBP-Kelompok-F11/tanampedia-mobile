import 'package:material_ui/material_ui.dart';
import 'package:tanampedia/core/themes/base_colors.dart';

class AuthTextField extends StatelessWidget {
  const AuthTextField({
    required this.controller,
    required this.label,
    super.key,
    this.obscureText = false,
    this.keyboardType,
    this.validator,
    this.errorText,
    this.prefixIcon,
  });

  final TextEditingController controller;
  final String label;
  final bool obscureText;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final String? errorText;
  final IconData? prefixIcon;

  OutlineInputBorder _border(Color color) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: color),
    );
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      validator: validator,
      style: const TextStyle(color: BaseColors.textPrimary),
      decoration: InputDecoration(
        labelText: label,
        errorText: errorText,
        prefixIcon: prefixIcon == null
            ? null
            : Icon(prefixIcon, color: BaseColors.textSecondary),
        filled: true,
        fillColor: BaseColors.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        border: _border(BaseColors.border),
        enabledBorder: _border(BaseColors.border),
        focusedBorder: _border(BaseColors.primary),
        errorBorder: _border(BaseColors.error),
        focusedErrorBorder: _border(BaseColors.error),
      ),
    );
  }
}
