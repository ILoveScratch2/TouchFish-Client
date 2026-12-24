import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:touchfish_client/services/auth_state.dart';
import 'package:touchfish_client/services/inline_reply_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('legacy uid/password credentials are no longer accepted', () async {
    SharedPreferences.setMockInitialValues({
      'auth_uid': 7,
      'auth_username': 'alice',
      'auth_password': 'plain-pw',
    });

    // 仅存旧版密码、没有 access token 时不再视为可用凭据
    final credentials = await InlineReplyService.resolveCredentials();

    expect(credentials, isNull);
    expect(AuthState.instance.rememberedUid, 7);
    expect(AuthState.instance.token, isNull);
  });

  test('background isolate resolves persisted access token', () async {
    SharedPreferences.setMockInitialValues({
      'auth_uid': 7,
      'auth_username': 'alice',
      'auth_token': 'jwt-token',
      'auth_refresh_token': 'refresh-token',
      'auth_token_expires_at': 1900000000,
    });
    await AuthState.instance.init();

    final credentials = await InlineReplyService.resolveCredentials();

    expect(credentials, isNotNull);
    expect(credentials!.uid, 7);
    expect(credentials.token, 'jwt-token');
  });
}
