/// Helper untuk pagination dan lazy loading
class PaginationHelper {
  /// Default page size
  static const int defaultPageSize = 50;

  /// Calculate total pages
  static int calculateTotalPages(int totalItems, int pageSize) {
    if (totalItems == 0) return 0;
    return (totalItems / pageSize).ceil();
  }

  /// Check if there are more items to load
  static bool hasMore(int currentCount, int totalItems) {
    return currentCount < totalItems;
  }

  /// Get items for current page
  static List<T> getPageItems<T>(
    List<T> allItems,
    int page,
    int pageSize,
  ) {
    final startIndex = page * pageSize;
    final endIndex = (startIndex + pageSize).clamp(0, allItems.length);
    
    if (startIndex >= allItems.length) {
      return [];
    }
    
    return allItems.sublist(startIndex, endIndex);
  }

  /// Calculate next page number
  static int? getNextPage(int currentPage, int totalPages) {
    if (currentPage + 1 < totalPages) {
      return currentPage + 1;
    }
    return null;
  }

  /// Calculate previous page number
  static int? getPreviousPage(int currentPage) {
    if (currentPage > 0) {
      return currentPage - 1;
    }
    return null;
  }
}

