import 'package:get/get.dart';

import '../../../data/models/order_model.dart';
import '../../../data/services/owner_demo_service.dart';

/// Controller transaksi Owner berbasis data demo lokal (Milestone 06D).
class OwnerTransactionsController extends GetxController {
  OwnerTransactionsController({OwnerDemoService? demoService})
      : _demoService = demoService ?? const OwnerDemoService();

  final OwnerDemoService _demoService;

  final RxList<OrderModel> transactions = <OrderModel>[].obs;
  final Rxn<PaymentStatus> selectedPaymentFilter = Rxn<PaymentStatus>();

  @override
  void onInit() {
    super.onInit();
    loadTransactionsDemo();
  }

  void loadTransactionsDemo() {
    transactions.assignAll(_demoService.getDemoOrders());
  }

  List<OrderModel> get filteredTransactions {
    final filter = selectedPaymentFilter.value;
    if (filter == null) return transactions.toList();
    return transactions.where((o) => o.paymentStatus == filter).toList();
  }

  int get paidRevenueTotal => transactions
      .where((o) => o.paymentStatus == PaymentStatus.paid)
      .fold(0, (sum, o) => sum + o.estimatedCost);

  int get unpaidTotal => transactions
      .where((o) => o.paymentStatus == PaymentStatus.unpaid)
      .fold(0, (sum, o) => sum + o.estimatedCost);

  int get paidCount =>
      transactions.where((o) => o.paymentStatus == PaymentStatus.paid).length;

  int get unpaidCount =>
      transactions.where((o) => o.paymentStatus == PaymentStatus.unpaid).length;

  void setPaymentFilter(PaymentStatus? status) {
    selectedPaymentFilter.value = status;
  }
}
