import 'package:flutter/widgets.dart';

/// Radios de borde del sistema de diseño.
abstract final class DSRadius {
  static const double cardValue = 16;
  static const double modalValue = 20;
  static const double buttonValue = 12;
  static const double coverValue = 12;
  static const double pillValue = 9999;

  static const BorderRadius card = BorderRadius.all(Radius.circular(cardValue));
  static const BorderRadius modal =
      BorderRadius.all(Radius.circular(modalValue));
  static const BorderRadius button =
      BorderRadius.all(Radius.circular(buttonValue));
  static const BorderRadius cover = BorderRadius.all(Radius.circular(coverValue));
  static const BorderRadius pill = BorderRadius.all(Radius.circular(pillValue));

  /// Avatares y botón play: usar con `BoxShape.circle` (50%).
  static const BoxShape circle = BoxShape.circle;
}
