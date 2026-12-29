/// Short, consistent unit label used in tables, badges, and summaries.
///
/// Common spellings collapse to one symbol: `liter`/`l` → `L`,
/// `kilogram` → `kg`, and `pieces` → `pcs`.
String formatUnitLabel(String raw) {
  final unit = raw.trim();
  return switch (unit.toLowerCase()) {
    'liter' || 'litre' || 'l' => 'L',
    'kilogram' || 'kg' => 'kg',
    'gram' || 'g' => 'g',
    'miligram' || 'milligram' || 'mg' => 'mg',
    'mililiter' || 'milliliter' || 'millilitre' || 'ml' => 'ml',
    'pcs' || 'piece' || 'pieces' => 'pcs',
    _ => unit,
  };
}
