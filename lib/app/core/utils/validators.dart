/// Parses the quantity field. Rejects empty, fractional, negative and zero.
({int? qty, String? error}) parseQty(String text) {
  final t = text.trim();
  if (t.isEmpty) return (qty: null, error: 'Enter a quantity');
  final whole = int.tryParse(t);
  if (whole == null) {
    return (
      qty: null,
      error: double.tryParse(t) != null
          ? 'Quantity must be a whole number'
          : 'Enter a valid number'
    );
  }
  if (whole <= 0) return (qty: null, error: 'Quantity must be at least 1');
  return (qty: whole, error: null);
}
