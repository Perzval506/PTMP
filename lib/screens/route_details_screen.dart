import 'package:flutter/material.dart';

import '../models/advisory.dart';
import '../models/route_model.dart';
import '../services/supabase_service.dart';
import '../widgets/advisory_panel.dart';

class RouteDetailsScreen extends StatefulWidget {
  const RouteDetailsScreen({super.key, required this.route});

  final RouteModel route;

  @override
  State<RouteDetailsScreen> createState() => _RouteDetailsScreenState();
}

class _RouteDetailsScreenState extends State<RouteDetailsScreen> {
  late final Stream<List<Advisory>> _advisoryStream;

  @override
  void initState() {
    super.initState();
    _advisoryStream = supabaseService.streamPinnedAdvisories();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.route.routeName)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          StreamBuilder<List<Advisory>>(
            stream: _advisoryStream,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const SizedBox.shrink();
              }

              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: AdvisoryPanel(
                  advisories: snapshot.data ?? const <Advisory>[],
                  routeNamesById: {widget.route.id: widget.route.routeName},
                  routeId: widget.route.id,
                  title: 'Route advisories',
                ),
              );
            },
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(child: Icon(widget.route.icon)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          widget.route.routeName,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text('Transport type: ${widget.route.transportType}'),
                  const SizedBox(height: 6),
                  Text('Fare: PHP ${widget.route.fare.toStringAsFixed(2)}'),
                  const SizedBox(height: 6),
                  Text('Route views: ${widget.route.routeViews}'),
                  if (widget.route.viaLandmarks.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text('Via: ${widget.route.viaLandmarks.join(', ')}'),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Terminals',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ListView.separated(
                    itemCount: widget.route.terminals.length,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    separatorBuilder: (_, _) => const Divider(height: 18),
                    itemBuilder: (context, index) {
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(child: Text('${index + 1}')),
                        title: Text(widget.route.terminals[index]),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
