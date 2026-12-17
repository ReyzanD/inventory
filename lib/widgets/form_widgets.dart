import 'package:flutter/material.dart';
import '../l10n/generated/app_localizations.dart';
import '../utils/form_preview_utils.dart';
import '../utils/rupiah_input_formatter.dart';

class CurrencyTextFormField extends StatelessWidget {
  final TextEditingController? controller;
  final String label;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final bool withDecimals;

  const CurrencyTextFormField({
    super.key,
    this.controller,
    required this.label,
    this.validator,
    this.onChanged,
    this.withDecimals = false,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(),
        prefixText: 'Rp ',
      ),
      keyboardType: TextInputType.number,
      inputFormatters: [RupiahInputFormatter(allowDecimal: withDecimals)],
      validator: validator,
      onChanged: onChanged,
    );
  }
}

class UnitDropdownFormField extends StatelessWidget {
  final String? value;
  final ValueChanged<String?>? onChanged;
  final List<String> units;
  final String label;

  const UnitDropdownFormField({
    super.key,
    this.value,
    this.onChanged,
    this.units = const ['kg', 'g', 'mg', 'L', 'ml', 'pieces'],
    this.label = 'Satuan',
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return DropdownButtonFormField<String>(
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        labelStyle: TextStyle(color: isDark ? Colors.white70 : null),
      ),
      dropdownColor: isDark
          ? const Color(0xFF1A2E2B) // Dark green-tinted dropdown background
          : null,
      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
        color: isDark ? Colors.white70 : Colors.black87,
      ),
      items: units
          .map(
            (unit) => DropdownMenuItem(
              value: unit,
              child: Text(localizedUnitName(unit)),
            ),
          )
          .toList(),
      onChanged: onChanged,
      icon: Icon(
        Icons.arrow_drop_down,
        color: isDark ? Colors.white70 : Colors.grey[600],
      ),
    );
  }
}

class CategoryDropdownFormField extends StatelessWidget {
  final String? value;
  final ValueChanged<String?>? onChanged;
  final List<String> categories;
  final String type; // 'inventory' or 'product' or 'both'
  final Future<void> Function(String)? onAddCategory;

  const CategoryDropdownFormField({
    super.key,
    this.value,
    this.onChanged,
    required this.categories,
    this.type = 'both',
    this.onAddCategory,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final localizations = AppLocalizations.of(context);
    return DropdownButtonFormField<String>(
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: localizations?.category ?? 'Kategori',
        border: OutlineInputBorder(),
        labelStyle: TextStyle(color: isDark ? Colors.white70 : null),
      ),
      dropdownColor: isDark
          ? Color(0xFF1A2E2B) // Dark green-tinted dropdown background
          : null,
      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
        color: isDark ? Colors.white70 : Colors.black87,
      ),
      items: [
        ...categories.map(
          (category) => DropdownMenuItem(
            value: category,
            child: Text(localizedCategoryName(category)),
          ),
        ),
        DropdownMenuItem(
          value: '__ADD_NEW__',
          child: Row(
            children: [
              Icon(
                Icons.add,
                size: 18,
                color: isDark ? Colors.white70 : Colors.black87,
              ),
              SizedBox(width: 8),
              Text(localizations?.addNewCategoryMenu ?? 'Add New Category...'),
            ],
          ),
        ),
      ],
      onChanged: (value) async {
        if (value == '__ADD_NEW__') {
          final newCategory = await _showAddCategoryDialog(context);
          if (newCategory != null && newCategory.isNotEmpty) {
            if (onAddCategory != null) {
              await onAddCategory!(newCategory);
            }
            if (onChanged != null) {
              onChanged!(newCategory);
            }
          }
        } else {
          onChanged?.call(value);
        }
      },
      icon: Icon(
        Icons.arrow_drop_down,
        color: isDark ? Colors.white70 : Colors.grey[600],
      ),
    );
  }

  Future<String?> _showAddCategoryDialog(BuildContext context) async {
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (context) {
        final localizations = AppLocalizations.of(context);
        return AlertDialog(
          title: Text(localizations?.addNewCategory ?? 'Add New Category'),
          content: TextField(
            controller: controller,
            decoration: InputDecoration(
              labelText: localizations?.categoryName ?? 'Category Name',
              hintText:
                  localizations?.enterCategoryName ?? 'Enter category name',
              border: OutlineInputBorder(),
            ),
            autofocus: true,
            onSubmitted: (value) {
              if (value.trim().isNotEmpty) {
                Navigator.pop(context, value.trim());
              }
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(localizations?.cancel ?? 'Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final name = controller.text.trim();
                if (name.isNotEmpty) {
                  Navigator.pop(context, name);
                }
              },
              child: Text(localizations?.add ?? 'Add'),
            ),
          ],
        );
      },
    );
  }
}
