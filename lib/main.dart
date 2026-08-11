import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'constants.dart';
import 'services/api_service.dart';
import 'services/global_message_listener.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/signup_screen.dart';
import 'screens/main/main_shell.dart';
import 'screens/profile/edit_profile_screen.dart';
import 'screens/requests/my_requests_screen.dart';
import 'screens/splash/splash_screen.dart';
import 'screens/welcome/welcome_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final envFile = await _findEnvFile();
  if (envFile != null) {
    final contents = await envFile.readAsString();
    dotenv.testLoad(fileInput: contents);
    debugPrint('Loaded .env from ${envFile.path}');
  } else {
    await dotenv.load(isOptional: true);
    debugPrint('No .env file found; using environment defaults.');
  }

  await ApiService.restoreAuthSession();
  runApp(const AppRoot());
}

Future<File?> _findEnvFile() async {
  const maxDepth = 5;
  var dir = Directory.current;

  for (var i = 0; i <= maxDepth; i++) {
    final candidate = File('${dir.path}${Platform.pathSeparator}.env');
    if (await candidate.exists()) {
      return candidate;
    }
    if (dir.parent.path == dir.path) {
      break;
    }
    dir = dir.parent;
  }

  return null;
}

class AppRoot extends StatefulWidget {
  const AppRoot({super.key});

  @override
  State<AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<AppRoot> with WidgetsBindingObserver {
  final GlobalMessageListener _globalMessageListener = GlobalMessageListener();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _globalMessageListener.initialize();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _globalMessageListener.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) {
      _globalMessageListener.onAppResume();
    }
  }

  @override
  Widget build(BuildContext context) {
    return const MyApp();
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SkillLink',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: AppColors.bgPrimary,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.accentPrimary,
          surface: AppColors.surfacePrimary,
          secondary: AppColors.accentPrimary,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.surfacePrimary,
          foregroundColor: AppColors.textPrimary,
        ),
      ),
      routes: {
        '/splash': (context) => const SplashScreen(),
        '/welcome': (context) => const WelcomeScreen(),
        '/login': (context) => const LoginScreen(),
        '/signup': (context) => const SignupScreen(),
        '/home': (context) => const MainShell(initialIndex: 0),
        '/nearby': (context) => const MainShell(initialIndex: 1),
        '/post': (context) => const MainShell(initialIndex: 2),
        '/messages': (context) => const MainShell(initialIndex: 3),
        '/profile': (context) => const MainShell(initialIndex: 4),
        '/edit-profile': (context) => const EditProfileScreen(),
        '/my-requests': (context) => const MyRequestsScreen(),
      },
      home: const SplashScreen(nextRoute: '/welcome'),
    );
  }
}
