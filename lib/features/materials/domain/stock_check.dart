/// Van stock rules for adding parts.
class StockCheck {
  const StockCheck({this.available, this.requested = 0});

  /// Quantity left in the van for this order (van quantity minus what other open orders already planned). Null when unknown.
  final double? available;

  /// Total quantity of the product wanted on this order.
  final double requested;

  /// The van is known to have less than requested.
  bool get wouldGoNegative => available != null && requested > available! + 1e-9;

  /// What is left after this order (may be negative).
  double? get remaining => available == null ? null : available! - requested;

  /// Blocks adding only when the server forbids negative stock.
  bool isBlocked({required bool allowNegative}) => wouldGoNegative && !allowNegative;

  static StockCheck of({double? vanQty, double reservedElsewhere = 0, required double requested}) =>
      StockCheck(available: vanQty == null ? null : vanQty - reservedElsewhere, requested: requested);
}
