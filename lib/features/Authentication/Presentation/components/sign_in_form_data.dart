import 'package:flutter/cupertino.dart';

class SignInFormData {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final FocusNode emailNode =FocusNode();
  final FocusNode passwordNode =FocusNode();



  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    emailNode.dispose();
    passwordNode.dispose();
  }
  void clear() {
    emailController.clear();
    passwordController.clear();
  }


}