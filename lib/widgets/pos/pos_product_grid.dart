import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/pos_product_provider.dart';
import '../../models/product.dart';
import '../../utils/app_icons.dart';
import '../../l10n/generated/app_localizations.dart';
import 'pos_product_card.dart';

class POSProductGrid extends StatefulWidget {
  final Function(Product) onProductTap;

  const POSProductGrid({super.key, required this.onProductTap});

  @override
  State<POSProductGrid> createState() => _POSProductGridState();
}

class _POSProductGridState extends State<POSProductGrid> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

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
                  color: Colors.grey[400],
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

        final filteredProducts = _searchQuery.isEmpty
            ? posProvider.importedProducts
            : posProvider.importedProducts
                  .where(
                    (product) => product.name.toLowerCase().contains(
                      _searchQuery.toLowerCase(),
                    ),
                  )
                  .toList();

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
                            color: Colors.grey[400],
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
                                    color: Colors.red.withValues(alpha: 0.3),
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
