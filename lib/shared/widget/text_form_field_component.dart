import 'package:flutter/material.dart';

 Widget buildTextField({
   required double width,
   required IconButton iconButton,
  required String hint,
  required IconData icon,
  required TextEditingController controller,
  bool obscureText = false,
  String? Function(String?)? validator,
  TextInputType keyboardType = TextInputType.text,
    FocusNode?  focusNode,
   void Function(String)? onFieldSubmitted,
    String? helperText
}) {
  return TextFormField(

    onFieldSubmitted: onFieldSubmitted,
    focusNode: focusNode,
    autovalidateMode:  AutovalidateMode.onUserInteraction,
    controller: controller,
    obscureText: obscureText,
    validator: validator,
    keyboardType: keyboardType,
    decoration: InputDecoration(
      helperText: helperText,
      prefixIcon: Icon(icon,color: Colors.grey,size: width*0.07,),
      hintText: hint,
      hintStyle: TextStyle(color: Colors.grey,fontSize: width*0.04,fontWeight: FontWeight.bold),
      filled: true,
      fillColor: Colors.grey[100],
      contentPadding:  EdgeInsets.symmetric(vertical: width*0.04, ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(width*0.05),
        borderSide: BorderSide.none,
      ),
      suffixIcon:  iconButton ,

    ),
  );
}
bool isStrongPassword(String password) {
  final regex = RegExp(r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[!@#\$&*~_-]).{6,}$');
  return regex.hasMatch(password);
}
