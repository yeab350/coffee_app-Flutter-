import 'package:coffee_app/main.dart';
import 'package:coffee_app/services/api_service.dart';
import 'package:coffee_app/services/token_storage.dart';
import 'package:flutter_test/flutter_test.dart';

class _MemoryTokenStorage implements TokenStorage {
  String? _token;

  @override
  Future<String?> readToken() async => _token;

  @override
  Future<void> writeToken(String token) async {
    _token = token;
  }

  @override
  Future<void> deleteToken() async {
    _token = null;
  }
}

void main() {
  testWidgets('Shows login screen when logged out', (WidgetTester tester) async {
    final api = ApiService(tokenStorage: _MemoryTokenStorage());
    await tester.pumpWidget(CoffeeApp(api: api, enableVideoBackground: false));
    await tester.pumpAndSettle();
    expect(find.text('Sign in'), findsOneWidget);
  });
}
