class Receipt {
  final int id;
  final String brand;
  final String date;
  final double amount;
  final String store;
  final String category;
  final String notes;
  final String purchaseDate;
  final double totalPrice;
  final String storeAddress;
  final String? name;
  final bool isFavorite;
  final String itemsJson;
  final String? imagePath;

  Receipt({
    this.id = 0,
    required this.brand,
    required this.date,
    required this.amount,
    required this.store,
    required this.category,
    required this.notes,
    required this.purchaseDate,
    required this.totalPrice,
    required this.storeAddress,
    this.name,
    this.isFavorite = false,
    this.itemsJson = '[]',
    this.imagePath,
  });

  Receipt copyWith({
    int? id,
    String? brand,
    String? date,
    double? amount,
    String? store,
    String? category,
    String? notes,
    String? purchaseDate,
    double? totalPrice,
    String? storeAddress,
    String? name,
    bool? isFavorite,
    String? itemsJson,
    String? imagePath,
  }) =>
      Receipt(
        id: id ?? this.id,
        brand: brand ?? this.brand,
        date: date ?? this.date,
        amount: amount ?? this.amount,
        store: store ?? this.store,
        category: category ?? this.category,
        notes: notes ?? this.notes,
        purchaseDate: purchaseDate ?? this.purchaseDate,
        totalPrice: totalPrice ?? this.totalPrice,
        storeAddress: storeAddress ?? this.storeAddress,
        name: name ?? this.name,
        isFavorite: isFavorite ?? this.isFavorite,
        itemsJson: itemsJson ?? this.itemsJson,
        imagePath: imagePath ?? this.imagePath,
      );

  Map<String, dynamic> toMap() => {
        'id': id == 0 ? null : id,
        'brand': brand,
        'date': date,
        'amount': amount,
        'store': store,
        'category': category,
        'notes': notes,
        'purchaseDate': purchaseDate,
        'totalPrice': totalPrice,
        'storeAddress': storeAddress,
        'name': name,
        'isFavorite': isFavorite ? 1 : 0,
        'itemsJson': itemsJson,
        'imagePath': imagePath,
      };

  factory Receipt.fromMap(Map<String, dynamic> map) => Receipt(
        id: map['id'] as int,
        brand: map['brand'] as String,
        date: map['date'] as String,
        amount: (map['amount'] as num).toDouble(),
        store: map['store'] as String,
        category: map['category'] as String,
        notes: map['notes'] as String,
        purchaseDate: map['purchaseDate'] as String,
        totalPrice: (map['totalPrice'] as num).toDouble(),
        storeAddress: map['storeAddress'] as String,
        name: map['name'] as String?,
        isFavorite: (map['isFavorite'] as int) == 1,
        itemsJson: map['itemsJson'] as String? ?? '[]',
        imagePath: map['imagePath'] as String?,
      );
}
