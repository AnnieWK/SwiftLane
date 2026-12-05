import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/config/backend_config.dart';
import '../models/delivery_job.dart';
import '../models/app_notification.dart';
import '../models/business_registration.dart';
import '../models/navigation_route.dart';
import '../models/ride_request.dart';
import '../models/user_model.dart';
import '../services/local_order_cache.dart';
import '../services/next_backend_service.dart';
import '../services/supabase_service.dart';
import 'constants/pickup_points.dart';

class AppState extends ChangeNotifier {
  AppState() {
    _seedDemoAccounts();
    _seedDemoDeliveries();
    unawaited(_startNextBackendSync());
  }

  SwiftLaneUser? currentUser;
  final List<RideRequest> rideHistory = [];
  final List<DeliveryJob> deliveries = [];
  final List<AppNotification> notifications = [];
  final Map<String, Uint8List> _profileImages = {};
  final Map<String, _DemoAccount> _accounts = {};
  final SupabaseService _backend = SupabaseService();
  final LocalOrderCache _orderCache = LocalOrderCache();
  final NextBackendService _nextBackend = NextBackendService();
  Timer? _nextSyncTimer;
  StreamSubscription<List<DeliveryJob>>? _ordersSubscription;
  bool loadingSession = false;
  String? backendError;
  bool backendOnline = false;

  bool get backendConfigured => true;
  int get unreadNotificationCount =>
      notifications.where((item) => !item.isRead).length;

  Future<void> _startNextBackendSync() async {
    await _syncFromNextBackend();
    _nextSyncTimer = Timer.periodic(
      const Duration(seconds: 4),
      (_) => unawaited(_syncFromNextBackend()),
    );
  }

  Future<void> _syncFromNextBackend() async {
    try {
      final remoteJobs = await _nextBackend.fetchDeliveries();
      final merged = remoteJobs.map((remote) {
        final local = deliveryById(remote.request.id);
        if (local == null) return remote;
        return remote.copyWith(
          riderProof: local.riderProof,
          customerProof: local.customerProof,
          riderProofPath: local.riderProofPath,
          customerProofPath: local.customerProofPath,
        );
      }).toList();
      deliveries
        ..clear()
        ..addAll(merged);
      final user = currentUser;
      if (user != null) {
        notifications
          ..clear()
          ..addAll(await _nextBackend.fetchNotifications(user));
      }
      backendOnline = true;
      backendError = null;
      notifyListeners();
    } catch (error) {
      final wasOnline = backendOnline;
      backendOnline = false;
      backendError = 'Start the SwiftLane backend to synchronize devices.';
      await _syncFromLocalCache();
      if (wasOnline) notifyListeners();
    }
  }

  Future<void> _syncFromLocalCache() async {
    final cached = await _orderCache.load();
    if (cached.isEmpty) return;
    var changed = false;
    for (final incoming in cached) {
      final index = deliveries.indexWhere(
        (job) => job.request.id == incoming.request.id,
      );
      if (index == -1) {
        deliveries.insert(0, incoming);
        _addLocalStatusNotification(incoming, isNew: true);
        changed = true;
        continue;
      }
      final current = deliveries[index];
      if (incoming.status.index > current.status.index ||
          incoming.riderId != current.riderId ||
          incoming.hasRiderProof != current.hasRiderProof ||
          incoming.hasCustomerProof != current.hasCustomerProof) {
        deliveries[index] = incoming.copyWith(
          riderProof: current.riderProof,
          customerProof: current.customerProof,
        );
        _addLocalStatusNotification(incoming);
        changed = true;
      }
    }
    if (changed) notifyListeners();
  }

