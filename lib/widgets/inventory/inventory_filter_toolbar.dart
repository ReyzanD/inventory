import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../themes/app_theme.dart';
import 'inventory_status_badge.dart';

/// Sort option entry pairing internal [SortHelper] key with Indonesian label.
class InventorySortOption {
  final String key;
  final String label;

  const InventorySortOption(this.key, this.label);
}

const List<InventorySortOption> kInventorySortOptions = [
  InventorySortOption('Name A-Z', 'Nama A-Z'),
  InventorySortOption('Name Z-A', 'Nama Z-A'),
  InventorySortOption('Quantity High-Low', 'Stok Tertinggi'),
  InventorySortOption('Quantity Low-High', 'Stok Terendah'),
  InventorySortOption('Date Added (Newest)', 'Terbaru Ditambahkan'),
  InventorySortOption('Price High-Low', 'Harga Tertinggi'),
];

/// Compact single-row search, filter, sort, and view-toggle toolbar for desktop,
/// with an overflow-safe responsive fallback on narrower screens.
class InventoryFilterToolbar extends StatefulWidget {
  final String searchQuery;
  final ValueChanged<String> onSearchChanged;
  final List<String> categories;
  final String selectedCategory;
  final ValueChanged<String> onCategoryChanged;
  final double? minStock;
  final double? maxStock;
  final void Function(double? min, double? max) onStockRangeChanged;
  final DateTime? startDate;
  final DateTime? endDate;
  final void Function(DateTime? start, DateTime? end) onDateRangeChanged;
  final String selectedSort;
  final ValueChanged<String> onSortChanged;
  final bool isTableView;
  final ValueChanged<bool> onViewModeChanged;

  static const double stockSliderMax = 10000.0;

  const InventoryFilterToolbar({
    super.key,
    required this.searchQuery,
    required this.onSearchChanged,
    required this.categories,
    required this.selectedCategory,
    required this.onCategoryChanged,
    required this.minStock,
    required this.maxStock,
    required this.onStockRangeChanged,
    required this.startDate,
    required this.endDate,
    required this.onDateRangeChanged,
    required this.selectedSort,
    required this.onSortChanged,
    required this.isTableView,
    required this.onViewModeChanged,
  });

  @override
  State<InventoryFilterToolbar> createState() => _InventoryFilterToolbarState();
}

