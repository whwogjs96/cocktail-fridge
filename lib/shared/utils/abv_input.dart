import 'package:flutter/services.dart';

/// Keeps an ABV field to something `double.tryParse` can read: digits with at
/// most one decimal point.
///
/// Allowing bare `[0-9.]` lets the user type `4..7` or `40.5.1`, which parses
/// to null and silently wipes a stored ABV on save.
final abvInputFormatters = <TextInputFormatter>[
  FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
  _SingleDecimalPointFormatter(),
];

class _SingleDecimalPointFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if ('.'.allMatches(newValue.text).length <= 1) return newValue;
    return oldValue;
  }
}

/// Reads an ABV field, telling "left blank" apart from "typed something
/// unparseable".
///
/// Both come back as null from `double.tryParse`, but they mean opposite
/// things on save: a blank field clears the stored ABV, while a broken one
/// must leave it alone rather than quietly dropping it.
sealed class AbvInput {
  const AbvInput();

  /// Parses [text] as entered in an ABV field.
  factory AbvInput.parse(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return const AbvCleared();
    final value = double.tryParse(trimmed);
    if (value == null) return const AbvInvalid();
    return AbvValue(value);
  }
}

/// The field was left blank: clear any stored ABV.
class AbvCleared extends AbvInput {
  const AbvCleared();
}

/// The field holds something that is not a number: keep the stored ABV.
class AbvInvalid extends AbvInput {
  const AbvInvalid();
}

/// A usable ABV.
class AbvValue extends AbvInput {
  const AbvValue(this.value);

  final double value;
}
