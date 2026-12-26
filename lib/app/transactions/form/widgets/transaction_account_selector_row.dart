import 'dart:math';

import 'package:flutter/material.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/models/category/category.dart';
import 'package:nitido/core/models/supported-icon/icon_displayer.dart';
import 'package:nitido/core/models/transaction/transaction_type.enum.dart';
import 'package:nitido/core/presentation/animations/shake_widget.dart';
import 'package:nitido/core/presentation/styles/card_surface.dart';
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

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: DecoratedBox(
        decoration: decoration,
        child: Material(
          type: MaterialType.transparency,
          borderRadius: decoration.borderRadius,
          clipBehavior: Clip.antiAlias,
          child: Row(
            children: [
              Expanded(
                child: _Selector(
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
                ),
              ),
              Container(
                width: 1,
                height: 40,
                color: Theme.of(
                  context,
                ).colorScheme.outlineVariant.withValues(alpha: 0.5),
              ),
              Expanded(
                child: ShakeWidget(
                  duration: const Duration(milliseconds: 200),
                  shakeCount: 1,
                  shakeOffset: 10,
                  key: shakeKey,
                  child: transactionType.isTransfer
                      ? _Selector(
                          title: t.transfer.form.to,
                          inputValue: transferAccount?.name,
                          icon:
                              transferAccount?.displayIcon(context) ??
                              IconDisplayer(
                                displayMode: IconDisplayMode.polygon,
                                icon: Icons.question_mark_rounded,
                                mainColor: Theme.of(
                                  context,
                                ).colorScheme.primary,
                              ),
                          onClick: onTransferAccountTap,
                        )
                      : _Selector(
                          title: t.general.category,
                          inputValue: selectedCategory?.name,
                          icon: IconDisplayer.fromCategory(
                            context,
                            category:
                                selectedCategory ??
                                Category.fromDB(Category.unkown(), null),
                            size: 22,
                          ),
                          onClick: onCategoryTap,
                        ),
                ),
              ),
            ],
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

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final name = inputValue ?? t.general.unspecified;
    final nameStyle = Theme.of(
      context,
    ).textTheme.titleSmall!.copyWith(fontSize: 15, fontWeight: FontWeight.w700);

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
                  Text(
                    title,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelMedium!.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  _wholeWords(context, name, nameStyle),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Up to two lines of [text], smaller when one of its words does not fit,
  /// instead of breaking the word.
  Widget _wholeWords(BuildContext context, String text, TextStyle style) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final painter = TextPainter(
          text: TextSpan(text: text, style: style),
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        )..layout();
        final width = max(constraints.maxWidth, painter.minIntrinsicWidth);
        painter.dispose();

        return FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: SizedBox(
            width: width,
            child: Text(
              text,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: style,
            ),
          ),
        );
      },
    );
  }
}
