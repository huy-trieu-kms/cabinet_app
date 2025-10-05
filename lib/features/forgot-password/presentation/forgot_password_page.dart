import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/forgot_password_provider.dart';
import 'reset_password_page.dart';
import '../../../widgets/app_text_field.dart';
import '../../../widgets/form_input.dart';
import '../../../widgets/primary_button.dart';
import '../../../widgets/secondary_scaffold.dart';
import '../../../core/constants/string.dart';
import 'package:go_router/go_router.dart';

/// A page that provides the UI for users to reset their forgotten password.
class ForgotPasswordPage extends ConsumerStatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  ConsumerState<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends ConsumerState<ForgotPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _userController = TextEditingController();
  bool _loading = false;
  String? _errorMessage;

  Future<void> _sendOtp() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _errorMessage = null;
    });
    try {
      await ref
          .read(forgotPasswordViewModelProvider.notifier)
          .sendOtp(_userController.text.trim());
      if (!mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) =>
              ResetPasswordPage(userName: _userController.text.trim()),
        ),
      );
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
      title: AppStrings.forgotPasswordTitle,
      onBack: () => context.pop(),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FormInput(
                title: AppStrings.forgotPassword,
                input: appOutlinedTextField(
                  controller: _userController,
                  hintText: AppStrings.email,
                  validator: (v) =>
                      (v == null || v.isEmpty) ? AppStrings.enterEmail : null,
                ),
                errorMessage: _errorMessage,
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                label: AppStrings.sendOtp,
                loading: _loading,
                onPressed: _sendOtp,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
