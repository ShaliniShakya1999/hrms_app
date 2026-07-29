import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/api_client.dart';
import 'core/app_config.dart';
import 'core/app_theme.dart';
import 'data/hrms_repository.dart';
import 'features/home/home_shell.dart';
import 'state/session.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const HRMSApp());
}

class HRMSApp extends StatelessWidget {
  const HRMSApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider(create: (_) => ApiClient()),
        ProxyProvider<ApiClient, HrmsRepository>(
          update: (_, api, previous) => previous ?? HrmsRepository(api),
        ),
        ChangeNotifierProvider(
          create: (context) => Session(repository: context.read<HrmsRepository>()),
        ),
      ],
      child: _Bootstrapper(
        child: MaterialApp(
          title: AppConfig.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.dark,
          darkTheme: AppTheme.dark,
          home: const AppRoot(),
        ),
      ),
    );
  }
}

/// Applies the dark theme and restores any persisted session on first frame.
class _Bootstrapper extends StatefulWidget {
  const _Bootstrapper({required this.child});

  final Widget child;

  @override
  State<_Bootstrapper> createState() => _BootstrapperState();
}

class _BootstrapperState extends State<_Bootstrapper> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<Session>().bootstrap();
    });
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
