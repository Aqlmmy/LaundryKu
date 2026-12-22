import 'package:get/get.dart';

import '../../../data/models/order_model.dart';
import 'owner_orders_controller.dart';

/// Controller untuk daftar dan ringkasan transaksi Owner (Milestone 05).
class OwnerTransactionsController extends GetxController {
  OwnerTransactionsController({required OwnerOrdersController ordersController})
      : _ordersController = ordersController;

  final OwnerOrdersController _ordersController;

  final Rxn<PaymentStatus> selectedPaymentFilter = Rxn<PaymentStatus>();

  List<OrderModel> get allTransactions => _ordersController.orders;

  List<OrderModel> get filteredTransactions {
    final filter = selectedPaymentFilter.value;
    if (filter == null) return allTransactions.toList();
    return allTransactions.where((o) => o.paymentStatus == filter).toList();
  }

  int get paidRevenueTotal => allTransactions
      .where((o) => o.paymentStatus == PaymentStatus.paid)
      .fold(0, (sum, o) => sum + o.estimatedCost);

  int get unpaidTotal => allTransactions
      .where((o) => o.paymentStatus == PaymentStatus.unpaid)
      .fold(0, (sum, o) => sum + o.estimatedCost);

  int get paidCount => allTransactions
      .where((o) => o.paymentStatus == PaymentStatus.paid)
      .length;

  int get unpaidCount => allTransactions
      .where((o) => o.paymentStatus == PaymentStatus.unpaid)
      .length;

  void setPaymentFilter(PaymentStatus? status) {
    selectedPaymentFilter.value = status;
  }
}
