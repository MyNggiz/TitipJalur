import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:titip_jalur/app.dart';
import 'package:titip_jalur/models/errand_model.dart';
import 'package:titip_jalur/routes/app_routes.dart';
import 'package:titip_jalur/screens/detail_screen.dart';
import 'package:titip_jalur/screens/profile_screen.dart';
import 'package:titip_jalur/widgets/app_text_field.dart';
import 'package:titip_jalur/widgets/errand_card.dart';
import 'package:titip_jalur/widgets/primary_button.dart';
import 'package:titip_jalur/widgets/state_view.dart';

void main() {
  group('Tugas P3: Prototype, Routing, and Reusable Widgets Tests', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    testWidgets('Renders LoginScreen on startup with logo, fields, and login buttons',
        (tester) async {
      await tester.pumpWidget(const ProviderScope(child: TitipJalurApp()));
      await tester.pumpAndSettle();

      // Check branding
      expect(find.text('TitipJalur'), findsOneWidget);
      expect(find.textContaining('Ekosistem Komuter Rendah Emisi'), findsOneWidget);

      // Check fields
      expect(find.text('Email Kampus'), findsOneWidget);
      expect(find.text('Kata Sandi'), findsOneWidget);

      // Check action buttons (production ready: no instant demo login button)
      expect(find.text('Masuk'), findsOneWidget);
      expect(find.text('Daftar Akun'), findsOneWidget);
      expect(find.text('Masuk Instan (Akses Mahasiswa)'), findsNothing);
    });

    testWidgets('Navigation from LoginScreen to DashboardScreen via real credentials',
        (tester) async {
      await tester.pumpWidget(const ProviderScope(child: TitipJalurApp()));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Email Kampus'),
        'fahrel.hafiz@student.pradita.ac.id',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Kata Sandi'),
        '123456',
      );
      final loginBtn = find.widgetWithText(ElevatedButton, 'Masuk');
      await tester.ensureVisible(loginBtn);
      await tester.tap(loginBtn);
      await tester.pumpAndSettle();

      // Should arrive at Homepage with welcome greeting
      expect(find.textContaining('Halo,'), findsOneWidget);
      expect(find.text('Ringkasan Ekosistem Kampus'), findsOneWidget);

      // Switch to Feed Rute tab to verify feed elements
      await tester.tap(find.text('Feed Rute'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Radius Pengantaran:'), findsOneWidget);
      expect(find.byType(Slider), findsOneWidget);
      expect(find.text('Kantin'), findsWidgets);
    });

    testWidgets('Navigation from DashboardScreen to DetailScreen with ErrandModel argument',
        (tester) async {
      final sampleErrand = ErrandModel(
        id: 'test_01',
        item: 'Ayam Geprek Sambal Matah',
        pickup: 'Kantin FTI',
        dropoff: 'Lab RPL Gedung B',
        tip: 6000,
        requester: 'Naufal',
        status: OrderStatus.open,
        distanceKm: 0.5,
        category: 'Kantin',
      );

      await tester.pumpWidget(
        MaterialApp(
          onGenerateRoute: AppRoutes.onGenerateRoute,
          home: DetailScreen(errand: sampleErrand),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Detail Permintaan Titipan'), findsOneWidget);
      expect(find.text('Ayam Geprek Sambal Matah'), findsOneWidget);
      expect(find.text('Kantin FTI'), findsOneWidget);
      expect(find.text('Lab RPL Gedung B'), findsOneWidget);
      expect(find.text('Rp 6.000'), findsOneWidget);
      expect(find.text('Bantu Teman (Ambil Titipan Ini)'), findsOneWidget);
    });

    testWidgets('Navigation to ProfileScreen displays user info and stats',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          onGenerateRoute: AppRoutes.onGenerateRoute,
          home: ProfileScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Profil Komuter'), findsOneWidget);
      expect(find.text('Titipan Selesai'), findsOneWidget);
      expect(find.text('Tip Terkumpul'), findsOneWidget);
      expect(find.text('Keluar dari Akun'), findsOneWidget);
    });

    testWidgets('Reusable widgets: PrimaryButton, AppTextField, ErrandCard, and StateView',
        (tester) async {
      bool buttonPressed = false;
      final sampleErrand = ErrandModel(
        id: 'c1',
        item: 'Kopi Susu Dingin',
        pickup: 'Kantin Utama',
        dropoff: 'Perpustakaan Lt. 2',
        tip: 4000,
        requester: 'Fahrel',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  PrimaryButton(
                    label: 'Test Button',
                    onPressed: () => buttonPressed = true,
                  ),
                  const AppTextField(
                    label: 'Test Input',
                    hint: 'Enter text here',
                  ),
                  ErrandCard(
                    errand: sampleErrand,
                  ),
                  const EmptyStateView(
                    title: 'Kosong',
                    message: 'Tidak ada data',
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Test Button'), findsOneWidget);
      await tester.tap(find.text('Test Button'));
      expect(buttonPressed, isTrue);

      expect(find.text('Test Input'), findsOneWidget);
      expect(find.text('Kopi Susu Dingin'), findsOneWidget);
      expect(find.text('Kosong'), findsOneWidget);
    });
  });
}
