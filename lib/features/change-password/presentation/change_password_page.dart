import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/string.dart';
import '../../../widgets/secondary_scaffold.dart';
import '../../../widgets/app_text_field.dart';
import '../../../widgets/form_input.dart';
import '../../../widgets/primary_button.dart';
import '../providers/change_password_provider.dart';

class ChangePasswordPage extends ConsumerStatefulWidget {
  final String username;
  const ChangePasswordPage({super.key, required this.username});

  @override
  ConsumerState<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends ConsumerState<ChangePasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _otpController = TextEditingController();
  final _oldPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmNewPasswordController = TextEditingController();
  String? _errorMessage;

  Future<void> _changePassword() async {
    if (!_formKey.currentState!.validate()) return;
    if (_newPasswordController.text.trim() !=
        _confirmNewPasswordController.text.trim()) {
      setState(() {
        _errorMessage = AppStrings.passwordMismatch;
      });
      return;
    }
    setState(() {
      _errorMessage = null;
    });
    final notifier = ref.read(changePasswordProvider.notifier);
    await notifier.resetPassword(
      username: widget.username,
      oldPassword: _oldPasswordController.text.trim(),
      newPassword: _newPasswordController.text.trim(),
      otpToken: _otpController.text.trim(),
    );
    final state = ref.read(changePasswordProvider);
    if (state.success) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Đổi mật khẩu thành công.')));
    } else if (state.error != null) {
      setState(() {
        _errorMessage = state.error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(changePasswordProvider);
    return SecondaryScaffold(
      title: AppStrings.resetPasswordTitle,
      onBack: () => Navigator.of(context).pop(),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FormInput(
                title: AppStrings.enterOtp,
                input: appOutlinedTextField(
                  controller: _otpController,
                  hintText: AppStrings.enterOtp,
                  validator: (v) =>
                      (v == null || v.isEmpty) ? AppStrings.enterOtp : null,
                ),
              ),
              const SizedBox(height: 16),
              FormInput(
                title: 'Mật khẩu cũ',
                input: appOutlinedTextField(
                  controller: _oldPasswordController,
                  hintText: 'Nhập mật khẩu cũ',
                  obscureText: true,
                  validator: (v) => (v == null || v.isEmpty)
                      ? 'Vui lòng nhập mật khẩu cũ'
                      : null,
                ),
              ),
              const SizedBox(height: 16),
              FormInput(
                title: AppStrings.enterNewPassword,
                input: appOutlinedTextField(
                  controller: _newPasswordController,
                  hintText: AppStrings.enterNewPassword,
                  obscureText: true,
                  validator: (v) => (v == null || v.isEmpty)
                      ? 'Vui lòng nhập mật khẩu mới'
                      : null,
                ),
              ),
              const SizedBox(height: 16),
              FormInput(
                title: AppStrings.confirmNewPassword,
                input: appOutlinedTextField(
                  controller: _confirmNewPasswordController,
                  hintText: AppStrings.confirmNewPassword,
                  obscureText: true,
                  validator: (v) => (v == null || v.isEmpty)
                      ? AppStrings.confirmNewPassword
                      : null,
                ),
                errorMessage: _errorMessage,
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                label: 'Đổi mật khẩu',
                loading: state.loading,
                onPressed: state.loading ? null : _changePassword,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
