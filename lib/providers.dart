import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data.dart';

final firebaseFirestoreProvider = Provider<FirebaseFirestore>((ref) {
  return FirebaseFirestore.instance;
});

final shipmentsStreamProvider = StreamProvider<List<Shipment>>((ref) {
  final firestore = ref.watch(firebaseFirestoreProvider);
  return firestore.collection('shipments').snapshots().map((snapshot) {
    return snapshot.docs.map((doc) => Shipment.fromFirestore(doc)).toList();
  });
});

class NotificationsNotifier extends Notifier<List<AppNotification>> {
  @override
  List<AppNotification> build() {
    return [...mockNotifications];
  }

  void markAsRead(String id) {
    state = [
      for (final n in state)
        if (n.id == id)
          AppNotification(
            id: n.id,
            title: n.title,
            description: n.description,
            date: n.date,
            time: n.time,
            shipmentId: n.shipmentId,
            category: n.category,
            isRead: true,
          )
        else
          n,
    ];
  }

  void markAllAsRead() {
    state = [
      for (final n in state)
        if (!n.isRead)
          AppNotification(
            id: n.id,
            title: n.title,
            description: n.description,
            date: n.date,
            time: n.time,
            shipmentId: n.shipmentId,
            category: n.category,
            isRead: true,
          )
        else
          n,
    ];
  }
}

final notificationsProvider =
    NotifierProvider<NotificationsNotifier, List<AppNotification>>(() {
      return NotificationsNotifier();
    });
