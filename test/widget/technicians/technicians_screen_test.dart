import 'package:flutter_test/flutter_test.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/models/app_exception.dart';
import 'package:ac_techs/core/models/technician_model.dart';
import 'package:ac_techs/core/widgets/technician_contact_row.dart';
import 'package:ac_techs/features/technicians/presentation/technicians_screen.dart';
import 'package:ac_techs/features/technicians/providers/technician_providers.dart';

import '../../helpers/pump_app.dart';
import 'technician_roster_fakes.dart';

const _ali = TechnicianProfile(
  id: 't1',
  name: 'Ali Raza',
  phones: [
    TechnicianPhone(e164: '+923001234567', country: 'PK', isPrimary: true),
  ],
);
const _bilal = TechnicianProfile(
  id: 't2',
  name: 'Bilal Noor',
  phones: [
    TechnicianPhone(e164: '+966501234567', country: 'SA', isPrimary: true),
  ],
);
const _omar = TechnicianProfile(id: 't3', name: 'Omar Din', archived: true);

class _RecordingContactLauncher extends ContactLauncher {
  final calls = <String>[];
  final chats = <String>[];

  @override
  Future<void> call(String e164) async => calls.add(e164);

  @override
  Future<void> openWhatsApp(String e164) async => chats.add(e164);
}

void main() {
  group('TechniciansScreen', () {
    testWidgets('Call and WhatsApp independently use the saved primary phone', (
      tester,
    ) async {
      final launcher = _RecordingContactLauncher();
      await pumpApp(
        tester,
        const TechniciansScreen(),
        surfaceSize: const Size(360, 800),
        overrides: [
          techniciansProvider.overrideWith((ref) => Stream.value(const [_ali])),
          contactLauncherProvider.overrideWithValue(launcher),
        ],
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Call'));
      await tester.pumpAndSettle();
      expect(launcher.calls, ['+923001234567']);
      expect(launcher.chats, isEmpty);
      await tester.tap(find.byTooltip('WhatsApp'));
      await tester.pumpAndSettle();
      expect(launcher.chats, ['+923001234567']);
      expect(find.text('route:/technicians/t1'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders the active roster with phones, WhatsApp buttons and '
        'an archived filter', (tester) async {
      await pumpApp(
        tester,
        const TechniciansScreen(),
        overrides: [
          techniciansProvider.overrideWith(
            (ref) => Stream.value(const [_ali, _bilal, _omar]),
          ),
        ],
      );
      await tester.pump();

      expect(find.text('Ali Raza'), findsOneWidget);
      expect(find.text('Bilal Noor'), findsOneWidget);
      expect(find.text('+92 300 1234567'), findsOneWidget);
      expect(find.text('+966 50 123 4567'), findsOneWidget);
      expect(find.text('Omar Din'), findsNothing);
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is FaIcon &&
              w.icon?.codePoint == FontAwesomeIcons.whatsapp.codePoint,
        ),
        findsNWidgets(2),
      );
      expect(find.text('Active (2)'), findsOneWidget);

      await tester.tap(find.text('Archived (1)'));
      await tester.pump();
      expect(find.text('Omar Din'), findsOneWidget);
      expect(find.text('Ali Raza'), findsNothing);
      await tester.pumpAndSettle();
    });

    testWidgets('search filters by name and by phone digits', (tester) async {
      await pumpApp(
        tester,
        const TechniciansScreen(),
        overrides: [
          techniciansProvider.overrideWith(
            (ref) => Stream.value(const [_ali, _bilal]),
          ),
        ],
      );
      await tester.pump();

      await tester.enterText(find.byType(TextField).first, 'bilal');
      await tester.pump();
      expect(find.text('Bilal Noor'), findsOneWidget);
      expect(find.text('Ali Raza'), findsNothing);

      await tester.enterText(find.byType(TextField).first, '0300');
      await tester.pump();
      expect(find.text('Ali Raza'), findsOneWidget);
      expect(find.text('Bilal Noor'), findsNothing);

      await tester.enterText(find.byType(TextField).first, 'zzz');
      await tester.pump();
      expect(find.text('No technicians match your search'), findsOneWidget);
      await tester.pumpAndSettle();
    });

    testWidgets('empty roster shows the empty state', (tester) async {
      await pumpApp(
        tester,
        const TechniciansScreen(),
        overrides: [
          techniciansProvider.overrideWith(
            (ref) => Stream.value(const <TechnicianProfile>[]),
          ),
        ],
      );
      await tester.pump();

      expect(
        find.text('No technicians yet. Add your first one.'),
        findsOneWidget,
      );
      await tester.pumpAndSettle();
    });

    testWidgets('stream error shows the error card with retry', (tester) async {
      await pumpApp(
        tester,
        const TechniciansScreen(),
        overrides: [
          techniciansProvider.overrideWith(
            (ref) => Stream<List<TechnicianProfile>>.error(
              TechnicianException.loadFailed(),
            ),
          ),
        ],
      );
      await tester.pump();

      expect(
        find.text("Couldn't load your technicians. Please try again."),
        findsOneWidget,
      );
      expect(find.text('Try Again'), findsOneWidget);
      await tester.pumpAndSettle();
    });

    testWidgets('tapping a technician pushes the detail route', (tester) async {
      await pumpApp(
        tester,
        const TechniciansScreen(),
        overrides: [
          techniciansProvider.overrideWith((ref) => Stream.value(const [_ali])),
        ],
      );
      await tester.pump();

      await tester.tap(find.text('Ali Raza'));
      await tester.pumpAndSettle();
      expect(find.text('route:/technicians/t1'), findsOneWidget);
    });

    testWidgets('add FAB opens the form, validates the phone and saves '
        'through the repository', (tester) async {
      final fake = FakeTechnicianRepository();
      await pumpApp(
        tester,
        const TechniciansScreen(),
        surfaceSize: const Size(800, 1200),
        overrides: [
          techniciansProvider.overrideWith(
            (ref) => Stream.value(const <TechnicianProfile>[]),
          ),
          technicianRepositoryProvider.overrideWithValue(fake),
        ],
      );
      await tester.pump();

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      expect(find.text('Add Technician'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).at(0), 'New Guy');
      await tester.enterText(find.byType(TextFormField).at(1), '12');
      await tester.tap(find.text('Save'));
      await tester.pump();
      expect(
        find.text('Enter a valid Pakistan mobile number (03XX XXXXXXX)'),
        findsOneWidget,
      );
      expect(fake.saved, isEmpty);

      await tester.enterText(find.byType(TextFormField).at(1), '03001234567');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(fake.saved, hasLength(1));
      expect(fake.saved.single.name, 'New Guy');
      expect(fake.saved.single.archived, isFalse);
      expect(fake.saved.single.phones.single.e164, '+923001234567');
      expect(find.text('Technician saved'), findsOneWidget);

      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
    });
  });
}
