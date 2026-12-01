import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:flutter/material.dart';
import 'api_service.dart';
import 'screens/login_screen.dart';
import 'screens/shell.dart';
import 'state.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const SmartLabApp());
}

class SmartLabApp extends StatefulWidget {
  const SmartLabApp({super.key});
  @override
  State<SmartLabApp> createState() => _SmartLabAppState();
}

class _SmartLabAppState extends State<SmartLabApp> {
  final AppState _state = AppState(ApiService());

  @override
  void initState() {
    super.initState();
    _state.boot();
  }

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AppScope(
        state: _state,
        child: MaterialApp(
          title: 'Smart Lab TIK',
          navigatorKey: _state.navKey,
          debugShowCheckedModeBanner: false,
          theme: buildTheme(),
          home: const _Root(),
        ),
      );
}

class _Root extends StatelessWidget {
  const _Root();
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    if (s.booting) {
      return Scaffold(
        backgroundColor: AppColors.purple,
        body: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Image.asset('assets/images/logo.png', width: 96, height: 96),
            ),
            const SizedBox(height: 24),
            const CircularProgressIndicator(color: Colors.white),
          ]),
        ),
      );
    }
    return s.user == null ? const LoginScreen() : const Shell();
  }
}
