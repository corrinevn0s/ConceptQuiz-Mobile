import 'package:flutter/material.dart';

import 'auth_form.dart';
import 'register_screen.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthForm(
      title: 'Вход',
      submitLabel: 'Войти',
      alternateLabel: 'Создать аккаунт',
      onAlternate: (email) => Navigator.of(context).push<String>(
        MaterialPageRoute<String>(
          builder: (_) => RegisterScreen(initialEmail: email),
        ),
      ),
    );
  }
}
