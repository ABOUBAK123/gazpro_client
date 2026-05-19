class Store {
  final String id;
  final String storeName;
  final String ownerName;
  final String? phone;
  final String? address;
  final double? latitude;
  final double? longitude;
  final String status;
  final List<GasProduct> products;

  Store({
    required this.id,
    required this.storeName,
    required this.ownerName,
    this.phone,
    this.address,
    this.latitude,
    this.longitude,
    required this.status,
    this.products = const [],
  });

  factory Store.fromJson(Map<String, dynamic> j) => Store(
    id: j['id']?.toString() ?? '',
    storeName: j['storeName'] ?? j['store_name'] ?? '',
    ownerName: j['ownerName'] ?? j['owner_name'] ?? '',
    phone: j['phone'],
    address: j['address'],
    latitude: (j['latitude'] as num?)?.toDouble(),
    longitude: (j['longitude'] as num?)?.toDouble(),
    status: j['status'] ?? 'active',
    products: (j['products'] as List? ?? [])
        .map((p) => GasProduct.fromJson(p))
        .toList(),
  );
}

class GasProduct {
  final String id;
  final String brand;
  final String weight;
  final int quantity;
  final double unitPrice;
  final String? brandLogoUrl;

  GasProduct({
    required this.id,
    required this.brand,
    required this.weight,
    required this.quantity,
    required this.unitPrice,
    this.brandLogoUrl,
  });

  factory GasProduct.fromJson(Map<String, dynamic> j) => GasProduct(
    id: j['id']?.toString() ?? '',
    brand: j['brand'] ?? '',
    weight: j['weight'] ?? '',
    quantity: (j['quantity'] as num?)?.toInt() ?? 0,
    unitPrice: (j['unitPrice'] ?? j['unit_price'] as num?)?.toDouble() ?? 0,
    brandLogoUrl: j['brandLogoUrl'] as String?,
  );

  String get label => '$brand ${weight}kg';
}
