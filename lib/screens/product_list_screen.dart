import 'package:flutter/material.dart';

import '../models/product.dart';
import '../services/api_service.dart';
import '../widgets/fade_slide_in.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key, required this.api});

  final ApiService api;

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  Future<void> _logout() async {
    await widget.api.clearToken();
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Signed out.')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Abyssinia Coffee'),
        actions: [
          IconButton(
            tooltip: 'Log out',
            onPressed: _logout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: SafeArea(
        child: ProductListContent(api: widget.api, onLoggedOut: _logout),
      ),
    );
  }
}

class ProductListContent extends StatefulWidget {
  const ProductListContent({
    super.key,
    required this.api,
    required this.onLoggedOut,
  });

  final ApiService api;
  final VoidCallback onLoggedOut;

  @override
  State<ProductListContent> createState() => _ProductListContentState();
}

class _ProductListContentState extends State<ProductListContent> {
  late Future<List<Product>> _future;

  @override
  void initState() {
    super.initState();
    _future = widget.api.fetchProducts();
  }

  Future<void> _refresh() async {
    setState(() {
      _future = widget.api.fetchProducts();
    });
    await _future;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return FutureBuilder<List<Product>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          final error = snapshot.error;
          final message = error is ApiException
              ? error.message
              : 'Failed to load products.';

          if (error is ApiException &&
              (error.statusCode == 401 || error.statusCode == 403)) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              widget.onLoggedOut();
            });
          }

          return Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(message, textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  FilledButton(onPressed: _refresh, child: const Text('Retry')),
                ],
              ),
            ),
          );
        }

        final products = snapshot.data ?? const <Product>[];
        if (products.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.local_cafe, size: 40, color: scheme.primary),
                  const SizedBox(height: 10),
                  const Text('No products yet'),
                  const SizedBox(height: 6),
                  Text(
                    'Add products to your MongoDB "products" collection, then pull to refresh.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: _refresh,
          child: ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: products.length,
            separatorBuilder: (context, index) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final p = products[index];
              final priceText = _formatEtb(p.price);

                return FadeSlideIn(
                  delay: Duration(milliseconds: 20 + (index.clamp(0, 8)) * 30),
                  offset: const Offset(0, 0.02),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: ListTile(
                        leading: _ProductImage(url: p.imageUrl),
                        title: Text(
                          p.name.isEmpty ? 'Unnamed product' : p.name,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        subtitle: p.description == null || p.description!.isEmpty
                            ? Text(
                                'Ethiopian coffee selection',
                                style: TextStyle(color: scheme.onSurfaceVariant),
                              )
                            : Text(
                                p.description!,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                        trailing: Text(
                          priceText,
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: scheme.primary,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
            },
          ),
        );
      },
    );
  }
}

String _formatEtb(num value) {
  final normalized = value.toDouble();
  final text = normalized % 1 == 0
      ? normalized.toStringAsFixed(0)
      : normalized.toStringAsFixed(2);
  return 'ETB $text';
}

class _ProductImage extends StatelessWidget {
  const _ProductImage({required this.url});

  final String? url;

  @override
  Widget build(BuildContext context) {
    final value = (url ?? '').trim();
    if (value.isEmpty) {
      return const SizedBox(
        width: 48,
        height: 48,
        child: Icon(Icons.local_cafe),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.network(
        value,
        width: 48,
        height: 48,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => const SizedBox(
          width: 48,
          height: 48,
          child: Icon(Icons.local_cafe),
        ),
      ),
    );
  }
}
