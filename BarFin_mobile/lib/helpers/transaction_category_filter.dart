List<Map<String, dynamic>> filterCategoriesByType(
  Iterable<Map<String, dynamic>> categories,
  String type,
) {
  return categories
      .where((category) => category['type'] == type)
      .toList(growable: false);
}
