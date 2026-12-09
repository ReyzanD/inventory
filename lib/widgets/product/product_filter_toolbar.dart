import 'package:flutter/material.dart';
import '../../themes/app_theme.dart';
import '../inventory/inventory_status_badge.dart';

/// Filter options for recipe completeness on the Products screen.
enum ProductRecipeFilter {
  all,
  complete,
  missing,
}

/// Sort option entry pairing sort key with Indonesian display label.
class ProductSortOption {
  final String key;
  final String label;

  const ProductSortOption(this.key, this.label);
}

const List<ProductSortOption> kProductSortOptions = [
  ProductSortOption('Name A-Z', 'Nama A-Z'),
  ProductSortOption('Name Z-A', 'Nama Z-A'),
  ProductSortOption('Price High-Low', 'Harga Tertinggi'),
  ProductSortOption('Price Low-High', 'Harga Terendah'),
  ProductSortOption('Margin High-Low', 'Margin Tertinggi'),
  ProductSortOption('Target Units Low-High', 'Unit Target Terendah'),
  ProductSortOption('Target Units High-Low', 'Unit Target Tertinggi'),
  ProductSortOption('Date Added (Newest)', 'Terbaru Ditambahkan'),
];

/// Compact single-row search, category, recipe-status, date-range, and sort
/// toolbar for the Products screen.
class ProductFilterToolbar extends StatefulWidget {
  final String searchQuery;
  final ValueChanged<String> onSearchChanged;
  final List<String> categories;
  final String selectedCategory;
  final ValueChanged<String> onCategoryChanged;
  final ProductRecipeFilter recipeFilter;
  final ValueChanged<ProductRecipeFilter> onRecipeFilterChanged;
  final DateTime? startDate;
  final DateTime? endDate;
  final void Function(DateTime? start, DateTime? end) onDateRangeChanged;
  final String selectedSort;
  final ValueChanged<String> onSortChanged;

  const ProductFilterToolbar({
    super.key,
    required this.searchQuery,
    required this.onSearchChanged,
    required this.categories,
    required this.selectedCategory,
    required this.onCategoryChanged,
    required this.recipeFilter,
    required this.onRecipeFilterChanged,
    required this.startDate,
    required this.endDate,
    required this.onDateRangeChanged,
    required this.selectedSort,
    required this.onSortChanged,
  });

  @override
  State<ProductFilterToolbar> createState() => _ProductFilterToolbarState();
}