  void _addLocalStatusNotification(DeliveryJob job, {bool isNew = false}) {
    final user = currentUser;
    if (user == null) return;
    final forRider = user.isRider &&
        ((isNew && job.status == DeliveryStatus.available) ||
            (job.riderId == user.uid &&
                job.status == DeliveryStatus.delivered));
    final forCustomer = job.customerId == user.uid &&
        job.status != DeliveryStatus.available;
    if (!forRider && !forCustomer) return;
    final id = 'local-${job.request.id}-${job.status.name}-${user.uid}';
    if (notifications.any((item) => item.id == id)) return;
    final title = switch (job.status) {
      DeliveryStatus.available => 'New delivery available',
      DeliveryStatus.accepted => 'Rider assigned',
      DeliveryStatus.pickedUp => 'Parcel collected',
      DeliveryStatus.inTransit => 'Delivery in transit',
      DeliveryStatus.awaitingCustomerProof => 'Confirm delivery',
      DeliveryStatus.delivered => 'Delivery completed',
    };
    final message = switch (job.status) {
      DeliveryStatus.available =>
        'A customer requested a delivery to ${job.request.destinationLabel}.',
      DeliveryStatus.accepted => 'A rider accepted your delivery.',
      DeliveryStatus.pickedUp => 'Your rider collected the parcel.',
      DeliveryStatus.inTransit => 'Your parcel is on the way.',
      DeliveryStatus.awaitingCustomerProof =>
        'The rider submitted a photo. Confirm that you received the parcel.',
      DeliveryStatus.delivered => 'The customer confirmed the delivery.',
    };
    notifications.insert(
      0,
      AppNotification(
        id: id,
        deliveryId: job.request.id,
        title: title,
        message: message,
        createdAt: DateTime.now(),
      ),
    );
  }

  Future<void> refreshBackend() => _syncFromNextBackend();

  // Kept only for backward compatibility with older Supabase-enabled builds.
  // ignore: unused_element
  Future<void> _restorePersistentSession() async {
    loadingSession = true;
    notifyListeners();
    try {
      deliveries
        ..clear()
        ..addAll(await _orderCache.load());
      notifyListeners();
      currentUser = await _backend.restoreSession();
      if (currentUser != null) {
        await _startOrderSync();
        final photo = await _backend.loadProfilePhoto();
        if (photo != null) _profileImages[currentUser!.uid] = photo;
      }
    } catch (error) {
      backendError = error.toString();
    } finally {
      loadingSession = false;
      notifyListeners();
    }
  }

  Future<void> _startOrderSync() async {
    await _ordersSubscription?.cancel();
    deliveries
      ..clear()
      ..addAll(await _backend.fetchOrders());
    _ordersSubscription = _backend.watchOrders().listen(
      (jobs) {
        deliveries
          ..clear()
          ..addAll(jobs);
        unawaited(_orderCache.save(jobs));
        notifyListeners();
      },
      onError: (Object error) {
        backendError = error.toString();
        notifyListeners();
      },
    );
  }

  void _seedDemoAccounts() {
    _accounts['customer@swiftlane.demo'] = _DemoAccount(
      password: 'customer123',
      user: SwiftLaneUser(
        uid: 'demo-customer',
        fullName: 'Demo Customer',
        phone: '0240000001',
        email: 'customer@swiftlane.demo',
      ),
    );
    _accounts['rider@swiftlane.demo'] = _DemoAccount(
      password: 'rider123',
      user: SwiftLaneUser(
        uid: 'demo-rider',
        fullName: 'Demo Rider',
        phone: '0240000002',
        email: 'rider@swiftlane.demo',
        accountType: AccountType.rider,
        dateOfBirth: DateTime(2000, 5, 20),
        hasLicense: true,
        licenseNumber: 'SL-DEMO-1001',
        licenseExpiry: DateTime(2030, 12, 31),
      ),
    );
    _accounts['staff@swiftlane.demo'] = _DemoAccount(
      password: 'staff123',
      user: SwiftLaneUser(
        uid: 'demo-staff',
        fullName: 'Dispatch Staff',
        phone: '0240000003',
        email: 'staff@swiftlane.demo',
        accountType: AccountType.staff,
      ),
    );
    _accounts['business@swiftlane.demo'] = _DemoAccount(
      password: 'business123',
      user: SwiftLaneUser(
        uid: 'business-demo',
        fullName: 'SwiftLane Demo Shop',
        phone: '0240000004',
        email: 'business@swiftlane.demo',
        accountType: AccountType.business,
      ),
    );
  }

