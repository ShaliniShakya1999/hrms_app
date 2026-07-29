import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:hrms_mobile/core/api_client.dart';
import 'package:hrms_mobile/core/app_theme.dart';
import 'package:hrms_mobile/data/hrms_repository.dart';
import 'package:hrms_mobile/features/auth/login_screen.dart';
import 'package:hrms_mobile/state/session.dart';

void main() {
  testWidgets('Login screen renders the HRMS brand', (WidgetTester tester) async {
    final api = ApiClient();
    final repository = HrmsRepository(api);
    final session = Session(repository: repository);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider.value(value: api),
          Provider.value(value: repository),
          ChangeNotifierProvider.value(value: session),
        ],
        child: MaterialApp(
          theme: AppTheme.dark,
          home: const LoginScreen(),
        ),
      ),
    );

    expect(find.text('HRMS Enterprise'), findsOneWidget);
    expect(find.text('SIGN IN TO WORKSPACE'), findsOneWidget);
    expect(find.text('Preview UI with sample data'), findsOneWidget);
  });
}
