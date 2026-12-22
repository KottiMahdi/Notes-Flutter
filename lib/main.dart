import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart'
    show FlutterQuillLocalizations;

import 'controllers/auth_controller.dart';
import 'firebase_options.dart';
import 'core/error/app_logger.dart';
import 'core/error/failures.dart';
import 'core/error/global_error_handler.dart';
import 'core/utils/app_error_messages.dart';
import 'core/widgets/theme_mode_scope.dart';
import 'services/onboarding_preferences_service.dart';
import 'services/theme_preferences_service.dart';
import 'views/auth/forgot_password_view.dart';
import 'views/auth/login_view.dart';
import 'views/auth/register_view.dart';
import 'views/categories/add_category_view.dart';
import 'views/home/home_view.dart';
import 'views/notes/note_list_view.dart';
import 'views/onboarding/onboarding_view.dart';
import 'views/settings/settings_view.dart';
import 'views/widgets/app_bottom_nav.dart';

void main() {
  runGuarded(() {
    WidgetsFlutterBinding.ensureInitialized();
    runApp(const MyApp());
  });
}

class MyApp extends StatefulWidget {
  final Future<FirebaseApp> Function()? firebaseInitializer;
  final FirebaseAuth? auth;
  final ThemePreferencesService? themePreferencesService;
  final OnboardingPreferencesService? onboardingPreferencesService;

  const MyApp({
    super.key,
    this.firebaseInitializer,
    this.auth,
    this.themePreferencesService,
    this.onboardingPreferencesService,
  });

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final ThemePreferencesService _themePreferencesService =
      widget.themePreferencesService ?? ThemePreferencesService();
  final ValueNotifier<ThemeMode> _themeMode =
      ValueNotifier<ThemeMode>(ThemeMode.system);

  @override
  void initState() {
    super.initState();
    _restoreThemeMode();
    _themeMode.addListener(_persistThemeMode);
  }

  Future<void> _restoreThemeMode() async {
    final mode = await _themePreferencesService.loadThemeMode();
    if (!mounted) return;
    _themeMode.value = mode;
  }

  Future<void> _persistThemeMode() async {
    try {
      await _themePreferencesService.saveThemeMode(_themeMode.value);
    } on Failure catch (failure) {
      AppLogger.error('Theme not persisted',
          error: failure.cause, stackTrace: failure.stackTrace, name: 'cache');
    }
  }

  @override
  void dispose() {
    _themeMode.removeListener(_persistThemeMode);
    _themeMode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: _themeMode,
      builder: (context, mode, child) => ThemeModeScope(
        notifier: _themeMode,
        child: MaterialApp(
          title: 'NoteNest',
          themeMode: mode,
          localizationsDelegates: const [
            FlutterQuillLocalizations.delegate,
          ],
          supportedLocales: FlutterQuillLocalizations.supportedLocales,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.orange),
            scaffoldBackgroundColor: Colors.white,
            appBarTheme: const AppBarTheme(
              backgroundColor: Colors.white,
              foregroundColor: Colors.orange,
              titleTextStyle: TextStyle(
                color: Colors.orange,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          darkTheme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.orange,
              brightness: Brightness.dark,
            ),
            scaffoldBackgroundColor: const Color(0xFF121212),
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFF1E1E1E),
              foregroundColor: Colors.orange,
              titleTextStyle: TextStyle(
                color: Colors.orange,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          debugShowCheckedModeBanner: false,
          home: _AppBootstrap(
            firebaseInitializer: widget.firebaseInitializer,
            auth: widget.auth,
            onboardingPreferencesService: widget.onboardingPreferencesService,
          ),
          routes: {
            'homepage': (context) => const HomeView(),
            'settings': (context) => SettingsView(
                  onTabSelected: (settingsContext, selectedTab) {
                    switch (selectedTab) {
                      case AppNavTab.categories:
                        Navigator.of(settingsContext).pushNamedAndRemoveUntil(
                          'homepage',
                          (route) => false,
                        );
                        break;
                      case AppNavTab.notes:
                        Navigator.of(settingsContext).pushReplacement(
                          MaterialPageRoute(
                            builder: (context) => const NoteListView(),
                          ),
                        );
                        break;
                      case AppNavTab.settings:
                        break;
                    }
                  },
                ),
            'addCategory': (context) => const AddCategoryView(),
            'registre': (context) => const RegisterView(),
            'login': (context) => const LoginView(),
            'forgotPWD': (context) => const ForgotPasswordView(),
          },
        ),
      ),
    );
  }
}

