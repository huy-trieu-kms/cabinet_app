import 'package:cabinet_app/core/constants/string.dart';
import 'package:cabinet_app/core/constants/router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/storage/secure_storage_provider.dart';
import '../../../widgets/app_text_field.dart';
import '../../../widgets/form_input.dart' show FormInput;
import '../../../widgets/primary_button.dart';
import '../providers/auth_provider.dart';
import '../../../widgets/platform_dialog.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  Future<void> showChangePasswordDialog(BuildContext context) async {
    await AppDialog.show(
      context: context,
      title: AppStrings.changePasswordTitle,
      content: AppStrings.firstLoginChangePassword,
      onOk: () => context.push(RouteString.getOtpChangePassword),
      onCancel: () {},
      okText: AppStrings.ok,
      cancelText: AppStrings.cancel,
    );
  }

  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _loading = false;
  String? _errorMessage;
  bool _rememberMe = false;

  @override
  void initState() {
    super.initState();
    restoreSavedLogin();
  }

  Future<void> restoreSavedLogin() async {
    final secureStorage = ref.read(secureStorageProvider);
    final result = await ref
        .read(authControllerProvider.notifier)
        .restoreSavedLogin(secureStorage);
    if (result != null) {
      setState(() {
        _emailController.text = result['email'] as String;
        _passwordController.text = result['password'] as String;
        _rememberMe = result['rememberMe'] as bool;
      });
    }
  }

  Future<void> submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _loading = true;
      _errorMessage = null;
    });

    final secureStorage = ref.read(secureStorageProvider);
    final (error, isFirstLogin) = await ref
        .read(authControllerProvider.notifier)
        .loginWithRemember(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
          rememberMe: _rememberMe,
          secureStorage: secureStorage,
        );

    if (!mounted) return;

    if (error != null) {
      setState(() {
        _errorMessage = error;
        _loading = false;
      });
      return;
    }

    if (isFirstLogin) {
      await showChangePasswordDialog(context);
    } else {
      context.go(RouteString.home);
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final primary = Colors.blue;

    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 40),
                  Text(
                    AppStrings.login,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                  const SizedBox(height: 40),

                  FormInput(
                    title: AppStrings.email,
                    input: appOutlinedTextField(
                      controller: _emailController,
                      hintText: AppStrings.email,
                      keyboardType: TextInputType.emailAddress,
                      validator: (v) => (v == null || v.isEmpty)
                          ? AppStrings.enterEmail
                          : null,
                    ),
                  ),
                  const SizedBox(height: 16),
                  FormInput(
                    title: AppStrings.password,
                    input: appOutlinedTextField(
                      controller: _passwordController,
                      hintText: AppStrings.password,
                      obscureText: true,
                      validator: (v) => (v == null || v.isEmpty)
                          ? AppStrings.enterPassword
                          : null,
                    ),
                    errorMessage: _errorMessage,
                  ),
                  const SizedBox(height: 12),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Checkbox(
                            value: _rememberMe,
                            activeColor: primary,
                            onChanged: (val) {
                              setState(() => _rememberMe = val ?? false);
                            },
                          ),
                          Text(AppStrings.rememberPassword),
                        ],
                      ),
                      TextButton(
                        onPressed: () {
                          context.push(RouteString.forgotPassword);
                        },
                        child: Text(
                          AppStrings.forgotPassword,
                          style: const TextStyle(
                            color: Colors.blue,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  PrimaryButton(
                    label: AppStrings.login,
                    loading: _loading,
                    onPressed: submit,
                  ),
                  const SizedBox(height: 24),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(AppStrings.noAccount),
                      TextButton(
                        onPressed: () {
                          context.push(RouteString.register);
                        },
                        child: Text(
                          AppStrings.register,
                          style: const TextStyle(
                            color: Colors.blue,
                            fontWeight: FontWeight.bold,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
