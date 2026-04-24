class Advisory {
  const Advisory({
    required this.id,
    required this.title,
    required this.message,
    required this.affectedRouteIds,
    required this.isPinned,
    required this.status,
    required this.level,
    this.publishedAt,
    this.expiresAt,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String title;
  final String message;
  final List<String> affectedRouteIds;
  final bool isPinned;
  final String status;
  final String level;
  final DateTime? publishedAt;
  final DateTime? expiresAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get appliesToAllRoutes => affectedRouteIds.isEmpty;

  bool get isPublished => status.toLowerCase() == 'published';

  bool get isActive {
    if (!isPinned || !isPublished) {
      return false;
    }
    final now = DateTime.now();
    return expiresAt == null || expiresAt!.isAfter(now);
  }

  bool matchesRoute(String routeId) {
    if (appliesToAllRoutes) {
      return true;
    }
    return affectedRouteIds.contains(routeId);
  }

  factory Advisory.fromMap(Map<String, dynamic> map) {
    final routeIds = _parseRouteIds(map);
    final isLegacyActive = map['is_active'] == true;
    final advisoryType = map['advisory_type']?.toString();
    final status =
        map['status']?.toString() ??
        (isLegacyActive ? 'published' : 'archived');
    final level = map['level']?.toString() ?? _deriveLevel(advisoryType);

    return Advisory(
      id: map['id']?.toString() ?? '',
      title: map['title']?.toString() ?? _deriveTitle(advisoryType),
      message: map['message']?.toString() ?? '',
      affectedRouteIds: routeIds,
      isPinned: map.containsKey('is_pinned')
          ? map['is_pinned'] == true
          : isLegacyActive,
      status: status,
      level: level,
      publishedAt:
          _parseDate(map['published_at']) ?? _parseDate(map['effective_date']),
      expiresAt: _parseDate(map['expires_at']),
      createdAt: _parseDate(map['created_at']),
      updatedAt: _parseDate(map['updated_at']),
    );
  }

  static List<String> _parseRouteIds(Map<String, dynamic> map) {
    final affectedRouteIds =
        (map['affected_route_ids'] as List<dynamic>? ?? const [])
            .map((entry) => entry.toString())
            .where((entry) => entry.isNotEmpty)
            .toList(growable: false);
    if (affectedRouteIds.isNotEmpty) {
      return affectedRouteIds;
    }

    final legacyRouteId = map['route_id']?.toString();
    if (legacyRouteId == null || legacyRouteId.isEmpty) {
      return const [];
    }
    return [legacyRouteId];
  }

  static String _deriveTitle(String? advisoryType) {
    final normalized = advisoryType?.trim();
    if (normalized == null || normalized.isEmpty) {
      return 'Transport advisory';
    }

    return normalized
        .split(RegExp(r'[_\s]+'))
        .where((word) => word.isNotEmpty)
        .map(
          (word) =>
              '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}',
        )
        .join(' ');
  }

  static String _deriveLevel(String? advisoryType) {
    final normalized = advisoryType?.toLowerCase() ?? '';
    if (normalized.contains('critical') || normalized.contains('emergency')) {
      return 'critical';
    }
    if (normalized.contains('warn') || normalized.contains('delay')) {
      return 'warning';
    }
    return 'info';
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) {
      return null;
    }
    return DateTime.tryParse(value.toString())?.toLocal();
  }
}
