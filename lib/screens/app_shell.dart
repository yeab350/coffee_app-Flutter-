import 'package:flutter/material.dart';

import '../models/cart.dart';
import '../services/api_service.dart';
import '../widgets/coffee_background.dart';
import '../widgets/glass_panel.dart';
import 'admin_screen.dart';
import 'coffees_screen.dart';
import 'custom_order_screen.dart';
import 'home_screen.dart';
import 'login_screen.dart';
import 'orders_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.api,
    this.enableVideoBackground = true,
  });

  final ApiService api;
  final bool enableVideoBackground;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;
  final CartModel _cart = CartModel();
  AccountProfile? _me;
  bool _loggedIn = false;
  bool _loadingMe = true;

  static const _tabAnimDuration = Duration(milliseconds: 280);

  @override
  void initState() {
    super.initState();
    _bootstrapAuth();
  }

  Future<void> _bootstrapAuth() async {
    final token = await widget.api.getToken();
    final loggedIn = token != null && token.isNotEmpty;
    if (!mounted) return;
    setState(() {
      _loggedIn = loggedIn;
      _loadingMe = loggedIn;
      if (!loggedIn) {
        _me = null;
      }
    });

    if (loggedIn) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _loadMe();
      });
    } else {
      if (!mounted) return;
      setState(() {
        _loadingMe = false;
      });
    }
  }

  Future<void> _loadMe() async {
    try {
      final me = await widget.api.fetchMe();
      if (!mounted) return;
      setState(() {
        _me = me;
        _loggedIn = true;
        _loadingMe = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode == 401 || e.statusCode == 403) {
        setState(() {
          _me = null;
          _loggedIn = false;
          _loadingMe = false;
        });
        return;
      }
      setState(() {
        _loadingMe = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loadingMe = false;
      });
    }
  }

  Future<void> _logout() async {
    await widget.api.clearToken();
    if (!mounted) return;
    setState(() {
      _me = null;
      _loggedIn = false;
      _loadingMe = false;
      _index = 0;
    });
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Signed out.')));
  }

  Future<bool> _promptLogin() async {
    final didLogin = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => LoginScreen(
          api: widget.api,
          enableVideoBackground: false,
          popOnSuccess: true,
        ),
      ),
    );

    if (!mounted) return false;

    if (didLogin == true) {
      setState(() {
        _loggedIn = true;
        _loadingMe = true;
      });

      // Do not block UI waiting for profile.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _loadMe();
      });
      return true;
    }

    return false;
  }

  Future<void> _goToOrdersGuarded() async {
    if (!_loggedIn) {
      final ok = await _promptLogin();
      if (!ok || !mounted) return;
    }
    if (!mounted) return;
    setState(() => _index = 2);
  }

  void _goToCart() {
    _goToOrdersGuarded();
  }

  void _goToCoffees() {
    setState(() => _index = 1);
  }

  void _openAdmin() {
    final email = _me?.email ?? '';
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CoffeeBackground(
          enableVideo: false,
          child: AdminScreen(
            api: widget.api,
            currentUserEmail: email,
            onLoggedOut: _logout,
          ),
        ),
      ),
    );
  }

  Future<void> _openCustomOrder() async {
    final added = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => CoffeeBackground(
          enableVideo: false,
          child: CustomOrderScreen(cart: _cart),
        ),
      ),
    );
    if (!mounted) return;
    if (added == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Added custom order to cart (${_cart.count})')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      HomeScreen(
        onBrowseCoffees: _goToCoffees,
        onPlaceCustomOrder: _openCustomOrder,
        onReviewCart: () => _goToCart(),
      ),
      CoffeesScreen(
        cart: _cart,
        enableVideoBackground: widget.enableVideoBackground,
      ),
      _OrdersGate(
        loggedIn: _loggedIn,
        loadingMe: _loadingMe,
        onSignIn: _goToOrdersGuarded,
        child: OrdersScreen(api: widget.api, cart: _cart, onLoggedOut: _logout),
      ),
    ];

    return CoffeeBackground(
      enableVideo: _index == 0 && widget.enableVideoBackground,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('Abyssinia Coffee'),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: Center(
                child: AnimatedBuilder(
                  animation: _cart,
                  builder: (context, _) {
                    return InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: _goToCart,
                      child: GlassPanel(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        child: Text(
                          'Cart (${_cart.count})',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            if (_loggedIn && !_loadingMe && (_me?.role == 'admin'))
              IconButton(
                tooltip: 'Admin',
                onPressed: _openAdmin,
                icon: const Icon(Icons.admin_panel_settings_outlined),
              ),
            if (_loggedIn)
              IconButton(
                tooltip: 'Log out',
                onPressed: _logout,
                icon: const Icon(Icons.logout),
              )
            else
              IconButton(
                tooltip: 'Sign in',
                onPressed: _promptLogin,
                icon: const Icon(Icons.login),
              ),
          ],
        ),
        body: SafeArea(
          child: _AnimatedStackSwitcher(
            index: _index,
            duration: _tabAnimDuration,
            children: pages,
          ),
        ),
        bottomNavigationBar: NavigationBar(
          backgroundColor: Theme.of(
            context,
          ).colorScheme.surface.withValues(alpha: 0.70),
          selectedIndex: _index,
          onDestinationSelected: (value) {
            if (value == 2) {
              _goToOrdersGuarded();
            } else {
              setState(() => _index = value);
            }
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.local_cafe_outlined),
              label: 'Coffees',
            ),
            NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              label: 'Orders',
            ),
          ],
        ),
      ),
    );
  }
}

class _AnimatedStackSwitcher extends StatelessWidget {
  const _AnimatedStackSwitcher({
    required this.index,
    required this.children,
    this.duration = const Duration(milliseconds: 280),
  });

  final int index;
  final List<Widget> children;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: List.generate(children.length, (i) {
        final active = i == index;
        return Positioned.fill(
          child: IgnorePointer(
            ignoring: !active,
            child: TickerMode(
              enabled: active,
              child: AnimatedOpacity(
                duration: duration,
                curve: Curves.easeOutCubic,
                opacity: active ? 1 : 0,
                child: AnimatedSlide(
                  duration: duration,
                  curve: Curves.easeOutCubic,
                  offset: active ? Offset.zero : const Offset(0.02, 0),
                  child: children[i],
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _OrdersGate extends StatelessWidget {
  const _OrdersGate({
    required this.loggedIn,
    required this.loadingMe,
    required this.onSignIn,
    required this.child,
  });

  final bool loggedIn;
  final bool loadingMe;
  final VoidCallback onSignIn;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (loggedIn) return child;

    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: GlassPanel(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.lock_outline, size: 42, color: scheme.primary),
              const SizedBox(height: 10),
              const Text(
                'Sign in required',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              Text(
                'Please sign in to review your cart and view order history.',
                textAlign: TextAlign.center,
                style: TextStyle(color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: loadingMe ? null : onSignIn,
                  child: const Text('Sign in'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
