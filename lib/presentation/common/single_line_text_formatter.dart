import 'package:flutter/services.dart';

/// Strips line breaks as they are typed or pasted into free text fields.
final singleLineTextFormatter = FilteringTextInputFormatter.deny(
  RegExp(r'[\r\n]'),
);