  void _seedDemoDeliveries() {
    final circle = kSwiftLanePickupPoints[0];
    final osu = kSwiftLanePickupPoints[1];
    final madina = kSwiftLanePickupPoints[2];
    final kejetia = kSwiftLanePickupPoints[6];
    final adum = kSwiftLanePickupPoints[7];

    deliveries.addAll([
      DeliveryJob(
        request: RideRequest(
          id: 'demo-delivery-1',
          pickupPoint: circle,
          destinationPoint: osu,
          destinationAddress: osu.name,
          destinationLat: osu.latitude,
          destinationLng: osu.longitude,
          courierType: CourierType.motorcycle,
          distanceKm: 6.4,
        ),
        customerId: 'demo-customer',
        isDemo: true,
      ),
      DeliveryJob(
        request: RideRequest(
          id: 'demo-delivery-2',
          pickupPoint: madina,
          destinationPoint: circle,
          destinationAddress: circle.name,
          destinationLat: circle.latitude,
          destinationLng: circle.longitude,
          courierType: CourierType.car,
          distanceKm: 13.2,
        ),
        customerId: 'demo-customer',
        isDemo: true,
      ),
      DeliveryJob(
        request: RideRequest(
          id: 'demo-delivery-3',
          pickupPoint: kejetia,
          destinationPoint: adum,
          destinationAddress: adum.name,
          destinationLat: adum.latitude,
          destinationLng: adum.longitude,
          courierType: CourierType.van,
          distanceKm: 3.8,
        ),
        customerId: 'business-demo',
        isDemo: true,
      ),
    ]);
  }

  SwiftLaneUser? authenticate({
    required String email,
    required String password,
    required bool staffPortal,
  }) {
    final account = _accounts[email.trim().toLowerCase()];
    if (account == null || account.password != password) return null;
    final portalMatches = staffPortal
        ? account.user.usesStaffPortal
        : !account.user.usesStaffPortal;
    if (!portalMatches) return null;
    currentUser = account.user;
    unawaited(_syncFromNextBackend());
    notifyListeners();
    return currentUser;
  }

  Future<SwiftLaneUser?> authenticatePersistent({
    required String email,
    required String password,
    required bool staffPortal,
    bool businessPortal = false,
  }) async {
    if (!isSupabaseConfigured) {
      final user = authenticate(
        email: email,
        password: password,
        staffPortal: staffPortal,
      );
      if (businessPortal && user?.isBusiness != true) return null;
      if (!businessPortal && !staffPortal && user?.isBusiness == true) {
        currentUser = null;
        return null;
      }
      return user;
    }
    try {
      final user = await _backend.signIn(email: email, password: password);
      final portalMatches = businessPortal
          ? user.isBusiness
          : staffPortal
              ? user.usesStaffPortal
              : !user.usesStaffPortal && !user.isBusiness;
      if (!portalMatches) {
        await _backend.signOut();
        return null;
      }
      currentUser = user;
      await _startOrderSync();
      notifyListeners();
      return user;
    } catch (error) {
      backendError = error.toString();
      notifyListeners();
      return null;
    }
  }

  bool registerUser(SwiftLaneUser user, String password) {
    final email = user.email.trim().toLowerCase();
    if (_accounts.containsKey(email)) return false;
    _accounts[email] = _DemoAccount(user: user, password: password);
    currentUser = user;
    unawaited(_syncFromNextBackend());
    notifyListeners();
    return true;
  }

