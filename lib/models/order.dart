class Order {
  final String id;
  final String storeId;
  final String storeName;
  final String brand;
  final String weight;
  final int quantity;
  final double unitPrice;
  final double totalPrice;
  final String status;
  final String deliveryAddress;
  final String? clientPhone;
  final String? clientName;
  final DateTime createdAt;
  final String? note;

  Order({
    required this.id,
    required this.storeId,
    required this.storeName,
    required this.brand,
    required this.weight,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
    required this.status,
    required this.deliveryAddress,
    this.clientPhone,
    this.clientName,
    required this.createdAt,
    this.note,
  });

  factory Order.fromJson(Map<String, dynamic> j) => Order(
    id: j['id']?.toString() ?? '',
    storeId: j['storeId'] ?? j['store_id'] ?? '',
    storeName: j['storeName'] ?? j['store_name'] ?? '',
    brand: j['brand'] ?? '',
    weight: j['weight'] ?? '',
    quantity: (j['quantity'] as num?)?.toInt() ?? 1,
    unitPrice: (j['unitPrice'] ?? j['unit_price'] as num?)?.toDouble() ?? 0,
    totalPrice: (j['totalPrice'] ?? j['total_price'] as num?)?.toDouble() ?? 0,
    status: j['status'] ?? 'pending',
    deliveryAddress: j['deliveryAddress'] ?? j['delivery_address'] ?? '',
    clientPhone: j['clientPhone'] ?? j['client_phone'],
    clientName: j['clientName'] ?? j['client_name'],
    createdAt: j['createdAt'] != null
        ? DateTime.tryParse(j['createdAt'].toString()) ?? DateTime.now()
        : DateTime.now(),
    note: j['note'],
  );

  String get statusLabel => switch (status) {
    'pending'   => 'En attente',
    'confirmed' => 'Confirmée',
    'en_route'  => 'En route',
    'delivered' => 'Livrée',
    'cancelled' => 'Annulée',
    _           => status,
  };

  bool get isPending   => status == 'pending';
  bool get isConfirmed => status == 'confirmed';
  bool get isDelivered => status == 'delivered';
}
