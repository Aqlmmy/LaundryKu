import 'package:cloud_firestore/cloud_firestore.dart';

import 'order_model.dart';

/// Model log perubahan status pesanan pada subcollection `order_status_logs`.
class OrderStatusLogModel {
  const OrderStatusLogModel({
    required this.id,
    required this.oldStatus,
    required this.newStatus,
    required this.timestamp,
    required this.actorUid,
  });

  final String id;
  final OrderStatus oldStatus;
  final OrderStatus newStatus;
  final DateTime timestamp;
  final String actorUid;

  factory OrderStatusLogModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? <String, dynamic>{};
    return OrderStatusLogModel.fromMap(data, documentId: doc.id);
  }

  factory OrderStatusLogModel.fromMap(
    Map<String, dynamic> map, {
    String? documentId,
  }) {
    final rawTime = map['timestamp'];
    DateTime parsedTime;
    if (rawTime is Timestamp) {
      parsedTime = rawTime.toDate();
    } else if (rawTime is DateTime) {
      parsedTime = rawTime;
    } else if (rawTime is String) {
      parsedTime = DateTime.tryParse(rawTime) ?? DateTime.now();
    } else {
      parsedTime = DateTime.now();
    }

    return OrderStatusLogModel(
      id: documentId ?? '',
      oldStatus: OrderStatus.fromString(map['oldStatus'] as String?),
      newStatus: OrderStatus.fromString(map['newStatus'] as String?),
      timestamp: parsedTime,
      actorUid: (map['actorUid'] as String?)?.trim() ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'oldStatus': oldStatus.value,
      'newStatus': newStatus.value,
      'timestamp': Timestamp.fromDate(timestamp),
      'actorUid': actorUid,
    };
  }
}
