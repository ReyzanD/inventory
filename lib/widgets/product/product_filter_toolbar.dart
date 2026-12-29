import 'package:flutter/material.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../themes/app_colors.dart';
import '../../themes/app_theme.dart';
import '../inventory/inventory_status_badge.dart';

/// Filter options for recipe completeness on the Products screen.
enum ProductRecipeFilter { all, complete, missing }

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

  bool get _hasDateFilter => widget.startDate != null && widget.endDate != null;

  String _sortLabelForKey(String key, AppLocalizations? l10n) {
    return switch (key) {
      'Name Z-A' => l10n?.sortNameDesc ?? 'Nama Z-A',
      'Price High-Low' => l10n?.sortPriceHighLow ?? 'Harga Tertinggi',
      'Price Low-High' => l10n?.sortPriceLowHigh ?? 'Harga Terendah',
      'Margin High-Low' => l10n?.sortMarginHighLow ?? 'Margin Tertinggi',
      'Target Units Low-High' =>
        l10n?.sortTargetUnitsLowHigh ?? 'Unit Target Terendah',
      'Target Units High-Low' =>
        l10n?.sortTargetUnitsHighLow ?? 'Unit Target Tertinggi',
      'Date Added (Newest)' => l10n?.sortDateNewest ?? 'Terbaru Ditambahkan',
      _ => l10n?.sortNameAsc ?? 'Nama A-Z',
    };
  }

  String _recipeFilterLabel(
    ProductRecipeFilter filter,
    AppLocalizations? l10n,
  ) {
    switch (filter) {
      case ProductRecipeFilter.all:
        return l10n?.recipeStatusAll ?? 'Status: Semua';
      case ProductRecipeFilter.complete:
        return l10n?.recipeStatusComplete ?? 'Status: Resep Lengkap';
      case ProductRecipeFilter.missing:
        return l10n?.recipeStatusMissing ?? 'Status: Belum Ada Resep';
    }
  }

  Future<void> _pickDateRange() async {
    final l10n = AppLocalizations.of(context);
    final result = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDateRange: _hasDateFilter
          ? DateTimeRange(start: widget.startDate!, end: widget.endDate!)
          : null,
      helpText: l10n?.pickDateRange ?? 'Pilih Rentang Tanggal',
      cancelText: l10n?.cancel ?? 'Batal',
      confirmText: l10n?.applyFilter ?? 'Terapkan',
      saveText: l10n?.save ?? 'Simpan',
      fieldStartLabelText: l10n?.startDate ?? 'Tanggal Mulai',
      fieldEndLabelText: l10n?.endDate ?? 'Tanggal Akhir',
    );
    if (result != null) {
      widget.onDateRangeChanged(result.start, result.end);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = context.appColors.border;
    final surfaceColor = context.appColors.surface;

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
                      child: _buildSearchField(surfaceColor),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _buildCategoryDropdown(isDark, surfaceColor, borderColor),
                  const SizedBox(width: 8),
                  _buildRecipeStatusDropdown(isDark, surfaceColor, borderColor),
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
              SizedBox(height: 44, child: _buildSearchField(surfaceColor)),
              const SizedBox(height: 8),
              SizedBox(
                height: 44,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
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
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSearchField(Color surfaceColor) {
    final l10n = AppLocalizations.of(context);
    return SizedBox(
      height: 44,
      child: TextField(
        key: const Key('product-search-input'),
        controller: _searchController,
        onChanged: widget.onSearchChanged,
        style: TextStyle(fontSize: 13.5, color: context.appColors.onSurface),
        decoration: InputDecoration(
          hintText: l10n?.productSearchHint ?? 'Cari menu atau produk...',
          hintStyle: TextStyle(fontSize: 13.5, color: context.appColors.muted),
          prefixIcon: Icon(
            Icons.search,
            size: 18,
            color: context.appColors.muted,
          ),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: Icon(
                    Icons.clear,
                    size: 16,
                    color: context.appColors.muted,
                  ),
                  tooltip: l10n?.clearSearch ?? 'Hapus pencarian',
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
            borderSide: BorderSide(color: context.appColors.inputBorder),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: context.appColors.inputBorder),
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
    final activeBg = context.appColors.accentSurface;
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
    final l10n = AppLocalizations.of(context);
    final isActive = widget.selectedCategory.isNotEmpty;
    final label = isActive
        ? inventoryCategoryLabel(widget.selectedCategory, l10n)
        : (l10n?.categoryLabel ?? 'Kategori');
    final textColor = context.appColors.onSurface;

    return _buildFilterChipShell(
      isDark: isDark,
      surfaceColor: surfaceColor,
      borderColor: borderColor,
      isActive: isActive,
      child: PopupMenuButton<String>(
        key: const Key('product-category-filter'),
        tooltip: l10n?.categoryFilterTooltip ?? 'Filter Kategori',
        color: context.appColors.surface,
        onSelected: widget.onCategoryChanged,
        itemBuilder: (context) => [
          PopupMenuItem<String>(
            value: '',
            child: Text(
              l10n?.allCategoriesLabel ?? 'Semua Kategori',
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
                inventoryCategoryLabel(category, l10n),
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
                color: context.appColors.muted,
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
    final l10n = AppLocalizations.of(context);
    final isActive = widget.recipeFilter != ProductRecipeFilter.all;
    final textColor = context.appColors.onSurface;

    return _buildFilterChipShell(
      isDark: isDark,
      surfaceColor: surfaceColor,
      borderColor: borderColor,
      isActive: isActive,
      child: PopupMenuButton<ProductRecipeFilter>(
        key: const Key('product-recipe-filter'),
        tooltip: l10n?.recipeFilterTooltip ?? 'Filter Status Resep',
        color: context.appColors.surface,
        onSelected: widget.onRecipeFilterChanged,
        itemBuilder: (context) => [
          PopupMenuItem<ProductRecipeFilter>(
            value: ProductRecipeFilter.all,
            child: Text(
              l10n?.recipeFilterAll ?? 'Semua',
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
              l10n?.recipeFilterComplete ?? 'Resep Lengkap',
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
              l10n?.recipeFilterMissing ?? 'Belum Ada Resep',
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
                _recipeFilterLabel(widget.recipeFilter, l10n),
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
                color: context.appColors.muted,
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
    final l10n = AppLocalizations.of(context);
    final textColor = context.appColors.onSurface;
    final label = _hasDateFilter
        ? '${formatInventoryDate(widget.startDate!)} - ${formatInventoryDate(widget.endDate!)}'
        : (l10n?.dateRange ?? 'Rentang Tanggal');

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
                color: context.appColors.muted,
              ),
              if (_hasDateFilter) ...[
                const SizedBox(width: 4),
                GestureDetector(
                  onTap: () => widget.onDateRangeChanged(null, null),
                  child: Icon(
                    Icons.close,
                    size: 15,
                    color: context.appColors.muted,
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
    final l10n = AppLocalizations.of(context);
    final textColor = context.appColors.onSurface;
    final currentLabel = _sortLabelForKey(widget.selectedSort, l10n);

    return _buildFilterChipShell(
      isDark: isDark,
      surfaceColor: surfaceColor,
      borderColor: borderColor,
      isActive: false,
      child: PopupMenuButton<String>(
        key: const Key('product-sort-filter'),
        tooltip: l10n?.sortTooltip ?? 'Urutkan',
        color: context.appColors.surface,
        onSelected: widget.onSortChanged,
        itemBuilder: (context) => [
          for (final option in kProductSortOptions)
            PopupMenuItem<String>(
              value: option.key,
              child: Text(
                _sortLabelForKey(option.key, l10n),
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
                l10n?.sortByLabel(currentLabel) ?? 'Urutkan: $currentLabel',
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
                color: context.appColors.muted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
