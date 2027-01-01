import 'package:nitido/app/home/dashboard_widgets/models/dashboard_layout.dart';
import 'package:nitido/app/home/dashboard_widgets/models/widget_descriptor.dart';
import 'package:nitido/core/presentation/button_size.dart';

/// How much is told in the dashboard. See [DashboardLookEdits.withDetail].
enum DetailLevel { clean, normal, detailed }

/// The looks to start from. See [DashboardLookEdits.withPreset].
enum LookPreset { original, monekin, rial }

/// The look of the dashboard that is not of a single widget. The default is how
/// it has always been.
class DashboardLook {
  const DashboardLook({
    this.stickyHeader = false,
    this.topGradient = false,
    this.addButtonSquared = false,
    this.addButtonSolid = false,
    this.addButtonSize = ButtonSize.normal,
  });

  /// The balance and the period stay at the top when scrolling.
  final bool stickyHeader;

  /// The accent color fades behind the top of the page.
  final bool topGradient;

  final bool addButtonSquared;
  final bool addButtonSolid;
  final ButtonSize addButtonSize;

  factory DashboardLook.fromJson(Object? json) {
    if (json is! Map) return const DashboardLook();

    return DashboardLook(
      stickyHeader: json['stickyHeader'] == true,
      topGradient: json['topGradient'] == true,
      addButtonSquared: json['addButtonSquared'] == true,
      addButtonSolid: json['addButtonSolid'] == true,
      addButtonSize: ButtonSize.fromConfig(json['addButtonSize']),
    );
  }

  Map<String, dynamic> toJson() => {
    'stickyHeader': stickyHeader,
    'topGradient': topGradient,
    'addButtonSquared': addButtonSquared,
    'addButtonSolid': addButtonSolid,
    'addButtonSize': addButtonSize.name,
  };

  DashboardLook copyWith({
    bool? stickyHeader,
    bool? topGradient,
    bool? addButtonSquared,
    bool? addButtonSolid,
    ButtonSize? addButtonSize,
  }) => DashboardLook(
    stickyHeader: stickyHeader ?? this.stickyHeader,
    topGradient: topGradient ?? this.topGradient,
    addButtonSquared: addButtonSquared ?? this.addButtonSquared,
    addButtonSolid: addButtonSolid ?? this.addButtonSolid,
    addButtonSize: addButtonSize ?? this.addButtonSize,
  );
}

/// The balance at the top of the dashboard, without a card and with its chart.
/// A balance without [_headerStyle] is the card of the first versions.
const headerBalanceConfig = <String, dynamic>{
  'displayCurrency': null,
  'showDeltaPill': true,
  'style': _headerStyle,
  'showChart': true,
};

const _headerStyle = 'header';

bool isHeaderBalance(WidgetDescriptor widget) =>
    widget.type == WidgetType.totalBalanceSummary &&
    widget.config['style'] == _headerStyle;

/// Options of each widget, over the ones that it has.
typedef _Changes = Map<WidgetType, Map<String, dynamic>>;

const _details = <DetailLevel, _Changes>{
  DetailLevel.clean: {
    WidgetType.totalBalanceSummary: {
      'showEquivalent': false,
      'showRate': false,
      'rateButton': 'single',
      'buttonSize': 'small',
    },
    WidgetType.periodSelector: {'style': 'menu'},
    WidgetType.incomeExpensePeriod: {
      'showEquivalent': false,
      'showComparison': false,
    },
    WidgetType.accountCarousel: {
      'showChange': false,
      'showCurrency': false,
      'showEquivalent': false,
    },
    WidgetType.exchangeRateCard: {'showAverage': false, 'showDates': false},
    WidgetType.currencyBalances: {'showEquivalent': false},
  },
  DetailLevel.normal: {
    WidgetType.totalBalanceSummary: {
      'showEquivalent': true,
      'showRate': false,
      'rateButton': 'both',
      'buttonSize': 'normal',
    },
    WidgetType.periodSelector: {'style': 'pills'},
    WidgetType.incomeExpensePeriod: {
      'showEquivalent': true,
      'showComparison': true,
    },
    WidgetType.accountCarousel: {
      'showChange': true,
      'showCurrency': true,
      'showEquivalent': false,
    },
    WidgetType.exchangeRateCard: {'showAverage': true, 'showDates': true},
    WidgetType.currencyBalances: {'showEquivalent': true},
  },
  DetailLevel.detailed: {
    WidgetType.totalBalanceSummary: {
      'showEquivalent': true,
      'showRate': true,
      'rateButton': 'both',
      'buttonSize': 'normal',
    },
    WidgetType.periodSelector: {'style': 'pills'},
    WidgetType.incomeExpensePeriod: {
      'showEquivalent': true,
      'showComparison': true,
    },
    WidgetType.accountCarousel: {
      'showChange': true,
      'showCurrency': true,
      'showEquivalent': true,
    },
    WidgetType.exchangeRateCard: {'showAverage': true, 'showDates': true},
    WidgetType.currencyBalances: {'showEquivalent': true},
  },
};

