final _emailLocalPart = RegExp(
  r'^[^@\s.()<>,;:"\[\]\\]+(?:\.[^@\s.()<>,;:"\[\]\\]+)*$',
);
final _emailDomainLabel = RegExp(
  r'^[\p{L}\p{N}](?:[\p{L}\p{N}-]{0,61}[\p{L}\p{N}])?$',
  unicode: true,
);

String? validateEmail(String? value) {
  final email = value?.trim() ?? '';
  if (email.isEmpty) return 'Введите электронную почту';
  final parts = email.split('@');
  if (email.length > 254 ||
      parts.length != 2 ||
      parts.first.length > 64 ||
      !_emailLocalPart.hasMatch(parts.first)) {
    return 'Введите корректный адрес почты';
  }
  final labels = parts.last.split('.');
  if (labels.length < 2 || !labels.every(_emailDomainLabel.hasMatch)) {
    return 'Введите корректный адрес почты';
  }
  return null;
}

String? validatePassword(String? value) {
  final length = value?.runes.length ?? 0;
  if (length == 0) return 'Введите пароль';
  if (length < 8 || length > 128) {
    return 'Пароль должен содержать от 8 до 128 символов';
  }
  return null;
}
