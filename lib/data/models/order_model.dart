import 'package:cloud_firestore/cloud_firestore.dart';

/// Status proses pesanan laundry pada LaundryKu.
enum OrderStatus {
  pendingConfirmation('pending_confirmation', 'Menunggu Konfirmasi'),
  accepted('accepted', 'Diterima Outlet'),
  washing('washing', 'Sedang Dicuci'),
  drying('drying', 'Sedang Dikeringkan'),
  ironing('ironing', 'Sedang Disetrika'),
  completed('completed', 'Selesai'),
  pickedUp('picked_up', 'Sudah Diambil'),
  rejected('rejected', 'Ditolak');

  const OrderStatus(this.value, this.label);

  final String value;
  final String label;

  /// Urutan tahapan normal pengerjaan laundry (tidak termasuk rejected).
  static const List<OrderStatus> progressSteps = [
    OrderStatus.pendingConfirmation,
    OrderStatus.accepted,
    OrderStatus.washing,
    OrderStatus.drying,
    OrderStatus.ironing,
    OrderStatus.completed,
    OrderStatus.pickedUp,
  ];

  bool get isTerminal =>
      this == OrderStatus.pickedUp || this == OrderStatus.rejected;

  bool get isActiveForCustomer => !isTerminal;

  /// Status berikutnya dalam alur normal, atau null jika sudah selesai/ditolak.
  OrderStatus? get nextProgressStatus {
    final index = progressSteps.indexOf(this);
    if (index < 0 || index >= progressSteps.length - 1) {
      return null;
    }
    return progressSteps[index + 1];
  }

