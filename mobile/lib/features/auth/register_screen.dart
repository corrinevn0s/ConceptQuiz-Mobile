import 'package:flutter/material.dart';

import 'auth_form.dart';

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key, this.initialEmail = ''});

  final String initialEmail;

  @override
  Widget build(BuildContext context) {
    return AuthForm(
      title: 'Регистрация',
      submitLabel: 'Зарегистрироваться',
      alternateLabel: 'Уже есть аккаунт? Войти',
      initialEmail: initialEmail,
      isRegistration: true,
      onAlternate: (email) async {
        Navigator.of(context).pop(email);
        return null;
      },
    );
  }
}
