import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:titip_jalur/controllers/errand_feed_notifier.dart';
import 'package:titip_jalur/models/errand_model.dart';
import 'package:titip_jalur/repositories/errand_repository.dart';
import 'package:titip_jalur/screens/dashboard_screen.dart';
import 'package:titip_jalur/screens/detail_screen.dart';
import 'package:titip_jalur/screens/errand_orders_page.dart';
import 'package:titip_jalur/services/auth_service.dart';
import 'package:titip_jalur/services/geo_location_service.dart';
import 'package:titip_jalur/theme/app_design_tokens.dart';
import 'package:titip_jalur/widgets/location_map_picker.dart';
import 'package:titip_jalur/widgets/location_verification_card.dart';
import '../font_loader_helper.dart';

class _FakeGeoLocationService extends GeoLocationService {
  final GeoCoordinates currentCoords;
  final bool ready;

  _FakeGeoLocationService({
    this.currentCoords = const GeoCoordinates(
      latitude: -7.3125,
      longitude: 112.7286,
    ),
    this.ready = false,
  });

  @override
  Future<bool> isLocationServiceReady() async => ready;

  @override
  Future<GeoCoordinates> getCurrentLocation() async => currentCoords;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await AuthService.instance.loginAsGuest(role: 'Mahasiswa');
  });

  group('P13 Feed Rute: Geser Peta & Haversine Filtering', () {
    testWidgets(
      'DashboardScreen renders Geser Peta beside Akses Lokasi without overflow on 360px and preserves existing labels',
      (tester) async {
        await loadRealFonts();
        tester.view.physicalSize = const Size(360, 760);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final errands = [
          const ErrandModel(
            id: 'feed_360_1',
            item: 'Es Teh Kampus',
            pickup: 'Kantin Pusat',
            dropoff: 'Gedung C',
            tip: 3000,
            requester: 'Rina',
            distanceKm: 0.8,
            category: 'Kafe',
            latitude: -7.3117,
            longitude: 112.7275,
          ),
        ];

        final repo = ErrandRepositoryImpl(initialErrands: errands);
        final notifier = ErrandFeedNotifier(repo);
        final fakeGeo = _FakeGeoLocationService(ready: false);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              geoLocationServiceProvider.overrideWithValue(fakeGeo),
              errandRepositoryProvider.overrideWithValue(repo),
              errandFeedNotifierProvider.overrideWith((ref) => notifier),
            ],
            child: const MaterialApp(home: DashboardScreen()),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Akses Lokasi'), findsOneWidget);
        expect(find.text('Geser Peta'), findsOneWidget);
        expect(find.byTooltip('Geser Pusat Lokasi di Peta'), findsOneWidget);
        expect(find.byType(FilterChip), findsNWidgets(10));
      },
    );

    testWidgets(
      'tapping Geser Peta opens LocationMapPickerScreen with radius & errand markers, updates _userLocation and recalculates Haversine feed',
      (tester) async {
        final errands = [
          const ErrandModel(
            id: 'err_kantin',
            item: 'Nasi Goreng Kantin Pusat',
            pickup: 'Kantin Pusat',
            dropoff: 'Gedung C RPL',
            tip: 5000,
            requester: 'Adi',
            distanceKm: 4.5, // hidden under default 3.0 km until map center picked
            category: 'Kantin',
            latitude: -7.3117,
            longitude: 112.7275,
          ),
          const ErrandModel(
            id: 'err_far',
            item: 'Paket Luar Kampus',
            pickup: 'Toko Jauh',
            dropoff: 'Asrama Barat',
            tip: 9000,
            requester: 'Bela',
            distanceKm: 0.4, // visible under default 3.0 km before live center set
            category: 'Logistik',
            latitude: -7.3500,
            longitude: 112.7800,
          ),
        ];

        final repo = ErrandRepositoryImpl(initialErrands: errands);
        final notifier = ErrandFeedNotifier(repo);
        final fakeGeo = _FakeGeoLocationService(ready: false);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              geoLocationServiceProvider.overrideWithValue(fakeGeo),
              errandRepositoryProvider.overrideWithValue(repo),
              errandFeedNotifierProvider.overrideWith((ref) => notifier),
            ],
            child: const MaterialApp(home: DashboardScreen()),
          ),
        );
        await tester.pumpAndSettle();

        // Initially uses static distanceKm
        expect(find.text('Paket Luar Kampus'), findsOneWidget);
        expect(find.text('Nasi Goreng Kantin Pusat'), findsNothing);

        // Tap "Geser Peta"
        await tester.tap(find.byKey(const Key('dashboard_map_picker_button')));
        await tester.pumpAndSettle();

        expect(find.byType(LocationMapPickerScreen), findsOneWidget);
        expect(find.text('Geser Pusat Lokasi & Radius'), findsOneWidget);
        expect(find.text('Radius 3.0 km'), findsOneWidget);
        expect(find.text('Terapkan Lokasi Ini'), findsOneWidget);

        // Verify previewMarkers for both errands with coordinates and CircleLayer
        final picker = tester.widget<LocationMapPickerScreen>(
          find.byType(LocationMapPickerScreen),
        );
        expect(picker.radiusKm, equals(3.0));
        expect(picker.previewMarkers, hasLength(2));
        expect(find.byType(CircleLayer), findsOneWidget);

        // Select "Gedung C RPL" preset (-7.3125, 112.7286) and confirm
        await tester.tap(find.text('Gedung C RPL'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Terapkan Lokasi Ini'));
        await tester.pumpAndSettle();

        // Returned to DashboardScreen with updated _userLocation and Haversine distances
        expect(find.byType(LocationMapPickerScreen), findsNothing);
        expect(
          find.textContaining('GPS Ponsel Aktif (-7.3125, 112.7286)'),
          findsOneWidget,
        );
        expect(find.text('Perbarui GPS'), findsOneWidget);
        expect(find.text('GPS Live'), findsOneWidget);
        expect(
          find.textContaining('Pusat lokasi peta diterapkan'),
          findsOneWidget,
        );

        // Haversine distance from -7.3125, 112.7286:
        // err_kantin (-7.3117, 112.7275) ~= 0.1 km (included)
        // err_far (-7.3500, 112.7800) ~= 7.1 km (filtered out)
        expect(find.text('Nasi Goreng Kantin Pusat'), findsOneWidget);
        expect(find.text('Paket Luar Kampus'), findsNothing);
      },
    );

    testWidgets(
      'Geser Peta seeds initialCoordinates from quick GPS when location service is ready',
      (tester) async {
        final repo = ErrandRepositoryImpl(initialErrands: const []);
        final notifier = ErrandFeedNotifier(repo);
        final fakeGeo = _FakeGeoLocationService(
          currentCoords: const GeoCoordinates(
            latitude: -7.3109,
            longitude: 112.7269,
          ),
          ready: true,
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              geoLocationServiceProvider.overrideWithValue(fakeGeo),
              errandRepositoryProvider.overrideWithValue(repo),
              errandFeedNotifierProvider.overrideWith((ref) => notifier),
            ],
            child: const MaterialApp(home: DashboardScreen()),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('dashboard_map_picker_button')));
        await tester.pumpAndSettle();

        expect(find.byType(LocationMapPickerScreen), findsOneWidget);
        expect(find.text('-7.3109, 112.7269'), findsOneWidget);
      },
    );
  });

  group('P13 DetailScreen & ErrandOrdersPage: Lihat / Geser di Peta', () {
    testWidgets(
      'LocationVerificationCard shows Lihat / Geser di Peta only when onOpenMapPressed is provided',
      (tester) async {
        const sample = ErrandModel(
          id: 'card_1',
          item: 'Roti Bakar',
          pickup: 'Kantin',
          dropoff: 'Lab',
          tip: 4000,
          requester: 'Dina',
        );

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: LocationVerificationCard(
                errand: sample,
                geoService: _FakeGeoLocationService(),
                userLocation: null,
                isChecking: false,
                errorMessage: null,
                onVerifyPressed: () {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Lihat / Geser di Peta'), findsNothing);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: LocationVerificationCard(
                errand: sample,
                geoService: _FakeGeoLocationService(),
                userLocation: null,
                isChecking: false,
                errorMessage: null,
                onVerifyPressed: () {},
                onOpenMapPressed: () {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final mapBtnFinder = find.byKey(
          const Key('location_card_open_map_button'),
        );
        expect(mapBtnFinder, findsOneWidget);
        expect(find.text('Lihat / Geser di Peta'), findsOneWidget);

        final elevated = tester.widget<ElevatedButton>(mapBtnFinder);
        final bgColor = elevated.style?.backgroundColor?.resolve({});
        expect(bgColor, equals(AppDesignTokens.primaryEmerald));
        expect(bgColor, isNot(equals(Colors.black)));
      },
    );

    testWidgets(
      'DetailScreen Lihat / Geser di Peta shows pickup & dropoff markers and updates verified position (even without ProviderScope)',
      (tester) async {
        const targetErrand = ErrandModel(
          id: 'detail_map_1',
          item: 'Kopi Susu Gula Aren',
          pickup: 'Kantin Pusat',
          dropoff: 'Gerbang Utama',
          tip: 5000,
          requester: 'Nadia',
          status: OrderStatus.open,
          latitude: -7.3117,
          longitude: 112.7275,
          dropoffLatitude: -7.3180,
          dropoffLongitude: 112.7235,
        );

        // Legacy P3 style without ProviderScope to verify _resolveGeoService() fallback
        await tester.pumpWidget(
          const MaterialApp(
            home: DetailScreen(errand: targetErrand),
          ),
        );
        await tester.pumpAndSettle();

        final openMapBtn = find.text('Lihat / Geser di Peta');
        await tester.ensureVisible(openMapBtn);
        await tester.tap(openMapBtn);
        await tester.pumpAndSettle();

        expect(find.byType(LocationMapPickerScreen), findsOneWidget);
        expect(find.text('Posisi Anda & Rute Titipan'), findsOneWidget);

        final picker = tester.widget<LocationMapPickerScreen>(
          find.byType(LocationMapPickerScreen),
        );
        // Seeded at dropoff (-7.3180, 112.7235) when _userLocation is null
        expect(
          picker.initialCoordinates,
          equals(const GeoCoordinates(latitude: -7.3180, longitude: 112.7235)),
        );
        expect(picker.previewMarkers, hasLength(2));
        expect(
          picker.previewMarkers[0].color,
          equals(AppDesignTokens.primaryEmerald),
        );
        expect(
          picker.previewMarkers[1].color,
          equals(AppDesignTokens.dangerText),
        );

        // Confirm position at dropoff ("Gerbang Utama")
        await tester.tap(find.text('Gunakan Posisi Ini'));
        await tester.pumpAndSettle();

        expect(find.byType(LocationMapPickerScreen), findsNothing);
        expect(
          find.text('Posisi ponsel Anda: -7.3180, 112.7235'),
          findsOneWidget,
        );
        expect(
          find.textContaining('Sesuai lokasi tujuan penitip'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'ErrandOrdersPage completion dialog Lihat / Geser di Peta confirms position without overflow on 360px',
      (tester) async {
        tester.view.physicalSize = const Size(360, 760);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        const acceptedErrand = ErrandModel(
          id: 'orders_map_1',
          item: 'Print Laporan Praktikum',
          pickup: 'Kantin Pusat',
          dropoff: 'Gedung C RPL',
          tip: 7000,
          requester: 'Dimas',
          status: OrderStatus.accepted,
          runnerId: 'usr_mhs_01',
          runnerName: 'Mahasiswa',
          latitude: -7.3117,
          longitude: 112.7275,
          dropoffLatitude: -7.3125,
          dropoffLongitude: 112.7286,
        );

        final repo = ErrandRepositoryImpl(initialErrands: [acceptedErrand]);
        final notifier = ErrandFeedNotifier(repo);
        final fakeGeo = _FakeGeoLocationService(ready: false);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              geoLocationServiceProvider.overrideWithValue(fakeGeo),
              errandRepositoryProvider.overrideWithValue(repo),
              errandFeedNotifierProvider.overrideWith((ref) => notifier),
            ],
            child: const MaterialApp(
              home: Scaffold(body: ErrandOrdersPage()),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Tugas Belanja / Antar'));
        await tester.pumpAndSettle();

        final completeBtn = find.text('Selesaikan Tugas');
        await tester.ensureVisible(completeBtn);
        await tester.tap(completeBtn);
        await tester.pumpAndSettle();

        expect(find.text('Selesaikan Tugas?'), findsOneWidget);
        expect(find.text('Lihat / Geser di Peta'), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.tap(find.text('Lihat / Geser di Peta'));
        await tester.pumpAndSettle();

        expect(find.byType(LocationMapPickerScreen), findsOneWidget);
        expect(find.text('Verifikasi Posisi di Peta'), findsOneWidget);

        // Confirm at seeded dropoff (-7.3125, 112.7286 -> Gedung C RPL)
        await tester.tap(find.text('Gunakan Posisi Ini'));
        await tester.pumpAndSettle();

        expect(find.byType(LocationMapPickerScreen), findsNothing);
        expect(find.text('Selesaikan Tugas?'), findsOneWidget);
        expect(
          find.text('Posisi ponsel Anda: -7.3125, 112.7286'),
          findsOneWidget,
        );
        expect(
          find.textContaining('Sesuai lokasi tujuan penitip'),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      },
    );
  });
}
