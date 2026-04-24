import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_viewer_login_app/models/item.dart';

void main() {
  test('item model maps correctly', () {
    final item = Item.fromMap({
      'id': '9ef66a0a-427a-4af6-a3f4-8b5983e4f6e0',
      'name': 'Davao City Route Card',
      'description': 'Sample transport route metadata.',
      'image_url': 'https://example.com/image.jpg',
      'created_at': '2026-04-17T10:00:00Z',
    });

    expect(item.id, isNotEmpty);
    expect(item.name, 'Davao City Route Card');
    expect(item.createdAt, isNotNull);
  });
}
