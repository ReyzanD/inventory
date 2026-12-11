import 'package:flutter/material.dart';
import '../l10n/generated/app_localizations.dart';

class SearchAndFilterBar extends StatefulWidget {
  final TextEditingController? controller;
  final ValueChanged<String>? onSearchChanged;
  final List<String>? categories;
  final String? selectedCategory;
  final Function(String?)? onCategoryChanged;
  final String? selectedSort;
  final List<String>? sortOptions;
  final ValueChanged<String?>? onSortChanged;
  final Function(double, double)? onStockRangeChanged;
  final Function(DateTime?, DateTime?)? onDateRangeChanged;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final String? hintText;

  const SearchAndFilterBar({
    super.key,
    this.controller,
    this.onSearchChanged,
    this.categories,
    this.selectedCategory,
    this.onCategoryChanged,
    this.selectedSort,
    this.sortOptions,
    this.onSortChanged,
    this.onStockRangeChanged,
    this.onDateRangeChanged,
    this.prefixIcon,
    this.suffixIcon,
    this.hintText,
  });

  @override
  State<SearchAndFilterBar> createState() => _SearchAndFilterBarState();
}

class _SearchAndFilterBarState extends State<SearchAndFilterBar> {
  final TextEditingController _textEditingController = TextEditingController();
  late final TextEditingController _effectiveController;
  String _searchQuery = '';

  // Stock range values
  double _minStock = 0.0;
  double _maxStock = 10000.0;

  // Date range values
  DateTime? _startDate;
  DateTime? _endDate;

  @override
  void initState() {
    super.initState();
    _effectiveController = widget.controller ?? _textEditingController;

    // Listen for changes in the search text
    _effectiveController.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    if (widget.controller == null) {
      _textEditingController.dispose();
    }
    super.dispose();
  }

  void _onTextChanged() {
    _searchQuery = _effectiveController.text;
    if (widget.onSearchChanged != null) {
      widget.onSearchChanged!(_searchQuery);
    }
  }

  Future<void> _selectDateRange() async {
    final DateTimeRange? result = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDateRange: _startDate != null && _endDate != null
          ? DateTimeRange(start: _startDate!, end: _endDate!)
          : null,
    );

