import 'package:cloudflare_mobile/auth/domain/cf_credential.dart';
import 'package:cloudflare_mobile/core/net/interceptors/auth_interceptor.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

class _Source implements CredentialSource {
  _Source(this.current);

  @override
  final CfCredential? current;
}

void main() {
  group('global key (超级令牌) auth', () {
    const credential = GlobalKeyCredential(
      id: '1',
      label: 'me',
      email: 'me@example.com',
      apiKey: 'global-key-value',
    );

    test('headers carry X-Auth-Email and X-Auth-Key, no Authorization', () {
      expect(credential.authHeaders, {
        'X-Auth-Email': 'me@example.com',
        'X-Auth-Key': 'global-key-value',
      });
      expect(credential.authHeaders.containsKey('Authorization'), isFalse);
    });

    test('interceptor attaches exactly those headers to a request', () {
      final options = RequestOptions(path: 'user');
      AuthInterceptor(
        _Source(credential),
      ).onRequest(options, RequestInterceptorHandler());
      expect(options.headers['X-Auth-Email'], 'me@example.com');
      expect(options.headers['X-Auth-Key'], 'global-key-value');
      expect(options.headers.containsKey('Authorization'), isFalse);
    });

    test('verify does not use the Bearer-only tokens/verify endpoint', () {
      // user/tokens/verify answers a global key with
      // `Missing "Authorization" header` — the exact login failure this
      // guards against.
      expect(credential.verifyPath, 'user');
    });
  });

  group('api token auth', () {
    const credential = ApiTokenCredential(
      id: '2',
      label: 'me',
      token: 'token-value',
    );

    test('headers carry Bearer and no X-Auth pair', () {
      expect(credential.authHeaders, {'Authorization': 'Bearer token-value'});
      expect(credential.verifyPath, 'user/tokens/verify');
    });
  });
}
