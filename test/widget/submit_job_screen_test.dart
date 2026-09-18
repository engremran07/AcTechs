import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/features/admin/providers/admin_providers.dart';
import 'package:ac_techs/features/admin/providers/company_providers.dart';
import 'package:ac_techs/features/auth/providers/auth_providers.dart';
import 'package:ac_techs/features/settings/providers/approval_config_provider.dart';
import 'package:ac_techs/features/technician/presentation/submit_job_screen.dart';
import 'package:ac_techs/l10n/app_localizations.dart';

void main() {
  const technician = UserModel(
    uid: 'tech-1',
    name: 'Tech One',
    email: 'tech@example.com',
  );
  const company = CompanyModel(id: 'company-1', name: 'Company One');

  Future<void> pumpScreen(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentUserProvider.overrideWith((ref) => Stream.value(technician)),
          activeCompaniesProvider.overrideWith(
            (ref) => Stream.value(const [company]),
          ),
          activeTechniciansForTeamProvider.overrideWith(
            (ref) => Stream.value(const <UserModel>[]),
          ),
          approvalConfigProvider.overrideWith(
            (ref) => Stream.value(ApprovalConfig.defaults()),
          ),
        ],
        child: const MaterialApp(
          localizationsDelegates: [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: [Locale('en'), Locale('ur'), Locale('ar')],
          home: SubmitJobScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('invalid data shows hints without resetting entered values', (
    tester,
  ) async {
    await pumpScreen(tester);

    final invoiceField = find.byKey(const ValueKey('submit-job-invoice'));
    final phoneField = find.byKey(const ValueKey('submit-job-client-contact'));
    await tester.scrollUntilVisible(
      invoiceField,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(invoiceField, 'INV-123');
    await tester.scrollUntilVisible(
      phoneField,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(phoneField, '123');
    await tester.tap(find.byType(ElevatedButton));
    await tester.pump();

    expect(find.text('Please enter a valid phone number'), findsOneWidget);
    expect(find.text('INV-123'), findsOneWidget);
    expect(tester.widget<TextFormField>(phoneField).controller?.text, '123');
  });

  testWidgets('missing company shows an inline required error', (tester) async {
    await pumpScreen(tester);

    final invoiceField = find.byKey(const ValueKey('submit-job-invoice'));
    final phoneField = find.byKey(const ValueKey('submit-job-client-contact'));
    await tester.scrollUntilVisible(
      invoiceField,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(invoiceField, 'INV-456');
    await tester.scrollUntilVisible(
      phoneField,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(phoneField, '0501234567');
    await tester.tap(find.byType(ElevatedButton));
    await tester.pump();

    expect(
      find.text('Please select a company before submitting.'),
      findsOneWidget,
    );
    expect(find.text('INV-456'), findsOneWidget);
  });
}
