import 'package:flutter/services.dart';

class TitleCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue,
      TextEditingValue newValue,
      ) {
    final buffer = StringBuffer();
    var capitalizeNext = true;

    for (final char in newValue.text.split('')) {
      buffer.write(capitalizeNext ? char.toUpperCase() : char.toLowerCase());
      capitalizeNext = char == ' ' || char == '-';
    }

    return newValue.copyWith(text: buffer.toString());
  }
}