/// How big a button is.
enum ButtonSize {
  small,
  normal,
  large;

  static ButtonSize fromConfig(Object? raw) =>
      values.asNameMap()[raw] ?? normal;
}