class _AppBootstrap extends StatefulWidget {
  final Future<FirebaseApp> Function()? firebaseInitializer;
  final FirebaseAuth? auth;
  final OnboardingPreferencesService? onboardingPreferencesService;

  const _AppBootstrap({
    this.firebaseInitializer,
    this.auth,
    this.onboardingPreferencesService,
  });

  @override
  State<_AppBootstrap> createState() => _AppBootstrapState();
}

class _AppBootstrapState extends State<_AppBootstrap> {
  late Future<FirebaseApp> _firebaseInitialization;
  late Future<bool> _onboardingStatus;
  late final OnboardingPreferencesService _onboardingPreferencesService =
      widget.onboardingPreferencesService ?? OnboardingPreferencesService();

  @override
  void initState() {
    super.initState();
    _firebaseInitialization = _initializeFirebase();
    _onboardingStatus = _onboardingPreferencesService.hasCompletedOnboarding();
  }

  Future<FirebaseApp> _initializeFirebase() {
    final initializer = widget.firebaseInitializer;
    if (initializer != null) {
      return initializer();
    }

    return Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }

  void _retry() {
    setState(() {
      _firebaseInitialization = _initializeFirebase();
    });
  }

  Future<void> _completeOnboarding() async {
    await _onboardingPreferencesService.completeOnboarding();
    if (!mounted) return;
    setState(() {
      _onboardingStatus = Future<bool>.value(true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _onboardingStatus,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const _LoadingScaffold(message: 'Preparing app...');
        }

        if (snapshot.data == false) {
          return OnboardingView(onComplete: _completeOnboarding);
        }

        return _buildFirebaseFlow();
      },
    );
  }

  Widget _buildFirebaseFlow() {
    return FutureBuilder<FirebaseApp>(
      future: _firebaseInitialization,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const _LoadingScaffold(message: 'Starting app...');
        }

        if (snapshot.hasError) {
          return _ErrorScaffold(
            title: 'App failed to start',
            message: AppErrorMessages.fromException(
              snapshot.error,
              fallback:
                  'Could not start the app. Check your connection and try again.',
            ),
            onRetry: _retry,
          );
        }

        return _AuthGate(
          authController: AuthController(auth: widget.auth),
        );
      },
    );
  }
}

class _AuthGate extends StatelessWidget {
  final AuthController authController;

  const _AuthGate({required this.authController});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: authController.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const _LoadingScaffold(message: 'Checking session...');
        }

        if (snapshot.hasError) {
          return _ErrorScaffold(
            title: 'Session error',
            message: AppErrorMessages.fromException(
              snapshot.error,
              fallback: 'Could not check your session. Please restart the app.',
            ),
          );
        }

        final user = snapshot.data;
        if (user == null) {
          return const LoginView();
        }

        return _VerifiedSession(authController: authController, user: user);
      },
    );
  }
}

class _VerifiedSession extends StatefulWidget {
  final AuthController authController;
  final User user;

  const _VerifiedSession({
    required this.authController,
    required this.user,
  });

  @override
  State<_VerifiedSession> createState() => _VerifiedSessionState();
}

class _VerifiedSessionState extends State<_VerifiedSession> {
  late Future<bool> _verifiedSessionCheck;

  @override
  void initState() {
    super.initState();
    _verifiedSessionCheck = _checkSession();
  }

  @override
  void didUpdateWidget(covariant _VerifiedSession oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.user.uid != widget.user.uid) {
      _verifiedSessionCheck = _checkSession();
    }
  }

  Future<bool> _checkSession() async {
    return widget.authController.restoreVerifiedSession(widget.user);
  }

  void _retry() {
    setState(() {
      _verifiedSessionCheck = _checkSession();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _verifiedSessionCheck,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const _LoadingScaffold(message: 'Restoring session...');
        }

        if (snapshot.hasError) {
          return _ErrorScaffold(
            title: 'Session error',
            message: AppErrorMessages.fromException(
              snapshot.error,
              fallback:
                  'Could not restore your session. Check your connection and try again.',
            ),
            onRetry: _retry,
          );
        }

        return snapshot.data == true ? const HomeView() : const LoginView();
      },
    );
  }
}

class _LoadingScaffold extends StatelessWidget {
  final String message;

  const _LoadingScaffold({required this.message});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(message),
          ],
        ),
      ),
    );
  }
}

class _ErrorScaffold extends StatelessWidget {
  final String title;
  final String message;
  final VoidCallback? onRetry;

  const _ErrorScaffold({
    required this.title,
    required this.message,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline, color: Colors.red.shade700, size: 48),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(message, textAlign: TextAlign.center),
              if (onRetry != null) ...[
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: onRetry,
                  child: const Text('Try again'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
