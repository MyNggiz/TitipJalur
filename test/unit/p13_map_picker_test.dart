import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:titip_jalur/services/geo_location_service.dart';
import 'package:titip_jalur/theme/app_design_tokens.dart';
import 'package:titip_jalur/widgets/location_map_picker.dart';

class _MockGeoLocationService implements IGeoLocationService {
  GeoCoordinates nextCoordinates;
  Exception? errorToThrow;
  int getCurrentLocationCalls = 0;

  _MockGeoLocationService({
    this.nextCoordinates = const GeoCoordinates(
      latitude: -7.3155,
      longitude: 112.7301,
    ),
  });

  @override
  Future<GeoCoordinates> getCurrentLocation() async {
    getCurrentLocationCalls++;
    final error = errorToThrow;
    if (error != null) throw error;
    return nextCoordinates;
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

  @override
  Future<bool> isLocationServiceReady() async => errorToThrow == null;
}

Widget _wrapApp(Widget child) {
  return MaterialApp(
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppDesignTokens.primaryEmerald,
        primary: AppDesignTokens.primaryEmerald,
      ),
    ),
    home: child,
  );
}

void main() {
  group('P13 Map Picker: Data Contracts & Presets', () {
    test('MapPreviewMarker stores label, coordinates, color, and icon', () {
      const coords = GeoCoordinates(latitude: -7.3112, longitude: 112.7279);
      const marker = MapPreviewMarker(
        label: 'Titik Ambil',
        coordinates: coords,
        color: AppDesignTokens.emeraldDark,
        icon: PhosphorIconsFill.package,
      );

      expect(marker.label, 'Titik Ambil');
      expect(marker.coordinates, coords);
      expect(marker.color, AppDesignTokens.emeraldDark);
      expect(marker.icon, PhosphorIconsFill.package);
    });

    test('campusPresets exposes the 4 Pradita University / Scientia quick locations', () {
      final labels = LocationMapPickerScreen.campusPresets
          .map((preset) => preset.label)
          .toList();

      expect(
        labels,
        equals([
          'Pradita Tower 1',
          'Scientia Business Park',
          'Scientia Square Park',
          'Summarecon Digital Center',
        ]),
      );
    });
  });

  group('P13 Map Picker: Widget Rendering, Controls & GPS', () {
    testWidgets(
      'renders initial coordinates, default tile fallback safely, and >= 48dp emerald confirm button',
      (tester) async {
        const initial = GeoCoordinates(latitude: -7.3134, longitude: 112.7262);

        await tester.pumpWidget(
          _wrapApp(
            LocationMapPickerScreen(
              title: 'Pilih Titik Ambil',
              initialCoordinates: initial,
              geoService: _MockGeoLocationService(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Pilih Titik Ambil'), findsOneWidget);
        expect(find.byType(FlutterMap), findsOneWidget);
        expect(
          find.byKey(const Key('map_coordinates_readout')),
          findsOneWidget,
        );
        expect(find.text('-7.3134, 112.7262'), findsOneWidget);
        expect(find.text('Lokasi GPS Saya'), findsOneWidget);
        expect(find.text('Gunakan Titik Ini'), findsOneWidget);

        // Quick campus preset chips
        expect(find.text('Pradita Tower 1'), findsOneWidget);
        expect(find.text('Scientia Business Park'), findsOneWidget);
        expect(find.text('Scientia Square Park'), findsOneWidget);
        expect(find.text('Summarecon Digital Center'), findsOneWidget);

        // Confirm button >= 48dp and emerald (not black)
        final confirmSize = tester.getSize(
          find.byKey(const Key('map_confirm_button')),
        );
        expect(confirmSize.height, greaterThanOrEqualTo(48.0));

        final elevatedButton = tester.widget<ElevatedButton>(
          find.descendant(
            of: find.byKey(const Key('map_confirm_button')),
            matching: find.byType(ElevatedButton),
          ),
        );
        final bgColor = elevatedButton.style?.backgroundColor?.resolve({});
        expect(bgColor, equals(AppDesignTokens.primaryEmerald));
        expect(bgColor, isNot(equals(Colors.black)));
        expect(bgColor, isNot(equals(AppDesignTokens.inkStrong)));
      },
    );

    testWidgets(
      'defaults to Pradita Tower 1 coordinates when initialCoordinates is null',
      (tester) async {
        await tester.pumpWidget(
          _wrapApp(
            LocationMapPickerScreen(
              geoService: _MockGeoLocationService(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('-6.2598, 106.6179'), findsOneWidget);
        expect(find.text('Titik Terpilih • Pradita Tower 1'), findsOneWidget);
      },
    );

    testWidgets('zoom in (+) and zoom out (-) controls adjust map zoom', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrapApp(
          LocationMapPickerScreen(
            initialZoom: 16.0,
            geoService: _MockGeoLocationService(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('16.0x'), findsOneWidget);

      await tester.tap(find.byKey(const Key('map_zoom_in_button')));
      await tester.pumpAndSettle();
      expect(find.text('17.0x'), findsOneWidget);

      await tester.tap(find.byKey(const Key('map_zoom_out_button')));
      await tester.pumpAndSettle();
      expect(find.text('16.0x'), findsOneWidget);
    });

    testWidgets('tapping campus preset chips moves camera and updates coordinates', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrapApp(
          LocationMapPickerScreen(
            geoService: _MockGeoLocationService(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final sbpChip = find.text('Scientia Business Park');
      await tester.ensureVisible(sbpChip);
      await tester.tap(sbpChip);
      await tester.pumpAndSettle();
      expect(find.text('-6.2584, 106.6162'), findsOneWidget);
      expect(find.text('Titik Terpilih • Scientia Business Park'), findsOneWidget);

      final sdcChip = find.text('Summarecon Digital Center');
      await tester.ensureVisible(sdcChip);
      await tester.tap(sdcChip);
      await tester.pumpAndSettle();
      expect(find.text('-6.2571, 106.6194'), findsOneWidget);
      expect(find.text('Titik Terpilih • Summarecon Digital Center'), findsOneWidget);
    });

    testWidgets('dragging and tapping the map updates selected coordinates', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrapApp(
          LocationMapPickerScreen(
            initialCoordinates: const GeoCoordinates(
              latitude: -6.2598,
              longitude: 106.6179,
            ),
            geoService: _MockGeoLocationService(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final initialText = tester
          .widget<Text>(find.byKey(const Key('map_coordinates_readout')))
          .data;
      expect(initialText, '-6.2598, 106.6179');

      await tester.drag(
        find.byKey(const Key('location_map_picker_map')),
        const Offset(120, 90),
      );
      await tester.pumpAndSettle();

      final afterDragText = tester
          .widget<Text>(find.byKey(const Key('map_coordinates_readout')))
          .data;
      expect(afterDragText, isNot(equals(initialText)));

      // Tap near top-left of map canvas to move pin via onTap
      // (PositionedTapDetector2 waits 250ms for doubleTapDelay before firing onTap)
      final mapTopLeft = tester.getTopLeft(
        find.byKey(const Key('location_map_picker_map')),
      );
      await tester.tapAt(mapTopLeft + const Offset(60, 120));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();

      final afterTapText = tester
          .widget<Text>(find.byKey(const Key('map_coordinates_readout')))
          .data;
      expect(afterTapText, isNot(equals(afterDragText)));
    });

    testWidgets('Lokasi GPS Saya recenters map using IGeoLocationService', (
      tester,
    ) async {
      final mockGeo = _MockGeoLocationService(
        nextCoordinates: const GeoCoordinates(
          latitude: -6.2565,
          longitude: 106.6188,
        ),
      );

      await tester.pumpWidget(
        _wrapApp(
          LocationMapPickerScreen(
            initialCoordinates: const GeoCoordinates(
              latitude: -6.2598,
              longitude: 106.6179,
            ),
            geoService: mockGeo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('map_gps_recenter_button')));
      await tester.pumpAndSettle();

      expect(mockGeo.getCurrentLocationCalls, equals(1));
      expect(find.text('-6.2565, 106.6188'), findsOneWidget);
    });

    testWidgets(
      'Lokasi GPS Saya shows SnackBar and preserves coordinates on permission denial',
      (tester) async {
        final mockGeo = _MockGeoLocationService()
          ..errorToThrow = const LocationPermissionDeniedException();

        await tester.pumpWidget(
          _wrapApp(
            LocationMapPickerScreen(
              initialCoordinates: const GeoCoordinates(
                latitude: -6.2598,
                longitude: 106.6179,
              ),
              geoService: mockGeo,
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('map_gps_recenter_button')));
        await tester.pumpAndSettle();

        expect(mockGeo.getCurrentLocationCalls, equals(1));
        expect(find.text('-6.2598, 106.6179'), findsOneWidget);
        expect(find.byType(SnackBar), findsOneWidget);
        expect(
          find.text('Izin akses lokasi GPS ditolak oleh pengguna.'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'renders optional radiusKm CircleLayer and previewMarkers MarkerLayer',
      (tester) async {
        await tester.pumpWidget(
          _wrapApp(
            LocationMapPickerScreen(
              title: 'Atur Titik & Radius Rute',
              radiusKm: 3.0,
              previewMarkers: const [
                MapPreviewMarker(
                  label: 'Ambil Kantin',
                  coordinates: GeoCoordinates(
                    latitude: -6.2594,
                    longitude: 106.6175,
                  ),
                ),
                MapPreviewMarker(
                  label: 'Antar Gedung C',
                  coordinates: GeoCoordinates(
                    latitude: -6.2584,
                    longitude: 106.6162,
                  ),
                  color: AppDesignTokens.emeraldDark,
                ),
              ],
              geoService: _MockGeoLocationService(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Radius 3.0 km'), findsOneWidget);
        expect(
          find.text('Area radius aktif 3.0 km di sekitar titik pusat'),
          findsOneWidget,
        );
        expect(find.byType(CircleLayer), findsOneWidget);
        final circleLayer = tester.widget<CircleLayer>(find.byType(CircleLayer));
        expect(circleLayer.circles, hasLength(1));
        expect(circleLayer.circles.first.radius, equals(3000.0));
        expect(circleLayer.circles.first.useRadiusInMeter, isTrue);

        expect(find.byType(MarkerLayer), findsOneWidget);
        expect(find.text('Ambil Kantin'), findsOneWidget);
        expect(find.text('Antar Gedung C'), findsOneWidget);
      },
    );

    testWidgets(
      'allowPinSelection=false locks coordinates while still allowing zoom inspection',
      (tester) async {
        await tester.pumpWidget(
          _wrapApp(
            LocationMapPickerScreen(
              initialCoordinates: const GeoCoordinates(
                latitude: -7.3125,
                longitude: 112.7286,
              ),
              allowPinSelection: false,
              confirmLabel: 'Tutup Peta',
              geoService: _MockGeoLocationService(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Pratinjau area & titik lokasi'), findsOneWidget);
        expect(find.text('Pradita Tower 1'), findsNothing);
        expect(find.text('-7.3125, 112.7286'), findsOneWidget);

        await tester.drag(
          find.byKey(const Key('location_map_picker_map')),
          const Offset(90, 90),
        );
        await tester.pumpAndSettle();

        // Readout stays locked to initialCoordinates in read-only mode
        expect(find.text('-7.3125, 112.7286'), findsOneWidget);
      },
    );

    testWidgets(
      'showLocationMapPicker returns adjusted GeoCoordinates on confirm and null on back',
      (tester) async {
        GeoCoordinates? pickedResult;
        bool hasReturned = false;
        final mockGeo = _MockGeoLocationService();

        await tester.pumpWidget(
          _wrapApp(
            Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () async {
                      final res = await showLocationMapPicker(
                        context,
                        title: 'Pilih Titik Antar',
                        initialCoordinates: const GeoCoordinates(
                          latitude: -6.2598,
                          longitude: 106.6179,
                        ),
                        geoService: mockGeo,
                      );
                      pickedResult = res;
                      hasReturned = true;
                    },
                    child: const Text('Buka Peta'),
                  ),
                ),
              ),
            ),
          ),
        );

        // Open picker, choose Scientia Business Park preset, and confirm
        await tester.tap(find.text('Buka Peta'));
        await tester.pumpAndSettle();

        final sbpPreset = find.text('Scientia Business Park');
        await tester.ensureVisible(sbpPreset);
        await tester.tap(sbpPreset);
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('map_confirm_button')));
        await tester.pumpAndSettle();

        expect(hasReturned, isTrue);
        expect(pickedResult, isNotNull);
        expect(pickedResult!.latitude, closeTo(-6.2584, 0.0001));
        expect(pickedResult!.longitude, closeTo(106.6162, 0.0001));

        // Open again and press Back -> returns null
        hasReturned = false;
        await tester.tap(find.text('Buka Peta'));
        await tester.pumpAndSettle();

        await tester.tap(find.byTooltip('Kembali'));
        await tester.pumpAndSettle();

        expect(hasReturned, isTrue);
        expect(pickedResult, isNull);
      },
    );
  });
}
