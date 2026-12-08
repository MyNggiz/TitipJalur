import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:titip_jalur/controllers/errand_feed_notifier.dart';
import 'package:titip_jalur/models/errand_model.dart';
import 'package:titip_jalur/repositories/errand_repository.dart';
import 'package:titip_jalur/screens/create_errand_screen.dart';
import 'package:titip_jalur/services/app_notification_service.dart';
import 'package:titip_jalur/services/geo_location_service.dart';
import 'package:titip_jalur/theme/app_design_tokens.dart';
import 'package:titip_jalur/widgets/app_text_field.dart';
import 'package:titip_jalur/widgets/location_map_picker.dart';

class _ScriptedGeoService implements IGeoLocationService {
  final List<GeoCoordinates> sequence;
  final bool ready;
  int _index = 0;

  _ScriptedGeoService({
    this.sequence = const [
      GeoCoordinates(latitude: -7.3117, longitude: 112.7275),
    ],
    this.ready = true,
  });

  @override
  Future<bool> isLocationServiceReady() async => ready;

  @override
  Future<GeoCoordinates> getCurrentLocation() async {
    final coord = sequence[_index < sequence.length ? _index : sequence.length - 1];
    _index++;
    return coord;
  }

  @override
  double calculateDistanceKm({
    required double startLatitude,
    required double startLongitude,
    required double endLatitude,
    required double endLongitude,
  }) {
    return GeoLocationService().calculateDistanceKm(
      startLatitude: startLatitude,
      startLongitude: startLongitude,
      endLatitude: endLatitude,
      endLongitude: endLongitude,
    );
  }
}

class _SilentNotificationService implements IAppNotificationService {
  @override
  Future<void> initialize() async {}

  @override
  Future<void> showOrderCreatedNotification({
    required String item,
    required int tip,
  }) async {}

  @override
  Future<void> showOrderAcceptedNotification({
    required String item,
    required String runnerName,
  }) async {}

  @override
  Future<void> showOrderCompletedNotification({
    required String item,
    bool hasProofOfDelivery = true,
  }) async {}
}