  Future<SwiftLaneUser?> registerUserPersistent(
    SwiftLaneUser user,
    String password,
  ) async {
    if (!isSupabaseConfigured) {
      return registerUser(user, password) ? currentUser : null;
    }
    try {
      currentUser = await _backend.signUp(draft: user, password: password);
      await _startOrderSync();
      notifyListeners();
      return currentUser;
    } catch (error) {
      backendError = error.toString();
      notifyListeners();
      return null;
    }
  }

  Future<SwiftLaneUser?> registerBusiness(
    BusinessRegistration registration,
  ) async {
    if (!isSupabaseConfigured) {
      final user = SwiftLaneUser(
        uid: 'business-${DateTime.now().microsecondsSinceEpoch}',
        fullName: registration.businessName,
        phone: registration.phone,
        email: registration.email,
        accountType: AccountType.business,
      );
      return registerUser(user, registration.password) ? user : null;
    }
    try {
      currentUser = await _backend.registerBusiness(registration);
      await _startOrderSync();
      notifyListeners();
      return currentUser;
    } catch (error) {
      backendError = error.toString();
      notifyListeners();
      return null;
    }
  }

  void setUser(SwiftLaneUser user) {
    currentUser = user;
    notifyListeners();
  }

  void clearUser() {
    currentUser = null;
    notifications.clear();
    if (isSupabaseConfigured) {
      deliveries.clear();
      unawaited(_ordersSubscription?.cancel());
      _ordersSubscription = null;
      unawaited(_backend.signOut());
    }
    notifyListeners();
  }

  Uint8List? profileImageFor(String uid) => _profileImages[uid];

  void setProfileImage(String uid, Uint8List bytes) {
    _profileImages[uid] = bytes;
    if (isSupabaseConfigured) {
      unawaited(_backend.saveProfilePhoto(bytes).catchError((Object error) {
        backendError = error.toString();
        notifyListeners();
      }));
    }
    notifyListeners();
  }

  List<DeliveryJob> get riderJobs {
    final user = currentUser;
    if (user == null) return const [];
    if (user.isStaff) return List.unmodifiable(deliveries);
    return deliveries
        .where((job) =>
            job.status == DeliveryStatus.available || job.riderId == user.uid)
        .toList(growable: false);
  }

  List<DeliveryJob> get customerJobs {
    final uid = currentUser?.uid;
    if (uid == null) return const [];
    return deliveries
        .where((job) => job.customerId == uid)
        .toList(growable: false);
  }

  DeliveryJob? deliveryById(String id) {
    for (final job in deliveries) {
      if (job.request.id == id) return job;
    }
    return null;
  }

  Future<NavigationRoute> fetchNavigationRoute({
    required double originLat,
    required double originLng,
    required double destinationLat,
    required double destinationLng,
  }) {
    if (!isSupabaseConfigured) {
      throw StateError(
        'Configure Supabase and deploy the google-route Edge Function first.',
      );
    }
    return _backend.fetchNavigationRoute(
      originLat: originLat,
      originLng: originLng,
      destinationLat: destinationLat,
      destinationLng: destinationLng,
    );
  }

  void createDelivery(RideRequest request) {
    if (deliveryById(request.id) != null) return;
    deliveries.insert(
      0,
      DeliveryJob(
        request: request,
        customerId: currentUser?.uid ?? 'guest-customer',
      ),
    );
    final created = deliveryById(request.id);
    if (created != null) {
      unawaited(_orderCache.save(deliveries));
      unawaited(_nextBackend.createDelivery(created).then(
            (_) => _syncFromNextBackend(),
          ).catchError((Object error) {
            backendOnline = false;
            backendError = 'Delivery saved on this device. Start the backend to share it with riders.';
            notifyListeners();
          }));
    }
    if (isSupabaseConfigured) {
      unawaited(_backend.createOrder(request).catchError((Object error) {
        backendError = error.toString();
        notifyListeners();
      }));
    }
    notifyListeners();
  }

