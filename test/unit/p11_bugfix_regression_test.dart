import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:titip_jalur/app.dart';
import 'package:titip_jalur/models/errand_model.dart';
import 'package:titip_jalur/models/user_model.dart';
import 'package:titip_jalur/repositories/errand_repository.dart';
import 'package:titip_jalur/routes/app_routes.dart';
import 'package:titip_jalur/screens/account_settings_screen.dart';
import 'package:titip_jalur/screens/create_errand_screen.dart';
import 'package:titip_jalur/screens/dashboard_screen.dart';
import 'package:titip_jalur/screens/detail_screen.dart';
import 'package:titip_jalur/screens/errand_orders_page.dart';
import 'package:titip_jalur/screens/homepage_screen.dart';
import 'package:titip_jalur/screens/login_screen.dart';
import 'package:titip_jalur/screens/main_shell_screen.dart';
import 'package:titip_jalur/services/auth_service.dart';
import 'package:titip_jalur/services/errand_local_storage_service.dart';
import 'package:titip_jalur/services/geo_location_service.dart';
import 'package:titip_jalur/services/user_preferences_service.dart';
import 'package:titip_jalur/controllers/errand_feed_notifier.dart';
import 'package:titip_jalur/widgets/app_text_field.dart';
import 'package:titip_jalur/widgets/bento_motion.dart';
import 'package:titip_jalur/widgets/errand_card.dart';
import 'package:titip_jalur/widgets/location_verification_card.dart';
import 'package:titip_jalur/widgets/motion_graphics.dart';
import '../font_loader_helper.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('P11 Bug #1 Regression: Session Restoration on Startup', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await AuthService.instance.logout();
    });

    test('1.1 restoreSession() returns null when no session is saved', () async {
      final user = await AuthService.instance.restoreSession(force: true);
      expect(user, isNull);
      expect(AuthService.instance.isAuthenticated, isFalse);
    });

    test('1.2 loginAsGuest() persists session and restoreSession(force: true) recovers it', () async {
      await AuthService.instance.loginAsGuest(role: 'Mahasiswa');
      AuthService.instance.resetForTest();
      expect(AuthService.instance.currentUser, isNull);

      final restored = await AuthService.instance.restoreSession(force: true);
      expect(restored, isNotNull);
      expect(restored!.id, equals('usr_mhs_01'));
      expect(restored.role, equals('Mahasiswa'));
      expect(AuthService.instance.isAuthenticated, isTrue);
    });

    test('1.3 login() persists user email and role across simulated restart', () async {
      await AuthService.instance.login('budi@kampus.ac.id', 'secret123', role: 'Runner');
      AuthService.instance.resetForTest();

      final restored = await AuthService.instance.restoreSession(force: true);
      expect(restored, isNotNull);
      expect(restored!.email, equals('budi@kampus.ac.id'));
      expect(restored.role, equals('Runner'));
      expect(AuthService.instance.isRunner, isTrue);
    });

    test('1.4 switchRole() persists updated role across simulated restart', () async {
      await AuthService.instance.loginAsGuest(role: 'Mahasiswa');
      await AuthService.instance.switchRole('Runner');
      AuthService.instance.resetForTest();

      final restored = await AuthService.instance.restoreSession(force: true);
      expect(restored, isNotNull);
      expect(restored!.role, equals('Runner'));
    });

    test('1.5 logout() removes persisted session so restoreSession returns null', () async {
      await AuthService.instance.loginAsGuest();
      await AuthService.instance.logout();
      AuthService.instance.resetForTest();

      final restored = await AuthService.instance.restoreSession(force: true);
      expect(restored, isNull);
      expect(AuthService.instance.isAuthenticated, isFalse);
    });

    test('1.6 restoreSession() handles corrupted JSON gracefully without throwing', () async {
      SharedPreferences.setMockInitialValues({
        'titip_jalur_active_user_session': '{corrupted-json',
      });
      AuthService.instance.resetForTest();

      final restored = await AuthService.instance.restoreSession(force: true);
      expect(restored, isNull);
      expect(AuthService.instance.isAuthenticated, isFalse);
    });

    test('1.7 restoreSession() handles empty string session gracefully', () async {
      SharedPreferences.setMockInitialValues({
        'titip_jalur_active_user_session': '',
      });
      AuthService.instance.resetForTest();

      final restored = await AuthService.instance.restoreSession(force: true);
      expect(restored, isNull);
    });

    test('1.8 TitipJalurApp resolves initialRoute to login when unauthenticated', () async {
      await AuthService.instance.logout();
      expect(TitipJalurApp.resolveInitialRoute(), equals(AppRoutes.login));
    });

    test('1.9 TitipJalurApp resolves initialRoute to home when session is restored', () async {
      await AuthService.instance.loginAsGuest();
      expect(TitipJalurApp.resolveInitialRoute(), equals(AppRoutes.home));
    });

    test('1.10 setCurrentUser() persists custom UserModel across restart', () async {
      const customUser = UserModel(
        id: 'usr_custom_99',
        name: 'Siti Aminah',
        email: 'siti@kampus.ac.id',
        role: 'Mahasiswa',
      );
      await AuthService.instance.setCurrentUser(customUser);
      AuthService.instance.resetForTest();

      final restored = await AuthService.instance.restoreSession(force: true);
      expect(restored?.id, equals('usr_custom_99'));
      expect(restored?.name, equals('Siti Aminah'));
    });

    test('1.11 isRequester is true when restored role is Mahasiswa', () async {
      await AuthService.instance.loginAsGuest(role: 'Mahasiswa');
      AuthService.instance.resetForTest();
      await AuthService.instance.restoreSession(force: true);
      expect(AuthService.instance.isRequester, isTrue);
      expect(AuthService.instance.isRunner, isFalse);
    });

    test('1.12 isRunner is true when restored role is Komuter', () async {
      await AuthService.instance.loginAsGuest(role: 'Komuter');
      AuthService.instance.resetForTest();
      await AuthService.instance.restoreSession(force: true);
      expect(AuthService.instance.isRunner, isTrue);
      expect(AuthService.instance.isRequester, isFalse);
    });
  });

  group('P11 Bug #2 Regression: Empty Errand List Persistence Across Restarts', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('2.1 Saving empty list and reloading via new ErrandRepositoryImpl keeps list empty', () async {
      final storage1 = ErrandLocalStorageService();
      await storage1.saveErrands([]);

      final repoAfterRestart = ErrandRepositoryImpl(localStorageService: ErrandLocalStorageService());
      final loaded = await repoAfterRestart.getErrands();

      expect(loaded, isEmpty);
    });

    test('2.2 Deleting all errands persists empty state across repository restart', () async {
      const onlyOrder = ErrandModel(
        id: 'err_only_1',
        item: 'Teh Botol',
        pickup: 'Kantin',
        dropoff: 'Lab',
        tip: 2000,
        requester: 'Rina',
      );
      final storage = ErrandLocalStorageService();
      await storage.saveErrands([onlyOrder]);

      final repo1 = ErrandRepositoryImpl(localStorageService: storage);
      final initial = await repo1.getErrands();
      expect(initial, hasLength(1));

      await repo1.deleteErrand('err_only_1');

      final repo2 = ErrandRepositoryImpl(localStorageService: ErrandLocalStorageService());
      final afterRestart = await repo2.getErrands();
      expect(afterRestart, isEmpty);
    });

    test('2.3 loadErrands() returns empty list when storage explicitly holds "[]"', () async {
      SharedPreferences.setMockInitialValues({
        ErrandLocalStorageService.storageKey: '[]',
      });
      final storage = ErrandLocalStorageService();
      final loaded = await storage.loadErrands();
      expect(loaded, isEmpty);
    });

    test('2.4 loadErrands() seeds initial errands only when storage key is absent', () async {
      SharedPreferences.setMockInitialValues({});
      final storage = ErrandLocalStorageService();
      final loaded = await storage.loadErrands();
      expect(loaded, isNotEmpty);
    });

    test('2.5 Second getErrands() call on same repository does not re-seed mock data', () async {
      final storage = ErrandLocalStorageService();
      await storage.saveErrands([]);

      final repo = ErrandRepositoryImpl(localStorageService: storage);
      expect(await repo.getErrands(), isEmpty);
      expect(await repo.getErrands(), isEmpty);
    });

    test('2.6 Creating an errand after empty state persists only that errand across restart', () async {
      final storage = ErrandLocalStorageService();
      await storage.saveErrands([]);

      final repo1 = ErrandRepositoryImpl(localStorageService: storage);
      expect(await repo1.getErrands(), isEmpty);

      await repo1.createErrand(
        const ErrandModel(
          id: 'err_new_1',
          item: 'Roti Bakar',
          pickup: 'Kantin',
          dropoff: 'Perpus',
          tip: 3000,
          requester: 'Andi',
        ),
      );

      final repo2 = ErrandRepositoryImpl(localStorageService: ErrandLocalStorageService());
      final reloaded = await repo2.getErrands();
      expect(reloaded, hasLength(1));
      expect(reloaded.first.id, equals('err_new_1'));
    });

    test('2.7 ErrandRepositoryImpl with simulateEmpty returns empty without overwriting storage', () async {
      const order = ErrandModel(
        id: 'err_keep_1',
        item: 'Air Mineral',
        pickup: 'Kantin',
        dropoff: 'Kelas',
        tip: 2000,
        requester: 'Dina',
      );
      final storage = ErrandLocalStorageService();
      await storage.saveErrands([order]);

      final repo = ErrandRepositoryImpl(localStorageService: storage);
      expect(await repo.getErrands(simulateEmpty: true), isEmpty);
      expect(await repo.getErrands(), hasLength(1));
    });

    test('2.8 Deleting non-existent ID does not alter persisted empty list', () async {
      final storage = ErrandLocalStorageService();
      await storage.saveErrands([]);
      final repo = ErrandRepositoryImpl(localStorageService: storage);
      await repo.getErrands();
      await expectLater(repo.deleteErrand('non_existent'), throwsException);
      expect(await repo.getErrands(), isEmpty);
    });

    test('2.9 Repository initialized with empty initialErrands respects empty local storage', () async {
      final storage = ErrandLocalStorageService();
      await storage.saveErrands([]);
      final repo = ErrandRepositoryImpl(initialErrands: [], localStorageService: storage);
      expect(await repo.getErrands(), isEmpty);
    });

    test('2.10 Repository initialized without initialErrands still respects empty local storage', () async {
      SharedPreferences.setMockInitialValues({
        ErrandLocalStorageService.storageKey: '[]',
      });
      final repo = ErrandRepositoryImpl(localStorageService: ErrandLocalStorageService());
      expect(await repo.getErrands(), isEmpty);
    });

    test('2.11 saveErrands([]) followed by loadErrands() does not return mock data', () async {
      final storage = ErrandLocalStorageService();
      await storage.saveErrands([]);
      final loaded = await storage.loadErrands();
      expect(loaded, isEmpty);
    });

    test('2.12 clear() resets storage key so subsequent loadErrands() re-seeds defaults', () async {
      final storage = ErrandLocalStorageService();
      await storage.saveErrands([]);
      expect(await storage.loadErrands(), isEmpty);
      await storage.clear();
      expect(await storage.loadErrands(), isNotEmpty);
    });
  });

  group('P11 Bug #3 Regression: Local Storage Failure Propagation', () {
    test('3.1 saveErrands() throws LocalStorageException when SharedPreferences is unavailable', () async {
      final failingStorage = ErrandLocalStorageService(
        prefsProvider: () async => null,
      );

      await expectLater(
        failingStorage.saveErrands([]),
        throwsA(isA<LocalStorageException>()),
      );
    });

    test('3.2 saveErrands() throws LocalStorageException when prefsProvider throws', () async {
      final failingStorage = ErrandLocalStorageService(
        prefsProvider: () async => throw Exception('Disk full'),
      );

      await expectLater(
        failingStorage.saveErrands([]),
        throwsA(isA<LocalStorageException>()),
      );
    });

    test('3.3 clear() throws LocalStorageException when SharedPreferences is unavailable', () async {
      final failingStorage = ErrandLocalStorageService(
        prefsProvider: () async => null,
      );

      await expectLater(
        failingStorage.clear(),
        throwsA(isA<LocalStorageException>()),
      );
    });

    test('3.4 ErrandRepositoryImpl.createErrand() surfaces LocalStorageException on save failure', () async {
      final failingStorage = ErrandLocalStorageService(
        prefsProvider: () async => null,
      );
      final repo = ErrandRepositoryImpl(localStorageService: failingStorage);

      const order = ErrandModel(
        id: 'err_fail_save_1',
        item: 'Nasi Goreng',
        pickup: 'Kantin',
        dropoff: 'Lab',
        tip: 5000,
        requester: 'Budi',
      );

      await expectLater(
        repo.createErrand(order),
        throwsA(isA<LocalStorageException>()),
      );
    });

    test('3.5 ErrandRepositoryImpl.acceptErrand() surfaces LocalStorageException on save failure', () async {
      final failingStorage = ErrandLocalStorageService(
        prefsProvider: () async => null,
      );
      const order = ErrandModel(
        id: 'err_fail_accept_1',
        item: 'Es Jeruk',
        pickup: 'Kantin',
        dropoff: 'Perpus',
        tip: 3000,
        requester: 'Ani',
      );
      final repo = ErrandRepositoryImpl(
        initialErrands: [order],
        localStorageService: failingStorage,
      );

      await expectLater(
        repo.acceptErrand('err_fail_accept_1', runnerName: 'Budi'),
        throwsA(isA<LocalStorageException>()),
      );
    });

    test('3.6 ErrandRepositoryImpl.completeErrand() surfaces LocalStorageException on save failure', () async {
      final failingStorage = ErrandLocalStorageService(
        prefsProvider: () async => null,
      );
      const order = ErrandModel(
        id: 'err_fail_complete_1',
        item: 'Kopi Hitam',
        pickup: 'Kantin',
        dropoff: 'Lab',
        tip: 3000,
        requester: 'Ani',
        status: OrderStatus.accepted,
      );
      final repo = ErrandRepositoryImpl(
        initialErrands: [order],
        localStorageService: failingStorage,
      );

      await expectLater(
        repo.completeErrand('err_fail_complete_1'),
        throwsA(isA<LocalStorageException>()),
      );
    });

    test('3.7 ErrandRepositoryImpl.deleteErrand() surfaces LocalStorageException on save failure', () async {
      final failingStorage = ErrandLocalStorageService(
        prefsProvider: () async => null,
      );
      const order = ErrandModel(
        id: 'err_fail_del_1',
        item: 'Bakso',
        pickup: 'Kantin',
        dropoff: 'Kelas',
        tip: 4000,
        requester: 'Ani',
      );
      final repo = ErrandRepositoryImpl(
        initialErrands: [order],
        localStorageService: failingStorage,
      );

      await expectLater(
        repo.deleteErrand('err_fail_del_1'),
        throwsA(isA<LocalStorageException>()),
      );
    });

    test('3.8 LocalStorageException has descriptive Indonesian message', () {
      const ex = LocalStorageException('Penyimpanan lokal tidak tersedia');
      expect(ex.toString(), contains('Penyimpanan lokal tidak tersedia'));
    });

    test('3.9 createErrand() rolls back in-memory list if saveErrands() throws', () async {
      final failingStorage = ErrandLocalStorageService(
        prefsProvider: () async => null,
      );
      final repo = ErrandRepositoryImpl(
        initialErrands: [],
        localStorageService: failingStorage,
      );

      const order = ErrandModel(
        id: 'err_rollback_1',
        item: 'Mie Ayam',
        pickup: 'Kantin',
        dropoff: 'Lab',
        tip: 4000,
        requester: 'Budi',
      );

      await expectLater(repo.createErrand(order), throwsA(isA<LocalStorageException>()));
      final items = await repo.getErrands();
      expect(items.any((e) => e.id == 'err_rollback_1'), isFalse);
    });

    test('3.10 acceptErrand() rolls back in-memory status if saveErrands() throws', () async {
      final failingStorage = ErrandLocalStorageService(
        prefsProvider: () async => null,
      );
      const order = ErrandModel(
        id: 'err_rollback_accept_1',
        item: 'Sate',
        pickup: 'Kantin',
        dropoff: 'Lab',
        tip: 5000,
        requester: 'Ani',
      );
      final repo = ErrandRepositoryImpl(
        initialErrands: [order],
        localStorageService: failingStorage,
      );

      await expectLater(
        repo.acceptErrand('err_rollback_accept_1', runnerName: 'Budi'),
        throwsA(isA<LocalStorageException>()),
      );
      final items = await repo.getErrands();
      expect(items.first.status, equals(OrderStatus.open));
    });

    test('3.11 saveErrands() succeeds normally when SharedPreferences is available', () async {
      SharedPreferences.setMockInitialValues({});
      final storage = ErrandLocalStorageService();
      await expectLater(storage.saveErrands([]), completes);
    });

    test('3.12 LocalStorageException implements Exception', () {
      const ex = LocalStorageException('error');
      expect(ex, isA<Exception>());
    });
  });

  group('P11 Bug #4 Regression: Permintaan Saya Strict Ownership Filter', () {
    test('4.1 Excludes another user order whose ID ends with "1"', () {
      const otherOrderEnding1 = ErrandModel(
        id: 'order_001',
        item: 'Milik Orang Lain 1',
        pickup: 'Kantin',
        dropoff: 'Lab',
        tip: 3000,
        requester: 'Siti',
      );
      final result = ErrandOrdersPage.filterMyRequests(
        [otherOrderEnding1],
        currentUserName: 'Budi',
      );
      expect(result, isEmpty);
    });

    test('4.2 Excludes another user order whose ID ends with "3"', () {
      const otherOrderEnding3 = ErrandModel(
        id: 'order_003',
        item: 'Milik Orang Lain 3',
        pickup: 'Kantin',
        dropoff: 'Lab',
        tip: 3000,
        requester: 'Dewi',
      );
      final result = ErrandOrdersPage.filterMyRequests(
        [otherOrderEnding3],
        currentUserName: 'Budi',
      );
      expect(result, isEmpty);
    });

    test('4.3 Excludes another user whose name contains "naufal" when active user is Budi', () {
      const otherNaufal = ErrandModel(
        id: 'order_naufal',
        item: 'Kopi Naufal',
        pickup: 'Kantin',
        dropoff: 'Lab',
        tip: 3000,
        requester: 'Naufal Pratama',
      );
      final result = ErrandOrdersPage.filterMyRequests(
        [otherNaufal],
        currentUserName: 'Budi',
      );
      expect(result, isEmpty);
    });

    test('4.4 Excludes another user whose name contains "saya" (e.g. "Sayangku")', () {
      const otherSaya = ErrandModel(
        id: 'order_saya',
        item: 'Snack',
        pickup: 'Kantin',
        dropoff: 'Lab',
        tip: 3000,
        requester: 'Sayangku',
      );
      final result = ErrandOrdersPage.filterMyRequests(
        [otherSaya],
        currentUserName: 'Budi',
      );
      expect(result, isEmpty);
    });

    test('4.5 Includes order with exact case-insensitive requester name match', () {
      const myOrder = ErrandModel(
        id: 'order_budi_9',
        item: 'Air Putih',
        pickup: 'Kantin',
        dropoff: 'Lab',
        tip: 2000,
        requester: '  budi  ',
      );
      final result = ErrandOrdersPage.filterMyRequests(
        [myOrder],
        currentUserName: 'Budi',
      );
      expect(result, hasLength(1));
    });

    test('4.6 Matches by requesterId when both requesterId and currentUserId are provided', () {
      const myOrder = ErrandModel(
        id: 'order_id_match',
        item: 'Pulpen',
        pickup: 'Koperasi',
        dropoff: 'Kelas',
        tip: 2000,
        requester: 'Budi A',
        requesterId: 'usr_123',
      );
      const sameNameOtherUser = ErrandModel(
        id: 'order_id_mismatch',
        item: 'Pensil',
        pickup: 'Koperasi',
        dropoff: 'Kelas',
        tip: 2000,
        requester: 'Budi',
        requesterId: 'usr_999',
      );
      final result = ErrandOrdersPage.filterMyRequests(
        [myOrder, sameNameOtherUser],
        currentUserName: 'Budi',
        currentUserId: 'usr_123',
      );
      expect(result, hasLength(1));
      expect(result.first.id, equals('order_id_match'));
    });

    test('4.7 Excludes empty requester name when currentUserName is non-empty', () {
      const emptyReq = ErrandModel(
        id: 'order_empty_req',
        item: 'Item',
        pickup: 'A',
        dropoff: 'B',
        tip: 2000,
        requester: '',
      );
      final result = ErrandOrdersPage.filterMyRequests(
        [emptyReq],
        currentUserName: 'Budi',
      );
      expect(result, isEmpty);
    });

    test('4.8 Preserves all statuses (open, accepted, completed) for own orders', () {
      const orders = [
        ErrandModel(id: '1', item: 'A', pickup: 'P', dropoff: 'D', tip: 2000, requester: 'Budi', status: OrderStatus.open),
        ErrandModel(id: '2', item: 'B', pickup: 'P', dropoff: 'D', tip: 2000, requester: 'Budi', status: OrderStatus.accepted),
        ErrandModel(id: '3', item: 'C', pickup: 'P', dropoff: 'D', tip: 2000, requester: 'Budi', status: OrderStatus.completed),
      ];
      final result = ErrandOrdersPage.filterMyRequests(orders, currentUserName: 'Budi');
      expect(result, hasLength(3));
    });

    test('4.9 Does not match partial substring of currentUserName', () {
      const partial = ErrandModel(
        id: 'order_partial',
        item: 'Item',
        pickup: 'P',
        dropoff: 'D',
        tip: 2000,
        requester: 'Budiman',
      );
      final result = ErrandOrdersPage.filterMyRequests([partial], currentUserName: 'Budi');
      expect(result, isEmpty);
    });

    test('4.10 Handles empty allErrands list safely', () {
      final result = ErrandOrdersPage.filterMyRequests([], currentUserName: 'Budi');
      expect(result, isEmpty);
    });

    test('4.11 ErrandModel serializes and deserializes requesterId cleanly', () {
      const model = ErrandModel(
        id: 'm1',
        item: 'Kopi',
        pickup: 'Kantin',
        dropoff: 'Lab',
        tip: 3000,
        requester: 'Budi',
        requesterId: 'usr_budi',
      );
      final decoded = ErrandModel.fromMap(model.toMap());
      expect(decoded.requesterId, equals('usr_budi'));
    });

    test('4.12 ErrandModel.fromMap handles legacy map without requesterId', () {
      final decoded = ErrandModel.fromMap({
        'id': 'legacy_1',
        'item': 'Teh',
        'pickup': 'Kantin',
        'dropoff': 'Lab',
        'tip': 2000,
        'requester': 'Siti',
        'status': 'open',
      });
      expect(decoded.requesterId, isNull);
    });

    test('4.13 copyWith updates requesterId properly', () {
      const model = ErrandModel(
        id: 'm2',
        item: 'Teh',
        pickup: 'Kantin',
        dropoff: 'Lab',
        tip: 2000,
        requester: 'Budi',
      );
      final updated = model.copyWith(requesterId: 'usr_77');
      expect(updated.requesterId, equals('usr_77'));
    });

    testWidgets('4.14 Widget Permintaan Saya hides other user order ending with 1', (tester) async {
      SharedPreferences.setMockInitialValues({});
      await AuthService.instance.setCurrentUser(
        const UserModel(
          id: 'usr_budi',
          name: 'Budi',
          email: 'budi@kampus.ac.id',
          role: 'Mahasiswa',
        ),
      );

      const otherOrder = ErrandModel(
        id: 'other_order_1',
        item: 'Pesanan Rahasia Siti',
        pickup: 'Kantin',
        dropoff: 'Lab',
        tip: 5000,
        requester: 'Siti',
        status: OrderStatus.open,
      );
      final repo = ErrandRepositoryImpl(initialErrands: [otherOrder]);
      final notifier = ErrandFeedNotifier(repo);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            errandRepositoryProvider.overrideWithValue(repo),
            errandFeedNotifierProvider.overrideWith((ref) => notifier),
          ],
          child: const MaterialApp(home: Scaffold(body: ErrandOrdersPage())),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Pesanan Rahasia Siti'), findsNothing);
      expect(find.text('Belum Ada Permintaan'), findsOneWidget);
      AuthService.instance.resetForTest();
    });
  });

  group('P11 Bug #5 Regression: Tugas Belanja / Antar Runner Claim Filter', () {
    test('5.1 Excludes unclaimed open orders from other requesters', () {
      const openOther = ErrandModel(
        id: 'open_other_1',
        item: 'Belum Diklaim',
        pickup: 'Kantin',
        dropoff: 'Lab',
        tip: 4000,
        requester: 'Siti',
        status: OrderStatus.open,
      );
      final result = ErrandOrdersPage.filterRunnerTasks(
        [openOther],
        currentUserName: 'Budi',
      );
      expect(result, isEmpty);
    });

    test('5.2 Excludes unclaimed open orders from active user himself', () {
      const openMine = ErrandModel(
        id: 'open_mine_1',
        item: 'Order Sendiri',
        pickup: 'Kantin',
        dropoff: 'Lab',
        tip: 4000,
        requester: 'Budi',
        status: OrderStatus.open,
      );
      final result = ErrandOrdersPage.filterRunnerTasks(
        [openMine],
        currentUserName: 'Budi',
      );
      expect(result, isEmpty);
    });

    test('5.3 Excludes accepted order claimed by a DIFFERENT runner', () {
      const claimedByOther = ErrandModel(
        id: 'claimed_other_1',
        item: 'Diklaim Runner Lain',
        pickup: 'Kantin',
        dropoff: 'Lab',
        tip: 4000,
        requester: 'Siti',
        status: OrderStatus.accepted,
        runnerName: 'Andi',
        runnerId: 'usr_andi',
      );
      final result = ErrandOrdersPage.filterRunnerTasks(
        [claimedByOther],
        currentUserName: 'Budi',
        currentUserId: 'usr_budi',
      );
      expect(result, isEmpty);
    });

    test('5.4 Includes accepted order claimed by active runner (by runnerId)', () {
      const claimedByMe = ErrandModel(
        id: 'claimed_me_1',
        item: 'Tugas Saya',
        pickup: 'Kantin',
        dropoff: 'Lab',
        tip: 4000,
        requester: 'Siti',
        status: OrderStatus.accepted,
        runnerName: 'Budi',
        runnerId: 'usr_budi',
      );
      final result = ErrandOrdersPage.filterRunnerTasks(
        [claimedByMe],
        currentUserName: 'Budi',
        currentUserId: 'usr_budi',
      );
      expect(result, hasLength(1));
      expect(result.first.id, equals('claimed_me_1'));
    });

    test('5.5 Includes completed order claimed by active runner (by runnerName)', () {
      const completedByMe = ErrandModel(
        id: 'completed_me_1',
        item: 'Sudah Selesai Saya Antar',
        pickup: 'Kantin',
        dropoff: 'Lab',
        tip: 4000,
        requester: 'Siti',
        status: OrderStatus.completed,
        runnerName: 'Budi',
      );
      final result = ErrandOrdersPage.filterRunnerTasks(
        [completedByMe],
        currentUserName: 'Budi',
      );
      expect(result, hasLength(1));
    });

    test('5.6 ErrandRepositoryImpl.acceptErrand() records runnerName on ErrandModel', () async {
      SharedPreferences.setMockInitialValues({});
      const openOrder = ErrandModel(
        id: 'acc_1',
        item: 'Bakmie',
        pickup: 'Kantin',
        dropoff: 'Lab',
        tip: 5000,
        requester: 'Siti',
      );
      final repo = ErrandRepositoryImpl(initialErrands: [openOrder]);
      final accepted = await repo.acceptErrand('acc_1', runnerName: 'Budi');
      expect(accepted.status, equals(OrderStatus.accepted));
      expect(accepted.runnerName, equals('Budi'));
    });

    test('5.7 ErrandRepositoryImpl.acceptErrand() records runnerId when provided', () async {
      SharedPreferences.setMockInitialValues({});
      const openOrder = ErrandModel(
        id: 'acc_2',
        item: 'Bakmie',
        pickup: 'Kantin',
        dropoff: 'Lab',
        tip: 5000,
        requester: 'Siti',
      );
      final repo = ErrandRepositoryImpl(initialErrands: [openOrder]);
      final accepted = await repo.acceptErrand('acc_2', runnerName: 'Budi', runnerId: 'usr_budi');
      expect(accepted.runnerId, equals('usr_budi'));
    });

    test('5.8 ErrandModel serializes and deserializes runnerName and runnerId', () {
      const model = ErrandModel(
        id: 'ser_1',
        item: 'Kopi',
        pickup: 'Kantin',
        dropoff: 'Lab',
        tip: 3000,
        requester: 'Siti',
        status: OrderStatus.accepted,
        runnerName: 'Budi',
        runnerId: 'usr_budi',
      );
      final decoded = ErrandModel.fromMap(model.toMap());
      expect(decoded.runnerName, equals('Budi'));
      expect(decoded.runnerId, equals('usr_budi'));
    });

    test('5.9 ErrandModel.fromMap handles legacy map without runnerName/runnerId', () {
      final decoded = ErrandModel.fromMap({
        'id': 'legacy_2',
        'item': 'Teh',
        'pickup': 'Kantin',
        'dropoff': 'Lab',
        'tip': 2000,
        'requester': 'Siti',
        'status': 'accepted',
      });
      expect(decoded.runnerName, isNull);
      expect(decoded.runnerId, isNull);
    });

    test('5.10 copyWith updates runnerName and runnerId properly', () {
      const model = ErrandModel(
        id: 'cw_1',
        item: 'Teh',
        pickup: 'Kantin',
        dropoff: 'Lab',
        tip: 2000,
        requester: 'Siti',
      );
      final updated = model.copyWith(runnerName: 'Budi', runnerId: 'usr_budi');
      expect(updated.runnerName, equals('Budi'));
      expect(updated.runnerId, equals('usr_budi'));
    });

    test('5.11 Legacy accepted order without runnerName still shows for non-requester runner', () {
      const legacyAccepted = ErrandModel(
        id: 'legacy_acc_1',
        item: 'Komik',
        pickup: 'Koperasi',
        dropoff: 'Rektorat',
        tip: 5000,
        requester: 'Dimas',
        status: OrderStatus.accepted,
      );
      final result = ErrandOrdersPage.filterRunnerTasks(
        [legacyAccepted],
        currentUserName: 'Budi',
      );
      expect(result, hasLength(1));
    });

    test('5.12 Legacy accepted order requested by active user does not show in Runner Tasks', () {
      const myAcceptedOrder = ErrandModel(
        id: 'my_acc_1',
        item: 'Komik',
        pickup: 'Koperasi',
        dropoff: 'Rektorat',
        tip: 5000,
        requester: 'Budi',
        status: OrderStatus.accepted,
      );
      final result = ErrandOrdersPage.filterRunnerTasks(
        [myAcceptedOrder],
        currentUserName: 'Budi',
      );
      expect(result, isEmpty);
    });

    test('5.13 Excludes completed order claimed by another runner', () {
      const otherCompleted = ErrandModel(
        id: 'comp_other_1',
        item: 'Nasi Uduk',
        pickup: 'Kantin',
        dropoff: 'Lab',
        tip: 4000,
        requester: 'Siti',
        status: OrderStatus.completed,
        runnerName: 'Andi',
      );
      final result = ErrandOrdersPage.filterRunnerTasks(
        [otherCompleted],
        currentUserName: 'Budi',
      );
      expect(result, isEmpty);
    });

    test('5.14 Handles empty list safely', () {
      final result = ErrandOrdersPage.filterRunnerTasks([], currentUserName: 'Budi');
      expect(result, isEmpty);
    });

    testWidgets('5.15 Widget Tugas Belanja / Antar hides unclaimed open order from another user', (tester) async {
      SharedPreferences.setMockInitialValues({});
      await AuthService.instance.setCurrentUser(
        const UserModel(
          id: 'usr_budi',
          name: 'Budi',
          email: 'budi@kampus.ac.id',
          role: 'Runner',
        ),
      );

      const openOther = ErrandModel(
        id: 'open_other_widget_1',
        item: 'Order Belum Diklaim',
        pickup: 'Kantin',
        dropoff: 'Lab',
        tip: 5000,
        requester: 'Siti',
        status: OrderStatus.open,
      );
      final repo = ErrandRepositoryImpl(initialErrands: [openOther]);
      final notifier = ErrandFeedNotifier(repo);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            errandRepositoryProvider.overrideWithValue(repo),
            errandFeedNotifierProvider.overrideWith((ref) => notifier),
          ],
          child: const MaterialApp(home: Scaffold(body: ErrandOrdersPage())),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Tugas Belanja / Antar'));
      await tester.pumpAndSettle();

      expect(find.text('Order Belum Diklaim'), findsNothing);
      expect(find.text('Belum Ada Tugas Belanja'), findsOneWidget);
      AuthService.instance.resetForTest();
    });
  });

  group('Stitch Modern Expressive Flat & Motion UI Regression', () {
    testWidgets('6.1 LoginScreen removes demo wording and renders OrganicFloatingBlob & WavyBottomClipper hero', (tester) async {
      SharedPreferences.setMockInitialValues({});
      AuthService.instance.resetForTest();

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(home: LoginScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(OrganicFloatingBlob), findsOneWidget);
      expect(find.byType(ClipPath), findsOneWidget);
      expect(find.text('Universitas Pradita'), findsOneWidget);
      expect(find.textContaining('Demo P3'), findsNothing);
      expect(find.text('ATAU MODE DEMO'), findsNothing);
      expect(find.text('Masuk Instan (Akses Mahasiswa)'), findsNothing);
    });

    testWidgets('6.2 DashboardScreen removes Demo P4 menu and exposes Muat Ulang Feed', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final repo = ErrandRepositoryImpl(initialErrands: []);
      final notifier = ErrandFeedNotifier(repo);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            errandRepositoryProvider.overrideWithValue(repo),
            errandFeedNotifierProvider.overrideWith((ref) => notifier),
          ],
          child: const MaterialApp(home: DashboardScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Demo P4'), findsNothing);
      expect(find.byTooltip('Muat Ulang Feed'), findsOneWidget);
    });

    testWidgets('6.3 CreateErrandScreen removes Simulasi Error Submit (Demo P4) switch', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(home: CreateErrandScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('Simulasi Error Submit'), findsNothing);
      expect(find.textContaining('Demo P4'), findsNothing);
    });

    testWidgets('6.4 ErrandCard renders all 9 categories with distinct icons and distinct badge colors', (tester) async {
      ErrandModel sampleWithCategory(String id, String category) => ErrandModel(
            id: id,
            item: 'Item $category',
            pickup: 'Titik Jemput',
            dropoff: 'Gedung FTI',
            tip: 5000,
            requester: 'Budi',
            category: category,
          );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  ErrandCard(errand: sampleWithCategory('c1', 'Kantin'), showAction: false),
                  ErrandCard(errand: sampleWithCategory('c2', 'ATK'), showAction: false),
                  ErrandCard(errand: sampleWithCategory('c3', 'Kafe'), showAction: false),
                  ErrandCard(errand: sampleWithCategory('c4', 'Belanja'), showAction: false),
                  ErrandCard(errand: sampleWithCategory('c5', 'Obat'), showAction: false),
                  ErrandCard(errand: sampleWithCategory('c6', 'Logistik'), showAction: false),
                  ErrandCard(errand: sampleWithCategory('c7', 'Elektronik'), showAction: false),
                  ErrandCard(errand: sampleWithCategory('c8', 'Laundry'), showAction: false),
                  ErrandCard(errand: sampleWithCategory('c9', 'Lainnya'), showAction: false),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(PhosphorIconsBold.forkKnife), findsOneWidget);
      expect(find.byIcon(PhosphorIconsBold.fileText), findsOneWidget);
      expect(find.byIcon(PhosphorIconsBold.coffee), findsOneWidget);
      expect(find.byIcon(PhosphorIconsBold.shoppingCart), findsOneWidget);
      expect(find.byIcon(PhosphorIconsBold.firstAidKit), findsOneWidget);
      expect(find.byIcon(PhosphorIconsBold.package), findsOneWidget);
      expect(find.byIcon(PhosphorIconsBold.laptop), findsOneWidget);
      expect(find.byIcon(PhosphorIconsBold.washingMachine), findsOneWidget);
      expect(find.byIcon(PhosphorIconsBold.shoppingBagOpen), findsOneWidget);

      final allSpecs = [...ErrandCategorySpec.presets, ErrandCategorySpec.otherSpec];
      final distinctIcons = allSpecs.map((spec) => spec.icon).toSet();
      expect(distinctIcons.length, equals(9));

      final distinctColors = ErrandCategorySpec.presets
          .map((spec) => spec.foregroundColor)
          .toSet();
      expect(distinctColors.length, equals(ErrandCategorySpec.presets.length));

      final distinctGradients = ErrandCategorySpec.presets
          .map((spec) => spec.gradientColors.last.toARGB32())
          .toSet();
      expect(distinctGradients.length, equals(ErrandCategorySpec.presets.length));
    });

    testWidgets('6.5 KineticTextReveal renders animating words during motion and full Text when settled', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: KineticTextReveal(
              text: 'Titip Jalur Kampus',
              style: TextStyle(fontSize: 18, color: Color(0xFF09090B)),
            ),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('Titip'), findsOneWidget);

      await tester.pumpAndSettle();
      expect(find.text('Titip Jalur Kampus'), findsOneWidget);
    });

    testWidgets(
        '6.6 HomepageScreen puts inline Halo inside scroll body, Cara Kerja above Mau Titip Apa Hari Ini, and Titip Cepat pill CTA',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      final repo = ErrandRepositoryImpl(initialErrands: []);
      final notifier = ErrandFeedNotifier(repo);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            errandRepositoryProvider.overrideWithValue(repo),
            errandFeedNotifierProvider.overrideWith((ref) => notifier),
          ],
          child: const MaterialApp(
            onGenerateRoute: AppRoutes.onGenerateRoute,
            home: HomepageScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AppBar), findsNothing);
      expect(
        find.descendant(
          of: find.byType(SingleChildScrollView),
          matching: find.textContaining('Halo,'),
        ),
        findsOneWidget,
      );

      final caraKerjaDy = tester.getTopLeft(find.text('Cara Kerja TitipJalur')).dy;
      final quickActionsDy = tester.getTopLeft(find.text('Mau Titip Apa Hari Ini?')).dy;
      expect(caraKerjaDy, lessThan(quickActionsDy));

      expect(find.text('Buat Permintaan Titip Baru'), findsNothing);
      expect(find.textContaining('Jelajahi Feed Komuter'), findsNothing);
      expect(find.text('Titip Cepat'), findsOneWidget);
    });

    testWidgets('6.7 DashboardScreen removes Halo AppBar header while retaining refresh and filter controls',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      final repo = ErrandRepositoryImpl(initialErrands: []);
      final notifier = ErrandFeedNotifier(repo);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            errandRepositoryProvider.overrideWithValue(repo),
            errandFeedNotifierProvider.overrideWith((ref) => notifier),
          ],
          child: const MaterialApp(home: DashboardScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AppBar), findsNothing);
      expect(find.textContaining('Halo,'), findsNothing);
      expect(find.byTooltip('Muat Ulang Feed'), findsOneWidget);
      expect(find.textContaining('Radius Pengantaran:'), findsOneWidget);
    });

    testWidgets('6.8 Tapping Homepage quick action category prefills CreateErrandScreen',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      final repo = ErrandRepositoryImpl(initialErrands: []);
      final notifier = ErrandFeedNotifier(repo);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            errandRepositoryProvider.overrideWithValue(repo),
            errandFeedNotifierProvider.overrideWith((ref) => notifier),
          ],
          child: const MaterialApp(
            onGenerateRoute: AppRoutes.onGenerateRoute,
            home: HomepageScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final atkCard = find.text('ATK');
      await tester.ensureVisible(atkCard);
      await tester.tap(atkCard);
      await tester.pumpAndSettle();

      expect(find.byType(CreateErrandScreen), findsOneWidget);
      final atkChip = tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'ATK'));
      expect(atkChip.selected, isTrue);
    });

    testWidgets('6.9 DashboardScreen renders expanded category FilterChips and filters by Laundry/Elektronik',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      final errands = [
        const ErrandModel(
          id: 'cat_1',
          item: 'Cuci Jas Almamater',
          pickup: 'Laundry Kampus',
          dropoff: 'Asrama Blok A',
          tip: 6000,
          requester: 'Rina',
          distanceKm: 0.8,
          category: 'Laundry',
        ),
        const ErrandModel(
          id: 'cat_2',
          item: 'Adapter USB-C HDMI',
          pickup: 'Lab Jaringan',
          dropoff: 'Ruang Rapat',
          tip: 7000,
          requester: 'Doni',
          distanceKm: 0.5,
          category: 'Elektronik',
        ),
      ];
      final repo = ErrandRepositoryImpl(initialErrands: errands);
      final notifier = ErrandFeedNotifier(repo);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            errandRepositoryProvider.overrideWithValue(repo),
            errandFeedNotifierProvider.overrideWith((ref) => notifier),
          ],
          child: const MaterialApp(home: DashboardScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(FilterChip), findsNWidgets(10));
      expect(find.text('Cuci Jas Almamater'), findsOneWidget);
      expect(find.text('Adapter USB-C HDMI'), findsOneWidget);

      final laundryChip = find.widgetWithText(FilterChip, 'Laundry');
      await tester.ensureVisible(laundryChip);
      await tester.tap(laundryChip);
      await tester.pumpAndSettle();

      expect(find.text('Cuci Jas Almamater'), findsOneWidget);
      expect(find.text('Adapter USB-C HDMI'), findsNothing);
    });

    testWidgets(
        '6.10 HomepageScreen interactive mode switcher and KineticBarGrow weekly chart update metric readout',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      final repo = ErrandRepositoryImpl(initialErrands: []);
      final notifier = ErrandFeedNotifier(repo);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            errandRepositoryProvider.overrideWithValue(repo),
            errandFeedNotifierProvider.overrideWith((ref) => notifier),
          ],
          child: const MaterialApp(
            onGenerateRoute: AppRoutes.onGenerateRoute,
            home: HomepageScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Default callout sits on 'Kam' with '18 Titipan' across 7 days (Sen-Min)
      expect(find.byType(KineticBarGrow), findsNWidgets(7));
      expect(find.text('18 Titipan'), findsOneWidget);

      await tester.tap(find.text('Min'));
      await tester.pumpAndSettle();
      expect(find.text('11 Titipan'), findsOneWidget);

      await tester.tap(find.text('Sab'));
      await tester.pumpAndSettle();
      expect(find.text('8 Titipan'), findsOneWidget);

      await tester.tap(find.text('Tip Komuter'));
      await tester.pumpAndSettle();
      expect(find.text('Rp 28.000'), findsOneWidget);
    });

    testWidgets(
        '6.11 HomepageScreen Mau Titip Apa Hari Ini renders 8 Stitch quick categories in 4x2 layout',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(360, 760);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repo = ErrandRepositoryImpl(initialErrands: []);
      final notifier = ErrandFeedNotifier(repo);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            errandRepositoryProvider.overrideWithValue(repo),
            errandFeedNotifierProvider.overrideWith((ref) => notifier),
          ],
          child: const MaterialApp(
            onGenerateRoute: AppRoutes.onGenerateRoute,
            home: HomepageScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      for (final label in const [
        'Kantin',
        'ATK',
        'Kafe',
        'Belanja',
        'Obat',
        'Logistik',
        'Elektronik',
        'Laundry',
      ]) {
        expect(find.text(label), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        '6.12 DashboardScreen uses Stitch flat header and ErrandCard renders tinted category badges',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      final errands = [
        const ErrandModel(
          id: 'grad_1',
          item: 'Ayam Bakar Madu',
          pickup: 'Kantin Scientia',
          dropoff: 'Pradita Tower 1',
          tip: 5000,
          requester: 'Farhan',
          distanceKm: 0.4,
          category: 'Makanan',
        ),
        const ErrandModel(
          id: 'grad_2',
          item: 'Cetak Skripsi',
          pickup: 'Koperasi ATK',
          dropoff: 'Studio Lt. 4',
          tip: 7000,
          requester: 'Nadia',
          distanceKm: 0.6,
          category: 'Dokumen',
        ),
      ];
      final repo = ErrandRepositoryImpl(initialErrands: errands);
      final notifier = ErrandFeedNotifier(repo);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            errandRepositoryProvider.overrideWithValue(repo),
            errandFeedNotifierProvider.overrideWith((ref) => notifier),
          ],
          child: const MaterialApp(home: DashboardScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Feed Rute Komuter'), findsOneWidget);

      final cards = tester.widgetList<ErrandCard>(find.byType(ErrandCard)).toList();
      expect(cards, hasLength(2));
      expect(find.text('Makanan'), findsOneWidget);
      expect(find.text('Dokumen'), findsOneWidget);
      expect(find.text('Rp 5.000'), findsOneWidget);
      expect(find.text('Rp 7.000'), findsOneWidget);
    });

    testWidgets(
        '6.13 ErrandOrdersPage uses Stitch flat header with pill tab switcher and renders cleanly at narrow 360px width',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(360, 760);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await AuthService.instance.setCurrentUser(
        const UserModel(
          id: 'usr_naufal',
          name: 'Naufal',
          email: 'naufal@kampus.ac.id',
          role: 'Mahasiswa',
        ),
      );
      final errands = [
        const ErrandModel(
          id: 'ord_1',
          item: 'Es Kopi Susu',
          pickup: 'Kafe Kampus',
          dropoff: 'Perpus',
          tip: 4000,
          requester: 'Naufal',
          requesterId: 'usr_naufal',
          category: 'Kafe',
          status: OrderStatus.open,
        ),
        const ErrandModel(
          id: 'ord_2',
          item: 'Obat Flu',
          pickup: 'Apotek',
          dropoff: 'Asrama',
          tip: 6000,
          requester: 'Siti',
          requesterId: 'usr_siti',
          runnerId: 'usr_naufal',
          runnerName: 'Naufal',
          category: 'Obat',
          status: OrderStatus.accepted,
        ),
      ];
      final repo = ErrandRepositoryImpl(initialErrands: errands);
      final notifier = ErrandFeedNotifier(repo);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            errandRepositoryProvider.overrideWithValue(repo),
            errandFeedNotifierProvider.overrideWith((ref) => notifier),
          ],
          child: const MaterialApp(home: ErrandOrdersPage()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AppBar), findsNothing);
      expect(find.text('Manajemen Pesanan'), findsOneWidget);
      expect(find.text('Es Kopi Susu'), findsOneWidget);

      await tester.tap(find.text('Tugas Belanja / Antar'));
      await tester.pumpAndSettle();
      expect(find.text('Obat Flu'), findsOneWidget);
      expect(find.text('Selesaikan Tugas'), findsOneWidget);
      AuthService.instance.resetForTest();
    });

    testWidgets('6.14 MainShellScreen standardizes 4 primary tabs with Phosphor nav symbols & center CTA',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      final repo = ErrandRepositoryImpl(initialErrands: []);
      final notifier = ErrandFeedNotifier(repo);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            errandRepositoryProvider.overrideWithValue(repo),
            errandFeedNotifierProvider.overrideWith((ref) => notifier),
          ],
          child: const MaterialApp(
            onGenerateRoute: AppRoutes.onGenerateRoute,
            home: MainShellScreen(initialIndex: 0),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(PhosphorIconsFill.house), findsOneWidget);
      expect(find.byIcon(PhosphorIconsRegular.compass), findsOneWidget);
      expect(find.byIcon(PhosphorIconsRegular.receipt), findsOneWidget);
      expect(find.byIcon(PhosphorIconsRegular.userCircle), findsOneWidget);
      expect(find.byTooltip('Buat Titipan Baru'), findsOneWidget);

      await tester.tap(find.text('Feed Rute'));
      await tester.pumpAndSettle();
      expect(find.byIcon(PhosphorIconsFill.compass), findsOneWidget);

      await tester.tap(find.text('Titipan'));
      await tester.pumpAndSettle();
      expect(find.byIcon(PhosphorIconsFill.receipt), findsOneWidget);

      await tester.tap(find.text('Akun'));
      await tester.pumpAndSettle();
      expect(find.byIcon(PhosphorIconsFill.userCircle), findsOneWidget);
    });

    testWidgets(
        '6.15 Homepage analytics chart toggles cleanly between Aktivitas Titipan and Tip Komuter',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(360, 760);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repo = ErrandRepositoryImpl(initialErrands: []);
      final notifier = ErrandFeedNotifier(repo);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            errandRepositoryProvider.overrideWithValue(repo),
            errandFeedNotifierProvider.overrideWith((ref) => notifier),
          ],
          child: const MaterialApp(
            onGenerateRoute: AppRoutes.onGenerateRoute,
            home: HomepageScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Tip Komuter'));
      await tester.pumpAndSettle();
      expect(find.text('Rp 85.000'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        '6.16 MainShellScreen center (+) dock button launches CreateErrandScreen',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      final repo = ErrandRepositoryImpl(initialErrands: []);
      final notifier = ErrandFeedNotifier(repo);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            errandRepositoryProvider.overrideWithValue(repo),
            errandFeedNotifierProvider.overrideWith((ref) => notifier),
          ],
          child: const MaterialApp(
            onGenerateRoute: AppRoutes.onGenerateRoute,
            home: MainShellScreen(initialIndex: 0),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Buat Titipan Baru'));
      await tester.pumpAndSettle();
      expect(find.byType(CreateErrandScreen), findsOneWidget);
    });

    testWidgets(
        '6.17 DashboardScreen does not truncate Radius Pengantaran at 360px, shows back button when pushed standalone, and ErrandOrdersPage switches tabs cleanly',
        (tester) async {
      await loadRealFonts();
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(360, 760);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repo = ErrandRepositoryImpl(initialErrands: []);
      final notifier = ErrandFeedNotifier(repo);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            errandRepositoryProvider.overrideWithValue(repo),
            errandFeedNotifierProvider.overrideWith((ref) => notifier),
          ],
          child: const MaterialApp(
            onGenerateRoute: AppRoutes.onGenerateRoute,
            home: MainShellScreen(initialIndex: 2),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Switch to Runner Tasks tab on Titipan -> empty state has "Cari Titipan Terdekat"
      await tester.tap(find.text('Tugas Belanja / Antar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cari Titipan Terdekat'));
      await tester.pumpAndSettle();

      // Should switch directly to Feed Rute tab inside MainShellScreen (no duplicate route)
      expect(find.text('Feed Rute Komuter'), findsOneWidget);

      // Verify "Radius Pengantaran:" is rendered in full without ellipsis clipping at 360px
      final radiusFinder = find.text('Radius Pengantaran:');
      expect(radiusFinder, findsOneWidget);
      final radiusText = tester.widget<Text>(radiusFinder);
      final tp = TextPainter(
        text: TextSpan(text: radiusText.data, style: radiusText.style),
        maxLines: 1,
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: tester.getSize(radiusFinder).width);
      expect(tp.didExceedMaxLines, isFalse);

      // Standalone DashboardScreen pushed on Navigator shows a working back button
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            errandRepositoryProvider.overrideWithValue(repo),
            errandFeedNotifierProvider.overrideWith((ref) => notifier),
          ],
          child: MaterialApp(
            home: Builder(
              builder: (ctx) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(ctx).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const DashboardScreen(),
                      ),
                    ),
                    child: const Text('Buka Feed'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Buka Feed'));
      await tester.pumpAndSettle();

      expect(find.byTooltip('Kembali'), findsOneWidget);
      await tester.tap(find.byTooltip('Kembali'));
      await tester.pumpAndSettle();
      expect(find.text('Buka Feed'), findsOneWidget);
    });

    testWidgets('6.18 AccountSettingsScreen renders cleanly on 360px viewport without overflow',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(360, 760);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(home: AccountSettingsScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Akun Mahasiswa'), findsOneWidget);
      expect(find.text('Komuter Pass • Saldo Tip'), findsOneWidget);
      expect(find.text('Aktivitas Dompet Terbaru'), findsOneWidget);
    });
  });

  group('Real Account Registry, Login Verification & Forgot Password Tests', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await AuthService.instance.logout();
      AuthService.instance.resetForTest();
    });

    test('7.1 registerAccount() persists hashed password (not plaintext) and blocks duplicates',
        () async {
      final user = await AuthService.instance.registerAccount(
        name: 'Siti Aminah',
        email: 'Siti.Aminah@Kampus.ac.id',
        password: 'rahasia123',
        nim: '22051204099',
        role: 'Runner',
      );

      expect(user.name, equals('Siti Aminah'));
      expect(user.email, equals('siti.aminah@kampus.ac.id'));
      expect(user.nim, equals('22051204099'));
      expect(AuthService.instance.isAuthenticated, isTrue);

      final prefs = await SharedPreferences.getInstance();
      final registryJson = prefs.getString('titip_jalur_registered_accounts_v1')!;
      expect(registryJson, contains('Siti Aminah'));
      expect(registryJson, isNot(contains('rahasia123')));

      expect(
        () => AuthService.instance.registerAccount(
          name: 'Siti Duplikat',
          email: 'siti.aminah@kampus.ac.id',
          password: 'passwordlain',
          nim: '22051204099',
        ),
        throwsA(isA<AuthException>()),
      );
    });

    test('7.2 loginWithCredentials() rejects unregistered or wrong password and succeeds when valid',
        () async {
      expect(
        () => AuthService.instance.loginWithCredentials(
          'belumdaftar@kampus.ac.id',
          'secret123',
        ),
        throwsA(isA<AuthException>()),
      );

      await AuthService.instance.registerAccount(
        name: 'Andi Wijaya',
        email: 'andi@kampus.ac.id',
        password: 'andiPass99',
        nim: '22051204077',
      );
      await AuthService.instance.logout();
      AuthService.instance.resetForTest();

      expect(
        () => AuthService.instance.loginWithCredentials(
          'andi@kampus.ac.id',
          'salahSandi',
        ),
        throwsA(isA<AuthException>()),
      );

      final loggedIn = await AuthService.instance.loginWithCredentials(
        'andi@kampus.ac.id',
        'andiPass99',
      );
      expect(loggedIn.name, equals('Andi Wijaya'));
      expect(loggedIn.nim, equals('22051204077'));
    });

    test('7.3 resetPassword() verifies email + NIM and updates credential hash',
        () async {
      await AuthService.instance.registerAccount(
        name: 'Raka Pratama',
        email: 'raka@kampus.ac.id',
        password: 'oldPassword1',
        nim: '22051204055',
      );
      await AuthService.instance.logout();

      expect(
        () => AuthService.instance.resetPassword(
          email: 'raka@kampus.ac.id',
          nim: '99999999999',
          newPassword: 'newPassword2',
        ),
        throwsA(isA<AuthException>()),
      );

      await AuthService.instance.resetPassword(
        email: 'raka@kampus.ac.id',
        nim: '22051204055',
        newPassword: 'newPassword2',
      );

      expect(
        () => AuthService.instance.loginWithCredentials(
          'raka@kampus.ac.id',
          'oldPassword1',
        ),
        throwsA(isA<AuthException>()),
      );

      final restored = await AuthService.instance.loginWithCredentials(
        'raka@kampus.ac.id',
        'newPassword2',
      );
      expect(restored.name, equals('Raka Pratama'));
    });

    testWidgets(
        '7.4 LoginScreen starts empty (no hardcoded creds), supports Daftar Akun, Lupa Password, and Login',
        (tester) async {
      final repo = ErrandRepositoryImpl(initialErrands: []);
      final notifier = ErrandFeedNotifier(repo);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            errandRepositoryProvider.overrideWithValue(repo),
            errandFeedNotifierProvider.overrideWith((ref) => notifier),
          ],
          child: MaterialApp(
            key: const ValueKey('first_login_app'),
            onGenerateRoute: AppRoutes.onGenerateRoute,
            home: const LoginScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify no hardcoded credential text exists on startup
      expect(find.text('fahrel@kampus.ac.id'), findsNothing);
      expect(find.text('secret123'), findsNothing);
      expect(find.text('Lupa Password?'), findsOneWidget);
      expect(find.text('Masuk Instan (Akses Mahasiswa)'), findsNothing);

      // Switch to Daftar Akun and create a real user
      await tester.tap(find.text('Daftar Akun'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(AppTextField, 'Nama Lengkap'),
        'Citra Kirana',
      );
      await tester.enterText(
        find.widgetWithText(AppTextField, 'NIM'),
        '22051204088',
      );
      await tester.enterText(
        find.widgetWithText(AppTextField, 'Email Kampus'),
        'citra@kampus.ac.id',
      );
      await tester.enterText(
        find.widgetWithText(AppTextField, 'Kata Sandi'),
        'sandiCitra1',
      );
      await tester.enterText(
        find.widgetWithText(AppTextField, 'Konfirmasi Kata Sandi'),
        'sandiCitra1',
      );

      final createBtn = find.text('Buat Akun');
      await tester.ensureVisible(createBtn);
      await tester.tap(createBtn);
      await tester.pumpAndSettle();

      // Navigates to Homepage showing registered full name
      expect(find.byType(HomepageScreen), findsOneWidget);
      expect(find.text('Halo, Citra Kirana'), findsOneWidget);

      // Logout and test Lupa Password + Login with new password
      await tester.runAsync(() async {
        await AuthService.instance.logout();
      });
      AuthService.instance.resetForTest();

      final notifier2 = ErrandFeedNotifier(repo);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            errandRepositoryProvider.overrideWithValue(repo),
            errandFeedNotifierProvider.overrideWith((ref) => notifier2),
          ],
          child: MaterialApp(
            key: const ValueKey('second_login_app'),
            onGenerateRoute: AppRoutes.onGenerateRoute,
            home: const LoginScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final forgotBtn = find.text('Lupa Password?');
      await tester.ensureVisible(forgotBtn);
      await tester.tap(forgotBtn);
      await tester.pumpAndSettle();

      expect(find.text('Reset Kata Sandi'), findsOneWidget);
      await tester.enterText(
        find.widgetWithText(AppTextField, 'Email Kampus Terdaftar'),
        'citra@kampus.ac.id',
      );
      await tester.enterText(
        find.widgetWithText(AppTextField, 'NIM Terdaftar'),
        '22051204088',
      );
      await tester.enterText(
        find.widgetWithText(AppTextField, 'Kata Sandi Baru'),
        'sandiBaru99',
      );
      await tester.enterText(
        find.widgetWithText(AppTextField, 'Konfirmasi Sandi Baru'),
        'sandiBaru99',
      );

      await tester.tap(find.text('Simpan Sandi'));
      await tester.pumpAndSettle();

      // Dialog closes and email stays prefilled; enter new password to log in
      expect(find.text('Reset Kata Sandi'), findsNothing);
      await tester.enterText(
        find.widgetWithText(AppTextField, 'Kata Sandi'),
        'sandiBaru99',
      );

      final loginBtn = find.text('Masuk');
      await tester.ensureVisible(loginBtn);
      await tester.tap(loginBtn);
      await tester.pumpAndSettle();

      expect(find.byType(HomepageScreen), findsOneWidget);
      expect(find.text('Halo, Citra Kirana'), findsOneWidget);
    });
  });

  group('P13 Live Phone GPS Location & Coordinate Sharing', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await AuthService.instance.loginAsGuest(role: 'Mahasiswa');
    });

    test('13.1 ErrandModel round-trips pickup and dropoff coordinates cleanly', () {
      const errand = ErrandModel(
        id: 'err_gps_1',
        item: 'Kopi Susu',
        pickup: 'Kantin Utama',
        dropoff: 'Lab RPL',
        tip: 5000,
        requester: 'Rina',
        latitude: -7.3112,
        longitude: 112.7279,
        dropoffLatitude: -7.3125,
        dropoffLongitude: 112.7286,
      );

      final jsonMap = errand.toMap();
      final decoded = ErrandModel.fromJson(jsonMap);
      final fromMapDecoded = ErrandModel.fromMap(jsonMap);

      expect(decoded, equals(errand));
      expect(fromMapDecoded, equals(errand));
      expect(decoded.hasPickupCoordinates, isTrue);
      expect(decoded.hasDropoffCoordinates, isTrue);
      expect(decoded.formattedPickupCoordinates, '-7.3112, 112.7279');
      expect(decoded.formattedDropoffCoordinates, '-7.3125, 112.7286');
    });

    testWidgets(
      '13.2 CreateErrandScreen captures and saves pickup & dropoff GPS coordinates',
      (tester) async {
        final fakeGeo = _ScriptedGeoLocationService(
          sequence: const [
            GeoCoordinates(latitude: -7.3112, longitude: 112.7279),
            GeoCoordinates(latitude: -7.3185, longitude: 112.7342),
          ],
        );
        final repo = ErrandRepositoryImpl(initialErrands: []);
        final notifier = ErrandFeedNotifier(repo);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              geoLocationServiceProvider.overrideWithValue(fakeGeo),
              errandRepositoryProvider.overrideWithValue(repo),
              errandFeedNotifierProvider.overrideWith((ref) => notifier),
            ],
            child: MaterialApp(
              home: Scaffold(
                body: Builder(
                  builder: (ctx) => ElevatedButton(
                    onPressed: () {
                      Navigator.of(ctx).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const CreateErrandScreen(),
                        ),
                      );
                    },
                    child: const Text('Buka Form'),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Buka Form'));
        await tester.pumpAndSettle();

        await tester.enterText(
          find.widgetWithText(AppTextField, 'Nama Barang / Pesanan'),
          'Paket Modul Praktikum',
        );

        await tester.tap(find.byTooltip('Gunakan Koordinat GPS Kampus'));
        await tester.pumpAndSettle();

        await tester.tap(find.byTooltip('Gunakan Koordinat GPS Tujuan Antar'));
        await tester.pumpAndSettle();

        expect(find.text('GPS Pengambilan Aktif'), findsOneWidget);
        expect(find.text('GPS Tujuan Antar Aktif'), findsOneWidget);

        final submitBtn = find.text('Kirim Permintaan Titipan');
        await tester.ensureVisible(submitBtn);
        await tester.tap(submitBtn);
        await tester.pumpAndSettle();

        final createdList = await tester.runAsync(() => repo.getErrands());
        expect(createdList, hasLength(1));
        final created = createdList!.first;
        expect(created.latitude, -7.3112);
        expect(created.longitude, 112.7279);
        expect(created.dropoffLatitude, -7.3185);
        expect(created.dropoffLongitude, 112.7342);
        expect(created.distanceKm, 1.1);
      },
    );

    testWidgets(
      '13.3 DashboardScreen computes live Haversine distance when phone GPS is activated and handles denial gracefully',
      (tester) async {
        final errands = [
          const ErrandModel(
            id: 'err_near',
            item: 'Titipan Dekat Ponsel',
            pickup: 'Kantin Barat',
            dropoff: 'Gedung A',
            tip: 5000,
            requester: 'Adi',
            distanceKm: 4.5, // stale static distance > 3.0 default slider
            latitude: -7.3114,
            longitude: 112.7280,
          ),
          const ErrandModel(
            id: 'err_far',
            item: 'Titipan Jauh Dari Ponsel',
            pickup: 'Warung Luar Kota',
            dropoff: 'Gedung Z',
            tip: 8000,
            requester: 'Bela',
            distanceKm: 0.4, // stale static distance < 3.0 default slider
            latitude: -7.3500,
            longitude: 112.7800,
          ),
        ];

        final repo = ErrandRepositoryImpl(initialErrands: errands);
        final notifier = ErrandFeedNotifier(repo);
        final fakeGeo = _ScriptedGeoLocationService(
          sequence: const [
            GeoCoordinates(latitude: -7.3112, longitude: 112.7279),
          ],
          ready: false,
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

        // Initially uses static distanceKm before user activates GPS
        expect(find.text('Titipan Jauh Dari Ponsel'), findsOneWidget);
        expect(find.text('Titipan Dekat Ponsel'), findsNothing);

        await tester.tap(find.text('Akses Lokasi'));
        await tester.pumpAndSettle();

        // After phone GPS activation, Haversine updates distances
        expect(find.textContaining('GPS Ponsel Aktif'), findsOneWidget);
        expect(find.text('GPS Live'), findsOneWidget);
        expect(find.text('Titipan Dekat Ponsel'), findsOneWidget);
        expect(find.text('Titipan Jauh Dari Ponsel'), findsNothing);

        // Verify graceful denial handling
        final deniedRepo = ErrandRepositoryImpl(initialErrands: [errands.last]);
        final deniedNotifier = ErrandFeedNotifier(deniedRepo);
        final deniedGeo = _ScriptedGeoLocationService(
          errorToThrow: const LocationPermissionDeniedException(),
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              geoLocationServiceProvider.overrideWithValue(deniedGeo),
              errandRepositoryProvider.overrideWithValue(deniedRepo),
              errandFeedNotifierProvider.overrideWith((ref) => deniedNotifier),
            ],
            child: const MaterialApp(
              key: ValueKey('denied_gps_dashboard'),
              home: DashboardScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Akses Lokasi'));
        await tester.pumpAndSettle();

        expect(
          find.textContaining('Izin akses lokasi GPS ditolak'),
          findsWidgets,
        );
        expect(find.text('Titipan Jauh Dari Ponsel'), findsOneWidget);
      },
    );

    testWidgets(
      '13.4 DetailScreen & ErrandOrdersPage verify phone GPS against requester dropoff target',
      (tester) async {
        const targetErrand = ErrandModel(
          id: 'err_verify_1',
          item: 'Steak Ayam Crispy',
          pickup: 'Kantin Timur',
          dropoff: 'Lab Komputer Gedung C',
          tip: 6000,
          requester: 'Nadia',
          status: OrderStatus.accepted,
          runnerId: 'usr_mhs_01',
          runnerName: 'Mahasiswa',
          latitude: -7.3112,
          longitude: 112.7279,
          dropoffLatitude: -7.3180,
          dropoffLongitude: 112.7350,
        );

        final fakeGeoMatched = _ScriptedGeoLocationService(
          sequence: const [
            GeoCoordinates(latitude: -7.3181, longitude: 112.7351),
          ],
          ready: false,
        );

        final repo = ErrandRepositoryImpl(initialErrands: [targetErrand]);
        final notifier = ErrandFeedNotifier(repo);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              geoLocationServiceProvider.overrideWithValue(fakeGeoMatched),
              errandRepositoryProvider.overrideWithValue(repo),
              errandFeedNotifierProvider.overrideWith((ref) => notifier),
            ],
            child: const MaterialApp(
              home: DetailScreen(errand: targetErrand),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Pin GPS Ambil: -7.3112, 112.7279'), findsOneWidget);
        expect(find.text('Pin GPS Antar: -7.3180, 112.7350'), findsOneWidget);

        final checkBtn = find.text('Cek Lokasi Ponsel Sekarang');
        await tester.ensureVisible(checkBtn);
        await tester.tap(checkBtn);
        await tester.pumpAndSettle();

        expect(find.byType(LocationVerificationCard), findsOneWidget);
        expect(
          find.textContaining('Sesuai lokasi tujuan penitip'),
          findsOneWidget,
        );

        // Also verify in ErrandOrdersPage Runner completion dialog
        final fakeGeoFar = _ScriptedGeoLocationService(
          sequence: const [
            GeoCoordinates(latitude: -7.3112, longitude: 112.7279),
          ],
          ready: false,
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              geoLocationServiceProvider.overrideWithValue(fakeGeoFar),
              errandRepositoryProvider.overrideWithValue(repo),
              errandFeedNotifierProvider.overrideWith((ref) => notifier),
            ],
            child: const MaterialApp(
              key: ValueKey('orders_gps_verify'),
              home: Scaffold(body: ErrandOrdersPage()),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Switch to 'Tugas Belanja / Antar' tab
        await tester.tap(find.text('Tugas Belanja / Antar'));
        await tester.pumpAndSettle();

        final completeBtn = find.text('Selesaikan Tugas');
        await tester.ensureVisible(completeBtn);
        await tester.tap(completeBtn);
        await tester.pumpAndSettle();

        expect(find.text('Selesaikan Tugas?'), findsOneWidget);
        await tester.tap(find.text('Cek Lokasi Ponsel Sekarang'));
        await tester.pumpAndSettle();

        expect(
          find.textContaining('dari tujuan penitip'),
          findsOneWidget,
        );
      },
    );

    test(
      'default test account fahrel.hafiz@student.pradita.ac.id / 123456 is seeded as the single testing account',
      () async {
        SharedPreferences.setMockInitialValues({});
        AuthService.instance.resetForTest();

        final exists = await AuthService.instance.hasRegisteredAccount(
          'fahrel.hafiz@student.pradita.ac.id',
        );
        expect(exists, isTrue);

        final loggedIn = await AuthService.instance.loginWithCredentials(
          'fahrel.hafiz@student.pradita.ac.id',
          '123456',
        );
        expect(loggedIn.email, equals('fahrel.hafiz@student.pradita.ac.id'));
        expect(AuthService.hasSeededActivity(loggedIn), isTrue);
      },
    );

    testWidgets(
      'newly registered account has zero activity log/usage on HomepageScreen and AccountSettingsScreen',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        AuthService.instance.resetForTest();

        final freshUser = await tester.runAsync(
          () => AuthService.instance.registerAccount(
            name: 'Dina Pradita',
            email: 'dina.baru@student.pradita.ac.id',
            password: 'password123',
            nim: '2210104099',
          ),
        );
        expect(freshUser, isNotNull);
        expect(AuthService.hasSeededActivity(freshUser), isFalse);

        final repo = ErrandRepositoryImpl(initialErrands: []);
        final notifier = ErrandFeedNotifier(repo);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              errandRepositoryProvider.overrideWithValue(repo),
              errandFeedNotifierProvider.overrideWith((ref) => notifier),
            ],
            child: const MaterialApp(home: HomepageScreen()),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        expect(find.text('Halo, Dina Pradita'), findsOneWidget);
        expect(find.text('0 Titipan'), findsOneWidget);
        expect(find.text('0%'), findsOneWidget);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              errandRepositoryProvider.overrideWithValue(repo),
              errandFeedNotifierProvider.overrideWith((ref) => notifier),
            ],
            child: const MaterialApp(home: AccountSettingsScreen()),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        expect(find.text('Rp 0'), findsAtLeastNWidgets(2));
        expect(find.text('0'), findsOneWidget);
        expect(
          find.text('Belum ada aktivitas dompet atau log penggunaan.'),
          findsOneWidget,
        );
        AuthService.instance.resetForTest();
      },
    );

    testWidgets(
      'LoginScreen adapts dynamically across wide desktop (1280x800) and narrow mobile (320x640) for login & register',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        AuthService.instance.resetForTest();

        // 1. Wide Desktop viewport
        tester.view.physicalSize = const Size(1280, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(home: LoginScreen()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Masuk ke Akun Anda'), findsOneWidget);
        final switcherTopBefore = tester.getTopLeft(find.text('Masuk Akun')).dy;

        // Switch to Daftar Akun on wide desktop -> top stays fixed, expands downward only
        await tester.tap(find.text('Daftar Akun'));
        await tester.pumpAndSettle();

        final switcherTopAfter = tester.getTopLeft(find.text('Masuk Akun')).dy;
        expect((switcherTopAfter - switcherTopBefore).abs(), lessThan(1.0));
        expect(find.text('Buat Akun Mahasiswa'), findsOneWidget);
        final namaTopWide = tester.getTopLeft(find.text('Nama Lengkap')).dy;
        final nimTopWide = tester.getTopLeft(find.text('NIM')).dy;
        expect((namaTopWide - nimTopWide).abs(), lessThan(4.0));

        // 2. Narrow Mobile viewport (320x640) -> flush top (dy == 0), flush left (dx == 0), full width
        tester.view.physicalSize = const Size(320, 640);
        await tester.pumpAndSettle();

        expect(tester.getTopLeft(find.byType(ClipPath)), equals(Offset.zero));
        expect(tester.getSize(find.byType(ClipPath)).width, equals(320.0));
        final namaTopMobile = tester.getTopLeft(find.text('Nama Lengkap')).dy;
        final nimTopMobile = tester.getTopLeft(find.text('NIM')).dy;
        expect(nimTopMobile, greaterThan(namaTopMobile));
        expect(tester.takeException(), isNull);

        // 3. Mid viewport (600x800) -> hero still spans full width (600.0) edge-to-edge
        tester.view.physicalSize = const Size(600, 800);
        await tester.pumpAndSettle();

        expect(tester.getTopLeft(find.byType(ClipPath)), equals(Offset.zero));
        expect(tester.getSize(find.byType(ClipPath)).width, equals(600.0));
        expect(tester.takeException(), isNull);
      },
    );

    test(
      'UserPreferencesService persists preferences and ErrandLocalStorageService isolates new accounts with 0 seeded errands',
      () async {
        SharedPreferences.setMockInitialValues({});
        AuthService.instance.resetForTest();
        UserPreferencesService.instance.resetForTest();

        final freshUser = await AuthService.instance.registerAccount(
          name: 'Nadia Baru',
          email: 'nadia.baru@student.pradita.ac.id',
          password: 'password123',
          nim: '2210104077',
        );
        expect(AuthService.hasSeededActivity(freshUser), isFalse);

        final storage = ErrandLocalStorageService();
        final newUserErrands = await storage.loadErrands();
        expect(newUserErrands, isEmpty);

        await UserPreferencesService.instance.setCommuterRadius(4.5);
        await UserPreferencesService.instance.setOfflineFirstMode(false);
        await UserPreferencesService.instance.setNearbyNotifications(false);
        await UserPreferencesService.instance.setAutoRunnerMode(true);

        expect(UserPreferencesService.instance.commuterRadius, equals(4.5));
        expect(UserPreferencesService.instance.offlineFirstMode, isFalse);
        expect(UserPreferencesService.instance.nearbyNotifications, isFalse);
        expect(UserPreferencesService.instance.autoRunnerMode, isTrue);
        expect(AuthService.instance.isRunner, isTrue);

        UserPreferencesService.instance.resetForTest();
        await UserPreferencesService.instance.load(force: true);
        expect(UserPreferencesService.instance.commuterRadius, equals(4.5));
        expect(UserPreferencesService.instance.offlineFirstMode, isFalse);
        expect(UserPreferencesService.instance.nearbyNotifications, isFalse);
        expect(UserPreferencesService.instance.autoRunnerMode, isTrue);
      },
    );
  });
}

class _ScriptedGeoLocationService extends GeoLocationService {
  final List<GeoCoordinates> sequence;
  final bool ready;
  final Object? errorToThrow;
  int _index = 0;

  _ScriptedGeoLocationService({
    this.sequence = const [],
    this.ready = true,
    this.errorToThrow,
  });

  @override
  Future<bool> isLocationServiceReady() async => ready;

  @override
  Future<GeoCoordinates> getCurrentLocation() async {
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    if (sequence.isEmpty) {
      return const GeoCoordinates(
        latitude: GeoLocationService.campusDefaultLat,
        longitude: GeoLocationService.campusDefaultLng,
      );
    }
    final result = sequence[_index % sequence.length];
    _index++;
    return result;
  }
}
