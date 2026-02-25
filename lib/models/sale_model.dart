class Sale {
  final int? id;
  final String customerName;
  final int productId;
  final String productName;
  final String unit;
  final double quantity;
  final double unitPrice;
  final double totalPrice;
  final bool isPaid;
  final String date;

  Sale({
    this.id,
    required this.customerName,
    required this.productId,
    required this.productName,
    required this.unit,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
    required this.isPaid,
    required this.date,
  });

  factory Sale.fromMap(Map<String, dynamic> map) {
    return Sale(
      id: map['id'],
      customerName: map['customer_name'],
      productId: map['product_id'],
      productName: map['product_name'] ?? '',
      unit: map['unit'] ?? '',
      quantity: map['quantity'],
      unitPrice: map['unit_price'] ?? 0.0,
      totalPrice: map['total_price'] ?? 0.0,
      isPaid: map['is_paid'] == 1,
      date: map['date'],
    );
  }

  // ለ Update እና Delete ስራ የግድ ያስፈልጋል
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'customer_name': customerName,
      'product_id': productId,
      'product_name': productName,
      'unit': unit,
      'quantity': quantity,
      'unit_price': unitPrice,
      'total_price': totalPrice,
      'is_paid': isPaid ? 1 : 0,
      'date': date,
    };
  }
}