  void acceptDelivery(String id) {
    final user = currentUser;
    if (user == null) return;
    _updateJob(
      id,
      (job) => job.copyWith(
        status: DeliveryStatus.accepted,
        riderId: user.uid,
      ),
    );
    final accepted = deliveryById(id);
    if (accepted != null) {
      unawaited(_nextBackend
          .updateDelivery(id, status: accepted.status, riderId: user.uid)
          .then((_) => _syncFromNextBackend())
          .catchError((Object _) {}));
    }
    if (isSupabaseConfigured) {
      unawaited(_backend.acceptOrder(id));
    }
  }

  void advanceDelivery(String id) {
    _updateJob(id, (job) {
      final next = switch (job.status) {
        DeliveryStatus.accepted => DeliveryStatus.pickedUp,
        DeliveryStatus.pickedUp => DeliveryStatus.inTransit,
        _ => job.status,
      };
      return job.copyWith(status: next);
    });
    final status = deliveryById(id)?.status;
    if (status != null) {
      unawaited(_nextBackend
          .updateDelivery(id, status: status)
          .then((_) => _syncFromNextBackend())
          .catchError((Object _) {}));
    }
    if (isSupabaseConfigured && status != null) {
      unawaited(_backend.setOrderStatus(id, status));
    }
  }

  void submitRiderProof(String id, Uint8List bytes) {
    _updateJob(
      id,
      (job) => job.copyWith(
        riderProof: bytes,
        status: DeliveryStatus.awaitingCustomerProof,
      ),
    );
    unawaited(_nextBackend
        .updateDelivery(
          id,
          status: DeliveryStatus.awaitingCustomerProof,
          riderProofSubmitted: true,
        )
        .then((_) => _syncFromNextBackend())
        .catchError((Object _) {}));
    if (isSupabaseConfigured) {
      unawaited(_backend.saveProof(orderId: id, bytes: bytes, customer: false));
    }
  }

  void submitCustomerProof(String id, Uint8List bytes) {
    _updateJob(id, (job) {
      final completed = job.copyWith(
        customerProof: bytes,
        status: job.hasRiderProof
            ? DeliveryStatus.delivered
            : DeliveryStatus.awaitingCustomerProof,
      );
      if (completed.status == DeliveryStatus.delivered &&
          !rideHistory.any((ride) => ride.id == completed.request.id)) {
        rideHistory.insert(0, completed.request);
      }
      return completed;
    });
    final status = deliveryById(id)?.status;
    if (status != null) {
      unawaited(_nextBackend
          .updateDelivery(
            id,
            status: status,
            customerProofSubmitted: true,
          )
          .then((_) => _syncFromNextBackend())
          .catchError((Object _) {}));
    }
    if (isSupabaseConfigured) {
      unawaited(_backend.saveProof(orderId: id, bytes: bytes, customer: true));
    }
  }

  @override
  void dispose() {
    _nextSyncTimer?.cancel();
    _ordersSubscription?.cancel();
    super.dispose();
  }

  void markNotificationRead(String id) {
    final user = currentUser;
    if (user == null) return;
    final index = notifications.indexWhere((item) => item.id == id);
    if (index == -1 || notifications[index].isRead) return;
    notifications[index] = notifications[index].copyWith(isRead: true);
    notifyListeners();
    unawaited(
      _nextBackend
          .markNotificationRead(id, user.uid)
          .catchError((Object _) {}),
    );
  }

  void _updateJob(String id, DeliveryJob Function(DeliveryJob) update) {
    final index = deliveries.indexWhere((job) => job.request.id == id);
    if (index == -1) return;
    deliveries[index] = update(deliveries[index]);
    unawaited(_orderCache.save(deliveries));
    notifyListeners();
  }
}

class _DemoAccount {
  final SwiftLaneUser user;
  final String password;
  const _DemoAccount({required this.user, required this.password});
}
