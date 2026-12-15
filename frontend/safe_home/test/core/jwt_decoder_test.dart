import 'package:flutter_test/flutter_test.dart';
import 'package:safe_home/core/utils/jwt_decoder.dart';

import '../helpers/auth_fakes.dart';

void main() {
  final now = DateTime.utc(2026, 12, 15, 12);

  test('lit la date d\'expiration', () {
    final exp = DateTime.utc(2026, 12, 16);
    expect(JwtDecoder.expiry(fakeJwt(expiresAt: exp)), exp);
  });

  test('jeton valide non expiré', () {
    final token = fakeJwt(expiresAt: now.add(const Duration(hours: 1)));
    expect(JwtDecoder.isExpired(token, now: now), isFalse);
  });

  test('jeton expiré, ou expirant dans la marge de 30 s', () {
    expect(
      JwtDecoder.isExpired(
        fakeJwt(expiresAt: now.subtract(const Duration(minutes: 1))),
        now: now,
      ),
      isTrue,
    );
    expect(
      JwtDecoder.isExpired(
        fakeJwt(expiresAt: now.add(const Duration(seconds: 10))),
        now: now,
      ),
      isTrue,
    );
  });

  test('jeton illisible considéré comme expiré', () {
    expect(JwtDecoder.isExpired('pas-un-jwt', now: now), isTrue);
    expect(JwtDecoder.isExpired('a.%%%.c', now: now), isTrue);
  });
}
