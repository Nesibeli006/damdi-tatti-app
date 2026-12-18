
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isRegister = true;
  bool _loading = false;
  bool _obscurePassword = true;

  String _phoneToEmail(String digits) {
    // Сохраняем совместимость с аккаунтами,
    // созданными с полным номером +7.
    return '7$digits@damditatti.kz';
  }

  Future<void> _submit() async {
    final name = _nameController.text.trim();
    final digits = _phoneController.text.replaceAll(RegExp(r'\D'), '');
    final password = _passwordController.text;

    if (digits.length != 10) {
      _message('Введите 10 цифр номера телефона');
      return;
    }

    if (_isRegister && name.isEmpty) {
      _message('Введите ваше имя');
      return;
    }

    if (password.isEmpty) {
      _message('Введите пароль');
      return;
    }

    if (password.length < 6) {
      _message('Пароль должен содержать минимум 6 символов');
      return;
    }

    setState(() => _loading = true);

    try {
      final auth = Supabase.instance.client.auth;
      final email = _phoneToEmail(digits);
      final fullPhone = '+7$digits';

      if (_isRegister) {
        final response = await auth.signUp(
          email: email,
          password: password,
          data: {
            'name': name,
            'full_name': name,
            'phone': fullPhone,
          },
        );

        if (response.session == null && mounted) {
          _message(
            'Регистрация создана. Проверьте настройки подтверждения Email в Supabase.',
          );
        }
      } else {
        await auth.signInWithPassword(
          email: email,
          password: password,
        );
      }
    } on AuthException catch (error) {
      _message(error.message);
    } catch (error) {
      _message('Не удалось выполнить операцию: $error');
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  void _message(String text) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Icon(
                  Icons.restaurant,
                  size: 65,
                  color: colors.primary,
                ),
                const SizedBox(height: 16),

                Text(
                  'DAMDI TATTI',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: colors.primary,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  _isRegister ? 'Создать аккаунт' : 'С возвращением!',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 28),

                if (_isRegister) ...[
                  TextField(
                    controller: _nameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Ваше имя',
                      prefixIcon: Icon(Icons.person_outline),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                TextField(
                  controller: _phoneController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(10),
                  ],
                  decoration: const InputDecoration(
                    labelText: 'Номер телефона',
                    prefixText: '+7 ',
                    prefixIcon: Icon(Icons.phone_outlined),
                    counterText: '',
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 16),

                TextField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    labelText: 'Пароль',
                    prefixIcon: const Icon(Icons.lock_outline),
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() {
                          _obscurePassword = !_obscurePassword;
                        });
                      },
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility
                            : Icons.visibility_off,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _loading ? null : _submit,
                    child: _loading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          )
                        : Text(
                            _isRegister
                                ? 'Зарегистрироваться'
                                : 'Войти',
                          ),
                  ),
                ),

                TextButton(
                  onPressed: _loading
                      ? null
                      : () {
                          setState(() {
                            _isRegister = !_isRegister;
                          });
                        },
                  child: Text(
                    _isRegister
                        ? 'Уже есть аккаунт? Войти'
                        : 'Нет аккаунта? Зарегистрироваться',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
