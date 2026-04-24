import 'package:flutter/material.dart';

class RouteModel {
  const RouteModel({
    required this.id,
    required this.routeName,
    required this.terminals,
    required this.fare,
    required this.viaLandmarks,
    required this.routeViews,
  });

  final String id;
  final String routeName;
  final List<String> terminals;
  final double fare;
  final List<String> viaLandmarks;
  final int routeViews;

  // Backward-compatible alias for screens that still refer to stops.
  List<String> get stops => terminals;

  String get transportType {
    final name = routeName.toLowerCase();
    if (name.contains('bus')) {
      return 'Bus';
    }
    if (name.contains('van')) {
      return 'Van';
    }
    return 'Jeepney';
  }

  String get estimatedTime => 'N/A';

  IconData get icon {
    switch (transportType.toLowerCase()) {
      case 'bus':
        return Icons.directions_bus_outlined;
      case 'jeepney':
        return Icons.airport_shuttle_outlined;
      case 'van':
        return Icons.directions_car_filled_outlined;
      default:
        return Icons.directions_transit_outlined;
    }
  }

  factory RouteModel.fromMap(Map<String, dynamic> map) {
    final terminals = (map['terminals'] as List<dynamic>? ?? const [])
        .map((entry) => entry.toString())
        .toList();
    final landmarks = (map['via_landmarks'] as List<dynamic>? ?? const [])
        .map((entry) => entry.toString())
        .toList();
    final fareValue = map['fare'];

    return RouteModel(
      id: map['id']?.toString() ?? '',
      routeName: map['route_name']?.toString() ?? 'Unknown Route',
      terminals: terminals,
      fare: fareValue is num ? fareValue.toDouble() : 0,
      viaLandmarks: landmarks,
      routeViews: map['route_views'] is num ? (map['route_views'] as num).toInt() : 0,
    );
  }
}
