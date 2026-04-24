import 'package:flutter/material.dart';

import '../models/advisory.dart';
import '../models/route_model.dart';
import '../services/supabase_service.dart';
import 'route_details_screen.dart';

class RoutesScreen extends StatefulWidget {
  const RoutesScreen({super.key});

  @override
  State<RoutesScreen> createState() => _RoutesScreenState();
}

class _RoutesScreenState extends State<RoutesScreen> {
  final _searchController = TextEditingController();
  List<RouteModel> _routes = const [];
  bool _isLoading = true;
  String _query = '';
  late final Stream<List<Advisory>> _advisoryStream;

  @override
  void initState() {
    super.initState();
    _advisoryStream = supabaseService.streamPinnedAdvisories();
    _loadRoutes();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadRoutes() async {
    final routes = await supabaseService.fetchRoutes();
    if (!mounted) {
      return;
    }
    setState(() {
      _routes = routes;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final filteredRoutes = _routes.where((route) {
      final q = _query.toLowerCase();
      return route.routeName.toLowerCase().contains(q) ||
          route.transportType.toLowerCase().contains(q) ||
          route.terminals.any((stop) => stop.toLowerCase().contains(q)) ||
          route.viaLandmarks.any((spot) => spot.toLowerCase().contains(q));
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Transport Routes')),
      body: StreamBuilder<List<Advisory>>(
        stream: _advisoryStream,
        builder: (context, advisorySnapshot) {
          final advisories = advisorySnapshot.data ?? const <Advisory>[];

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  onChanged: (value) {
                    setState(() {
                      _query = value.trim();
                    });
                  },
                  decoration: InputDecoration(
                    hintText: 'Search routes or stops',
                    prefixIcon: const Icon(Icons.search),
                    border: const OutlineInputBorder(),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() {
                                _query = '';
                              });
                            },
                            icon: const Icon(Icons.clear),
                          ),
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : ListView.builder(
                          itemCount: filteredRoutes.length,
                          itemBuilder: (context, index) {
                            final route = filteredRoutes[index];
                            final advisoryCount = advisories
                                .where(
                                  (advisory) => advisory.matchesRoute(route.id),
                                )
                                .length;

                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: ListTile(
                                contentPadding: const EdgeInsets.all(16),
                                leading: CircleAvatar(child: Icon(route.icon)),
                                title: Row(
                                  children: [
                                    Expanded(child: Text(route.routeName)),
                                    if (advisoryCount > 0)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .primary
                                              .withValues(alpha: 0.12),
                                          borderRadius: BorderRadius.circular(
                                            999,
                                          ),
                                        ),
                                        child: Text(
                                          '$advisoryCount advisory${advisoryCount == 1 ? '' : 'ies'}',
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelSmall
                                              ?.copyWith(
                                                fontWeight: FontWeight.w700,
                                              ),
                                        ),
                                      ),
                                  ],
                                ),
                                subtitle: Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Text(
                                    '${route.transportType} • PHP ${route.fare.toStringAsFixed(2)}',
                                  ),
                                ),
                                trailing: const Icon(Icons.chevron_right),
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          RouteDetailsScreen(route: route),
                                    ),
                                  );
                                },
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
