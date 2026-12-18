import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/pos_product_provider.dart';
import '../../models/product.dart';
import '../../utils/app_icons.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../services/settings_service.dart';
import 'pos_product_card.dart';
import '../../themes/app_colors.dart';

class POSProductGrid extends StatefulWidget {
  final Function(Product) onProductTap;

  const POSProductGrid({super.key, required this.onProductTap});

  @override
  State<POSProductGrid> createState() => _POSProductGridState();
}

class _POSProductGridState extends State<POSProductGrid> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String? _selectedCategory;
  Set<String> _favoriteIds = {};
  bool _favoritesOnly = false;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    final settings = await SettingsService().loadSettings();
    if (!mounted) return;
    setState(() {
      _favoriteIds = settings.favoriteProductIds
          .split(',')
          .map((id) => id.trim())
          .where((id) => id.isNotEmpty)
          .toSet();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<PosProductProvider>(
      builder: (context, posProvider, child) {
        // Debug: Log provider state
        debugPrint(
          'POSProductGrid: isLoading=${posProvider.isLoading}, productCount=${posProvider.importedProducts.length}',
        );

        // Show loading state
        if (posProvider.isLoading) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text(
                  AppLocalizations.of(context)?.loadingProducts ??
                      'Loading products...',
                  style: TextStyle(
                    color: Theme.of(context).brightness == Brightness.dark
                        ? Colors.white70
                        : Colors.grey[600],
                  ),
                ),
              ],
            ),
          );
        }

        // Show empty state if no products imported
        if (posProvider.importedProducts.isEmpty) {
          debugPrint('POSProductGrid: No products found, showing empty state');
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
                    final isDark =
                        Theme.of(context).brightness == Brightness.dark;
                    final localizations = AppLocalizations.of(context);
                    return Column(
                      children: [
                        Text(
                          localizations?.noProductsImported ??
                              'No Products Imported',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: isDark ? Colors.white70 : Colors.grey[700],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          localizations?.importProductsFromInventory ??
                              'Import products from the inventory app to get started',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            color: isDark ? Colors.white60 : Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton.icon(
                          onPressed: () {
                            // Trigger import - this will be handled by parent POS screen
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
                          icon: Icon(Icons.download),
                          label: Text(
                            localizations?.importProductsButton ??
                                'Import Products',
                          ),
                          style: ElevatedButton.styleFrom(
                            padding: EdgeInsets.symmetric(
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

        // Debug: Log filtered products
        debugPrint(
          'POSProductGrid: filteredProducts count=${filteredProducts.length}, searchQuery="$_searchQuery"',
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Search bar
            Builder(
              builder: (context) {
                final isDark = Theme.of(context).brightness == Brightness.dark;
                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: isDark ? Color(0xFF2F4542) : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(
                          alpha: isDark ? 0.2 : 0.05,
                        ),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _searchController,
                    style: TextStyle(
                      color: isDark ? Colors.white70 : Colors.black87,
                    ),
                    decoration: InputDecoration(
                      hintText:
                          AppLocalizations.of(context)?.searchProducts ??
                          'Search products...',
                      hintStyle: TextStyle(
                        color: isDark ? Colors.white54 : Colors.grey[600],
                      ),
                      prefixIcon: Icon(
                        AppIcons.search,
                        color: isDark ? Colors.white70 : Colors.grey[600],
                      ),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: Icon(
                                Icons.clear,
                                size: 20,
                                color: isDark
                                    ? Colors.white70
                                    : Colors.grey[600],
                              ),
                              onPressed: () {
                                _searchController.clear();
                                setState(() {
                                  _searchQuery = '';
                                });
                              },
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors
                          .transparent, // Use transparent since container already has background
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value;
                      });
                    },
                  ),
                );
              },
            ),
            // Kategori dan favorit: target sentuh besar, bisa digeser.
            if (categories.isNotEmpty || _favoriteIds.isNotEmpty)
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.only(bottom: 8),
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChoiceChip(
                        label: Text(
                          AppLocalizations.of(context)?.allCategories ?? 'Semua',
                        ),
                        selected: _selectedCategory == null,
                        onSelected: (_) =>
                            setState(() => _selectedCategory = null),
                      ),
                    ),
                    if (_favoriteIds.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: FilterChip(
                          label: Text(
                            AppLocalizations.of(context)?.favoritesOnly ??
                                'Favorit',
                          ),
                          selected: _favoritesOnly,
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
                          onSelected: (selected) => setState(
                            () => _selectedCategory = selected
                                ? category
                                : null,
                          ),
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
                          Builder(
                            builder: (context) {
                              final isDark =
                                  Theme.of(context).brightness ==
                                  Brightness.dark;
                              final localizations = AppLocalizations.of(
                                context,
                              );
                              return Text(
                                _searchQuery.isEmpty
                                    ? (localizations?.noProductsAvailable ??
                                          'No products available')
                                    : (localizations?.noProductsFound ??
                                          'No products found'),
                                style: TextStyle(
                                  fontSize: 16,
                                  color: isDark
                                      ? Colors.white70
                                      : Colors.grey[600],
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    )
                  : LayoutBuilder(
                      builder: (context, constraints) {
                        final crossAxisCount = (constraints.maxWidth / 180)
                            .clamp(2, 6)
                            .toInt();
                        debugPrint(
                          'POSProductGrid: LayoutBuilder - maxWidth=${constraints.maxWidth}, maxHeight=${constraints.maxHeight}, crossAxisCount=$crossAxisCount, itemCount=${filteredProducts.length}',
                        );
                        if (constraints.maxWidth <= 0 ||
                            constraints.maxHeight <= 0) {
                          debugPrint(
                            'POSProductGrid: Invalid constraints - maxWidth=${constraints.maxWidth}, maxHeight=${constraints.maxHeight}',
                          );
                          return Center(
                            child: Text(
                              AppLocalizations.of(context)
                                      ?.invalidLayoutConstraints ??
                                  'Invalid layout constraints',
                            ),
                          );
                        }

                        // Debug: Show constraint info
                        debugPrint(
                          'POSProductGrid: GridView will render with maxWidth=${constraints.maxWidth}, maxHeight=${constraints.maxHeight}',
                        );

                        // Debug: Add a visible test widget to verify rendering
                        return Stack(
                          children: [
                            GridView.builder(
                              key: ValueKey(
                                'pos_products_grid_${filteredProducts.length}',
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: crossAxisCount,
                                    // Tinggi tetap supaya kartu tidak mepet
                                    // dan teks tidak terpotong di ponsel.
                                    mainAxisExtent: 188,
                                    crossAxisSpacing: 12,
                                    mainAxisSpacing: 12,
                                  ),
                              itemCount: filteredProducts.length,
                              physics: const AlwaysScrollableScrollPhysics(),
                              addAutomaticKeepAlives: true,
                              addRepaintBoundaries: true,
                              itemBuilder: (context, index) {
                                if (index >= filteredProducts.length) {
                                  debugPrint(
                                    'POSProductGrid: Index out of bounds - index=$index, length=${filteredProducts.length}',
                                  );
                                  return SizedBox.shrink();
                                }
                                final product = filteredProducts[index];
                                debugPrint(
                                  'POSProductGrid: Building card for product ${product.name} at index $index',
                                );
                                try {
                                  final card = POSProductCard(
                                    product: product,
                                    onTap: () => widget.onProductTap(product),
                                  );
                                  debugPrint(
                                    'POSProductGrid: Card built successfully for ${product.name}',
                                  );
                                  return card;
                                } catch (e, stackTrace) {
                                  debugPrint(
                                    'POSProductGrid: Error building card for ${product.name}: $e',
                                  );
                                  debugPrint(
                                    'POSProductGrid: Stack trace: $stackTrace',
                                  );
                                  return Container(
                                    color: context.appColors.dangerSurface,
                                    child: Center(
                                      child: Text(
                                        AppLocalizations.of(context)
                                                ?.productErrorLabel(
                                                  product.name,
                                                ) ??
                                            'Error: ${product.name}',
                                      ),
                                    ),
                                  );
                                }
                              },
                            ),
                            // Debug: Show a visible indicator that GridView is rendering
                            // Temporarily commented out to check if it's blocking cards
                            // Positioned(
                            //   top: 0,
                            //   right: 0,
                            //   child: Container(
                            //     padding: EdgeInsets.all(4),
                            //     color: Colors.red.withOpacity(0.7),
                            //     child: Text(
                            //       '${filteredProducts.length} products',
                            //       style: TextStyle(
                            //         color: Colors.white,
                            //         fontSize: 10,
                            //         fontWeight: FontWeight.bold,
                            //       ),
                            //     ),
                            //   ),
                            // ),
                          ],
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}
