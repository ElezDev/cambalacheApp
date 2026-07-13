import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/app_toast.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/buttons/app_buttons.dart';
import '../../widgets/inputs/app_text_field.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLogin = true;

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  final _cityController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();

    final success = _isLogin
        ? await auth.login(
            _emailController.text.trim(),
            _passwordController.text,
          )
        : await auth.register(
            name: _nameController.text.trim(),
            email: _emailController.text.trim(),
            password: _passwordController.text,
            passwordConfirmation: _confirmController.text,
            city: _cityController.text.trim().isEmpty
                ? null
                : _cityController.text.trim(),
          );

    if (!mounted) return;
    if (success) {
      context.go('/home');
    } else if (auth.error != null) {
      AppToast.error(context, auth.error!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 40),
                Text(
                  _isLogin ? 'Bienvenido\nde vuelta' : 'Únete a la\ncomunidad',
                  style: Theme.of(context).textTheme.displayMedium,
                ),
                const SizedBox(height: 12),
                Text(
                  _isLogin
                      ? 'Inicia sesión para continuar intercambiando'
                      : 'Crea tu cuenta y empieza a truequear',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 48),
                if (!_isLogin) ...[
                  AppTextField(
                    label: 'Nombre',
                    controller: _nameController,
                    hint: 'Tu nombre',
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Requerido' : null,
                  ),
                  const SizedBox(height: 24),
                ],
                AppTextField(
                  label: 'Correo electrónico',
                  controller: _emailController,
                  hint: 'tu@email.com',
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) =>
                      v == null || !v.contains('@') ? 'Email inválido' : null,
                ),
                const SizedBox(height: 24),
                AppTextField(
                  label: 'Contraseña',
                  controller: _passwordController,
                  obscureText: true,
                  validator: (v) =>
                      v == null || v.length < 6 ? 'Mínimo 6 caracteres' : null,
                ),
                if (!_isLogin) ...[
                  const SizedBox(height: 24),
                  AppTextField(
                    label: 'Confirmar contraseña',
                    controller: _confirmController,
                    obscureText: true,
                    validator: (v) => v != _passwordController.text
                        ? 'No coinciden'
                        : null,
                  ),
                  const SizedBox(height: 24),
                  AppTextField(
                    label: 'Ciudad (opcional)',
                    controller: _cityController,
                    hint: 'Ej. Ciudad de México',
                  ),
                ],
                const SizedBox(height: 40),
                PrimaryButton(
                  label: _isLogin ? 'Iniciar sesión' : 'Crear cuenta',
                  isLoading: auth.isLoading,
                  onPressed: _submit,
                ),
                const SizedBox(height: 20),
                Center(
                  child: GestureDetector(
                    onTap: () => setState(() => _isLogin = !_isLogin),
                    child: Text.rich(
                      TextSpan(
                        text: _isLogin
                            ? '¿No tienes cuenta? '
                            : '¿Ya tienes cuenta? ',
                        style: Theme.of(context).textTheme.bodyMedium,
                        children: [
                          TextSpan(
                            text: _isLogin ? 'Regístrate' : 'Inicia sesión',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: AppColors.forestDeep,
                                  fontWeight: FontWeight.w600,
                                  decoration: TextDecoration.underline,
                                  decorationColor: AppColors.forestDeep,
                                ),
                          ),
                        ],
                      ),
                    ),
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
