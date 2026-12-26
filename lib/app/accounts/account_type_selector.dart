import 'package:flutter/material.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/presentation/styles/card_surface.dart';

class AccountTypeSelector extends StatefulWidget {
  const AccountTypeSelector({
    super.key,
    required this.onSelected,
    this.selectedType = AccountType.normal,
  });

  final AccountType selectedType;

  final Function(AccountType) onSelected;

  @override
  State<AccountTypeSelector> createState() => _AccountTypeSelectorState();
}

class _AccountTypeSelectorState extends State<AccountTypeSelector> {
  late AccountType selectedItem;

  @override
  void initState() {
    super.initState();

    selectedItem = widget.selectedType;
  }

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        spacing: 8,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: List.generate(AccountType.values.length, (index) {
          final AccountType item = AccountType.values[index];

          return Expanded(
            child: NitidoFilterChip(
              accountType: item,
              onPressed: () {
                setState(() {
                  selectedItem = item;
                  widget.onSelected(item);
                });
              },
              isSelected: item == selectedItem,
            ),
          );
        }),
      ),
    );
  }
}

class NitidoFilterChip extends StatelessWidget {
  const NitidoFilterChip({
    super.key,
    required this.accountType,
    required this.onPressed,
    required this.isSelected,
  });

  final VoidCallback onPressed;
  final bool isSelected;

  final AccountType accountType;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final decoration = cardSurfaceDecoration(context);
    final color = isSelected ? colors.primary : colors.onSurfaceVariant;

    return Semantics(
      button: true,
      selected: isSelected,
      child: DecoratedBox(
        decoration: isSelected
            ? decoration.copyWith(
                color: colors.primary.withValues(alpha: 0.1),
                border: Border.all(color: colors.primary, width: 1.5),
              )
            : decoration,
        child: Material(
          type: MaterialType.transparency,
          borderRadius: decoration.borderRadius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed.call,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(accountType.icon, size: 28, color: color),
                  const SizedBox(height: 12),
                  Text(
                    accountType.title(context),
                    style: Theme.of(context).textTheme.titleSmall!.copyWith(
                      fontWeight: FontWeight.w700,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    accountType.description(context),
                    softWrap: true,
                    style: Theme.of(context).textTheme.bodySmall!.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
