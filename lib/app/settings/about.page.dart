import 'package:flutter/material.dart';
import 'package:nitido/app/layout/page_framework.dart';
import 'package:nitido/app/settings/widgets/display_app_icon.dart';
import 'package:nitido/app/settings/widgets/settings_section.dart';
import 'package:nitido/core/extensions/string.extension.dart';
import 'package:nitido/core/presentation/app_colors.dart';
import 'package:nitido/core/presentation/styles/card_surface.dart';
import 'package:nitido/core/utils/open_external_url.dart';
import 'package:nitido/i18n/generated/translations.g.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:skeletonizer/skeletonizer.dart';

class AboutPage extends StatefulWidget {
  const AboutPage({super.key});

  @override
  State<AboutPage> createState() => _AboutPageState();
}

class _AboutPageState extends State<AboutPage> {
  Widget buildLinkItem(
    String title, {
    String? subtitle,
    required Function() onTap,
  }) {
    return ListTile(
      title: Text(title),
      subtitle: subtitle != null ? Text(subtitle) : null,
      trailing: Icon(
        Icons.open_in_new_rounded,
        size: 18,
        color: AppColors.of(context).textHint,
      ),
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);

    return PageFramework(
      title: t.more.about_us.display,
      body: SettingsPageBody(
        children: [
          DecoratedBox(
            decoration: cardSurfaceDecoration(context),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const DisplayAppIcon(height: 80),
                  const SizedBox(width: 16),
                  Expanded(
                    child: FutureBuilder(
                      future: PackageInfo.fromPlatform(),
                      builder: (context, snapshot) {
                        final packageInfo = snapshot.data;

                        return Skeletonizer(
                          enabled: packageInfo == null,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                snapshot.data?.appName.capitalize() ?? 'Nitido',
                                style: Theme.of(
                                  context,
                                ).textTheme.headlineMedium,
                              ),
                              Text(
                                'v${snapshot.data?.version ?? 'X.X.X'} (${snapshot.data?.buildNumber ?? '??????'})',
                                style: Theme.of(context).textTheme.labelSmall,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                t.shared.app_tagline,
                                style: Theme.of(context).textTheme.labelSmall!
                                    .copyWith(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.primary,
                                    ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          SettingsSection(
            title: t.more.about_us.project.display,
            children: [
              buildLinkItem(
                t.more.about_us.project.contributors,
                subtitle: t.more.about_us.project.contributors_descr,
                onTap: () {
                  openExternalURL(
                    context,
                    '__nitido_GITHUB_URL__/graphs/contributors',
                  );
                },
              ),
              buildLinkItem(
                t.more.help_us.report,
                onTap: () {
                  openExternalURL(
                    context,
                    '__nitido_GITHUB_URL__/issues/new/choose',
                  );
                },
              ),
              buildLinkItem(
                t.more.about_us.project.contact,
                onTap: () {
                  openExternalURL(context, 'mailto:ramsesdavidba@gmail.com');
                },
              ),
            ],
          ),
          SettingsSection(
            title: t.more.about_us.legal.display,
            children: [
              buildLinkItem(
                t.more.about_us.legal.terms,
                onTap: () {
                  openExternalURL(
                    context,
                    '__nitido_GITHUB_URL__/blob/main/docs/TERMS_OF_USE.md',
                  );
                },
              ),
              buildLinkItem(
                t.more.about_us.legal.privacy,
                onTap: () {
                  openExternalURL(
                    context,
                    '__nitido_GITHUB_URL__/blob/main/docs/PRIVACY_POLICY.md',
                  );
                },
              ),
              buildLinkItem(
                t.more.about_us.legal.licenses,
                onTap: () async {
                  openLicense({String? appName, String? version}) {
                    showLicensePage(
                      context: context,
                      applicationName: appName,
                      applicationVersion: version,
                    );
                  }

                  final info = await PackageInfo.fromPlatform();
                  openLicense(appName: info.appName, version: info.version);
                },
              ),
              buildLinkItem(
                t.more.about_us.legal.app_license,
                subtitle: 'AGPL-3.0-or-later',
                onTap: () {
                  openExternalURL(
                    context,
                    '__nitido_GITHUB_URL__/blob/main/LICENSE',
                  );
                },
              ),
              buildLinkItem(
                t.more.about_us.legal.upstream,
                subtitle: t.more.about_us.legal.upstream_author,
                onTap: () {
                  openExternalURL(
                    context,
                    'https://github.com/enrique-lozano/Monekin',
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