  /// Memvalidasi apakah transisi ke [target] diperbolehkan.
  bool canTransitionTo(OrderStatus target) {
    if (isTerminal) return false;
    if (this == OrderStatus.pendingConfirmation) {
      return target == OrderStatus.accepted || target == OrderStatus.rejected;
    }
    return nextProgressStatus == target;
  }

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
    this.customerId = '',
    this.customerName = 'Pelanggan',
    this.customerPhone = '',
    required this.serviceId,
    required this.serviceName,
    required this.pricePerKg,
    double? estimatedWeight,
    double? weightKg,
    this.actualWeight,
    int? estimatedPrice,
    int? estimatedCost,
    this.finalPrice,
    required this.notes,
    required this.orderStatus,
    required this.paymentStatus,
    required this.createdAt,
    this.updatedAt,
    DateTime? estimatedCompletion,
    DateTime? estimatedFinishAt,
    this.isDemo = false,
  })  : estimatedWeight = estimatedWeight ?? weightKg ?? 0,
        estimatedPrice = estimatedPrice ?? estimatedCost ?? 0,
        estimatedCompletion = estimatedCompletion ?? estimatedFinishAt;

  final String id;
  final String orderNumber;
  final String customerId;
  final String customerName;
  final String customerPhone;
  final String serviceId;
  final String serviceName;
  final int pricePerKg;
  final double estimatedWeight;
  final double? actualWeight;
  final int estimatedPrice;
  final int? finalPrice;
  final String notes;
  final OrderStatus orderStatus;
  final PaymentStatus paymentStatus;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final DateTime? estimatedCompletion;
  final bool isDemo;

  double get weightKg => actualWeight ?? estimatedWeight;
  int get estimatedCost => finalPrice ?? estimatedPrice;
  DateTime? get estimatedFinishAt => estimatedCompletion;

  /// Membuat [OrderModel] dari dokumen Cloud Firestore.
  factory OrderModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? <String, dynamic>{};
    return OrderModel.fromMap(data, documentId: doc.id);
  }

  /// Membuat [OrderModel] dari Map Firestore atau JSON.
  factory OrderModel.fromMap(
    Map<String, dynamic> map, {
    String? documentId,
  }) {
    final docId = (documentId ?? (map['id'] as String?) ?? '').trim();
    final rawOrderNumber = (map['orderNumber'] as String?)?.trim() ?? '';
    final fallbackNumber = docId.length >= 6
        ? 'LK-${docId.substring(0, 6).toUpperCase()}'
        : 'LK-${docId.toUpperCase()}';

    return OrderModel(
      id: docId,
      orderNumber: rawOrderNumber.isNotEmpty ? rawOrderNumber : fallbackNumber,
      customerId: (map['customerId'] as String?)?.trim() ?? '',
      customerName: (map['customerName'] as String?)?.trim().isNotEmpty == true
          ? (map['customerName'] as String).trim()
          : 'Pelanggan',
      customerPhone: (map['customerPhone'] as String?)?.trim() ?? '',
      serviceId: (map['serviceId'] as String?)?.trim() ?? '',
      serviceName: (map['serviceName'] as String?)?.trim() ?? '',
      pricePerKg: _parseInt(map['pricePerKg']) ?? 0,
      estimatedWeight: _parseDouble(map['estimatedWeight']) ?? 0,
      actualWeight: _parseDouble(map['actualWeight']),
      estimatedPrice: _parseInt(map['estimatedPrice']) ?? 0,
      finalPrice: _parseInt(map['finalPrice']),
      notes: (map['notes'] as String?)?.trim() ?? '',
      orderStatus: OrderStatus.fromString(map['status'] as String?),
      paymentStatus: PaymentStatus.fromString(map['paymentStatus'] as String?),
      createdAt: _parseDateTime(map['createdAt']) ?? DateTime.now(),
      updatedAt: _parseDateTime(map['updatedAt']),
      estimatedCompletion: _parseDateTime(map['estimatedCompletion']),
      isDemo: map['isDemo'] is bool ? map['isDemo'] as bool : false,
    );
  }

  /// Mengubah [OrderModel] menjadi Map yang kompatibel dengan Firestore.
  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'orderNumber': orderNumber,
      'customerId': customerId,
      'customerName': customerName,
      'customerPhone': customerPhone,
      'serviceId': serviceId,
      'serviceName': serviceName,
      'estimatedWeight': estimatedWeight,
      'actualWeight': actualWeight,
      'pricePerKg': pricePerKg,
      'estimatedPrice': estimatedPrice,
      'finalPrice': finalPrice,
      'notes': notes,
      'status': orderStatus.value,
      'paymentStatus': paymentStatus.value,
      'createdAt': Timestamp.fromDate(createdAt),
      if (updatedAt != null) 'updatedAt': Timestamp.fromDate(updatedAt!),
      if (estimatedCompletion != null)
        'estimatedCompletion': Timestamp.fromDate(estimatedCompletion!),
    };
  }

  OrderModel copyWith({
    String? id,
    String? orderNumber,
    String? customerId,
    String? customerName,
    String? customerPhone,
    String? serviceId,
    String? serviceName,
    int? pricePerKg,
    double? estimatedWeight,
    double? actualWeight,
    int? estimatedPrice,
    int? finalPrice,
    String? notes,
    OrderStatus? orderStatus,
    PaymentStatus? paymentStatus,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? estimatedCompletion,
    bool? isDemo,
  }) {
    return OrderModel(
      id: id ?? this.id,
      orderNumber: orderNumber ?? this.orderNumber,
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      serviceId: serviceId ?? this.serviceId,
      serviceName: serviceName ?? this.serviceName,
      pricePerKg: pricePerKg ?? this.pricePerKg,
      estimatedWeight: estimatedWeight ?? this.estimatedWeight,
      actualWeight: actualWeight ?? this.actualWeight,
      estimatedPrice: estimatedPrice ?? this.estimatedPrice,
      finalPrice: finalPrice ?? this.finalPrice,
      notes: notes ?? this.notes,
      orderStatus: orderStatus ?? this.orderStatus,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      estimatedCompletion: estimatedCompletion ?? this.estimatedCompletion,
      isDemo: isDemo ?? this.isDemo,
    );
  }

  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.round();
    return int.tryParse('$value');
  }

  static double? _parseDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is num) return value.toDouble();
    return double.tryParse('$value');
  }

  static DateTime? _parseDateTime(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    return null;
  }
}