class _InventoryFilterToolbarState extends State<InventoryFilterToolbar> {
  late final TextEditingController _searchController;
  late final TextEditingController _minStockController;
  late final TextEditingController _maxStockController;
  final MenuController _stockMenuController = MenuController();

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.searchQuery);
    _minStockController = TextEditingController(
      text: (widget.minStock ?? 0).toInt().toString(),
    );
    _maxStockController = TextEditingController(
      text: (widget.maxStock ?? InventoryFilterToolbar.stockSliderMax)
          .toInt()
          .toString(),
    );
  }

  @override
  void didUpdateWidget(covariant InventoryFilterToolbar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.minStock != oldWidget.minStock) {
      final target = (widget.minStock ?? 0).toInt().toString();
      if (_minStockController.text != target) {
        _minStockController.text = target;
      }
    }
    if (widget.maxStock != oldWidget.maxStock) {
      final target = (widget.maxStock ?? InventoryFilterToolbar.stockSliderMax)
          .toInt()
          .toString();
      if (_maxStockController.text != target) {
        _maxStockController.text = target;
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _minStockController.dispose();
    _maxStockController.dispose();
    super.dispose();
  }

  double get _effectiveMinStock => widget.minStock ?? 0.0;
  double get _effectiveMaxStock =>
      widget.maxStock ?? InventoryFilterToolbar.stockSliderMax;

  bool get _hasStockFilter =>
      widget.minStock != null &&
      widget.maxStock != null &&
      (_effectiveMinStock > 0 ||
          _effectiveMaxStock < InventoryFilterToolbar.stockSliderMax);

  bool get _hasDateFilter => widget.startDate != null && widget.endDate != null;

  String _sortLabelForKey(String key) {
    for (final option in kInventorySortOptions) {
      if (option.key == key) return option.label;
    }
    return 'Nama A-Z';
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

  void _onMinFieldChanged(String value) {
    final parsed = double.tryParse(value);
    if (parsed == null) return;
    final clamped = parsed.clamp(0.0, _effectiveMaxStock);
    widget.onStockRangeChanged(clamped, _effectiveMaxStock);
  }

  void _onMaxFieldChanged(String value) {
    final parsed = double.tryParse(value);
    if (parsed == null) return;
    final clamped = parsed.clamp(
      _effectiveMinStock,
      InventoryFilterToolbar.stockSliderMax,
    );
    widget.onStockRangeChanged(_effectiveMinStock, clamped);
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
                  _buildStockPopover(isDark, surfaceColor, borderColor),
                  const SizedBox(width: 8),
                  _buildDateRangeButton(isDark, surfaceColor, borderColor),
                  const SizedBox(width: 8),
                  _buildSortDropdown(isDark, surfaceColor, borderColor),
                  const SizedBox(width: 8),
                  _buildViewToggle(isDark, surfaceColor, borderColor),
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
                child: Row(
                  children: [
                    Expanded(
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
                            _buildStockPopover(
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
                            _buildSortDropdown(
                              isDark,
                              surfaceColor,
                              borderColor,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _buildViewToggle(isDark, surfaceColor, borderColor),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSearchField(bool isDark, Color surfaceColor, Color borderColor) {
    return SizedBox(
      height: 44,
      child: TextField(
        key: const Key('inventory-search-input'),
        controller: _searchController,
        onChanged: widget.onSearchChanged,
        style: TextStyle(
          fontSize: 13.5,
          color: isDark ? Colors.white : Colors.black87,
        ),
        decoration: InputDecoration(
          hintText: 'Cari bahan baku...',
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
    final activeBg = isDark ? const Color(0x2E10B981) : const Color(0xFFECFDF5);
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
        key: const Key('inventory-category-filter'),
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

  Widget _buildStockPopover(
    bool isDark,
    Color surfaceColor,
    Color borderColor,
  ) {
    final textColor = isDark ? Colors.white : Colors.black87;
    final label = _hasStockFilter
        ? 'Stok: ${_effectiveMinStock.toInt()}–${_effectiveMaxStock.toInt()}'
        : 'Stok: Semua';

    return MenuAnchor(
      controller: _stockMenuController,
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(
          isDark ? const Color(0xFF1A2E2B) : Colors.white,
        ),
        padding: const WidgetStatePropertyAll(EdgeInsets.zero),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: borderColor),
          ),
        ),
      ),
      menuChildren: [
        StatefulBuilder(
          builder: (context, setPopoverState) {
            return Container(
              width: 360,
              padding: const EdgeInsets.all(14),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Rentang Stok (0 - 10.000)',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: textColor,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          _minStockController.text = '0';
                          _maxStockController.text = '10000';
                          widget.onStockRangeChanged(null, null);
                          setPopoverState(() {});
                        },
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          minimumSize: const Size(0, 28),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text(
                          'Reset',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      _buildStockNumberField(
                        key: const Key('inventory-stock-min-input'),
                        controller: _minStockController,
                        label: 'Min',
                        isDark: isDark,
                        borderColor: borderColor,
                        onChanged: (val) {
                          _onMinFieldChanged(val);
                          setPopoverState(() {});
                        },
                      ),
                      Expanded(
                        child: RangeSlider(
                          key: const Key('inventory-stock-range-slider'),
                          values: RangeValues(
                            _effectiveMinStock.clamp(
                              0.0,
                              InventoryFilterToolbar.stockSliderMax,
                            ),
                            _effectiveMaxStock.clamp(
                              _effectiveMinStock,
                              InventoryFilterToolbar.stockSliderMax,
                            ),
                          ),
                          min: 0,
                          max: InventoryFilterToolbar.stockSliderMax,
                          divisions: 1000,
                          activeColor: InventoryTheme.primaryGreen,
                          onChanged: (values) {
                            _minStockController.text = values.start
                                .round()
                                .toString();
                            _maxStockController.text = values.end
                                .round()
                                .toString();
                            widget.onStockRangeChanged(
                              values.start.roundToDouble(),
                              values.end.roundToDouble(),
                            );
                            setPopoverState(() {});
                          },
                        ),
                      ),
                      _buildStockNumberField(
                        key: const Key('inventory-stock-max-input'),
                        controller: _maxStockController,
                        label: 'Max',
                        isDark: isDark,
                        borderColor: borderColor,
                        onChanged: (val) {
                          _onMaxFieldChanged(val);
                          setPopoverState(() {});
                        },
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ],
      child: _buildFilterChipShell(
        isDark: isDark,
        surfaceColor: surfaceColor,
        borderColor: borderColor,
        isActive: _hasStockFilter,
        child: InkWell(
          key: const Key('inventory-stock-filter-button'),
          borderRadius: BorderRadius.circular(10),
          onTap: () {
            if (_stockMenuController.isOpen) {
              _stockMenuController.close();
            } else {
              _stockMenuController.open();
            }
          },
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
      ),
    );
  }

  Widget _buildStockNumberField({
    required Key key,
    required TextEditingController controller,
    required String label,
    required bool isDark,
    required Color borderColor,
    required ValueChanged<String> onChanged,
  }) {
    return SizedBox(
      width: 66,
      child: TextField(
        key: key,
        controller: controller,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        onChanged: onChanged,
        style: TextStyle(
          fontSize: 12.5,
          color: isDark ? Colors.white : Colors.black87,
        ),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(
            fontSize: 11,
            color: isDark ? Colors.white60 : Colors.grey[600],
          ),
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 8,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: borderColor),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: borderColor),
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
        key: const Key('inventory-date-range-button'),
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
        key: const Key('inventory-sort-filter'),
        tooltip: 'Urutkan',
        color: isDark ? const Color(0xFF1A2E2B) : Colors.white,
        onSelected: widget.onSortChanged,
        itemBuilder: (context) => [
          for (final option in kInventorySortOptions)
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

  Widget _buildViewToggle(bool isDark, Color surfaceColor, Color borderColor) {
    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildToggleSegment(
            key: const Key('inventory-view-table-btn'),
            icon: Icons.table_rows_outlined,
            tooltip: 'Tampilan Tabel',
            selected: widget.isTableView,
            isDark: isDark,
            borderRadius: const BorderRadius.horizontal(
              left: Radius.circular(9),
            ),
            onTap: () => widget.onViewModeChanged(true),
          ),
          Container(width: 1, height: 24, color: borderColor),
          _buildToggleSegment(
            key: const Key('inventory-view-grid-btn'),
            icon: Icons.grid_view_rounded,
            tooltip: 'Tampilan Grid',
            selected: !widget.isTableView,
            isDark: isDark,
            borderRadius: const BorderRadius.horizontal(
              right: Radius.circular(9),
            ),
            onTap: () => widget.onViewModeChanged(false),
          ),
        ],
      ),
    );
  }

  Widget _buildToggleSegment({
    required Key key,
    required IconData icon,
    required String tooltip,
    required bool selected,
    required bool isDark,
    required BorderRadius borderRadius,
    required VoidCallback onTap,
  }) {
    final activeBg = isDark ? const Color(0x2E10B981) : const Color(0xFFECFDF5);
    final activeColor = isDark
        ? const Color(0xFF6EE7B7)
        : InventoryTheme.primaryGreenDark;
    final inactiveColor = isDark ? Colors.white60 : Colors.grey[600]!;

    return Tooltip(
      message: tooltip,
      child: InkWell(
        key: key,
        borderRadius: borderRadius,
        onTap: onTap,
        child: Container(
          width: 40,
          height: 42,
          decoration: BoxDecoration(
            color: selected ? activeBg : Colors.transparent,
            borderRadius: borderRadius,
          ),
          child: Icon(
            icon,
            size: 18,
            color: selected ? activeColor : inactiveColor,
          ),
        ),
      ),
    );
  }
}