    if (result != null) {
      setState(() {
        _startDate = result.start;
        _endDate = result.end;
      });

      if (widget.onDateRangeChanged != null) {
        widget.onDateRangeChanged!(_startDate, _endDate);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        children: [
          Builder(
            builder: (context) {
              final isDark = Theme.of(context).brightness == Brightness.dark;
              final localizations = AppLocalizations.of(context);
              return TextField(
                controller: _effectiveController,
                style: TextStyle(
                  color: isDark ? Colors.white70 : Colors.black87,
                ),
                decoration: InputDecoration(
                  hintText:
                      widget.hintText ??
                      localizations?.searchHint ??
                      'Search...',
                  hintStyle: TextStyle(
                    color: isDark ? Colors.white54 : Colors.grey[600],
                  ),
                  prefixIcon:
                      widget.prefixIcon ??
                      Icon(
                        Icons.search,
                        color: isDark ? Colors.white70 : Colors.grey[600],
                      ),
                  suffixIcon:
                      widget.suffixIcon ??
                      (_effectiveController.text.isNotEmpty
                          ? IconButton(
                              icon: Icon(
                                Icons.clear,
                                color: isDark
                                    ? Colors.white70
                                    : Colors.grey[600],
                              ),
                              onPressed: () {
                                _effectiveController.clear();
                                widget.onSearchChanged?.call('');
                              },
                            )
                          : null),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                  filled: true,
                  fillColor: isDark
                      ? Color(0xFF1F2F2D) // Dark green-tinted background
                      : Colors.grey[100],
                ),
              );
            },
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: _buildCategoryDropdown()),
              const SizedBox(width: 8),
              Expanded(child: _buildSortDropdown()),
            ],
          ),
          const SizedBox(height: 8),
          // Stock range filter - wrapped in Flexible to handle layout issues in scrollable contexts
          if (widget.onStockRangeChanged != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4.0),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  // Use ConstrainedBox to ensure proper sizing in scrollable contexts
                  return ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: 150, // Limit height to prevent overflow
                      minHeight: 100, // Ensure minimum height for usability
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize
                          .min, // Important: prevent taking infinite space
                      children: [
                        Builder(
                          builder: (context) {
                            final localizations = AppLocalizations.of(context);
                            return Text(
                              '${localizations?.stock ?? 'Stock'}: ${_minStock.toInt()} - ${_maxStock.toInt()}',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisSize:
                              MainAxisSize.min, // Prevent taking infinite space
                          children: [
                            Flexible(
                              // Use Flexible instead of Expanded to be more lenient with constraints
                              child: Slider(
                                value: _minStock,
                                min: 0,
                                max: 5000,
                                onChanged: (value) {
                                  setState(() {
                                    _minStock = value;
                                  });
                                  if (widget.onStockRangeChanged != null) {
                                    widget.onStockRangeChanged!(
                                      _minStock,
                                      _maxStock,
                                    );
                                  }
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              // Use Flexible instead of Expanded
                              child: Slider(
                                value: _maxStock,
                                min: 0,
                                max: 10000,
                                onChanged: (value) {
                                  setState(() {
                                    _maxStock = value;
                                  });
                                  if (widget.onStockRangeChanged != null) {
                                    widget.onStockRangeChanged!(
                                      _minStock,
                                      _maxStock,
                                    );
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.center,
                          child: Builder(
                            builder: (context) {
                              final localizations = AppLocalizations.of(
                                context,
                              );
                              return ElevatedButton(
                                onPressed: _selectDateRange,
                                child: Text(
                                  localizations?.selectDateRange ??
                                      'Select Date Range',
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCategoryDropdown() {
    if (widget.categories == null || widget.categories!.isEmpty) {
      return Container(); // Return empty container if no categories
    }

    return Builder(
      builder: (context) {
        final localizations = AppLocalizations.of(context);
        return DropdownButtonFormField<String>(
          initialValue: widget.selectedCategory,
          decoration: InputDecoration(
            labelText: localizations?.category ?? 'Category',
            border: OutlineInputBorder(),
            labelStyle: TextStyle(
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.white70
                  : null,
            ),
          ),
          dropdownColor: Theme.of(context).brightness == Brightness.dark
              ? Color(0xFF1A2E2B) // Dark green-tinted dropdown background
              : null,
          style: TextStyle(
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.white70
                : Colors.black87,
          ),
          items: [
            DropdownMenuItem(
              value: '',
              child: Builder(
                builder: (context) {
                  final localizations = AppLocalizations.of(context);
                  return Text(localizations?.allCategories ?? 'All Categories');
                },
              ),
            ),
            for (String category in widget.categories!)
              DropdownMenuItem(value: category, child: Text(category)),
          ],
          onChanged: widget.onCategoryChanged,
          icon: Icon(
            Icons.arrow_drop_down,
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.white70
                : Colors.grey[600],
          ),
        );
      },
    );
  }

  Widget _buildSortDropdown() {
    if (widget.sortOptions == null || widget.sortOptions!.isEmpty) {
      return const SizedBox.shrink();
    }

    return Builder(
      builder: (context) {
        return DropdownButtonFormField<String>(
          initialValue: widget.selectedSort,
          decoration: InputDecoration(
            labelText: AppLocalizations.of(context)?.sortBy ?? 'Sort By',
            border: OutlineInputBorder(),
            labelStyle: TextStyle(
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.white70
                  : null,
            ),
          ),
          dropdownColor: Theme.of(context).brightness == Brightness.dark
              ? Color(0xFF1A2E2B) // Dark green-tinted dropdown background
              : null,
          style: TextStyle(
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.white70
                : Colors.black87,
          ),
          items: [
            for (String sortOption in widget.sortOptions!)
              DropdownMenuItem(value: sortOption, child: Text(sortOption)),
          ],
          onChanged: widget.onSortChanged,
          icon: Icon(
            Icons.arrow_drop_down,
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.white70
                : Colors.grey[600],
          ),
        );
      },
    );
  }
}
