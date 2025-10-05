import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:go_router/go_router.dart';

import '../../../widgets/app_text_field.dart';
import '../../../widgets/form_input.dart';
import '../../../widgets/primary_button.dart';
import '../../../widgets/secondary_scaffold.dart';

final registerProvider = AsyncNotifierProvider<RegisterViewModel, void>(
  RegisterViewModel.new,
);

class RegisterViewModel extends AsyncNotifier<void> {
  @override
  Future<void> build() async {
    // No initial registration logic
    return;
  }

  Future<void> register({
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    state = const AsyncLoading();
    try {
      // Simulate network call (replace with real registration logic)
      // For example, call your AuthRepository or API here:
      // await ref.read(authRepositoryProvider).register(email, password);

      // Here is a mock success response:
      await Future.delayed(const Duration(seconds: 1));
      state = const AsyncData(null);
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }
}

class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _loading = false;
  String? _errorMessage;

  Future<void> _onRegister() async {
    if (!_formKey.currentState!.validate()) return;
    if (_passwordController.text != _confirmPasswordController.text) {
      setState(() {
        _errorMessage = 'Mật khẩu và xác nhận không khớp';
      });
      return;
    }
    setState(() {
      _loading = true;
      _errorMessage = null;
    });
    try {
      await ref
          .read(registerProvider.notifier)
          .register(
            email: _emailController.text.trim(),
            password: _passwordController.text.trim(),
            confirmPassword: _confirmPasswordController.text.trim(),
          );
      // TODO: Handle registration result (success/failure)
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SecondaryScaffold(
      title: 'Đăng ký tài khoản',
      onBack: () => context.pop(),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FormInput(
                title: 'Email',
                input: appOutlinedTextField(
                  controller: _emailController,
                  hintText: 'Email',
                  validator: (v) =>
                      (v == null || v.isEmpty) ? 'Vui lòng nhập email' : null,
                ),
              ),
              const SizedBox(height: 16),
              FormInput(
                title: 'Mật khẩu',
                input: appOutlinedTextField(
                  controller: _passwordController,
                  hintText: 'Mật khẩu',
                  obscureText: true,
                  validator: (v) => (v == null || v.isEmpty)
                      ? 'Vui lòng nhập mật khẩu'
                      : null,
                ),
              ),
              const SizedBox(height: 16),
              FormInput(
                title: 'Xác nhận mật khẩu',
                input: appOutlinedTextField(
                  controller: _confirmPasswordController,
                  hintText: 'Xác nhận mật khẩu',
                  obscureText: true,
                  validator: (v) => (v == null || v.isEmpty)
                      ? 'Vui lòng xác nhận mật khẩu'
                      : null,
                ),
                errorMessage: _errorMessage,
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                label: 'Đăng ký',
                loading: _loading,
                onPressed: _onRegister,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
