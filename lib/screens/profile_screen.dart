
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../providers/theme_provider.dart';
import 'order_history_screen.dart';
import 'auth_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();
    final user = Supabase.instance.client.auth.currentUser;

    final isDark = theme.isDarkMode;
    final colors = Theme.of(context).colorScheme;
    final name = user?.userMetadata?['name']?.toString() ?? 'Пользователь';
    final phone = user?.phone ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Профиль',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 20),

          CircleAvatar(
            radius: 45,
            backgroundColor: const Color(0xFF34513B),
            child: const Icon(
              Icons.person,
              size: 48,
              color: Colors.white,
            ),
          ),

          const SizedBox(height: 16),

          Text(
            'Добро пожаловать, $name!',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            phone.isNotEmpty ? phone : 'DAMDI TATTI',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colors.onSurface.withValues(alpha: 0.6),
            ),
          ),

          const SizedBox(height: 30),

          Card(
            color: Theme.of(context).cardColor,
            child: ListTile(
              leading: const Icon(Icons.receipt_long_outlined),
              title: const Text('История заказов'),
              subtitle: const Text('Посмотреть мои предыдущие заказы'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const OrderHistoryScreen(),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 12),

          Card(
            color: Theme.of(context).cardColor,
            child: SwitchListTile(
              secondary: Icon(
                isDark ? Icons.dark_mode : Icons.light_mode,
              ),
              title: const Text('Тёмная тема'),
              subtitle: Text(
                isDark ? 'Включена' : 'Выключена',
              ),
              value: isDark,
              activeThumbColor: const Color(0xFF34513B),
              onChanged: theme.toggleTheme,
            ),
          ),

          const SizedBox(height: 12),

          Card(
            color: Theme.of(context).cardColor,
            child: const ListTile(
              leading: Icon(Icons.restaurant_menu),
              title: Text('О приложении'),
              subtitle: Text(
                'Damdi Tatti — вкус, который объединяет',
              ),
            ),
          ),

          const SizedBox(height: 12),

          Card(
            color: Theme.of(context).cardColor,
            child: ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text(
                'Выйти из аккаунта',
                style: TextStyle(color: Colors.red),
              ),
              onTap: () async {
                await Supabase.instance.client.auth.signOut();

                if (!context.mounted) return;

                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const AuthScreen(),
                  ),
                  (route) => false,
                );
              },
            ),
          ),

          const SizedBox(height: 30),

          Center(
            child: Text(
              'Damdi Tatti © 2026',
              style: TextStyle(
                color: colors.onSurface.withValues(alpha: 0.5),
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
