import 'package:flutter/material.dart';

import '../models/advisory.dart';
import '../models/route_model.dart';
import '../services/supabase_service.dart';
import '../widgets/advisory_panel.dart';
import 'routes_screen.dart';
import 'tracking_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late final Future<List<RouteModel>> _routesFuture;
  late final Stream<List<Advisory>> _advisoryStream;

  @override
  void initState() {
    super.initState();
    _routesFuture = supabaseService.fetchRoutes();
    _advisoryStream = supabaseService.streamPinnedAdvisories();
  }

  @override
  Widget build(BuildContext context) {
    final user = supabaseService.currentUser!;

    return Scaffold(
      appBar: AppBar(title: const Text('PTMP Tracker Dashboard')),
      body: FutureBuilder<List<RouteModel>>(
        future: _routesFuture,
        builder: (context, routesSnapshot) {
          final routeNamesById = {
            for (final route in routesSnapshot.data ?? const <RouteModel>[])
              route.id: route.routeName,
          };

          return StreamBuilder<List<Advisory>>(
            stream: _advisoryStream,
            builder: (context, advisorySnapshot) {
              return ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Welcome, ${user.displayName}',
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 8),
                          Text('Email: ${user.email}'),
                          const SizedBox(height: 6),
                          Text('Role: ${user.role}'),
                        ],
                      ),
                    ),
                  ),
                  if (advisorySnapshot.hasError)
                    const Padding(
                      padding: EdgeInsets.only(top: 16),
                      child: Card(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Text(
                            'Advisories are unavailable right now. Check that the Supabase advisories table and Realtime are enabled.',
                          ),
                        ),
                      ),
                    )
                  else
                    Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: AdvisoryPanel(
                        advisories: advisorySnapshot.data ?? const <Advisory>[],
                        routeNamesById: routeNamesById,
                        showEmptyState: true,
                        emptyMessage:
                            'No pinned advisories at the moment. New published advisories will appear here automatically.',
                      ),
                    ),
                  const SizedBox(height: 20),
                  _ActionCard(
                    icon: Icons.alt_route_outlined,
                    title: 'View Routes',
                    subtitle: 'Browse public transport routes and stops.',
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const RoutesScreen()),
                      );
                    },
                  ),
                  _ActionCard(
                    icon: Icons.location_searching_outlined,
                    title: 'Track Transport',
                    subtitle: 'Simulated real-time tracking updates.',
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const TrackingScreen(),
                        ),
                      );
                    },
                  ),
                  _ActionCard(
                    icon: Icons.logout,
                    title: 'Logout',
                    subtitle: 'End current session.',
                    onTap: () async {
                      await supabaseService.logout();
                    },
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(child: Icon(icon)),
        title: Text(title),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(subtitle),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
