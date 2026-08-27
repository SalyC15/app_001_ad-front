import 'package:app_001_ad/models/products.dart';
import 'package:app_001_ad/pages/products_form_pages.dart';
import 'package:app_001_ad/services/product_service.dart';
import 'package:flutter/material.dart';

class ProductsPage extends StatefulWidget {
  const ProductsPage({super.key});

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  final ProductService productService = ProductService();
  late Future<List<Products>> futureProducts;
  bool _isActionInProgress = false;

  @override
  void initState() {
    super.initState();
    futureProducts = productService.getProducts();
  }

  void _refreshProducts() {
    setState(() {
      futureProducts = productService.getProducts();
    });
  }

  Future<bool?> _showDeleteConfirmationDialog(BuildContext context, Products product) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirmar eliminación'),
          content: Text('¿Está seguro de que desea eliminar el producto "${product.names}"?'),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancelar'),
              onPressed: () {
                Navigator.of(context).pop(false);
              },
            ),
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: Colors.red,
              ),
              child: const Text('Eliminar'),
              onPressed: () {
                Navigator.of(context).pop(true);
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Products MC'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _isActionInProgress
            ? null
            : () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ProductsFormPages()),
                );
                if (result == true) {
                  _refreshProducts();
                }
              },
        child: const Icon(Icons.add),
      ),
      body: Stack(
        children: [
          FutureBuilder<List<Products>>(
            future: futureProducts,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              } else if (snapshot.hasError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          color: Colors.red,
                          size: 60,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          snapshot.error.toString().replaceAll('Exception: ', ''),
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 16),
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton.icon(
                          onPressed: _refreshProducts,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Reintentar'),
                        ),
                      ],
                    ),
                  ),
                );
              }

              final products = snapshot.data ?? [];
              if (products.isEmpty) {
                return const Center(
                  child: Text('No hay productos disponibles.'),
                );
              }

              return ListView.builder(
                itemCount: products.length,
                itemBuilder: (context, index) {
                  final product = products[index];
                  return Card(
                    margin: const EdgeInsets.all(8.0),
                    child: ListTile(
                      title: Text(product.names),
                      subtitle: Text('Price: \$${product.price.toStringAsFixed(2)}\nQuantity: ${product.stock}'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit),
                            onPressed: _isActionInProgress
                                ? null
                                : () async {
                                    final result = await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => ProductsFormPages(product: product),
                                      ),
                                    );
                                    if (result == true) {
                                      _refreshProducts();
                                    }
                                  },
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete),
                            onPressed: _isActionInProgress
                                ? null
                                : () async {
                                    final confirmed = await _showDeleteConfirmationDialog(context, product);
                                    if (confirmed == true) {
                                      setState(() {
                                        _isActionInProgress = true;
                                      });
                                      try {
                                        await productService.deleteProduct(product.id);
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(
                                              content: Text('Producto eliminado correctamente'),
                                              backgroundColor: Colors.green,
                                            ),
                                          );
                                        }
                                      } catch (e) {
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(
                                              content: Text(e.toString().replaceAll('Exception: ', '')),
                                              backgroundColor: Colors.red,
                                            ),
                                          );
                                        }
                                      } finally {
                                        if (mounted) {
                                          setState(() {
                                            _isActionInProgress = false;
                                          });
                                        }
                                        _refreshProducts();
                                      }
                                    }
                                  },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
          if (_isActionInProgress)
            const ModalBarrier(
              dismissible: false,
              color: Colors.black12,
            ),
        ],
      ),
    );
  }
}
        