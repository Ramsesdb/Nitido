import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/app/accounts/account_form.dart';
import 'package:nitido/app/accounts/all_accounts_page.dart';
import 'package:nitido/app/budgets/budget_form_page.dart';
import 'package:nitido/app/budgets/budgets_page.dart';
import 'package:nitido/app/categories/categories_list_page.dart';
import 'package:nitido/app/categories/form/category_form.dart';
import 'package:nitido/app/settings/about.page.dart';
import 'package:nitido/app/settings/help_us_page.dart';
import 'package:nitido/app/settings/more_actions.page.dart';
import 'package:nitido/app/settings/pages/backup/backup_settings.page.dart';
import 'package:nitido/app/settings/pages/backup/export_page.dart';
import 'package:nitido/app/settings/pages/backup/import_csv.page.dart';
import 'package:nitido/app/settings/pages/general_settings.page.dart';
import 'package:nitido/app/settings/widgets/language_selector.dart';
import 'package:nitido/app/stats/stats_page.dart';
import 'package:nitido/app/tags/tag_form_page.dart';
import 'package:nitido/app/tags/tag_list.page.dart';
import 'package:nitido/app/transactions/recurrent_transactions_page.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

import '../helpers.dart';

void main() {
  setUpAll(() async {
    await setupNitido();
  });

  testWidgets('More Actions Page navigation', (tester) async {
    final settingsPage = find.byType(MoreActionsPage);

    await startNitido(tester);
    await openMorePage(tester);

    await tester.tap(find.text(t.more.help_us.display));
    await tester.pumpAndSettle();
    expect(find.byType(HelpUsPage), findsOneWidget);
    expect(find.text(t.more.help_us.thanks), findsAny);
    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(settingsPage, findsOneWidget);
    await tester.tap(find.text(t.settings.general.menu_title));
    await tester.pumpAndSettle();
    expect(find.byType(GeneralSettingsPage), findsOneWidget);

    await tester.tap(find.text(t.settings.general.language.title));
    await tester.pumpAndSettle();
    expect(
      find.widgetWithText(LanguageSelector, t.settings.general.language.title),
      findsOneWidget,
    );
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text(t.settings.appearance.menu_title));
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.settings.appearance.theme.title));
    await tester.pumpAndSettle();
    expect(
      find.text(t.settings.appearance.theme.light),
      findsOneWidget,
    ); // "Light"
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(settingsPage, findsOneWidget);
    await tester.tap(find.text(t.more.data.display));
    await tester.pumpAndSettle();
    expect(find.byType(BackupSettingsPage), findsOneWidget);

    await tester.tap(find.text(t.backup.import.restore_backup));
    await tester.pumpAndSettle();
    expect(
      find.text(t.backup.import.restore_backup_warn_title),
      findsOneWidget,
    );

    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text(t.backup.import.manual_import.title));
    await tester.pumpAndSettle();
    expect(find.byType(ImportCSVPage), findsOneWidget);
    expect(
      find.text(t.backup.import.manual_import.steps.first),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('Back').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text(t.backup.export.title)); // "Export your data"
    await tester.pumpAndSettle();
    expect(find.byType(ExportDataPage), findsOneWidget);
    expect(find.text(t.backup.export.all), findsOneWidget);

    await tester.tap(find.byTooltip('Back').first);
    await tester.pumpAndSettle();
    expect(find.byType(BackupSettingsPage), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(settingsPage, findsOneWidget);
    await tester.tap(find.text(t.more.about_us.display));
    await tester.pumpAndSettle();
    expect(find.byType(AboutPage), findsOneWidget);
    expect(find.text('Nitido'), findsOneWidget); // Static app name for Nitido
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text(t.stats.title)); // "Statistics"
    await tester.pumpAndSettle();
    expect(find.byType(StatsPage), findsOneWidget);
    await tester.tap(find.byTooltip('Back').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text(t.budgets.title)); // "Budgets"
    await tester.pumpAndSettle();
    expect(find.byType(BudgetsPage), findsOneWidget);
    await tester.tap(
      find.widgetWithText(FloatingActionButton, t.budgets.form.create),
    );
    await tester.pumpAndSettle();
    expect(find.byType(BudgetFormPage), findsOneWidget);
    await tester.tap(find.byTooltip('Back').first);
    await tester.pumpAndSettle();
    expect(find.byType(BudgetsPage), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(
      find.text(t.recurrent_transactions.title_short),
    ); // "Rec. transactions"
    await tester.pumpAndSettle();
    expect(find.byType(RecurrentTransactionPage), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text(t.general.categories)); // "Categories"
    await tester.pumpAndSettle();
    expect(find.byType(CategoriesListPage), findsOneWidget);
    await tester.tap(
      find.widgetWithText(FloatingActionButton, t.categories.create),
    );
    await tester.pumpAndSettle();
    expect(find.byType(CategoryFormPage), findsOneWidget);
    await tester.tap(find.byTooltip('Back').first);
    await tester.pumpAndSettle();
    expect(find.byType(CategoriesListPage), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text(t.tags.display(n: 2))); // "Tags"
    await tester.pumpAndSettle();
    expect(find.byType(TagListPage), findsOneWidget);
    await tester.tap(find.widgetWithText(FloatingActionButton, t.tags.add));
    await tester.pumpAndSettle();
    expect(find.byType(TagFormPage), findsOneWidget);
    await tester.tap(find.byTooltip('Back').first);
    await tester.pumpAndSettle();
    expect(find.byType(TagListPage), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text(t.general.accounts)); // "Accounts"
    await tester.pumpAndSettle();
    expect(find.byType(AllAccountsPage), findsOneWidget);
    await tester.tap(
      find.widgetWithText(FloatingActionButton, t.account.form.create),
    );
    await tester.pumpAndSettle();
    expect(find.byType(AccountFormPage), findsOneWidget);
    await tester.tap(find.byTooltip('Back').first);
    await tester.pumpAndSettle();
    expect(find.byType(AllAccountsPage), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(settingsPage, findsOneWidget);
  });
}
