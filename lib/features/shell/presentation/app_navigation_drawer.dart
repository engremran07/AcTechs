import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/widgets/app_scaffold_body.dart';
import 'package:ac_techs/features/auth/providers/auth_providers.dart';
import 'package:ac_techs/l10n/l10n.dart';

class AppNavigationDrawer extends ConsumerWidget {
  const AppNavigationDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final profile = ref.watch(currentUserProvider).value;
    final account = ref.watch(authRepositoryProvider).currentUser;
    final profileName = profile?.name.trim() ?? '';
    final authName = account?.displayName?.trim() ?? '';
    final name = profileName.isNotEmpty ? profileName : authName;
    final entries = [
      _MoreEntry(
        icon: Icons.engineering_outlined,
        label: l10n.technicians,
        route: '/technicians',
      ),
      _MoreEntry(
        icon: Icons.business_outlined,
        label: l10n.companies,
        route: '/companies',
      ),
      _MoreEntry(
        icon: Icons.request_quote_outlined,
        label: l10n.shellCustomerInvoices,
        route: '/billing',
      ),
      _MoreEntry(
        icon: Icons.payments_outlined,
        label: l10n.shellCompanyPayments,
        route: '/payments',
      ),
      _MoreEntry(
        icon: Icons.insert_chart_outlined,
        label: l10n.reports,
        route: '/reports',
      ),
      _MoreEntry(
        icon: Icons.ac_unit_outlined,
        label: l10n.acInstallations,
        route: '/installs',
      ),
      _MoreEntry(
        icon: Icons.summarize_outlined,
        label: l10n.monthlySummary,
        route: '/summary',
      ),
    ];
    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: AppScaffoldBody.listPadding(
            context,
            padding: const EdgeInsets.symmetric(
              horizontal: ArcticSpacing.sm,
              vertical: ArcticSpacing.sm,
            ),
          ),
          children: [
            Padding(
              padding: const EdgeInsets.all(ArcticSpacing.lg),
              child: Text(
                l10n.appName,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            ExpansionTile(
              key: const PageStorageKey('shellAccountMenu'),
              initiallyExpanded: true,
              leading: const CircleAvatar(
                child: Icon(Icons.person_outline_rounded),
              ),
              title: Text(name.isEmpty ? l10n.settingsSectionAccount : name),
              children: [
                _MoreTile(
                  entry: _MoreEntry(
                    icon: Icons.manage_accounts_outlined,
                    label: l10n.profile,
                    route: '/profile',
                  ),
                ),
                _MoreTile(
                  entry: _MoreEntry(
                    icon: Icons.settings_outlined,
                    label: l10n.settings,
                    route: '/settings',
                  ),
                ),
              ],
            ),
            const Divider(),
            for (final entry in entries) _MoreTile(entry: entry),
          ],
        ),
      ),
    );
  }
}

class _MoreEntry {
  const _MoreEntry({
    required this.icon,
    required this.label,
    required this.route,
  });

  final IconData icon;
  final String label;
  final String route;
}

class _MoreTile extends StatelessWidget {
  const _MoreTile({required this.entry});

  final _MoreEntry entry;

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return ListTile(
      leading: Icon(entry.icon),
      title: Text(entry.label),
      trailing: Icon(isRtl ? Icons.chevron_left : Icons.chevron_right),
      onTap: () {
        Scaffold.of(context).closeDrawer();
        if (entry.route == '/billing') {
          context.go(entry.route);
        } else {
          context.push(entry.route);
        }
      },
    );
  }
}
