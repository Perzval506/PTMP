import '../models/route_model.dart';

const mockRoutes = <RouteModel>[
  RouteModel(
    id: 'r1',
    routeName: 'Bajada to Roxas via JP Laurel',
    terminals: [
      'Bajada',
      'Abreeza',
      'Victoria Plaza',
      'Gaisano Mall',
      'Roxas Avenue',
    ],
    fare: 15,
    viaLandmarks: ['JP Laurel Avenue'],
    routeViews: 120,
  ),
  RouteModel(
    id: 'r2',
    routeName: 'Matina to Downtown via Quimpo',
    terminals: [
      'Matina Crossing',
      'SM City Davao',
      'Quimpo Boulevard',
      'San Pedro Street',
      'Downtown Terminal',
    ],
    fare: 20,
    viaLandmarks: ['Quimpo Boulevard'],
    routeViews: 85,
  ),
  RouteModel(
    id: 'r3',
    routeName: 'Toril to Davao City Proper',
    terminals: [
      'Toril Public Market',
      'Talomo',
      'UM Matina',
      'Bangkerohan',
      'City Proper',
    ],
    fare: 30,
    viaLandmarks: ['Talomo', 'Bangkerohan'],
    routeViews: 60,
  ),
];