class _ProductFilterToolbarState extends State<ProductFilterToolbar> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.searchQuery);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool get _hasDateFilter =>
      widget.startDate != null && widget.endDate != null;

  String _sortLabelForKey(String key) {
    for (final option in kProductSortOptions) {
      if (option.key == key) return option.label;
    }
    return 'Nama A-Z';
  }

  String _recipeFilterLabel(ProductRecipeFilter filter) {
    switch (filter) {
      case ProductRecipeFilter.all:
        return 'Status: Semua';
      case ProductRecipeFilter.complete:
        return 'Status: Resep Lengkap';
      case ProductRecipeFilter.missing:
        return 'Status: Belum Ada Resep';
    }
  }

  Future<void> _pickDateRange() async {
    final result = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDateRange: _hasDateFilter
          ? DateTimeRange(start: widget.startDate!, end: widget.endDate!)
          : null,
      helpText: 'Pilih Rentang Tanggal',
      cancelText: 'Batal',
      confirmText: 'Terapkan',
      saveText: 'Simpan',
      fieldStartLabelText: 'Tanggal Mulai',
      fieldEndLabelText: 'Tanggal Akhir',
    );
    if (result != null) {
      widget.onDateRangeChanged(result.start, result.end);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.14)
        : Colors.grey.shade300;
    final surfaceColor = isDark ? const Color(0xFF1A2E2B) : Colors.white;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isSingleRow = constraints.maxWidth >= 860;
          if (isSingleRow) {
            return SizedBox(
              height: 46,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minWidth: 260),
                      child: _buildSearchField(
                        isDark,
                        surfaceColor,
                        borderColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _buildCategoryDropdown(isDark, surfaceColor, borderColor),
                  const SizedBox(width: 8),
                  _buildRecipeStatusDropdown(
                    isDark,
                    surfaceColor,
                    borderColor,
                  ),
                  const SizedBox(width: 8),
                  _buildDateRangeButton(isDark, surfaceColor, borderColor),
                  const SizedBox(width: 8),
                  _buildSortDropdown(isDark, surfaceColor, borderColor),
                ],
              ),
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 44,
                child: _buildSearchField(isDark, surfaceColor, borderColor),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 44,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildCategoryDropdown(
                        isDark,
                        surfaceColor,
                        borderColor,
                      ),
                      const SizedBox(width: 8),
                      _buildRecipeStatusDropdown(
                        isDark,
                        surfaceColor,
                        borderColor,
                      ),
                      const SizedBox(width: 8),
                      _buildDateRangeButton(
                        isDark,
                        surfaceColor,
                        borderColor,
                      ),
                      const SizedBox(width: 8),
                      _buildSortDropdown(isDark, surfaceColor, borderColor),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSearchField(
    bool isDark,
    Color surfaceColor,
    Color borderColor,
  ) {
    return SizedBox(
      height: 44,
      child: TextField(
        key: const Key('product-search-input'),
        controller: _searchController,
        onChanged: widget.onSearchChanged,
        style: TextStyle(
          fontSize: 13.5,
          color: isDark ? Colors.white : Colors.black87,
        ),
        decoration: InputDecoration(
          hintText: 'Cari menu atau produk...',
          hintStyle: TextStyle(
            fontSize: 13.5,
            color: isDark ? Colors.white54 : Colors.grey[600],
          ),
          prefixIcon: Icon(
            Icons.search,
            size: 18,
            color: isDark ? Colors.white60 : Colors.grey[600],
          ),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: Icon(
                    Icons.clear,
                    size: 16,
                    color: isDark ? Colors.white60 : Colors.grey[600],
                  ),
                  tooltip: 'Hapus pencarian',
                  onPressed: () {
                    _searchController.clear();
                    widget.onSearchChanged('');
                    setState(() {});
                  },
                )
              : null,
          isDense: true,
          filled: true,
          fillColor: surfaceColor,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 10,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: borderColor),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: borderColor),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(
              color: InventoryTheme.primaryGreen,
              width: 1.5,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChipShell({
    required bool isDark,
    required Color surfaceColor,
    required Color borderColor,
    required bool isActive,
    required Widget child,
  }) {
    final activeBorder = InventoryTheme.primaryGreen;
    final activeBg = isDark
        ? const Color(0x2E10B981)
        : const Color(0xFFECFDF5);
    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: isActive ? activeBg : surfaceColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isActive ? activeBorder : borderColor,
          width: 1,
        ),
      ),
      child: child,
    );
  }

  Widget _buildCategoryDropdown(
    bool isDark,
    Color surfaceColor,
    Color borderColor,
  ) {
    final isActive = widget.selectedCategory.isNotEmpty;
    final label = isActive
        ? inventoryCategoryLabel(widget.selectedCategory)
        : 'Kategori';
    final textColor = isDark ? Colors.white : Colors.black87;

    return _buildFilterChipShell(
      isDark: isDark,
      surfaceColor: surfaceColor,
      borderColor: borderColor,
      isActive: isActive,
      child: PopupMenuButton<String>(
        key: const Key('product-category-filter'),
        tooltip: 'Filter Kategori',
        color: isDark ? const Color(0xFF1A2E2B) : Colors.white,
        onSelected: widget.onCategoryChanged,
        itemBuilder: (context) => [
          PopupMenuItem<String>(
            value: '',
            child: Text(
              'Semua Kategori',
              style: TextStyle(
                fontWeight: widget.selectedCategory.isEmpty
                    ? FontWeight.w600
                    : FontWeight.normal,
                color: textColor,
              ),
            ),
          ),
          for (final category in widget.categories)
            PopupMenuItem<String>(
              value: category,
              child: Text(
                inventoryCategoryLabel(category),
                style: TextStyle(
                  fontWeight: widget.selectedCategory == category
                      ? FontWeight.w600
                      : FontWeight.normal,
                  color: textColor,
                ),
              ),
            ),
        ],
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: textColor,
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.arrow_drop_down,
                size: 18,
                color: isDark ? Colors.white70 : Colors.grey[700],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecipeStatusDropdown(
    bool isDark,
    Color surfaceColor,
    Color borderColor,
  ) {
    final isActive = widget.recipeFilter != ProductRecipeFilter.all;
    final textColor = isDark ? Colors.white : Colors.black87;

    return _buildFilterChipShell(
      isDark: isDark,
      surfaceColor: surfaceColor,
      borderColor: borderColor,
      isActive: isActive,
      child: PopupMenuButton<ProductRecipeFilter>(
        key: const Key('product-recipe-filter'),
        tooltip: 'Filter Status Resep',
        color: isDark ? const Color(0xFF1A2E2B) : Colors.white,
        onSelected: widget.onRecipeFilterChanged,
        itemBuilder: (context) => [
          PopupMenuItem<ProductRecipeFilter>(
            value: ProductRecipeFilter.all,
            child: Text(
              'Semua',
              style: TextStyle(
                fontWeight: widget.recipeFilter == ProductRecipeFilter.all
                    ? FontWeight.w600
                    : FontWeight.normal,
                color: textColor,
              ),
            ),
          ),
          PopupMenuItem<ProductRecipeFilter>(
            value: ProductRecipeFilter.complete,
            child: Text(
              'Resep Lengkap',
              style: TextStyle(
                fontWeight: widget.recipeFilter == ProductRecipeFilter.complete
                    ? FontWeight.w600
                    : FontWeight.normal,
                color: textColor,
              ),
            ),
          ),
          PopupMenuItem<ProductRecipeFilter>(
            value: ProductRecipeFilter.missing,
            child: Text(
              'Belum Ada Resep',
              style: TextStyle(
                fontWeight: widget.recipeFilter == ProductRecipeFilter.missing
                    ? FontWeight.w600
                    : FontWeight.normal,
                color: textColor,
              ),
            ),
          ),
        ],
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _recipeFilterLabel(widget.recipeFilter),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: textColor,
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.arrow_drop_down,
                size: 18,
                color: isDark ? Colors.white70 : Colors.grey[700],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDateRangeButton(
    bool isDark,
    Color surfaceColor,
    Color borderColor,
  ) {
    final textColor = isDark ? Colors.white : Colors.black87;
    final label = _hasDateFilter
        ? '${formatInventoryDate(widget.startDate!)} - ${formatInventoryDate(widget.endDate!)}'
        : 'Rentang Tanggal';

    return _buildFilterChipShell(
      isDark: isDark,
      surfaceColor: surfaceColor,
      borderColor: borderColor,
      isActive: _hasDateFilter,
      child: InkWell(
        key: const Key('product-date-range-button'),
        borderRadius: BorderRadius.circular(10),
        onTap: _pickDateRange,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: textColor,
                ),
              ),
              const SizedBox(width: 6),
              Icon(
                Icons.calendar_today_outlined,
                size: 15,
                color: isDark ? Colors.white70 : Colors.grey[700],
              ),
              if (_hasDateFilter) ...[
                const SizedBox(width: 4),
                GestureDetector(
                  onTap: () => widget.onDateRangeChanged(null, null),
                  child: Icon(
                    Icons.close,
                    size: 15,
                    color: isDark ? Colors.white70 : Colors.grey[700],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSortDropdown(
    bool isDark,
    Color surfaceColor,
    Color borderColor,
  ) {
    final textColor = isDark ? Colors.white : Colors.black87;
    final currentLabel = _sortLabelForKey(widget.selectedSort);

    return _buildFilterChipShell(
      isDark: isDark,
      surfaceColor: surfaceColor,
      borderColor: borderColor,
      isActive: false,
      child: PopupMenuButton<String>(
        key: const Key('product-sort-filter'),
        tooltip: 'Urutkan',
        color: isDark ? const Color(0xFF1A2E2B) : Colors.white,
        onSelected: widget.onSortChanged,
        itemBuilder: (context) => [
          for (final option in kProductSortOptions)
            PopupMenuItem<String>(
              value: option.key,
              child: Text(
                option.label,
                style: TextStyle(
                  fontWeight: widget.selectedSort == option.key
                      ? FontWeight.w600
                      : FontWeight.normal,
                  color: textColor,
                ),
              ),
            ),
        ],
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Urutkan: $currentLabel',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: textColor,
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.arrow_drop_down,
                size: 18,
                color: isDark ? Colors.white70 : Colors.grey[700],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
