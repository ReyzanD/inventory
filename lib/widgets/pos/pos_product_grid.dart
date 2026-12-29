import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/pos_product_provider.dart';
import '../../models/app_settings.dart';
import '../../models/product.dart';
import '../../utils/app_icons.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../services/settings_service.dart';
import '../../services/pos_preferences_service.dart';
import 'pos_product_card.dart';
import 'product_avatar.dart';
import '../../themes/app_colors.dart';
import '../../utils/currency_utils.dart';

class POSProductGrid extends StatefulWidget {
  final Function(Product) onProductTap;
  final FocusNode? searchFocusNode;

  const POSProductGrid({
    super.key,
    required this.onProductTap,
    this.searchFocusNode,
  });

  @override
  State<POSProductGrid> createState() => _POSProductGridState();
}

class _POSProductGridState extends State<POSProductGrid> {
  final TextEditingController _searchController = TextEditingController();
  late final FocusNode _searchFocusNode;
  late final bool _ownsFocusNode;
  String _searchQuery = '';
  String? _selectedCategory;
  Set<String> _favoriteIds = {};
  AppSettings? _settings;
  bool _favoritesOnly = false;
  final PosPreferencesService _preferences = PosPreferencesService();

  bool get _isDesktop =>
      Platform.isWindows || Platform.isLinux || Platform.isMacOS;

  @override
  void initState() {
    super.initState();
    _searchFocusNode = widget.searchFocusNode ?? FocusNode();
    _ownsFocusNode = widget.searchFocusNode == null;
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    final settings = await SettingsService().loadSettings();
    // Kategori terakhir dipakai lagi agar kasir tidak memilih ulang.
    String? lastCategory;
    try {
      lastCategory = await _preferences.lastCategory();
    } catch (_) {
      lastCategory = null;
    }
    if (!mounted) return;
    setState(() {
      _selectedCategory = lastCategory;
      _settings = settings;
      _favoriteIds = settings.favoriteProductIds
          .split(',')
          .map((id) => id.trim())
          .where((id) => id.isNotEmpty)
          .toSet();
    });
  }

