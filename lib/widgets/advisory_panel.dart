import 'package:flutter/material.dart';

import '../models/advisory.dart';

class AdvisoryPanel extends StatelessWidget {
  const AdvisoryPanel({
    super.key,
    required this.advisories,
    required this.routeNamesById,
    this.routeId,
    this.title = 'Pinned advisories',
    this.emptyMessage = 'No active advisories right now.',
    this.showEmptyState = false,
  });

  final List<Advisory> advisories;
  final Map<String, String> routeNamesById;
  final String? routeId;
  final String title;
  final String emptyMessage;
  final bool showEmptyState;

  @override
  Widget build(BuildContext context) {
    final visibleAdvisories = advisories
        .where((advisory) => routeId == null || advisory.matchesRoute(routeId!))
        .toList(growable: false);

    if (visibleAdvisories.isEmpty && !showEmptyState) {
      return const SizedBox.shrink();
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            if (visibleAdvisories.isEmpty)
              Text(emptyMessage)
            else
              ...visibleAdvisories.map(
                (advisory) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _AdvisoryTile(
                    advisory: advisory,
                    routeNamesById: routeNamesById,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _AdvisoryTile extends StatelessWidget {
  const _AdvisoryTile({required this.advisory, required this.routeNamesById});

  final Advisory advisory;
  final Map<String, String> routeNamesById;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final accentColor = switch (advisory.level.toLowerCase()) {
      'critical' => scheme.error,
      'warning' => Colors.orange.shade700,
      _ => scheme.primary,
    };

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: accentColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accentColor.withValues(alpha: 0.18)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.push_pin_rounded, size: 18, color: accentColor),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    advisory.title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                _LevelChip(level: advisory.level, color: accentColor),
              ],
            ),
            const SizedBox(height: 8),
            Text(advisory.message),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ..._buildRouteChips(),
                if (advisory.publishedAt != null)
                  Chip(
                    avatar: const Icon(Icons.schedule, size: 16),
                    label: Text(_formatDateTime(advisory.publishedAt!)),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildRouteChips() {
    if (advisory.appliesToAllRoutes) {
      return const [
        Chip(
          avatar: Icon(Icons.alt_route_outlined, size: 16),
          label: Text('All routes'),
        ),
      ];
    }

    return advisory.affectedRouteIds
        .map(
          (routeId) => Chip(
            avatar: const Icon(Icons.alt_route_outlined, size: 16),
            label: Text(routeNamesById[routeId] ?? routeId),
          ),
        )
        .toList(growable: false);
  }

  String _formatDateTime(DateTime value) {
    final month = _monthNames[value.month - 1];
    final hour = value.hour % 12 == 0 ? 12 : value.hour % 12;
    final minute = value.minute.toString().padLeft(2, '0');
    final suffix = value.hour >= 12 ? 'PM' : 'AM';
    return '$month ${value.day}, ${value.year} $hour:$minute $suffix';
  }
}

class _LevelChip extends StatelessWidget {
  const _LevelChip({required this.level, required this.color});

  final String level;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        level.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

const _monthNames = <String>[
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];
