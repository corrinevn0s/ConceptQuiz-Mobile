import 'package:flutter/material.dart';

import '../../core/utils/validators.dart';
import '../map/learning_widgets.dart';

class AuthForm extends StatefulWidget {
  const AuthForm({
    super.key,
    required this.title,
    required this.submitLabel,
    required this.alternateLabel,
    required this.onAlternate,
    this.initialEmail = '',
    this.isRegistration = false,
  });

  final String title;
  final String submitLabel;
  final String alternateLabel;
  final Future<String?> Function(String email) onAlternate;
  final String initialEmail;
  final bool isRegistration;

  @override
  State<AuthForm> createState() => _AuthFormState();
}

class _AuthFormState extends State<AuthForm> {
  final _form = GlobalKey<FormState>();
  final _password = TextEditingController();
  late final _email = TextEditingController(text: widget.initialEmail);
  bool _submitted = false;
  bool _isValid = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    final isValid = _form.currentState!.validate();
    if (isValid) FocusScope.of(context).unfocus();
    setState(() {
      _submitted = true;
      _isValid = isValid;
    });
  }

  Future<void> _openAlternate() async {
    FocusScope.of(context).unfocus();
    final email = await widget.onAlternate(_email.text.trim());
    if (mounted && email != null) {
      _email.text = email;
    }
  }

  String? _validateConfirmation(String? value) {
    if (value == null || value.isEmpty) return 'Повторите пароль';
    if (value != _password.text) return 'Пароли не совпадают';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final brightness = MediaQuery.platformBrightnessOf(context);
    final theme = Theme.of(context);
    if (brightness == theme.brightness) return _buildScreen(context);

    return Theme(
      data: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF00C4BB),
          brightness: brightness,
        ),
      ),
      child: Builder(builder: _buildScreen),
    );
  }

  Widget _buildScreen(BuildContext context) {
    final colors = LearningColors.of(context);

    return LearningScaffold(
      title: widget.title,
      body: CustomScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
            sliver: SliverList.list(
              children: [
                Center(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.accentSurface,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: SizedBox.square(
                      dimension: 68,
                      child: Center(
                        child: Image.asset(
                          'assets/images/concept_quiz_logo.png',
                          width: 40,
                          height: 30,
                          fit: BoxFit.contain,
                          excludeFromSemantics: true,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Concept Quiz',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: colors.text,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 24),
                _buildFields(colors),
              ],
            ),
          ),
          SliverFillRemaining(
            hasScrollBody: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_isValid)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Semantics(
                        liveRegion: true,
                        child: Text(
                          'Данные проверены. Отправка на сервер пока недоступна.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: colors.secondary),
                        ),
                      ),
                    ),
                  LearningButton(label: widget.submitLabel, onPressed: _submit),
                  const SizedBox(height: 8),
                  LearningButton(
                    label: widget.alternateLabel,
                    onPressed: _openAlternate,
                    secondary: true,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFields(LearningColors colors) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.border),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _form,
          autovalidateMode: _submitted
              ? AutovalidateMode.onUserInteraction
              : AutovalidateMode.disabled,
          onChanged: () {
            if (_isValid) setState(() => _isValid = false);
          },
          child: Column(
            children: [
              TextFormField(
                controller: _email,
                decoration: _fieldDecoration(colors, 'Электронная почта'),
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autocorrect: false,
                enableSuggestions: false,
                validator: validateEmail,
              ),
              const SizedBox(height: 16),
              _PasswordField(
                label: 'Пароль',
                controller: _password,
                validator: validatePassword,
                onSubmit: widget.isRegistration ? null : _submit,
                helperText: widget.isRegistration
                    ? 'От 8 до 128 символов'
                    : null,
              ),
              if (widget.isRegistration) ...[
                const SizedBox(height: 16),
                _PasswordField(
                  label: 'Подтверждение пароля',
                  validator: _validateConfirmation,
                  onSubmit: _submit,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

InputDecoration _fieldDecoration(LearningColors colors, String label) {
  final border = OutlineInputBorder(borderRadius: BorderRadius.circular(14));
  return InputDecoration(
    labelText: label,
    labelStyle: TextStyle(color: colors.secondary),
    filled: true,
    fillColor: colors.mutedSurface,
    errorMaxLines: 3,
    border: border,
    enabledBorder: border.copyWith(
      borderSide: BorderSide(color: colors.border),
    ),
    focusedBorder: border.copyWith(
      borderSide: BorderSide(color: colors.accent, width: 2),
    ),
  );
}

class _PasswordField extends StatefulWidget {
  const _PasswordField({
    required this.label,
    required this.validator,
    this.controller,
    this.onSubmit,
    this.helperText,
  });

  final String label;
  final FormFieldValidator<String> validator;
  final TextEditingController? controller;
  final VoidCallback? onSubmit;
  final String? helperText;

  @override
  State<_PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<_PasswordField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) {
    final colors = LearningColors.of(context);
    final submit = widget.onSubmit;

    return TextFormField(
      controller: widget.controller,
      decoration: _fieldDecoration(colors, widget.label).copyWith(
        helperText: widget.helperText,
        helperStyle: TextStyle(color: colors.secondary),
        helperMaxLines: 2,
        suffixIcon: IconButton(
          color: colors.secondary,
          tooltip: _hidden ? 'Показать пароль' : 'Скрыть пароль',
          onPressed: () => setState(() => _hidden = !_hidden),
          icon: Icon(
            _hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined,
          ),
        ),
      ),
      obscureText: _hidden,
      autocorrect: false,
      enableSuggestions: false,
      textInputAction: submit == null
          ? TextInputAction.next
          : TextInputAction.done,
      validator: widget.validator,
      onFieldSubmitted: submit == null ? null : (_) => submit(),
    );
  }
}
