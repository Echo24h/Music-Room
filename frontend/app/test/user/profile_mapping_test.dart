import 'package:flutter_test/flutter_test.dart';

import 'package:app/core/mapping/user.mapping.dart';
import 'package:app/core/models/user/profile_update.dart';

void main() {
  test('absent fields map to "" (unchanged) and the birth date to YYYY-MM-DD', () {
    final request = ProfileUpdate(firstName: 'Ada', birthDate: DateTime(1990, 3, 7, 15, 30))
        .toRequest('u-1');

    expect(request.userPublicId, 'u-1');
    expect(request.firstName, 'Ada');
    expect(request.birthDate, '1990-03-07');
    expect(request.lastName, '');
    expect(request.countryCode, '');
    expect(request.hasUserId(), isFalse); // stamped by the server interceptor
  });
}
