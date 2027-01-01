import 'package:flutter/material.dart';
import 'package:nitido/app/home/dashboard_widgets/edit/dashboard_options.dart';
import 'package:nitido/app/settings/widgets/settings_section.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/extensions/color.extensions.dart';
import 'package:nitido/core/presentation/theme_background.dart';
import 'package:nitido/core/presentation/widgets/choice_pills.dart';
import 'package:nitido/core/presentation/widgets/color_picker/color_picker_modal.dart';
import 'package:nitido/core/routes/route_utils.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

enum _Background { usual, neutral, extreme, other }

const _darkNeutral = '121212';
const _lightNeutral = 'F5F5F5';
const _white = 'FFFFFF';

/// Each one is readable as it is. See [readableBackground].
const _darkColors = [
  '0D1B2A',
  '10201A',
  '241016',
  '1F1228',
  '231A10',
  '0B2226',
  '1C1C1E',
];
const _lightColors = [
  'EAF2FB',
  'EAF6EE',
  'FDEEF1',
  'F4EEFB',
  'FBF4E6',
  'E8F6F7',
  'EFEFF4',
];

/// The background of each theme. The pure black one is the AMOLED mode.
class BackgroundSettings extends StatefulWidget {
  const BackgroundSettings({super.key});

  @override
  State<BackgroundSettings> createState() => _BackgroundSettingsState();
}

class _BackgroundSettingsState extends State<BackgroundSettings> {
  _Background _selected({required bool isDark}) {
    if (isDark && appStateSettings[SettingKey.amoledMode] == '1') {
      return _Background.extreme;
    }

    final hex = appStateSettings[_keyOf(isDark)];
    if (parseBackground(hex, isDark: isDark) == null) return _Background.usual;
    if (hex == (isDark ? _darkNeutral : _lightNeutral)) {
      return _Background.neutral;
    }
    return !isDark && hex == _white ? _Background.extreme : _Background.other;
  }

  static SettingKey _keyOf(bool isDark) =>
      isDark ? SettingKey.darkBackground : SettingKey.lightBackground;

  Future<void> _save(Map<SettingKey, String?> settings) async {
    for (final MapEntry(:key, :value) in settings.entries) {
      await UserSettingService.instance.setItem(
        key,
        value,
        updateGlobalState: true,
      );
    }
    if (mounted) setState(() {});
  }

  Future<void> _saveColor(String? hex, {required bool isDark}) =>
      _save({_keyOf(isDark): hex, if (isDark) SettingKey.amoledMode: '0'});

  void _choose(_Background background, {required bool isDark}) {
    switch (background) {
      case _Background.usual:
        _saveColor(null, isDark: isDark);
      case _Background.neutral:
        _saveColor(isDark ? _darkNeutral : _lightNeutral, isDark: isDark);
      case _Background.extreme when isDark:
        // The chosen color comes back when it is turned off
        _save({SettingKey.amoledMode: '1'});
      case _Background.extreme:
        _saveColor(_white, isDark: false);
      case _Background.other:
        showColorPickerModal(
          context,
          ColorPickerModal(
            colorOptions: isDark ? _darkColors : _lightColors,
            selectedColor: appStateSettings[_keyOf(isDark)],
            onColorSelected: (color) {
              RouteUtils.popRoute();
              _saveColor(
                readableBackground(color, isDark: isDark).toHex(),
                isDark: isDark,
              );
            },
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context).settings.appearance;

    return SettingsSection(
      title: Translations.of(context).home.dashboard_widgets.options.frame,
      children: [
        for (final isDark in [true, false])
          ChoiceTile<_Background>(
            label: isDark ? t.background_dark : t.background_light,
            options: [
              ChoicePill(_Background.usual, isDark ? t.bluish : t.from_accent),
              ChoicePill(_Background.neutral, t.neutral),
              ChoicePill(_Background.extreme, isDark ? t.black : t.white),
              ChoicePill(_Background.other, t.other),
            ],
            selected: _selected(isDark: isDark),
            onSelected: (value) => _choose(value, isDark: isDark),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Text(
            t.background_descr,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
        ListTile(
          leading: const Icon(Icons.restart_alt_rounded),
          title: Text(t.reset_colors),
          // The values of a new database
          onTap: () => _save({
            SettingKey.accentColor: 'auto',
            SettingKey.amoledMode: '1',
            SettingKey.darkBackground: null,
            SettingKey.lightBackground: null,
          }),
        ),
      ],
    );
  }
}
