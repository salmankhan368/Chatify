import 'package:flutter/material.dart';

class CustomTextfield extends StatelessWidget {
  final String labelText;
  final IconData? prefixIcon;
  final IconData? suffixIcon;
  final bool obsecureText;
  final String? Function(String?) validator;
  final void Function(String?) onSaved;
  const CustomTextfield({
    super.key,
    required this.labelText,
    this.prefixIcon,
    this.suffixIcon,
    required this.validator,
    required this.onSaved,
    this.obsecureText = false,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      validator: validator,
      onSaved: onSaved,

      obscureText: obsecureText,
      decoration: InputDecoration(
        prefixIcon: Icon(prefixIcon),
        suffixIcon: Icon(suffixIcon),
        labelText: labelText,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}
