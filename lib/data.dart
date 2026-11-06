class Shipment {
  final String id;
  final String fromCity;
  final String fromState;
  final String fromCode;
  final String toCity;
  final String toState;
  final String toCode;
  final String status; // in_transit, delivered, delayed, out_for_delivery
  final int progress;
  final String date;
  final String eta;

  String get origin => '$fromCity, $fromState';
  String get destination => '$toCity, $toState';

  Shipment({
    required this.id,
    required this.fromCity,
    required this.fromState,
    required this.fromCode,
    required this.toCity,
    required this.toState,
    required this.toCode,
    required this.status,
    required this.progress,
    required this.date,
    required this.eta,
  });

  factory Shipment.fromFirestore(dynamic doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Shipment(
      id: doc.id,
      fromCity: data['fromCity'] ?? '',
      fromState: data['fromState'] ?? '',
      fromCode: data['fromCode'] ?? '',
      toCity: data['toCity'] ?? '',
      toState: data['toState'] ?? '',
      toCode: data['toCode'] ?? '',
      status: data['status'] ?? 'pending',
      progress: data['progress'] ?? 0,
      date: data['date'] ?? '',
      eta: data['eta'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'fromCity': fromCity,
      'fromState': fromState,
      'fromCode': fromCode,
      'toCity': toCity,
      'toState': toState,
      'toCode': toCode,
      'status': status,
      'progress': progress,
      'date': date,
      'eta': eta,
    };
  }
}

final List<Shipment> mockShipments = [
  Shipment(
    id: 'VLO-7829461',
    fromCity: 'Los Angeles',
    fromState: 'CA',
    fromCode: 'LAX',
    toCity: 'New York',
    toState: 'NY',
    toCode: 'JFK',
    status: 'in_transit',
    progress: 72,
    date: 'Oct 4, 2026',
    eta: 'Oct 9, 2026',
  ),
  Shipment(
    id: 'VLO-5613294',
    fromCity: 'San Francisco',
    fromState: 'CA',
    fromCode: 'SFO',
    toCity: 'Seattle',
    toState: 'WA',
    toCode: 'SEA',
    status: 'delivered',
    progress: 100,
    date: 'Sep 29, 2026',
    eta: 'Oct 2, 2026',
  ),
  Shipment(
    id: 'VLO-3392817',
    fromCity: 'Boston',
    fromState: 'MA',
    fromCode: 'BOS',
    toCity: 'Austin',
    toState: 'TX',
    toCode: 'AUS',
    status: 'delayed',
    progress: 45,
    date: 'Oct 3, 2026',
    eta: 'Oct 10, 2026',
  ),
];

class AppNotification {
  final String id;
  final String title;
  final String description;
  final String date;
  final String time;
  final String? shipmentId;
  final String category; // shipment, delivery, system
  bool isRead;

  AppNotification({
    required this.id,
    required this.title,
    required this.description,
    required this.date,
    required this.time,
    this.shipmentId,
    required this.category,
    this.isRead = false,
  });
}

final List<AppNotification> mockNotifications = [
  AppNotification(
    id: 'n1',
    title: 'Out for delivery',
    description: 'Expected today',
    date: 'Today',
    time: '8:15 AM',
    shipmentId: 'VLO-5613294',
    category: 'delivery',
    isRead: false,
  ),
  AppNotification(
    id: 'n2',
    title: 'Shipment picked up',
    description: 'Your shipment has left the origin facility.',
    date: 'Yesterday',
    time: '2:30 PM',
    shipmentId: 'VLO-7829461',
    category: 'shipment',
    isRead: false,
  ),
  AppNotification(
    id: 'n3',
    title: 'Delivery delayed',
    description: 'Weather conditions have caused a delay.',
    date: 'Oct 4, 2026',
    time: '11:45 AM',
    shipmentId: 'VLO-3392817',
    category: 'system',
    isRead: true,
  ),
  AppNotification(
    id: 'n4',
    title: 'Label created',
    description: 'Shipping label has been generated.',
    date: 'Oct 3, 2026',
    time: '9:00 AM',
    shipmentId: 'VLO-3392817',
    category: 'shipment',
    isRead: true,
  ),
];
