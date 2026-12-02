import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vendas_app/src/application/helpers/currency_helper.dart';
import 'package:vendas_app/src/features/cart/cart_viewmodel.dart';
import 'package:vendas_app/src/features/cart/widgets/cart_bottom_banner.dart';
import 'package:vendas_app/src/features/product/product_viewmodel.dart';

enum _SortOption { nameAsc, nameDesc, priceAsc, priceDesc }

class ProductListPage extends StatelessWidget {
  const ProductListPage({super.key});

  Future<void> _showSortDialog(
    BuildContext context,
    ProductViewModel productViewModel,
  ) async {
    final selected = await showDialog<_SortOption>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Ordenar por:'),
        children: [
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, _SortOption.nameAsc),
            child: const Text('Nome (A-Z)'),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, _SortOption.nameDesc),
            child: const Text('Nome (Z-A)'),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, _SortOption.priceAsc),
            child: const Text('Preço (Menor para Maior)'),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, _SortOption.priceDesc),
            child: const Text('Preço (Maior para Menor)'),
          ),
        ],
      ),
    );

    if (selected == null) return;

    switch (selected) {
      case _SortOption.nameAsc:
        productViewModel.sortByName(ascending: true);
        break;
      case _SortOption.nameDesc:
        productViewModel.sortByName(ascending: false);
        break;
      case _SortOption.priceAsc:
        productViewModel.sortByPrice(ascending: true);
        break;
      case _SortOption.priceDesc:
        productViewModel.sortByPrice(ascending: false);
        break;
    }
  }

  Widget _buildImageFallback() {
    return Container(
      color: Colors.grey.shade200,
      alignment: Alignment.center,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.broken_image_outlined,
            size: 40,
            color: Colors.grey.shade600,
          ),
          const SizedBox(height: 4),
          Text(
            'Imagem indisponível',
            style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final productViewModel = context.watch<ProductViewModel>();
    final cartViewModel = context.read<CartViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Produtos'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.sort),
            tooltip: 'Ordenar produtos',
            onPressed: () => _showSortDialog(context, productViewModel),
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => Navigator.pushNamed(context, '/products/form'),
            tooltip: 'Adicionar Produto',
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 60,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: 8.0,
                vertical: 8.0,
              ),
              itemCount: productViewModel.categories.length,
              itemBuilder: (context, index) {
                final category = productViewModel.categories[index];
                final isSelected = productViewModel.currentCategory == category;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: FilterChip(
                    label: Text(category),
                    selected: isSelected,
                    onSelected: (_) {
                      productViewModel.filterByCategory(category);
                    },
                  ),
                );
              },
            ),
          ),
          Expanded(
            child: productViewModel.products.isEmpty
                ? const Center(child: Text('Nenhum produto cadastrado.'))
                : GridView.builder(
                    padding: const EdgeInsets.all(8.0),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.68,
                      crossAxisSpacing: 8.0,
                      mainAxisSpacing: 8.0,
                    ),
                    itemCount: productViewModel.products.length,
                    itemBuilder: (context, index) {
                      final product = productViewModel.products[index];
                      return Card(
                        clipBehavior: Clip.antiAlias,
                        elevation: 2,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: product.imageUrl.isNotEmpty
                                  ? Image.network(
                                      product.imageUrl,
                                      fit: BoxFit.cover,
                                      errorBuilder:
                                          (context, error, stackTrace) =>
                                              _buildImageFallback(),
                                    )
                                  : _buildImageFallback(),
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                              child: Text(
                                product.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              child: Text(
                                CurrencyHelper.format(product.price),
                                style: TextStyle(
                                  color: Colors.grey.shade800,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                IconButton(
                                  icon: Icon(
                                    product.isFavorite
                                        ? Icons.favorite
                                        : Icons.favorite_border,
                                    color:
                                        product.isFavorite ? Colors.red : null,
                                  ),
                                  tooltip: product.isFavorite
                                      ? 'Remover dos favoritos'
                                      : 'Adicionar aos favoritos',
                                  onPressed: () =>
                                      productViewModel.toggleFavorite(
                                    product.id,
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.add_shopping_cart,
                                    color: Colors.blue,
                                  ),
                                  tooltip: 'Adicionar ao carrinho',
                                  onPressed: () {
                                    cartViewModel.addToCart(product);
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      bottomNavigationBar: const CartBottomBanner(),
    );
  }
}