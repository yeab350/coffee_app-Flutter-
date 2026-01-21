import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../widgets/glass_panel.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key, required this.api, required this.currentUserEmail, required this.onLoggedOut});

  final ApiService api;
  final String currentUserEmail;
  final VoidCallback onLoggedOut;

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  late Future<AdminSummary> _future;

  @override
  void initState() {
    super.initState();
    _future = widget.api.fetchAdminSummary();
  }

  Future<void> _refresh() async {
    setState(() {
      _future = widget.api.fetchAdminSummary();
    });
    await _future;
  }

  Future<void> _promote(String email) async {
    try {
      await widget.api.promoteToAdmin(email);
      await _refresh();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$email is now an admin.')));
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode == 401 || e.statusCode == 403) {
        widget.onLoggedOut();
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Unable to promote user.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text('Admin')),
      body: SafeArea(
        child: FutureBuilder<AdminSummary>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              final err = snapshot.error;
              final message = err is ApiException ? err.message : 'Failed to load admin dashboard.';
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

            final summary = snapshot.data;
            if (summary == null) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('No admin data.'),
                      const SizedBox(height: 12),
                      FilledButton(onPressed: _refresh, child: const Text('Retry')),
                    ],
                  ),
                ),
              );
            }

            final primaryCanPromote = widget.currentUserEmail.trim().toLowerCase() == summary.primaryAdminEmail.trim().toLowerCase();

            return RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 22),
                children: [
                  GlassPanel(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Overview', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                        const SizedBox(height: 8),
                        Text('${summary.totalSignups} total sign-ups', style: TextStyle(color: scheme.onSurfaceVariant)),
                        const SizedBox(height: 4),
                        Text('Total spent: ${_formatEtb(summary.totalSpent)}', style: TextStyle(color: scheme.onSurfaceVariant)),
                        const SizedBox(height: 8),
                        Text('Primary admin: ${summary.primaryAdminEmail}', style: TextStyle(color: scheme.onSurfaceVariant)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text('Users', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 10),
                  ...summary.users.map(
                    (u) {
                      final canPromote = primaryCanPromote && u.role != 'admin' && u.email != summary.primaryAdminEmail;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: GlassPanel(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(u.name.isEmpty ? u.email : u.name, style: const TextStyle(fontWeight: FontWeight.w800)),
                                  ),
                                  _RoleBadge(role: u.role),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(u.email, style: TextStyle(color: scheme.onSurfaceVariant)),
                              const SizedBox(height: 6),
                              Text('Total spent: ${_formatEtb(u.totalSpent)}', style: TextStyle(color: scheme.onSurfaceVariant)),
                              if (canPromote) ...[
                                const SizedBox(height: 10),
                                SizedBox(
                                  width: double.infinity,
                                  child: OutlinedButton(
                                    onPressed: () => _promote(u.email),
                                    child: const Text('Make admin'),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _RoleBadge extends StatelessWidget {
  const _RoleBadge({required this.role});

  final String role;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isAdmin = role == 'admin';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: (isAdmin ? scheme.primaryContainer : scheme.surfaceContainerHighest).withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.45)),
      ),
      child: Text(
        isAdmin ? 'Admin' : 'Member',
        style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: isAdmin ? scheme.onPrimaryContainer : scheme.onSurface),
      ),
    );
  }
}

String _formatEtb(num value) {
  final normalized = value.toDouble();
  final text = normalized % 1 == 0 ? normalized.toStringAsFixed(0) : normalized.toStringAsFixed(2);
  return 'ETB $text';
}
