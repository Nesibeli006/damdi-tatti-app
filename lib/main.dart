
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'screens/home_screen.dart';
import 'screens/cart_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/auth_screen.dart';

import 'providers/cart_provider.dart';
import 'providers/theme_provider.dart';

// Защищённое хранение Supabase-сессии
class SupabaseSecureStorage extends LocalStorage {
  final FlutterSecureStorage storage =
      const FlutterSecureStorage();

  @override
  Future<void> initialize() async {}

  @override
  Future<String?> accessToken() async {
    return storage.read(key: supabasePersistSessionKey);
  }

  @override
  Future<bool> hasAccessToken() async {
    return storage.containsKey(key: supabasePersistSessionKey);
  }

  @override
  Future<void> persistSession(String persistSessionString) async {
    await storage.write(
      key: supabasePersistSessionKey,
      value: persistSessionString,
    );
  }

  @override
  Future<void> removePersistedSession() async {
    await storage.delete(key: supabasePersistSessionKey);
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://kxcgsevpbpstttnufexn.supabase.co',
    publishableKey:
        'sb_publishable_eENH1VBV_PFkVvRtbz2TSA_rXF54RG2',
    authOptions: FlutterAuthClientOptions(
      localStorage: SupabaseSecureStorage(),
    ),
  );

  final cartProvider = CartProvider();
  await cartProvider.loadCart();

  final themeProvider = ThemeProvider();
  await themeProvider.loadTheme();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: cartProvider),
        ChangeNotifierProvider.value(value: themeProvider),
      ],
      child: const DamdiTattiApp(),
    ),
  );
}

// Главное приложение
class DamdiTattiApp extends StatelessWidget {
  const DamdiTattiApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Damdi Tatti',
      themeMode: themeProvider.themeMode,

      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: const Color(0xFFF8F6F0),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF34513B),
          brightness: Brightness.light,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF8F6F0),
          foregroundColor: Color(0xFF263D2D),
          elevation: 0,
        ),
      ),

      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF789B7D),
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF151A16),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF151A16),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
      ),

      home: const AuthGate(),
    );
  }
}

// Проверка авторизации
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Supabase.instance.client.auth;

    return StreamBuilder<AuthState>(
      stream: auth.onAuthStateChange,
      builder: (context, snapshot) {
        final session =
            snapshot.data?.session ?? auth.currentSession;

        if (session != null) {
          return const MainNavigation();
        }

        return const AuthScreen();
      },
    );
  }
}

// Основная навигация
class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final cartCount =
        context.watch<CartProvider>().totalItems;

    final isDark =
        Theme.of(context).brightness == Brightness.dark;

    final screens = [
      const HomeScreen(),
      const CartScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: screens,
      ),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF789B7D),
        unselectedItemColor: Colors.grey,
        backgroundColor:
            isDark ? const Color(0xFF202720) : Colors.white,

        items: [
          const BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: 'Главная',
          ),

          BottomNavigationBarItem(
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(Icons.shopping_bag_outlined),

                if (cartCount > 0)
                  Positioned(
                    right: -9,
                    top: -7,
                    child: CircleAvatar(
                      radius: 9,
                      backgroundColor: Colors.red,
                      child: Text(
                        '$cartCount',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            label: 'Корзина',
          ),

          const BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Профиль',
          ),
        ],
      ),
    );
  }
}
