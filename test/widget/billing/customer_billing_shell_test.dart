import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/models/invoice_model.dart';
import 'package:ac_techs/features/invoices/presentation/billing/billing_screen.dart';
import 'package:ac_techs/features/invoices/providers/invoice_providers.dart';
import 'package:ac_techs/l10n/app_localizations.dart';

import '../../helpers/pump_app.dart';

void main() {
  for (final locale in ['en', 'ur', 'ar']) {
    for (final size in [
      const Size(360, 800),
      const Size(600, 1000),
      const Size(1200, 900),
    ]) {
      testWidgets('billing actions clear shell in $locale at $size', (
        tester,
      ) async {
        const inset = 112.0;
        final l10n = await AppLocalizations.delegate.load(Locale(locale));
        await pumpApp(
          tester,
          const BillingScreen(),
          locale: Locale(locale),
          surfaceSize: size,
          bottomInset: inset,
          overrides: [
            recentInvoicesProvider.overrideWith(
              (ref) => Stream.value(const <InvoiceModel>[]),
            ),
          ],
        );
        await tester.pumpAndSettle();
        final create = find.widgetWithText(
          FilledButton,
          l10n.customerInvoiceCreate,
        );
        expect(
          tester.getRect(create).bottom,
          lessThanOrEqualTo(size.height - inset),
        );
        final setup = find.byTooltip(l10n.billingSetupProfileTitle);
        expect(tester.getRect(setup).bottom, lessThan(size.height - inset));
        final direction = Directionality.of(tester.element(create));
        expect(
          direction,
          locale == 'en' ? TextDirection.ltr : TextDirection.rtl,
        );
        expect(tester.takeException(), isNull);
        await tester.tap(setup);
        await tester.pumpAndSettle();
        expect(find.text('route:/billing/setup'), findsOneWidget);
      });
    }
  }
}
