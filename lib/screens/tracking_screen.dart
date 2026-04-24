import 'dart:async';

import 'package:flutter/material.dart';

class TrackingScreen extends StatefulWidget {
  const TrackingScreen({super.key});

  @override
  State<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends State<TrackingScreen> {
  static const List<_TrackingState> _states = [
    _TrackingState(currentLocation: 'Central Terminal', status: 'On the way'),
    _TrackingState(currentLocation: 'City Hall', status: 'On the way'),
    _TrackingState(currentLocation: 'San Pedro', status: 'Delayed'),
    _TrackingState(currentLocation: 'Roxas Avenue', status: 'Arrived'),
  ];

  Timer? _timer;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    // Mock tracking update every 3 seconds for demo/exam.
    _timer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _index = (_index + 1) % _states.length;
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = _states[_index];

    return Scaffold(
      appBar: AppBar(title: const Text('Transport Tracking')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Mocked Real-Time Tracking',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 18),
                    _InfoRow(
                      icon: Icons.place_outlined,
                      label: 'Current location',
                      value: state.currentLocation,
                    ),
                    const SizedBox(height: 14),
                    _InfoRow(
                      icon: Icons.traffic_outlined,
                      label: 'Status',
                      value: state.status,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Row(
                  children: [
                    Icon(Icons.timer_outlined),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Tracking updates every 3 seconds using a Timer.',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(child: Icon(icon)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: const Color(0xFF6B7280),
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TrackingState {
  const _TrackingState({required this.currentLocation, required this.status});

  final String currentLocation;
  final String status;
}
