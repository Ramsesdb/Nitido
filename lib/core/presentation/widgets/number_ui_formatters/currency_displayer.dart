import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/currency/currency_service.dart';
import 'package:nitido/core/database/services/user-setting/private_mode_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:skeletonizer/skeletonizer.dart';

import 'ui_number_formatter.dart';

class CurrencyDisplayer extends StatelessWidget {
  /// Creates a widget that takes an amount and display it in a localized currency
  /// format with the decimals smaller that the rest of the text.
  ///
  /// This widget is not in charge of the conversion to any currency,
  /// that is, the amount will be remain as it is specified in
  /// the `amountToConvert` attribute.
  const CurrencyDisplayer({
    super.key,
    required this.amountToConvert,
    this.currency,
    this.showDecimals = true,
    this.integerStyle = const TextStyle(inherit: true),
    this.decimalsStyle,
    this.currencyStyle,
    this.followPrivateMode = true,
    this.compactView = false,
    this.shrinkToFit = false,
  });

  final double amountToConvert;

  /// If `true` (the default value), the widget will display the amount with a
  /// blurred effect if the user has the private mode activated
  final bool followPrivateMode;

  /// The currency of the amount, used to display the symbol.
  /// If not specified, will be the user preferred currency
  final CurrencyInDB? currency;

  /// Style of the text that corresponds to the integer part of the number to be displayed
  final TextStyle integerStyle;

  /// Style of the text that corresponds to the integer part of the number to be displayed.
  /// If not defined, we will try to use a less prominent style than the one used in the integer
  /// part of the number
  final TextStyle? decimalsStyle;

  /// Style of the text that corresponds to the currency symbol. By default will be
  /// the same as the `decimalStyle`. This property is only defined and
  /// used if the `UINumberFormatterMode` of this Widget is set to `currency`.
  final TextStyle? currencyStyle;

  final bool showDecimals;
  final bool compactView;

  /// If `true`, the amount gets smaller when it does not fit, instead of being
  /// cut. The blur of the private mode does not shrink with it.
  final bool shrinkToFit;

  Widget _amountDisplayer(
    BuildContext context, {
    required CurrencyInDB currency,
  }) {
    final text = UINumberFormatter.currency(
      amountToConvert: amountToConvert,
      currency: currency,
      showDecimals: showDecimals,
      integerStyle: integerStyle,
      decimalsStyle: decimalsStyle,
      currencyStyle: currencyStyle,
      compactView: compactView,
    ).getTextWidget(context);

    if (!shrinkToFit) return text;

    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final valueFontSize =
        (integerStyle.fontSize ??
            DefaultTextStyle.of(context).style.fontSize) ??
        16;

    if (currency != null) {
      final displayer = _amountDisplayer(context, currency: currency!);

      if (followPrivateMode) {
        return BlurBasedOnPrivateMode(
          fontSize: integerStyle.fontSize,
          child: displayer,
        );
      } else {
        return displayer;
      }
    }

    return StreamBuilder(
      stream: CurrencyService.instance.ensureAndGetPreferredCurrency(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return Skeletonizer.zone(
            child: Bone(
              height: valueFontSize,
              width: 40 + valueFontSize,
              borderRadius: BorderRadius.circular(2),
            ),
          );
        }

        final displayer = _amountDisplayer(context, currency: snapshot.data!);

        if (followPrivateMode) {
          return BlurBasedOnPrivateMode(
            fontSize: integerStyle.fontSize,
            child: displayer,
          );
        } else {
          return displayer;
        }
      },
    );
  }
}

class BlurBasedOnPrivateMode extends StatelessWidget {
  const BlurBasedOnPrivateMode({super.key, required this.child, this.fontSize});

  final Widget child;

  /// The size of the text of the child before the text scaling of the phone,
  /// the one of the surrounding text by default. The blur grows with it: a big
  /// amount with the blur of a small one can still be read.
  final double? fontSize;

  @override
  Widget build(BuildContext context) {
    final textScaler =
        MediaQuery.maybeTextScalerOf(context) ?? TextScaler.noScaling;
    final textSize = textScaler.scale(
      fontSize ?? DefaultTextStyle.of(context).style.fontSize ?? 14,
    );
    final sigma = max(7.5, textSize * 0.38);

    return StreamBuilder(
      stream: PrivateModeService.instance.privateModeStream,
      initialData: appStateSettings[SettingKey.privateModeAtLaunch] == '1',
      builder: (context, snapshot) {
        return ImageFiltered(
          enabled: snapshot.data ?? false,
          imageFilter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
          child: child,
        );
      },
    );
  }
}
