import '../../../core/utils/json_utils.dart';

/// A part from the local catalog.
class Product {
  const Product({
    required this.id,
    required this.name,
    this.defaultCode = '',
    this.barcode = '',
    this.price = 0,
    this.uom = '',
    this.category = '',
    this.imageUrl = '',
    this.billableDefault = true,
    this.tracking = '',
    this.vanQty,
  });

  final int id;
  final String name;
  final String defaultCode;
  final String barcode;
  final double price;
  final String uom;
  final String category;
  final String imageUrl;
  final bool billableDefault;
  final String tracking;

  /// Quantity in my van, null when unknown.
  final double? vanQty;

  factory Product.fromJson(Map<String, dynamic> j) => Product(
        id: asInt(j['id']),
        name: asString(j['name']),
        defaultCode: asString(j['default_code']),
        barcode: asString(j['barcode']),
        price: asDouble(j['price']),
        uom: asString(j['uom']),
        category: asString(j['category']),
        imageUrl: asString(j['image_url']),
        billableDefault: asBool(j['billable_default'], true),
        tracking: asString(j['tracking']),
        vanQty: asDoubleOrNull(j['van_qty']),
      );
}
