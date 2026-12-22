/// Status proses pesanan laundry pada LaundryKu.
enum OrderStatus {
  pendingConfirmation('pending_confirmation', 'Menunggu Konfirmasi'),
  accepted('accepted', 'Diterima Outlet'),
  washing('washing', 'Sedang Dicuci'),
  drying('drying', 'Sedang Dikeringkan'),
  ironing('ironing', 'Sedang Disetrika'),
  completed('completed', 'Selesai'),
  pickedUp('picked_up', 'Sudah Diambil');

  const OrderStatus(this.value, this.label);

  final String value;
  final String label;

  static OrderStatus fromString(String? rawStatus) {
    final normalized = (rawStatus ?? '').trim().toLowerCase();
    for (final status in OrderStatus.values) {
      if (status.value == normalized) {
        return status;
      }
    }
    return OrderStatus.pendingConfirmation;
  }
}

/// Status pembayaran yang terpisah dari status pengerjaan laundry.
enum PaymentStatus {
  unpaid('unpaid', 'Belum Dibayar'),
  paid('paid', 'Lunas');

  const PaymentStatus(this.value, this.label);

  final String value;
  final String label;

  static PaymentStatus fromString(String? rawStatus) {
    final normalized = (rawStatus ?? '').trim().toLowerCase();
    if (normalized == PaymentStatus.paid.value) {
      return PaymentStatus.paid;
    }
    return PaymentStatus.unpaid;
  }
}

/// Model pesanan laundry untuk Customer dan Owner LaundryKu.
class OrderModel {
  const OrderModel({
    required this.id,
    required this.orderNumber,
    required this.serviceId,
    required this.serviceName,
    required this.pricePerKg,
    required this.weightKg,
    required this.estimatedCost,
    required this.notes,
    required this.orderStatus,
    required this.paymentStatus,
    required this.createdAt,
    this.customerName = 'Pelanggan',
    this.customerPhone = '',
    this.estimatedFinishAt,
    this.isDemo = false,
  });

  final String id;
  final String orderNumber;
  final String serviceId;
  final String serviceName;
  final int pricePerKg;
  final double weightKg;
  final int estimatedCost;
  final String notes;
  final OrderStatus orderStatus;
  final PaymentStatus paymentStatus;
  final DateTime createdAt;
  final String customerName;
  final String customerPhone;
  final DateTime? estimatedFinishAt;
  final bool isDemo;

  OrderModel copyWith({
    String? id,
    String? orderNumber,
    String? serviceId,
    String? serviceName,
    int? pricePerKg,
    double? weightKg,
    int? estimatedCost,
    String? notes,
    OrderStatus? orderStatus,
    PaymentStatus? paymentStatus,
    DateTime? createdAt,
    String? customerName,
    String? customerPhone,
    DateTime? estimatedFinishAt,
    bool? isDemo,
  }) {
    return OrderModel(
      id: id ?? this.id,
      orderNumber: orderNumber ?? this.orderNumber,
      serviceId: serviceId ?? this.serviceId,
      serviceName: serviceName ?? this.serviceName,
      pricePerKg: pricePerKg ?? this.pricePerKg,
      weightKg: weightKg ?? this.weightKg,
      estimatedCost: estimatedCost ?? this.estimatedCost,
      notes: notes ?? this.notes,
      orderStatus: orderStatus ?? this.orderStatus,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      createdAt: createdAt ?? this.createdAt,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      estimatedFinishAt: estimatedFinishAt ?? this.estimatedFinishAt,
      isDemo: isDemo ?? this.isDemo,
    );
  }
}