Widget _buildCreateFormHost({
  required IGeoLocationService geoService,
  required ErrandRepositoryImpl repo,
}) {
  final feedNotifier = ErrandFeedNotifier(repo);
  return ProviderScope(
    overrides: [
      geoLocationServiceProvider.overrideWithValue(geoService),
      errandRepositoryProvider.overrideWithValue(repo),
      errandFeedNotifierProvider.overrideWith((ref) => feedNotifier),
      appNotificationServiceProvider.overrideWithValue(
        _SilentNotificationService(),
      ),
    ],
    child: MaterialApp(
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppDesignTokens.primaryEmerald,
          primary: AppDesignTokens.primaryEmerald,
        ),
      ),
      home: Scaffold(
        body: Builder(
          builder: (ctx) => Center(
            child: ElevatedButton(
              onPressed: () {
                Navigator.of(ctx).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const CreateErrandScreen(),
                  ),
                );
              },
              child: const Text('Buka Form Titipan'),
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('P13 Map Picker Integration on CreateErrandScreen', () {
    testWidgets(
      'renders emerald map pin controls with zero overflow on 360px screen',
      (tester) async {
        tester.view.physicalSize = const Size(360, 780);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final repo = ErrandRepositoryImpl(initialErrands: []);
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              geoLocationServiceProvider.overrideWithValue(
                _ScriptedGeoService(ready: false),
              ),
              errandRepositoryProvider.overrideWithValue(repo),
            ],
            child: const MaterialApp(home: CreateErrandScreen()),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Geser Pin Ambil di Peta'), findsOneWidget);
        expect(find.text('Geser Pin Antar di Peta'), findsOneWidget);
        expect(find.byTooltip('Gunakan Koordinat GPS Kampus'), findsOneWidget);
        expect(find.byTooltip('Gunakan Koordinat GPS Tujuan Antar'), findsOneWidget);
      },
    );

    testWidgets(
      'opens map picker for Pickup, shifts via campus preset, and populates default pickup text & active chip',
      (tester) async {
        final repo = ErrandRepositoryImpl(initialErrands: []);
        await tester.pumpWidget(
          _buildCreateFormHost(
            geoService: _ScriptedGeoService(ready: false),
            repo: repo,
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Buka Form Titipan'));
        await tester.pumpAndSettle();

        final pickPickupBtn = find.text('Geser Pin Ambil di Peta');
        await tester.ensureVisible(pickPickupBtn);
        await tester.tap(pickPickupBtn);
        await tester.pumpAndSettle();

        expect(find.byType(LocationMapPickerScreen), findsOneWidget);
        expect(find.text('Geser Pin Lokasi Pengambilan'), findsOneWidget);
        expect(find.text('-7.3117, 112.7275'), findsOneWidget);

        await tester.tap(find.text('Gedung C RPL'));
        await tester.pumpAndSettle();
        expect(find.text('-7.3125, 112.7286'), findsOneWidget);

        await tester.tap(find.byKey(const Key('map_confirm_button')));
        await tester.pumpAndSettle();

        expect(find.byType(LocationMapPickerScreen), findsNothing);
        expect(
          find.text('Pin lokasi pengambilan dari peta berhasil disematkan!'),
          findsOneWidget,
        );
        expect(
          find.text('Kantin Kampus UNESA (-7.3125, 112.7286)'),
          findsOneWidget,
        );
        expect(find.text('GPS Pengambilan Aktif'), findsOneWidget);
      },
    );

    testWidgets(
      'opens map picker for Dropoff with Pickup preview marker, preserves custom label, and saves ErrandModel coordinates & distanceKm',
      (tester) async {
        final repo = ErrandRepositoryImpl(initialErrands: []);
        await tester.pumpWidget(
          _buildCreateFormHost(
            geoService: _ScriptedGeoService(ready: false),
            repo: repo,
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Buka Form Titipan'));
        await tester.pumpAndSettle();

        await tester.enterText(
          find.widgetWithText(AppTextField, 'Nama Barang / Pesanan'),
          'Paket Modul Praktikum',
        );

        // 1. Set Pickup on map using Kantin Pusat preset (-7.3117, 112.7275)
        final pickPickupBtn = find.text('Geser Pin Ambil di Peta');
        await tester.ensureVisible(pickPickupBtn);
        await tester.tap(pickPickupBtn);
        await tester.pumpAndSettle();

        await tester.tap(find.text('Kantin Pusat'));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('map_confirm_button')));
        await tester.pumpAndSettle();

        // 2. Enter custom Dropoff text and fine-tune coordinates via map picker
        await tester.enterText(
          find.widgetWithText(AppTextField, 'Lokasi Tujuan Pengantaran (Dropoff)'),
          'Gerbang Selatan UNESA',
        );
        await tester.pumpAndSettle();

        final pickDropoffBtn = find.text('Geser Pin Antar di Peta');
        await tester.ensureVisible(pickDropoffBtn);
        await tester.tap(pickDropoffBtn);
        await tester.pumpAndSettle();

        expect(find.byType(LocationMapPickerScreen), findsOneWidget);
        expect(find.text('Geser Pin Lokasi Tujuan Antar'), findsOneWidget);
        // Pickup marker preview must be shown on the dropoff map
        expect(find.text('Titik Ambil'), findsOneWidget);

        await tester.tap(find.text('Gerbang Utama'));
        await tester.pumpAndSettle();
        expect(find.text('-7.3180, 112.7235'), findsOneWidget);

        await tester.tap(find.byKey(const Key('map_confirm_button')));
        await tester.pumpAndSettle();

        // Custom place label must remain intact
        expect(find.text('Gerbang Selatan UNESA'), findsOneWidget);
        expect(find.textContaining('Titik Antar Saya'), findsNothing);
        expect(find.text('GPS Tujuan Antar Aktif'), findsOneWidget);

        // Submit form and verify persisted ErrandModel
        final submitBtn = find.text('Kirim Permintaan Titipan');
        await tester.ensureVisible(submitBtn);
        await tester.tap(submitBtn);
        await tester.pumpAndSettle();

        final createdList = await tester.runAsync(() => repo.getErrands());
        expect(createdList, hasLength(1));
        final ErrandModel created = createdList!.first;

        expect(created.pickup, 'Kantin Kampus UNESA (-7.3117, 112.7275)');
        expect(created.dropoff, 'Gerbang Selatan UNESA');
        expect(created.latitude, closeTo(-7.3117, 0.0001));
        expect(created.longitude, closeTo(112.7275, 0.0001));
        expect(created.dropoffLatitude, closeTo(-7.3180, 0.0001));
        expect(created.dropoffLongitude, closeTo(112.7235, 0.0001));

        final expectedDistance = GeoLocationService().calculateDistanceKm(
          startLatitude: -7.3117,
          startLongitude: 112.7275,
          endLatitude: -7.3180,
          endLongitude: 112.7235,
        );
        expect(created.distanceKm, equals(expectedDistance));
      },
    );

    testWidgets(
      'tapping active GPS chips reopens map picker at existing coordinates and updates template text',
      (tester) async {
        final fakeGeo = _ScriptedGeoService(
          sequence: const [
            GeoCoordinates(latitude: -7.3112, longitude: 112.7279),
            GeoCoordinates(latitude: -7.3140, longitude: 112.7310),
          ],
          ready: true,
        );
        final repo = ErrandRepositoryImpl(initialErrands: []);
        await tester.pumpWidget(
          _buildCreateFormHost(geoService: fakeGeo, repo: repo),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Buka Form Titipan'));
        await tester.pumpAndSettle();

        // Capture both GPS points via suffix buttons first
        await tester.tap(find.byTooltip('Gunakan Koordinat GPS Kampus'));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Gunakan Koordinat GPS Tujuan Antar'));
        await tester.pumpAndSettle();

        // Reopen pickup map picker by tapping 'GPS Pengambilan Aktif' chip
        final pickupChip = find.text('GPS Pengambilan Aktif');
        await tester.ensureVisible(pickupChip);
        await tester.tap(pickupChip);
        await tester.pumpAndSettle();

        expect(find.byType(LocationMapPickerScreen), findsOneWidget);
        expect(find.text('-7.3112, 112.7279'), findsOneWidget);
        expect(find.text('Tujuan Antar'), findsOneWidget);

        await tester.tap(find.text('Perpustakaan'));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('map_confirm_button')));
        await tester.pumpAndSettle();

        expect(
          find.text('Kantin Kampus UNESA (-7.3109, 112.7269)'),
          findsOneWidget,
        );

        // Reopen dropoff map picker by tapping 'GPS Tujuan Antar Aktif' chip
        final dropoffChip = find.text('GPS Tujuan Antar Aktif');
        await tester.ensureVisible(dropoffChip);
        await tester.tap(dropoffChip);
        await tester.pumpAndSettle();

        expect(find.byType(LocationMapPickerScreen), findsOneWidget);
        expect(find.text('-7.3140, 112.7310'), findsOneWidget);
        expect(find.text('Titik Ambil'), findsOneWidget);

        await tester.tap(find.text('Gedung C RPL'));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('map_confirm_button')));
        await tester.pumpAndSettle();

        expect(
          find.text('Titik Antar Saya (-7.3125, 112.7286)'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'dragging map pin from live GPS shifts coordinates and saves updated ErrandModel',
      (tester) async {
        final fakeGeo = _ScriptedGeoService(
          sequence: const [
            GeoCoordinates(latitude: -7.3145, longitude: 112.7295),
          ],
          ready: true,
        );
        final repo = ErrandRepositoryImpl(initialErrands: []);
        await tester.pumpWidget(
          _buildCreateFormHost(geoService: fakeGeo, repo: repo),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Buka Form Titipan'));
        await tester.pumpAndSettle();

        await tester.enterText(
          find.widgetWithText(AppTextField, 'Nama Barang / Pesanan'),
          'Kopi Susu Gula Aren',
        );
        await tester.enterText(
          find.widgetWithText(AppTextField, 'Lokasi Tujuan Pengantaran (Dropoff)'),
          'Perpustakaan Pusat',
        );

        final pickPickupBtn = find.text('Geser Pin Ambil di Peta');
        await tester.ensureVisible(pickPickupBtn);
        await tester.tap(pickPickupBtn);
        await tester.pumpAndSettle();

        // Starts centered on live GPS when ready == true
        expect(find.text('-7.3145, 112.7295'), findsOneWidget);

        // Drag map to shift pin coordinates
        await tester.drag(
          find.byKey(const Key('location_map_picker_map')),
          const Offset(110, 80),
        );
        await tester.pumpAndSettle();

        final shiftedCoordText = tester
            .widget<Text>(find.byKey(const Key('map_coordinates_readout')))
            .data;
        expect(shiftedCoordText, isNotNull);
        expect(shiftedCoordText, isNot(equals('-7.3145, 112.7295')));

        await tester.tap(find.byKey(const Key('map_confirm_button')));
        await tester.pumpAndSettle();

        expect(
          find.text('Kantin Kampus UNESA ($shiftedCoordText)'),
          findsOneWidget,
        );

        // Also pick dropoff via map
        final pickDropoffBtn = find.text('Geser Pin Antar di Peta');
        await tester.ensureVisible(pickDropoffBtn);
        await tester.tap(pickDropoffBtn);
        await tester.pumpAndSettle();

        await tester.tap(find.text('Perpustakaan'));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('map_confirm_button')));
        await tester.pumpAndSettle();

        final submitBtn = find.text('Kirim Permintaan Titipan');
        await tester.ensureVisible(submitBtn);
        await tester.tap(submitBtn);
        await tester.pumpAndSettle();

        final createdList = await tester.runAsync(() => repo.getErrands());
        expect(createdList, hasLength(1));
        final created = createdList!.first;

        expect(created.latitude, isNotNull);
        expect(created.longitude, isNotNull);
        expect(created.latitude, isNot(closeTo(-7.3145, 0.00001)));
        expect(created.dropoffLatitude, closeTo(-7.3109, 0.0001));
        expect(created.dropoffLongitude, closeTo(112.7269, 0.0001));
        expect(created.distanceKm, greaterThanOrEqualTo(0.0));
      },
    );
  });
}
