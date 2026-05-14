import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'ui/screens/splash_screen.dart';
import 'ui/screens/main_menu_screen.dart';
import 'ui/screens/mode_select_screen.dart';
import 'ui/screens/shop_screen.dart';
import 'ui/screens/party_screen.dart';
import 'ui/screens/party_lobby_screen.dart';
import 'ui/screens/settings_screen.dart';
import 'ui/screens/profile_screen.dart';
import 'ui/screens/daily_reward_screen.dart';
import 'ui/screens/game_screen.dart';
import 'data/repositories/settings_repo.dart';
import 'data/repositories/skin_repo.dart';
import 'data/repositories/profile_repo.dart';
import 'game/services/progression_service.dart';
import 'game/audio/audio_manager.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Force landscape orientation
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  
  // Fullscreen mode
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  await Hive.initFlutter();
  
  final prefs = await SharedPreferences.getInstance();
  
  final profileRepo = ProfileRepository();
  await profileRepo.init();
  
  final audioManager = AudioManager();
  await audioManager.init();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SettingsRepository(prefs)),
        Provider<SkinRepo>(create: (_) => SkinRepo(prefs)),
        Provider<ProfileRepository>.value(value: profileRepo),
        ChangeNotifierProvider(create: (_) => ProgressionService(profileRepo)),
        Provider<AudioManager>.value(value: audioManager),
      ],
      child: const AgarIoApp(),
    ),
  );
}

final GoRouter _router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/menu',
      builder: (context, state) => const MainMenuScreen(),
    ),
    GoRoute(
      path: '/modes',
      builder: (context, state) => const ModeSelectScreen(),
    ),
    GoRoute(
      path: '/skins',
      builder: (context, state) => const ShopScreen(),
    ),
    GoRoute(
      path: '/party',
      builder: (context, state) => const PartyScreen(),
      routes: [
        GoRoute(
          path: 'lobby',
          builder: (context, state) {
            final extra = state.extra as Map<String, dynamic>;
            return PartyLobbyScreen(
              code: extra['code'] as String,
              isHost: extra['isHost'] as bool,
            );
          },
        ),
      ],
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const SettingsScreen(),
    ),
    GoRoute(
      path: '/profile',
      builder: (context, state) => const ProfileScreen(),
    ),
    GoRoute(
      path: '/rewards',
      builder: (context, state) => const DailyRewardScreen(),
    ),
    GoRoute(
      path: '/game',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>;
        return GameScreen(
          mode: extra['mode'] as String,
          isOnline: extra['isOnline'] as bool,
        );
      },
    ),
  ],
);

class AgarIoApp extends StatefulWidget {
  const AgarIoApp({super.key});

  @override
  State<AgarIoApp> createState() => _AgarIoAppState();
}

class _AgarIoAppState extends State<AgarIoApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final audio = Provider.of<AudioManager>(context, listen: false);
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      audio.stopMusic();
    } else if (state == AppLifecycleState.resumed) {
      // Typically resume menu music or check if in-game
      audio.startMenuMusic();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Agar.io Clone',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.blue,
        useMaterial3: true,
        textTheme: Theme.of(context).textTheme.apply(
          bodyColor: Colors.white,
          displayColor: Colors.white,
        ),
      ),
      routerConfig: _router,
    );
  }
}
