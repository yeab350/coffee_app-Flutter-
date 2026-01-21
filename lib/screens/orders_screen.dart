import 'package:flutter/material.dart';

import '../models/cart.dart';
import '../models/order.dart';
import '../services/api_service.dart';
import '../widgets/fade_slide_in.dart';
import '../widgets/glass_panel.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key, required this.api, required this.cart, required this.onLoggedOut});

  final ApiService api;
  final CartModel cart;
  final VoidCallback onLoggedOut;

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  late Future<List<Order>> _future;
  bool _checkingOut = false;

  @override
  void initState() {
    super.initState();
    _future = widget.api.fetchMyOrders();
  }

  Future<void> _refreshOrders() async {
    setState(() {
      _future = widget.api.fetchMyOrders();
    });
    await _future;
  }

  Future<void> _checkout() async {
    if (_checkingOut) return;
    if (widget.cart.items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Your cart is empty.')));
      return;
    }

    setState(() => _checkingOut = true);
    try {
      await widget.api.checkoutCart(widget.cart.items);
      widget.cart.clear();
      await _refreshOrders();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Order placed. Roastery queue started.')));
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode == 401 || e.statusCode == 403) {
        widget.onLoggedOut();
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Checkout failed. Please try again.')));
    } finally {
      if (mounted) setState(() => _checkingOut = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return AnimatedBuilder(
      animation: widget.cart,
      builder: (context, _) {
        return RefreshIndicator(
          onRefresh: _refreshOrders,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 22),
            children: [
              FadeSlideIn(
                delay: const Duration(milliseconds: 30),
                child: GlassPanel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Cart', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 6),
                      Text(
                        'Stage your custom bags before sending them to the roastery queue.',
                        style: TextStyle(color: scheme.onSurfaceVariant),
                      ),
                      const SizedBox(height: 12),
                      if (widget.cart.items.isEmpty)
                        Text(
                          'Your cart is empty. Head back to coffees to build a blend.',
                          style: TextStyle(color: scheme.onSurfaceVariant),
                        )
                      else
                        Column(
                          children: [
                            ...widget.cart.items.map(
                              (item) => Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: FadeSlideIn(
                                  key: ValueKey(item.id),
                                  delay: const Duration(milliseconds: 60),
                                  duration: const Duration(milliseconds: 260),
                                  offset: const Offset(0, 0.02),
                                  child: _CartItemTile(item: item, onRemove: () => widget.cart.remove(item.id)),
                                ),
                              ),
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '${widget.cart.count} bag${widget.cart.count == 1 ? '' : 's'} in cart',
                                  style: const TextStyle(fontWeight: FontWeight.w700),
                                ),
                                Text(
                                  _formatEtb(widget.cart.total),
                                  style: TextStyle(fontWeight: FontWeight.w800, color: scheme.primary),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton(
                                onPressed: _checkingOut ? null : _checkout,
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 200),
                                  child: _checkingOut
                                      ? const SizedBox(
                                          key: ValueKey('loading'),
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(strokeWidth: 2),
                                        )
                                      : const Text('Send to roastery', key: ValueKey('label')),
                                ),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _SectionHeader(
                title: 'Order history',
                subtitle: 'Follow every batch as it moves from queue to roastery to fulfilment.',
              ),
              const SizedBox(height: 10),
              OrdersContent(
                api: widget.api,
                onLoggedOut: widget.onLoggedOut,
                future: _future,
                onRefresh: _refreshOrders,
              ),
            ],
          ),
        );
      },
    );
  }
}

class OrdersContent extends StatefulWidget {
  const OrdersContent({
    super.key,
    required this.api,
    required this.onLoggedOut,
    required this.future,
    required this.onRefresh,
  });

  final ApiService api;
  final VoidCallback onLoggedOut;
  final Future<List<Order>> future;
  final Future<void> Function() onRefresh;

  @override
  State<OrdersContent> createState() => _OrdersContentState();
}

class _OrdersContentState extends State<OrdersContent> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return FutureBuilder<List<Order>>(
      future: widget.future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          final err = snapshot.error;
          final message = err is ApiException ? err.message : 'Failed to load orders.';

          if (err is ApiException && (err.statusCode == 401 || err.statusCode == 403)) {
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
                  FilledButton(onPressed: widget.onRefresh, child: const Text('Retry')),
                ],
              ),
            ),
          );
        }

        final orders = snapshot.data ?? const <Order>[];
        if (orders.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.receipt_long, size: 40, color: scheme.primary),
                  const SizedBox(height: 10),
                  const Text('No orders yet'),
                  const SizedBox(height: 6),
                  Text('Pull down to refresh after checkout.', style: TextStyle(color: scheme.onSurfaceVariant)),
                ],
              ),
            ),
          );
        }

        return Column(
          children: [
            ...orders.map(
              (o) {
                final date = o.createdAt > 0 ? DateTime.fromMillisecondsSinceEpoch(o.createdAt) : null;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: FadeSlideIn(
                    key: ValueKey(o.id),
                    delay: const Duration(milliseconds: 40),
                    duration: const Duration(milliseconds: 360),
                    offset: const Offset(0, 0.02),
                    child: Card(
                      child: ListTile(
                        leading: Icon(Icons.local_cafe, color: scheme.primary),
                        title: Text(o.reference.isEmpty ? 'Order' : o.reference, style: const TextStyle(fontWeight: FontWeight.w800)),
                        subtitle: Text(
                          '${o.status}${date == null ? '' : ' • ${_formatDate(date)}'}',
                          style: TextStyle(color: scheme.onSurfaceVariant),
                        ),
                        trailing: Text(
                          _formatEtb(o.price),
                          style: TextStyle(fontWeight: FontWeight.w800, color: scheme.primary),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }
}

class _CartItemTile extends StatelessWidget {
  const _CartItemTile({required this.item, required this.onRemove});

  final CartItem item;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return GlassPanel(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  item.roastLabel,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
              TextButton(onPressed: onRemove, child: const Text('Remove')),
            ],
          ),
          const SizedBox(height: 6),
          Text('Bag size: ${item.bagSizeKg} kg', style: TextStyle(color: scheme.onSurfaceVariant)),
          const SizedBox(height: 8),
          ...item.blend.map(
            (b) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(child: Text(b.name, overflow: TextOverflow.ellipsis)),
                  Text('${b.weightKg.toStringAsFixed(2)} kg', style: TextStyle(color: scheme.onSurfaceVariant)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(_formatEtb(item.price), style: TextStyle(fontWeight: FontWeight.w800, color: scheme.primary)),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        Text(subtitle, style: TextStyle(color: scheme.onSurfaceVariant)),
      ],
    );
  }
}

String _formatDate(DateTime value) {
  final y = value.year.toString().padLeft(4, '0');
  final m = value.month.toString().padLeft(2, '0');
  final d = value.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

String _formatEtb(num value) {
  final normalized = value.toDouble();
  final text = normalized % 1 == 0 ? normalized.toStringAsFixed(0) : normalized.toStringAsFixed(2);
  return 'ETB $text';
}
