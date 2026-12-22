import 'dart:async';

import 'package:get/get.dart';

import '../../../data/models/order_model.dart';
import '../../../data/repositories/order_repository.dart';
import '../../auth/controllers/auth_controller.dart';

/// Controller untuk pemantauan pesanan aktif Customer dari Firestore (Milestone 06C).
class CustomerTrackingController extends GetxController {
  CustomerTrackingController({
    required OrderRepository orderRepository,
    AuthController? authController,
  })  : _orderRepository = orderRepository,
        _authController = authController;

  final OrderRepository _orderRepository;
  final AuthController? _authController;

  final RxList<OrderModel> activeOrders = <OrderModel>[].obs;
  final RxBool isLoading = true.obs;
  final RxString errorMessage = ''.obs;
  final RxBool isOfflineCache = false.obs;

  StreamSubscription<List<OrderModel>>? _ordersSubscription;

  @override
  void onInit() {
    super.onInit();
    subscribeActiveOrders();
  }

  @override
  void onClose() {
    _ordersSubscription?.cancel();
    _ordersSubscription = null;
    super.onClose();
  }

  String get _customerId {
    final auth = _authController ??
        (Get.isRegistered<AuthController>()
            ? Get.find<AuthController>()
            : null);
    return auth?.currentUserProfile.value?.uid ?? '';
  }

  /// Memulai stream pesanan aktif milik pengguna yang sedang login.
  void subscribeActiveOrders() {
    _ordersSubscription?.cancel();
    final uid = _customerId;
    if (uid.isEmpty) {
      activeOrders.clear();
      isLoading.value = false;
      errorMessage.value = 'Sesi pengguna tidak ditemukan.';
      return;
    }

    isLoading.value = true;
    errorMessage.value = '';

    _ordersSubscription =
        _orderRepository.watchCustomerActiveOrders(uid).listen(
      (items) {
        activeOrders.assignAll(items);
        isLoading.value = false;
        errorMessage.value = '';
        isOfflineCache.value = false;
      },
      onError: (Object error) async {
        final cached = await _orderRepository.getCachedCustomerOrders(
          uid,
          activeOnly: true,
        );
        isLoading.value = false;
        if (cached.isNotEmpty) {
          activeOrders.assignAll(cached);
          isOfflineCache.value = true;
          errorMessage.value = '';
        } else {
          isOfflineCache.value = false;
          errorMessage.value = error is OrderFailure
              ? error.message
              : 'Gagal memuat status pesanan.';
        }
      },
    );
  }
}