  Future<void> _toggleFavorite(Product product) async {
    final settings = _settings ?? await SettingsService().loadSettings();
    final updated = Set<String>.from(_favoriteIds);
    if (!updated.add(product.id)) {
      updated.remove(product.id);
    }
    final updatedSettings = settings.copyWith(
      favoriteProductIds: updated.join(','),
    );
    await SettingsService().saveSettings(updatedSettings);
    if (!mounted) return;
    setState(() {
      _settings = updatedSettings;
      _favoriteIds = updated;
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    if (_ownsFocusNode) {
      _searchFocusNode.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<PosProductProvider>(
      builder: (context, posProvider, child) {
        if (posProvider.isLoading) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 16),
                Text(
                  AppLocalizations.of(context)?.loadingProducts ??
                      'Loading products...',
                  style: TextStyle(color: context.appColors.muted),
                ),
              ],
            ),
          );
        }

        if (posProvider.importedProducts.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.inventory_2_outlined,
                  size: 64,
                  color: context.appColors.muted,
                ),
                const SizedBox(height: 16),
                Builder(
                  builder: (context) {
                    final localizations = AppLocalizations.of(context);
                    return Column(
                      children: [
                        Text(
                          localizations?.noProductsImported ??
                              'No Products Imported',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: context.appColors.onSurface,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          localizations?.importProductsFromInventory ??
                              'Import products from the inventory app to get started',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            color: context.appColors.muted,
                          ),
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton.icon(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  localizations?.useImportButtonInAppBar ??
                                      'Use the import button in the app bar to import products',
                                ),
                                action: SnackBarAction(
                                  label: localizations?.ok ?? 'OK',
                                  onPressed: () {},
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.download),
                          label: Text(
                            localizations?.importProductsButton ??
                                'Import Products',
                          ),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 12,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          );
        }

        final categories =
            posProvider.importedProducts
                .map((product) => product.category)
                .where((category) => category.trim().isNotEmpty)
                .toSet()
                .toList()
              ..sort();
        // Kategori tersimpan bisa sudah dihapus; kembali ke "Semua".
        if (_selectedCategory != null &&
            !categories.contains(_selectedCategory)) {
          _selectedCategory = null;
        }

        final filteredProducts =
            posProvider.importedProducts
                .where(
                  (product) =>
                      _searchQuery.isEmpty ||
                      product.name.toLowerCase().contains(
                        _searchQuery.toLowerCase(),
                      ),
                )
                .where(
                  (product) =>
                      _selectedCategory == null ||
                      product.category == _selectedCategory,
                )
                .where(
                  (product) =>
                      !_favoritesOnly || _favoriteIds.contains(product.id),
                )
                .toList()
              ..sort((a, b) {
                // Favorit selalu di depan, lalu urutan nama.
                final aFav = _favoriteIds.contains(a.id) ? 0 : 1;
                final bFav = _favoriteIds.contains(b.id) ? 0 : 1;
                if (aFav != bFav) return aFav.compareTo(bFav);
                return a.name.compareTo(b.name);
              });

        final favoriteProducts =
            posProvider.importedProducts
                .where((product) => _favoriteIds.contains(product.id))
                .toList()
              ..sort((a, b) => a.name.compareTo(b.name));
        final recentProducts = List<Product>.from(posProvider.importedProducts)
          ..sort((a, b) => b.dateCreated.compareTo(a.dateCreated));
        final quickPicks = <Product>[];
        final seenQuickIds = <String>{};
        for (final product in [...favoriteProducts, ...recentProducts]) {
          if (seenQuickIds.add(product.id)) {
            quickPicks.add(product);
          }
          if (quickPicks.length >= 8) break;
        }
        final showQuickPicks =
            _searchQuery.isEmpty &&
            _selectedCategory == null &&
            !_favoritesOnly &&
            quickPicks.isNotEmpty;

        final l10n = AppLocalizations.of(context);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Search bar
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: context.appColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: context.appColors.border),
              ),
              child: TextField(
                key: const Key('pos-product-search-field'),
                controller: _searchController,
                focusNode: _searchFocusNode,
                textInputAction: TextInputAction.search,
                style: TextStyle(color: context.appColors.onSurface),
                decoration: InputDecoration(
                  hintText: l10n?.searchProducts ?? 'Search products...',
                  hintStyle: TextStyle(color: context.appColors.muted),
                  prefixIcon: Icon(
                    AppIcons.search,
                    color: context.appColors.muted,
                  ),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          tooltip: l10n?.clear ?? 'Hapus',
                          icon: Icon(
                            Icons.clear,
                            size: 20,
                            color: context.appColors.muted,
                          ),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {
                              _searchQuery = '';
                            });
                          },
                        )
                      : _isDesktop
                      ? Tooltip(
                          message:
                              l10n?.posSearchShortcutHint ??
                              'Press Ctrl+K to search',
                          child: Padding(
                            padding: const EdgeInsets.only(right: 12),
                            child: Center(
                              widthFactor: 1,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: Theme.of(context).colorScheme.onSurface
                                      .withValues(alpha: 0.06),
                                  borderRadius: BorderRadius.circular(5),
                                  border: Border.all(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .outlineVariant
                                        .withValues(alpha: 0.5),
                                  ),
                                ),
                                child: Text(
                                  'Ctrl K',
                                  maxLines: 1,
                                  softWrap: false,
                                  overflow: TextOverflow.visible,
                                  style: Theme.of(context).textTheme.labelSmall
                                      ?.copyWith(
                                        fontSize: 12,
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.onSurfaceVariant,
                                      ),
                                ),
                              ),
                            ),
                          ),
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: Colors.transparent,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                ),
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value;
                  });
                },
                onSubmitted: (_) {
                  if (filteredProducts.isNotEmpty) {
                    widget.onProductTap(filteredProducts.first);
                  }
                },
              ),
            ),
            // Favorit / Terbaru: produk yang sering dipakai kasir.
            if (showQuickPicks) _buildQuickPicks(context, quickPicks),
            // Kategori dan favorit: target sentuh besar, bisa digeser.
            if (categories.isNotEmpty || _favoriteIds.isNotEmpty)
              SizedBox(
                height: 48,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.only(bottom: 4),
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChoiceChip(
                        label: Text(l10n?.allCategories ?? 'Semua'),
                        selected: _selectedCategory == null,
                        materialTapTargetSize: MaterialTapTargetSize.padded,
                        onSelected: (_) {
                          setState(() => _selectedCategory = null);
                          _preferences.saveLastCategory(null);
                        },
                      ),
                    ),
                    if (_favoriteIds.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: FilterChip(
                          label: Text(l10n?.favoritesOnly ?? 'Favorit'),
                          selected: _favoritesOnly,
                          materialTapTargetSize: MaterialTapTargetSize.padded,
                          onSelected: (value) =>
                              setState(() => _favoritesOnly = value),
                        ),
                      ),
                    for (final category in categories)
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          label: Text(category),
                          selected: _selectedCategory == category,
                          materialTapTargetSize: MaterialTapTargetSize.padded,
                          onSelected: (selected) {
                            final value = selected ? category : null;
                            setState(() => _selectedCategory = value);
                            _preferences.saveLastCategory(value);
                          },
                        ),
                      ),
                  ],
                ),
              ),
            // Products grid
            Expanded(
              child: filteredProducts.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            AppIcons.empty,
                            size: 64,
                            color: context.appColors.muted,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _searchQuery.isEmpty
                                ? (l10n?.noProductsAvailable ??
                                      'No products available')
                                : (l10n?.noProductsFound ??
                                      'No products found'),
                            style: TextStyle(
                              fontSize: 16,
                              color: context.appColors.muted,
                            ),
                          ),
                        ],
                      ),
                    )
                  : LayoutBuilder(
                      builder: (context, constraints) {
                        final crossAxisCount = (constraints.maxWidth / 190)
                            .clamp(2, 6)
                            .toInt();
                        return GridView.builder(
                          key: ValueKey(
                            'pos_products_grid_${filteredProducts.length}',
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: crossAxisCount,
                                // Tinggi tetap yang ringkas agar lebih banyak
                                // produk terlihat tanpa teks terpotong.
                                mainAxisExtent: 176,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                              ),
                          itemCount: filteredProducts.length,
                          physics: const AlwaysScrollableScrollPhysics(),
                          addAutomaticKeepAlives: true,
                          addRepaintBoundaries: true,
                          itemBuilder: (context, index) {
                            final product = filteredProducts[index];
                            return POSProductCard(
                              product: product,
                              isFavorite: _favoriteIds.contains(product.id),
                              onToggleFavorite: () => _toggleFavorite(product),
                              onTap: () => widget.onProductTap(product),
                            );
                          },
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildQuickPicks(BuildContext context, List<Product> products) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Text(
            l10n?.posFavoritesRecent ?? 'Favorit / Terbaru',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: context.appColors.onSurface,
            ),
          ),
        ),
        SizedBox(
          height: 70,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.only(bottom: 8),
            itemCount: products.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final product = products[index];
              return _QuickProductChip(
                product: product,
                isFavorite: _favoriteIds.contains(product.id),
                onTap: () => widget.onProductTap(product),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _QuickProductChip extends StatelessWidget {
  final Product product;
  final bool isFavorite;
  final VoidCallback onTap;

  const _QuickProductChip({
    required this.product,
    required this.isFavorite,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 200, minHeight: 44),
      child: Material(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          key: Key('pos-quick-product-${product.id}'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: colors.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ProductAvatar(
                  name: product.name,
                  seed: product.id,
                  photoPath: product.photoPath,
                  size: 36,
                  radius: 9,
                  fontSize: 16,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              product.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: colors.onSurface,
                              ),
                            ),
                          ),
                          if (isFavorite) ...[
                            const SizedBox(width: 4),
                            Icon(
                              Icons.star_rounded,
                              size: 14,
                              color: colors.warning,
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        CurrencyUtils.formatRupiah(product.sellingPrice),
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: colors.accent,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
