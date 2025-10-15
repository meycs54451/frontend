import 'package:flutter/foundation.dart';
import 'models/models.dart';

void main() {
  // Test that we can create instances of the models
  final user = User(
    id: '1',
    firstName: 'Test',
    lastName: 'User',
    username: 'test',
    role: 'test',
    profileImage: '',
    isActive: true,
    createdAt: DateTime.now(),
    updatedAt: DateTime.now(),
  );

  // Use debugPrint instead of print for test code
  debugPrint('User: ${user.username}');
}
