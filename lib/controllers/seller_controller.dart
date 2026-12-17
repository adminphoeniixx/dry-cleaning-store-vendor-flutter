import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/api_constants.dart';
import '../core/api_exception.dart';
import '../models/api_models.dart';
import '../services/api_service.dart';

class SellerController extends ChangeNotifier {
  SellerController({ApiService? api}) : api = api ?? ApiService() {
    _watchTokenRefresh();
  }
  final ApiService api;
  StreamSubscription<String>? _tokenRefreshSubscription;
  bool loading = false;
  bool initialized = false;
  String? token, storeId, storeName, managerName;
  List<ApiOrder> orders = [];
  List<Rider> riders = [];
  bool ridersLoading = false;
  String? ridersError;
  int unreadCount = 0;
  bool get signedIn => token != null;
  Future<void> restoreSession() async {
    final p = await SharedPreferences.getInstance();
    token = p.getString('seller_token');
    storeId = p.getString('seller_store_id');
    storeName = p.getString('seller_store_name');
    managerName = p.getString('seller_manager_name');
    api.token = token;
    try {
      if (signedIn) {
        await _syncDeviceToken();
        await refreshHome();
      }
    } on ApiException catch (error) {
      // Do not leave the user in a permanently broken signed-in state when a
      // stored token has expired or was revoked.
      if (error.statusCode == 401) await _clearSession(p);
    } finally {
      initialized = true;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>> sendOtp(String phone) async =>
      Map<String, dynamic>.from(
        await api.post(ApiConstants.sendOtp, {'phone': phone, 'app': 'store'}),
      );
  Future<void> verifyOtp(String phone, String otp) async {
    final data = Map<String, dynamic>.from(
      await api.post(ApiConstants.verifyOtp, {
        'phone': phone,
        'otp': otp,
        'app': 'store',
        'device_name': 'Seller App',
      }),
    );
    await _saveSession(data);
    await _syncDeviceToken();
    await refreshHome();
  }

  Future<Map<String, dynamic>> registerStore(Map<String, dynamic> body) async =>
      Map<String, dynamic>.from(
        await api.post(ApiConstants.registerStore, body),
      );
  Future<void> _saveSession(Map<String, dynamic> data) async {
    token = '${data['token']}';
    api.token = token;
    if (kDebugMode) debugPrint('[SELLER_API] SAVED TOKEN $token');
    final user = data['user'] as Map? ?? {};
    final store = user['store'] as Map? ?? {};
    storeId = '${store['id'] ?? ''}';
    storeName = '${store['name'] ?? ''}';
    managerName = '${user['name'] ?? 'Manager'}';
    final p = await SharedPreferences.getInstance();
    await p.setString('seller_token', token!);
    await p.setString('seller_store_id', storeId!);
    await p.setString('seller_store_name', storeName!);
    await p.setString('seller_manager_name', managerName!);
  }

  Future<void> refreshHome({String? search}) async {
    loading = true;
    notifyListeners();
    try {
      final result = await Future.wait([
        api.get(
          ApiConstants.orders,
          query: search?.isNotEmpty == true
              ? {'search': search!}
              : {'per_page': '50'},
        ),
        api.get(ApiConstants.unreadNotifications),
      ]);
      final payload = result[0] as Map;
      orders = ((payload['data'] ?? []) as List)
          .whereType<Map>()
          .map((e) => ApiOrder.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      unreadCount = ((result[1] as Map)['unread_count'] as num?)?.toInt() ?? 0;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<ApiOrder> orderDetails(String id) async {
    final response = Map<String, dynamic>.from(await api.get('/orders/$id'));
    // List endpoints contain `data: []`; the detail endpoint returns the
    // individual order under `data` as well.
    final order = response['data'] is Map ? response['data'] as Map : response;
    return ApiOrder.fromJson(Map<String, dynamic>.from(order));
  }

  Future<ApiOrder> updateStatus(String id, String status) async =>
      ApiOrder.fromJson(
        Map<String, dynamic>.from(
          await api.post('/orders/$id/status', {
            'status': status,
            'note': null,
          }),
        ),
      );
  Future<List<Rider>> availableRiders(String orderId) async {
    final d = await api.get('/orders/$orderId/riders') as Map;
    return ((d['data'] ?? []) as List)
        .whereType<Map>()
        .map((e) => Rider.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<ApiOrder> assignRider(String id, String type, String riderId) async =>
      ApiOrder.fromJson(
        Map<String, dynamic>.from(
          await api.post('/orders/$id/assign', {
            'type': type,
            'rider_id': int.tryParse(riderId) ?? riderId,
          }),
        ),
      );
  Future<ApiOrder> cancelOrder(String id, String reason) async =>
      ApiOrder.fromJson(
        Map<String, dynamic>.from(
          await api.post('/orders/$id/cancel', {'reason': reason}),
        ),
      );
  Future<ApiOrder> markPaid(String id) async => ApiOrder.fromJson(
    Map<String, dynamic>.from(await api.post('/orders/$id/paid')),
  );
  Future<ApiOrder> updateItems(
    String id,
    List<Map<String, dynamic>> items,
  ) async => ApiOrder.fromJson(
    Map<String, dynamic>.from(
      await api.put('/orders/$id/items', {'items': items}),
    ),
  );
  Future<List<Map<String, dynamic>>> catalog() async {
    final d = await api.get('/stores/$storeId/catalog') as Map;
    return ((d['data'] ?? d['services'] ?? []) as List)
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  Future<List<AppNotification>> notifications() async {
    final d = await api.get(ApiConstants.notifications) as Map;
    return ((d['data'] ?? []) as List)
        .whereType<Map>()
        .map((e) => AppNotification.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<void> readNotification(String id) async {
    await api.post('${ApiConstants.notifications}/$id/read');
    unreadCount = unreadCount > 0 ? unreadCount - 1 : 0;
    notifyListeners();
  }

  Future<void> readAllNotifications() async {
    await api.post('${ApiConstants.notifications}/read-all');
    unreadCount = 0;
    notifyListeners();
  }

  Future<Map<String, dynamic>> profile() async =>
      Map<String, dynamic>.from(await api.get(ApiConstants.me));
  Future<Map<String, dynamic>> storeDetails() async =>
      Map<String, dynamic>.from(await api.get('/stores/$storeId'));
  Future<void> registerDevice(
    String fcmToken, {
    String platform = 'android',
  }) async {
    await api.post('/devices', {
      'token': fcmToken,
      'platform': platform,
      'app': 'store',
    });
  }

  Future<void> removeDevice(String fcmToken) async =>
      api.delete('/devices', {'token': fcmToken});

  void _watchTokenRefresh() {
    try {
      _tokenRefreshSubscription = FirebaseMessaging.instance.onTokenRefresh
          .listen((fcmToken) {
            if (signedIn) {
              registerDevice(
                fcmToken,
                platform: _devicePlatform,
              ).catchError((_) {});
            }
          }, onError: (_) {});
    } catch (_) {
      // Messaging is optional on unsupported desktop platforms.
    }
  }

  Future<void> _syncDeviceToken() async {
    try {
      final settings = await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      if (settings.authorizationStatus == AuthorizationStatus.denied) return;

      final fcmToken = await FirebaseMessaging.instance.getToken();
      if (fcmToken != null) {
        await registerDevice(fcmToken, platform: _devicePlatform);
      }
    } catch (_) {
      // A notification token is not required for sign-in or app use.
    }
  }

  String get _devicePlatform => switch (defaultTargetPlatform) {
    TargetPlatform.iOS || TargetPlatform.macOS => 'ios',
    TargetPlatform.android => 'android',
    _ => 'web',
  };

  Future<void> updateProfile(String name, String email) async {
    await api.put(ApiConstants.me, {'name': name, 'email': email});
    managerName = name;
    notifyListeners();
  }

  Future<void> changePassword(String password, String confirmation) async {
    await api.put('${ApiConstants.me}/password', {
      'password': password,
      'password_confirmation': confirmation,
    });
  }

  Future<void> loadRiders() async {
    ridersLoading = true;
    ridersError = null;
    notifyListeners();
    try {
      final d = await api.get(ApiConstants.storeRiders) as Map;
      riders = ((d['data'] ?? []) as List)
          .whereType<Map>()
          .map((e) => Rider.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } catch (e) {
      ridersError = '$e';
    } finally {
      ridersLoading = false;
      notifyListeners();
    }
  }

  Future<void> addRider(Map<String, dynamic> body) async {
    await api.post(ApiConstants.storeRiders, body);
    await loadRiders();
  }

  Future<void> logout() async {
    try {
      // Device token is optional until Firebase messaging is configured.
      await api.post(ApiConstants.logout);
    } catch (_) {}
    final p = await SharedPreferences.getInstance();
    await _clearSession(p);
    riders = [];
    unreadCount = 0;
    notifyListeners();
  }

  Future<void> _clearSession(SharedPreferences preferences) async {
    await Future.wait([
      preferences.remove('seller_token'),
      preferences.remove('seller_store_id'),
      preferences.remove('seller_store_name'),
      preferences.remove('seller_manager_name'),
    ]);
    token = null;
    storeId = null;
    storeName = null;
    managerName = null;
    api.token = null;
    orders = [];
  }

  @override
  void dispose() {
    _tokenRefreshSubscription?.cancel();
    super.dispose();
  }
}