const _presets = <LookPreset, _Changes>{
  LookPreset.original: {
    WidgetType.totalBalanceSummary: {
      'align': 'start',
      'showEye': true,
      'showDeltaPill': true,
      'currencies': <String>[],
      'displayCurrency': null,
    },
    WidgetType.incomeExpensePeriod: {'iconStyle': 'soft'},
    WidgetType.periodSelector: {'buttonSize': 'normal'},
    WidgetType.quickUse: {
      'shape': 'circle',
      'buttonSize': 'normal',
      'showLabels': true,
      'showAddMore': true,
    },
    WidgetType.accountCarousel: {'mode': 'list'},
  },
  LookPreset.monekin: {
    WidgetType.totalBalanceSummary: {
      'align': 'start',
      'rateButton': 'single',
      'currencies': <String>[],
      'displayCurrency': null,
    },
    WidgetType.incomeExpensePeriod: {'iconStyle': 'solid'},
    WidgetType.quickUse: {'shape': 'card', 'buttonSize': 'normal'},
    WidgetType.accountCarousel: {'mode': 'carousel'},
  },
  LookPreset.rial: {
    WidgetType.totalBalanceSummary: {
      'align': 'center',
      'rateButton': 'single',
      'showChart': false,
      'currencies': <String>['USD', 'VES', 'EUR'],
    },
    WidgetType.incomeExpensePeriod: {'iconStyle': 'solid'},
    WidgetType.quickUse: {'shape': 'circle', 'buttonSize': 'normal'},
    WidgetType.accountCarousel: {'mode': 'list'},
  },
};

/// Changes of the look of a whole layout. They never remove nor move a widget,
/// and they keep what the user chose to show in it, like the accounts.
extension DashboardLookEdits on DashboardLayout {
  DashboardLayout withDetail(DetailLevel level) => _apply(_details[level]!);

  DashboardLayout withPreset(LookPreset preset) {
    final layout = _apply(_presets[preset]!);

    return switch (preset) {
      LookPreset.original =>
        layout
            .withDetail(DetailLevel.normal)
            ._withChartInHeader()
            .copyWith(look: const DashboardLook()),
      LookPreset.monekin => layout.copyWith(
        look: look.copyWith(topGradient: false, stickyHeader: true),
      ),
      LookPreset.rial => layout.copyWith(
        look: look.copyWith(topGradient: true, stickyHeader: true),
        widgets: [
          ...layout.widgets,
          if (!widgets.any((w) => w.type == WidgetType.currencyBalances))
            WidgetDescriptor.create(
              type: WidgetType.currencyBalances,
              size: WidgetSize.fullWidth,
            ),
        ],
      ),
    };
  }

  /// The level that the widgets have now, or null if they were changed one by
  /// one.
  DetailLevel? get detail {
    for (final level in DetailLevel.values) {
      final options = _details[level]!;
      // What a widget without an option shows
      final absent = _details[DetailLevel.normal]!;

      if (widgets.every((widget) {
        final expected = options[widget.type];

        return expected == null ||
            expected.entries.every(
              (option) =>
                  (widget.config[option.key] ??
                      absent[widget.type]![option.key]) ==
                  option.value,
            );
      })) {
        return level;
      }
    }

    return null;
  }

  DashboardLayout _apply(_Changes changes) => copyWith(
    widgets: [
      for (final widget in widgets)
        if (changes[widget.type] case final options?)
          widget.copyWith(config: {...widget.config, ...options})
        else
          widget,
    ],
  );

  DashboardLayout _withChartInHeader() => copyWith(
    widgets: [
      for (final widget in widgets)
        isHeaderBalance(widget)
            ? widget.copyWith(config: {...widget.config, 'showChart': true})
            : widget,
    ],
  );
}
