import 'dart:math';

import 'package:flutter/material.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/models/category/category.dart';
import 'package:nitido/core/models/supported-icon/icon_displayer.dart';
import 'package:nitido/core/models/transaction/transaction_type.enum.dart';
import 'package:nitido/core/presentation/animations/shake_widget.dart';
import 'package:nitido/core/presentation/styles/card_surface.dart';
import 'package:nitido/core/presentation/widgets/fit_words.dart';
import 'package:nitido/core/utils/focus.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

class TransactionAccountSelectorRow extends StatelessWidget {
  const TransactionAccountSelectorRow({
    super.key,
    required this.transactionType,
    required this.fromAccount,
    required this.transferAccount,
    required this.selectedCategory,
    required this.onFromAccountTap,
    required this.onTransferAccountTap,
    required this.onCategoryTap,
    required this.shakeKey,
  });

  final TransactionType transactionType;
  final Account? fromAccount;
  final Account? transferAccount;
  final Category? selectedCategory;
  final VoidCallback onFromAccountTap;
  final VoidCallback onTransferAccountTap;
  final VoidCallback onCategoryTap;
  final GlobalKey<ShakeWidgetState> shakeKey;

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final decoration = cardSurfaceDecoration(context);
    final dividerColor = Theme.of(
      context,
    ).colorScheme.outlineVariant.withValues(alpha: 0.5);

    final from = _Selector(
      title: t.general.account,
      inputValue: fromAccount?.name,
      icon:
          fromAccount?.displayIcon(context) ??
          IconDisplayer(
            displayMode: IconDisplayMode.polygon,
            icon: Icons.question_mark_rounded,
            mainColor: Theme.of(context).colorScheme.primary,
          ),
      onClick: onFromAccountTap,
    );

    final to = transactionType.isTransfer
        ? _Selector(
            title: t.transfer.form.to,
            inputValue: transferAccount?.name,
            icon:
                transferAccount?.displayIcon(context) ??
                IconDisplayer(
                  displayMode: IconDisplayMode.polygon,
                  icon: Icons.question_mark_rounded,
                  mainColor: Theme.of(context).colorScheme.primary,
                ),
            onClick: onTransferAccountTap,
          )
        : _Selector(
            title: t.general.category,
            inputValue: selectedCategory?.name,
            icon: IconDisplayer.fromCategory(
              context,
              category:
                  selectedCategory ?? Category.fromDB(Category.unkown(), null),
              size: 22,
            ),
            onClick: onCategoryTap,
          );

    final shakingTo = ShakeWidget(
      duration: const Duration(milliseconds: 200),
      shakeCount: 1,
      shakeOffset: 10,
      key: shakeKey,
      child: to,
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: DecoratedBox(
        decoration: decoration,
        child: Material(
          type: MaterialType.transparency,
          borderRadius: decoration.borderRadius,
          clipBehavior: Clip.antiAlias,
          child: LayoutBuilder(
            builder: (context, constraints) {
              // With a long name, each one takes a row of its own
              final halfWidth = (constraints.maxWidth - 1) / 2;
              if (!from.fitsIn(context, halfWidth) ||
                  !to.fitsIn(context, halfWidth)) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    from,
                    Divider(
                      height: 1,
                      indent: 10,
                      endIndent: 10,
                      color: dividerColor,
                    ),
                    shakingTo,
                  ],
                );
              }

              // Each half takes the taps in all the height of the card, also
              // when the name of the other one takes two lines
              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: from),
                    Center(
                      child: Container(
                        width: 1,
                        height: 40,
                        color: dividerColor,
                      ),
                    ),
                    Expanded(child: shakingTo),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Selector extends StatelessWidget {
  const _Selector({
    required this.title,
    required this.inputValue,
    required this.icon,
    required this.onClick,
  });

  final String title;
  final String? inputValue;
  final Widget icon;
  final VoidCallback onClick;

  /// How much a name can shrink to fit its longest word in a line.
  static const _minScale = 0.85;

  String _name(BuildContext context) =>
      inputValue ?? Translations.of(context).general.unspecified;

  TextStyle _nameStyle(BuildContext context) => Theme.of(
    context,
  ).textTheme.titleSmall!.copyWith(fontSize: 15, fontWeight: FontWeight.w700);

  /// Whether the name shows whole in a selector of this [width].
  bool fitsIn(BuildContext context, double width) {
    final painter = TextPainter(
      text: TextSpan(
        text: _name(context),
        style: DefaultTextStyle.of(context).style.merge(_nameStyle(context)),
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 2,
    )..layout();

    // Without the padding, the icon and the space after it
    final room = width - 20 - 38 - 8;
    final longestWord = painter.minIntrinsicWidth;
    painter.layout(maxWidth: max(room, longestWord));
    final isWhole =
        longestWord * _minScale <= room && !painter.didExceedMaxLines;
    painter.dispose();

    return isWhole;
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        unfocusCurrentFocusedItem(context);
        onClick();
      },
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            icon,
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  FitWords(
                    minScale: _minScale,
                    child: Text(
                      title,
                      softWrap: false,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelMedium!.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  FitWords(
                    minScale: _minScale,
                    child: Text(
                      _name(context),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: _nameStyle(context),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
